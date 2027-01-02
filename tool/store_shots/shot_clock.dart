/// The time it is in the screenshots. `take.py` has the copy of the app it
/// draws ask this instead of `DateTime.now`.
abstract final class ShotClock {
  static DateTime time = DateTime(2027, 1, 23, 9, 41);

  static DateTime now() => time;
}
