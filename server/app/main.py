"""HTTP entry point.

    uvicorn app.main:app --host 0.0.0.0 --port 8787
"""

import logging
import secrets
from contextlib import asynccontextmanager

import anthropic
import httpx
from fastapi import Depends, FastAPI, HTTPException, Request, Response
from fastapi.responses import JSONResponse

from .access import Access, Allowance
from .assistant import Assistant, UnusableAnswer
from .config import Settings, get_settings
from .pages import router as pages
from .schemas import (
    AllowanceResponse,
    ChatRequest,
    ChatResponse,
    CompactRequest,
    CompactResponse,
    ReceiptRequest,
    ReceiptResponse,
    ToolInfo,
)
from .tools import TOOLS

logging.basicConfig(level=logging.INFO, format="%(message)s")
log = logging.getLogger("companion")


@asynccontextmanager
async def lifespan(app: FastAPI):
    settings = get_settings()
    # Credentials come from the environment: ANTHROPIC_API_KEY, or the
    # profile left by `ant auth login`.
    if not settings.app_token.strip():
        log.warning("COMPANION_APP_TOKEN is not set: every /v1 call is refused")
    if not settings.revenuecat_secret_key.strip():
        log.warning(
            "COMPANION_REVENUECAT_SECRET_KEY is not set: nobody's plan is checked"
        )
    async with (
        anthropic.AsyncAnthropic(timeout=settings.request_timeout_seconds) as client,
        httpx.AsyncClient(timeout=10.0) as http,
    ):
        app.state.assistant = Assistant(settings, client)
        app.state.access = Access(settings, http)
        yield


app = FastAPI(title="Companion assistant", lifespan=lifespan)
app.include_router(pages)


def check_chat(body: ChatRequest, settings: Settings) -> None:
    """Refuses a conversation that is larger than the app would ever send."""
    if len(body.messages) > settings.max_messages:
        raise HTTPException(status_code=413, detail="Conversation is too long")
    if len(body.context) > settings.max_context_chars:
        raise HTTPException(status_code=413, detail="Context is too long")
    for message in body.messages:
        content = message.content
        if isinstance(content, str):
            limit = (
                settings.max_message_chars
                if message.role == "user"
                else settings.max_reply_chars
            )
            if len(content) > limit:
                raise HTTPException(status_code=413, detail="Message is too long")
        elif message.role == "user":
            # The only blocks the app sends as the user are tool results in
            # words: no pictures or files get to the model this way.
            for block in content:
                result = block.get("content")
                if block.get("type") != "tool_result" or not isinstance(result, str):
                    raise HTTPException(
                        status_code=422, detail="Unexpected message content"
                    )
                if len(result) > settings.max_tool_result_chars:
                    raise HTTPException(
                        status_code=413, detail="Tool result is too long"
                    )
    if len(body.model_dump_json()) > settings.max_request_chars:
        raise HTTPException(status_code=413, detail="Request is too large")


def require_access_code(
    request: Request, settings: Settings = Depends(get_settings)
) -> None:
    """Lets in only callers that send the code from `COMPANION_APP_TOKEN`."""
    expected = settings.app_token.strip()
    if not expected:
        raise HTTPException(status_code=503, detail="No access code is set")
    scheme, _, sent = request.headers.get("authorization", "").partition(" ")
    if scheme.lower() != "bearer" or not secrets.compare_digest(
        sent.strip().encode(), expected.encode()
    ):
        raise HTTPException(status_code=401, detail="Access code required")


def get_assistant(request: Request) -> Assistant:
    return request.app.state.assistant


def get_access(request: Request) -> Access:
    return request.app.state.access


def _caller(request: Request) -> tuple[str, str]:
    """The store's id of the install, and the address it calls from."""
    user_id = request.headers.get("x-companion-user", "").strip()
    return user_id, request.client.host if request.client else "unknown"


def _credit_headers(allowance: Allowance) -> dict[str, str]:
    """Tells the app what is left, so it need not ask after every answer."""
    return {
        "X-Credits-Left": str(allowance.left),
        "X-Credits-Limit": str(allowance.limit),
    }


