import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/blocking.dart';
import '../../domain/models/day.dart';
import '../../domain/models/garden_story.dart';
import '../../domain/models/journey.dart';
import '../../domain/models/pet.dart';
import '../../domain/models/plant.dart';
import '../../domain/models/wake.dart';
import '../services/database_service.dart';
import 'blocker_repository.dart';
import 'garden_repository.dart';

/// The companion's look and what was earned for it. Missions are counted
/// from what is already stored (finished items, choices on the pause
/// screen); only the look, the treats eaten and what was already earned are
/// kept here.
class PetRepository {
  PetRepository({
    required SharedPreferences preferences,
    required DatabaseService databaseService,
    required GardenRepository gardenRepository,
    required BlockerRepository blockerRepository,
    GrowthStage Function()? stage,
  }) : _preferences = preferences,
       _databaseService = databaseService,
       _gardenRepository = gardenRepository,
       _blockerRepository = blockerRepository,
       _stage = stage;

  static const _kindKey = 'pet_kind';
  static const _accessoryKey = 'pet_accessory';
  static const _homeKey = 'pet_home';
  static const _fedKey = 'pet_fed';
  static const _finishedKey = 'pet_finished';
  static const _seenKey = 'pet_seen';
  static const _quietSinceKey = 'pet_quiet_since';
  static const _weekClaimedKey = 'pet_week_claimed';
  static const _dayClaimedKey = 'pet_day_claimed';
  static const _bonusKey = 'pet_bonus_treats';
  static const _weekNewKey = 'pet_week_new';
  static const _stageSeenKey = 'pet_stage_seen';
  static const _seasonsKey = 'pet_seasons';
  static const _chapterSeenKey = 'pet_chapter_seen';

  /// Quiet days are looked for this far back at most.
  static const _maxQuietDays = 366;

  final SharedPreferences _preferences;
  final DatabaseService _databaseService;
  final GardenRepository _gardenRepository;
  final BlockerRepository _blockerRepository;

  /// How grown the companion is, for its look.
  final GrowthStage Function()? _stage;

  /// The shape chosen for the companion, for those that only need that.
  static CompanionKind kindIn(SharedPreferences preferences) =>
      _byName(CompanionKind.values, preferences.getString(_kindKey)) ??
      CompanionKind.pebble;

  /// How the companion looks, readable at once.
  PetLook get look => PetLook(
    kind: kindIn(_preferences),
    accessory: _byName(Accessory.values, _preferences.getString(_accessoryKey)),
    stage: _stage?.call(),
  );

  /// Whether the user wants the scene decorated for the time of year.
  bool get showsSeasons => _preferences.getBool(_seasonsKey) ?? true;

  Future<void> setShowsSeasons(bool value) =>
      _preferences.setBool(_seasonsKey, value);

