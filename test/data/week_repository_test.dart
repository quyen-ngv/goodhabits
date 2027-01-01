import 'dart:io';
import 'dart:typed_data';

import 'package:companion/data/repositories/week_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // A Thursday: the last finished week is 9 to 15 March.
  final now = DateTime(2026, 3, 19, 10);
  final monday = DateTime(2026, 3, 9);
  final mondayBefore = DateTime(2026, 3, 2);
  late DatabaseService databaseService;
  late Directory folder;
  late WeekRepository weeks;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    folder = await Directory.systemTemp.createTemp('week');
    weeks = WeekRepository(
      databaseService: databaseService,
      directory: (_) async => folder.path,
      clock: () => now,
    );
  });

  tearDown(() async {
    await databaseService.close();
    await folder.delete(recursive: true);
  });

  DateTime after(DateTime first, int days) =>
      DateTime(first.year, first.month, first.day + days);

  Future<void> choose(DateTime day, String outcome, {int minutes = 0}) async {
    await (await databaseService.database).insert('intercept_events', {
      'package': 'app',
      'outcome': outcome,
      'day': dayKey(day),
      'created_at': day.millisecondsSinceEpoch,
      'minutes': minutes,
    });
  }

  Future<void> finish(DateTime day, int taskId) async {
    await (await databaseService.database).insert('completions', {
      'task_id': taskId,
      'day': dayKey(day),
    });
  }

  Future<void> use(DateTime day, int seconds) async {
    await (await databaseService.database).insert('usage_days', {
      'day': dayKey(day),
      'package': 'app',
      'seconds': seconds,
    });
  }

  test('without any data both weeks are empty', () async {
    final report = await weeks.load();

    expect(report.start, monday);
    expect(report.isEmpty, isTrue);
    expect(report.canCompare, isFalse);
  });

  test('each choice counts in its own week, this week not at all', () async {
    await choose(monday, 'resisted');
    await choose(after(monday, 6), 'resisted');
    await choose(monday, 'continued', minutes: 5);
    await choose(monday, 'emergency', minutes: 15);
    await choose(after(monday, -1), 'resisted');
    await choose(after(monday, 7), 'resisted');
    await choose(after(mondayBefore, -1), 'resisted');

    final report = await weeks.load();

    expect(report.week.walkedAway, 2);
    expect(report.week.opened, 2);
    expect(report.week.openedMinutes, 20);
    expect(report.before.walkedAway, 1);
  });

  test('a plant flowers on four steps of one day', () async {
    for (var task = 0; task < 3; task++) {
      await finish(monday, task);
      await finish(after(monday, 1), task);
    }
    await choose(monday, 'resisted');
    // A focus session is a step as well.
    await (await databaseService.database).insert('focus_sessions', {
      'minutes': 25,
      'day': dayKey(after(monday, 1)),
      'created_at': after(monday, 1).millisecondsSinceEpoch,
    });

    final report = await weeks.load();

    expect(report.week.done, 6);
    expect(report.week.bloomDays, [monday, after(monday, 1)]);
  });

  test('focus minutes are added up', () async {
    final db = await databaseService.database;
    for (final minutes in [25, 15]) {
      await db.insert('focus_sessions', {
        'minutes': minutes,
        'day': dayKey(monday),
        'created_at': monday.millisecondsSinceEpoch,
      });
    }

    expect((await weeks.load()).week.focusMinutes, 40);
  });

  test('times are told when both weeks are known whole', () async {
    for (var day = 0; day < 7; day++) {
      await use(after(monday, day), 600);
      await use(after(mondayBefore, day), 900);
    }

    final report = await weeks.load();

    expect(report.week.pausedSeconds, 4200);
    expect(report.before.pausedSeconds, 6300);
    expect(report.regainedSeconds, 2100);
  });

  test('times are not told when a day is missing in either week', () async {
    for (var day = 0; day < 7; day++) {
      if (day < 6) await use(after(monday, day), 600);
      await use(after(mondayBefore, day), 900);
    }

    final report = await weeks.load();

    expect(report.week.pausedSeconds, isNull);
    expect(report.before.pausedSeconds, isNull);
  });

  test('times are not compared when the list of apps changed', () async {
    for (var day = 0; day < 7; day++) {
      await use(after(monday, day), 600);
      await use(after(mondayBefore, day), 900);
    }
    await (await databaseService.database).insert('block_changes', {
      'package': 'app',
      'label': 'App',
      'blocked': 0,
      'created_at': after(monday, 2).millisecondsSinceEpoch,
    });

    expect((await weeks.load()).regainedSeconds, isNull);
  });

  test('the card is kept as a file', () async {
    final path = await weeks.saveCard(Uint8List.fromList([1, 2, 3]));

    expect(path, endsWith('.png'));
    expect(await File(path).readAsBytes(), [1, 2, 3]);
  });
}
