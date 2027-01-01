/// What has to be done before a ringing alarm goes quiet. The user picks
/// one for each alarm; the easy ones need no reading and no sums.
enum AlarmMission {
  /// Keep one large button pressed for a few seconds.
  hold,

  /// Shake the phone a number of times.
  shake,

  /// Walk a number of steps.
  steps,

  /// Tap the picture that matches the one shown: no numbers, no words.
  match,

  /// Sums with one-digit numbers.
  mathEasy,

  /// Sums with two-digit numbers and small products.
  mathMedium,

  /// Rows of numbers to continue and products with a remainder.
  mathHard,

  /// Scan a barcode or QR code chosen beforehand, such as the toothpaste.
  scan;

  /// What an alarm asks for until the user chooses otherwise.
  static const standard = AlarmMission.match;

  /// The mission stored under [name], or null for a name that is none.
  static AlarmMission? named(String? name) =>
      name == null ? null : values.asNameMap()[name];

  bool get isMath => switch (this) {
    mathEasy || mathMedium || mathHard => true,
    _ => false,
  };

  /// Whether it is answered by choosing among options, so it can be got
  /// wrong.
  bool get hasRounds => isMath || this == match;

  /// Whether it needs something the phone may not have or may not be
  /// allowed to use: a motion sensor, the camera.
  bool get needsHardware => this == shake || this == steps || this == scan;
}

/// How many right answers, shakes or steps quiet an alarm.
abstract final class AlarmGoal {
  static const rounds = 3;
  static const shakes = 20;
  static const steps = 15;
  static const holdSeconds = 3;

  /// Wrong answers in a row after which the next question is easier.
  static const wrongsToEase = 2;

  static int of(AlarmMission mission) => switch (mission) {
    AlarmMission.shake => shakes,
    AlarmMission.steps => steps,
    AlarmMission.hold || AlarmMission.scan => 1,
    _ => rounds,
  };
}
