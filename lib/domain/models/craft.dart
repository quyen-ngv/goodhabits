import 'dart:math';

import 'package:flutter/foundation.dart';

/// The things the companion can make, by number: every kind in every wool.
/// The names live with the translations.
abstract final class CraftBook {
  static const kinds = 20;
  static const wools = 4;
  static const things = kinds * wools;

  static int kindOf(int thing) => thing ~/ wools;
  static int woolOf(int thing) => thing % wools;
}

/// What the companion has made during focus sessions, and the thing it is
/// in the middle of. Nothing on the shelf is ever taken away.
@immutable
class CraftShelf {
  const CraftShelf({this.made = const {}, this.current, this.carried = 0});

  /// A thing that was put down is never quite finished.
  static const _mostCarried = 0.99;

  /// How many times each thing was finished.
  final Map<int, int> made;

  /// The thing being made, or put down half done.
  final int? current;

  /// How much of [current] was done in sessions that stopped early, 0 to 1.
  final double carried;

  /// A session starts: the half-done thing is picked up again, else a new
  /// one is begun, something not made yet before something known.
  CraftShelf started(Random random) {
    if (current != null) return this;
    final fresh = [
      for (var thing = 0; thing < CraftBook.things; thing++)
        if (!made.containsKey(thing)) thing,
    ];
    return CraftShelf(
      made: made,
      current: fresh.isEmpty
          ? random.nextInt(CraftBook.things)
          : fresh[random.nextInt(fresh.length)],
    );
  }

  /// The session stopped at [sessionProgress]: the thing stays as it is.
  CraftShelf stopped(double sessionProgress) => current == null
      ? this
      : CraftShelf(
          made: made,
          current: current,
          carried: min(progress(sessionProgress), _mostCarried),
        );

  /// The session ran to its end, and so the thing is finished.
  CraftShelf finished() {
    final thing = current;
    if (thing == null) return this;
    return CraftShelf(made: {...made, thing: (made[thing] ?? 0) + 1});
  }

  /// How far [current] is, with the session at [sessionProgress].
  double progress(double sessionProgress) =>
      carried + (1 - carried) * sessionProgress.clamp(0.0, 1.0);

  Map<String, Object?> toJson() => {
    'made': {for (final entry in made.entries) '${entry.key}': entry.value},
    'current': current,
    'carried': carried,
  };

  /// Reads what [toJson] wrote; anything unreadable counts as not there.
  factory CraftShelf.fromJson(Map<String, Object?> json) {
    int? thing(Object? value) =>
        value is int && value >= 0 && value < CraftBook.things ? value : null;
    final made = json['made'];
    final current = thing(json['current']);
    final carried = json['carried'];
    return CraftShelf(
      made: {
        if (made is Map)
          for (final entry in made.entries)
            if (entry.value case final int count when count > 0)
              ?thing(int.tryParse('${entry.key}')): count,
      },
      current: current,
      carried: current != null && carried is num
          ? carried.toDouble().clamp(0.0, _mostCarried)
          : 0,
    );
  }
}
