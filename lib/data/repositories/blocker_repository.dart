import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/block_window.dart';
import '../../domain/models/blocking.dart';
import '../../domain/models/day.dart';
import '../../domain/models/social_progress.dart';
import '../services/blocker_service.dart';
import '../services/database_service.dart';
import 'settings_repository.dart';

/// The apps the companion steps in front of, and what the user chose each
/// time it did.
class BlockerRepository {
  BlockerRepository({
    required BlockerService blockerService,
    required DatabaseService databaseService,
    SharedPreferences? preferences,
    DateTime Function() clock = DateTime.now,
  }) : _blockerService = blockerService,
       _preferences = preferences,
       _databaseService = databaseService,
       _clock = clock;

  final BlockerService _blockerService;
  final DatabaseService _databaseService;
  final DateTime Function() _clock;
  final SharedPreferences? _preferences;

  static const _windowsKey = 'block_windows';

  /// The hours in which nothing opens, one window of each kind: as the user
  /// left it, or as it is offered.
  List<BlockWindow> get windows {
    final saved = <BlockWindowKind, BlockWindow>{};
    try {
      final json = jsonDecode(_preferences?.getString(_windowsKey) ?? '[]');
      if (json is List) {
        for (final entry in json) {
          final window = BlockWindow.fromJson(entry);
          if (window != null) saved[window.kind] = window;
        }
      }
    } on FormatException catch (error) {
      debugPrint('Block windows unreadable: $error');
    }
    return [
      for (final kind in BlockWindowKind.values)
        saved[kind] ?? BlockWindow.suggested(kind),
    ];
  }

  Future<void> setWindows(List<BlockWindow> windows) async {
    await _preferences?.setString(
      _windowsKey,
      jsonEncode([for (final window in windows) window.toJson()]),
    );
    await _blockerService.setWindows(windows);
  }

  /// Tells the platform the hours again, for the start of the app: a
  /// restored backup or an update may have left it without them.
  Future<void> syncWindows() => _blockerService.setWindows(windows);

  /// The window that holds the apps shut now, or null.
  BlockSpan? get activeWindow => activeSpan(windows, _clock());

  /// How firmly the pause holds, as the user set it.
  Strictness get strictness => Strictness.byName(
    _preferences?.getString(SettingsRepository.strictnessKey),
  );

  static const _breakKey = 'blocking_off_until';

  /// Until when the user has switched blocking off, or null when it is on.
  DateTime? get breakUntil {
    final at = _preferences?.getInt(_breakKey) ?? 0;
    return at > _clock().millisecondsSinceEpoch
        ? DateTime.fromMillisecondsSinceEpoch(at)
        : null;
  }

  /// Switches blocking off for [length]. The apps stay on the list, so the
  /// time spent in them is still counted, and blocking comes back by itself.
  Future<void> startBreak(Duration length) async {
    final until = _clock().add(length);
    await _blockerService.setPausedUntil(until);
    await _preferences?.setInt(_breakKey, until.millisecondsSinceEpoch);
    await logChange(
      BlockChange.breakPackage,
      label: '${length.inMinutes}',
      blocked: false,
    );
  }

  /// Switches blocking back on before its time.
  Future<void> endBreak() async {
    await _blockerService.setPausedUntil(null);
    await _preferences?.remove(_breakKey);
    await logChange(BlockChange.breakPackage, label: '', blocked: true);
  }

