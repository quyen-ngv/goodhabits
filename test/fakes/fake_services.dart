import 'dart:async';

import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/data/services/blocker_service.dart';
import 'package:companion/data/services/reminder_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/day.dart';
import 'package:companion/domain/models/plant.dart';

/// Records which reminders are scheduled instead of touching the system.
class FakeReminderService implements ReminderService {
  /// Task id → minutes after midnight.
  final scheduled = <int, int>{};
  bool failNext = false;

  @override
  Future<bool> requestPermission() async => true;

  @override
  Future<void> scheduleDaily({
    required int taskId,
    required String title,
    required int minutes,
  }) async {
    if (failNext) {
      failNext = false;
      throw Exception('notifications unavailable');
    }
    scheduled[taskId] = minutes;
  }

  @override
  Future<void> cancel(int taskId) async => scheduled.remove(taskId);
}

/// Stands in for the platform blocker and records what was asked of it.
class FakeBlockerService implements BlockerService {
  FakeBlockerService({this.installed = const [], this.enabled = false});

  final List<BlockTarget> installed;
  bool enabled;
  Set<String> blocked = {};
  final passes = <String, int>{};
  int goHomeCalls = 0;
  final _intercepts = StreamController<String>.broadcast();

  @override
  bool get isSupported => true;

  @override
  Stream<String> get intercepts => _intercepts.stream;

  @override
  Future<String?> consumePendingIntercept() async => null;

  @override
  Future<bool> isEnabled() async => enabled;

  @override
  Future<void> openPermissionSettings() async {}

  @override
  Future<List<BlockTarget>> installedTargets(List<String> candidates) async => [
    for (final target in installed)
      if (candidates.contains(target.package)) target,
  ];

  @override
  Future<Set<String>> blockedPackages() async => blocked;

  @override
  Future<void> setBlockedPackages(Set<String> packages) async =>
      blocked = packages;

  @override
  Future<void> grantPass(String package, int minutes) async =>
      passes[package] = minutes;

  @override
  Future<void> goHome() async => goHomeCalls++;
}

/// A garden with a fixed number of skipped scrolls and nothing in the past.
/// A garden whose today grows by [resisted] and, when [tasks] is given, by
/// the items finished there. [earlier] holds the steps of other days.
class FakeGardenRepository implements GardenRepository {
  FakeGardenRepository({this.tasks});

  final TaskRepository? tasks;
  int resisted = 0;
  Map<String, int> earlier = {};

  @override
  Future<Garden> load(DateTime today) async {
    final items = await tasks?.itemsFor(today) ?? const [];
    final steps = resisted + items.where((item) => item.isDone).length;
    return Garden(
      stepsByDay: {...earlier, if (steps > 0) dayKey(today): steps},
      today: today,
    );
  }
}
