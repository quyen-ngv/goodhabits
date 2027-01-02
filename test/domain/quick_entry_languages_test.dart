import 'dart:io';

import 'package:companion/domain/models/quick_command.dart';
import 'package:companion/domain/models/quick_entry.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the reader makes of one line of `quick_entry_cases.txt`.
///
/// A line is `language|text => result`. "C " before the text is a line
/// typed in the notification box, where everything is an entry; "M " is a
/// phone that writes the month before the day.
String _read(String text, DateTime now) {
  final isCapture = text.startsWith('C ');
  final isMonthFirst = text.startsWith('M ');
  final entry = parseQuickEntry(
    isCapture || isMonthFirst ? text.substring(2) : text,
    now,
    isCapture: isCapture,
    isMonthFirst: isMonthFirst,
  );
  return _describe(entry);
}

/// The same for `quick_command_cases.txt`, where "\n" in the text is a new
/// line and several results stand next to each other.
String _readAll(String text, DateTime now) {
  final read = readQuickText(text.replaceAll(r'\n', '\n'), now);
  return [
    for (final entry in read.entries) _describe(entry),
    for (final problem in read.problems) 'no ${problem.gap.name}',
    if (read.asksHelp) 'help',
  ].join(' ; ');
}

String _describe(QuickEntry? entry) {
  String two(int number) => number.toString().padLeft(2, '0');
  String day(DateTime? day) =>
      day == null ? '-' : '${day.year}-${two(day.month)}-${two(day.day)}';
  return switch (entry) {
    null => 'nothing',
    QuickExpense(:final draft, day: final spentOn) =>
      'spent ${draft.amount} "${draft.note}" ${day(spentOn)}',
    QuickTodo(
      :final title,
      day: final dueOn,
      :final minutes,
      :final weekdays,
    ) =>
      'todo "$title" ${day(dueOn)} '
          '${minutes == null ? '-' : '${minutes ~/ 60}:${two(minutes % 60)}'}'
          '${weekdays == null ? '' : ' every $weekdays'}',
    QuickEvent(:final event) =>
      'event "${event.title}" ${event.isLunar ? 'lunar ' : ''}'
          '${event.day}/${event.month}/${event.year ?? 'yearly'} '
          '${event.minutes == null ? '-' : '${event.minutes! ~/ 60}:${two(event.minutes! % 60)}'}',
    QuickNote(:final body) => 'note "${body.replaceAll('\n', '|')}"',
  };
}

void main() {
  // A Thursday, ten in the morning.
  final now = DateTime(2026, 12, 31, 10);
  final cases = File(
    'test/domain/quick_entry_cases.txt',
  ).readAsLinesSync().where((line) => line.trim().isNotEmpty).toList();

  test('every language the app speaks has its lines', () {
    final languages = {for (final line in cases) line.substring(0, 2)};
    expect(languages, {
      'en', 'vi', 'de', 'es', 'fr', 'ja', 'ko', 'zh', 'pt', 'it', 'nl', 'ru', //
      'sv',
    });
    expect(cases.length, greaterThan(350));
  });

  for (final line in cases) {
    final [input, expected] = line.split(' => ');
    test(input, () {
      expect(_read(input.substring(3), now), expected);
    });
  }

  group('signs', () {
    final lines = File(
      'test/domain/quick_command_cases.txt',
    ).readAsLinesSync().where((line) => line.trim().isNotEmpty);
    for (final line in lines) {
      final [input, expected] = line.split(' => ');
      test(input, () {
        expect(_readAll(input.substring(3), now), expected);
      });
    }
  });
}
