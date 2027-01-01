import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/craft.dart';

/// Keeps what the companion makes during focus sessions on the phone.
class CraftRepository {
  CraftRepository({required SharedPreferences preferences, Random? random})
    : _preferences = preferences,
      _random = random ?? Random();

  static const _key = 'craft_shelf';

  final SharedPreferences _preferences;
  final Random _random;

  CraftShelf get shelf {
    final stored = _preferences.getString(_key);
    if (stored == null) return const CraftShelf();
    try {
      return CraftShelf.fromJson(jsonDecode(stored) as Map<String, Object?>);
    } on Object catch (error) {
      debugPrint('The craft shelf could not be read: $error');
      return const CraftShelf();
    }
  }

  /// A new [shelf] can be read at once; writing it down takes a moment.
  void _save(CraftShelf next) {
    _preferences
        .setString(_key, jsonEncode(next.toJson()))
        .then(
          (_) {},
          onError: (Object error) =>
              debugPrint('The craft shelf was not saved: $error'),
        );
  }

  /// Picks up the half-done thing, or begins a new one.
  void start() => _save(shelf.started(_random));

  /// Puts the thing down, with the session at [sessionProgress].
  void stop(double sessionProgress) => _save(shelf.stopped(sessionProgress));

  /// Finishes the thing and tells which one it was.
  int? finish() {
    final before = shelf;
    _save(before.finished());
    return before.current;
  }
}
