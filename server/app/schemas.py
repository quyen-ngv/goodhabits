"""The contract between the app and this server.

The app keeps the conversation and all of the user's data. Each request
carries the whole conversation so far; each answer is one assistant turn.
When that turn asks for tools, the app runs them on the device, appends the
turn and the results to the conversation, and asks again.
"""

from datetime import datetime
from typing import Any, Literal

from pydantic import BaseModel, Field


class Message(BaseModel):
    role: Literal["user", "assistant"]
    # Plain text, or the content blocks of an earlier answer sent back
    # exactly as they came (the API checks that they were not edited).
    content: str | list[dict[str, Any]]


class ChatRequest(BaseModel):
    # How long these may be is checked against the settings in `main.py`.
    messages: list[Message] = Field(min_length=1)
    # What is true right now on the device: date, today's list, memories.
    context: str = ""
    companion_name: str = Field(default="Momo", max_length=40)
    # Names of the tools this build of the app can run. Tools it does not
    # know are not offered to the model, so the server can grow first.
    tools: list[str] = Field(default_factory=list, max_length=64)


class ToolCall(BaseModel):
    id: str
    name: str
    input: dict[str, Any]


class ChatResponse(BaseModel):
    # The assistant turn as content blocks. Append it to the conversation
    # unchanged when `tool_calls` is not empty.
    content: list[dict[str, Any]]
    # The words to show, joined from the text blocks.
    text: str
    tool_calls: list[ToolCall]
    stop_reason: str | None
    model: str


class TranscriptLine(BaseModel):
    role: Literal["user", "assistant"]
    text: str = Field(max_length=4000)


class MemoryLine(BaseModel):
    id: int
    fact: str = Field(max_length=400)
    # YYYY-MM-DD it was saved on.
    date: str = ""


class CompactRequest(BaseModel):
    """One finished day of chat, to be folded into a recap and memories."""

    # YYYY-MM-DD of the conversation.
    day: str
    language: str = "en"
    companion_name: str = Field(default="Momo", max_length=40)
    # The app keeps at most 60 messages of a day.
    transcript: list[TranscriptLine] = Field(min_length=1, max_length=120)
    memories: list[MemoryLine] = Field(default_factory=list, max_length=500)


class CompactResponse(BaseModel):
    # Two or three sentences about what the day's talk was about.
    summary: str
    # New lasting facts to save, each one standing alone.
    remember: list[str]
    # Ids of memories that are no longer true or were replaced.
    forget: list[int]


class ReceiptRequest(BaseModel):
    """A photo of a bill, to be read into one expense."""

    image_base64: str = Field(min_length=1)
    media_type: Literal["image/jpeg", "image/png", "image/webp"] = "image/jpeg"
    language: str = Field(default="en", max_length=20)
    # The currency the user counts in, like "VND".
    currency: str = Field(default="", max_length=8)
    # YYYY-MM-DD on the device, to judge the date printed on the bill.
    today: str = Field(default="", max_length=10)


class ReceiptResponse(BaseModel):
    # False when the photo is not a bill or the total cannot be read.
    found: bool
    # The total paid, as a plain number in the bill's own currency.
    amount: float
    # The shop or what was bought, a few words.
    note: str
    category: str
    # YYYY-MM-DD printed on the bill, or empty.
    date: str


class SessionRequest(BaseModel):
    # Made up by the app on its first run; says nothing about the phone.
    install: str = Field(pattern=r"^[0-9a-f]{32}$")


class SessionResponse(BaseModel):
    token: str
    # Seconds it is good for.
    expires_in: int


class AllowanceResponse(BaseModel):
    """What the app shows as credits: one request is one credit."""

    left: int
    limit: int
    # What a paying caller gets a day.
    pro_limit: int
    resets_at: datetime


class ToolInfo(BaseModel):
    name: str
    description: str
