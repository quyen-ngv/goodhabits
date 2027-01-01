import 'dart:async';
import 'dart:math';

import 'package:companion/data/services/motion_service.dart';
import 'package:companion/domain/models/alarm_mission.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/alarm/alarm_trial.dart';
import 'package:companion/ui/features/alarm/view_models/alarm_view_model.dart';
import 'package:companion/ui/features/alarm/views/alarm_screen.dart';
import 'package:companion/ui/features/alarm/views/mission_picker.dart';
import 'package:companion/ui/features/alarm/views/mission_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/in_memory_task_repository.dart';

class _Motion implements MotionService {
  final moves = StreamController<void>.broadcast();

  @override
  Stream<void> shakes() => moves.stream;

  @override
  Stream<void> steps() => moves.stream;
}

void main() {
  late InMemoryTaskRepository tasks;
  late int taskId;

  setUp(() async {
    tasks = InMemoryTaskRepository();
    taskId = (await tasks.add(title: 'Get up', kind: TaskKind.habit)).id;
  });

  AlarmViewModel alarm(AlarmMission mission, {String? scanCode}) =>
      AlarmViewModel(
        taskId: taskId,
        taskRepository: tasks,
        mission: mission,
        scanCode: scanCode,
        random: Random(4),
        title: 'Get up',
      );

  Widget app(Widget home, {double textScale = 1}) => MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  );

  Future<void> show(
    WidgetTester tester,
    AlarmViewModel viewModel, {
    MotionService motion = const NoMotionService(),
    ScannerBuilder? scannerBuilder,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(
      app(
        AlarmScreen(
          viewModel: viewModel,
          onDone: () {},
          motion: motion,
          scannerBuilder: scannerBuilder,
        ),
        textScale: textScale,
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
  }

  final emergency = find.byKey(const ValueKey('alarm-emergency'));

  testWidgets('holding the big button for three seconds stops it', (
    tester,
  ) async {
    final viewModel = alarm(AlarmMission.hold);
    await show(tester, viewModel);
    expect(emergency, findsOneWidget);

    final hold = find.byKey(const ValueKey('alarm-hold'));
    await tester.ensureVisible(hold);
    await tester.pump();
    // Letting go early does not count.
    var finger = await tester.startGesture(tester.getCenter(hold));
    await tester.pump(const Duration(seconds: 1));
    await finger.up();
    await tester.pump(const Duration(seconds: 2));
    expect(viewModel.isFinished, isFalse);

    finger = await tester.startGesture(tester.getCenter(hold));
    // The press is taken for one after a moment; then the ring fills.
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(seconds: 3, milliseconds: 100));
    await finger.up();
    await tester.pump(const Duration(milliseconds: 400));

    expect(viewModel.isFinished, isTrue);
    expect(find.text('You are awake. Well done!'), findsOneWidget);
    expect(tasks.silenced, [taskId]);
  });

  testWidgets('three pictures matched stop it, with no numbers to read', (
    tester,
  ) async {
    final viewModel = alarm(AlarmMission.match);
    await show(tester, viewModel);
    expect(find.text('Tap the picture that is the same'), findsOneWidget);

    // A wrong picture says so and takes nothing away.
    final wrong = viewModel.match!.options.firstWhere(
      (option) => option != viewModel.match!.target,
    );
    await tester.tap(find.byKey(ValueKey('match-$wrong')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Not that one. Try again.'), findsOneWidget);

    for (var i = 0; i < AlarmGoal.rounds; i++) {
      expect(emergency, findsOneWidget);
      final target = find.byKey(ValueKey('match-${viewModel.match!.target}'));
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(viewModel.isFinished, isTrue);
  });

  testWidgets('shakes are counted as the phone feels them', (tester) async {
    final motion = _Motion();
    final viewModel = alarm(AlarmMission.shake);
    await show(tester, viewModel, motion: motion);
    expect(find.text('0 of ${AlarmGoal.shakes}'), findsOneWidget);

    for (var i = 0; i < 5; i++) {
      motion.moves.add(null);
    }
    await tester.pump();
    await tester.pump();
    expect(find.text('5 of ${AlarmGoal.shakes}'), findsOneWidget);

    for (var i = 5; i < AlarmGoal.shakes; i++) {
      motion.moves.add(null);
    }
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(viewModel.isFinished, isTrue);
  });

  testWidgets('a phone that cannot feel steps gets pictures instead', (
    tester,
  ) async {
    final viewModel = alarm(AlarmMission.steps);
    await show(tester, viewModel);
    await tester.pump(const Duration(milliseconds: 400));

    expect(viewModel.mission, AlarmMission.match);
    expect(
      find.byKey(ValueKey('match-${viewModel.match!.target}')),
      findsOneWidget,
    );
  });

  testWidgets('"I can\'t do this" changes shaking to pictures', (tester) async {
    final viewModel = alarm(AlarmMission.shake);
    await show(tester, viewModel, motion: _Motion());

    await tester.tap(find.text("I can't do this right now"));
    await tester.pump(const Duration(milliseconds: 400));

    expect(viewModel.mission, AlarmMission.match);
    expect(viewModel.isFinished, isFalse);
  });

  testWidgets('only the chosen code stops a scanning alarm', (tester) async {
    final viewModel = alarm(AlarmMission.scan, scanCode: 'toothpaste');
    await show(
      tester,
      viewModel,
      scannerBuilder: (onCode, onUnavailable) => Column(
        children: [
          TextButton(onPressed: () => onCode('cereal'), child: const Text('a')),
          TextButton(
            onPressed: () => onCode('toothpaste'),
            child: const Text('b'),
          ),
        ],
      ),
    );

    await tester.tap(find.text('a'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('That is a different code'), findsOneWidget);
    expect(viewModel.isFinished, isFalse);

    await tester.tap(find.text('b'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(viewModel.isFinished, isTrue);
  });

  testWidgets('every mission fits a small phone with large type', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    for (final mission in AlarmMission.values) {
      final viewModel = alarm(mission, scanCode: 'code');
      await show(
        tester,
        viewModel,
        motion: _Motion(),
        scannerBuilder: (_, _) => const Placeholder(),
        textScale: 2,
      );
      expect(tester.takeException(), isNull, reason: '$mission');
      // The way out for an emergency is never scrolled away.
      expect(emergency.hitTestable(), findsOneWidget, reason: '$mission');
      await tester.pumpWidget(const SizedBox());
    }
  });

  group('choosing how an alarm is turned off', () {
    Future<List<AlarmTrial>> open(
      WidgetTester tester, {
      AlarmMission initial = AlarmMission.match,
      bool allowsScan = true,
    }) async {
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final chosen = <AlarmTrial>[];
      await tester.pumpWidget(
        app(
          Scaffold(
            body: MissionPicker(
              initial: initial,
              allowsScan: allowsScan,
              onDone: chosen.add,
            ),
          ),
        ),
      );
      return chosen;
    }

    final save = find.byKey(const ValueKey('mission-save'));

    testWidgets('the easy way and the levels of sums can be chosen', (
      tester,
    ) async {
      final chosen = await open(tester);

      await tester.tap(find.byKey(const ValueKey('mission-hold')));
      await tester.pump();
      await tester.tap(save);
      expect(chosen.last.mission, AlarmMission.hold);

      // Sums start easy; harder ones are asked for.
      await tester.tap(find.byKey(const ValueKey('mission-math')));
      await tester.pump();
      await tester.tap(save);
      expect(chosen.last.mission, AlarmMission.mathEasy);

      await tester.tap(find.text('Hard'));
      await tester.pump();
      await tester.tap(save);
      expect(chosen.last.mission, AlarmMission.mathHard);
    });

    testWidgets('scanning is left out where no code can be kept', (
      tester,
    ) async {
      final chosen = await open(
        tester,
        initial: AlarmMission.scan,
        allowsScan: false,
      );
      expect(find.byKey(const ValueKey('mission-scan')), findsNothing);
      await tester.tap(save);
      expect(chosen.single.mission, AlarmMission.standard);
    });

    testWidgets('a scan cannot be saved before a code is chosen', (
      tester,
    ) async {
      await open(tester, initial: AlarmMission.scan);
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
    });
  });
}
