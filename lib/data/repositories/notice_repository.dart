import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/notice.dart';

/// The notices shown on the notices screen, newest first, kept on the
/// device. Listeners hear about every change, so a badge can follow it.
class NoticeRepository extends ChangeNotifier {
  NoticeRepository(
    this._preferences, {
    DateTime Function() clock = DateTime.now,
  }) : _clock = clock;

  static const _key = 'notices';

  /// Older notices than this many are dropped.
  static const maxKept = 50;

  final SharedPreferences _preferences;
  final DateTime Function() _clock;

  List<Notice> get all {
    try {
      final list = jsonDecode(_preferences.getString(_key) ?? '[]') as List;
      return [
        for (final item in list)
          if (item is Map<String, dynamic>) ?Notice.fromJson(item),
      ];
    } on FormatException {
      return const [];
    }
  }

  int get unread => all.where((notice) => !notice.isRead).length;

  Future<void> add(NoticeKind kind, {String label = '', int count = 0}) =>
      _save([
        Notice(kind: kind, at: _clock(), label: label, count: count),
        ...all,
      ]);

  /// Marks [read] as seen. Two of one kind never come in the same
  /// millisecond.
  Future<void> markRead(Notice read) async {
    if (read.isRead) return;
    await _save([
      for (final notice in all)
        notice.kind == read.kind && notice.at == read.at
            ? notice.read()
            : notice,
    ]);
  }

  Future<void> markAllRead() async {
    final notices = all;
    if (notices.every((notice) => notice.isRead)) return;
    await _save([for (final notice in notices) notice.read()]);
  }

  Future<void> clear() => _save(const []);

  /// Puts [notices] back after a [clear], below any that came since.
  Future<void> restore(List<Notice> notices) => _save([...all, ...notices]);

  Future<void> _save(List<Notice> notices) async {
    await _preferences.setString(
      _key,
      jsonEncode([for (final notice in notices.take(maxKept)) notice.toJson()]),
    );
    notifyListeners();
  }
}
