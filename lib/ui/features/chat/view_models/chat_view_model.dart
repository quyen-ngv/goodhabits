import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/chat_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../data/services/assistant_service.dart';
import '../../../../domain/models/chat.dart';
import '../../../../domain/models/task.dart';

class ChatViewModel extends ChangeNotifier {
  ChatViewModel({
    required ChatRepository chatRepository,
    required TaskRepository taskRepository,
    required Future<void> Function() onListChanged,
  }) : _chatRepository = chatRepository,
       _taskRepository = taskRepository,
       _onListChanged = onListChanged {
    _messages = [..._chatRepository.history()];
    // Earlier days are folded into memories behind the scenes.
    unawaited(_chatRepository.compactEarlierDays());
  }

  /// The longest message that can be sent.
  static const maxMessageLength = AssistantLimits.messageChars;

  final ChatRepository _chatRepository;
  final TaskRepository _taskRepository;

  /// Called after the companion changed the list, so Home can show it.
  final Future<void> Function() _onListChanged;

  late List<ChatMessage> _messages;
  bool _isThinking = false;
  ChatMessage? _fresh;

  List<ChatMessage> get messages => _messages;

  /// The answer that just came in, which is written out letter by letter.
  ChatMessage? get freshReply => _fresh;

  /// The fresh answer has started to appear. It is written out only that
  /// once: opening the chat again shows it whole.
  void markReplyShown() => _fresh = null;

  /// Whether the companion is working on an answer.
  bool get isThinking => _isThinking;

  /// Whether the companion can hold a real conversation.
  bool get hasAssistant => _chatRepository.hasAssistant;

  /// What the companion said last, for the bubble on Home.
  String? get lastReply => _messages
      .where((message) => message.role == ChatRole.companion)
      .lastOrNull
      ?.text;

  Future<void> send(String text, {ChatStarter? starter}) async {
    // Dictated or pasted text can be longer than the field lets one type.
    final trimmed = AssistantLimits.clip(text.trim(), maxMessageLength);
    if (trimmed.isEmpty || _isThinking) return;
    // The app was left open over midnight: today starts a new conversation.
    if (_chatRepository.startNewChatIfNeeded()) {
      _messages = [];
      unawaited(_chatRepository.compactEarlierDays());
    }
    _fresh = null;
    _messages = [..._messages, ChatMessage(role: ChatRole.user, text: trimmed)];
    // Kept at once: what was written is not lost when the app is closed
    // while the answer is on its way.
    unawaited(_chatRepository.save(_messages));
    await _answer(starter: starter);
  }

  /// Asks for the answer to the last message.
  Future<void> _answer({ChatStarter? starter}) async {
    final request = ++_request;
    _isThinking = true;
    notifyListeners();
    final reply = await _chatRepository.answer(_messages, starter: starter);
    // What the companion did on the way is done, whoever still listens.
    if (reply.actions.isNotEmpty) await _onListChanged();
    // Stopped, or a newer question was asked meanwhile: this answer is
    // no longer wanted.
    if (request != _request) return;
    _messages = [..._messages, reply];
    _fresh = reply;
    _isThinking = false;
    notifyListeners();
    await _chatRepository.save(_messages);
  }

  /// Counts the questions asked, to tell a late answer from the current.
  int _request = 0;

  /// Stops waiting for the answer that is on its way.
  void stop() {
    if (!_isThinking) return;
    _request++;
    _isThinking = false;
    notifyListeners();
  }

  /// Whether the last question went unanswered and can be asked again:
  /// the answer failed (not for the day's limit), or waiting was stopped.
  bool get canRetry {
    if (_isThinking || _messages.isEmpty) return false;
    final last = _messages.last;
    if (last.role == ChatRole.user) return true;
    return last.isError &&
        !last.isLimit &&
        _messages.length > 1 &&
        _messages[_messages.length - 2].role == ChatRole.user;
  }

  /// Asks the unanswered question again.
  Future<void> retry() async {
    if (!canRetry) return;
    if (_messages.last.role != ChatRole.user) {
      _messages = _messages.sublist(0, _messages.length - 1);
    }
    _fresh = null;
    await _answer();
  }

  /// Turns the offer of [message] into a to-do.
  Future<void> acceptOffer(ChatMessage message) async {
    final title = message.offerTask;
    final index = _messages.indexOf(message);
    if (title == null || index < 0) return;
    await _taskRepository.add(title: title, kind: TaskKind.todo);
    _messages = [..._messages]
      ..[index] = ChatMessage(
        role: message.role,
        text: message.text,
        actions: [ChatAction(ChatActionKind.taskAdded, title)],
      );
    notifyListeners();
    await _onListChanged();
    await _chatRepository.save(_messages);
  }

  /// The chats that are over, newest first.
  List<OldChat> oldChats() => _chatRepository.oldChats();

  /// Starts a new chat when the one shown is over. Called when the chat
  /// comes into view, so a new one is there without anything being sent.
  void refresh() {
    if (_isThinking || !_chatRepository.startNewChatIfNeeded()) return;
    _messages = [];
    _fresh = null;
    notifyListeners();
    unawaited(_chatRepository.compactEarlierDays());
  }
}
