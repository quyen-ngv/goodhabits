// Renders whole screens with the real fonts, to judge layout without a
// phone:
//   PREVIEW_OUT=<dir> flutter test tool/preview/render_screens.dart
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:companion/data/repositories/craft_repository.dart';
import 'package:companion/data/repositories/focus_repository.dart';
import 'package:companion/data/repositories/garden_repository.dart';
import 'package:companion/ui/features/alarm/view_models/alarm_view_model.dart';
import 'package:companion/ui/features/alarm/views/alarm_screen.dart';
import 'package:companion/ui/features/focus/view_models/focus_view_model.dart';
import 'package:companion/ui/features/focus/views/focus_screen.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/domain/models/companion_mood.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/ui/features/notes/view_models/spending_view_model.dart';
import 'package:companion/ui/features/notes/view_models/wallet_view_model.dart';
import 'package:companion/ui/features/notes/views/notes_screen.dart';
import 'package:companion/domain/models/journey.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/ui/core/widgets/companion_picture.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/blocking/views/blocked_apps_screen.dart';
import 'package:companion/ui/features/blocking/view_models/intercept_view_model.dart';
import 'package:companion/ui/features/blocking/views/intercept_screen.dart';
import 'package:companion/ui/features/home/view_models/home_view_model.dart';
import 'package:companion/ui/core/widgets/companion_badge.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:companion/ui/core/widgets/day_scene.dart';
import 'package:companion/ui/core/widgets/egg.dart';
import 'package:companion/ui/core/widgets/home_art.dart';
import 'package:companion/ui/core/widgets/season.dart';
import 'package:companion/ui/features/home/views/home_screen.dart';
import 'package:companion/ui/features/onboarding/views/onboarding_screen.dart';
import 'package:companion/ui/features/pet/view_models/pet_view_model.dart';
import 'package:companion/ui/features/pet/views/pet_screen.dart';
import 'package:companion/ui/features/settings/view_models/settings_view_model.dart';
import 'package:companion/ui/features/settings/views/settings_screen.dart';
import 'package:companion/ui/features/summary/views/week_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../test/fakes/fake_services.dart';
import '../../test/fakes/in_memory_task_repository.dart';

