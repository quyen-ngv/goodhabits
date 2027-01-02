"""Settings read from the environment (and a local `.env`)."""

from functools import lru_cache
from typing import Literal

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_prefix="COMPANION_", env_file=".env", extra="ignore"
    )

    # The code every caller of `/v1/*` must send as
    # `Authorization: Bearer <code>`. With none set, those routes refuse
    # everyone: the server never answers strangers by default.
    app_token: str = ""
    # With that code an install asks for a token of its own, good for this
    # long; the other routes take only the token.
    session_seconds: int = 6 * 3600
    # Tokens one address may ask for in a day.
    daily_sessions_per_address: int = 300
    # Lets builds from before there were tokens in with the code alone. Only
    # for the time until nobody has such a build any more.
    accept_shared_code: bool = False

    # Where the day's counts are kept, so a restart does not forget them.
    state_path: str = "state.db"

    # RevenueCat's secret key (`sk_...`), to ask whether a caller has paid.
    # With none set nobody is checked and every address gets the Pro
    # allowance: fine on a developer's machine, not in production.
    revenuecat_secret_key: str = ""
    revenuecat_entitlement: str = "pro"
    # How long an answer from RevenueCat is trusted.
    plan_cache_seconds: float = 300.0
    # Requests a day. One chat message is one request plus one for each
    # round of tools, so up to five.
    pro_daily_requests: int = 400
    # For an install that has not paid (the free trial).
    free_daily_requests: int = 60
    # For all such installs at one address together. Phones on one mobile
    # network often share an address, so it is more than one install gets;
    # an install can be made up, an address cannot.
    free_daily_requests_per_address: int = 300

    # What the model may cost in one day, in US dollars, everybody together.
    # Once it is reached nobody is answered until midnight UTC. 0: no limit.
    daily_budget_usd: float = 5.0
    # What the model may cost for one person in one month (UTC), in US
    # dollars. 0: no limit.
    monthly_budget_per_user_usd: float = 1.0
    # US dollars for a million tokens of `model`. Change them with it.
    price_input: float = 0.10
    price_output: float = 0.50
    price_cache_read: float = 0.01
    price_cache_write: float = 0.125

    # Shown on the public pages (terms, privacy, support). The stores ask
    # for a way to reach somebody.
    contact_email: str = ""

    model: str = "claude-haiku-5-5"
    # A chat answer should come fast; the model still thinks when it has to.
    effort: Literal["low", "medium", "high", "xhigh", "max"] = "low"
    # Room for the thinking the model always does plus a chat-sized answer.
    max_tokens: int = 1024
    # If the model declines, the API retries on another model in the same call.
    # Off: Claude Haiku 5.5 has no server-side fallback. Turn it on only with
    # a model that has one.
    fallbacks: bool = False

    # Bounds on one request: what keeps one caller, or a leaked access code,
    # from running up a bill. The app clips to the same
    # numbers before it sends: see `AssistantLimits` in
    # `lib/data/services/assistant_service.dart`.
    # One message the person typed.
    max_message_chars: int = 600
    # One earlier answer of the companion, sent back as plain text.
    max_reply_chars: int = 1200
    # The state of the day that comes with each message.
    max_context_chars: int = 6000
    # What one tool reported back.
    max_tool_result_chars: int = 3000
    # 12 messages of history plus 4 tool rounds of two messages each.
    max_messages: int = 20
    max_request_chars: int = 60_000
    # A photo of a bill, as base64 text (about 6 MB of picture).
    max_image_chars: int = 8_000_000
    request_timeout_seconds: float = 90.0


@lru_cache
def get_settings() -> Settings:
    return Settings()
