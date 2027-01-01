/// A short message in the companion's voice, sent before something is due.
typedef HeadsUp = ({String title, String body});

/// How long before a to-do the companion writes.
const headsUpLead = Duration(minutes: 15);

/// When to write about a to-do due at [due], or null for never: a message
/// early in the morning or late at night would be a nuisance, and one before
/// an alarm that wakes somebody would wake them first.
DateTime? headsUpAt(DateTime due, {required bool isAlarm}) {
  final at = due.subtract(headsUpLead);
  final minutes = at.hour * 60 + at.minute;
  final opens = (isAlarm ? 9 : 8) * 60;
  const closes = 22 * 60 + 30;
  return minutes < opens || minutes > closes ? null : at;
}
