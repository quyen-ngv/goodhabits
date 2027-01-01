import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:companion/ui/features/notes/views/notes_list_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_services.dart';

void main() {
  Future<InMemoryNoteRepository> pump(WidgetTester tester) async {
    final notes = InMemoryNoteRepository();
    await notes.add('Buy milk');
    await notes.add('Call the dentist');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: NotesScreen(noteRepository: notes),
      ),
    );
    await tester.pumpAndSettle();
    return notes;
  }

  testWidgets('every note is listed and the search narrows them', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Call the dentist'), findsOneWidget);

    await tester.enterText(find.byKey(const ValueKey('notes-search')), 'MILK');
    await tester.pump();

    expect(find.text('Buy milk'), findsOneWidget);
    expect(find.text('Call the dentist'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('notes-search')), 'zzz');
    await tester.pump();
    expect(find.text('Nothing matches.'), findsOneWidget);
  });

  testWidgets('a deleted note can be brought back', (tester) async {
    final notes = await pump(tester);
    final milk = (await notes.all()).firstWhere(
      (note) => note.body == 'Buy milk',
    );

    await tester.tap(find.byKey(ValueKey('note-delete-${milk.id}')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Buy milk'), findsNothing);
    expect(find.text('Note deleted'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Buy milk'), findsOneWidget);
    AppToast.dismiss();
  });
}
