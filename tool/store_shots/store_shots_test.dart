// Takes the App Store screenshots from the app itself, with made-up data.
//
//   flutter test --no-pub --update-goldens --plain-name "en-US iphone" \
//     tool/store_shots/store_shots_test.dart
//   py tool/store_shots/frame.py
//
// Run the first once for each name: "en-US iphone", "en-US ipad", "vi iphone"
// and "vi ipad"; together in one run they hang. It draws the screens into
// build/store_raw, the second puts the headlines over them into
// ios/fastlane/screenshots.
// ignore_for_file: use_build_context_synchronously, invalid_use_of_visible_for_testing_member
import 'dart:convert';

import 'package:companion/config/dependencies.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/data/services/blocker_service.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/reminder_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/routing/router.dart';
import 'package:companion/routing/routes.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:companion/ui/core/widgets/paint.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/features/pet/view_models/pet_view_model.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../test/fakes/fake_services.dart';

/// The two sizes App Store Connect asks for, in points and pixels a point.
const _devices = {
  'iphone': (Size(440, 956), 3.0, 62.0, 34.0),
  'ipad': (Size(1032, 1376), 2.0, 32.0, 20.0),
};

/// What the made-up user wrote, in the languages the app's letters cover.
const _words = {
  'en-US': (
    Locale('en', 'US'),
    ['Read ten pages', 'Water the plants', 'Call mum', 'Evening walk'],
    [(4.5, 'Coffee'), (12.8, 'Lunch'), (23.0, 'Groceries')],
  ),
  'vi': (
    Locale('vi'),
    ['Đọc mười trang sách', 'Tưới cây', 'Gọi cho mẹ', 'Đi bộ buổi tối'],
    [(45000.0, 'Cà phê'), (65000.0, 'Ăn trưa'), (180000.0, 'Đi chợ')],
  ),
};

final _shots = <String, String>{
  '1_home': Routes.home,
  '2_pause': Routes.intercept('app.videos'),
  '3_companion': Routes.pet,
  '4_apps': Routes.apps,
  '5_wallet': Routes.wallet,
  '6_calendar': Routes.calendar,
};

/// As on an iPhone: the system keeps the names of the apps to itself.
class _ScreenTime extends FakeBlockerService {
  _ScreenTime() : super(enabled: true);

  @override
  bool get usesSystemShield => true;

  @override
  Future<BlockSelection> selection() async => const BlockSelection(apps: 5);
}

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    // All the letters and icons of the app, which a test does not load.
    final manifest =
        json.decode(await rootBundle.loadString('FontManifest.json')) as List;
    for (final entry in manifest.cast<Map<String, dynamic>>()) {
      final loader = FontLoader(entry['family'] as String);
      for (final font
          in (entry['fonts'] as List).cast<Map<String, dynamic>>()) {
        loader.addFont(rootBundle.load(font['asset'] as String));
      }
      await loader.load();
    }
  });

  for (final MapEntry(key: language, value: words) in _words.entries) {
    for (final MapEntry(key: device, value: screen) in _devices.entries) {
      testWidgets('$language $device', (tester) async {
        final (size, ratio, top, bottom) = screen;
        final (locale, todos, expenses) = words;
        tester.view
          ..devicePixelRatio = ratio
          ..physicalSize = size * ratio
          ..padding = FakeViewPadding(top: top * ratio, bottom: bottom * ratio)
          ..viewPadding = FakeViewPadding(
            top: top * ratio,
            bottom: bottom * ratio,
          );
        addTearDown(tester.view.reset);
        debugDisableShadows = false;

        Future<void> settle([int turns = 6]) async {
          for (var turn = 0; turn < turns; turn++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 20)),
            );
            await tester.pump(const Duration(milliseconds: 250));
          }
        }

        SharedPreferences.setMockInitialValues({});
        final preferences = await SharedPreferences.getInstance();
        final settings = SettingsRepository(preferences);
        await settings.setOnboardingDone();
        final blocker = _ScreenTime();
        final database = DatabaseService(
          factory: databaseFactoryFfi,
          path: 'build/store_raw/$language-$device.db',
        );
        final providers = <SingleChildWidget>[
          for (final provider in appProviders(preferences))
            switch (provider) {
              Provider<SettingsRepository>() =>
                Provider<SettingsRepository>.value(value: settings),
              Provider<DatabaseService>() => Provider<DatabaseService>.value(
                value: database,
              ),
              Provider<ReminderService>() => Provider<ReminderService>.value(
                value: FakeReminderService(),
              ),
              Provider<BlockerService>() => Provider<BlockerService>.value(
                value: blocker,
              ),
              Provider<SurfaceService>() => Provider<SurfaceService>.value(
                value: NoSurfaceService(),
              ),
              _ => provider,
            },
        ];
        late BuildContext root;
        late GoRouter router;
        await tester.pumpWidget(
          MultiProvider(
            providers: providers,
            child: Builder(
              builder: (context) {
                root = context;
                return const SizedBox();
              },
            ),
          ),
        );
        await tester.runAsync(() async {
          await databaseFactoryFfi.deleteDatabase(
            'build/store_raw/$language-$device.db',
          );
          final tasks = root.read<TaskRepository>();
          for (final (index, title) in todos.indexed) {
            await tasks.add(
              title: title,
              kind: index == 0 ? TaskKind.habit : TaskKind.todo,
            );
          }
          final now = DateTime.now();
          for (var ago = 0; ago < 12; ago++) {
            for (final (index, (amount, note)) in expenses.indexed) {
              if ((ago + index) % 3 == 2) continue;
              await root.read<ExpenseRepository>().add(
                amount: amount,
                note: note,
                category: ExpenseDraft.guessCategory(note),
                day: DateTime(now.year, now.month, now.day - ago),
              );
            }
          }
          final blocking = root.read<BlockerRepository>();
          for (var walk = 0; walk < 5; walk++) {
            await blocking.resist('app.videos');
          }
          final home = root.read<HomeViewModel>();
          await home.load();
          await home.toggle(home.items.first);
          await root.read<PlanViewModel>().refresh();
          await root.read<PetViewModel>().load();
        });
        router = createRouter(settings, root.read<PlanViewModel>());
        await tester.pumpWidget(
          MultiProvider(
            providers: providers,
            child: MaterialApp.router(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light.copyWith(platform: TargetPlatform.iOS),
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: PetLookScope(
                  look: const PetLook(stage: GrowthStage.big),
                  child: child!,
                ),
              ),
              routerConfig: router,
            ),
          ),
        );
        await tester.runAsync(
          () => AppPaint.warmUp(tester.element(find.byType(Navigator).first)),
        );
        await settle(12);
        for (final MapEntry(key: shot, value: route) in _shots.entries) {
          router.go(route);
          await settle();
          // The gift for the first mission would cover the page.
          final later = find.text(
            AppLocalizations.of(
              tester.element(find.byType(Navigator).first),
            ).notNow,
          );
          if (later.evaluate().isNotEmpty) {
            await tester.tap(later.last);
            await settle(3);
          }
          await tester.runAsync(() async {
            for (final image in find.byType(Image).evaluate()) {
              await precacheImage((image.widget as Image).image, image);
            }
          });
          await settle(3);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              '../../build/store_raw/$language-$device-$shot.png',
            ),
          );
        }
        debugDisableShadows = true;
        await tester.pumpWidget(const SizedBox());
        await settle(2);
        router.dispose();
      });
    }
  }
}
