import 'dart:math';

import 'package:companion/data/repositories/craft_repository.dart';
import 'package:companion/data/repositories/focus_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/alarm_mission.dart';
import 'package:companion/domain/models/puzzle.dart';
import 'package:companion/domain/models/schedule.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/ui/features/alarm/view_models/alarm_view_model.dart';
import 'package:companion/ui/features/focus/view_models/focus_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/in_memory_task_repository.dart';

/// Remembers until when the paused apps were asked to stay shut.
class _Locks extends NoSurfaceService {
  DateTime? until;

  @override
  Future<void> setFocusUntil(DateTime? until) async => this.until = until;
}

void main() {
  final morning = DateTime(2026, 3, 10, 6, 30);

  group('AlarmViewModel', () {
    late InMemoryTaskRepository tasks;
    late AlarmViewModel viewModel;
    late int taskId;

    AlarmViewModel alarm(
      AlarmMission mission, {
      bool isTest = false,
      bool asksAwake = false,
      String? scanCode,
    }) => AlarmViewModel(
      taskId: isTest ? 0 : taskId,
      taskRepository: tasks,
      mission: mission,
      scanCode: scanCode,
      clock: () => morning,
      random: Random(7),
      isTest: isTest,
      asksAwake: asksAwake,
    );

    /// Gives the right answer to what is on screen.
    Future<void> solve(AlarmViewModel alarm) => alarm.answer(
      alarm.mission.isMath ? alarm.puzzle!.answer : alarm.match!.target,
    );

    /// Gives an answer that is wrong.
    Future<void> miss(AlarmViewModel alarm) => alarm.answer(
      alarm.mission.isMath
          ? alarm.puzzle!.options.firstWhere(
              (option) => option != alarm.puzzle!.answer,
            )
          : alarm.match!.options.firstWhere(
              (option) => option != alarm.match!.target,
            ),
    );

    setUp(() async {
      tasks = InMemoryTaskRepository();
      taskId = (await tasks.add(title: 'Get up', kind: TaskKind.habit)).id;
      viewModel = alarm(AlarmMission.mathHard);
      await viewModel.load();
    });

    test('rings on until three sums are right', () async {
      for (var i = 0; i < AlarmGoal.rounds - 1; i++) {
        await solve(viewModel);
      }
      expect(viewModel.isFinished, isFalse);
      expect(tasks.silenced, isEmpty);

      await solve(viewModel);

      expect(viewModel.isFinished, isTrue);
      expect(tasks.silenced, [taskId]);
      expect((await tasks.itemsFor(morning)).single.isDone, isTrue);
    });

    test(
      'the emergency way out stops the ringing and leaves the item open',
      () async {
        await viewModel.dismiss();

        expect(viewModel.isFinished, isTrue);
        expect(tasks.silenced, [taskId]);
        expect(tasks.askedAgain, isEmpty);
        expect((await tasks.itemsFor(morning)).single.isDone, isFalse);
      },
    );

    test('asks again later only when that is switched on', () async {
      final asking = alarm(AlarmMission.mathEasy, asksAwake: true);
      for (var i = 0; i < AlarmGoal.rounds; i++) {
        await solve(asking);
      }

      expect(asking.asksAgain, isTrue);
      expect(tasks.askedAgain, [taskId]);
    });

    test('a try-out touches nothing', () async {
      final trial = alarm(AlarmMission.match, isTest: true);
      for (var i = 0; i < AlarmGoal.rounds; i++) {
        await solve(trial);
      }

      expect(trial.isFinished, isTrue);
      expect(tasks.silenced, isEmpty);
    });

    test('a wrong answer keeps what was done so far', () async {
      await solve(viewModel);
      await solve(viewModel);
      await miss(viewModel);

      expect(viewModel.progress, 2);
      expect(viewModel.wasWrong, isTrue);
      expect(viewModel.wasEased, isFalse);
      expect(viewModel.isFinished, isFalse);

      await solve(viewModel);
      expect(viewModel.isFinished, isTrue);
    });

    test('two wrong answers in a row make the next sum easier', () async {
      bool isOneDigit(Puzzle puzzle) =>
          RegExp(r'^\d [+−] \d = \?$').hasMatch(puzzle.question);

      await miss(viewModel);
      expect(viewModel.wasEased, isFalse);
      await miss(viewModel);
      // Hard became medium.
      expect(viewModel.wasEased, isTrue);
      await miss(viewModel);
      await miss(viewModel);
      // Medium became easy: one-digit sums from here on.
      expect(viewModel.wasEased, isTrue);
      expect(isOneDigit(viewModel.puzzle!), isTrue);
      await miss(viewModel);
      await miss(viewModel);
      // It does not get easier than easy.
      expect(viewModel.wasEased, isFalse);
      expect(isOneDigit(viewModel.puzzle!), isTrue);
    });

    test('matching pictures gets fewer pictures after wrong taps', () async {
      final matching = alarm(AlarmMission.match);
      expect(matching.match!.options, hasLength(6));
      expect(matching.match!.options, contains(matching.match!.target));
      await miss(matching);
      await miss(matching);
      expect(matching.match!.options, hasLength(5));
      expect(matching.puzzle, isNull);
    });

    test('holding the button is enough for the simplest alarm', () async {
      final simple = alarm(AlarmMission.hold);
      expect(simple.goal, 1);
      // An answer means nothing to it.
      await simple.answer(0);
      expect(simple.isFinished, isFalse);
      await simple.holdDone();
      expect(simple.isFinished, isTrue);
      expect(tasks.silenced, [taskId]);
    });

    test('shakes and steps are counted up to their goal', () async {
      final shaking = alarm(AlarmMission.shake);
      for (var i = 0; i < AlarmGoal.shakes - 1; i++) {
        await shaking.addMotion();
      }
      expect(shaking.progress, AlarmGoal.shakes - 1);
      expect(shaking.isFinished, isFalse);
      await shaking.addMotion();
      expect(shaking.isFinished, isTrue);

      final walking = alarm(AlarmMission.steps, isTest: true);
      expect(walking.goal, AlarmGoal.steps);
      // Holding does nothing for an alarm that asks for steps.
      await walking.holdDone();
      expect(walking.progress, 0);
    });

    test('only the chosen code quiets a scanning alarm', () async {
      final scanning = alarm(AlarmMission.scan, scanCode: '8934567890123');
      await scanning.scanned('0000');
      expect(scanning.wasWrong, isTrue);
      expect(scanning.isFinished, isFalse);
      await scanning.scanned('8934567890123');
      expect(scanning.isFinished, isTrue);
    });

    test('a phone that cannot do the mission falls back to pictures', () {
      final shaking = alarm(AlarmMission.shake);
      shaking.fallBack();
      expect(shaking.mission, AlarmMission.match);
      expect(shaking.match, isNotNull);
      expect(shaking.goal, AlarmGoal.rounds);

      // A mission that needs nothing special stays what it is.
      viewModel.fallBack();
      expect(viewModel.mission, AlarmMission.mathHard);
    });

    test(
      'the alarm uses its own mission, else the one from the settings',
      () async {
        final own = await tasks.add(
          title: 'Run',
          kind: TaskKind.habit,
          schedule: const Schedule(isAlarm: true, mission: AlarmMission.hold),
        );
        final ringing = AlarmViewModel(
          taskId: own.id,
          taskRepository: tasks,
          mission: AlarmMission.mathHard,
        );
        await ringing.load();
        expect(ringing.mission, AlarmMission.hold);
        expect(ringing.title, 'Run');

        // "Get up" names none: the one from the settings stays.
        expect(viewModel.mission, AlarmMission.mathHard);

        // A scan with no code chosen could never be done.
        final codeless = await tasks.add(
          title: 'Teeth',
          kind: TaskKind.habit,
          schedule: const Schedule(isAlarm: true, mission: AlarmMission.scan),
        );
        final lost = AlarmViewModel(taskId: codeless.id, taskRepository: tasks);
        await lost.load();
        expect(lost.mission, AlarmMission.standard);
      },
    );
  });

  group('sums and pictures', () {
    test('easy sums stay within one digit and never go below nothing', () {
      final random = Random(3);
      for (var i = 0; i < 200; i++) {
        final puzzle = nextPuzzle(random, level: PuzzleLevel.easy);
        expect(puzzle.options, hasLength(4));
        expect(puzzle.options.toSet(), hasLength(4));
        expect(puzzle.options, contains(puzzle.answer));
        expect(puzzle.answer, inInclusiveRange(0, 18));
        expect(puzzle.options.every((option) => option >= 0), isTrue);
      }
    });

    test('every level has four different options with the answer', () {
      final random = Random(5);
      for (final level in PuzzleLevel.values) {
        for (var i = 0; i < 200; i++) {
          final puzzle = nextPuzzle(random, level: level);
          expect(puzzle.options.toSet(), hasLength(4), reason: '$level');
          expect(puzzle.options, contains(puzzle.answer), reason: '$level');
        }
      }
    });

    test('a round of pictures has the target among different pictures', () {
      final random = Random(9);
      for (var count = 2; count <= 6; count++) {
        final round = nextMatch(random, count: count);
        expect(round.options.toSet(), hasLength(count));
        expect(round.options, contains(round.target));
      }
    });
  });

  group('FocusViewModel', () {
    late DatabaseService databaseService;
    late FocusRepository focus;
    late FocusViewModel viewModel;
    late _Locks locks;
    late DateTime now;

    setUpAll(sqfliteFfiInit);

    setUp(() {
      now = morning;
      databaseService = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      focus = FocusRepository(
        databaseService: databaseService,
        clock: () => now,
      );
      locks = _Locks();
      viewModel = FocusViewModel(
        focusRepository: focus,
        surfaceService: locks,
        clock: () => now,
      );
    });

    tearDown(() async {
      viewModel.dispose();
      await databaseService.close();
    });

    test('a session that runs to the end is saved', () async {
      viewModel
        ..choose(15)
        ..start();
      now = now.add(const Duration(minutes: 15));

      await viewModel.onShown();

      expect(viewModel.stage, FocusStage.done);
      expect(await focus.totalsFor(now), (sessions: 1, minutes: 15));
      expect(viewModel.sessions, 1);
    });

    test('going to another app for long ends it and saves nothing', () async {
      viewModel.start();
      viewModel.onHidden(isScreenOn: true);
      now = now.add(const Duration(seconds: 40));

      await viewModel.onShown();

      expect(viewModel.stage, FocusStage.left);
      expect((await focus.totalsFor(now)).sessions, 0);
    });

    test(
      'a glance elsewhere and a locked phone both keep it running',
      () async {
        viewModel.start();
        viewModel.onHidden(isScreenOn: true);
        now = now.add(const Duration(seconds: 5));
        await viewModel.onShown();
        expect(viewModel.stage, FocusStage.running);

        viewModel.onHidden(isScreenOn: false);
        now = now.add(const Duration(minutes: 10));
        await viewModel.onShown();

        expect(viewModel.stage, FocusStage.running);
      },
    );

    test('paused apps are shut for as long as the session runs', () async {
      viewModel
        ..choose(25)
        ..start();

      expect(locks.until, now.add(const Duration(minutes: 25)));
      expect(viewModel.runningRemaining, const Duration(minutes: 25));

      viewModel.stop();

      expect(locks.until, isNull);
      expect(viewModel.runningRemaining, isNull);
    });

    test('stopping by hand leaves nothing behind', () async {
      viewModel.start();
      viewModel.stop();

      expect(viewModel.stage, FocusStage.idle);
      expect((await focus.totalsFor(now)).sessions, 0);
    });

    test('the end of a session is announced, and taken back when it is '
        'stopped', () {
      final announced = <DateTime?>[];
      final session = FocusViewModel(
        focusRepository: focus,
        surfaceService: locks,
        onEndChanged: (endsAt) async => announced.add(endsAt),
        clock: () => now,
      );
      addTearDown(session.dispose);

      session
        ..choose(25)
        ..start();
      expect(announced, [now.add(const Duration(minutes: 25))]);

      session.stop();
      expect(announced.last, isNull);
    });

    test('a session survives the app being closed', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      FocusViewModel open() => FocusViewModel(
        focusRepository: focus,
        surfaceService: locks,
        preferences: preferences,
        clock: () => now,
      );

      final first = open()
        ..choose(25)
        ..start();
      first.dispose();

      // Opened again ten minutes in: still running, fifteen minutes left.
      now = now.add(const Duration(minutes: 10));
      final second = open();
      expect(second.stage, FocusStage.running);
      expect(second.remaining, const Duration(minutes: 15));
      second.dispose();

      // Opened again after its time: it counts, once.
      now = now.add(const Duration(minutes: 30));
      final third = open();
      await Future<void>.delayed(Duration.zero);
      await third.load();
      expect(third.stage, FocusStage.done);
      expect(await focus.totalsFor(now), (sessions: 1, minutes: 25));
      third.dispose();

      final fourth = open();
      expect(fourth.stage, FocusStage.idle);
      expect((await focus.totalsFor(now)).sessions, 1);
      fourth.dispose();
    });

    group('the thing the companion makes', () {
      late CraftRepository crafts;
      late SharedPreferences preferences;

      FocusViewModel open() => FocusViewModel(
        focusRepository: focus,
        craftRepository: crafts,
        preferences: preferences,
        clock: () => now,
      );

      setUp(() async {
        SharedPreferences.setMockInitialValues({});
        preferences = await SharedPreferences.getInstance();
        crafts = CraftRepository(preferences: preferences, random: Random(1));
      });

      test('is finished when the session is', () async {
        final session = open()
          ..choose(15)
          ..start();
        addTearDown(session.dispose);
        final thing = session.shelf!.current;
        expect(thing, isNotNull);
        expect(session.craftProgress, 0);

        now = now.add(const Duration(minutes: 15));
        await session.onShown();

        expect(session.stage, FocusStage.done);
        expect(session.finishedCraft, thing);
        expect(session.shelf!.made, {thing: 1});

        session.reset();
        expect(session.finishedCraft, isNull);
        expect(session.shelf!.made, {thing: 1});
      });

      test('stays half done after a stop and goes on next time', () async {
        final session = open()
          ..choose(60)
          ..start();
        addTearDown(session.dispose);
        final thing = session.shelf!.current;
        now = now.add(const Duration(minutes: 30));
        session.stop();
        expect(session.craftProgress, 0.5);

        // A second stop with nothing running changes nothing.
        session.stop();
        expect(session.craftProgress, 0.5);

        session.start();
        expect(session.shelf!.current, thing);
        now = now.add(const Duration(minutes: 30));
        expect(session.craftProgress, 0.75);

        now = now.add(const Duration(minutes: 30));
        await session.onShown();
        expect(session.finishedCraft, thing);
        expect(session.shelf!.carried, 0);
      });

      test('keeps what was done until the user left', () async {
        final session = open()
          ..choose(60)
          ..start();
        addTearDown(session.dispose);
        now = now.add(const Duration(minutes: 15));
        session.onHidden(isScreenOn: true);
        now = now.add(const Duration(hours: 3));
        await session.onShown();

        expect(session.stage, FocusStage.left);
        expect(session.craftProgress, 0.25);
        expect(session.shelf!.made, isEmpty);
      });

      test('is finished once when the time ran out with the app '
          'closed', () async {
        final first = open()..start();
        final thing = first.shelf!.current;
        first.dispose();

        now = now.add(const Duration(hours: 1));
        final second = open();
        addTearDown(second.dispose);
        expect(second.stage, FocusStage.done);
        expect(second.finishedCraft, thing);
        // Lets the session be saved before the database is closed.
        await Future<void>.delayed(Duration.zero);
        await second.load();
        expect((await focus.totalsFor(now)).sessions, 1);

        final third = open();
        addTearDown(third.dispose);
        expect(third.stage, FocusStage.idle);
        expect(third.shelf!.made, {thing: 1});
      });
    });
  });
}
