import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/day.dart';
import '../../domain/models/event.dart';
import '../../domain/models/lock_screen.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/scene.dart';
import '../../domain/models/task.dart';
import '../services/lock_screen_service.dart';
import 'blocker_repository.dart';
import 'event_repository.dart';
import 'pet_repository.dart';
import 'task_repository.dart';

/// Draws the layers of the picture; the drawing itself is up to the UI.
abstract interface class LockPainter {
  /// The size of the phone's screen in pixels, held upright.
  ({int width, int height}) get size;

  /// The scenery of [kind] for each part of the day, or the one named
  /// [only].
  Future<Map<String, Uint8List>> backs(SceneKind kind, {String? only});

  /// The companion for each part of the day, or the one named [only].
  Future<Map<String, Uint8List>> companions(PetLook look, {String? only});

  /// What is written on it.
  Future<Uint8List> words(LockContent content);
}

/// The layers of the picture for one moment, to show in the app.
typedef LockPreview = ({
  Uint8List back,
  Uint8List companion,
  Uint8List words,
  int width,
  int height,
});

/// Keeps the picture on the lock screen up to date: what is left to do, the
/// week, and the apps kept shut, in front of the companion's scenery.
class LockScreenRepository {
  LockScreenRepository({
    required LockScreenService service,
    required SharedPreferences preferences,
    required TaskRepository taskRepository,
    required EventRepository eventRepository,
    required BlockerRepository blockerRepository,
    required PetRepository petRepository,
    required LockPainter painter,
    required SceneKind Function() scene,
    required String Function(int minutes) clockText,
    required String Function() language,
    DateTime Function() clock = DateTime.now,
  }) : _service = service,
       _preferences = preferences,
       _tasks = taskRepository,
       _events = eventRepository,
       _blocker = blockerRepository,
       _pet = petRepository,
       _painter = painter,
       _scene = scene,
       _clockText = clockText,
       _language = language,
       _clock = clock;

  static const _onKey = 'lock_picture';
  static const _backKey = 'lock_picture_back';
  static const _wordsKey = 'lock_picture_words';

  /// Goes up when the drawing itself changes, so old pictures are redrawn.
  static const _version = 1;

  /// How many days are drawn ahead, for when the app is not opened.
  static const _days = 4;

  final LockScreenService _service;
  final SharedPreferences _preferences;
  final TaskRepository _tasks;
  final EventRepository _events;
  final BlockerRepository _blocker;
  final PetRepository _pet;
  final LockPainter _painter;
  final SceneKind Function() _scene;
  final String Function(int minutes) _clockText;
  final String Function() _language;
  final DateTime Function() _clock;

  /// Whether the user wants it. Off until they say so: it takes the place
  /// of their own picture, and others can read it.
  bool get isOn => _preferences.getBool(_onKey) ?? false;

  Future<bool> canSet() => _service.canSet();

  /// Switches it on or off. False when the phone did not let the picture
  /// be set; it is off again then.
  Future<bool> setOn(bool isOn) async {
    await _preferences.setBool(_onKey, isOn);
    await _forget();
    if (!isOn) {
      await _service.clear();
      return true;
    }
    if (await _publish()) return true;
    await _preferences.setBool(_onKey, false);
    await _forget();
    return false;
  }

  /// The picture as it would be now, in the part of the day named [phase].
  /// Null when it could not be drawn.
  Future<LockPreview?> preview(String phase) async {
    try {
      final now = _clock();
      final size = _painter.size;
      final backs = await _painter.backs(_scene(), only: phase);
      final companions = await _painter.companions(_pet.look, only: phase);
      final content = await contentFor(DateTime(now.year, now.month, now.day));
      return (
        back: backs[phase]!,
        companion: companions[phase]!,
        words: await _painter.words(content),
        width: size.width,
        height: size.height,
      );
    } on Exception catch (error, stackTrace) {
      debugPrint('No preview of the lock screen: $error\n$stackTrace');
      return null;
    }
  }

  Future<void> _forget() async {
    await _preferences.remove(_backKey);
    await _preferences.remove(_wordsKey);
  }

  Future<void>? _running;
  bool _isStale = false;

  /// Brings the picture up to date if it is on. Draws nothing when nothing
  /// on it has changed.
  Future<void> publish() {
    if (!isOn) return Future.value();
    _isStale = true;
    return _running ??= () async {
      try {
        while (_isStale && isOn) {
          _isStale = false;
          await _publish();
        }
      } finally {
        _running = null;
      }
    }();
  }

