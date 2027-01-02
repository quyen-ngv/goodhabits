# Companion assistant server

The AI behind the companion's chat. It holds the Claude credentials, the
companion's persona and the list of tools; the app holds the conversation and
all of the user's data.

## How one answer works

1. The app posts the conversation, the current state of the day and the names
   of the tools it can run to `POST /v1/chat`.
2. The server asks Claude and returns one assistant turn.
3. If the turn has `tool_calls`, the app runs them against its own database,
   appends the turn (`content`, unchanged) and one user message with the
   `tool_result` blocks to the conversation, and posts again.
4. When `tool_calls` is empty, `text` is the answer to show.

Nothing about the user is stored here. Logs carry token counts and timing,
never message text.

## Run it

```bash
cd server
python -m venv .venv
.venv/Scripts/pip install -r requirements.txt     # Linux/macOS: .venv/bin/pip
cp .env.example .env                              # then set COMPANION_APP_TOKEN
ant auth login                                    # or set ANTHROPIC_API_KEY in .env
.venv/Scripts/uvicorn app.main:app --host 0.0.0.0 --port 8787
```

The `ant` CLI: https://platform.claude.com/docs/en/cli-sdks-libraries/cli/quickstart

In the app: Settings → AI companion → server address `http://<this machine>:8787`.

Tests: `.venv/Scripts/pip install -r requirements-dev.txt` then
`.venv/Scripts/python -m pytest`.

## Settings (`.env`)

| Name | Default | Meaning |
|------|---------|---------|
| `COMPANION_APP_TOKEN` | none | Required. The code an app sends to get a token; see "Who can call it". |
| `COMPANION_SESSION_SECONDS` | `21600` | How long a token is good for. |
| `COMPANION_DAILY_SESSIONS_PER_ADDRESS` | `300` | Tokens one address may ask for in a day. |
| `COMPANION_ACCEPT_SHARED_CODE` | `false` | Let builds from before there were tokens in with the code alone. |
| `COMPANION_STATE_PATH` | `state.db` | The SQLite file with the day's counts (`/data/state.db` in the container). |
| `COMPANION_DAILY_BUDGET_USD` | `5` | What the model may cost in a day (UTC), everybody together. `0`: no limit. |
| `COMPANION_MONTHLY_BUDGET_PER_USER_USD` | `1` | What the model may cost for one person in a month (UTC). `0`: no limit. |
| `COMPANION_PRICE_INPUT`, `_OUTPUT`, `_CACHE_READ`, `_CACHE_WRITE` | `0.10`, `0.50`, `0.01`, `0.125` | US dollars for a million tokens of the model. Check them against Anthropic's price list, and change them with `COMPANION_MODEL`. |
| `COMPANION_REVENUECAT_SECRET_KEY` | none | RevenueCat's secret key (`sk_...`), to check who has paid. Empty: nobody is checked and every address gets the Pro allowance, for a developer's machine only. |
| `COMPANION_REVENUECAT_ENTITLEMENT` | `pro` | The entitlement that means "paid". |
| `COMPANION_PRO_DAILY_REQUESTS` | `400` | Requests a day for an install that has paid. One chat message is up to five. |
| `COMPANION_FREE_DAILY_REQUESTS` | `60` | Requests a day for one install that has not paid (the free trial). `0` makes the assistant Pro only. |
| `COMPANION_FREE_DAILY_REQUESTS_PER_ADDRESS` | `300` | Requests a day for all such installs at one address. Phones on one mobile network often share one. |
| `COMPANION_PLAN_CACHE_SECONDS` | `300` | How long an answer from RevenueCat is trusted. |
| `COMPANION_MODEL` | `claude-haiku-5-5` | Model that answers. |
| `COMPANION_EFFORT` | `low` | How hard the model thinks: `low` to `max`. |
| `COMPANION_MAX_TOKENS` | `1024` | Ceiling for one turn, thinking included. |
| `COMPANION_FALLBACKS` | `false` | Let the API retry on another model if this one declines. Claude Haiku 5.5 has no such fallback. |
| `COMPANION_MAX_MESSAGES` | `20` | Longest conversation accepted. |
| `COMPANION_MAX_MESSAGE_CHARS` | `600` | Longest message a person can send. |
| `COMPANION_MAX_REPLY_CHARS` | `1200` | Longest earlier answer sent back as text. |
| `COMPANION_MAX_CONTEXT_CHARS` | `6000` | Longest state of the day. |
| `COMPANION_MAX_TOOL_RESULT_CHARS` | `3000` | Longest report of one tool. |

Claude Opus 5.6 needs 30-day data retention on the Anthropic account.

## Who can call it

`POST /v1/session` takes the header `Authorization: Bearer <code>`, where
the code is `COMPANION_APP_TOKEN` in the server's environment, and a random
`install` name of 32 hex digits. It answers with a `token` for that install
and `expires_in` seconds. Every other route under `/v1` takes only such a
token. A call without the right one gets 401, and a server with no code set
answers 503 to everyone. `/healthz` and the legal pages are open. The app
asks for its token by itself; it gets the code when it is built:

