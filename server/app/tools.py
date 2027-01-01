"""The tools the companion can use.

Every tool runs on the user's device today: the server only describes them
to the model and hands the calls back to the app. To add one, describe it
here and teach the app to run it; older apps simply never see it, because
each request lists the tool names that app can run.

When data moves to the server, give a tool a server-side runner in
`app/assistant.py` instead and stop sending its calls to the app.
"""

from typing import Any

_HHMM = {"type": "string", "description": "24-hour HH:MM"}
_DATE = {"type": "string", "description": "YYYY-MM-DD"}
_ALARM = {
    "type": "boolean",
    "description": "true: the phone rings at reminder_time like an alarm "
    "clock until it is turned off, instead of a quiet reminder",
}
_HEADS_UP = {
    "type": "string",
    "description": "Your own short message, sent 15 minutes before a to-do "
    "with a reminder_time: one warm sentence in their language that names "
    "the thing. No clock time and no day in it",
}
EXPENSE_CATEGORIES = [
    "food",
    "transport",
    "shopping",
    "bills",
    "fun",
    "health",
    "other",
]


def _tool(
    name: str,
    description: str,
    properties: dict[str, Any],
    required: list[str],
) -> dict[str, Any]:
    return {
        "name": name,
        "description": description,
        "input_schema": {
            "type": "object",
            "properties": properties,
            "required": required,
            "additionalProperties": False,
        },
    }


TOOLS: list[dict[str, Any]] = [
    # To-dos and habits.
    _tool(
        "add_task",
        'Add an item to the list. Use kind "habit" for something to do every '
        'day and "todo" for something to do once. reminder_time is optional, '
        "a daily reminder; with alarm it rings. For a to-do meant for a later day (tomorrow, the "
        "3rd), send date: it then waits until that day and shows on it in "
        "the calendar.",
        {
            "title": {"type": "string", "description": "Short title"},
            "kind": {"type": "string", "enum": ["todo", "habit"]},
            "reminder_time": _HHMM,
            "alarm": _ALARM,
            "heads_up": _HEADS_UP,
            "date": {
                "type": "string",
                "description": "YYYY-MM-DD, only for a to-do for a later day",
            },
        },
        ["title", "kind"],
    ),
    _tool(
        "update_task",
        "Change an item of the list. Send only what changes. An empty "
        "reminder_time removes the reminder. date moves a to-do to that "
        "day; an empty date makes it a plain open to-do again.",
        {
            "task_id": {"type": "integer"},
            "title": {"type": "string"},
            "kind": {"type": "string", "enum": ["todo", "habit"]},
            "reminder_time": _HHMM,
            "alarm": _ALARM,
            "heads_up": _HEADS_UP,
            "date": {"type": "string", "description": "YYYY-MM-DD or empty"},
        },
        ["task_id"],
    ),
    _tool(
        "set_task_done",
        "Tick an item of today's list as done, or untick it.",
        {"task_id": {"type": "integer"}, "done": {"type": "boolean"}},
        ["task_id", "done"],
    ),
    _tool(
        "delete_task",
        "Remove an item from the list for good.",
        {"task_id": {"type": "integer"}},
        ["task_id"],
    ),
    # Notes.
    _tool(
        "add_note",
        "Save a quick note for the person to read later.",
        {"text": {"type": "string"}},
        ["text"],
    ),
    _tool(
        "list_notes",
        "Read the person's notes, newest first, with their ids.",
        {"limit": {"type": "integer", "description": "At most this many"}},
        [],
    ),
    _tool(
        "update_note",
        "Replace the text of a note.",
        {"note_id": {"type": "integer"}, "text": {"type": "string"}},
        ["note_id", "text"],
    ),
    _tool(
        "delete_note",
        "Delete a note for good.",
        {"note_id": {"type": "integer"}},
        ["note_id"],
    ),
    # Spending.
    _tool(
        "add_expense",
        "Save something the person spent. amount is a plain number in their "
        "own currency (45000, not 45k). date defaults to today.",
        {
            "amount": {"type": "number"},
            "note": {"type": "string", "description": "What it was for"},
            "category": {"type": "string", "enum": EXPENSE_CATEGORIES},
            "date": _DATE,
        },
        ["amount", "note", "category"],
    ),
    _tool(
        "list_expenses",
        "Read what the person spent between two dates (both included), with "
        "ids, the total and the total per category. Defaults to this month.",
        {"from_date": _DATE, "to_date": _DATE},
        [],
    ),
    _tool(
        "update_expense",
        "Change a saved expense. Send only what changes.",
        {
            "expense_id": {"type": "integer"},
            "amount": {"type": "number"},
            "note": {"type": "string"},
            "category": {"type": "string", "enum": EXPENSE_CATEGORIES},
            "date": _DATE,
        },
        ["expense_id"],
    ),
    _tool(
        "delete_expense",
        "Delete a saved expense for good.",
        {"expense_id": {"type": "integer"}},
        ["expense_id"],
    ),
    # What the companion knows about the person.
    _tool(
        "remember",
        "Keep one lasting fact about the person, in a short sentence.",
        {"fact": {"type": "string"}},
        ["fact"],
    ),
    _tool(
        "forget",
        "Drop something remembered earlier. memory_id is shown with each "
        "memory in the current state.",
        {"memory_id": {"type": "integer"}},
        ["memory_id"],
    ),
    # Days to remember: memorial days, birthdays, appointments.
    _tool(
        "add_event",
        "Put a day to remember on their calendar: a memorial day (giỗ), a "
        "birthday, an anniversary, an appointment. The phone reminds them "
        "ahead of it and on the day. calendar is \"lunar\" when they give a "
        "date of the Vietnamese lunar calendar (âm lịch), which the phone "
        "converts itself, so send the lunar day and month as they said them "
        "and never convert. repeats_yearly defaults to true for lunar and "
        "false for solar. Leave year out unless they named one. time is "
        "optional.",
        {
            "title": {"type": "string", "description": "Short title"},
            "calendar": {"type": "string", "enum": ["solar", "lunar"]},
            "day": {"type": "integer"},
            "month": {"type": "integer"},
            "year": {"type": "integer"},
            "repeats_yearly": {"type": "boolean"},
            "remind_days_before": {
                "type": "integer",
                "description": "0 to 30, default 3; 0 is only on the day",
            },
            "time": _HHMM,
        },
        ["title", "calendar", "day", "month"],
    ),
    _tool(
        "list_events",
        "List the days to remember of the next year, soonest first, with "
        "their ids and the solar date each falls on.",
        {},
        [],
    ),
    _tool(
        "delete_event",
        "Take a day to remember off the calendar. To change one, delete it "
        "and add it again.",
        {"event_id": {"type": "integer"}},
        ["event_id"],
    ),
    # Looking back.
    _tool(
        "get_history",
        "Look back over the last days: per day, which items were finished, "
        "how far the plant grew, how often a blocked app was skipped or "
        "opened, and what was spent.",
        {"days": {"type": "integer", "description": "1 to 60, default 7"}},
        [],
    ),
]

TOOL_NAMES = frozenset(tool["name"] for tool in TOOLS)


def tools_for(client_tools: list[str]) -> list[dict[str, Any]]:
    """The tools to offer: those this build of the app says it can run."""
    known = set(client_tools)
    return [tool for tool in TOOLS if tool["name"] in known]
