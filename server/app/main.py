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
from .ledger import Ledger
from .pages import router as pages
from .schemas import (
    AllowanceResponse,
    ChatRequest,
    ChatResponse,
    CompactRequest,
    CompactResponse,
    ReceiptRequest,
    ReceiptResponse,
    SessionRequest,
    SessionResponse,
    ToolInfo,
)
from .sessions import Sessions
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
    if settings.accept_shared_code:
        log.warning("COMPANION_ACCEPT_SHARED_CODE is on: old builds need no token")
    ledger = Ledger(settings.state_path)
    async with (
        anthropic.AsyncAnthropic(timeout=settings.request_timeout_seconds) as client,
        httpx.AsyncClient(timeout=10.0) as http,
    ):
        access = Access(settings, http, ledger=ledger)
        app.state.access = access
        app.state.assistant = Assistant(settings, client, on_cost=access.add_cost)
        app.state.sessions = Sessions(ledger.secret, settings.session_seconds)
        yield
    ledger.close()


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


def _bearer(request: Request) -> str:
    scheme, _, sent = request.headers.get("authorization", "").partition(" ")
    return sent.strip() if scheme.lower() == "bearer" else ""


def _is_access_code(sent: str, settings: Settings) -> bool:
    expected = settings.app_token.strip()
    if not expected:
        raise HTTPException(status_code=503, detail="No access code is set")
    return secrets.compare_digest(sent.encode(), expected.encode())


def require_access_code(
    request: Request, settings: Settings = Depends(get_settings)
) -> None:
    """Lets in only callers that send the code from `COMPANION_APP_TOKEN`."""
    if not _is_access_code(_bearer(request), settings):
        raise HTTPException(status_code=401, detail="Access code required")


def get_sessions(request: Request) -> Sessions:
    return request.app.state.sessions


def require_session(
    request: Request,
    settings: Settings = Depends(get_settings),
    sessions: Sessions = Depends(get_sessions),
) -> str:
    """Lets in only callers with a token from `/v1/session`, and says which
    install it is; empty for an old build let in with the shared code."""
    sent = _bearer(request)
    is_code = _is_access_code(sent, settings)
    install = sessions.install_of(sent)
    if install is not None:
        return install
    if is_code and settings.accept_shared_code:
        return ""
    raise HTTPException(status_code=401, detail="Session required")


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
    install: str = Depends(require_session),
    access: Access = Depends(get_access),
) -> None:
    """Counts the call against what this caller may ask for in a day, and
    refuses it once the caller's month has cost enough."""
    if not access.is_within_budget():
        log.error("The day's budget is used up: nobody is answered")
        raise HTTPException(status_code=503, detail="The assistant rests for today")
    caller = (*_caller(request), install)
    allowance = await access.spend(*caller)
    if allowance is None:
        raise HTTPException(
            status_code=429,
            detail="Limit reached",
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


@app.post("/v1/session", dependencies=[Depends(require_access_code)])
async def open_session(
    body: SessionRequest,
    request: Request,
    access: Access = Depends(get_access),
    sessions: Sessions = Depends(get_sessions),
) -> SessionResponse:
    """Hands an install a token of its own, for the other routes."""
    if not access.may_open_session(_caller(request)[1]):
        raise HTTPException(status_code=429, detail="Too many sessions")
    token, expires_in = sessions.issue(body.install)
    return SessionResponse(token=token, expires_in=expires_in)


@app.get("/v1/allowance")
async def read_allowance(
    request: Request,
    fresh: bool = False,
    install: str = Depends(require_session),
    access: Access = Depends(get_access),
    settings: Settings = Depends(get_settings),
) -> AllowanceResponse:
    """What the caller may still ask for today. Asking costs nothing."""
    allowance = await access.allowance(*_caller(request), install, fresh=fresh)
    return AllowanceResponse(
        left=allowance.left,
        limit=allowance.limit,
        pro_limit=settings.pro_daily_requests,
        resets_at=allowance.resets_at,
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