```bash
flutter build apk --dart-define=ASSISTANT_BASE_URL=https://<host>/companion \
  --dart-define=ASSISTANT_ACCESS_CODE=<code>
```

The code sits inside the app, so someone who takes the APK apart can read
it and ask for tokens: change it (server and a new build) if it leaks. Only
app attestation (Play Integrity, App Attest) can tell a real app from such a
caller; until then the limits below bound what it costs. What else keeps the
server a friend for the day and not a free model:

- **Scope**: the persona in `app/prompts.py` keeps to everyday life and turns
  down code, homework and other long or technical work.
- **Injection**: the persona is the only text with authority. The state of
  the day is fenced in `<device_state>` and, like notes and tool results, is
  read as information. The tools are the fixed list in `app/tools.py`; a
  caller cannot add one. No secret is in any prompt.
- **Size**: the limits above are checked on every request (413 when over),
  the chat takes no pictures or files, and `COMPANION_MAX_TOKENS` bounds
  each answer. The app clips to the same numbers before sending
  (`AssistantLimits` in `lib/data/services/assistant_service.dart`): change
  both together.
- **Rate**: a daily allowance, in `app/access.py`. The app has no accounts,
  so it sends the id RevenueCat gave the install as `X-Companion-User`, and
  the server asks RevenueCat whether that id has paid. A paying id gets
  `COMPANION_PRO_DAILY_REQUESTS`; everyone else gets
  `COMPANION_FREE_DAILY_REQUESTS` by install, and no more than
  `COMPANION_FREE_DAILY_REQUESTS_PER_ADDRESS` for all at one address, so
  made-up installs win little.
  Over the allowance is 429. Every counted answer carries what is left in
  `X-Credits-Left` and `X-Credits-Limit`, and `GET /v1/allowance` says it
  without counting (the app calls these credits). Counts are kept in
  the state file, under a keyed hash instead of the id or address, and are
  removed with the first request of the next day. Behind a proxy start uvicorn with `--proxy-headers` and
  `--forwarded-allow-ips` so the address is the caller's and not the
  proxy's.
- **Cost**: each answer's tokens are priced and added up. A person who has
  cost `COMPANION_MONTHLY_BUDGET_PER_USER_USD` this month gets 429 until the
  next one begins (UTC); the sum is kept like the counts, under a hash, and
  counted by paying id or by install. Past
  `COMPANION_DAILY_BUDGET_USD` the server answers 503 until midnight UTC and
  logs an error. It is counted after each answer, so a few that run at the
  same moment can go slightly over. Still put a monthly spend limit on the
  API key's workspace.

### Updating a server that already has users

Builds from before there were tokens send the code itself and get 401 from
this version. Set `COMPANION_ACCEPT_SHARED_CODE=true` until they are gone,
then take it out. New builds also work with an older server: where
`/v1/session` answers 404 they send the code.

A prompt cannot be made impossible to talk around; the size, rate and spend
limits are what bound the damage when someone manages it.

## Where things live

| File | What it holds |
|------|---------------|
| `app/prompts.py` | Who the companion is and how it behaves. |
| `app/tools.py` | Every tool the model can call. |
| `app/assistant.py` | The call to Claude. |
| `app/access.py` | Who has paid, the day's allowances and the budget. |
| `app/sessions.py` | The tokens. |
| `app/ledger.py` | The state file. |
| `app/schemas.py` | The request and response the app sees. |
| `app/main.py` | Routes, the limits on a request, error answers. |

## Growing it

- **A new tool**: describe it in `app/tools.py`, then teach the app to run it
  and to list its name in `tools`. Older apps never see it.
- **Data on the server**: give the tool a runner here, run it inside
  `Assistant.reply` and loop until the turn has no calls left for the app.
  The contract with the app stays the same.
- **Real accounts**: there is no sign-in, only one code shared by every
  copy of the app, so the size limits and the rate limit in front of the
  server are what bounds the cost. With accounts,
  add a per-user limit.

## Other endpoints

- `POST /v1/compact` — closes one day of chat. Body: `day`, `language`,
  `companion_name`, `transcript` (the day's lines) and `memories` (what the
  app remembers so far, each with its `id`, `fact` and `date`). Answer:
  `summary` (a short recap of the day), `remember` (new facts) and `forget`
  (ids of memories the day proved wrong). Ids that were not sent are dropped.
- `POST /v1/receipt` — reads a photo of a bill. Body: `image_base64`,
  `media_type`, `language`, `currency`, `today`. Answer: `found`, `amount`,
  `note`, `category`, `date`. A photo over `max_image_chars` gets a 413.

An answer from the model that is cut short or is not the asked JSON gets a
502 with the code `model_error`.
