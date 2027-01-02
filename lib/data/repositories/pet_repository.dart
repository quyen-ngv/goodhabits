import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/blocking.dart';
import '../../domain/models/cutback.dart';
import '../../domain/models/day.dart';
import '../../domain/models/garden_story.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/plant.dart';
import '../services/database_service.dart';
import 'blocker_repository.dart';
import 'cutback_repository.dart';
import 'garden_repository.dart';

/// The companion's look and what was earned for it. Whether a day's mission
/// was done follows from what is already stored (finished items, minutes on
/// the paused apps); only the look, the treats eaten and what was already
/// earned are kept here.
class PetRepository {
  PetRepository({
    required SharedPreferences preferences,
    required DatabaseService databaseService,
    required GardenRepository gardenRepository,
    required BlockerRepository blockerRepository,
    CutbackRepository? cutbackRepository,
  }) : _preferences = preferences,
       _databaseService = databaseService,
       _gardenRepository = gardenRepository,
       _blockerRepository = blockerRepository,
       _cutbackRepository = cutbackRepository;

  static const _kindKey = 'pet_kind';
  static const _accessoryKey = 'pet_accessory';
  static const _homeKey = 'pet_home';
  static const _fedKey = 'pet_fed';
  static const _finishedKey = 'pet_finished';
  static const _seenKey = 'pet_seen';
  static const _quietSinceKey = 'pet_quiet_since';
  static const _missionDaysKey = 'pet_mission_days';
  static const _missionsBeforeKey = 'pet_missions_before';
  static const _missionNewKey = 'pet_mission_new';
  static const _bonusKey = 'pet_bonus_treats';
  static const _stageSeenKey = 'pet_stage_seen';
  static const _seasonsKey = 'pet_seasons';
  static const _chapterSeenKey = 'pet_chapter_seen';

  /// Quiet days are looked for this far back at most.
  static const _maxQuietDays = 366;

  /// Days looked back on for a mission that was done but not counted yet:
  /// nobody has to come by before midnight.
  static const _missionDays = 7;

  final SharedPreferences _preferences;
  final DatabaseService _databaseService;
  final GardenRepository _gardenRepository;
  final BlockerRepository _blockerRepository;
  final CutbackRepository? _cutbackRepository;

  /// The shape chosen for the companion, for those that only need that.
  static CompanionKind kindIn(SharedPreferences preferences) =>
      _byName(CompanionKind.values, preferences.getString(_kindKey)) ??
      CompanionKind.pebble;

  /// How the companion looks, readable at once.
  PetLook get look => PetLook(
    kind: kindIn(_preferences),
    accessory: _byName(Accessory.values, _preferences.getString(_accessoryKey)),
    stage: GrowthStage.of(_missionsCounted),
  );

  /// Days whose mission was done, as far as they have been counted.
  int get _missionsCounted =>
      (_preferences.getInt(_missionsBeforeKey) ?? 0) +
      {...?_preferences.getStringList(_missionDaysKey)}.length;

  /// Whether the user wants the scene decorated for the time of year.
  bool get showsSeasons => _preferences.getBool(_seasonsKey) ?? true;

  Future<void> setShowsSeasons(bool value) =>
      _preferences.setBool(_seasonsKey, value);

  /// Everything about the companion, seen from [today]. Missions done
  /// since the last call are counted here, and gifts reached are given, for
  /// good.
  Future<Pet> load(DateTime today) async {
    final garden = await _gardenRepository.load(today);
    final stats = await _stats(today, garden);
    final finished = {...?_preferences.getStringList(_finishedKey)};
    final cutback = await _cutbackRepository?.load();
    final days = await _countMissions(today, garden, cutback);
    final reached = {
      for (final gift in gifts)
        if (days.total >= gift.missions) gift.id,
    };
    if (!finished.containsAll(reached)) {
      finished.addAll(reached);
      await _preferences.setStringList(_finishedKey, finished.toList());
    }
    if (!_preferences.containsKey(_homeKey)) {
      // The first home stands on the land at once, without being asked.
      for (final gift in gifts) {
        if (gift.reward case HomeReward(
          :final home,
        ) when finished.contains(gift.id)) {
          await setHome(home);
          break;
        }
      }
    }
    return Pet(
      look: look,
      mission: days.today,
      missionsDone: days.total,
      newMission: days.fresh,
      cutback: cutback,
      bonusTreats: _preferences.getInt(_bonusKey) ?? 0,
      home: _byName(HomeKind.values, _preferences.getString(_homeKey)),
      fed: _preferences.getInt(_fedKey) ?? 0,
      stats: stats,
      finished: Set.unmodifiable(finished),
      seen: {...?_preferences.getStringList(_seenKey)},
      yesterday: await _recap(previousDay(today), garden),
    );
  }

