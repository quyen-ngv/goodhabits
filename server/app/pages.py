"""The public pages the stores ask for: terms, privacy and support.

They link to each other by relative address, so they work under whatever
path the reverse proxy puts this server.
"""

from html import escape
from pathlib import Path

from fastapi import APIRouter, Depends
from fastapi.responses import FileResponse, HTMLResponse

from .config import Settings, get_settings

_FOLDER = Path(__file__).parent / "pages_html"
_NO_CONTACT = "<em>contact address to be added before release</em>"

router = APIRouter(include_in_schema=False)


def _page(name: str, settings: Settings) -> HTMLResponse:
    text = (_FOLDER / f"{name}.html").read_text(encoding="utf-8")
    email = escape(settings.contact_email.strip())
    if email:
        text = text.replace(_NO_CONTACT, f'<a href="mailto:{email}">{email}</a>')
    return HTMLResponse(text)


@router.get("/terms")
@router.get("/terms.html")
async def terms(settings: Settings = Depends(get_settings)) -> HTMLResponse:
    return _page("terms", settings)


@router.get("/privacy")
@router.get("/privacy.html")
async def privacy(settings: Settings = Depends(get_settings)) -> HTMLResponse:
    return _page("privacy", settings)


@router.get("/support")
@router.get("/index.html")
async def support(settings: Settings = Depends(get_settings)) -> HTMLResponse:
    return _page("index", settings)


@router.get("/style.css")
async def style() -> FileResponse:
    return FileResponse(_FOLDER / "style.css", media_type="text/css")