  /// Everything about the companion, seen from [today]. Missions reached
  /// since the last call are finished here, for good.
  Future<Pet> load(DateTime today) async {
    final garden = await _gardenRepository.load(today);
    final stats = await _stats(today, garden);
    final finished = {...?_preferences.getStringList(_finishedKey)};
    final reached = {
      for (final mission in missions)
        if (stats.valueOf(mission.metric) >= mission.target) mission.id,
    };
    if (!finished.containsAll(reached)) {
      finished.addAll(reached);
      await _preferences.setStringList(_finishedKey, finished.toList());
    }
    if (!_preferences.containsKey(_homeKey)) {
      // The first home stands on the land at once, without being asked.
      for (final mission in missions) {
        if (mission.reward case HomeReward(
          :final home,
        ) when finished.contains(mission.id)) {
          await setHome(home);
          break;
        }
      }
    }
    final days = await _lastDays(today, garden);
    final week = _week(today, days);
    await _claimWeek(today, week);
    await _claimDays(days);
    return Pet(
      look: look,
      week: week,
      today: _goalsOf(days[dayKey(today)]!),
      bonusTreats: _preferences.getInt(_bonusKey) ?? 0,
      newWeekly: [
        for (final name
            in _preferences.getStringList(_weekNewKey) ?? const <String>[])
          ?_byName(WeeklyGoal.values, name),
      ],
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

  /// The user has now been shown every mission in [ids], and every weekly
  /// goal reached so far.
  Future<void> markSeen(Set<String> ids) async {
    await _preferences.setStringList(_seenKey, ids.toList());
    await _preferences.remove(_weekNewKey);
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

  /// Each of the last seven days, which always reach back to Monday: items
  /// finished, apps walked away from, and the steps its plant grew in
  /// [garden], where a focus session is one too.
  Future<Map<String, _DayCounts>> _lastDays(
    DateTime today,
    Garden garden,
  ) async {
    final keys = [
      for (var back = 6; back >= 0; back--)
        dayKey(DateTime(today.year, today.month, today.day - back)),
    ];
    final db = await _databaseService.database;
    final done = await db.rawQuery(
      'SELECT day, COUNT(*) AS n FROM completions WHERE day >= ? GROUP BY day',
      [keys.first],
    );
    final walked = await db.rawQuery(
      'SELECT day, COUNT(*) AS n FROM intercept_events '
      'WHERE day >= ? AND outcome = ? GROUP BY day',
      [keys.first, InterceptOutcome.resisted.name],
    );
    Map<String, int> byDay(List<Map<String, Object?>> rows) => {
      for (final row in rows) row['day']! as String: row['n']! as int,
    };
    final doneOn = byDay(done);
    final walkedOn = byDay(walked);
    return {
      for (final key in keys)
        key: (
          done: doneOn[key] ?? 0,
          walked: walkedOn[key] ?? 0,
          steps: garden.stepsByDay[key] ?? 0,
        ),
    };
  }

  /// How far each weekly goal is in the week of [today].
  Map<WeeklyGoal, int> _week(DateTime today, Map<String, _DayCounts> days) {
    final monday = dayKey(weekStart(today));
    final week = [
      for (final MapEntry(key: day, value: counts) in days.entries)
        if (day.compareTo(monday) >= 0) counts,
    ];
    return {
      WeeklyGoal.items: week.fold(0, (sum, day) => sum + day.done),
      WeeklyGoal.walkAways: week.fold(0, (sum, day) => sum + day.walked),
      WeeklyGoal.blooms: week
          .where((day) => day.steps >= plantFullSteps)
          .length,
    };
  }

  /// Gives the treats of every goal reached this week, once.
  Future<void> _claimWeek(DateTime today, Map<WeeklyGoal, int> week) async {
    final monday = dayKey(weekStart(today));
    final fresh = await _claim(
      _weekClaimedKey,
      {
        for (final goal in WeeklyGoal.values)
          if ((week[goal] ?? 0) >= goal.target)
            '$monday:${goal.name}': goal.treats,
      },
      periods: {monday},
    );
    if (fresh.isEmpty) return;
    // Kept until the user has been told.
    await _preferences.setStringList(_weekNewKey, [
      ...?_preferences.getStringList(_weekNewKey),
      for (final entry in fresh) entry.split(':').last,
    ]);
  }

  /// Gives the treat of every small goal reached on [days], once. The days
  /// before today count too, so nobody has to come by before midnight.
  Future<void> _claimDays(Map<String, _DayCounts> days) =>
      _claim(_dayClaimedKey, {
        for (final MapEntry(key: day, value: counts) in days.entries)
          for (final MapEntry(key: goal, value: count) in _goalsOf(
            counts,
          ).entries)
            if (count >= goal.target) '$day:${goal.name}': DailyGoal.treats,
      }, periods: days.keys.toSet());

  /// Adds the treats of the entries in [reached] ('day:goal' to treats)
  /// that were not claimed before, and returns those entries. Claims from
  /// outside [periods] are over and need no remembering.
  Future<List<String>> _claim(
    String key,
    Map<String, int> reached, {
    required Set<String> periods,
  }) async {
    final claimed = {
      for (final entry in _preferences.getStringList(key) ?? const <String>[])
        if (periods.contains(entry.split(':').first)) entry,
    };
    final fresh = [
      for (final entry in reached.keys)
        if (claimed.add(entry)) entry,
    ];
    if (fresh.isEmpty) return fresh;
    var bonus = _preferences.getInt(_bonusKey) ?? 0;
    for (final entry in fresh) {
      bonus += reached[entry]!;
    }
    // Both at once: another look in between must not claim them again.
    await Future.wait([
      _preferences.setStringList(key, claimed.toList()),
      _preferences.setInt(_bonusKey, bonus),
    ]);
    return fresh;
  }

  /// How far the small goals of a day are, from what was done on it.
  Map<DailyGoal, int> _goalsOf(_DayCounts day) => {
    DailyGoal.items: day.done,
    DailyGoal.walkAways: day.walked,
    DailyGoal.bloom: day.steps >= plantFullSteps ? 1 : 0,
  };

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
    // A morning with several alarms is still one morning.
    final wakes = await db.rawQuery(
      'SELECT COUNT(DISTINCT day) AS n FROM alarm_wakes '
      'WHERE outcome = ? AND seconds <= ?',
      ['up', Wake.onTimeSeconds],
    );
    final since = await _quietSince(today);
    return PetStats(
      walkAways: walkAways,
      quietDays: since == null ? 0 : _quietDays(since, today, openedOn),
      blooms: garden.stepsByDay.values
          .where((steps) => steps >= plantFullSteps)
          .length,
      itemsDone: done.first['n']! as int,
      streak: garden.streak,
      wakeUps: wakes.first['n']! as int,
      steps: garden.stepsByDay.values.fold(0, (sum, steps) => sum + steps),
      countsQuietDays: since != null,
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

/// What one day came to.
typedef _DayCounts = ({int done, int walked, int steps});