void main() {
  final out = Directory(Platform.environment['PREVIEW_OUT'] ?? 'build/preview')
    ..createSync(recursive: true);
  final fonts =
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts';

  setUpAll(() async {
    Future<ByteData> read(String name) async =>
        ByteData.sublistView(await File('$fonts/$name').readAsBytes());
    final roboto = FontLoader('Roboto')
      ..addFont(read('roboto-regular.ttf'))
      ..addFont(read('roboto-medium.ttf'))
      ..addFont(read('roboto-bold.ttf'));
    final icons = FontLoader('MaterialIcons')
      ..addFont(read('materialicons-regular.otf'));
    Future<ByteData> inter(String weight) async => ByteData.sublistView(
      await File('assets/fonts/Nunito-$weight.ttf').readAsBytes(),
    );
    final app = FontLoader('Nunito')
      ..addFont(inter('Regular'))
      ..addFont(inter('Medium'))
      ..addFont(inter('SemiBold'))
      ..addFont(inter('Bold'))
      ..addFont(inter('ExtraBold'))
      ..addFont(inter('Black'));
    await app.load();
    await roboto.load();
    await icons.load();
  });

  Future<void> shoot(
    WidgetTester tester,
    String name, {
    required ThemeData theme,
    required int hour,
    bool withSheet = false,
    bool withChat = false,
  }) async {
    // This file runs under `flutter test`, though it lives outside test/.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final tasks = InMemoryTaskRepository();
    final garden = FakeGardenRepository(tasks: tasks)
      ..resisted = 1
      ..earlier = {'2026-03-09': 4, '2026-03-08': 2, '2026-03-06': 4};
    final spent = InMemoryExpenseRepository();
    await spent.add(
      amount: 45000,
      note: 'cà phê',
      category: ExpenseCategory.food,
      day: DateTime(2026, 3, 10),
    );
    await spent.add(
      amount: 40000,
      note: 'cơm trưa',
      category: ExpenseCategory.food,
      day: DateTime(2026, 3, 10),
    );
    final viewModel = HomeViewModel(
      taskRepository: tasks,
      gardenRepository: garden,
      expenseRepository: spent,
      clock: () => DateTime(2026, 3, 10, hour),
    );
    await viewModel.add('Uống nước', TaskKind.habit, icon: 'water');
    await viewModel.add(
      'Đọc 10 phút',
      TaskKind.habit,
      icon: 'book',
      reminderMinutes: 21 * 60,
    );
    await viewModel.add('Đi bộ', TaskKind.habit, icon: 'walk');
    await viewModel.add('Gọi cho mẹ', TaskKind.todo, icon: 'call');
    await viewModel.add('Nộp báo cáo', TaskKind.todo);
    await viewModel.toggle(viewModel.items.first);

    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: HomeScreen(
            viewModel: viewModel,
            chat: await offlineChatViewModel(
              taskRepository: tasks,
              gardenRepository: garden,
            ),
            settings: SettingsViewModel(
              settingsRepository: SettingsRepository(
                await SharedPreferences.getInstance(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    if (withSheet) {
      await tester.tap(find.byIcon(LucideIcons.plus).at(1));
      await tester.pumpAndSettle();
      if (name.endsWith('days')) {
        await tester.tap(find.byType(ChoiceChip).at(1));
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(LucideIcons.clock).last);
        await tester.pumpAndSettle();
        await tester.tap(find.byIcon(LucideIcons.alarm_clock));
        await tester.tap(find.byIcon(LucideIcons.calendar_sync));
        await tester.pumpAndSettle();
      }
    }
    if (withChat) {
      await tester.tap(find.byType(TextField).last);
      await tester.pumpAndSettle();
      if (name.endsWith('talk')) {
        await tester.enterText(find.byType(TextField), 'Mua sữa cho mèo');
        await tester.testTextInput.receiveAction(TextInputAction.send);
        await tester.pumpAndSettle();
      }
    }
    await tester.runAsync(() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File(
        '${out.path}/$name.png',
      ).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  Future<void> save(WidgetTester tester, GlobalKey key, String name) =>
      tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File(
          '${out.path}/$name.png',
        ).writeAsBytesSync(bytes!.buffer.asUint8List());
      });

  Widget frame(GlobalKey key, Widget home) => RepaintBoundary(
    key: key,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: child!,
      ),
      home: home,
    ),
  );

  testWidgets('every character and outfit', (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(900, 1900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Widget stand(PetLook look) => CompanionCharacter(
      mood: CompanionMood.happy,
      size: 150,
      growth: 0.4,
      look: look,
    );
    Widget grid(List<Widget> children, {double top = 0}) => Padding(
      padding: EdgeInsets.only(top: top),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 22,
        runSpacing: 16,
        children: children,
      ),
    );
    const kinds = CompanionKind.values;
    const outfits = Accessory.values;
    await tester.pumpWidget(
      frame(
        key,
        Scaffold(
          body: Column(
            children: [
              ColoredBox(
                color: const Color(0xFF0B0C10),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: grid([
                    for (final kind in kinds)
                      CompanionBadge(look: PetLook(kind: kind), size: 190),
                  ]),
                ),
              ),
              grid([
                for (final kind in kinds) stand(PetLook(kind: kind)),
              ], top: 70),
              DayScene(
                phase: DayPhase.day,
                child: grid([
                  for (final (index, kind) in kinds.indexed)
                    stand(
                      PetLook(
                        kind: kind,
                        accessory: outfits[index % outfits.length],
                      ),
                    ),
                ], top: 70),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await save(tester, key, 'characters');
  });

  testWidgets('ages, homes, seasons and the week card', (tester) async {
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(820, 2300));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      frame(
        key,
        Scaffold(
          body: Column(
            children: [
              for (final kind in const [
                CompanionKind.pebble,
                CompanionKind.bunny,
                CompanionKind.puppy,
                CompanionKind.penguin,
                CompanionKind.drop,
              ])
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final stage in GrowthStage.values)
                      CompanionCharacter(
                        mood: CompanionMood.happy,
                        size: 170,
                        look: PetLook(kind: kind, stage: stage),
                      ),
                  ],
                ),
              Wrap(
                spacing: 16,
                children: [
                  for (final home in HomeKind.values)
                    HomeSprite(kind: home, size: 110),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final month in const [1, 3, 8, 10])
                    SizedBox(
                      width: 390,
                      height: 260,
                      child: DayScene(
                        phase: month == 8 ? DayPhase.night : DayPhase.day,
                        season: Season.of(DateTime(2026, month)),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    await save(tester, key, 'ages');
    await tester.runAsync(() async {
      final png = await renderWeekCardPng(
        const WeekCardContent(
          title: 'Một tuần của mình với Momo',
          stats: [
            (value: '23', label: 'việc đã xong'),
            (value: '11', label: 'lần bỏ qua'),
            (value: '4', label: 'cây đã nở'),
          ],
          appName: 'Socius',
          look: PetLook(accessory: Accessory.scarf),
          flower: FlowerKind.tulip,
          scene: SceneKind.hills,
        ),
      );
      File('${out.path}/week_card.png').writeAsBytesSync(png);
    });
  });

  testWidgets('onboarding and settings', (tester) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'pet_kind': 'fox'});
    late SettingsViewModel settings;
    late BlockedAppsViewModel apps;
    late PlanViewModel plan;
    await tester.runAsync(() async {
      sqfliteFfiInit();
      plan = PlanViewModel(
        accessRepository: AccessRepository(
          await SharedPreferences.getInstance(),
        ),
        subscriptionService: NoSubscriptionService(),
        isOnboardingDone: () => true,
      );
      settings = SettingsViewModel(
        settingsRepository: SettingsRepository(
          await SharedPreferences.getInstance(),
        ),
      );
      apps = BlockedAppsViewModel(
        blockerRepository: BlockerRepository(
          blockerService: FakeBlockerService(
            enabled: true,
            installed: const [
              BlockTarget(
                package: 'com.instagram.android',
                label: 'Instagram',
                isTempting: true,
              ),
              BlockTarget(
                package: 'com.zhiliaoapp.musically',
                label: 'TikTok',
                isTempting: true,
              ),
              BlockTarget(
                package: 'com.google.android.youtube',
                label: 'YouTube',
                isTempting: true,
              ),
            ],
          ),
          databaseService: DatabaseService(
            factory: databaseFactoryFfi,
            path: inMemoryDatabasePath,
          ),
        ),
      );
      await apps.load();
    });
    await tester.binding.setSurfaceSize(const Size(390, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (var step = 0; step < 10; step++) {
      final key = GlobalKey();
      await tester.pumpWidget(
        frame(
          key,
          OnboardingScreen(
            key: ValueKey(step),
            settings: settings,
            apps: apps,
            plan: plan,
            onSeePlans: () {},
            onChooseKind: (_) async {},
            onAddHabit: (_, _) async {},
            onFinished: () {},
            onAskNotifications: () async => true,
            initialStep: step,
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await save(tester, key, 'onb_$step');
      if (step == 3) {
        for (var tap = 0; tap < 3; tap++) {
          await tester.tap(find.byType(Egg));
          await tester.pump(const Duration(milliseconds: 600));
        }
        await tester.pump(const Duration(seconds: 2));
        await save(tester, key, 'onb_hatched');
      }
    }
    for (final dark in [false, true]) {
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: MaterialApp(
            key: ValueKey(dark),
            debugShowCheckedModeBanner: false,
            theme: dark ? AppTheme.dark : AppTheme.light,
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: PetLookScope(
              look: const PetLook(kind: CompanionKind.fox),
              child: SettingsScreen(
                viewModel: settings,
                plan: plan,
                onOpenPet: () {},
                onOpenMemories: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await save(tester, key, dark ? 'settings_dark' : 'settings_light');
    }
  });

  testWidgets('pet room', (tester) async {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({
      'pet_kind': 'cat',
      'pet_accessory': 'scarf',
      'pet_home': 'tent',
      'pet_quiet_since': '2026-03-05',
    });
    late PetViewModel viewModel;
    await tester.runAsync(() async {
      sqfliteFfiInit();
      final now = DateTime(2026, 3, 10, 9);
      final database = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      final blocker = BlockerRepository(
        blockerService: FakeBlockerService(),
        databaseService: database,
        clock: () => now,
      );
      for (var i = 0; i < 3; i++) {
        await blocker.resist('com.instagram.android');
      }
      viewModel = PetViewModel(
        gardenRepository: SqliteGardenRepository(databaseService: database),
        petRepository: PetRepository(
          preferences: await SharedPreferences.getInstance(),
          databaseService: database,
          gardenRepository: SqliteGardenRepository(databaseService: database),
          blockerRepository: blocker,
        ),
        // The day after, so there is a yesterday to look back on.
        clock: () => now.add(const Duration(days: 1)),
      );
      await viewModel.load();
    });
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(412, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      frame(
        key,
        PetScreen(
          viewModel: viewModel,
          companionName: 'Momo',
          onOpenMission: () {},
        ),
      ),
    );
    await tester.pump();
    await save(tester, key, 'pet_room');
  });

  testWidgets('apps to cut down', (tester) async {
    late BlockedAppsViewModel viewModel;
    await tester.runAsync(() async {
      sqfliteFfiInit();
      final service = FakeBlockerService(
        enabled: true,
        installed: const [
          BlockTarget(
            package: 'com.instagram.android',
            label: 'Instagram',
            isTempting: true,
          ),
          BlockTarget(
            package: 'com.zhiliaoapp.musically',
            label: 'TikTok',
            isTempting: true,
          ),
          BlockTarget(
            package: 'com.google.android.youtube',
            label: 'YouTube',
            isTempting: true,
          ),
          BlockTarget(package: 'com.android.chrome', label: 'Chrome'),
          BlockTarget(package: 'com.zing.zalo', label: 'Zalo'),
        ],
      )..blocked = {'com.instagram.android', 'com.zhiliaoapp.musically'};
      viewModel = BlockedAppsViewModel(
        blockerRepository: BlockerRepository(
          blockerService: service,
          databaseService: DatabaseService(
            factory: databaseFactoryFfi,
            path: inMemoryDatabasePath,
          ),
        ),
      );
      await viewModel.load();
      final picture = await renderCompanionPng(
        const PetLook(kind: CompanionKind.cat, accessory: Accessory.scarf),
        DayPlant(day: DateTime(2026, 3, 10), steps: 2),
      );
      File('${out.path}/widget_companion.png').writeAsBytesSync(picture);
    });
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(360, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      frame(key, BlockedAppsScreen(viewModel: viewModel)),
    );
    await tester.pump();
    await save(tester, key, 'apps');
  });

  for (final used in [0, 2]) {
    testWidgets('pause screen, $used passes used', (tester) async {
      late InterceptViewModel viewModel;
      await tester.runAsync(() async {
        sqfliteFfiInit();
        final now = DateTime(2026, 3, 10, 9);
        final database = DatabaseService(
          factory: databaseFactoryFfi,
          path: inMemoryDatabasePath,
        );
        final blocker = BlockerRepository(
          blockerService: FakeBlockerService(),
          databaseService: database,
          clock: () => now,
        );
        await blocker.resist('com.instagram.android');
        await blocker.continueTo('com.instagram.android');
        for (var i = 0; i < used; i++) {
          await blocker.emergencyTo('com.instagram.android');
        }
        final tasks = InMemoryTaskRepository();
        for (final title in [
          'Đọc 10 trang sách',
          'Gọi cho mẹ',
          'Đi bộ 15 phút',
        ]) {
          await tasks.add(title: title, kind: TaskKind.todo);
        }
        viewModel = InterceptViewModel(
          package: 'com.instagram.android',
          blockerRepository: blocker,
          taskRepository: tasks,
          gardenRepository: FakeGardenRepository(tasks: tasks),
          clock: () => now,
        );
        await viewModel.load();
      });
      final key = GlobalKey();
      await tester.binding.setSurfaceSize(const Size(360, 740));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        frame(
          key,
          InterceptScreen(
            viewModel: viewModel,
            companionName: 'Momo',
            onDone: () {},
            onOpenBreak: () {},
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      await save(tester, key, used == 0 ? 'pause' : 'pause_no_passes');
      if (used > 0) {
        await tester.tap(find.byKey(const ValueKey('intercept-emergency')));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        await save(tester, key, 'pause_guide');
      }
      viewModel.dispose();
    });
  }

  testWidgets('spending', (tester) async {
    final now = DateTime(2026, 3, 10, 9);
    final expenses = InMemoryExpenseRepository();
    for (final (amount, note, category, day) in [
      (1200000.0, 'tiền điện', ExpenseCategory.bills, 2),
      (30000.0, 'grab', ExpenseCategory.transport, 9),
      (120000.0, 'xem phim', ExpenseCategory.fun, 9),
      (40000.0, 'cơm trưa', ExpenseCategory.food, 10),
      (45000.0, 'cà phê', ExpenseCategory.food, 10),
    ]) {
      await expenses.add(
        amount: amount,
        note: note,
        category: category,
        day: DateTime(2026, 3, day),
      );
    }
    final spending = SpendingViewModel(
      expenseRepository: expenses,
      clock: () => now,
    );
    await spending.load();
    final walletRepository = InMemoryWalletRepository();
    for (final title in ['CCCD mặt trước', 'CCCD mặt sau', 'Bằng lái xe']) {
      await walletRepository.add(sourcePath: 'none.jpg', title: title);
    }
    final wallet = WalletViewModel(
      walletRepository: walletRepository,
      photoPickerService: FakePhotoPickerService(),
    );
    await wallet.load();
    final key = GlobalKey();
    await tester.binding.setSurfaceSize(const Size(412, 915));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      frame(
        key,
        WalletScreen(
          spending: spending,
          wallet: wallet,
          unlock: () async => true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await save(tester, key, 'spending');
    await tester.tap(find.text('Giấy tờ'));
    await tester.pumpAndSettle();
    await save(tester, key, 'wallet');
    await tester.tap(find.text('Ví tiền'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('cà phê'));
    await tester.pumpAndSettle();
    await save(tester, key, 'spending_sheet');
  });

  testWidgets('home light morning', (tester) async {
    await shoot(tester, 'home_light', theme: AppTheme.light, hour: 9);
  });
  testWidgets('home dark night', (tester) async {
    await shoot(tester, 'home_dark', theme: AppTheme.dark, hour: 22);
  });
  testWidgets('chat empty', (tester) async {
    await shoot(
      tester,
      'chat_light',
      theme: AppTheme.light,
      hour: 9,
      withChat: true,
    );
  });
  testWidgets('chat talk', (tester) async {
    await shoot(
      tester,
      'chat_talk',
      theme: AppTheme.light,
      hour: 9,
      withChat: true,
    );
  });
  testWidgets('add sheet days', (tester) async {
    await shoot(
      tester,
      'sheet_days',
      theme: AppTheme.light,
      hour: 14,
      withSheet: true,
    );
  });

  testWidgets('alarm and focus', (tester) async {
    final now = DateTime(2026, 3, 10, 6, 30);
    final tasks = InMemoryTaskRepository();
    final task = await tasks.add(
      title: 'Dậy tập thể dục',
      kind: TaskKind.habit,
    );
    final alarm = AlarmViewModel(
      taskId: task.id,
      taskRepository: tasks,
      clock: () => now,
      random: Random(3),
    );
    await alarm.load();
    late FocusViewModel focus;
    await tester.runAsync(() async {
      sqfliteFfiInit();
      final database = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      final sessions = FocusRepository(
        databaseService: database,
        clock: () => now,
      );
      await sessions.add(25);
      // ignore: invalid_use_of_visible_for_testing_member
      SharedPreferences.setMockInitialValues({});
      final crafts = CraftRepository(
        preferences: await SharedPreferences.getInstance(),
        random: Random(4),
      );
      // Most of one is done, so there is something to see.
      crafts
        ..start()
        ..stop(0.6);
      await Future<void>.delayed(Duration.zero);
      focus = FocusViewModel(
        focusRepository: sessions,
        craftRepository: crafts,
        clock: () => now,
      );
      await focus.load();
    });
    await tester.binding.setSurfaceSize(const Size(360, 740));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    var key = GlobalKey();
    await tester.pumpWidget(
      frame(key, AlarmScreen(viewModel: alarm, onDone: () {})),
    );
    await tester.pump(const Duration(seconds: 1));
    await save(tester, key, 'alarm');

    key = GlobalKey();
    await tester.pumpWidget(
      frame(
        key,
        FocusScreen(
          viewModel: focus,
          companionName: 'Momo',
          clock: () => DateTime(2026, 3, 10, 9),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    await save(tester, key, 'focus_idle');
    focus.start();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    await save(tester, key, 'focus_running');
    focus.stop();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('add sheet', (tester) async {
    await shoot(
      tester,
      'sheet_light',
      theme: AppTheme.light,
      hour: 14,
      withSheet: true,
    );
  });
}