  /// The days, as day keys, on which blocking was off for some time: nobody
  /// counted the openings then. One taken back within a minute is a slip.
  Future<Set<String>> breakDays() async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'block_changes',
      where: 'package = ?',
      whereArgs: [BlockChange.breakPackage],
      orderBy: 'id',
    );
    final days = <String>{};
    for (final (index, row) in rows.indexed) {
      if (row['blocked'] == 1) continue;
      final start = row['created_at']! as int;
      final minutes = int.tryParse(row['label']! as String) ?? 0;
      var end = start + minutes * Duration.millisecondsPerMinute;
      if (index + 1 < rows.length) {
        final next = rows[index + 1]['created_at']! as int;
        if (next < end) end = next;
      }
      if (end - start < Duration.millisecondsPerMinute) continue;
      // Never longer than a day, so it touches two days at most.
      days
        ..add(dayKey(DateTime.fromMillisecondsSinceEpoch(start)))
        ..add(dayKey(DateTime.fromMillisecondsSinceEpoch(end)));
    }
    return days;
  }

  /// Lets go of everything the platform keeps about the choice of apps.
  Future<void> forgetAll() async {
    await _blockerService.setPausedUntil(null);
    await _blockerService.setWindows(const []);
    await _blockerService.setBlockedPackages(const {});
  }

  /// Whether the chosen apps are kept from notifying while they are shut;
  /// null where there is nothing to switch.
  Future<bool?> isMuting() => _blockerService.isMuting();
  Future<void> setMuting(bool isMuting) => _blockerService.setMuting(isMuting);

  bool get isSupported => _blockerService.isSupported;
  Stream<String> get intercepts => _blockerService.intercepts;

  Future<String?> consumePendingIntercept() =>
      _blockerService.consumePendingIntercept();

  Future<bool> isEnabled() => _blockerService.isEnabled();

  /// Stops and restarts stepping in front of apps, keeping the choice of
  /// apps. Nothing is asked of the platform when nothing changed.
  Future<void> setSuspended(bool isSuspended) async {
    if (_isSuspended == isSuspended) return;
    _isSuspended = isSuspended;
    await _blockerService.setSuspended(isSuspended);
  }

  bool? _isSuspended;

  /// Whether nothing is kept shut for now, whatever is on the list.
  bool get isSuspended => _isSuspended ?? false;

  Future<void> openPermissionSettings() =>
      _blockerService.openPermissionSettings();

  /// Every app on this phone the user could choose: the ones people lose
  /// time in first, then the rest, each group by name.
  Future<List<BlockTarget>> availableTargets() async {
    final apps = [...await _blockerService.launchableApps()];
    apps.sort((a, b) {
      if (a.isTempting != b.isTempting) return a.isTempting ? -1 : 1;
      return a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });
    return apps;
  }

  final _icons = <String, Future<Uint8List?>>{};

  /// The icon of [package] as a PNG; null where there is none. Each icon is
  /// asked for once.
  Future<Uint8List?> iconFor(String package) =>
      _icons[package] ??= _blockerService
          .appIcon(package)
          .then<Uint8List?>(
            (icon) => icon,
            onError: (Object error) {
              debugPrint('Icon of $package failed: $error');
              return null;
            },
          );

  Future<Set<String>> blockedPackages() => _blockerService.blockedPackages();
  Future<void> setBlockedPackages(Set<String> packages) =>
      _blockerService.setBlockedPackages(packages);

  /// Writes down that [package] was put on the list or taken off it.
  Future<void> logChange(
    String package, {
    required String label,
    required bool blocked,
  }) async {
    final db = await _databaseService.database;
    await db.insert('block_changes', {
      'package': package,
      'label': label,
      'blocked': blocked ? 1 : 0,
      'created_at': _clock().millisecondsSinceEpoch,
    });
  }

  /// The newest changes to the list, newest first.
  Future<List<BlockChange>> changes({int limit = 30}) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'block_changes',
      orderBy: 'id DESC',
      limit: limit,
    );
    return [
      for (final row in rows)
        BlockChange(
          package: row['package']! as String,
          label: row['label']! as String,
          isBlocked: row['blocked'] == 1,
          at: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
        ),
    ];
  }

  /// When [package] was taken off the list, if that is the last thing that
  /// happened to it; null when it is on the list or was never on it.
  Future<DateTime?> removedAt(String package) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'block_changes',
      where: 'package = ?',
      whereArgs: [package],
      orderBy: 'id DESC',
      limit: 1,
    );
    if (rows.isEmpty || rows.single['blocked'] == 1) return null;
    return DateTime.fromMillisecondsSinceEpoch(
      rows.single['created_at']! as int,
    );
  }

  /// Whether the system picks the apps and draws the pause screen itself.
  bool get usesSystemShield => _blockerService.usesSystemShield;

  /// How much is chosen in the system's picker.
  Future<BlockSelection> selection() => _blockerService.selection();

  /// Opens the system's picker. Null if the user backed out.
  Future<BlockSelection?> pickTargets() => _blockerService.pickTargets();

  /// Display name of [package], falling back to the package name. Where the
  /// system hides what was chosen there is no readable fallback, so an
  /// unknown name is empty.
  Future<String> labelFor(String package) async {
    final targets = await _blockerService.installedTargets([package]);
    if (targets.isNotEmpty) return targets.first.label;
    return usesSystemShield ? '' : package;
  }

  /// Saves the choices made on the system's pause screen while the app was
  /// not in front. Returns how many there were.
  Future<int> importPlatformEvents() async {
    final events = await _blockerService.drainEvents();
    if (events.isEmpty) return 0;
    final db = await _databaseService.database;
    final batch = db.batch();
    // As in the app itself, walking away again and again within minutes is
    // one decision: only the first of a run is kept.
    final rows = await db.rawQuery(
      'SELECT MAX(created_at) AS at FROM intercept_events WHERE outcome = ?',
      [InterceptOutcome.resisted.name],
    );
    var lastResisted = rows.first['at'] as int?;
    const window = resistWindowMinutes * Duration.millisecondsPerMinute;
    final sorted = [...events]..sort((a, b) => a.at.compareTo(b.at));
    for (final event in sorted) {
      if (event.outcome == InterceptOutcome.resisted) {
        final at = event.at.millisecondsSinceEpoch;
        final last = lastResisted;
        if (last != null && at >= last && at - last < window) continue;
        lastResisted = at;
      }
      batch.insert(
        'intercept_events',
        _row(
          event.package,
          event.outcome,
          event.at,
          // The system's pause screen always opens for the usual minutes.
          minutes: event.outcome == InterceptOutcome.resisted ? 0 : passMinutes,
        ),
      );
    }
    await batch.commit(noResult: true);
    return events.length;
  }

  /// The user picked something better; nothing else happens.
  Future<void> resist(String package) => _recordResisted(package);

  /// The user walked away to the phone's home screen.
  Future<void> leave(String package) async {
    await _recordResisted(package);
    await _blockerService.goHome();
  }

  /// The user opens the app anyway, for [minutes].
  Future<void> continueTo(String package, {int minutes = passMinutes}) async {
    await _record(package, InterceptOutcome.continued, minutes: minutes);
    await _blockerService.grantPass(package, minutes);
  }

  /// The user opens the app at once with an emergency pass.
  Future<void> emergencyTo(String package, {int minutes = passMinutes}) async {
    await _record(package, InterceptOutcome.emergency, minutes: minutes);
    await _blockerService.grantPass(package, minutes);
  }

  /// Walking away counts once in [resistWindowMinutes], whichever app it
  /// was: skipping again and again within minutes is still one decision.
  Future<void> _recordResisted(String package) async {
    final db = await _databaseService.database;
    final now = _clock();
    final rows = await db.rawQuery(
      'SELECT MAX(created_at) AS at FROM intercept_events WHERE outcome = ?',
      [InterceptOutcome.resisted.name],
    );
    final last = rows.first['at'] as int?;
    if (last != null) {
      final since = now.millisecondsSinceEpoch - last;
      const window = resistWindowMinutes * Duration.millisecondsPerMinute;
      if (since >= 0 && since < window) return;
    }
    await _record(package, InterceptOutcome.resisted);
  }

  /// The minutes [package] was opened for when that time has only just run
  /// out, or null. It tells "your time is up" from a fresh visit.
  Future<int?> endedPassMinutes(String package) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'intercept_events',
      columns: ['minutes', 'created_at'],
      where: 'package = ? AND outcome IN (?, ?)',
      whereArgs: [
        package,
        InterceptOutcome.continued.name,
        InterceptOutcome.emergency.name,
      ],
      orderBy: 'created_at DESC',
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final minutes = (rows.single['minutes'] as num?)?.toInt() ?? 0;
    if (minutes <= 0) return null;
    final end =
        (rows.single['created_at']! as int) +
        minutes * Duration.millisecondsPerMinute;
    final late = _clock().millisecondsSinceEpoch - end;
    return late >= -5000 && late < 90000 ? minutes : null;
  }

  Future<InterceptCounts> countsFor(DateTime day) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT outcome, COUNT(*) AS n, SUM(minutes) AS minutes '
      'FROM intercept_events WHERE day = ? GROUP BY outcome',
      [dayKey(day)],
    );
    final byOutcome = {
      for (final row in rows) row['outcome']! as String: row['n']! as int,
    };
    var minutes = 0;
    for (final row in rows) {
      minutes += (row['minutes'] as num?)?.toInt() ?? 0;
    }
    return InterceptCounts(
      resisted: byOutcome[InterceptOutcome.resisted.name] ?? 0,
      continued: byOutcome[InterceptOutcome.continued.name] ?? 0,
      emergency: byOutcome[InterceptOutcome.emergency.name] ?? 0,
      minutes: minutes,
    );
  }

  /// Minutes of a usual day on the chosen apps, from the last seven days
  /// before today; null when too few of them are known. Android also knows
  /// the days from before this app was installed.
  Future<int?> usualMinutes() async {
    final now = _clock();
    final byDay = usesSystemShield
        ? await _blockerService.measuredMinutes()
        : await dailyMinutes(DateTime(now.year, now.month, now.day - 7));
    final known = [
      for (var back = 1; back <= 7; back++)
        ?byDay[dayKey(DateTime(now.year, now.month, now.day - back))],
    ];
    if (known.length < 3) return null;
    return (known.reduce((a, b) => a + b) / known.length).round();
  }

  /// Minutes on the paused apps by day key, from [from] up to now. Where
  /// the system tells only roughly or not at all how long apps were used, it
  /// is that, or else the minutes they were opened for. A day nobody knows
  /// about is left out.
  Future<Map<String, int>> dailyMinutes(DateTime from) async {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final db = await _databaseService.database;
    final todayUse = await _keepUsage([
      for (var back = progressDays; back >= 0; back--)
        DateTime(today.year, today.month, today.day - back),
    ], now);
    if (!usesSystemShield) {
      final rows = await db.rawQuery(
        'SELECT day, SUM(seconds) AS seconds FROM usage_days '
        'WHERE day >= ? GROUP BY day',
        [dayKey(from)],
      );
      return {
        // No row is written for a day so far without any use.
        if (todayUse != null) dayKey(today): 0,
        for (final row in rows)
          row['day']! as String: (row['seconds']! as num).toInt() ~/ 60,
      };
    }
    final rows = await db.rawQuery(
      'SELECT day, SUM(minutes) AS minutes FROM intercept_events '
      'WHERE day >= ? GROUP BY day',
      [dayKey(from)],
    );
    final measured = await _blockerService.measuredMinutes();
    return {
      // Every opening is written down, so a day without one is a zero.
      for (
        var day = DateTime(from.year, from.month, from.day);
        !day.isAfter(today);
        day = DateTime(day.year, day.month, day.day + 1)
      )
        dayKey(day): 0,
      for (final row in rows)
        row['day']! as String: (row['minutes'] as num?)?.toInt() ?? 0,
      for (final MapEntry(key: day, value: minutes) in measured.entries)
        if (day.compareTo(dayKey(from)) >= 0) day: minutes,
    };
  }

  /// Writes down what the system still knows about [days], oldest first and
  /// ending today, so a day it forgets later is not lost here. Returns
  /// today's seconds by app, or null where the system does not tell.
  Future<Map<String, int>?> _keepUsage(
    List<DateTime> days,
    DateTime now,
  ) async {
    final db = await _databaseService.database;
    Map<String, int>? todayUse;
    for (final (back, day) in days.reversed.indexed) {
      final isToday = back == 0;
      final use = await _usage(
        day,
        isToday ? now : DateTime(day.year, day.month, day.day + 1),
      );
      if (isToday) todayUse = use;
      // No answer for today: there will be none for the other days.
      if (use == null) break;
      final batch = db.batch();
      use.forEach((package, seconds) {
        if (seconds <= 0) return;
        batch.rawInsert(
          'INSERT OR REPLACE INTO usage_days (day, package, seconds) '
          'VALUES (?, ?, ?)',
          [dayKey(day), package, seconds],
        );
      });
      // A day just past without any use is worth knowing too. Further back
      // an empty answer may only mean the system has forgotten.
      if (!isToday &&
          back <= 2 &&
          use.values.every((seconds) => seconds <= 0)) {
        batch.rawInsert(
          'INSERT OR IGNORE INTO usage_days (day, package, seconds) '
          'VALUES (?, ?, 0)',
          [dayKey(day), ''],
        );
      }
      await batch.commit(noResult: true);
    }
    return todayUse;
  }

  /// Today on the paused apps, against yesterday and the days before.
  Future<SocialProgress> progress() async {
    final now = _clock();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = previousDay(today);
    final db = await _databaseService.database;
    final days = [
      for (var back = progressDays - 1; back >= 0; back--)
        DateTime(today.year, today.month, today.day - back),
    ];
    final todayUse = await _keepUsage(days, now);
    final kept = await db.rawQuery(
      'SELECT day, SUM(seconds) AS seconds FROM usage_days '
      'WHERE day >= ? GROUP BY day',
      [dayKey(days.first)],
    );
    final byDay = {
      for (final row in kept)
        row['day']! as String: (row['seconds'] as num?)?.toInt() ?? 0,
    };
    final before = todayUse == null
        ? null
        : await _usage(
            yesterday,
            DateTime(
              yesterday.year,
              yesterday.month,
              yesterday.day,
              now.hour,
              now.minute,
              now.second,
            ),
          );

    final counts = await countsFor(today);
    var waited = 0;
    // Each opening waited its turn on the ladder; an emergency pass skips
    // the wait.
    for (var opened = 0; opened < counts.continued; opened++) {
      waited += strictness.waitAfter(opened);
    }
    final rows = await db.rawQuery(
      'SELECT package, outcome, COUNT(*) AS n FROM intercept_events '
      'WHERE day = ? GROUP BY package, outcome',
      [dayKey(today)],
    );
    final walks = <String, int>{};
    final opens = <String, int>{};
    for (final row in rows) {
      final package = row['package']! as String;
      final n = row['n']! as int;
      final isWalk = row['outcome'] == InterceptOutcome.resisted.name;
      final into = isWalk ? walks : opens;
      into[package] = (into[package] ?? 0) + n;
    }
    final packages = {
      ...?todayUse?.keys,
      ...?before?.keys,
      ...walks.keys,
      ...opens.keys,
    };
    final apps = <AppUse>[];
    for (final package in packages) {
      final label = await labelFor(package);
      // Where the system hides which app it was there is nothing to show.
      if (label.isEmpty) continue;
      final app = AppUse(
        package: package,
        label: label,
        seconds: todayUse?[package] ?? 0,
        secondsBefore: before == null ? null : before[package] ?? 0,
        walks: walks[package] ?? 0,
        opens: opens[package] ?? 0,
      );
      if (app.seconds > 0 ||
          app.walks > 0 ||
          app.opens > 0 ||
          (app.secondsBefore ?? 0) > 0) {
        apps.add(app);
      }
    }
    apps.sort((a, b) {
      final bySeconds = b.seconds.compareTo(a.seconds);
      if (bySeconds != 0) return bySeconds;
      return (b.walks + b.opens).compareTo(a.walks + a.opens);
    });
    int sum(Map<String, int> use) =>
        use.values.fold(0, (total, seconds) => total + seconds);
    return SocialProgress(
      hasTimes: todayUse != null,
      seconds: todayUse == null ? 0 : sum(todayUse),
      secondsBefore: before == null ? null : sum(before),
      week: [for (final day in days) byDay[dayKey(day)] ?? 0],
      today: counts,
      yesterday: await countsFor(yesterday),
      waitedSeconds: waited,
      apps: apps,
    );
  }

  Future<Map<String, int>?> _usage(DateTime from, DateTime to) async {
    try {
      return await _blockerService.usage(from, to);
    } on Exception catch (error) {
      debugPrint('Usage from $from failed: $error');
      return null;
    }
  }

  Future<void> _record(
    String package,
    InterceptOutcome outcome, {
    int minutes = 0,
  }) async {
    final db = await _databaseService.database;
    await db.insert(
      'intercept_events',
      _row(package, outcome, _clock(), minutes: minutes),
    );
  }

  Map<String, Object> _row(
    String package,
    InterceptOutcome outcome,
    DateTime at, {
    int minutes = 0,
  }) => {
    'package': package,
    'outcome': outcome.name,
    'minutes': minutes,
    'day': dayKey(at),
    'created_at': at.millisecondsSinceEpoch,
  };
}
