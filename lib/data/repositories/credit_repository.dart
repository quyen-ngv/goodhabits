import 'dart:async';

import 'package:flutter/foundation.dart';

import '../services/assistant_service.dart';

/// The credits left today, as last heard from the server. Listeners hear
/// about every change, so the number follows each answer in the chat.
class CreditRepository extends ChangeNotifier {
  CreditRepository(this._source) {
    _counts = _source.creditCounts.listen((count) {
      final known = _status;
      _status = (
        left: count.left,
        limit: count.limit,
        proLimit: known?.proLimit ?? count.limit,
        resetsAt: known?.resetsAt,
      );
      notifyListeners();
    });
  }

  final CreditSource _source;
  late final StreamSubscription<CreditCount> _counts;
  CreditStatus? _status;
  bool _isDisposed = false;

  /// Null while the server has not said, so nothing made up is shown.
  CreditStatus? get status => _status;

  /// Asks the server again. What was known stays when it does not answer.
  /// [fresh] is for right after a purchase.
  Future<void> refresh({bool fresh = false}) async {
    final status = await _source.loadCredits(fresh: fresh);
    if (status == null || _isDisposed) return;
    _status = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    _counts.cancel();
    super.dispose();
  }
}
