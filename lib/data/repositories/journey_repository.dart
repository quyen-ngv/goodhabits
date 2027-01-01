import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/journey.dart';
import '../../domain/models/pet.dart';

/// Keeps the companion's trips, finds and character on the phone.
class JourneyRepository extends ChangeNotifier {
  JourneyRepository({
    required SharedPreferences preferences,
    DateTime Function() clock = DateTime.now,
    Random? random,
    CompanionKind Function()? kind,
    bool Function()? isResting,
  }) : _preferences = preferences,
       _clock = clock,
       _random = random ?? Random(),
       _kind = kind,
       _isResting = isResting;

  static const _key = 'journey';

  final SharedPreferences _preferences;
  final DateTime Function() _clock;
  final Random _random;
  final CompanionKind Function()? _kind;
  final bool Function()? _isResting;

  /// The shape the companion has, which some of its stories and its tastes
  /// come with.
  CompanionKind? get kind => _kind?.call();

  /// Whether the user is taking days off. The companion stays home too.
  bool get isResting => _isResting?.call() ?? false;

  Journey get journey {
    final stored = _preferences.getString(_key);
    if (stored == null) return const Journey();
    try {
      return Journey.fromJson(jsonDecode(stored) as Map<String, Object?>);
    } on Object catch (error) {
      debugPrint('The journey could not be read: $error');
      return const Journey();
    }
  }

  JourneyStatus get status => journey.statusAt(_clock());

  Future<void> _save(Journey next) async {
    await _preferences.setString(_key, jsonEncode(next.toJson()));
    notifyListeners();
  }

  /// The day's list is done: the companion sets off, if it is at home and
  /// has not been out today. On days off it stays in. Returns whether it
  /// left.
  Future<bool> depart() async {
    final before = journey;
    final now = _clock();
    if (isResting || !before.canLeave(now)) return false;
    await _save(before.departed(now, _random, kind: kind));
    return true;
  }

  /// One meal for the road. Returns whether there was room for it.
  Future<bool> feed() async {
    final before = journey;
    if (before.energy >= Journey.maxEnergy) return false;
    await _save(before.fed());
    return true;
  }

  /// The user has heard the story and answered its question, or not.
  Future<void> hear({int? answer}) =>
      _save(journey.heard(_clock(), answer: answer));

  /// The user has been told about [situation], one of
  /// [JourneyBook.situations].
  Future<void> tell(int situation) =>
      _save(journey.toldAbout(situation, _clock()));
}
