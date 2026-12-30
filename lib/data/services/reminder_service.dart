import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the daily nudges for tasks.
abstract interface class ReminderService {
  /// Asks the user to allow notifications. Returns whether they are allowed.
  Future<bool> requestPermission();

  /// Shows a reminder for [taskId] every day at [minutes] after midnight.
  Future<void> scheduleDaily({
    required int taskId,
    required String title,
    required int minutes,
  });

  Future<void> cancel(int taskId);
}

/// Text for a reminder, resolved when it is scheduled so it follows the
/// language in use at that moment.
typedef ReminderTexts = ({String body, String channelName});

class LocalNotificationReminderService implements ReminderService {
  LocalNotificationReminderService({required ReminderTexts Function() texts})
    : _texts = texts;

  static const _channelId = 'reminders';

  final ReminderTexts Function() _texts;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _ensureReady() => _ready ??= _init();

  Future<void> _init() async {
    tz_data.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } on Exception catch (error) {
      // Falls back to UTC; reminders still fire, at an offset.
      debugPrint('Could not resolve the local time zone: $error');
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureReady();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    return await ios?.requestPermissions(alert: true, sound: true) ?? false;
  }

  @override
  Future<void> scheduleDaily({
    required int taskId,
    required String title,
    required int minutes,
  }) async {
    // Asking here means the prompt appears the first time a reminder is
    // wanted, not at launch. It is a no-op once the user has answered.
    await requestPermission();
    final texts = _texts();
    await _plugin.zonedSchedule(
      id: taskId,
      title: title,
      body: texts.body,
      scheduledDate: _nextOccurrence(minutes),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(_channelId, texts.channelName),
        iOS: const DarwinNotificationDetails(),
      ),
      // Inexact is enough for a nudge and needs no extra permission.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel(int taskId) async {
    await _ensureReady();
    await _plugin.cancel(id: taskId);
  }

  tz.TZDateTime _nextOccurrence(int minutes) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minutes ~/ 60,
      minutes % 60,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }
}
