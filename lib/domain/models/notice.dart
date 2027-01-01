import 'package:flutter/foundation.dart';

/// What a notice in the app tells the user about.
enum NoticeKind {
  /// A paused app was taken off the list and put back: the waits doubled.
  dodge,

  /// Lines typed into the pinned notification were saved.
  quickImported,

  /// The chat model corrected lines the phone had read by itself.
  quickReviewed;

  static NoticeKind? byName(String? name) => values.asNameMap()[name];
}

/// One thing the app did or noticed, kept so the user can read it later.
@immutable
class Notice {
  const Notice({
    required this.kind,
    required this.at,
    this.label = '',
    this.count = 0,
    this.isRead = false,
  });

  final NoticeKind kind;
  final DateTime at;

  /// A name the notice is about, like the app's.
  final String label;

  /// A number the notice is about: lines saved, or how many times longer
  /// the wait is.
  final int count;
  final bool isRead;

  Notice read() =>
      Notice(kind: kind, at: at, label: label, count: count, isRead: true);

  Map<String, Object> toJson() => {
    'kind': kind.name,
    'at': at.millisecondsSinceEpoch,
    'label': label,
    'count': count,
    'read': isRead,
  };

  static Notice? fromJson(Map<String, dynamic> json) {
    final kind = NoticeKind.byName(json['kind'] as String?);
    final at = json['at'];
    if (kind == null || at is! int) return null;
    return Notice(
      kind: kind,
      at: DateTime.fromMillisecondsSinceEpoch(at),
      label: json['label'] as String? ?? '',
      count: json['count'] as int? ?? 0,
      isRead: json['read'] as bool? ?? false,
    );
  }
}
