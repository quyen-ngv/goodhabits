import 'package:companion/domain/models/quick_command.dart';
import 'package:companion/domain/models/quick_entry.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// What the guide tells people to type has to work, in every language.
void main() {
  final now = DateTime(2026, 3, 10, 10);

  for (final locale in AppLocalizations.supportedLocales) {
    test('the lines of the guide are read in $locale', () {
      final l10n = lookupAppLocalizations(locale);
      List<QuickEntry> read(String line) {
        final read = readQuickText(line, now, isCapture: true);
        expect(read.isWhole, isTrue, reason: line);
        return read.entries;
      }

      expect(read(l10n.commandSpendExample).single, isA<QuickExpense>());
      final many = read(l10n.quickGuideSpendMany);
      expect(many, hasLength(2), reason: l10n.quickGuideSpendMany);
      expect(many, everyElement(isA<QuickExpense>()));

      final todo = read(l10n.commandTodoExample).single as QuickTodo;
      expect((todo.day, todo.minutes), (DateTime(2026, 3, 11), 9 * 60));
      final weekly = read(l10n.quickGuideTodoWeekly).single as QuickTodo;
      expect((weekly.weekdays, weekly.minutes), (1, 7 * 60));
    });
  }

  test('a list without money is spending only where all is noted', () {
    List<QuickEntry> read(String line, {bool isCapture = true}) =>
        readQuickText(line, now, isCapture: isCapture).entries;
    expect(read('lunch 12, taxi 8'), hasLength(2));
    expect(read('lunch 12, taxi 8', isCapture: false), hasLength(lessThan(2)));
    expect(read('lunch at 12, call mum').whereType<QuickExpense>(), isEmpty);
  });

  test('a sign in front of a plain line is left out where all is noted', () {
    final read = readQuickText('@cà phê 45k', now, isCapture: true);
    expect((read.entries.single as QuickExpense).draft.note, 'cà phê');
    expect(readQuickText('@', now, isCapture: true).asksHelp, isTrue);
    expect(readQuickText('@cà phê 45k', now).asksHelp, isTrue);
  });
}
