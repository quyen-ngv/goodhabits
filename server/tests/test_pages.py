import pytest
from fastapi.testclient import TestClient

from app import main
from app.config import Settings, get_settings
from app.prompts import persona
from app.tools import TOOLS


@pytest.fixture
def client():
    yield TestClient(main.app)
    main.app.dependency_overrides.clear()


@pytest.mark.parametrize("path", ["/terms", "/privacy", "/support", "/index.html"])
def test_the_public_pages_need_no_code(client, path):
    response = client.get(path)

    assert response.status_code == 200
    assert response.headers["content-type"].startswith("text/html")
    assert "Socius" in response.text


@pytest.mark.parametrize("path", ["/terms", "/privacy", "/support"])
def test_the_pages_show_the_contact_address(client, path):
    main.app.dependency_overrides[get_settings] = lambda: Settings(
        contact_email="help@example.com"
    )

    text = client.get(path).text

    assert 'href="mailto:help@example.com"' in text
    assert "to be added" not in text


def test_every_link_between_the_pages_leads_somewhere(client):
    for page in ("index.html", "terms.html", "privacy.html"):
        text = client.get(f"/{page}").text
        for target in ("style.css", "terms.html", "privacy.html", "index.html"):
            if f'href="{target}"' in text:
                assert client.get(f"/{target}").status_code == 200


def test_an_alarm_can_be_asked_for():
    for name in ("add_task", "update_task"):
        tool = next(tool for tool in TOOLS if tool["name"] == name)
        assert tool["input_schema"]["properties"]["alarm"]["type"] == "boolean"
        assert "heads_up" in tool["input_schema"]["properties"]
    assert "alarm true" in persona("Momo")


def test_the_companion_does_not_read_the_list_out():
    text = persona("Momo")

    assert "close friend" in text
    assert "A greeting gets a greeting, not a report." in text
