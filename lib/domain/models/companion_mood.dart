/// How the companion feels about today. It never punishes: the worst mood is
/// sleepy, which only means nothing is planned.
enum CompanionMood { sleepy, waiting, happy, proud }

/// Whether the companion is asleep at [time]: from ten at night to six in
/// the morning. It keeps an early bedtime to set an example.
bool isBedtime(DateTime time) => time.hour >= 22 || time.hour < 6;

CompanionMood moodFor({required int done, required int total}) {
  if (total == 0) return CompanionMood.sleepy;
  if (done == 0) return CompanionMood.waiting;
  if (done < total) return CompanionMood.happy;
  return CompanionMood.proud;
}
