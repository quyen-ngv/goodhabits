import 'package:flutter/foundation.dart';

import '../../domain/models/event.dart';
import '../../domain/models/heads_up.dart';
import '../services/database_service.dart';
import '../services/reminder_service.dart';

/// The words of an event reminder, in the language in use when it is set.
typedef EventTexts = ({
  String today,
  String Function(int days) inDays,
  String Function(LifeEvent event) date,
});

/// The days the user wants to be reminded of.
class EventRepository {
  EventRepository({
    required DatabaseService databaseService,
    ReminderService? reminderService,
    EventTexts Function()? texts,
    HeadsUp? Function(LifeEvent event)? headsUp,
    DateTime Function() clock = DateTime.now,
  }) : _databaseService = databaseService,
       _reminderService = reminderService,
       _texts = texts,
       _headsUp = headsUp,
       _clock = clock;

  /// The hour a reminder comes at when the event has no time of its own.
  static const _morning = 8 * 60;

  final DatabaseService _databaseService;
  final ReminderService? _reminderService;
  final EventTexts Function()? _texts;

  /// What the companion writes an hour before an event with a time; null
  /// when the user does not want to hear from it.
  final HeadsUp? Function(LifeEvent event)? _headsUp;
  final DateTime Function() _clock;

  Future<List<LifeEvent>> all() async {
    final db = await _databaseService.database;
    final rows = await db.query('events', orderBy: 'id');
    return [
      for (final row in rows)
        LifeEvent(
          id: row['id']! as int,
          title: row['title']! as String,
          calendar: row['calendar'] == EventCalendar.lunar.name
              ? EventCalendar.lunar
              : EventCalendar.solar,
          day: row['day']! as int,
          month: row['month']! as int,
          year: row['year'] as int?,
          repeatsYearly: row['repeats'] == 1,
          remindBefore: row['remind_before']! as int,
          minutes: row['minutes'] as int?,
        ),
    ];
  }

  /// Every event that falls within [within] days from [from], soonest
  /// first.
  Future<List<UpcomingEvent>> upcoming(DateTime from, {int within = 30}) async {
    final found = <UpcomingEvent>[];
    for (final event in await all()) {
      final on = event.nextOn(from);
      if (on == null) continue;
      final daysLeft = daysBetween(from, on);
      if (daysLeft <= within) {
        found.add((event: event, on: on, daysLeft: daysLeft));
      }
    }
    found.sort((a, b) => a.on.compareTo(b.on));
    return found;
  }

  /// Saves a new event, asking once for the right to remind.
  Future<LifeEvent> add(LifeEvent event) async {
    final db = await _databaseService.database;
    final id = await db.insert('events', {
      ..._row(event),
      'created_at': _clock().millisecondsSinceEpoch,
    });
    final saved = event.withId(id);
    await _remind(saved, asks: true);
    return saved;
  }

  Future<void> update(LifeEvent event) async {
    final db = await _databaseService.database;
    await db.update(
      'events',
      _row(event),
      where: 'id = ?',
      whereArgs: [event.id],
    );
    await _remind(event, asks: true);
  }

  Future<void> delete(int eventId) async {
    final db = await _databaseService.database;
    await db.delete('events', where: 'id = ?', whereArgs: [eventId]);
    await _guarded(() => _reminderService?.cancelEvent(eventId));
  }

  /// Sets the reminders of every event again. A reminder is for one day
  /// only, so a yearly event gets next year's when the app is opened after
  /// this year's has passed.
  Future<void> syncReminders() async {
    for (final event in await all()) {
      await _remind(event, asks: false);
    }
  }

  Future<void> _remind(LifeEvent event, {required bool asks}) =>
      _guarded(() async {
        final reminders = _reminderService;
        final texts = _texts?.call();
        if (reminders == null || texts == null) return;
        await reminders.cancelEvent(event.id);
        final now = _clock();
        final on = event.nextOn(now);
        if (on == null) return;
        if (asks) await reminders.requestPermission();
        DateTime at(DateTime day, int minutes) =>
            DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
        final date = texts.date(event);
        if (event.remindBefore > 0) {
          await reminders.scheduleEvent(
            eventId: event.id,
            slot: 0,
            title: event.title,
            body: '${texts.inDays(event.remindBefore)} · $date',
            when: at(
              DateTime(on.year, on.month, on.day - event.remindBefore),
              _morning,
            ),
          );
        }
        final message = event.minutes == null ? null : _headsUp?.call(event);
        await reminders.scheduleEvent(
          eventId: event.id,
          slot: 1,
          title: message?.title ?? event.title,
          body: message?.body ?? '${texts.today} · $date',
          // Something with a time is announced an hour ahead of it.
          when: at(
            on,
            event.minutes == null
                ? _morning
                : (event.minutes! - 60).clamp(0, 24 * 60 - 1),
          ),
        );
      });

  /// The event is saved whether or not it can be announced.
  Future<void> _guarded(Future<void>? Function() work) async {
    try {
      await work();
    } on Exception catch (error, stackTrace) {
      debugPrint('Event reminder failed: $error\n$stackTrace');
    }
  }

  static Map<String, Object?> _row(LifeEvent event) => {
    'title': event.title,
    'calendar': event.calendar.name,
    'day': event.day,
    'month': event.month,
    'year': event.repeatsYearly ? null : event.year,
    'repeats': event.repeatsYearly ? 1 : 0,
    'remind_before': event.remindBefore,
    'minutes': event.minutes,
  };
}
