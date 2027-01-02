"""Short-lived tokens, one for each install.

The code inside the app is only good for asking for one of these. A token
names the install it was made for, so the day's requests can be counted for
it, and it stops working by itself.
"""

import base64
import binascii
import hashlib
import hmac
import time


class Sessions:
    def __init__(self, secret: bytes, lifetime_seconds: int, now=time.time):
        self._secret = secret
        self._lifetime = lifetime_seconds
        self._now = now

    def issue(self, install: str) -> tuple[str, int]:
        """A token for [install], and the seconds it is good for."""
        body = f"{install}.{int(self._now()) + self._lifetime}".encode()
        token = f"{_text(body)}.{_text(self._sign(body))}"
        return token, self._lifetime

    def install_of(self, token: str) -> str | None:
        """The install [token] was made for; None when it is not one of
        ours or is too old."""
        head, _, tail = token.partition(".")
        try:
            body, signature = _bytes(head), _bytes(tail)
        except (binascii.Error, ValueError):
            return None
        if not hmac.compare_digest(signature, self._sign(body)):
            return None
        install, _, expires = body.decode().rpartition(".")
        return install if int(expires) > self._now() else None

    def _sign(self, body: bytes) -> bytes:
        return hmac.new(self._secret, b"session:" + body, hashlib.sha256).digest()


def _text(raw: bytes) -> str:
    return base64.urlsafe_b64encode(raw).decode().rstrip("=")


def _bytes(text: str) -> bytes:
    return base64.b64decode(
        text.encode("ascii") + b"=" * (-len(text) % 4), altchars=b"-_", validate=True
    )
