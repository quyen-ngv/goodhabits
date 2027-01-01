import 'package:companion/data/repositories/access_repository.dart';
import 'package:companion/data/services/subscription_service.dart';
import 'package:companion/ui/features/plan/view_models/plan_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Store extends NoSubscriptionService {
  bool pro = false;

  @override
  bool get isConfigured => true;

  @override
  Future<bool> isPro() async => pro;

  /// What the store answers when asked for the plans; null is no answer.
  List<PlanOffer>? onSale = const [
    PlanOffer(
      period: PlanPeriod.yearly,
      price: r'$39.99',
      pricePerMonth: r'$3.33',
      trialDays: 3,
    ),
    PlanOffer(period: PlanPeriod.monthly, price: r'$4.99'),
  ];
  PurchaseOutcome outcome = PurchaseOutcome.bought;

  @override
  Future<List<PlanOffer>> offers() async =>
      onSale ?? (throw Exception('no connection'));

  @override
  Future<PurchaseOutcome> buy(PlanPeriod period) async {
    if (outcome == PurchaseOutcome.bought) pro = true;
    return outcome;
  }
}

void main() {
  late DateTime now;

  Future<PlanViewModel> build(SubscriptionService store) async {
    SharedPreferences.setMockInitialValues({});
    return PlanViewModel(
      accessRepository: AccessRepository(await SharedPreferences.getInstance()),
      subscriptionService: store,
      isOnboardingDone: () => true,
      now: () => now,
    );
  }

  setUp(() => now = DateTime(2027, 1, 1, 9));

  test('three free days count down, then the app locks', () async {
    final plan = await build(_Store());
    await plan.refresh();
    expect(plan.status, PlanStatus.trial);
    expect(plan.trialDaysLeft, 3);

    now = DateTime(2027, 1, 3, 10);
    expect(plan.trialDaysLeft, 1);
    expect(plan.isLocked, isFalse);

    now = DateTime(2027, 1, 4, 9);
    expect(plan.status, PlanStatus.expired);
    expect(plan.trialDaysLeft, 0);
    expect(plan.isLocked, isTrue);
  });

  test('buying a plan opens the app again', () async {
    final plan = await build(_Store());
    await plan.refresh();
    await plan.loadOffers();
    now = DateTime(2027, 1, 10);
    expect(plan.isLocked, isTrue);

    expect(await plan.buy(), isNull);
    expect(plan.status, PlanStatus.pro);
    expect(plan.isLocked, isFalse);
  });

  test('a build without a store never locks', () async {
    final plan = await build(NoSubscriptionService());
    await plan.refresh();
    now = DateTime(2027, 2, 1);
    expect(plan.status, PlanStatus.expired);
    expect(plan.isLocked, isFalse);
    expect(await plan.buy(), PlanMessage.storeUnavailable);
  });

  group('prices', () {
    test('none is shown until the store has answered', () async {
      final plan = await build(_Store());
      expect(plan.offers, isEmpty);
      expect(plan.offersState, OffersState.loading);
      expect(plan.canBuy, isFalse);
      expect(plan.lowestMonthlyPrice, isNull);

      await plan.loadOffers();
      expect(plan.offersState, OffersState.ready);
      expect(plan.offer(PlanPeriod.yearly)!.price, r'$39.99');
      expect(plan.canBuy, isTrue);
      expect(plan.storeTrialDays, 3);
      plan.select(PlanPeriod.monthly);
      expect(plan.storeTrialDays, isNull);
    });

    test('a store that does not answer can be asked again', () async {
      final store = _Store()..onSale = null;
      final plan = await build(store);
      await plan.loadOffers();
      expect(plan.offersState, OffersState.failed);
      expect(plan.canBuy, isFalse);

      store.onSale = const [
        PlanOffer(period: PlanPeriod.monthly, price: '4,99 €'),
      ];
      await plan.loadOffers();
      expect(plan.offersState, OffersState.ready);
      // The plan that was chosen is not on sale: the one that is, is.
      expect(plan.selected, PlanPeriod.monthly);
      expect(plan.canBuy, isTrue);

      // Prices already shown stay when a later ask fails.
      store.onSale = null;
      await plan.loadOffers();
      expect(plan.offersState, OffersState.ready);
      expect(plan.offers, hasLength(1));
    });

    test('a build without a store has nothing to sell', () async {
      final plan = await build(NoSubscriptionService());
      await plan.loadOffers();
      expect(plan.offersState, OffersState.failed);
      expect(plan.offers, isEmpty);
    });
  });

  test('a payment that waits is said to wait, not to have failed', () async {
    final store = _Store()..outcome = PurchaseOutcome.pending;
    final plan = await build(store);
    await plan.refresh();
    await plan.loadOffers();
    expect(await plan.buy(), PlanMessage.pending);
    expect(plan.status, PlanStatus.trial);

    // The store says so itself once the payment is through.
    store.outcome = PurchaseOutcome.failed;
    expect(await plan.buy(), PlanMessage.failed);
  });
}
