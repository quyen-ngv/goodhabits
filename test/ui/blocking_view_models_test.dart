import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/note_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/blocking/view_models/intercept_view_model.dart';
import 'package:companion/ui/features/notes/view_models/notes_view_model.dart';
import 'package:companion/ui/features/summary/view_models/summary_view_model.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

void main() {
  const instagram = 'com.instagram.android';
  final now = DateTime(2026, 3, 10, 9);

  late DatabaseService databaseService;
  late FakeBlockerService service;
  late BlockerRepository blocker;
  late InMemoryTaskRepository tasks;
  late SqliteGardenRepository garden;

  setUpAll(sqfliteFfiInit);

  setUp(() {
    databaseService = DatabaseService(
      factory: databaseFactoryFfi,
      path: inMemoryDatabasePath,
    );
    service = FakeBlockerService(
      installed: const [BlockTarget(package: instagram, label: 'Instagram')],
    );
    blocker = BlockerRepository(
      blockerService: service,
      databaseService: databaseService,
      clock: () => now,
    );
    tasks = InMemoryTaskRepository();
    garden = SqliteGardenRepository(databaseService: databaseService);
  });

  tearDown(() => databaseService.close());

  group('BlockedAppsViewModel', () {
    late BlockedAppsViewModel viewModel;

    setUp(() => viewModel = BlockedAppsViewModel(blockerRepository: blocker));

    test('loads installed apps with nothing blocked', () async {
      await viewModel.load();

      expect(viewModel.targets.single.label, 'Instagram');
      expect(viewModel.isBlocked(instagram), isFalse);
      expect(viewModel.isPermissionGranted, isFalse);
    });

    test('blocking and unblocking is passed to the platform', () async {
      await viewModel.load();

      await viewModel.setBlocked(instagram, blocked: true);
      expect(service.blocked, {instagram});
      expect(viewModel.isBlocked(instagram), isTrue);

      await viewModel.setBlocked(instagram, blocked: false);
      expect(service.blocked, isEmpty);
    });

    test('picks up the permission after the user grants it', () async {
      await viewModel.load();
      service.enabled = true;

      await viewModel.refreshPermission();

      expect(viewModel.isPermissionGranted, isTrue);
    });
  });

  group('InterceptViewModel', () {
    InterceptViewModel create() => InterceptViewModel(
      package: instagram,
      blockerRepository: blocker,
      taskRepository: tasks,
      gardenRepository: FakeGardenRepository()..resisted = 2,
      clock: () => now,
    );

    test('suggests up to three open items and skips finished ones', () async {
      for (final title in ['a', 'b', 'c', 'd']) {
        await tasks.add(title: title, kind: TaskKind.todo);
      }
      await tasks.setDone(taskId: 1, day: now, done: true);
      final viewModel = create();
      addTearDown(viewModel.dispose);

      await viewModel.load();

      expect(viewModel.appLabel, 'Instagram');
      expect(
        viewModel.plant.steps,
        2,
        reason: 'what the garden holds for today',
      );
      expect(viewModel.suggestions.map((item) => item.task.title), [
        'b',
        'c',
        'd',
      ]);
    });

    test('opening anyway is locked until the wait is over', () {
      fakeAsync((async) {
        final viewModel = create();
        viewModel.load();
        async.flushMicrotasks();

        expect(viewModel.canContinue, isFalse);
        expect(viewModel.secondsLeft, interceptWaitSeconds);

        async.elapse(const Duration(seconds: interceptWaitSeconds - 1));
        expect(viewModel.canContinue, isFalse);

        async.elapse(const Duration(seconds: 1));
        expect(viewModel.secondsLeft, 0);
        expect(viewModel.canContinue, isTrue);

        viewModel.dispose();
      });
    });

    test('a double tap records the choice once', () async {
      final viewModel = create();
      addTearDown(viewModel.dispose);
      await viewModel.load();

      await Future.wait([viewModel.leave(), viewModel.leave()]);

      expect((await blocker.countsFor(now)).resisted, 1);
      expect(service.goHomeCalls, 1);
    });
  });

  group('SummaryViewModel', () {
    test('combines finished items with scrolling choices', () async {
      await tasks.add(title: 'a', kind: TaskKind.todo);
      await tasks.add(title: 'b', kind: TaskKind.habit);
      await tasks.setDone(taskId: 1, day: now, done: true);
      await blocker.resist(instagram);
      await blocker.resist(instagram);
      await blocker.continueTo(instagram);
      final viewModel = SummaryViewModel(
        taskRepository: tasks,
        gardenRepository: garden,
        blockerRepository: blocker,
        clock: () => now,
      );

      await viewModel.load();

      expect(viewModel.done, 1);
      expect(viewModel.total, 2);
      expect(viewModel.counts.resisted, 2);
      expect(viewModel.counts.continued, 1);
      expect(viewModel.hasError, isFalse);
    });

    test('reports an error when the list cannot be read', () async {
      tasks.failNext = true;
      final viewModel = SummaryViewModel(
        taskRepository: tasks,
        gardenRepository: garden,
        blockerRepository: blocker,
        clock: () => now,
      );

      await viewModel.load();

      expect(viewModel.hasError, isTrue);
    });
  });

  group('NotesViewModel', () {
    late NotesViewModel viewModel;

    setUp(() {
      viewModel = NotesViewModel(
        noteRepository: SqliteNoteRepository(databaseService: databaseService),
      );
    });

    test('adds a trimmed note and ignores blank input', () async {
      await viewModel.add('  remember milk ');
      await viewModel.add('   ');

      expect(viewModel.notes.single.body, 'remember milk');
    });

    test('deletes a note', () async {
      await viewModel.add('remember milk');

      await viewModel.delete(viewModel.notes.single);

      expect(viewModel.notes, isEmpty);
    });
  });
}
