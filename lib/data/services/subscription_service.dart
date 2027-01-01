import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

enum PlanPeriod { yearly, monthly }

/// One plan as the store sells it, with the store's own price texts.
class PlanOffer {
  const PlanOffer({
    required this.period,
    required this.price,
    this.pricePerMonth,
    this.savingPercent,
    this.comparePrice,
    this.trialDays,
  });

  final PlanPeriod period;

  /// Price for the whole period, e.g. "399.000 ₫".
  final String price;

  /// What a yearly plan comes to each month.
  final String? pricePerMonth;

  /// How much cheaper a year is than twelve single months.
  final int? savingPercent;

  /// What twelve single months come to, for a yearly plan to be set
  /// against: the store's own monthly price times twelve.
  final String? comparePrice;

  /// Free days the store gives before the first charge, when this account
  /// may still have them. The store counts them, not the device.
  final int? trialDays;
}

/// [pending] is a payment the store took but has not settled (a bank
/// transfer, a parent's approval): Pro opens by itself once it is.
enum PurchaseOutcome { bought, cancelled, pending, failed }

/// The store subscription behind Pro.
abstract class SubscriptionService {
  /// Whether this build can reach a store at all. A build without a store
  /// key can sell nothing, so it must lock nothing either.
  bool get isConfigured;

  /// Sends the new answer whenever the store says Pro started or ended.
  Stream<bool> get proChanges;

  Future<bool> isPro();

  /// The id the store knows this install by, for the chat server to check
  /// the plan with. Null without a store.
  Future<String?> appUserId();
  Future<List<PlanOffer>> offers();
  Future<PurchaseOutcome> buy(PlanPeriod period);

  /// Whether a purchase made earlier on this store account was found.
  Future<bool> restore();
}

/// For builds without a store key and for platforms without a store.
class NoSubscriptionService implements SubscriptionService {
  @override
  bool get isConfigured => false;

  @override
  Stream<bool> get proChanges => const Stream.empty();

  @override
  Future<bool> isPro() async => false;

  @override
  Future<String?> appUserId() async => null;

  @override
  Future<List<PlanOffer>> offers() async => const [];

  @override
  Future<PurchaseOutcome> buy(PlanPeriod period) async =>
      PurchaseOutcome.failed;

  @override
  Future<bool> restore() async => false;
}

/// Subscriptions through RevenueCat: the entitlement `pro`, and the current
/// offering with one yearly and one monthly package.
class RevenueCatSubscriptionService implements SubscriptionService {
  RevenueCatSubscriptionService(this._apiKey);

  /// Keys the app is built with (`--dart-define`). Empty means no store.
  static const androidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');
  static const iosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');

  static const _entitlement = 'pro';

  final String _apiKey;
  final _changes = StreamController<bool>.broadcast();
  Future<void>? _setup;

  @override
  bool get isConfigured => true;

  @override
  Stream<bool> get proChanges => _changes.stream;

  Future<void> _ready() => _setup ??= () async {
    try {
      await Purchases.configure(PurchasesConfiguration(_apiKey));
      Purchases.addCustomerInfoUpdateListener(
        (info) => _changes.add(_hasPro(info)),
      );
    } on Object {
      // One failure (no network at the first start) must not stand for
      // the rest of the run: the next call tries again.
      _setup = null;
      rethrow;
    }
  }();

  /// Free days of [product], or null when it has none for this account.
  static int? _trialDays(StoreProduct product) {
    final intro = product.introductoryPrice;
    if (intro == null || intro.price > 0) return null;
    final unit = switch (intro.periodUnit) {
      PeriodUnit.day => 1,
      PeriodUnit.week => 7,
      PeriodUnit.month => 30,
      PeriodUnit.year => 365,
      PeriodUnit.unknown => 0,
    };
    final days = unit * intro.periodNumberOfUnits * intro.cycles.clamp(1, 12);
    return days > 0 ? days : null;
  }

  static String? _money(double amount, String currencyCode) {
    try {
      return NumberFormat.simpleCurrency(name: currencyCode).format(amount);
    } on Object {
      return null;
    }
  }

  bool _hasPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(_entitlement);

  @override
  Future<bool> isPro() async {
    await _ready();
    return _hasPro(await Purchases.getCustomerInfo());
  }

  @override
  Future<String?> appUserId() async {
    await _ready();
    return Purchases.appUserID;
  }

  Future<Offering?> _offering() async {
    await _ready();
    return (await Purchases.getOfferings()).current;
  }

  @override
  Future<List<PlanOffer>> offers() async {
    final offering = await _offering();
    final yearly = offering?.annual?.storeProduct;
    final monthly = offering?.monthly?.storeProduct;
    return [
      if (yearly != null)
        PlanOffer(
          period: PlanPeriod.yearly,
          price: yearly.priceString,
          pricePerMonth: yearly.pricePerMonthString,
          savingPercent: monthly == null || monthly.price <= 0
              ? null
              : (100 * (1 - yearly.price / (monthly.price * 12))).round(),
          comparePrice: monthly == null || monthly.price * 12 <= yearly.price
              ? null
              : _money(monthly.price * 12, monthly.currencyCode),
          trialDays: _trialDays(yearly),
        ),
      if (monthly != null)
        PlanOffer(
          period: PlanPeriod.monthly,
          price: monthly.priceString,
          trialDays: _trialDays(monthly),
        ),
    ];
  }

  @override
  Future<PurchaseOutcome> buy(PlanPeriod period) async {
    try {
      final offering = await _offering();
      final package = switch (period) {
        PlanPeriod.yearly => offering?.annual,
        PlanPeriod.monthly => offering?.monthly,
      };
      if (package == null) return PurchaseOutcome.failed;
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return _hasPro(result.customerInfo)
          ? PurchaseOutcome.bought
          : PurchaseOutcome.failed;
    } on PlatformException catch (error) {
      final code = PurchasesErrorHelper.getErrorCode(error);
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      if (code == PurchasesErrorCode.paymentPendingError) {
        return PurchaseOutcome.pending;
      }
      debugPrint('Purchase failed: ${error.code} ${error.message}');
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<bool> restore() async {
    await _ready();
    return _hasPro(await Purchases.restorePurchases());
  }
}
