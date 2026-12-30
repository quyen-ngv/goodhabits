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
