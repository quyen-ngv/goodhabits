import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../domain/models/day.dart';
import '../../domain/models/schedule.dart';

/// Schedules the nudges and the alarms for tasks.
abstract interface class ReminderService {
  /// Asks the user to allow notifications. Returns whether they are allowed.
  Future<bool> requestPermission();

  /// Shows a reminder for [taskId] at [minutes] after midnight on the days
  /// of [schedule]. With an alarm schedule the phone rings until the
  /// reminder is cancelled. With [onDay] it comes once, on that day.
  Future<void> scheduleDaily({
    required int taskId,
    required String title,
    required int minutes,
    Schedule schedule,
    DateTime? onDay,
  });

  /// Takes back every reminder of [taskId]. With [keepsCheck] a question
  /// its alarm is still waiting to ask stays.
  Future<void> cancel(int taskId, {bool keepsCheck = false});

  /// The task of each alarm the user opens from its notification.
  Stream<int> get alarms;

  /// The task whose alarm is ringing now, or null.
  Future<int?> ringingAlarm();

  /// Asks a few minutes from now whether the user is really up, and rings
  /// the alarm of [taskId] once more when nobody answers. Does nothing
  /// where the platform cannot do it.
  Future<void> scheduleAwakeCheck(int taskId);

  /// Shows one reminder for the event [eventId] at [when]. [slot] 0 is the
  /// one some days ahead and 1 the one on the day itself.
  Future<void> scheduleEvent({
    required int eventId,
    required int slot,
    required String title,
    required String body,
    required DateTime when,
  });

  /// Takes back both reminders of the event [eventId].
  Future<void> cancelEvent(int eventId);
}

/// Text for a reminder, resolved when it is scheduled so it follows the
/// language in use at that moment.
typedef ReminderTexts = ({
  String body,
  String channelName,
  String alarmBody,
  String alarmChannelName,
  String awakeTitle,
  String awakeBody,
  String awakeAction,
  String alarmStop,
  String alarmOpen,
});

class LocalNotificationReminderService implements ReminderService {
  LocalNotificationReminderService({required ReminderTexts Function() texts})
    : _texts = texts;

  /// A channel keeps the settings it was made with, so the one that
  /// vibrates has a name of its own.
  static const _channelId = 'reminders_v2';

  /// A short double buzz: wait, buzz, pause, buzz, in milliseconds.
  static final _buzz = Int64List.fromList([0, 220, 140, 220]);

  /// How a nudge shows on Android: on top, with its sound and a buzz.
  static AndroidNotificationDetails _nudge(String channelName) =>
      AndroidNotificationDetails(
        _channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: true,
        vibrationPattern: _buzz,
      );
  static const _alarmChannelId = 'alarms';
  static const _alarmPayload = 'alarm:';

  /// How long after an alarm is turned off the user is asked whether they
  /// are up, and how long they have to answer.
  static const _askAfter = Duration(minutes: 5);
  static const _ringAfter = Duration(minutes: 2);

  /// On Android alarms ring from a service of the app's own, which keeps
  /// ringing when a notification is swiped away or the app is closed.
  static const _native = MethodChannel('companion/alarms');

  static bool get _hasNativeAlarms =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// From iOS 26 the system itself rings alarms for an app, through
  /// silent mode and a Focus. Older iPhones answer that they cannot, and
  /// the alarm is then a notification.
  static bool get _hasSystemAlarms =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// What the system is told about an alarm it is to ring itself.
  @visibleForTesting
  static Map<String, Object?> systemAlarmArguments({
    required int taskId,
    required String title,
    required int minutes,
    required Schedule schedule,
    required ReminderTexts texts,
    DateTime? onDay,
  }) => {
    'taskId': taskId,
    'title': title,
    'stop': texts.alarmStop,
    'open': texts.alarmOpen,
    'minutes': minutes,
    // Monday is 1, as in [DateTime.weekday].
    'weekdays': [
      for (var day = 1; day <= 7; day++)
        if (schedule.hasWeekday(day)) day,
    ],
    // Days left out by hand cannot be told to the system.
    'hasSkipDays': schedule.skipDays.isNotEmpty,
    'onDay': onDay?.millisecondsSinceEpoch,
  };

  /// Ids are `_firstId + task * _slots + slot`. Slot 0 repeats every day,
  /// 1 to 7 repeat on one weekday, and the rest are single days ahead.
  static const _firstId = 1000000;
  static const _slots = 100;
  static const _firstSingle = 10;

  /// How far ahead single days are set when the schedule has rest days.
  static const _daysAhead = 28;

  /// An iPhone that cannot ring an alarm plays [_alarmSound] (in the app's
  /// own bundle) with the notification, and shows it again a minute and two
  /// minutes later, in these slots.
  static const _alarmSound = 'alarm.caf';
  static const _againSlots = [41, 42];

  /// Notification.FLAG_INSISTENT: the sound repeats until it is cancelled.
  static const _insistent = 4;

