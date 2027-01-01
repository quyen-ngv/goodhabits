"""How much one caller may still ask for today.

The app has no accounts. A caller is known by the id RevenueCat gave the
install, which the app sends as `X-Companion-User`; the server asks
RevenueCat itself whether that id has paid. A paying id gets the Pro
allowance. Everyone else shares the free allowance of their address, so
making up ids wins nothing.

Counts are kept in memory: they start over when the server restarts, and
are right only with a single worker process.
"""

import logging
import re
import time
from datetime import datetime, timedelta, timezone
from typing import NamedTuple
from urllib.parse import quote

import httpx

from .config import Settings

log = logging.getLogger("companion")

# The ids RevenueCat makes for installs without an account. Anything else
# is not looked up: a lookup of an unknown id creates a customer there.
_USER_ID = re.compile(r"^\$RCAnonymousID:[0-9a-f]{32}$")
_REVENUECAT = "https://api.revenuecat.com/v1/subscribers/"
# Ids one address may have looked up at RevenueCat in a day.
_MAX_LOOKUPS_PER_ADDRESS = 20
_MAX_REMEMBERED = 10_000


class Allowance(NamedTuple):
    """What a caller may ask for today, and how much of it is left."""

    left: int
    limit: int


class Access:
    def __init__(
        self,
        settings: Settings,
        http: httpx.AsyncClient,
        now=time.time,
    ):
        self._settings = settings
        self._http = http
        self._now = now
        # id -> (is Pro, until when that answer is trusted)
        self._plans: dict[str, tuple[bool, float]] = {}
        self._day = ""
        self._used: dict[str, int] = {}
        # address -> ids it had looked up today
        self._lookups: dict[str, int] = {}

    async def admit(self, user_id: str, address: str) -> bool:
        """Counts one request for this caller, unless today's are used up."""
        return (await self.spend(user_id, address)) is not None

    async def spend(self, user_id: str, address: str) -> Allowance | None:
        """Counts one request and says what is left after it, or None when
        today's are used up."""
        key, limit = await self._account(user_id, address)
        used = self._used.get(key, 0)
        if used >= limit:
            log.warning("Daily allowance used up: %s", key)
            return None
        self._used[key] = used + 1
        return Allowance(left=limit - used - 1, limit=limit)

    async def allowance(
        self, user_id: str, address: str, fresh: bool = False
    ) -> Allowance:
        """What is left today, without counting anything. With [fresh] a
        remembered "has not paid" is asked about again: the caller may have
        bought a plan a moment ago."""
        key, limit = await self._account(user_id, address, fresh)
        return Allowance(left=max(0, limit - self._used.get(key, 0)), limit=limit)

    def resets_at(self) -> datetime:
        """When the counts start over: the next midnight, UTC."""
        today = datetime.fromtimestamp(self._now(), timezone.utc)
        return today.replace(
            hour=0, minute=0, second=0, microsecond=0
        ) + timedelta(days=1)

    async def _account(
        self, user_id: str, address: str, fresh: bool = False
    ) -> tuple[str, int]:
        """The name this caller's requests are counted under, and how many
        it may make today."""
        settings = self._settings
        day = datetime.fromtimestamp(self._now(), timezone.utc).date().isoformat()
        if day != self._day:
            self._day, self._used, self._lookups = day, {}, {}
        if await self._is_pro(user_id, address, fresh):
            return user_id, settings.pro_daily_requests
        if settings.revenuecat_secret_key.strip():
            return f"address:{address}", settings.free_daily_requests
        # Nobody can be checked, so nobody is held to the free allowance.
        return f"address:{address}", settings.pro_daily_requests

    async def _is_pro(
        self, user_id: str, address: str, fresh: bool = False
    ) -> bool:
        settings = self._settings
        secret = settings.revenuecat_secret_key.strip()
        if not secret or not _USER_ID.match(user_id):
            return False
        now = self._now()
        known = self._plans.get(user_id)
        if known and known[1] > now and (known[0] or not fresh):
            return known[0]
        # One address sending many different ids is not many customers: it
        # must not be able to make this server question RevenueCat without end.
        asked = self._lookups.get(address, 0)
        if asked >= _MAX_LOOKUPS_PER_ADDRESS:
            return known[0] if known else False
        self._lookups[address] = asked + 1
        try:
            response = await self._http.get(
                _REVENUECAT + quote(user_id, safe=""),
                headers={"Authorization": f"Bearer {secret}"},
            )
            response.raise_for_status()
            entitlement = response.json()["subscriber"]["entitlements"].get(
                settings.revenuecat_entitlement
            )
            is_pro = entitlement is not None and _is_running(
                entitlement.get("expires_date"), now
            )
        except (httpx.HTTPError, KeyError, TypeError, ValueError) as error:
            log.warning("Asking RevenueCat failed: %s", error)
            # The last answer stands; with none, the free allowance applies.
            return known[0] if known else False
        if len(self._plans) >= _MAX_REMEMBERED:
            self._plans.clear()
        self._plans[user_id] = (is_pro, now + settings.plan_cache_seconds)
        return is_pro


def _is_running(expires: str | None, now: float) -> bool:
    """Whether an entitlement that ends at [expires] still holds; one that
    never ends has no date."""
    if expires is None:
        return True
    return datetime.fromisoformat(expires.replace("Z", "+00:00")).timestamp() > now
