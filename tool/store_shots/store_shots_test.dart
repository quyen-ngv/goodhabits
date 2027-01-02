// Draws the screens for the App Store from the app itself, with made-up data.
// Run by take.py, which gives the app the clock of shot_clock.dart.
// ignore_for_file: use_build_context_synchronously, invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';

import 'package:companion/config/dependencies.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/event_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/pet_repository.dart';
import 'package:companion/data/repositories/settings_repository.dart';
import 'package:companion/data/repositories/task_repository.dart';
import 'package:companion/data/services/blocker_service.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/reminder_service.dart';
import 'package:companion/data/services/surface_service.dart';
import 'package:companion/domain/models/block_window.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/event.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/pet.dart';
import 'package:companion/domain/models/plant.dart';
import 'package:companion/domain/models/scene.dart';
import 'package:companion/domain/models/task.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/routing/router.dart';
import 'package:companion/routing/routes.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/core/widgets/companion_character.dart';
import 'package:companion/ui/core/widgets/companion_picture.dart';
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
import 'shot_clock.dart';

/// The two sizes App Store Connect asks for, in points and pixels a point,
/// with the room of the status bar and the home indicator. The iPad lies on
/// its side, where the app shows two panes.
const _devices = {
  'iphone': (Size(440, 956), 3.0, 62.0, 34.0),
  'ipad': (Size(1376, 1032), 2.0, 32.0, 20.0),
};

/// What the made-up user of each language wrote, and who lives where there.
typedef _Story = ({
  Locale locale,
  CompanionKind kind,
  SceneKind scene,

  /// Every day; the first ones are done.
  List<(String, int?)> habits,
  List<(String, int?)> todos,
  List<(double, String, ExpenseCategory)> expenses,

  /// Title, day of January, minutes, every year.
  List<(String, int, int?, bool)> events,
});

const _food = ExpenseCategory.food;
const _ride = ExpenseCategory.transport;
const _shop = ExpenseCategory.shopping;
const _bill = ExpenseCategory.bills;
const _fun = ExpenseCategory.fun;

