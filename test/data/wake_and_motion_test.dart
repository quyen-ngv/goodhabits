import 'package:companion/data/repositories/wake_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/motion_service.dart';
import 'package:companion/domain/models/alarm_mission.dart';
import 'package:companion/domain/models/wake.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  group('WakeRepository', () {
    late DatabaseService databaseService;
    late WakeRepository wakes;

    setUp(() {
      databaseService = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      wakes = WakeRepository(databaseService: databaseService);
    });

    tearDown(() => databaseService.close());

    Wake wake(
      DateTime rangAt, {
      int seconds = 40,
      bool isEmergency = false,
      AlarmMission mission = AlarmMission.match,
    }) => Wake(
      taskId: 1,
      title: 'Get up',
      rangAt: rangAt,
      seconds: seconds,
      mission: mission,
      isEmergency: isEmergency,
    );

    test('lists what was noted, newest first', () async {
      await wakes.add(wake(DateTime(2027, 1, 4, 6, 30)));
      await wakes.add(
        wake(
          DateTime(2027, 1, 5, 6, 30),
          seconds: 75,
          mission: AlarmMission.shake,
        ),
      );
      final listed = await wakes.recent();
      expect(listed.map((wake) => wake.rangAt.day), [5, 4]);
      expect(listed.first.mission, AlarmMission.shake);
      expect(listed.first.seconds, 75);
      expect(listed.first.isOnTime, isTrue);
    });

    test('counts the days in a row of getting up on time', () async {
      expect(await wakes.streak(DateTime(2027, 1, 6)), 0);
      await wakes.add(wake(DateTime(2027, 1, 3, 6, 30)));
      await wakes.add(wake(DateTime(2027, 1, 4, 6, 30)));
      // No alarm on the 5th: the row is neither longer nor broken.
      await wakes.add(wake(DateTime(2027, 1, 6, 6, 30)));
      expect(await wakes.streak(DateTime(2027, 1, 6)), 3);
      // Seen from a day before, the later ones do not count yet.
      expect(await wakes.streak(DateTime(2027, 1, 4)), 2);
    });

    test(
      'an emergency stop or half an hour of ringing breaks the row',
      () async {
        await wakes.add(wake(DateTime(2027, 1, 3, 6, 30)));
        await wakes.add(wake(DateTime(2027, 1, 4, 6, 30), isEmergency: true));
        await wakes.add(wake(DateTime(2027, 1, 5, 6, 30)));
        expect(await wakes.streak(DateTime(2027, 1, 5)), 1);

        await wakes.add(wake(DateTime(2027, 1, 6, 6, 30), seconds: 30 * 60));
        expect(await wakes.streak(DateTime(2027, 1, 6)), 0);
        // A second alarm that day, answered on time, mends it.
        await wakes.add(wake(DateTime(2027, 1, 6, 8)));
        expect(await wakes.streak(DateTime(2027, 1, 6)), 2);
      },
    );
  });

  group('counting movement', () {
    final start = DateTime(2027, 1, 1, 6, 30);
    DateTime at(int milliseconds) =>
        start.add(Duration(milliseconds: milliseconds));

    test('one swing of the arm is one shake', () {
      final counter = ShakeCounter();
      // Lying still.
      expect(counter.add(0.4, at(0)), isFalse);
      expect(counter.add(18, at(20)), isTrue);
      // The same swing, still strong a moment later.
      expect(counter.add(22, at(60)), isFalse);
      expect(counter.add(16, at(200)), isFalse);
      expect(counter.add(17, at(400)), isTrue);
    });

    test('a step is a dip and then a rise, not a phone held still', () {
      final counter = StepCounter();
      var steps = 0;
      // Held still: the pull of the earth and nothing else.
      for (var i = 0; i < 50; i++) {
        if (counter.add(9.8, at(i * 20))) steps++;
      }
      expect(steps, 0);
      // Four steps, half a second apart.
      for (var step = 0; step < 4; step++) {
        final from = 1000 + step * 500;
        if (counter.add(8.6, at(from))) steps++;
        if (counter.add(12.4, at(from + 150))) steps++;
        if (counter.add(12.0, at(from + 170))) steps++;
        if (counter.add(9.9, at(from + 300))) steps++;
      }
      expect(steps, 4);
    });

    test('a phone without the sensor says so', () async {
      await expectLater(
        const NoMotionService().shakes(),
        emitsError(isA<MotionUnavailable>()),
      );
    });
  });
}