async def require_allowance(
    request: Request,
    response: Response,
    _: None = Depends(require_access_code),
    access: Access = Depends(get_access),
) -> None:
    """Counts the call against what this caller may ask for in a day."""
    caller = _caller(request)
    allowance = await access.spend(*caller)
    if allowance is None:
        raise HTTPException(
            status_code=429,
            detail="Daily limit reached",
            headers=_credit_headers(await access.allowance(*caller)),
        )
    response.headers.update(_credit_headers(allowance))


@app.get("/healthz")
async def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/v1/tools", dependencies=[Depends(require_access_code)])
async def list_tools() -> list[ToolInfo]:
    return [
        ToolInfo(name=tool["name"], description=tool["description"])
        for tool in TOOLS
    ]


@app.get("/v1/allowance", dependencies=[Depends(require_access_code)])
async def read_allowance(
    request: Request,
    fresh: bool = False,
    access: Access = Depends(get_access),
    settings: Settings = Depends(get_settings),
) -> AllowanceResponse:
    """What the caller may still ask for today. Asking costs nothing."""
    allowance = await access.allowance(*_caller(request), fresh=fresh)
    return AllowanceResponse(
        left=allowance.left,
        limit=allowance.limit,
        pro_limit=settings.pro_daily_requests,
        resets_at=access.resets_at(),
    )


@app.post("/v1/chat", dependencies=[Depends(require_allowance)])
async def chat(
    body: ChatRequest,
    assistant: Assistant = Depends(get_assistant),
    settings: Settings = Depends(get_settings),
) -> ChatResponse:
    check_chat(body, settings)
    return await assistant.reply(body)


@app.post("/v1/compact", dependencies=[Depends(require_allowance)])
async def compact(
    body: CompactRequest,
    assistant: Assistant = Depends(get_assistant),
    settings: Settings = Depends(get_settings),
) -> CompactResponse:
    """Folds a finished day of chat into a recap and memory changes."""
    if len(body.model_dump_json()) > settings.max_request_chars:
        raise HTTPException(status_code=413, detail="Request is too large")
    return await assistant.compact(body)


@app.post("/v1/receipt", dependencies=[Depends(require_allowance)])
async def receipt(
    body: ReceiptRequest,
    assistant: Assistant = Depends(get_assistant),
    settings: Settings = Depends(get_settings),
) -> ReceiptResponse:
    """Reads one expense off a photo of a bill. The photo is not kept."""
    if len(body.image_base64) > settings.max_image_chars:
        raise HTTPException(status_code=413, detail="Photo is too large")
    return await assistant.read_receipt(body)


def _error(status: int, code: str, message: str) -> JSONResponse:
    return JSONResponse(
        status_code=status, content={"error": {"code": code, "message": message}}
    )


@app.exception_handler(HTTPException)
async def on_http_error(_: Request, error: HTTPException) -> JSONResponse:
    answer = _error(error.status_code, "request_refused", str(error.detail))
    answer.headers.update(error.headers or {})
    return answer


@app.exception_handler(UnusableAnswer)
async def on_unusable_answer(_: Request, error: UnusableAnswer) -> JSONResponse:
    log.warning("Unusable answer: %s", error)
    return _error(502, "model_error", "The assistant could not answer.")


@app.exception_handler(anthropic.RateLimitError)
async def on_rate_limit(_: Request, error: anthropic.RateLimitError) -> JSONResponse:
    log.warning("Model rate limit: %s", error.message)
    return _error(429, "busy", "The assistant is busy. Try again in a moment.")


@app.exception_handler(anthropic.APIStatusError)
async def on_model_error(_: Request, error: anthropic.APIStatusError) -> JSONResponse:
    # The details stay in the log; the app only needs to know it failed.
    log.error(
        "Model request failed: status=%s request_id=%s message=%s",
        error.status_code,
        error.request_id,
        error.message,
    )
    return _error(502, "model_error", "The assistant could not answer.")


@app.exception_handler(anthropic.APIConnectionError)
async def on_model_unreachable(
    _: Request, error: anthropic.APIConnectionError
) -> JSONResponse:
    log.error("Model unreachable: %s", error)
    return _error(504, "model_unreachable", "The assistant could not be reached.")
