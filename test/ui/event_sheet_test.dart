import 'package:companion/domain/models/event.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/event_text.dart';
import 'package:companion/ui/features/calendar/views/event_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final today = DateTime(2026, 3, 10);

  /// Opens the sheet on [initial], saves it untouched, and gives back what
  /// was saved.
  Future<LifeEvent> savedUntouched(
    WidgetTester tester,
    LifeEvent initial,
  ) async {
    EventSheetResult? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async => result = await showEventSheet(
              context,
              initial: initial,
              day: today,
              today: today,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    return (result! as SaveEvent).event;
  }

  testWidgets('a yearly 29th of February stays the 29th in a year without '
      'one', (tester) async {
    final saved = await savedUntouched(
      tester,
      const LifeEvent(
        id: 1,
        title: 'Leap birthday',
        calendar: EventCalendar.solar,
        day: 29,
        month: 2,
        repeatsYearly: true,
      ),
    );

    expect((saved.day, saved.month), (29, 2));
  });

  testWidgets('a lunar day that has passed stays in its year', (tester) async {
    final saved = await savedUntouched(
      tester,
      const LifeEvent(
        id: 2,
        title: 'Giỗ',
        calendar: EventCalendar.lunar,
        day: 5,
        month: 1,
        year: 2025,
      ),
    );

    expect((saved.day, saved.month, saved.year), (5, 1, 2025));
  });

  testWidgets('a solar day that has passed keeps its date', (tester) async {
    final saved = await savedUntouched(
      tester,
      const LifeEvent(
        id: 3,
        title: 'Trip',
        calendar: EventCalendar.solar,
        day: 2,
        month: 1,
        year: 2026,
      ),
    );

    expect((saved.day, saved.month, saved.year), (2, 1, 2026));
  });

  test('a day its month does not have is said as the last one', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      eventDateText(
        l10n,
        const LifeEvent(
          title: 'x',
          calendar: EventCalendar.solar,
          day: 31,
          month: 4,
        ),
      ),
      'Apr 30',
    );
  });
}
