import 'package:companion/data/repositories/notice_repository.dart';
import 'package:companion/domain/models/memory.dart';
import 'package:companion/domain/models/notice.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:companion/ui/features/memory/memories_sheet.dart';
import 'package:companion/ui/features/notices/views/notices_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> pump(WidgetTester tester, Widget home) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a memory taken away can be given back', (tester) async {
    final memories = [
      Memory(id: 1, fact: 'Likes tea', createdAt: DateTime(2027)),
    ];
    await pump(
      tester,
      Scaffold(
        body: MemoriesSheet(
          title: 'Memories',
          load: () async => List.of(memories),
          delete: (id) async => memories.removeWhere((m) => m.id == id),
          restore: (memory) async => memories.add(memory),
        ),
      ),
    );

    await tester.tap(find.byType(IconButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Likes tea'), findsNothing);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Likes tea'), findsOneWidget);
    AppToast.dismiss();
  });

  testWidgets('cleared notices come back in the same order', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final notices = NoticeRepository(await SharedPreferences.getInstance());
    await notices.add(NoticeKind.quickImported, count: 1);
    await notices.add(NoticeKind.quickReviewed, count: 2);
    await pump(tester, NoticesScreen(notices: notices));

    await tester.tap(find.byIcon(LucideIcons.list_x));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(notices.all, isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(notices.all.map((notice) => notice.count), [2, 1]);
    AppToast.dismiss();
  });
}
