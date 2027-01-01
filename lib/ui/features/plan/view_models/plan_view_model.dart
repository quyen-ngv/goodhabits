import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/access_repository.dart';
import '../../../../data/services/subscription_service.dart';

enum PlanStatus { pro, trial, expired }

/// What went wrong on the plans screen, for the screen to put into words.
enum PlanMessage { storeUnavailable, failed, pending, nothingToRestore }

/// Where the prices are: asked for, here, or not to be had right now.
enum OffersState { loading, ready, failed }

/// The free trial, the paid plan and the plans on sale.
class PlanViewModel extends ChangeNotifier {
  PlanViewModel({
    required AccessRepository accessRepository,
    required SubscriptionService subscriptionService,
    required bool Function() isOnboardingDone,
    DateTime Function() now = DateTime.now,
  }) : _access = accessRepository,
       _subscriptions = subscriptionService,
       _isOnboardingDone = isOnboardingDone,
       _now = now,
       _isPro = accessRepository.wasPro {
    _changes = subscriptionService.proChanges.listen(_setPro);
  }

  final AccessRepository _access;
  final SubscriptionService _subscriptions;
  final bool Function() _isOnboardingDone;
  final DateTime Function() _now;
  late final StreamSubscription<bool> _changes;

  bool _isPro;
  bool _isBusy = false;
  // Only what the store itself says is shown: a price made up here would
  // be wrong in every country but one.
  List<PlanOffer> _offers = const [];
  OffersState _offersState = OffersState.loading;
  bool _isLoadingOffers = false;
  PlanPeriod _selected = PlanPeriod.yearly;

  int get trialDays => AccessRepository.trialDays;
  bool get isBusy => _isBusy;
  List<PlanOffer> get offers => _offers;
  OffersState get offersState => _offersState;

  /// Whether the chosen plan can be bought: its price is known and nothing
  /// else is under way.
  bool get canBuy => !_isBusy && offer(_selected) != null;

  /// Free days the store gives on the chosen plan, or null when it gives
  /// none (they were used before, or the plan has none).
  int? get storeTrialDays => offer(_selected)?.trialDays;
  PlanPeriod get selected => _selected;

  PlanOffer? offer(PlanPeriod period) =>
      _offers.where((offer) => offer.period == period).firstOrNull;

  /// The lowest price a month, for the quiet "from …" lines.
  String? get lowestMonthlyPrice =>
      offer(PlanPeriod.yearly)?.pricePerMonth ??
      offer(PlanPeriod.monthly)?.price;

  DateTime? get _trialEnd => _access.trialStart?.add(Duration(days: trialDays));

  PlanStatus get status {
    if (_isPro) return PlanStatus.pro;
    final end = _trialEnd;
    return end == null || _now().isBefore(end)
        ? PlanStatus.trial
        : PlanStatus.expired;
  }

  /// Free days left, counting the one that is running.
  int get trialDaysLeft {
    final end = _trialEnd;
    if (end == null) return trialDays;
    final minutes = end.difference(_now()).inMinutes;
    return minutes <= 0 ? 0 : (minutes / 1440).ceil().clamp(1, trialDays);
  }

  /// Whether the free days are over with no plan chosen. What was saved
  /// stays readable; stepping in front of apps, the assistant and adding
  /// new things stop. Never in a build that cannot sell a plan.
  bool get isLocked =>
      status == PlanStatus.expired && _subscriptions.isConfigured;

  /// Starts the trial once the walk-through is done, and asks the store
  /// whether a plan is running.
  Future<void> refresh() async {
    if (_isOnboardingDone()) await _access.startTrial(_now());
    if (_subscriptions.isConfigured) {
      try {
        await _setPro(await _subscriptions.isPro());
        return;
      } on Exception catch (error) {
        // The last known answer stays.
        debugPrint('Asking the store about the plan failed: $error');
      }
    }
    notifyListeners();
  }

  /// Asks the store for the plans and their prices. Called at the start
  /// and again from "try again"; prices already shown stay while it asks.
  Future<void> loadOffers() async {
    if (_isLoadingOffers) return;
    _isLoadingOffers = true;
    if (_offers.isEmpty && _offersState != OffersState.loading) {
      _offersState = OffersState.loading;
      notifyListeners();
    }
    try {
      final offers = _subscriptions.isConfigured
          ? await _subscriptions.offers()
          : const <PlanOffer>[];
      if (offers.isNotEmpty) {
        _offers = offers;
        if (offer(_selected) == null) _selected = offers.first.period;
      }
    } on Exception catch (error) {
      debugPrint('Loading the plans failed: $error');
    } finally {
      _isLoadingOffers = false;
      _offersState = _offers.isEmpty ? OffersState.failed : OffersState.ready;
      notifyListeners();
    }
  }

  void select(PlanPeriod period) {
    if (_selected == period) return;
    _selected = period;
    notifyListeners();
  }

  Future<PlanMessage?> buy() async {
    if (!_subscriptions.isConfigured) return PlanMessage.storeUnavailable;
    return _busy(() async {
      switch (await _subscriptions.buy(_selected)) {
        case PurchaseOutcome.bought:
          await _setPro(true);
          return null;
        case PurchaseOutcome.cancelled:
          return null;
        case PurchaseOutcome.pending:
          return PlanMessage.pending;
        case PurchaseOutcome.failed:
          return PlanMessage.failed;
      }
    });
  }

  Future<PlanMessage?> restore() async {
    if (!_subscriptions.isConfigured) return PlanMessage.storeUnavailable;
    return _busy(() async {
      try {
        final found = await _subscriptions.restore();
        await _setPro(found);
        return found ? null : PlanMessage.nothingToRestore;
      } on Exception catch (error) {
        debugPrint('Restoring purchases failed: $error');
        return PlanMessage.storeUnavailable;
      }
    });
  }

  Future<PlanMessage?> _busy(Future<PlanMessage?> Function() work) async {
    if (_isBusy) return null;
    _isBusy = true;
    notifyListeners();
    try {
      return await work();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<void> _setPro(bool isPro) async {
    _isPro = isPro;
    await _access.setWasPro(isPro);
    notifyListeners();
  }

  @override
  void dispose() {
    _changes.cancel();
    super.dispose();
  }
}