  Future<void> setKind(CompanionKind kind) =>
      _preferences.setString(_kindKey, kind.name);

  /// Null takes everything off.
  Future<void> setAccessory(Accessory? accessory) => accessory == null
      ? _preferences.remove(_accessoryKey)
      : _preferences.setString(_accessoryKey, accessory.name);

  /// Null leaves the hill empty, which is remembered: no home moves in by
  /// itself after that.
  Future<void> setHome(HomeKind? home) =>
      _preferences.setString(_homeKey, home?.name ?? '');

  /// One treat eaten.
  Future<void> feed() =>
      _preferences.setInt(_fedKey, (_preferences.getInt(_fedKey) ?? 0) + 1);

  /// The user has now been shown every gift in [ids], and that the last
  /// mission was done.
  Future<void> markSeen(Set<String> ids) async {
    await _preferences.setStringList(_seenKey, ids.toList());
    await _preferences.remove(_missionNewKey);
  }

  /// How grown the companion was when the user last saw it grow; null
  /// before the first look.
  GrowthStage? get seenStage =>
      _byName(GrowthStage.values, _preferences.getString(_stageSeenKey));

  Future<void> setSeenStage(GrowthStage stage) =>
      _preferences.setString(_stageSeenKey, stage.name);

  /// How far the story of the garden was when the user last saw it go on;
  /// null before the first look.
  GardenChapter? get seenChapter =>
      _byName(GardenChapter.values, _preferences.getString(_chapterSeenKey));

  Future<void> setSeenChapter(GardenChapter chapter) =>
      _preferences.setString(_chapterSeenKey, chapter.name);

  /// The mission of today, and the days whose mission was done. A day counts
  /// once, whatever its mission was.
  Future<({DailyMission today, int total, DailyMission? fresh})> _countMissions(
    DateTime today,
    Garden garden,
    CutbackPlan? cutback,
  ) async {
    final days = [
      for (var back = _missionDays - 1; back >= 0; back--)
        DateTime(today.year, today.month, today.day - back),
    ];
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT day, COUNT(*) AS n FROM completions WHERE day >= ? GROUP BY day',
      [dayKey(days.first)],
    );
    final doneOn = {
      for (final row in rows) row['day']! as String: row['n']! as int,
    };

