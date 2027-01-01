import asyncio

import httpx

from app.access import Access
from app.config import Settings

PAID = "$RCAnonymousID:" + "a" * 32
UNPAID = "$RCAnonymousID:" + "b" * 32
NOW = 1_800_000_000.0


class RevenueCat:
    """Stands in for RevenueCat: [PAID] has a running `pro`, others nothing."""

    def __init__(self, expires="2099-01-01T00:00:00Z", status=200):
        self.expires = expires
        self.status = status
        self.asked = []

    def __call__(self, request: httpx.Request) -> httpx.Response:
        self.asked.append(request.url.path)
        assert request.headers["authorization"] == "Bearer sk_test"
        entitlements = (
            {"pro": {"expires_date": self.expires}}
            if request.url.path.endswith("a" * 32)
            else {}
        )
        return httpx.Response(
            self.status, json={"subscriber": {"entitlements": entitlements}}
        )


def access_for(store: RevenueCat, clock=lambda: NOW, **settings) -> Access:
    settings.setdefault("revenuecat_secret_key", "sk_test")
    config = Settings(_env_file=None, **settings)
    http = httpx.AsyncClient(transport=httpx.MockTransport(store))
    return Access(config, http, now=clock)


def admit(access: Access, user_id: str, address: str = "1.1.1.1") -> bool:
    return asyncio.run(access.admit(user_id, address))


def test_a_paying_id_gets_the_pro_allowance_and_is_asked_about_once():
    store = RevenueCat()
    access = access_for(store, pro_daily_requests=2, free_daily_requests=0)

    assert [admit(access, PAID) for _ in range(3)] == [True, True, False]
    assert len(store.asked) == 1


def test_ids_that_have_not_paid_share_the_allowance_of_their_address():
    access = access_for(RevenueCat(), free_daily_requests=1)

    assert admit(access, UNPAID)
    assert not admit(access, "$RCAnonymousID:" + "c" * 32)
    assert admit(access, UNPAID, address="2.2.2.2")


def test_a_made_up_id_is_not_looked_up():
    store = RevenueCat()
    access = access_for(store, free_daily_requests=1)

    assert admit(access, "anything")
    assert store.asked == []


def test_a_plan_that_ran_out_counts_as_not_paid():
    access = access_for(
        RevenueCat(expires="2020-01-01T00:00:00Z"), free_daily_requests=0
    )

    assert not admit(access, PAID)


def test_when_revenuecat_fails_the_free_allowance_applies():
    access = access_for(RevenueCat(status=500), free_daily_requests=0)

    assert not admit(access, PAID)


def test_the_count_starts_over_the_next_day():
    now = [NOW]
    access = access_for(RevenueCat(), clock=lambda: now[0], pro_daily_requests=1)

    assert admit(access, PAID)
    assert not admit(access, PAID)
    now[0] += 86_400
    assert admit(access, PAID)


def test_without_a_revenuecat_key_every_address_gets_the_pro_allowance():
    store = RevenueCat()
    access = access_for(
        store, revenuecat_secret_key="", pro_daily_requests=1, free_daily_requests=0
    )

    assert admit(access, "")
    assert not admit(access, PAID)
    assert store.asked == []


def test_one_address_cannot_have_ids_looked_up_without_end():
    store = RevenueCat()
    access = access_for(store, free_daily_requests=1000)

    for n in range(60):
        admit(access, "$RCAnonymousID:" + f"{n:032x}".replace("a", "c"))

    assert len(store.asked) == 20
    # A customer at another address is still looked up.
    assert admit(access, PAID, address="2.2.2.2")
    assert len(store.asked) == 21


def test_what_is_left_goes_down_with_each_request_and_asking_is_free():
    access = access_for(RevenueCat(), pro_daily_requests=2)

    def left():
        return asyncio.run(access.allowance(PAID, "1.1.1.1"))

    assert left() == left() == (2, 2)
    assert asyncio.run(access.spend(PAID, "1.1.1.1")) == (1, 2)
    assert left() == (1, 2)
    assert admit(access, PAID)
    assert asyncio.run(access.spend(PAID, "1.1.1.1")) is None
    assert left() == (0, 2)


def test_a_plan_just_bought_counts_at_once_when_asked_afresh():
    store = RevenueCat(expires="2020-01-01T00:00:00Z")
    access = access_for(store, pro_daily_requests=9, free_daily_requests=3)

    def limit(fresh):
        return asyncio.run(access.allowance(PAID, "1.1.1.1", fresh=fresh)).limit

    assert limit(False) == 3
    store.expires = "2099-01-01T00:00:00Z"
    assert limit(False) == 3
    assert limit(True) == 9


def test_credits_start_over_at_midnight_utc():
    assert access_for(RevenueCat()).resets_at().isoformat() == (
        "2027-01-16T00:00:00+00:00"
    )
