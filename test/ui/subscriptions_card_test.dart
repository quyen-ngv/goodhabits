import 'package:companion/data/repositories/subscription_repository.dart';
import 'package:companion/domain/models/subscription.dart';
import 'package:companion/l10n/app_localizations.dart';
import 'package:companion/ui/core/theme/app_theme.dart';
import 'package:companion/ui/features/notes/view_models/subscriptions_view_model.dart';
import 'package:companion/ui/features/notes/views/subscriptions_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Keeps them in memory: a widget test has no real database.
class _InMemory implements SubscriptionRepository {
  final saved = <Subscription>[];
  var _next = 1;

  @override
  Future<List<Subscription>> all() async => [...saved];

  @override
  Future<Subscription> add(Subscription subscription) async {
    final item = subscription.withId(_next++);
    saved.add(item);
    return item;
  }

  @override
  Future<void> update(Subscription subscription) async =>
      saved[saved.indexWhere((item) => item.id == subscription.id)] =
          subscription;

  @override
  Future<void> delete(int id) async =>
      saved.removeWhere((item) => item.id == id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _InMemory repository;
  late SubscriptionsViewModel viewModel;

  Future<AppLocalizations> pump(
    WidgetTester tester, {
    Locale locale = const Locale('vi'),
    double textScale = 1,
  }) async {
    await viewModel.load();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: ListView(children: [SubscriptionsCard(viewModel: viewModel)]),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return AppLocalizations.delegate.load(locale);
  }

  setUp(() {
    repository = _InMemory();
    viewModel = SubscriptionsViewModel(
      repository: repository,
      clock: () => DateTime(2026, 3, 10, 9),
    );
  });

  testWidgets('a name and a price are enough; it can be changed, deleted and '
      'brought back', (tester) async {
    final l10n = await pump(tester);
    await tester.tap(find.byTooltip(l10n.subsAdd));
    await tester.pumpAndSettle();
    final save = find.byType(FilledButton);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.enterText(
      find.byKey(const ValueKey('subscription-name')),
      'Netflix',
    );
    await tester.enterText(
      find.byKey(const ValueKey('subscription-amount')),
      '260k',
    );
    await tester.pump();
    expect(find.text('260.000 đ'), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();

    final saved = repository.saved.single;
    expect(saved.amount, 260000);
    expect(saved.cycle, BillingCycle.month);
    expect(saved.firstDay, DateTime(2026, 3, 10));
    expect(find.text(l10n.subsPerMonth('260.000 đ')), findsOneWidget);
    expect(find.text(l10n.eventToday), findsOneWidget);

    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.subsYearly));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(repository.saved.single.cycle, BillingCycle.year);

    await tester.tap(find.text('Netflix'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump(const Duration(milliseconds: 600));
    expect(repository.saved, isEmpty);
    await tester.tap(find.text(l10n.undo));
    await tester.pumpAndSettle();
    expect(repository.saved.single.name, 'Netflix');
  });

  testWidgets('a long list opens on a tap', (tester) async {
    for (final (index, name) in ['A', 'B', 'C', 'D'].indexed) {
      await repository.add(
        Subscription(
          id: 0,
          name: name,
          amount: 10,
          cycle: BillingCycle.month,
          firstDay: DateTime(2026, 3, 11 + index),
        ),
      );
    }
    final l10n = await pump(tester);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsNothing);
    await tester.tap(find.text(l10n.subsTitle));
    await tester.pumpAndSettle();
    expect(find.text('D'), findsOneWidget);
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('fits a narrow phone with large type in $locale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await repository.add(
        Subscription(
          id: 0,
          name: 'A music plan with a rather long name',
          amount: 1299000,
          cycle: BillingCycle.month,
          firstDay: DateTime(2026, 3, 22),
        ),
      );
      final l10n = await pump(tester, locale: locale, textScale: 1.5);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(l10n.subsAdd));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
