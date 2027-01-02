import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/blocking.dart';
import '../../domain/models/chat.dart';
import '../../domain/models/day.dart';
import '../../domain/models/event.dart';
import '../../domain/models/expense.dart';
import '../../domain/models/level.dart';
import '../../domain/models/lunar.dart';
import '../../domain/models/note.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/plant.dart';
import '../../domain/models/quote.dart';
import '../../domain/models/schedule.dart';
import '../../domain/models/task.dart';
import '../../l10n/app_localizations.dart';
import '../services/assistant_service.dart';
import 'event_repository.dart';
import 'expense_repository.dart';
import 'garden_repository.dart';
import 'memory_repository.dart';
import 'note_repository.dart';
import 'quick_entry_repository.dart';
import 'task_repository.dart';

/// A chat that is over: when it was last written in, how it began, a recap
/// of it when one was written, and what was said when that was kept.
typedef OldChat = ({
  String day,
  DateTime? at,
  String title,
  String summary,
  List<ChatMessage> messages,
});

/// The conversation with the companion.
///
/// With a model to talk to, the companion answers freely and can read and
/// change the list, the notes, the spending and what it remembers. Without one it still answers the ready-made starters
/// from what is stored on the device, and offers to turn anything else
/// into a to-do.
class ChatRepository {
  ChatRepository({
    required SharedPreferences preferences,
    required AssistantService assistantService,
    required TaskRepository taskRepository,
    required NoteRepository noteRepository,
    required GardenRepository gardenRepository,
    required ExpenseRepository expenseRepository,
    required MemoryRepository memoryRepository,
    EventRepository? eventRepository,
    QuickEntryRepository? quickEntryRepository,
    Future<InterceptCounts> Function(DateTime day)? interceptCounts,
    Future<Pet> Function(DateTime today)? pet,
    Currency Function()? currency,
    required AppLocalizations Function() l10n,
    required String Function() companionName,
    String Function()? character,
    DateTime Function() clock = DateTime.now,
  }) : _preferences = preferences,
       _assistantService = assistantService,
       _taskRepository = taskRepository,
       _noteRepository = noteRepository,
       _gardenRepository = gardenRepository,
       _expenseRepository = expenseRepository,
       _memoryRepository = memoryRepository,
       _eventRepository = eventRepository,
       _interceptCounts = interceptCounts,
       _pet = pet,
       _currency = currency,
       _quickEntryRepository = quickEntryRepository,
       _l10n = l10n,
       _companionName = companionName,
       _character = character,
       _clock = clock;

  static const _historyKey = 'chat_history';

  /// The day the stored conversation belongs to.
  static const _dayKey = 'chat_day';

  /// When the stored conversation was last written in, in milliseconds.
  static const _lastAtKey = 'chat_last_at';

  /// A chat left alone this long is over: the next message starts a new
  /// one. Long enough to come back to after a meal or a meeting, short
  /// enough that morning and evening are two chats.
  static const idleLimit = Duration(hours: 4);

  /// A chat that runs past midnight goes on while it is being held.
  static const _overnightGrace = Duration(hours: 1);

  /// Conversations of earlier days that still wait to be folded into a
  /// recap and memories.
  static const _pendingKey = 'chat_pending';

  /// A few sentences about each of the last days' conversations.
  static const _recapsKey = 'chat_recaps';

  /// What was said on earlier days, kept to be read again.
  static const _archiveKey = 'chat_archive';
  static const _maxArchived = 30;

  /// Earlier days kept waiting when the model cannot be reached.
  static const _maxPending = 5;
  static const _maxRecapsKept = 30;

  /// Recaps the model is shown with each message.
  static const _maxRecapsSent = 3;

  /// Messages kept on the device.
  static const _maxStored = 60;

  /// Messages the model is shown again with each new one.
  static const _maxSent = 12;
  static const _maxTitleLength = 80;

  /// Expenses one answer to the model lists one by one.
  static const _maxListedExpenses = 100;

  final SharedPreferences _preferences;
  final AssistantService _assistantService;
  final TaskRepository _taskRepository;
  final NoteRepository _noteRepository;
  final GardenRepository _gardenRepository;
  final ExpenseRepository _expenseRepository;
  final MemoryRepository _memoryRepository;

  /// The days to remember; without it the calendar tools are not offered.
  final EventRepository? _eventRepository;

  /// How often blocked apps were skipped and opened on a day, if known.
  final Future<InterceptCounts> Function(DateTime day)? _interceptCounts;

  /// The companion, which knows today's mission.
  final Future<Pet> Function(DateTime today)? _pet;

  /// What the companion has become and where it is, in plain English.
  final String Function()? _character;

  /// The currency amounts are shown in, when the user has chosen one.
  final Currency Function()? _currency;

  /// Reads "spend 300k lunch" and "todo call mum 9am" without a server.
  final QuickEntryRepository? _quickEntryRepository;
  final AppLocalizations Function() _l10n;
  final String Function() _companionName;
  final DateTime Function() _clock;

  /// Whether the companion can hold a real conversation.
  bool get hasAssistant => _assistantService.isAvailable;

  /// The conversation being held. A new one starts by itself once the old
  /// one is over; that one is set aside for [compactEarlierDays] and kept
  /// among [oldChats].
  List<ChatMessage> history() {
    startNewChatIfNeeded();
    return _stored();
  }

