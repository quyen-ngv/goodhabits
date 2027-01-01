import 'dart:io';

/// Whether this phone keeps ringing until an alarm is turned off. An iPhone
/// learnt it with iOS 26; before that an alarm is a few notifications in a
/// row.
bool get canRingAlarms {
  if (!Platform.isIOS) return true;
  // "Version 18.1 (Build 22B83)"
  final version = RegExp(r'\d+').firstMatch(Platform.operatingSystemVersion);
  return (int.tryParse(version?[0] ?? '') ?? 0) >= 26;
}
