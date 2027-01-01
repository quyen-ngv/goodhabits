import 'package:flutter/foundation.dart';

import '../../data/services/surface_service.dart';

/// What a button outside the app (on a widget, a tile, a shortcut) asked
/// it to open. The home screen takes it out and opens that.
class LaunchInbox extends ChangeNotifier {
  LaunchAction? _pending;

  void put(LaunchAction action) {
    _pending = action;
    notifyListeners();
  }

  /// What is waiting, taken away by asking.
  LaunchAction? take() {
    final action = _pending;
    _pending = null;
    return action;
  }
}