  /// Sets the stored conversation aside when it is over: nothing was said
  /// for [idleLimit], or a new day began and it had gone quiet. True when
  /// it did, so whoever shows the conversation starts from an empty one.
  bool startNewChatIfNeeded() {
    final now = _clock();
    final today = dayKey(now);
    final day = _preferences.getString(_dayKey);
    final lastAt = _preferences.getInt(_lastAtKey);
    final idle = lastAt == null
        ? null
        : now.difference(DateTime.fromMillisecondsSinceEpoch(lastAt));
    final isOver = idle == null
        // Kept before the time was: only the day tells.
        ? day != today
        : idle >= idleLimit || (day != today && idle >= _overnightGrace);
    if (!isOver) return false;
    final old = _stored();
    _preferences.setString(_dayKey, today);
    if (old.isEmpty) return false;
    final entry = {
      'id': lastAt ?? now.millisecondsSinceEpoch,
      // A conversation from before days were kept counts as yesterday's.
      'day': day ?? dayKey(now.subtract(const Duration(days: 1))),
      'at': lastAt,
      'messages': [
        for (final message in old)
          if (message.text.isNotEmpty)
            {'role': message.role.name, 'text': message.text},
      ],
    };
    final pending = _list(_pendingKey)..add(entry);
    final archive = _list(_archiveKey)..add(entry);
    _preferences
      ..setString(
        _archiveKey,
        jsonEncode(
          archive.length > _maxArchived
              ? archive.sublist(archive.length - _maxArchived)
              : archive,
        ),
      )
      ..setString(
        _pendingKey,
        jsonEncode(
          pending.length > _maxPending
              ? pending.sublist(pending.length - _maxPending)
              : pending,
        ),
      )
      ..remove(_historyKey)
      ..remove(_lastAtKey);
    return true;
  }

  List<ChatMessage> _stored() => [
    for (final entry in _list(_historyKey)) ?ChatMessage.fromJson(entry),
  ];

  /// The list of objects saved under [key]; empty when there is none or it
  /// cannot be read, which is not worth failing over.
  List<Map<String, Object?>> _list(String key) {
    final raw = _preferences.getString(key);
    if (raw == null) return [];
    try {
      return [
        for (final entry in jsonDecode(raw) as List)
          if (entry is Map<String, Object?>) entry,
      ];
    } on Object catch (error) {
      debugPrint('ChatRepository: dropping $key: $error');
      return [];
    }
  }

  Future<void> save(List<ChatMessage> messages) async {
    final kept = [
      for (final message in messages)
        if (!message.isError) message,
    ];
    final tail = kept.length > _maxStored
        ? kept.sublist(kept.length - _maxStored)
        : kept;
    final now = _clock();
    await _preferences.setString(_dayKey, dayKey(now));
    await _preferences.setInt(_lastAtKey, now.millisecondsSinceEpoch);
    await _preferences.setString(
      _historyKey,
      jsonEncode([for (final message in tail) message.toJson()]),
    );
  }

  Future<void> clear() => _preferences.remove(_historyKey);

  /// A few sentences about each earlier conversation, newest first.
  List<({String day, String summary})> recaps() => [
    for (final entry in _list(_recapsKey).reversed)
      if (entry case {'day': final String day, 'summary': final String summary})
        (day: day, summary: summary),
  ];

  /// The chats that are over, newest first. Those from before chats were
  /// kept have a recap only.
  List<OldChat> oldChats() {
    final recaps = _list(_recapsKey);
    String summaryOf(Object? id, String day) {
      for (final recap in recaps) {
        final matches = id != null && recap['id'] != null
            ? recap['id'] == id
            : recap['day'] == day;
        if (matches) return recap['summary'] as String? ?? '';
      }
      return '';
    }

    final chats = <OldChat>[];
    final days = <String>{};
    for (final entry in _list(_archiveKey)) {
      final day = entry['day'];
      final stored = entry['messages'];
      if (day is! String || stored is! List) continue;
      final messages = [
        for (final message in stored)
          if (message case {
            'role': final String role,
            'text': final String text,
          })
            ChatMessage(
              role: role == ChatRole.user.name
                  ? ChatRole.user
                  : ChatRole.companion,
              text: text,
            ),
      ];
      if (messages.isEmpty) continue;
      days.add(day);
      final at = entry['at'];
      chats.add((
        day: day,
        at: at is int ? DateTime.fromMillisecondsSinceEpoch(at) : null,
        title: _short(
          messages
                  .where((message) => message.role == ChatRole.user)
                  .firstOrNull
                  ?.text ??
              messages.first.text,
        ),
        summary: summaryOf(entry['id'], day),
        messages: messages,
      ));
    }
    for (final recap in recaps) {
      if (recap case {
        'day': final String day,
        'summary': final String summary,
      } when !days.contains(day)) {
        chats.add((
          day: day,
          at: null,
          title: summary,
          summary: summary,
          messages: const [],
        ));
      }
    }
    String order(OldChat chat) =>
        chat.at?.toIso8601String() ?? '${chat.day}T00:00:00';
    return chats..sort((a, b) => order(b).compareTo(order(a)));
  }

  bool _isCompacting = false;

