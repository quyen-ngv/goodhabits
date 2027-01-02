"""What has to outlive a restart: today's counts, today's spending, what each
caller cost this month and the secret that signs sessions. One small SQLite
file.

Nobody is named in it: callers are written down under a keyed hash, and the
rows of a day or a month are removed once it is over.
"""

import hashlib
import hmac
import secrets
import sqlite3
from contextlib import closing


class Ledger:
    def __init__(self, path: str = ":memory:"):
        # Every statement is short, so they all run on the event loop, one at
        # a time; which thread that loop is on does not matter.
        self._db = sqlite3.connect(
            path, isolation_level=None, timeout=5.0, check_same_thread=False
        )
        self._db.execute(
            "CREATE TABLE IF NOT EXISTS used "
            "(day TEXT, caller TEXT, n INTEGER NOT NULL, PRIMARY KEY (day, caller))"
        )
        self._db.execute(
            "CREATE TABLE IF NOT EXISTS spent (day TEXT PRIMARY KEY, usd REAL NOT NULL)"
        )
        self._db.execute(
            "CREATE TABLE IF NOT EXISTS spent_by "
            "(month TEXT, caller TEXT, usd REAL NOT NULL, PRIMARY KEY (month, caller))"
        )
        self._db.execute(
            "CREATE TABLE IF NOT EXISTS kept (name TEXT PRIMARY KEY, value TEXT NOT NULL)"
        )
        # Made once. Two workers starting together both read the one that won.
        self._db.execute(
            "INSERT OR IGNORE INTO kept VALUES ('secret', ?)", (secrets.token_hex(32),)
        )
        row = self._db.execute("SELECT value FROM kept WHERE name = 'secret'").fetchone()
        self.secret = bytes.fromhex(row[0])

    def close(self) -> None:
        self._db.close()

    def _hash(self, caller: str) -> str:
        return hmac.new(self.secret, caller.encode(), hashlib.sha256).hexdigest()

    def used(self, day: str, caller: str) -> int:
        row = self._db.execute(
            "SELECT n FROM used WHERE day = ? AND caller = ?", (day, self._hash(caller))
        ).fetchone()
        return row[0] if row else 0

    def take(self, day: str, limits: dict[str, int]) -> bool:
        """Counts one request under every caller in [limits], or under none
        of them when one has reached its limit."""
        with closing(self._db.cursor()) as cursor:
            cursor.execute("BEGIN IMMEDIATE")
            try:
                # Only the running day is ever asked about.
                cursor.execute("DELETE FROM used WHERE day < ?", (day,))
                cursor.execute("DELETE FROM spent WHERE day < ?", (day,))
                cursor.execute("DELETE FROM spent_by WHERE month < ?", (day[:7],))
                if any(self.used(day, key) >= limit for key, limit in limits.items()):
                    cursor.execute("COMMIT")
                    return False
                for key in limits:
                    cursor.execute(
                        "INSERT INTO used VALUES (?, ?, 1) "
                        "ON CONFLICT (day, caller) DO UPDATE SET n = n + 1",
                        (day, self._hash(key)),
                    )
                cursor.execute("COMMIT")
                return True
            except BaseException:
                cursor.execute("ROLLBACK")
                raise

    def spent(self, day: str) -> float:
        row = self._db.execute("SELECT usd FROM spent WHERE day = ?", (day,)).fetchone()
        return row[0] if row else 0.0

    def add_spent(self, day: str, usd: float) -> None:
        self._db.execute(
            "INSERT INTO spent VALUES (?, ?) "
            "ON CONFLICT (day) DO UPDATE SET usd = usd + excluded.usd",
            (day, usd),
        )

    def spent_by(self, month: str, caller: str) -> float:
        row = self._db.execute(
            "SELECT usd FROM spent_by WHERE month = ? AND caller = ?",
            (month, self._hash(caller)),
        ).fetchone()
        return row[0] if row else 0.0

    def add_spent_by(self, month: str, caller: str, usd: float) -> None:
        self._db.execute(
            "INSERT INTO spent_by VALUES (?, ?, ?) "
            "ON CONFLICT (month, caller) DO UPDATE SET usd = usd + excluded.usd",
            (month, self._hash(caller), usd),
        )