  Future<bool> _publish() async {
    try {
      final now = _clock();
      final size = _painter.size;
      final look = _pet.look;
      final kind = _scene();
      final back =
          '$_version ${kind.name} ${size.width}x${size.height} '
          '${look.kind.name} ${look.accessory?.name} ${look.stage}';
      final contents = [
        for (var ahead = 0; ahead < _days; ahead++)
          await contentFor(DateTime(now.year, now.month, now.day + ahead)),
      ];
      final words =
          '$_version ${_language()} ${size.width}x${size.height} '
          '${[for (final content in contents) content.signature]}';
      final isSameBack = _preferences.getString(_backKey) == back;
      if (isSameBack && _preferences.getString(_wordsKey) == words) return true;
      final isSaved = await _service.save(
        LockPictures(
          backs: isSameBack ? const {} : await _painter.backs(kind),
          companions: isSameBack ? const {} : await _painter.companions(look),
          days: {
            for (final content in contents)
              dayKey(content.day): await _painter.words(content),
          },
          width: size.width,
          height: size.height,
        ),
      );
      if (isSaved) {
        await _preferences.setString(_backKey, back);
        await _preferences.setString(_wordsKey, words);
      }
      return isSaved;
    } on Exception catch (error, stackTrace) {
      // The lock screen keeps the picture it has.
      debugPrint('LockScreenRepository failed: $error\n$stackTrace');
      return false;
    }
  }

  /// What the picture says on [day].
  Future<LockContent> contentFor(DateTime day) async {
    final open = inDayOrder([
      for (final item in await _tasks.itemsFor(day))
        if (!item.isDone) item,
    ], (item) => item.task);
    final events = await _events.all();
    final monday = DateTime(day.year, day.month, day.day - day.weekday + 1);
    final (apps, hidden) = await _apps();
    return LockContent(
      day: day,
      todos: [
        for (final item in open.take(LockContent.maxTodos)) _chip(item.task),
      ],
      more: open.length > LockContent.maxTodos
          ? open.length - LockContent.maxTodos
          : 0,
      week: [
        for (var ahead = 0; ahead < DateTime.daysPerWeek; ahead++)
          await _day(
            DateTime(monday.year, monday.month, monday.day + ahead),
            events,
          ),
      ],
      apps: apps,
      hiddenApps: hidden,
    );
  }

  LockChip _chip(Task task) => LockChip(
    title: task.title,
    time: switch (task.reminderMinutes) {
      null => null,
      final minutes => _clockText(minutes),
    },
    isHabit: task.kind == TaskKind.habit,
  );

  Future<LockDay> _day(DateTime day, List<LifeEvent> events) async {
    final lines = <({int? minutes, LockChip chip})>[
      for (final event in events)
        if (event.isOn(day))
          (
            minutes: event.minutes,
            chip: LockChip(
              title: event.title,
              time: switch (event.minutes) {
                null => null,
                final minutes => _clockText(minutes),
              },
            ),
          ),
      for (final item in await _tasks.itemsFor(day))
        // A to-do without a day is in the list above, not on every day.
        if (item.task.kind == TaskKind.habit || item.task.isFor(day))
          (minutes: item.task.reminderMinutes, chip: _chip(item.task)),
    ];
    // What happens once comes before the habits of every day.
    int rank(({int? minutes, LockChip chip}) line) =>
        (line.chip.isHabit ? 2 : 0) + (line.minutes == null ? 1 : 0);
    final picked =
        (lines.indexed.toList()..sort((a, b) {
              final byRank = rank(a.$2).compareTo(rank(b.$2));
              if (byRank != 0) return byRank;
              final byTime = (a.$2.minutes ?? 0).compareTo(b.$2.minutes ?? 0);
              return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
            }))
            .take(LockContent.maxChips)
            .toList();
    // Those that fit are shown in the order of the day.
    picked.sort((a, b) {
      final byTime = (a.$2.minutes ?? 1440).compareTo(b.$2.minutes ?? 1440);
      return byTime != 0 ? byTime : a.$1.compareTo(b.$1);
    });
    return LockDay(day: day, chips: [for (final line in picked) line.$2.chip]);
  }

  Future<(List<LockApp>, int)> _apps() async {
    try {
      if (_blocker.isSuspended || !await _blocker.isEnabled()) {
        return (const <LockApp>[], 0);
      }
      if (_blocker.usesSystemShield) {
        return (const <LockApp>[], (await _blocker.selection()).total);
      }
      final named = [
        for (final package in await _blocker.blockedPackages())
          (package: package, name: await _blocker.labelFor(package)),
      ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      // The last place says how many more there are.
      final room = named.length > LockContent.maxApps
          ? LockContent.maxApps - 1
          : named.length;
      return (
        [
          for (final app in named.take(room))
            LockApp(name: app.name, icon: await _blocker.iconFor(app.package)),
        ],
        named.length - room,
      );
    } on Exception catch (error) {
      debugPrint('Paused apps unknown for the lock screen: $error');
      return (const <LockApp>[], 0);
    }
  }
}
