import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/cutback.dart';
import 'blocker_repository.dart';

/// The user's plan for using the paused apps less, kept on the phone.
/// Tells its listeners when it begins, changes or ends.
class CutbackRepository extends ChangeNotifier {
  CutbackRepository({
    required SharedPreferences preferences,
    required BlockerRepository blockerRepository,
    DateTime Function() clock = DateTime.now,
  }) : _preferences = preferences,
       _blockerRepository = blockerRepository,
       _clock = clock;

  static const _key = 'cutback';

  final SharedPreferences _preferences;
  final BlockerRepository _blockerRepository;
  final DateTime Function() _clock;

  Cutback? get _cutback {
    final text = _preferences.getString(_key);
    if (text == null) return null;
    try {
      return Cutback.fromJson(jsonDecode(text));
    } on FormatException catch (error) {
      debugPrint('The cutback plan is unreadable: $error');
      return null;
    }
  }

  /// The plan as it stands today, or null when there is none.
  Future<CutbackPlan?> load() async {
    final cutback = _cutback;
    if (cutback == null) return null;
    return CutbackPlan.of(
      cutback,
      today: _clock(),
      minutesByDay: await _blockerRepository.dailyMinutes(cutback.start),
    );
  }

  /// Begins today: from [usual] minutes a day down to [target]. With
  /// [isGuess] the usual day is only what the user thinks it is.
  Future<void> start({
    required int usual,
    required int target,
    required bool isGuess,
  }) => _save(
    Cutback(start: _today, usual: usual, target: target, isGuess: isGuess),
  );

  /// Goes on from today's goal to another [target].
  Future<void> changeTarget(int target) async {
    final plan = await load();
    if (plan == null || plan.cutback.target == target) return;
    await _save(
      Cutback(
        start: _today,
        usual: plan.cutback.usual,
        from: plan.today.goal,
        target: target,
      ),
    );
  }

  Future<void> stop() async {
    await _preferences.remove(_key);
    notifyListeners();
  }

  DateTime get _today {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  Future<void> _save(Cutback cutback) async {
    await _preferences.setString(_key, jsonEncode(cutback.toJson()));
    notifyListeners();
  }
}