  /// Folds the conversations of earlier days into a recap each, and into
  /// what the companion remembers: new lasting facts are saved, and
  /// memories the talk showed to be untrue are dropped, so a change of
  /// mind replaces the old fact instead of standing next to it.
  ///
  /// A day stays waiting when the model cannot be reached. Without a model
  /// nothing can be folded, so the days are let go.
  Future<void> compactEarlierDays() async {
    if (_isCompacting) return;
    _isCompacting = true;
    try {
      startNewChatIfNeeded();
      if (!_assistantService.isAvailable) {
        await _preferences.remove(_pendingKey);
        return;
      }
      while (true) {
        final pending = _list(_pendingKey);
        if (pending.isEmpty) return;
        final first = pending.first;
        final day = first['day'];
        final messages = first['messages'];
        final transcript = <AssistantTurn>[
          if (messages is List)
            for (final message in messages)
              if (message case {
                'role': final String role,
                'text': final String text,
              })
                (isUser: role == ChatRole.user.name, text: text),
        ];
        if (day is String && transcript.any((turn) => turn.isUser)) {
          final memories = await _memoryRepository.all();
          final ChatCompaction result;
          try {
            result = await _assistantService.compact(
              companionName: _companionName(),
              day: day,
              language: _l10n().localeName,
              transcript: transcript,
              memories: [
                for (final memory in memories)
                  (
                    id: memory.id,
                    fact: memory.fact,
                    day: dayKey(memory.createdAt),
                  ),
              ],
            );
          } on Exception catch (error) {
            // Tried again the next time the chat is opened.
            debugPrint('ChatRepository: compact failed: $error');
            return;
          }
          final known = {for (final memory in memories) memory.id};
          for (final id in result.forget) {
            if (known.contains(id)) await _memoryRepository.delete(id);
          }
          for (final fact in result.remember) {
            await _memoryRepository.add(_short(fact, 200));
          }
          if (result.summary.trim().isNotEmpty) {
            final recaps = _list(_recapsKey)
              ..add({
                'day': day,
                'summary': result.summary.trim(),
                'id': ?first['id'],
              });
            await _preferences.setString(
              _recapsKey,
              jsonEncode(
                recaps.length > _maxRecapsKept
                    ? recaps.sublist(recaps.length - _maxRecapsKept)
                    : recaps,
              ),
            );
          }
        }
        // Read again: a new day may have been set aside meanwhile.
        final id = first['id'];
        final rest = _list(_pendingKey)
          ..removeWhere(
            (entry) => id != null ? entry['id'] == id : entry['day'] == day,
          );
        await _preferences.setString(_pendingKey, jsonEncode(rest));
      }
    } finally {
      _isCompacting = false;
    }
  }

  /// The companion's answer to the last of [messages], which the user
  /// wrote. [starter] says which ready-made line that was, if any.
  /// The longest anyone waits for one answer, all its rounds together.
  static const answerTimeout = Duration(seconds: 60);

  Future<ChatMessage> answer(
    List<ChatMessage> messages, {
    ChatStarter? starter,
  }) async {
    if (!_assistantService.isAvailable) {
      return _answerOnDevice(messages.last.text, starter);
    }
    final actions = <ChatAction>[];
    try {
      final sent = [
        for (final message in messages)
          if (!message.isError && message.text.isNotEmpty) message,
      ];
      final text = await _assistantService
          .reply(
            companionName: _companionName(),
            context: await _situation(),
            history: [
              for (final message
                  in sent.length > _maxSent
                      ? sent.sublist(sent.length - _maxSent)
                      : sent)
                (isUser: message.role == ChatRole.user, text: message.text),
            ],
            tools: [..._tools, if (_eventRepository != null) ..._eventTools],
            runTool: (name, input) => _runTool(name, input, actions),
          )
          .timeout(answerTimeout);
      return ChatMessage(
        role: ChatRole.companion,
        text: text,
        actions: actions,
      );
    } on Exception catch (error) {
      debugPrint('ChatRepository: $error');
      final failure = error is AssistantException ? error : null;
      // No connection: a plain "spend 300k lunch" is still written down.
      // An answer that came back unusable is not that: reading the line
      // on the phone then would write down things nobody asked for.
      if ((failure?.isOffline ?? false) && actions.isEmpty) {
        final noted = await _quickNote(messages.last.text);
        if (noted != null) {
          return ChatMessage(
            role: ChatRole.companion,
            text: _l10n().chatQuickOffline,
            actions: [noted],
          );
        }
        // Kept, and looked at again once there is a connection.
        if (_quickEntryRepository != null) {
          return ChatMessage(
            role: ChatRole.companion,
            text: _l10n().chatQuickKept,
            isError: true,
          );
        }
      }
      return ChatMessage(
        role: ChatRole.companion,
        text: switch (failure) {
          AssistantException(statusCode: 401 || 403 || 404) =>
            _l10n().chatErrorKey,
          AssistantException(isLimit: true) => _l10n().chatErrorLimit,
          AssistantException(isOffline: false, statusCode: null) =>
            _l10n().chatErrorEmpty,
          _ => _l10n().chatErrorNetwork,
        },
        // What was done before it failed still happened.
        actions: actions,
        isError: true,
        isLimit: failure?.isLimit ?? false,
      );
    }
  }

