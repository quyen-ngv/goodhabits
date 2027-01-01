import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/note_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';

void main() {
  late DatabaseService databaseService;
  var now = DateTime(2026, 3, 10, 9);

  setUpAll(sqfliteFfiInit);

  setUp(() {
    now = DateTime(2026, 3, 10, 9);
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
  });

  tearDown(() => databaseService.close());

  group('SqliteNoteRepository', () {
    late SqliteNoteRepository notes;

    setUp(() {
      notes = SqliteNoteRepository(
        databaseService: databaseService,
        clock: () => now,
      );
    });

    test('starts empty', () async {
      expect(await notes.all(), isEmpty);
    });

    test('lists notes newest first', () async {
      await notes.add('first');
      now = now.add(const Duration(minutes: 1));
      await notes.add('second');

      expect((await notes.all()).map((note) => note.body), ['second', 'first']);
    });

    test('deleting removes only that note', () async {
      final first = await notes.add('first');
      await notes.add('second');

      await notes.delete(first.id);

      expect((await notes.all()).single.body, 'second');
    });
  });

  group('BlockerRepository', () {
    const instagram = 'com.instagram.android';
    late FakeBlockerService service;
    late BlockerRepository blocker;

    setUp(() {
      service = FakeBlockerService(
        installed: const [BlockTarget(package: instagram, label: 'Instagram')],
      );
      blocker = BlockerRepository(
        blockerService: service,
        databaseService: databaseService,
        clock: () => now,
      );
    });

    test('counts are zero before anything happened', () async {
      final counts = await blocker.countsFor(now);

      expect(counts.resisted, 0);
      expect(counts.continued, 0);
    });

    test('resisting is counted and opens nothing', () async {
      await blocker.resist(instagram);

      expect((await blocker.countsFor(now)).resisted, 1);
      expect(service.passes, isEmpty);
      expect(service.goHomeCalls, 0);
    });

    test(
      'leaving is counted as resisted and goes to the home screen',
      () async {
        await blocker.leave(instagram);

        expect((await blocker.countsFor(now)).resisted, 1);
        expect(service.goHomeCalls, 1);
      },
    );

    test('continuing is counted and grants a timed pass', () async {
      await blocker.continueTo(instagram);

      expect((await blocker.countsFor(now)).continued, 1);
      expect(service.passes, {instagram: passMinutes});
    });

    test('the overview sets today against yesterday, app by app', () async {
      // Yesterday: one walk away. Today: one walk away, two openings.
      now = DateTime(2026, 3, 9, 20);
      await blocker.resist(instagram);
      now = DateTime(2026, 3, 10, 9);
      await blocker.resist(instagram);
      await blocker.continueTo(instagram);
      await blocker.continueTo(instagram);
      service.usageOf = (from, to) {
        if (from.day == 10) return {instagram: 600};
        if (from.day == 9) return {instagram: to.day == 9 ? 1200 : 3000};
        return {};
      };

      final progress = await blocker.progress();

      expect(progress.hasTimes, isTrue);
      expect(progress.seconds, 600);
      // Yesterday up to nine o'clock, not the whole of yesterday.
      expect(progress.secondsBefore, 1200);
      expect(progress.change, -600);
      expect(progress.week, [0, 0, 0, 0, 0, 3000, 600]);
      expect(progress.averageSeconds, 3000);
      expect(progress.walks, 1);
      expect(progress.opens, 2);
      expect(progress.yesterday.resisted, 1);
      expect(progress.waitedSeconds, 45);
      expect(progress.savedSeconds, passMinutes * 60);
      final app = progress.apps.single;
      expect(app.label, 'Instagram');
      expect(
        (app.seconds, app.secondsBefore, app.walks, app.opens),
        (600, 1200, 1, 2),
      );

      // The system forgets old days; what was written down stays.
      service.usageOf = (from, to) => from.day == 10 ? {instagram: 660} : {};
      expect((await blocker.progress()).week, [0, 0, 0, 0, 0, 3000, 660]);
    });

    test('without times from the system only the pauses are shown', () async {
      await blocker.resist(instagram);

      final progress = await blocker.progress();

      expect(progress.hasTimes, isFalse);
      expect(progress.secondsBefore, isNull);
      expect(progress.walks, 1);
      expect(progress.apps.single.walks, 1);
    });

    test('skipping again within minutes counts once', () async {
      await blocker.resist(instagram);
      now = now.add(const Duration(minutes: 3));
      await blocker.leave(instagram);
      expect((await blocker.countsFor(now)).resisted, 1);

      now = now.add(const Duration(minutes: resistWindowMinutes));
      await blocker.resist(instagram);
      expect((await blocker.countsFor(now)).resisted, 2);
    });

    test('the minutes asked for are added up', () async {
      await blocker.continueTo(instagram, minutes: 1);
      await blocker.continueTo(instagram, minutes: 15);

      final counts = await blocker.countsFor(now);
      expect(counts.continued, 2);
      expect(counts.minutes, 16);
      expect(service.passes, {instagram: 15});
    });

    test('a pass that has just run out is told from a fresh visit', () async {
      await blocker.continueTo(instagram, minutes: 5);
      expect(await blocker.endedPassMinutes(instagram), isNull);

      now = now.add(const Duration(minutes: 5, seconds: 2));
      expect(await blocker.endedPassMinutes(instagram), 5);

      now = now.add(const Duration(minutes: 10));
      expect(await blocker.endedPassMinutes(instagram), isNull);
    });

    test('counts belong to the day they happened on', () async {
      await blocker.resist(instagram);
      final tomorrow = now.add(const Duration(days: 1));

      expect((await blocker.countsFor(tomorrow)).resisted, 0);
    });

    test('label falls back to the package name for an unknown app', () async {
      expect(await blocker.labelFor(instagram), 'Instagram');
      expect(await blocker.labelFor('com.unknown.app'), 'com.unknown.app');
    });

    test('only supported installed apps are offered', () async {
      final targets = await blocker.availableTargets();

      expect(targets.single.label, 'Instagram');
    });
  });
}
