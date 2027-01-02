import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'the bar, the arrow and the scrolling are the same on iOS and Android',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          scrollBehavior: const SameScroll(),
          home: const SizedBox(),
        ),
      );
      tester
          .state<NavigatorState>(find.byType(Navigator))
          .push(
            MaterialPageRoute<void>(
              builder: (_) => Scaffold(
                appBar: AppBar(title: const Text('Title')),
                body: ListView(children: const [SizedBox(height: 2000)]),
              ),
            ),
          );
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.arrow_left), findsOneWidget);
      expect(tester.getTopLeft(find.text('Title')).dx, lessThan(100));

      // Pulling down at the top does not move the list off its place.
      final drag = await tester.startGesture(const Offset(200, 300));
      await drag.moveBy(const Offset(0, 40));
      await drag.moveBy(const Offset(0, 100));
      await tester.pump();
      final position = tester
          .state<ScrollableState>(find.byType(Scrollable))
          .position;
      expect(position.pixels, 0);
      await drag.up();
      await tester.pumpAndSettle();
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.android,
      TargetPlatform.iOS,
    }),
  );
}
