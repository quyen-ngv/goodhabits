import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/repositories/blocker_repository.dart';
import 'package:companion/data/repositories/expense_repository.dart';
import 'package:companion/data/repositories/notice_repository.dart';
import 'package:companion/data/repositories/penalty_repository.dart';
import 'package:companion/data/services/database_service.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/domain/models/blocking.dart';
import 'package:companion/domain/models/expense.dart';
import 'package:companion/domain/models/notice.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/features/blocking/view_models/blocked_apps_view_model.dart';
import 'package:companion/ui/features/blocking/view_models/intercept_view_model.dart';
import 'package:companion/ui/features/notes/view_models/spending_view_model.dart';
import 'package:companion/ui/features/notes/view_models/wallet_view_model.dart';
import 'package:companion/ui/features/notes/views/notes_screen.dart';
import 'package:companion/ui/features/notices/views/notices_screen.dart';
import 'package:companion/ui/features/notes/views/spending_tab.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:companion/ui/features/plan/views/paywall_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../fakes/fake_services.dart';
import '../fakes/in_memory_task_repository.dart';

class _Store extends NoSubscriptionService {
  @override
  bool get isConfigured => true;
}

void main() {
  const instagram = 'com.instagram.android';
  late DateTime now;
  late SharedPreferences preferences;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    now = DateTime(2026, 3, 10, 9);
    SharedPreferences.setMockInitialValues({});
    preferences = await SharedPreferences.getInstance();
  });

  group('Strictness', () {
    test('each level fixes opens, first wait and urgent skips', () {
      expect(Strictness.gentle.opens, 0);
      expect(Strictness.gentle.waits.first, 10);
      expect(Strictness.gentle.emergencyPasses, 3);
      expect(Strictness.balanced.opens, 10);
      expect(Strictness.balanced.waits.first, 15);
      expect(Strictness.strict.opens, 5);
      expect(Strictness.strict.waits.first, 30);
      expect(Strictness.locked.opens, 3);
      expect(Strictness.locked.waits.first, 60);
      expect(Strictness.locked.emergencyPasses, 0);
    });
  });

  group('PenaltyRepository', () {
    late PenaltyRepository penalty;

    setUp(() => penalty = PenaltyRepository(preferences, clock: () => now));

    test('putting an app straight back is an undo, not a dodge', () async {
      final removedAt = now;
      now = now.add(const Duration(seconds: 20));

      expect(await penalty.judge(removedAt), isNull);
      expect(penalty.factor, 1);
    });

    test('an app that was never taken off costs nothing', () async {
      expect(await penalty.judge(null), isNull);
    });

    test('taking an app off and putting it back doubles the waits, up to '
        'four times, for a day', () async {
      Future<int?> dodge() {
        final removedAt = now;
        now = now.add(const Duration(minutes: 20));
        return penalty.judge(removedAt);
      }

      expect(await dodge(), 2);
      expect(penalty.factor, 2);
      expect(await dodge(), 4);
      expect(await dodge(), 4);

      now = now.add(const Duration(hours: 24, minutes: 1));
      expect(penalty.factor, 1);
      expect(penalty.until, isNull);
    });

    test('an app put back after more than a day costs nothing', () async {
      final removedAt = now;
      now = now.add(const Duration(hours: 30));

      expect(await penalty.judge(removedAt), isNull);
    });
  });

  group('NoticeRepository', () {
    testWidgets('a tap on a notice marks only that one as seen', (
      tester,
    ) async {
      final notices = NoticeRepository(preferences, clock: () => now);
      await notices.add(NoticeKind.quickImported, count: 2);
      await notices.add(NoticeKind.dodge, label: 'Instagram', count: 2);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NoticesScreen(notices: notices),
        ),
      );

      await tester.tap(find.textContaining('Instagram'));
      await tester.pumpAndSettle();

      expect(notices.all.first.isRead, isTrue);
      expect(notices.unread, 1);

      await tester.tap(find.byIcon(LucideIcons.check_check));
      await tester.pumpAndSettle();
      expect(notices.unread, 0);
      expect(find.byIcon(LucideIcons.check_check), findsNothing);
    });

    test('keeps the newest first, counts the unread, and clears', () async {
      final notices = NoticeRepository(preferences, clock: () => now);
      var heard = 0;
      notices.addListener(() => heard++);

      await notices.add(NoticeKind.quickImported, count: 2);
      now = now.add(const Duration(minutes: 1));
      await notices.add(NoticeKind.dodge, label: 'Instagram', count: 2);

      expect(notices.all.first.kind, NoticeKind.dodge);
      expect(notices.all.first.label, 'Instagram');
      expect(notices.unread, 2);

      await notices.markRead(notices.all.last);
      expect(notices.unread, 1);
      expect(notices.all.first.isRead, isFalse);

      await notices.markAllRead();
      expect(notices.unread, 0);
      expect(notices.all, hasLength(2));

      await notices.clear();
      expect(notices.all, isEmpty);
      expect(heard, 5);
    });

    test('drops the oldest beyond what is kept', () async {
      final notices = NoticeRepository(preferences, clock: () => now);
      for (var i = 0; i < NoticeRepository.maxKept + 5; i++) {
        await notices.add(NoticeKind.quickImported, count: i);
      }

      expect(notices.all, hasLength(NoticeRepository.maxKept));
      expect(notices.all.first.count, NoticeRepository.maxKept + 4);
    });
  });

  group('with a database', () {
    late DatabaseService databaseService;
    late BlockerRepository blocker;

    setUp(() {
      databaseService = DatabaseService(
        factory: databaseFactoryFfi,
        path: inMemoryDatabasePath,
      );
      blocker = BlockerRepository(
        blockerService: FakeBlockerService(
          installed: const [
            BlockTarget(package: instagram, label: 'Instagram'),
          ],
        ),
        databaseService: databaseService,
        clock: () => now,
      );
    });

    tearDown(() => databaseService.close());

    test('getting around the pause is caught and written down', () async {
      final notices = NoticeRepository(preferences, clock: () => now);
      final viewModel = BlockedAppsViewModel(
        blockerRepository: blocker,
        penaltyRepository: PenaltyRepository(preferences, clock: () => now),
        noticeRepository: notices,
      );
      await viewModel.load();

      expect(await viewModel.setBlocked(instagram, blocked: true), isNull);
      expect(await viewModel.setBlocked(instagram, blocked: false), isNull);
      now = now.add(const Duration(minutes: 30));
      expect(await viewModel.setBlocked(instagram, blocked: true), 2);

      expect(viewModel.penaltyFactor, 2);
      expect(notices.all.single.kind, NoticeKind.dodge);
      expect(notices.all.single.label, 'Instagram');
      expect(notices.all.single.count, 2);

      // Every change is kept with its time, newest first.
      expect(
        [for (final change in viewModel.changes) change.isBlocked],
        [true, false, true],
      );
      expect(viewModel.changes.first.label, 'Instagram');
      expect(viewModel.changes.first.at, now);
      expect(await blocker.removedAt(instagram), isNull);
    });

    test('an app put straight back is kept in the history without a '
        'penalty', () async {
      final viewModel = BlockedAppsViewModel(
        blockerRepository: blocker,
        penaltyRepository: PenaltyRepository(preferences, clock: () => now),
        noticeRepository: NoticeRepository(preferences, clock: () => now),
      );
      await viewModel.load();
      await viewModel.setBlocked(instagram, blocked: true);
      await viewModel.setBlocked(instagram, blocked: false);
      expect(await blocker.removedAt(instagram), now);
      now = now.add(const Duration(seconds: 20));

      expect(await viewModel.setBlocked(instagram, blocked: true), isNull);
      expect(viewModel.changes, hasLength(3));
      expect(viewModel.penaltyFactor, 1);
    });

    InterceptViewModel intercept({
      Strictness strictness = Strictness.balanced,
      int penaltyFactor = 1,
    }) {
      final viewModel = InterceptViewModel(
        package: instagram,
        blockerRepository: blocker,
        taskRepository: InMemoryTaskRepository(),
        gardenRepository: FakeGardenRepository(),
        clock: () => now,
        strictness: strictness,
        penaltyFactor: penaltyFactor,
      );
      addTearDown(viewModel.dispose);
      return viewModel;
    }

    test('a stricter level starts the day on a longer wait', () async {
      final viewModel = intercept(strictness: Strictness.strict);
      await viewModel.load();

      expect(viewModel.secondsLeft, 30);
      expect(viewModel.hasPenalty, isFalse);
    });

    test('a penalty makes the wait that many times longer', () async {
      final viewModel = intercept(penaltyFactor: 2);
      await viewModel.load();

      expect(viewModel.secondsLeft, 30);
      expect(viewModel.hasPenalty, isTrue);
    });

    test('a penalised wait stops at its ceiling', () async {
      for (var i = 0; i < 6; i++) {
        await blocker.continueTo(instagram);
      }
      final viewModel = intercept(penaltyFactor: 5);
      await viewModel.load();

      expect(viewModel.secondsLeft, penaltyWaitCeiling);
    });

    test('an expense shows the time it was noted until one is set', () async {
      now = DateTime(2026, 3, 10, 14, 5);
      final expenses = SqliteExpenseRepository(
        databaseService: databaseService,
        clock: () => now,
        directory: () async => '.',
      );
      final lunch = await expenses.add(
        amount: 50,
        note: 'lunch',
        category: ExpenseCategory.food,
        day: now,
      );
      final coffee = await expenses.add(
        amount: 20,
        note: 'coffee',
        category: ExpenseCategory.food,
        day: now,
        minutes: 7 * 60 + 30,
      );

      expect(lunch.minutes, isNull);
      expect(lunch.timeMinutes, 14 * 60 + 5);
      expect(coffee.timeMinutes, 7 * 60 + 30);

      // The latest of a day is listed first.
      var listed = await expenses.between(now, now);
      expect([for (final expense in listed) expense.note], ['lunch', 'coffee']);

      await expenses.update(coffee.edited(minutes: 20 * 60));
      listed = await expenses.between(now, now);
      expect([for (final expense in listed) expense.note], ['coffee', 'lunch']);
      expect(listed.first.timeMinutes, 20 * 60);
    });
  });

  Widget app(Widget home, Locale locale) => MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  testWidgets('the plans fit a narrow phone in every language', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final plan = PlanViewModel(
      accessRepository: AccessRepository(preferences),
      subscriptionService: _Store(),
      isOnboardingDone: () => true,
      now: () => now,
    );
    addTearDown(plan.dispose);

    for (final locale in AppLocalizations.supportedLocales) {
      await tester.pumpWidget(
        app(
          PaywallScreen(
            key: ValueKey(locale),
            viewModel: plan,
            companionName: 'Momo',
            onClose: () {},
          ),
          locale,
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(tester.takeException(), isNull, reason: 'language $locale');
    }
    await tester.pumpWidget(const SizedBox());
  });

  Future<({SpendingViewModel spending, WalletViewModel wallet})>
  pockets() async {
    final spending = SpendingViewModel(
      expenseRepository: InMemoryExpenseRepository(),
      clock: () => now,
    );
    await spending.load();
    final wallet = WalletViewModel(
      walletRepository: InMemoryWalletRepository(),
      photoPickerService: FakePhotoPickerService('picked.jpg'),
    );
    await wallet.load();
    return (spending: spending, wallet: wallet);
  }

  testWidgets('the wallet is a stack of two pockets: a tap on the one '
      'behind brings it to the front', (tester) async {
    final (:spending, :wallet) = await pockets();
    var asked = 0;

    await tester.pumpWidget(
      app(
        WalletScreen(
          spending: spending,
          wallet: wallet,
          unlock: () async {
            asked++;
            return true;
          },
        ),
        const Locale('en'),
      ),
    );
    await tester.pump();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.byType(TabBar), findsNothing);
    // The month's total and bars are the front of the wallet.
    expect(find.byType(SpendingMonthCard), findsOneWidget);
    expect(find.text(l10n.spendingEmptyTitle), findsOneWidget);
    expect(asked, 0, reason: 'the papers are not asked for until opened');

    await tester.tap(find.text(l10n.walletPapersTab));
    await tester.pumpAndSettle();

    expect(asked, 1);
    expect(find.byType(SpendingMonthCard), findsNothing);
    expect(find.text(l10n.walletEmptyTitle), findsOneWidget);

    await tester.tap(find.text(l10n.walletMoneyTab));
    await tester.pumpAndSettle();

    expect(find.byType(SpendingMonthCard), findsOneWidget);
    expect(find.text(l10n.spendingEmptyTitle), findsOneWidget);
    expect(asked, 1, reason: 'unlocked once for as long as the screen is');
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaving the app covers the papers, and a long absence locks '
      'them again', (tester) async {
    final (:spending, :wallet) = await pockets();
    var asked = 0;
    final private = <bool>[];
    var now = DateTime(2026, 3, 10, 9);
    walletClock = () => now;
    addTearDown(() => walletClock = DateTime.now);

    await tester.pumpWidget(
      app(
        WalletScreen(
          spending: spending,
          wallet: wallet,
          unlock: () async {
            asked++;
            return true;
          },
          setPrivate: private.add,
        ),
        const Locale('en'),
      ),
    );
    await tester.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.tap(find.text(l10n.walletPapersTab));
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(private, [true]);

    // A short trip away, as for taking a photo: covered, not locked.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    expect(find.text(l10n.walletEmptyTitle).hitTestable(), findsNothing);
    now = now.add(const Duration(seconds: 20));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(asked, 1);
    expect(find.text(l10n.walletEmptyTitle).hitTestable(), findsOneWidget);

    // Gone for longer: asked again on the way back.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    now = now.add(walletRelockAfter);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(asked, 2);
    expect(private, [true, false, true]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a swipe up on the wallet opens the papers and a swipe down '
      'brings the money back', (tester) async {
    final (:spending, :wallet) = await pockets();

    await tester.pumpWidget(
      app(
        WalletScreen(
          spending: spending,
          wallet: wallet,
          unlock: () async => true,
        ),
        const Locale('en'),
      ),
    );
    await tester.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));

    await tester.fling(
      find.byType(SpendingMonthCard),
      const Offset(0, -80),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.walletEmptyTitle), findsOneWidget);

    await tester.fling(find.text('0').first, const Offset(0, 80), 800);
    await tester.pumpAndSettle();
    expect(find.byType(SpendingMonthCard), findsOneWidget);
    expect(find.text(l10n.spendingEmptyTitle), findsOneWidget);
  });
}
