import 'dart:io';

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
  String two(int number) => number.toString().padLeft(2, '0');
  String day(DateTime? day) =>
      day == null ? '-' : '${day.year}-${two(day.month)}-${two(day.day)}';
  return switch (entry) {
    null => 'nothing',
    QuickExpense(:final draft, day: final spentOn) =>
      'spent ${draft.amount} "${draft.note}" ${day(spentOn)}',
    QuickTodo(:final title, day: final dueOn, :final minutes) =>
      'todo "$title" ${day(dueOn)} '
          '${minutes == null ? '-' : '${minutes ~/ 60}:${two(minutes % 60)}'}',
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
}