    // From here to the writing nothing waits: another look in between must
    // not count a day twice.
    final stored = _preferences.getStringList(_missionDaysKey);
    final counted = {...?stored};
    // Who was here before there was one mission a day keeps their good days.
    final before =
        _preferences.getInt(_missionsBeforeKey) ??
        garden.stepsByDay.entries
            .where(
              (day) =>
                  day.value >= plantFullSteps &&
                  day.key.compareTo(dayKey(days.first)) < 0,
            )
            .length;
    var bonus = _preferences.getInt(_bonusKey) ?? 0;
    var news = _preferences.getString(_missionNewKey);
    final missionOn = <String, DailyMission>{};
    for (final day in days) {
      final key = dayKey(day);
      final earlier = counted.where((other) => other.compareTo(key) < 0).length;
      final mission = switch (cutback?.dayOn(day)) {
        final planned? when planned.used != null => WithinMission(planned),
        _ => ItemsMission.after(before + earlier, done: doneOn[key] ?? 0),
      };
      missionOn[key] = mission;
      if (!mission.isDone || !counted.add(key)) continue;
      // Days from before the first look gave their treats back then.
      if (stored == null && key != dayKey(today)) continue;
      bonus += DailyMission.treats;
      news = key;
    }
    if (stored == null || counted.length > stored.length) {
      await Future.wait([
        _preferences.setStringList(_missionDaysKey, counted.toList()),
        _preferences.setInt(_missionsBeforeKey, before),
        _preferences.setInt(_bonusKey, bonus),
        if (news != null) _preferences.setString(_missionNewKey, news),
      ]);
    }
    return (
      today: missionOn[dayKey(today)]!,
      total: before + counted.length,
      fresh: news == null ? null : missionOn[news],
    );
  }

  /// What happened on [day].
  Future<DayRecap> _recap(DateTime day, Garden garden) async {
    final db = await _databaseService.database;
    final key = dayKey(day);
    final done = await db.rawQuery(
      'SELECT COUNT(*) AS n FROM completions WHERE day = ?',
      [key],
    );
    final rows = await db.rawQuery(
      'SELECT outcome, COUNT(*) AS n FROM intercept_events '
      'WHERE day = ? GROUP BY outcome',
      [key],
    );
    final byOutcome = {
      for (final row in rows) row['outcome']! as String: row['n']! as int,
    };
    final finished = done.first['n']! as int;
    final walkedAway = byOutcome[InterceptOutcome.resisted.name] ?? 0;
    final opened = byOutcome[InterceptOutcome.continued.name] ?? 0;
    final since = DateTime.tryParse(
      _preferences.getString(_quietSinceKey) ?? '',
    );
    return DayRecap(
      done: finished,
      walkedAway: walkedAway,
      opened: opened,
      bloomed: garden.plantOn(day).isBloomed,
      wasQuiet:
          opened == 0 &&
          since != null &&
          !day.isBefore(since) &&
          !(await _blockerRepository.breakDays()).contains(key),
    );
  }

  Future<PetStats> _stats(DateTime today, Garden garden) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT day, outcome, COUNT(*) AS n FROM intercept_events '
      'GROUP BY day, outcome',
    );
    var walkAways = 0;
    // With blocking off, no opening was written down; that is not a quiet day.
    final openedOn = await _blockerRepository.breakDays();
    for (final row in rows) {
      if (row['outcome'] == InterceptOutcome.resisted.name) {
        walkAways += row['n']! as int;
      } else {
        openedOn.add(row['day']! as String);
      }
    }
    final done = await db.rawQuery('SELECT COUNT(*) AS n FROM completions');
    final since = await _quietSince(today);
    return PetStats(
      walkAways: walkAways,
      quietDays: since == null ? 0 : _quietDays(since, today, openedOn),
      blooms: garden.stepsByDay.values
          .where((steps) => steps >= plantFullSteps)
          .length,
      itemsDone: done.first['n']! as int,
      steps: garden.stepsByDay.values.fold(0, (sum, steps) => sum + steps),
    );
  }

  /// The first day from which a day without a record means a day without
  /// opening: the day the companion was first seen ready to step in.
  Future<DateTime?> _quietSince(DateTime today) async {
    final stored = _preferences.getString(_quietSinceKey);
    if (stored != null) return DateTime.tryParse(stored);
    try {
      final isReady =
          await _blockerRepository.isEnabled() &&
          ((await _blockerRepository.blockedPackages()).isNotEmpty ||
              (await _blockerRepository.selection()).total > 0);
      if (!isReady) return null;
    } on Exception catch (error, stackTrace) {
      debugPrint('Reading the blocker state failed: $error\n$stackTrace');
      return null;
    }
    await _preferences.setString(_quietSinceKey, dayKey(today));
    return today;
  }

  /// Finished days from [since] on which no blocked app was opened.
  int _quietDays(DateTime since, DateTime today, Set<String> openedOn) {
    var count = 0;
    var day = DateTime(today.year, today.month, today.day - 1);
    final first = DateTime(since.year, since.month, since.day);
    for (var i = 0; i < _maxQuietDays && !day.isBefore(first); i++) {
      if (!openedOn.contains(dayKey(day))) count++;
      day = DateTime(day.year, day.month, day.day - 1);
    }
    return count;
  }

  static T? _byName<T extends Enum>(List<T> values, String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}
