import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<BuildContext> pumpApp(WidgetTester tester) async {
    late BuildContext inside;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Builder(
            builder: (context) {
              inside = context;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    return inside;
  }

  testWidgets('a toast drops in at the top and leaves by itself', (
    tester,
  ) async {
    final context = await pumpApp(tester);

    AppToast.of(context).show('Deleted');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Deleted'), findsOneWidget);
    final screen = tester.getSize(find.byType(Scaffold));
    expect(
      tester.getCenter(find.text('Deleted')).dy,
      lessThan(screen.height / 4),
    );
    expect(find.byType(SnackBar), findsNothing);

    await tester.pumpAndSettle();
    expect(find.text('Deleted'), findsNothing);
  });

  testWidgets('a new toast takes the place of the last one', (tester) async {
    final context = await pumpApp(tester);

    AppToast.of(context).show('First');
    await tester.pump(const Duration(milliseconds: 400));
    AppToast.of(context).show('Second');
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('its action runs once and sends it away', (tester) async {
    final context = await pumpApp(tester);
    var undone = 0;

    AppToast.of(
      context,
    ).show('Deleted', actionLabel: 'Undo', onAction: () => undone++);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(undone, 1);
    expect(find.text('Deleted'), findsNothing);
  });

  testWidgets('a swipe up sends it away early', (tester) async {
    final context = await pumpApp(tester);

    AppToast.of(context).show('Deleted');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.drag(find.text('Deleted'), const Offset(0, -60));
    // Well before it would have left by itself.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();

    expect(find.text('Deleted'), findsNothing);
  });
}