  /// Every tool this build can run. The server describes them to the
  /// model; see `server/app/tools.py`.
  static const _tools = [
    'add_task',
    'update_task',
    'set_task_done',
    'delete_task',
    'add_expense',
    'list_expenses',
    'update_expense',
    'delete_expense',
    'remember',
    'forget',
    'get_history',
  ];

  /// The tools that need the calendar.
  static const _eventTools = ['add_event', 'list_events', 'delete_event'];

  /// How far ahead the model is told about days to remember.
  static const _eventDays = 30;

  /// What is true right now, for the model.
  Future<String> _situation() async {
    final now = _clock();
    final items = await _taskRepository.itemsFor(now);
    final garden = await _gardenRepository.load(now);
    final level = GardenLevel.of(garden);
    final memories = await _memoryRepository.all();
    final month = await _expenseRepository.between(
      DateTime(now.year, now.month),
      now,
    );
    final today = dayKey(now);
    final plant = garden.todayPlant;
    final lunar = lunarDate(now);
    final upcoming =
        await _eventRepository?.upcoming(now, within: _eventDays) ??
        const <UpcomingEvent>[];
    final counts = await _interceptCounts?.call(now);
    final pet = await _pet?.call(now);
    final lines = [
      'Now: ${_weekdays[now.weekday - 1]} $today '
          '${_clockTime(now.hour * 60 + now.minute)}, '
          'app language "${_l10n().localeName}".',
      'Vietnamese lunar date today: day ${lunar.day} of '
          '${lunar.isLeapMonth ? 'leap ' : ''}month ${lunar.month}, lunar '
          'year ${lunar.year}.',
      if (upcoming.isNotEmpty)
        'Days to remember in the next $_eventDays days (their calendar):',
      for (final next in upcoming) '- ${_eventLine(next)}',
      'How the app works: every finished item and every time they choose '
          'not to open a blocked app gives the day\'s plant one step and '
          '$xpPerStep XP. $plantFullSteps steps make the plant flower, which '
          'adds a flower to their collection and $xpPerBloom bonus XP. '
          'Habits come back every day and keep a streak; to-dos are done '
          'once.',
      'Level ${level.level} (${level.xpIntoLevel}/${level.xpForLevel} XP '
          'into it), streak ${garden.streak} days, flowers found '
          '${garden.collection.length}/${FlowerKind.values.length}.',
      plant.isBloomed
          ? "Today's plant has flowered."
          : "Today's plant: ${plant.steps}/$plantFullSteps steps.",
      ?_character?.call(),
      if (counts != null)
        'Paused apps (social media) today: opened ${counts.continued} '
            'times, held back ${counts.resisted} times.',
      if (pet != null) ..._missionLines(pet),
      if (items.isEmpty) "Today's list is empty." else "Today's list:",
      for (final item in items)
        '- id ${item.task.id} [${item.isDone ? 'done' : 'open'}] '
            '${item.task.kind.name}: ${item.task.title}'
            '${item.streak > 0 ? ' (streak ${item.streak})' : ''}'
            '${item.task.reminderMinutes == null ? '' : ' (${item.task.isAlarm ? 'alarm' : 'reminder'} ${_clockTime(item.task.reminderMinutes!)})'}',
      'Spent today: ${_plain(totalOf(month.where((e) => dayKey(e.day) == today)))}, '
          'this month so far: ${_plain(totalOf(month))} '
          '(plain numbers in their own currency).',
    ];
    final remembered = [
      for (final memory in memories)
        '- id ${memory.id} (saved ${dayKey(memory.createdAt)}): ${memory.fact}',
    ];
    final recapLines = [
      for (final recap in recaps().take(_maxRecapsSent))
        '- ${recap.day}: ${recap.summary}',
    ];
    // What is sent has a size limit, and cutting the end off would lose the
    // newest memories. So the oldest recaps go first, then the oldest
    // memories, until it fits.
    var skipped = 0;
    while (true) {
      final text = [
        ...lines,
        if (memories.isEmpty)
          'You remember nothing about them yet.'
        else
          'What you remember about them:',
        ...remembered.skip(skipped),
        if (recapLines.isNotEmpty)
          'Recaps of earlier conversations, newest first:',
        ...recapLines,
      ].join('\n');
      if (text.length <= AssistantLimits.contextChars) return text;
      if (recapLines.isNotEmpty) {
        recapLines.removeLast();
      } else if (skipped < remembered.length) {
        skipped++;
      } else {
        return text;
      }
    }
  }

