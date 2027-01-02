"""How much one caller may still ask for today, and cost this month.

The app has no accounts. A caller is known by the id RevenueCat gave the
install, which the app sends as `X-Companion-User`; the server asks
RevenueCat itself whether that id has paid. A paying id gets the Pro
allowance. Everyone else gets the free allowance of their install, and all
of those at one address share a larger one, so making up installs wins
little.

Counts are kept in the `Ledger`, so a restart does not give them back.
"""

import logging
import re
import time
from contextvars import ContextVar
from datetime import datetime, timedelta, timezone
from typing import NamedTuple
from urllib.parse import quote

import httpx

from .config import Settings
from .ledger import Ledger

log = logging.getLogger("companion")

# The ids RevenueCat makes for installs without an account. Anything else
# is not looked up: a lookup of an unknown id creates a customer there.
_USER_ID = re.compile(r"^\$RCAnonymousID:[0-9a-f]{32}$")
_REVENUECAT = "https://api.revenuecat.com/v1/subscribers/"
# Ids one address may have looked up at RevenueCat in a day.
_MAX_LOOKUPS_PER_ADDRESS = 20
_MAX_REMEMBERED = 10_000

# Who the running request is counted under, for `Access.add_cost`. Requests
# run side by side; each has its own.
_payer: ContextVar[str | None] = ContextVar("payer", default=None)


class Allowance(NamedTuple):
    """What a caller may ask for today, and how much of it is left."""

    left: int
    limit: int
    # When there is more again.
    resets_at: datetime


class Access:
    def __init__(
        self,
        settings: Settings,
        http: httpx.AsyncClient,
        now=time.time,
        ledger: Ledger | None = None,
    ):
        self._settings = settings
        self._ledger = ledger or Ledger()
        self._http = http
        self._now = now
        # id -> (is Pro, until when that answer is trusted)
        self._plans: dict[str, tuple[bool, float]] = {}
        self._day = ""
        # address -> ids it had looked up today
        self._lookups: dict[str, int] = {}

    async def admit(self, user_id: str, address: str, install: str = "") -> bool:
        """Counts one request for this caller, unless today's are used up."""
        return (await self.spend(user_id, address, install)) is not None

    async def spend(
        self, user_id: str, address: str, install: str = ""
    ) -> Allowance | None:
        """Counts one request and says what is left after it, or None when
        today's are used up or the month has cost enough."""
        limits = await self._limits(user_id, address, install)
        payer = next(iter(limits))
        if self._is_month_over(payer):
            log.warning("Monthly budget of one caller used up")
            return None
        if not self._ledger.take(self._today(), limits):
            log.warning("Daily allowance used up")
            return None
        _payer.set(payer)
        return self._left(limits)

    async def allowance(
        self, user_id: str, address: str, install: str = "", fresh: bool = False
    ) -> Allowance:
        """What is left today, without counting anything. With [fresh] a
        remembered "has not paid" is asked about again: the caller may have
        bought a plan a moment ago."""
        return self._left(await self._limits(user_id, address, install, fresh))

    def may_open_session(self, address: str) -> bool:
        """Counts one token asked for by [address], unless it had enough."""
        return self._ledger.take(
            self._today(),
            {f"sessions:{address}": self._settings.daily_sessions_per_address},
        )

    def is_within_budget(self) -> bool:
        """Whether the model may still be asked today, whoever it is for."""
        budget = self._settings.daily_budget_usd
        return budget <= 0 or self._ledger.spent(self._today()) < budget

    def add_cost(self, usd: float) -> None:
        """Counts what an answer cost, for everybody together and for the
        caller [spend] let in."""
        day = self._today()
        self._ledger.add_spent(day, usd)
        payer = _payer.get()
        if payer is not None:
            self._ledger.add_spent_by(day[:7], payer, usd)

    def _is_month_over(self, payer: str) -> bool:
        budget = self._settings.monthly_budget_per_user_usd
        return budget > 0 and self._ledger.spent_by(self._today()[:7], payer) >= budget

    def _today(self) -> str:
        return datetime.fromtimestamp(self._now(), timezone.utc).date().isoformat()

    def _left(self, limits: dict[str, int]) -> Allowance:
        """The tightest of [limits] says what is left; the first one is the
        caller's own, which is the one to tell about."""
        day = self._today()
        payer, limit = next(iter(limits.items()))
        midnight = self._next_midnight()
        if self._is_month_over(payer):
            # The 28th plus four days is in the next month, however long this
            # one is.
            later = midnight.replace(day=28) + timedelta(days=4)
            first = midnight if midnight.day == 1 else later.replace(day=1)
            return Allowance(left=0, limit=limit, resets_at=first)
        left = min(n - self._ledger.used(day, key) for key, n in limits.items())
        return Allowance(left=max(0, left), limit=limit, resets_at=midnight)

    def _next_midnight(self) -> datetime:
        """When the day's counts start over, UTC."""
        today = datetime.fromtimestamp(self._now(), timezone.utc)
        return today.replace(
            hour=0, minute=0, second=0, microsecond=0
        ) + timedelta(days=1)

    async def _limits(
        self, user_id: str, address: str, install: str, fresh: bool = False
    ) -> dict[str, int]:
        """The names this caller's requests are counted under, its own first,
        and how many each may make today."""
        settings = self._settings
        day = self._today()
        if day != self._day:
            self._day, self._lookups = day, {}
        if await self._is_pro(user_id, address, fresh):
            return {user_id: settings.pro_daily_requests}
        if not settings.revenuecat_secret_key.strip():
            # Nobody can be checked, so nobody is held to the free allowance.
            return {f"address:{address}": settings.pro_daily_requests}
        if not install:
            # An old build, let in with the shared code.
            return {f"address:{address}": settings.free_daily_requests}
        return {
            f"install:{install}": settings.free_daily_requests,
            f"address:{address}": settings.free_daily_requests_per_address,
        }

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
