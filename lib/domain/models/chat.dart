import 'package:flutter/foundation.dart';

enum ChatRole { user, companion }

/// Something the companion did while answering, shown as a small card
/// under its message.
enum ChatActionKind {
  taskAdded,
  taskDone,
  noteAdded,
  expenseAdded,

  /// Something that was there got changed or removed.
  updated,
  deleted,
  remembered,
  forgot,

  /// A day to remember was put on the calendar.
  eventAdded,
}

@immutable
class ChatAction {
  const ChatAction(this.kind, this.label);

  final ChatActionKind kind;

  /// What it was about: the title of the task, the note's text, the
  /// expense, the fact.
  final String label;

  Map<String, Object?> toJson() => {'kind': kind.name, 'label': label};

  static ChatAction? fromJson(Map<String, Object?> json) {
    final kind = ChatActionKind.values.asNameMap()[json['kind']];
    final label = json['label'];
    return kind == null || label is! String ? null : ChatAction(kind, label);
  }
}

@immutable
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.actions = const [],
    this.offerTask,
    this.isError = false,
    this.isLimit = false,
  });

  final ChatRole role;
  final String text;
  final List<ChatAction> actions;

  /// A title the user can turn into a to-do with one tap, when the
  /// companion could not do it by itself.
  final String? offerTask;

  /// Whether the companion failed to answer. Such messages are not kept.
  final bool isError;

  /// Whether it failed because the day's answers are used up.
  final bool isLimit;

  Map<String, Object?> toJson() => {
    'role': role.name,
    'text': text,
    if (actions.isNotEmpty)
      'actions': [for (final action in actions) action.toJson()],
  };

  static ChatMessage? fromJson(Map<String, Object?> json) {
    final role = ChatRole.values.asNameMap()[json['role']];
    final text = json['text'];
    if (role == null || text is! String) return null;
    final actions = json['actions'];
    return ChatMessage(
      role: role,
      text: text,
      actions: [
        if (actions is List)
          for (final action in actions)
            if (action is Map<String, Object?>) ?ChatAction.fromJson(action),
      ],
    );
  }
}

/// A ready-made thing to say to the companion.
enum ChatStarter { planDay, urge, cheer }