  /// The one mission of today and how the plan for less phone is going, so
  /// the companion can talk about the same numbers the screens show.
  static List<String> _missionLines(Pet pet) => [
    switch (pet.mission) {
      ItemsMission(:final target, :final progress) =>
        "Today's one mission: finish $target item(s) on the list; "
            '${pet.mission.isDone ? 'done' : '$progress so far'}.',
      WithinMission(:final day) =>
        "Today's one mission: at most ${day.goal} minutes on the paused "
            'apps; ${day.used} used so far'
            '${day.isPastGoal ? ', so it is missed today. Do not scold; tomorrow has a new one' : ''}.',
    },
    if (pet.cutback case final plan?)
      'Their plan for less phone: usually ${plan.cutback.usual} minutes a '
          'day before, target ${plan.cutback.target}, week '
          '${plan.week.number}, goal now ${plan.today.goal}. It goes down a '
          'step after a good week, waits or goes back after a hard one'
          '${plan.isSettled ? '; the target has been kept for ${plan.weeksKept} weeks' : ''}.'
    else if (pet.missionsDone > 0)
      'They have done ${pet.missionsDone} daily missions so far.',
  ];

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// Does what the model asked and reports back in words. The model's
  /// input is checked here, since nothing else does.
  Future<String> _runTool(
    String name,
    Map<String, Object?> input,
    List<ChatAction> actions,
  ) async {
    final now = _clock();
    switch (name) {
      case 'add_task':
        final title = _text(input['title']);
        if (title == null) return 'Failed: title is missing.';
        final minutes = _minutes(input['reminder_time']);
        final isAlarm = input['alarm'] == true;
        if (isAlarm && minutes == null) {
          return 'Failed: an alarm needs a reminder_time.';
        }
        final task = await _taskRepository.add(
          title: _short(title),
          kind: input['kind'] == 'habit' ? TaskKind.habit : TaskKind.todo,
          reminderMinutes: minutes,
          schedule: Schedule(isAlarm: isAlarm),
          dueDate: _day(input['date']),
          headsUp: _headsUpOf(input),
        );
        actions.add(
          ChatAction(
            ChatActionKind.taskAdded,
            isAlarm ? '${task.title} · ${_clockTime(minutes!)}' : task.title,
          ),
        );
        return 'Added "${task.title}" with id ${task.id}'
            '${isAlarm ? ', as an alarm at ${_clockTime(minutes!)}' : ''}.';
      case 'update_task':
        // A to-do for a later day is not in today's list.
        final id = input['task_id'];
        final task = id is int ? await _taskRepository.find(id) : null;
        if (task == null) return 'Failed: no such item.';
        var edited = task.edited(
          title: _short(_text(input['title']) ?? task.title),
          kind: switch (input['kind']) {
            'habit' => TaskKind.habit,
            'todo' => TaskKind.todo,
            _ => task.kind,
          },
          // An empty time takes the reminder away; none leaves it.
          reminderMinutes: input.containsKey('reminder_time')
              ? _minutes(input['reminder_time'])
              : task.reminderMinutes,
          icon: task.icon,
          schedule: switch (input['alarm']) {
            final bool isAlarm => task.schedule.copyWith(isAlarm: isAlarm),
            _ => null,
          },
          headsUp: _headsUpOf(input),
        );
        if (input['alarm'] == true && edited.reminderMinutes == null) {
          return 'Failed: an alarm needs a reminder_time.';
        }
        // An empty date takes the day away; none leaves it.
        if (input.containsKey('date') && edited.kind == TaskKind.todo) {
          edited = edited.withDueDate(_day(input['date']));
        }
        await _taskRepository.update(edited);
        actions.add(ChatAction(ChatActionKind.updated, edited.title));
        return 'Updated "${edited.title}".';
      case 'set_task_done':
        final done = input['done'];
        final item = await _item(input['task_id'], now);
        if (item == null || done is! bool) {
          return 'Failed: no such item in today\'s list, or done is missing.';
        }
        await _taskRepository.setDone(
          taskId: item.task.id,
          day: now,
          done: done,
        );
        if (done) {
          actions.add(ChatAction(ChatActionKind.taskDone, item.task.title));
        }
        return '"${item.task.title}" is now ${done ? 'done' : 'open'}.';
      case 'delete_task':
        final id = input['task_id'];
        final task = id is int ? await _taskRepository.find(id) : null;
        if (task == null) return 'Failed: no such item.';
        await _taskRepository.delete(task.id);
        actions.add(ChatAction(ChatActionKind.deleted, task.title));
        return 'Deleted "${task.title}".';
      case 'add_note':
        final text = _text(input['text']);
        if (text == null) return 'Failed: text is missing.';
        final note = await _noteRepository.add(text);
        actions.add(ChatAction(ChatActionKind.noteAdded, _short(text)));
        return 'Saved the note with id ${note.id}.';
      case 'list_notes':
        final notes = await _noteRepository.all();
        if (notes.isEmpty) return 'There are no notes.';
        return [
          for (final note in notes.take(_count(input['limit'], 20, 100)))
            '- id ${note.id} (${dayKey(note.createdAt)}): ${note.body}',
        ].join('\n');
      case 'update_note':
        final text = _text(input['text']);
        final note = await _note(input['note_id']);
        if (note == null || text == null) {
          return 'Failed: no such note, or text is missing.';
        }
        await _noteRepository.update(note.id, text);
        actions.add(ChatAction(ChatActionKind.updated, _short(text)));
        return 'Updated the note.';
      case 'delete_note':
        final note = await _note(input['note_id']);
        if (note == null) return 'Failed: no such note.';
        await _noteRepository.delete(note.id);
        actions.add(ChatAction(ChatActionKind.deleted, _short(note.body)));
        return 'Deleted the note.';
      case 'add_expense':
        final amount = input['amount'];
        if (amount is! num || amount <= 0) {
          return 'Failed: amount must be a number above zero.';
        }
        final expense = await _expenseRepository.add(
          amount: amount.toDouble(),
          note: _short(_text(input['note']) ?? ''),
          category: _category(input['category']) ?? ExpenseCategory.other,
          day: _day(input['date']) ?? now,
        );
        actions.add(ChatAction(ChatActionKind.expenseAdded, _label(expense)));
        return 'Saved with id ${expense.id}.';
      case 'list_expenses':
        final from = _day(input['from_date']) ?? DateTime(now.year, now.month);
        final to = _day(input['to_date']) ?? now;
        final expenses = await _expenseRepository.between(from, to);
        if (expenses.isEmpty) {
          return 'Nothing spent from ${dayKey(from)} to ${dayKey(to)}.';
        }
        final byCategory = <ExpenseCategory, double>{};
        for (final expense in expenses) {
          byCategory.update(
            expense.category,
            (sum) => sum + expense.amount,
            ifAbsent: () => expense.amount,
          );
        }
        return [
          'From ${dayKey(from)} to ${dayKey(to)}: total '
              '${_plain(totalOf(expenses))}.',
          'Per category: ${[for (final MapEntry(:key, :value) in byCategory.entries) '${key.name} ${_plain(value)}'].join(', ')}.',
          for (final expense in expenses.take(_maxListedExpenses))
            '- id ${expense.id} ${dayKey(expense.day)} '
                '${expense.category.name} ${_plain(expense.amount)}'
                '${expense.note.isEmpty ? '' : ': ${expense.note}'}',
          if (expenses.length > _maxListedExpenses)
            '(${expenses.length - _maxListedExpenses} older ones not shown; '
                'ask for a shorter period to see them.)',
        ].join('\n');
      case 'update_expense':
        final expense = await _expense(input['expense_id']);
        if (expense == null) return 'Failed: no such expense.';
        final amount = input['amount'];
        if (amount != null && (amount is! num || amount <= 0)) {
          return 'Failed: amount must be a number above zero.';
        }
        final note = _text(input['note']);
        final edited = expense.edited(
          amount: (amount as num?)?.toDouble(),
          note: note == null ? null : _short(note),
          category: _category(input['category']),
          day: _day(input['date']),
        );
        await _expenseRepository.update(edited);
        actions.add(ChatAction(ChatActionKind.updated, _label(edited)));
        return 'Updated.';
      case 'delete_expense':
        final expense = await _expense(input['expense_id']);
        if (expense == null) return 'Failed: no such expense.';
        await _expenseRepository.delete(expense.id);
        actions.add(ChatAction(ChatActionKind.deleted, _label(expense)));
        return 'Deleted.';
      case 'remember':
        final fact = _text(input['fact']);
        if (fact == null) return 'Failed: fact is missing.';
        final memory = await _memoryRepository.add(_short(fact, 200));
        actions.add(ChatAction(ChatActionKind.remembered, memory.fact));
        return 'Remembered with id ${memory.id}.';
      case 'forget':
        final id = input['memory_id'];
        final memories = await _memoryRepository.all();
        final memory = memories.where((memory) => memory.id == id).firstOrNull;
        if (memory == null) return 'Failed: no such memory.';
        await _memoryRepository.delete(memory.id);
        actions.add(ChatAction(ChatActionKind.forgot, memory.fact));
        return 'Forgotten.';
      case 'get_history':
        return _history(now, _count(input['days'], 7, 60));
      case 'add_event':
        final events = _eventRepository;
        final title = _text(input['title']);
        final day = input['day'];
        final month = input['month'];
        if (events == null || title == null || day is! int || month is! int) {
          return 'Failed: title, day and month are needed.';
        }
        final isLunar = input['calendar'] == 'lunar';
        if (day < 1 || day > (isLunar ? 30 : 31) || month < 1 || month > 12) {
          return 'Failed: no such day.';
        }
        final repeats = switch (input['repeats_yearly']) {
          final bool given => given,
          // A lunar day is nearly always one that comes every year.
          _ => isLunar,
        };
        final remind = input['remind_days_before'];
        var event = LifeEvent(
          title: _short(title),
          calendar: isLunar ? EventCalendar.lunar : EventCalendar.solar,
          day: day,
          month: month,
          year: input['year'] is int ? input['year']! as int : null,
          repeatsYearly: repeats,
          remindBefore: remind is int
              ? remind.clamp(0, 30)
              : LifeEvent.defaultRemindBefore,
          minutes: _minutes(input['time']),
        );
        if (!repeats && event.year == null) {
          // No year given: the next time that day comes.
          final first = isLunar ? lunarDate(now).year : now.year;
          final year =
              event
                  .dateIn(first)
                  .isBefore(DateTime(now.year, now.month, now.day))
              ? first + 1
              : first;
          event = LifeEvent(
            title: event.title,
            calendar: event.calendar,
            day: day,
            month: month,
            year: year,
            remindBefore: event.remindBefore,
            minutes: event.minutes,
          );
        }
        final on = event.nextOn(now);
        if (on == null) return 'Failed: that day is already over.';
        final saved = await events.add(event);
        actions.add(ChatAction(ChatActionKind.eventAdded, saved.title));
        return 'Saved with id ${saved.id}: '
            '${_eventLine((event: saved, on: on, daysLeft: daysBetween(now, on)))}.';
      case 'list_events':
        final events = _eventRepository;
        if (events == null) return 'Failed: no calendar.';
        final all = await events.upcoming(now, within: 366);
        if (all.isEmpty) return 'Nothing on the calendar for the next year.';
        return [for (final next in all) '- ${_eventLine(next)}'].join('\n');
      case 'delete_event':
        final events = _eventRepository;
        final id = input['event_id'];
        final event = (await events?.all())
            ?.where((event) => event.id == id)
            .firstOrNull;
        if (events == null || event == null) return 'Failed: no such event.';
        await events.delete(event.id);
        actions.add(ChatAction(ChatActionKind.deleted, event.title));
        return 'Deleted "${event.title}".';
      default:
        return 'Failed: unknown tool $name.';
    }
  }

