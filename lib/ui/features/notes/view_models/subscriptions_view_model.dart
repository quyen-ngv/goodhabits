import 'package:flutter/foundation.dart';

import '../../../../data/repositories/subscription_repository.dart';
import '../../../../domain/models/subscription.dart';

/// What is paid for again and again, soonest payment first.
class SubscriptionsViewModel extends ChangeNotifier {
  SubscriptionsViewModel({
    required SubscriptionRepository repository,
    DateTime Function() clock = DateTime.now,
  }) : _repository = repository,
       _clock = clock;

  final SubscriptionRepository _repository;
  final DateTime Function() _clock;

  List<Subscription> _items = const [];
  List<Subscription> get items => _items;
  DateTime get today => _clock();

  /// What they come to in a month on average, without needless decimals.
  double get perMonth {
    final sum = _items.fold(0.0, (sum, item) => sum + item.perMonth);
    return sum >= 1000 ? sum.roundToDouble() : (sum * 100).round() / 100;
  }

  Future<void> load() => _run(() async {});

  Future<void> add(Subscription subscription) =>
      _run(() => _repository.add(subscription));

  Future<void> update(Subscription subscription) =>
      _run(() => _repository.update(subscription));

  Future<void> delete(Subscription subscription) =>
      _run(() => _repository.delete(subscription.id));

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      _items = List.unmodifiable(await _repository.all());
    } on Exception catch (error, stackTrace) {
      debugPrint('SubscriptionsViewModel failed: $error\n$stackTrace');
    } finally {
      notifyListeners();
    }
  }
}