const _stories = <String, _Story>{
  'en-US': (
    locale: Locale('en', 'US'),
    kind: CompanionKind.pebble,
    scene: SceneKind.lighthouse,
    habits: [('Morning run', 420), ('Read ten pages', null)],
    todos: [
      ('Water the plants', null),
      ('Call Mom', 1080),
      ('Pay the rent', null),
    ],
    expenses: [
      (4.5, 'Coffee', _food),
      (12.8, 'Lunch', _food),
      (38.2, 'Groceries', _shop),
      (2.9, 'Bus', _ride),
      (18, 'Cinema', _fun),
      (45, 'Phone bill', _bill),
    ],
    events: [
      ('Dentist', 23, 900, false),
      ('Anna’s birthday', 27, null, true),
      ('Electricity bill', 30, null, false),
      ('Dinner with Sam', 15, 1140, false),
    ],
  ),
  'vi': (
    locale: Locale('vi'),
    kind: CompanionKind.chick,
    scene: SceneKind.rice,
    habits: [('Chạy bộ buổi sáng', 420), ('Đọc mười trang sách', null)],
    todos: [('Tưới cây', null), ('Gọi cho mẹ', 1080), ('Đóng tiền nhà', null)],
    expenses: [
      (35000, 'Cà phê', _food),
      (55000, 'Cơm trưa', _food),
      (230000, 'Đi chợ', _shop),
      (28000, 'Xe ôm', _ride),
      (95000, 'Xem phim', _fun),
      (150000, 'Tiền điện thoại', _bill),
    ],
    events: [
      ('Khám răng', 23, 900, false),
      ('Sinh nhật Lan', 27, null, true),
      ('Tiền điện', 30, null, false),
      ('Ăn tối với Nam', 15, 1140, false),
    ],
  ),
  'ja': (
    locale: Locale('ja'),
    kind: CompanionKind.cat,
    scene: SceneKind.fuji,
    habits: [('朝のランニング', 420), ('本を10ページ', null)],
    todos: [('植物に水をあげる', null), ('母に電話', 1080), ('家賃を振り込む', null)],
    expenses: [
      (480, 'コーヒー', _food),
      (950, 'ランチ', _food),
      (3240, 'スーパー', _shop),
      (210, '電車', _ride),
      (1900, '映画', _fun),
      (4500, 'スマホ代', _bill),
    ],
    events: [
      ('歯医者', 23, 900, false),
      ('美咲の誕生日', 27, null, true),
      ('電気代', 30, null, false),
      ('健と夕食', 15, 1140, false),
    ],
  ),
  'ko': (
    locale: Locale('ko'),
    kind: CompanionKind.bear,
    scene: SceneKind.hanok,
    habits: [('아침 달리기', 420), ('책 10쪽 읽기', null)],
    todos: [('화분에 물 주기', null), ('엄마한테 전화', 1080), ('월세 보내기', null)],
    expenses: [
      (4500, '커피', _food),
      (9500, '점심', _food),
      (32400, '장보기', _shop),
      (1500, '버스', _ride),
      (15000, '영화', _fun),
      (45000, '휴대폰 요금', _bill),
    ],
    events: [
      ('치과', 23, 900, false),
      ('지은이 생일', 27, null, true),
      ('전기 요금', 30, null, false),
      ('민수랑 저녁', 15, 1140, false),
    ],
  ),
  'de-DE': (
    locale: Locale('de'),
    kind: CompanionKind.fox,
    scene: SceneKind.autumn,
    habits: [('Morgens laufen', 420), ('Zehn Seiten lesen', null)],
    todos: [
      ('Pflanzen gießen', null),
      ('Mama anrufen', 1080),
      ('Miete überweisen', null),
    ],
    expenses: [
      (3.4, 'Kaffee', _food),
      (11.9, 'Mittagessen', _food),
      (36.7, 'Supermarkt', _shop),
      (3.5, 'U-Bahn', _ride),
      (13, 'Kino', _fun),
      (29.99, 'Handyvertrag', _bill),
    ],
    events: [
      ('Zahnarzt', 23, 900, false),
      ('Geburtstag Anna', 27, null, true),
      ('Stromrechnung', 30, null, false),
      ('Essen mit Jonas', 15, 1140, false),
    ],
  ),
  'es-ES': (
    locale: Locale('es'),
    kind: CompanionKind.puppy,
    scene: SceneKind.beach,
    habits: [('Salir a correr', 420), ('Leer diez páginas', null)],
    todos: [
      ('Regar las plantas', null),
      ('Llamar a mamá', 1080),
      ('Pagar el alquiler', null),
    ],
    expenses: [
      (1.8, 'Café', _food),
      (12.5, 'Menú del día', _food),
      (34.6, 'Mercado', _shop),
      (1.5, 'Autobús', _ride),
      (9, 'Cine', _fun),
      (20, 'Factura del móvil', _bill),
    ],
    events: [
      ('Dentista', 23, 900, false),
      ('Cumple de Ana', 27, null, true),
      ('Factura de la luz', 30, null, false),
      ('Cena con Luis', 15, 1140, false),
    ],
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

  for (final MapEntry(key: language, value: story) in _stories.entries) {
    for (final MapEntry(key: device, value: screen) in _devices.entries) {
      testWidgets('$language $device', (tester) async {
        final (size, ratio, top, bottom) = screen;
        final look = PetLook(kind: story.kind, stage: GrowthStage.big);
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
        await settings.setSceneName(story.scene.name);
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
          final today = ShotClock.time;
          DateTime at(int day, [int minutes = 8 * 60]) =>
              DateTime(today.year, today.month, day, 0, minutes);
          ShotClock.time = at(1);
          final tasks = root.read<TaskRepository>();
          final habits = [
            for (final (title, minutes) in story.habits)
              await tasks.add(
                title: title,
                kind: TaskKind.habit,
                reminderMinutes: minutes,
              ),
          ];
          for (final (title, day, minutes, isYearly) in story.events) {
            await root.read<EventRepository>().add(
              LifeEvent(
                title: title,
                calendar: EventCalendar.solar,
                day: day,
                month: today.month,
                year: isYearly ? null : today.year,
                repeatsYearly: isYearly,
                minutes: minutes,
              ),
            );
          }
          await root.read<PetRepository>().setKind(story.kind);
          final blocking = root.read<BlockerRepository>();
          final spent = root.read<ExpenseRepository>();
          for (var day = 1; day <= today.day; day++) {
            final isToday = day == today.day;
            for (final (index, habit) in habits.indexed) {
              if (!isToday && (index == 0 ? day < 11 : day % 3 == 0)) continue;
              if (isToday && index == 0 || !isToday) {
                ShotClock.time = at(day, 450);
                await tasks.setDone(taskId: habit.id, day: at(day), done: true);
              }
            }
            // One walk away counts for a while, so they lie apart.
            for (var walk = 0; walk < (isToday ? 3 : 2 + day % 4); walk++) {
              ShotClock.time = at(day, 7 * 60 + walk * 50);
              await blocking.resist('app.videos');
            }
            for (final (index, (amount, note, category))
                in story.expenses.indexed) {
              final isOn = isToday
                  ? index == 0 || index == 3
                  : switch (index) {
                      0 => day % 4 != 1,
                      1 => day % 7 != 2 && day % 7 != 3,
                      2 => day % 5 == 2,
                      3 => day % 7 != 2 && day % 7 != 3,
                      4 => day == 9 || day == 16 || day == 22,
                      _ => day == 5,
                    };
              if (!isOn) continue;
              final minutes = const [500, 750, 1100, 485, 1180, 600][index];
              ShotClock.time = at(day, minutes);
              await spent.add(
                amount: amount,
                note: note,
                category: category,
                day: at(day),
                minutes: minutes,
              );
            }
          }
          ShotClock.time = at(today.day, 480);
          for (final (title, minutes) in story.todos) {
            await tasks.add(
              title: title,
              kind: TaskKind.todo,
              reminderMinutes: minutes,
              dueDate: at(today.day, 0),
            );
          }
          ShotClock.time = today;
          await blocking.setWindows([
            for (final kind in BlockWindowKind.values)
              BlockWindow(
                kind: kind,
                startMinutes: kind.startMinutes,
                endMinutes: kind.endMinutes,
                weekdays: kind.weekdays,
                isOn: kind != BlockWindowKind.study,
              ),
          ]);
          await root.read<HomeViewModel>().load();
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
              locale: story.locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: PetLookScope(look: look, child: child!),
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
          if (route == Routes.pet) {
            await tester.tap(find.byKey(const ValueKey('room-garden')));
            await settle();
          }
          // The gifts for the missions would cover the page, one by one.
          final later = find.text(
            AppLocalizations.of(
              tester.element(find.byType(Navigator).first),
            ).notNow,
          );
          for (var gift = 0; gift < 8 && later.evaluate().isNotEmpty; gift++) {
            await tester.tap(later.last);
            await settle(5);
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
        // The companion by itself, for the first picture.
        await tester.runAsync(
          () async => File('build/store_raw/$language.png').writeAsBytes(
            await renderCompanionPng(
              look,
              DayPlant(day: ShotClock.time, steps: 0),
              size: 1000,
            ),
          ),
        );
        debugDisableShadows = true;
        await tester.pumpWidget(const SizedBox());
        await settle(2);
        router.dispose();
      });
    }
  }
}