  /// The last [days] days in words, newest first.
  Future<String> _history(DateTime now, int days) async {
    final garden = await _gardenRepository.load(now);
    final first = DateTime(now.year, now.month, now.day - (days - 1));
    final spent = <String, double>{};
    for (final expense in await _expenseRepository.between(first, now)) {
      spent.update(
        dayKey(expense.day),
        (sum) => sum + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final lines = <String>[];
    for (var offset = 0; offset < days; offset++) {
      final day = DateTime(now.year, now.month, now.day - offset);
      final key = dayKey(day);
      final done = [
        for (final item in await _taskRepository.itemsFor(day))
          if (item.isDone) item.task.title,
      ];
      final counts = await _interceptCounts?.call(day);
      lines.add(
        [
          '$key:',
          done.isEmpty ? 'nothing finished,' : 'finished ${done.join(', ')};',
          'plant ${garden.stepsByDay[key] ?? 0}/$plantFullSteps steps,',
          if (counts != null)
            'blocked apps skipped ${counts.resisted} times and opened '
                '${counts.continued} times,',
          'spent ${_plain(spent[key] ?? 0)}.',
        ].join(' '),
      );
    }
    return lines.join('\n');
  }

  /// An event for the model: its id, both of its dates and how far it is.
  static String _eventLine(UpcomingEvent next) {
    final event = next.event;
    return [
      'id ${event.id} "${event.title}":',
      '${event.calendar.name} ${event.day}/${event.month}',
      if (event.repeatsYearly) 'every year,',
      'next on ${dayKey(next.on)}',
      if (event.minutes case final minutes?) 'at ${_clockTime(minutes)}',
      '(in ${next.daysLeft} days), reminder ${event.remindBefore} days ahead',
    ].join(' ');
  }

  Future<TodayItem?> _item(Object? id, DateTime day) async {
    final items = await _taskRepository.itemsFor(day);
    return items.where((item) => item.task.id == id).firstOrNull;
  }

  Future<Note?> _note(Object? id) async {
    final notes = await _noteRepository.all();
    return notes.where((note) => note.id == id).firstOrNull;
  }

  Future<Expense?> _expense(Object? id) async =>
      id is int ? _expenseRepository.find(id) : null;

  String _label(Expense expense) => [
    formatMoney(
      expense.amount,
      _l10n().localeName,
      _currency?.call() ?? Currency.forLanguage(_l10n().localeName),
    ),
    if (expense.note.isNotEmpty) expense.note,
  ].join(' · ');

  /// An answer made from what is on the device, for when there is no model.
  Future<ChatMessage> _answerOnDevice(String text, ChatStarter? starter) async {
    final l10n = _l10n();
    final now = _clock();
    final items = await _taskRepository.itemsFor(now);
    final open = [
      for (final item in items)
        if (!item.isDone) item.task.title,
    ];
    switch (starter) {
      case ChatStarter.planDay:
        return ChatMessage(
          role: ChatRole.companion,
          text: open.isEmpty
              ? l10n.chatPlanEmpty
              : [
                  l10n.chatPlanIntro,
                  for (final title in open.take(5)) '•  $title',
                  '',
                  l10n.chatPlanFirst(open.first),
                ].join('\n'),
        );
      case ChatStarter.urge:
        final quotes = quotesFor(l10n.localeName);
        final quote = quotes[now.millisecondsSinceEpoch % quotes.length];
        return ChatMessage(
          role: ChatRole.companion,
          text: [
            l10n.chatUrgeIntro,
            if (open.isNotEmpty) l10n.chatUrgeTask(open.first),
            '',
            quote.line,
          ].join('\n'),
        );
      case ChatStarter.cheer:
        final garden = await _gardenRepository.load(now);
        final level = GardenLevel.of(garden);
        final plant = garden.todayPlant;
        return ChatMessage(
          role: ChatRole.companion,
          text: [
            l10n.chatCheerLevel(level.level, garden.streak),
            plant.isBloomed
                ? l10n.seedBloomed
                : l10n.seedStepsLeft(plant.stepsLeft),
          ].join('\n'),
        );
      case null:
        final noted = await _quickNote(text);
        if (noted != null) {
          return ChatMessage(
            role: ChatRole.companion,
            text: l10n.chatQuickNoted,
            actions: [noted],
          );
        }
        return ChatMessage(
          role: ChatRole.companion,
          text: l10n.chatOfflineReply,
          offerTask: _short(text.trim()),
        );
    }
  }

  bool _isReviewing = false;

  /// The most lines looked over in one go.
  static const _reviewBatch = 8;

  /// Has the chat model look over the lines the phone read by itself while
  /// there was no connection: it corrects what was saved wrongly and saves
  /// what the phone could not read. Returns how many changes it made.
  Future<int> reviewQuickEntries() async {
    final quick = _quickEntryRepository;
    if (quick == null || _isReviewing || !_assistantService.isAvailable) {
      return 0;
    }
    final lines = quick.pendingReview.take(_reviewBatch).toList();
    if (lines.isEmpty) return 0;
    _isReviewing = true;
    try {
      final described = <String>[];
      for (final line in lines) {
        final saved = await _savedFor(line);
        // What the person has deleted since needs no second look.
        if (saved != null) {
          described.add('- typed ${_stamp(line.at)}: "${line.text}" -> $saved');
        }
      }
      final actions = <ChatAction>[];
      if (described.isNotEmpty) {
        await _assistantService.reply(
          companionName: _companionName(),
          context: [
            'AUTOMATIC CHECK. This is not a message from the person, and '
                'nobody reads your answer: use the tools, then answer "OK".',
            'While there was no connection the phone read the lines below '
                'with simple rules. Compare each with what it saved. Where '
                'the title, day, time, amount, note or category is clearly '
                'wrong, correct it (update_task, update_expense; when the '
                'kind itself is wrong, delete it and add the right one). '
                'Where nothing was saved, add a to-do or an expense only if '
                'the line clearly is one; a line that is just talk is left '
                'alone. Keep titles in the words the person used. Change '
                'nothing that is already right.',
            ...described,
            '',
            await _situation(),
          ].join('\n'),
          history: [(isUser: true, text: 'Check the lines typed offline.')],
          tools: _tools,
          runTool: (name, input) => _runTool(name, input, actions),
        );
      }
      await quick.dropReviewed(lines.length);
      return actions.length;
    } on Exception catch (error) {
      // Still no connection: they wait for the next time.
      debugPrint('ChatRepository: review failed: $error');
      return 0;
    } finally {
      _isReviewing = false;
    }
  }

  /// What the phone saved for [line], in words for the model; null when it
  /// saved something that is gone by now.
  Future<String?> _savedFor(QuickPending line) async {
    if (line.taskId case final id?) {
      final task = await _taskRepository.find(id);
      if (task == null) return null;
      final minutes = task.reminderMinutes;
      return 'saved to-do id ${task.id}: title "${task.title}", '
          'day ${task.dueDate == null ? 'none' : dayKey(task.dueDate!)}, '
          'time ${minutes == null ? 'none' : _clockText(minutes)}';
    }
    if (line.expenseId case final id?) {
      final expense = await _expenseRepository.find(id);
      if (expense == null) return null;
      return 'saved expense id ${expense.id}: amount ${expense.amount}, '
          'note "${expense.note}", category ${expense.category.name}, '
          'day ${dayKey(expense.day)}';
    }
    return 'nothing saved';
  }

  static String _clockText(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  static String _stamp(DateTime at) =>
      '${dayKey(at)} ${_clockText(at.hour * 60 + at.minute)}';

  /// Saves [text] when it reads as an expense or a to-do on its own, and
  /// returns the chip that says so.
  Future<ChatAction?> _quickNote(String text) async {
    try {
      final saved = await _quickEntryRepository?.save(text);
      return switch (saved) {
        null => null,
        (task: final task?, expense: _) => ChatAction(
          ChatActionKind.taskAdded,
          task.title,
        ),
        (task: _, expense: final expense?) => ChatAction(
          ChatActionKind.expenseAdded,
          _label(expense),
        ),
        _ => null,
      };
    } on Exception catch (error) {
      debugPrint('ChatRepository: quick entry failed: $error');
      return null;
    }
  }

  static String _short(String text, [int maxLength = _maxTitleLength]) {
    final line = text.split('\n').first;
    return line.length > maxLength
        ? '${line.substring(0, maxLength - 1)}…'
        : line;
  }

  /// A text the model sent, or null when it is missing or blank.
  /// The line the companion wants to send before an item is due.
  static String? _headsUpOf(Map<String, Object?> input) {
    final line = _text(input['heads_up']);
    return line == null ? null : _short(line, 160);
  }

  static String? _text(Object? value) =>
      value is String && value.trim().isNotEmpty ? value.trim() : null;

  /// A count the model sent, kept between 1 and [max].
  static int _count(Object? value, int fallback, int max) =>
      (value is int ? value : fallback).clamp(1, max);

  static ExpenseCategory? _category(Object? name) =>
      ExpenseCategory.values.asNameMap()[name];

  /// The day of a `YYYY-MM-DD` text, or null if it is not one.
  static DateTime? _day(Object? date) =>
      date is String ? DateTime.tryParse(date.trim()) : null;

  /// An amount without grouping marks, so the model reads it as a number.
  static String _plain(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toStringAsFixed(2);

  static String _clockTime(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:'
      '${(minutes % 60).toString().padLeft(2, '0')}';

  /// Minutes after midnight for an `HH:MM` text, or null if it is not one.
  static int? _minutes(Object? time) {
    if (time is! String) return null;
    final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(time.trim());
    if (match == null) return null;
    final hours = int.parse(match.group(1)!);
    final minutes = int.parse(match.group(2)!);
    return hours < 24 && minutes < 60 ? hours * 60 + minutes : null;
  }
}
