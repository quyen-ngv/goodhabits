import 'package:companion/data/repositories/lock_screen_repository.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/settings/views/lock_screen_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Lock extends Fake implements LockScreenRepository {
  bool allows = true;

  @override
  bool isOn = false;

  @override
  Future<LockPreview?> preview(String phase) async => null;

  @override
  Future<bool> setOn(bool isOn) async {
    this.isOn = isOn && allows;
    return !isOn || allows;
  }
}

void main() {
  late _Lock lock;
  setUp(() => lock = _Lock());

  Future<void> open(WidgetTester tester, TargetPlatform platform) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light.copyWith(platform: platform),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showLockScreenSheet(context, lock),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  final flip = find.byKey(const ValueKey('lock-screen-switch'));

  testWidgets('the switch puts the picture there and takes it away', (
    tester,
  ) async {
    await open(tester, TargetPlatform.android);
    await tester.tap(flip);
    await tester.pumpAndSettle();
    expect(lock.isOn, isTrue);
    expect(find.text('Open Shortcuts'), findsNothing);
    await tester.tap(flip);
    await tester.pumpAndSettle();
    expect(lock.isOn, isFalse);
  });

  testWidgets('it goes back when the phone does not let it, and says so', (
    tester,
  ) async {
    lock.allows = false;
    await open(tester, TargetPlatform.android);
    await tester.tap(flip);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.widget<SwitchListTile>(flip).value, isFalse);
    expect(
      find.text('This phone did not let the picture be changed.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('an iPhone gets the steps for the Shortcuts app', (tester) async {
    await open(tester, TargetPlatform.iOS);
    expect(find.text('Open Shortcuts'), findsNothing);
    await tester.tap(flip);
    await tester.pumpAndSettle();
    expect(find.text('Open Shortcuts'), findsOneWidget);
    expect(find.textContaining('Lock screen picture'), findsOneWidget);
  });
}
