import 'package:shared_preferences/shared_preferences.dart';

/// What this device remembers about the free trial and the paid plan.
///
/// The trial is kept on the device: no account and no card are asked for.
/// Clearing the app's data starts it again; moving it to the server is a
/// later step.
class AccessRepository {
  AccessRepository(this._preferences);

  /// Days everything is open before a plan has to be chosen.
  static const trialDays = 3;

  static const _trialStartKey = 'plan_trial_start';
  static const _proKey = 'plan_pro';

  final SharedPreferences _preferences;

  DateTime? get trialStart {
    final millis = _preferences.getInt(_trialStartKey);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// Starts the trial at [now] unless it has started before.
  Future<void> startTrial(DateTime now) async {
    if (_preferences.containsKey(_trialStartKey)) return;
    await _preferences.setInt(_trialStartKey, now.millisecondsSinceEpoch);
  }

  /// The store's last answer, used while the store cannot be reached so a
  /// paying user is not locked out on a bad connection.
  bool get wasPro => _preferences.getBool(_proKey) ?? false;

  Future<void> setWasPro(bool isPro) => _preferences.setBool(_proKey, isPro);
}
