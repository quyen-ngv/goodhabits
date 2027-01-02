import asyncio

from fastapi.testclient import TestClient

from app import main
from app.config import get_settings
from app.ledger import Ledger
from app.sessions import Sessions
from tests.test_access import RevenueCat, access_for
from tests.test_chat import ACCESS_CODE, FakeMessages, client_for, reset_overrides  # noqa: F401

INSTALL = "0123456789abcdef" * 2
HELLO = {"messages": [{"role": "user", "content": "hello"}]}


def chatting(**settings) -> TestClient:
    return client_for(
        FakeMessages([{"type": "text", "text": "Hi."}], "end_turn"), **settings
    )


def code(value: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {value}"}


def test_the_code_buys_a_token_and_the_token_opens_the_chat():
    client = chatting()

    session = client.post(
        "/v1/session", json={"install": INSTALL}, headers=code(ACCESS_CODE)
    )

    assert session.status_code == 200
    assert session.json()["expires_in"] == 6 * 3600
    token = session.json()["token"]
    assert client.post("/v1/chat", json=HELLO, headers=code(token)).status_code == 200


def test_the_code_alone_no_longer_opens_the_chat_unless_old_builds_are_let_in():
    strict = chatting()
    assert (
        strict.post("/v1/chat", json=HELLO, headers=code(ACCESS_CODE)).status_code
        == 401
    )

    lenient = chatting(accept_shared_code=True)
    assert (
        lenient.post("/v1/chat", json=HELLO, headers=code(ACCESS_CODE)).status_code
        == 200
    )


def test_a_token_does_not_buy_another_and_a_strange_install_is_refused():
    client = chatting()

    assert client.post("/v1/session", json={"install": INSTALL}).status_code == 401
    answer = client.post(
        "/v1/session", json={"install": "me; drop"}, headers=code(ACCESS_CODE)
    )
    assert answer.status_code == 422


def test_one_address_cannot_ask_for_tokens_without_end():
    client = chatting(daily_sessions_per_address=2)

    answers = [
        client.post(
            "/v1/session", json={"install": INSTALL}, headers=code(ACCESS_CODE)
        ).status_code
        for _ in range(3)
    ]

    assert answers == [200, 200, 429]


def test_a_token_ends_and_cannot_be_changed():
    now = [1000.0]
    sessions = Sessions(b"secret", 60, now=lambda: now[0])
    token, _ = sessions.issue(INSTALL)

    assert sessions.install_of(token) == INSTALL
    assert Sessions(b"other", 60, now=lambda: now[0]).install_of(token) is None
    for broken in ("", ".", "a.b", "é.é", token[:-2], "A" + token[1:]):
        assert sessions.install_of(broken) is None
    now[0] += 60
    assert sessions.install_of(token) is None


def test_each_install_has_its_own_allowance_up_to_that_of_the_address():
    access = access_for(
        RevenueCat(), free_daily_requests=2, free_daily_requests_per_address=3
    )

    def spend(install, address="1.1.1.1"):
        allowance = asyncio.run(access.spend("", address, install))
        return allowance and allowance[:2]

    assert [spend("one"), spend("one"), spend("one")] == [(1, 2), (0, 2), None]
    assert spend("two") == (0, 2)
    # The address is used up, whatever the install calls itself.
    assert spend("three") is None
    assert spend("three", "2.2.2.2") == (1, 2)


def test_counts_money_and_the_secret_outlive_a_restart(tmp_path):
    path = str(tmp_path / "state.db")
    first = Ledger(path)
    assert first.take("2027-01-02", {"address:1.1.1.1": 1})
    first.add_spent("2027-01-02", 0.5)
    first.close()

    second = Ledger(path)
    assert second.secret == first.secret
    assert not second.take("2027-01-02", {"address:1.1.1.1": 1})
    assert second.spent("2027-01-02") == 0.5
    # A new day starts from nothing, and the old one is gone.
    assert second.take("2027-01-03", {"address:1.1.1.1": 1})
    assert second.used("2027-01-02", "address:1.1.1.1") == 0
    second.close()
    assert b"1.1.1.1" not in (tmp_path / "state.db").read_bytes()


def test_past_the_day_s_budget_nobody_is_answered():
    # One answer of the fake model costs (10 * 1 + 5 * 2) / 1e6 dollars.
    client = chatting(daily_budget_usd=0.00003, price_input=1.0, price_output=2.0)

    answers = [client.post("/v1/chat", json=HELLO).status_code for _ in range(3)]

    assert answers == [200, 200, 503]


def test_the_server_starts_with_its_own_file(tmp_path, monkeypatch):
    monkeypatch.setenv("COMPANION_STATE_PATH", str(tmp_path / "state.db"))
    monkeypatch.setenv("COMPANION_APP_TOKEN", ACCESS_CODE)
    monkeypatch.setenv("ANTHROPIC_API_KEY", "test")
    get_settings.cache_clear()
    try:
        with TestClient(main.app) as client:
            session = client.post(
                "/v1/session", json={"install": INSTALL}, headers=code(ACCESS_CODE)
            ).json()
            left = client.get("/v1/allowance", headers=code(session["token"]))
            assert left.status_code == 200
    finally:
        get_settings.cache_clear()
    assert (tmp_path / "state.db").exists()
