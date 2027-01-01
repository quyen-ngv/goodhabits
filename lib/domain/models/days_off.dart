import 'package:flutter/foundation.dart';

import 'day.dart';

/// A few days off: while they last, the run of days stands still and the
/// companion rests at home. Days are kept as [dayKey]s, which sort by date.
@immutable
class DaysOff {
  const DaysOff(this.from, [this.until]);

  /// The day it began, and its last day; null while it still goes on.
  final String from;
  final String? until;

  bool covers(DateTime day) {
    final key = dayKey(day);
    final last = until;
    return key.compareTo(from) >= 0 &&
        (last == null || key.compareTo(last) <= 0);
  }

  /// How it is stored: 'from' while it goes on, 'from/until' once over.
  @override
  String toString() => until == null ? from : '$from/$until';

  /// Reads what [toString] wrote, or null for anything else.
  static DaysOff? parse(String text) {
    final parts = text.split('/');
    if (parts.length > 2) return null;
    if (parts.any((part) => DateTime.tryParse(part) == null)) return null;
    return DaysOff(parts.first, parts.length == 2 ? parts.last : null);
  }

  @override
  bool operator ==(Object other) =>
      other is DaysOff && other.from == from && other.until == until;

  @override
  int get hashCode => Object.hash(from, until);
}