  final _alarms = StreamController<int>.broadcast();
  bool _hasCheckedLaunch = false;

  final ReminderTexts Function() _texts;
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _ensureReady() => _ready ??= _init();

  Future<void> _init() async {
    if (_hasNativeAlarms || _hasSystemAlarms) {
      _native.setMethodCallHandler((call) async {
        if (call.method == 'onAlarm' && call.arguments is int) {
          _alarms.add(call.arguments as int);
        }
      });
    }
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
      onDidReceiveNotificationResponse: (response) {
        final task = _alarmTask(response.payload);
        if (task != null) _alarms.add(task);
      },
    );
  }

  static int? _alarmTask(String? payload) =>
      payload != null && payload.startsWith(_alarmPayload)
      ? int.tryParse(payload.substring(_alarmPayload.length))
      : null;

  @override
  Stream<int> get alarms => _alarms.stream;

  @override
  Future<int?> ringingAlarm() async {
    await _ensureReady();
    if (_hasNativeAlarms || _hasSystemAlarms) {
      try {
        final ringing = await _native.invokeMapMethod<String, Object?>(
          'ringingAlarm',
        );
        if (ringing?['taskId'] case final int task) return task;
      } on MissingPluginException {
        // Falls through to the notifications.
      }
    }
    if (!_hasCheckedLaunch) {
      // The alarm itself may have started the app.
      _hasCheckedLaunch = true;
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch != null && launch.didNotificationLaunchApp) {
        final task = _alarmTask(launch.notificationResponse?.payload);
        if (task != null) return task;
      }
    }
    for (final shown in await _plugin.getActiveNotifications()) {
      final id = shown.id;
      if (shown.channelId == _alarmChannelId && id != null && id >= _firstId) {
        return (id - _firstId) ~/ _slots;
      }
    }
    return null;
  }

  @override
  Future<bool> requestPermission() async {
    await _ensureReady();
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android != null) {
      // Asking needs a screen of the app, and a to-do can be saved from a
      // notification without one.
      if (await android.areNotificationsEnabled() ?? false) return true;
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
    Schedule schedule = const Schedule(),
    DateTime? onDay,
  }) async {
    // Asking here means the prompt appears the first time a reminder is
    // wanted, not at launch. It is a no-op once the user has answered.
    await requestPermission();
    await cancel(taskId);
    final texts = _texts();
    if (schedule.isAlarm && _hasNativeAlarms) {
      try {
        await _native.invokeMethod<void>('setAlarm', {
          'taskId': taskId,
          'title': title,
          'body': texts.alarmBody,
          'channelName': texts.alarmChannelName,
          'minutes': minutes,
          'weekdays': schedule.weekdays,
          'skipDays': schedule.skipDays.toList(),
          'onDay': onDay == null ? null : dayKey(onDay),
        });
        return;
      } on MissingPluginException {
        // Falls through to a ringing notification.
      }
    }
    if (schedule.isAlarm && _hasSystemAlarms) {
      try {
        final isSet = await _native.invokeMethod<bool>(
          'setAlarm',
          systemAlarmArguments(
            taskId: taskId,
            title: title,
            minutes: minutes,
            schedule: schedule,
            texts: texts,
            onDay: onDay,
          ),
        );
        if (isSet ?? false) return;
      } on MissingPluginException {
        // Falls through to a ringing notification.
      } on PlatformException catch (error) {
        debugPrint('The system alarm was not set: $error');
      }
    }
    final details = NotificationDetails(
      android: schedule.isAlarm
          ? AndroidNotificationDetails(
              _alarmChannelId,
              texts.alarmChannelName,
              importance: Importance.max,
              priority: Priority.max,
              category: AndroidNotificationCategory.alarm,
              visibility: NotificationVisibility.public,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              sound: const UriAndroidNotificationSound(
                'content://settings/system/alarm_alert',
              ),
              fullScreenIntent: true,
              // It stays and keeps ringing until the puzzles are solved.
              ongoing: true,
              autoCancel: false,
              additionalFlags: Int32List.fromList([_insistent]),
            )
          : _nudge(texts.channelName),
      iOS: DarwinNotificationDetails(
        sound: schedule.isAlarm ? _alarmSound : null,
      ),
    );
    Future<void> at(
      int slot,
      tz.TZDateTime when, [
      DateTimeComponents? repeat,
    ]) => _schedule(
      id: _id(taskId, slot),
      title: title,
      body: schedule.isAlarm ? texts.alarmBody : texts.body,
      when: when,
      details: details,
      isAlarm: schedule.isAlarm,
      payload: schedule.isAlarm ? '$_alarmPayload$taskId' : null,
      repeat: repeat,
    );

    /// Only for the next time it rings: a repeat would come back a minute
    /// after the alarm was turned off.
    Future<void> again(tz.TZDateTime? when) async {
      if (when == null || !schedule.isAlarm || !_hasSystemAlarms) return;
      for (final (index, slot) in _againSlots.indexed) {
        await at(slot, when.add(Duration(minutes: index + 1)));
      }
    }

    final now = tz.TZDateTime.now(tz.local);
    if (onDay != null) {
      final when = tz.TZDateTime(
        tz.local,
        onDay.year,
        onDay.month,
        onDay.day,
        minutes ~/ 60,
        minutes % 60,
      );
      if (when.isAfter(now)) {
        await at(_firstSingle, when);
        await again(when);
      }
      return;
    }
    final days = [
      for (var ahead = 0; ahead <= _daysAhead; ahead++)
        tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + ahead,
          minutes ~/ 60,
          minutes % 60,
        ),
    ].where((day) => day.isAfter(now)).toList();

    await again(days.where(schedule.isOn).firstOrNull);
    if (schedule.hasSkipFrom(now)) {
      // A repeating reminder cannot leave single dates out. So only the
      // weekdays with a rest day ahead are set one by one, renewed whenever
      // the app is opened; the others repeat and never fall silent.
      for (final (index, day) in days.indexed) {
        if (schedule.skipsWeekdayFrom(day.weekday, now)) {
          if (schedule.isOn(day)) await at(_firstSingle + index, day);
        } else if (index < 7 && schedule.hasWeekday(day.weekday)) {
          await at(day.weekday, day, DateTimeComponents.dayOfWeekAndTime);
        }
      }
    } else if (schedule.isEveryDay) {
      await at(0, days.first, DateTimeComponents.time);
    } else {
      for (final day in days.take(7)) {
        if (schedule.hasWeekday(day.weekday)) {
          await at(day.weekday, day, DateTimeComponents.dayOfWeekAndTime);
        }
      }
    }
  }

  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required NotificationDetails details,
    required bool isAlarm,
    String? payload,
    DateTimeComponents? repeat,
  }) async {
    Future<void> with_(AndroidScheduleMode mode) => _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      payload: payload,
      scheduledDate: when,
      notificationDetails: details,
      androidScheduleMode: mode,
      matchDateTimeComponents: repeat,
    );
    // Inexact is enough for a nudge and needs no extra permission.
    if (!isAlarm) return with_(AndroidScheduleMode.inexactAllowWhileIdle);
    try {
      await with_(AndroidScheduleMode.alarmClock);
    } on PlatformException catch (error) {
      // Without the right to ring on the minute it rings a little late
      // rather than not at all.
      debugPrint('Exact alarm refused, falling back: $error');
      await with_(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  static int _id(int taskId, int slot) => _firstId + taskId * _slots + slot;

  @override
  Future<void> scheduleAwakeCheck(int taskId) async {
    if (!_hasNativeAlarms) return;
    final texts = _texts();
    try {
      await _native.invokeMethod<void>('scheduleCheck', {
        'taskId': taskId,
        'title': texts.awakeTitle,
        'body': texts.awakeBody,
        'action': texts.awakeAction,
        'askAfterSeconds': _askAfter.inSeconds,
        'ringAfterSeconds': _ringAfter.inSeconds,
      });
    } on MissingPluginException {
      // Nothing to ask with.
    }
  }

  /// Ids of event reminders are `_firstEventId + event * 2 + slot`, below
  /// the ids of task reminders.
  static const _firstEventId = 500000;

  @override
  Future<void> scheduleEvent({
    required int eventId,
    required int slot,
    required String title,
    required String body,
    required DateTime when,
  }) async {
    await _ensureReady();
    final at = tz.TZDateTime.from(when, tz.local);
    if (!at.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _schedule(
      id: _firstEventId + eventId * 2 + slot,
      title: title,
      body: body,
      when: at,
      details: NotificationDetails(
        android: _nudge(_texts().channelName),
        iOS: const DarwinNotificationDetails(),
      ),
      isAlarm: false,
    );
  }

  @override
  Future<void> cancelEvent(int eventId) async {
    await _ensureReady();
    for (var slot = 0; slot < 2; slot++) {
      await _plugin.cancel(id: _firstEventId + eventId * 2 + slot);
    }
  }

  @override
  Future<void> cancel(int taskId, {bool keepsCheck = false}) async {
    await _ensureReady();
    if (_hasNativeAlarms || _hasSystemAlarms) {
      try {
        await _native.invokeMethod<void>('cancelAlarm', {
          'taskId': taskId,
          'keepsCheck': keepsCheck,
        });
      } on MissingPluginException {
        // Only notifications to cancel.
      }
    }
    // The id reminders had before there were days to choose.
    await _plugin.cancel(id: taskId);
    for (var slot = 0; slot <= _firstSingle + _daysAhead; slot++) {
      if (slot > 7 && slot < _firstSingle) continue;
      await _plugin.cancel(id: _id(taskId, slot));
    }
    if (!_hasSystemAlarms) return;
    for (final slot in _againSlots) {
      await _plugin.cancel(id: _id(taskId, slot));
    }
  }
}
