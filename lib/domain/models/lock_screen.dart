import 'package:flutter/foundation.dart';

/// Something on one day of the week shown on the lock screen.
@immutable
class LockChip {
  const LockChip({required this.title, this.time, this.isHabit = false});

  final String title;

  /// When it is, already written out; null for any time of the day.
  final String? time;

  /// A habit has another colour than what happens once.
  final bool isHabit;

  @override
  String toString() => '$time|$title|$isHabit';
}

@immutable
class LockDay {
  const LockDay({required this.day, this.chips = const []});

  final DateTime day;
  final List<LockChip> chips;

  @override
  String toString() => '${day.toIso8601String()}$chips';
}

/// An app that is kept shut.
@immutable
class LockApp {
  const LockApp({required this.name, this.icon});

  final String name;

  /// Its icon as a PNG, where the system shows it to us.
  final Uint8List? icon;
}

/// Everything the picture for the lock screen says about [day].
@immutable
class LockContent {
  const LockContent({
    required this.day,
    required this.week,
    this.todos = const [],
    this.more = 0,
    this.apps = const [],
    this.hiddenApps = 0,
  });

  /// How many lines, chips in a day and apps there is room for.
  static const maxTodos = 4;
  static const maxChips = 4;
  static const maxApps = 6;

  final DateTime day;

  /// What is still to do that day, in the order of the list at home.
  final List<LockChip> todos;

  /// How many more there are than [todos] has room for.
  final int more;

  /// Monday to Sunday.
  final List<LockDay> week;

  /// The apps kept shut, as many as there is room for.
  final List<LockApp> apps;

  /// How many more are kept shut. On iOS that is all of them: the system
  /// does not say which apps they are.
  final int hiddenApps;

  /// Two contents with the same words have the same picture.
  String get signature =>
      '$day$todos$more$week${[for (final app in apps) app.name]}$hiddenApps';
}
