import 'package:flutter/foundation.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../domain/models/blocking.dart';

/// Which apps the companion steps in front of, and whether it is allowed to.
class BlockedAppsViewModel extends ChangeNotifier {
  BlockedAppsViewModel({required BlockerRepository blockerRepository})
    : _blockerRepository = blockerRepository;

  final BlockerRepository _blockerRepository;

  List<BlockTarget> _targets = const [];
  Set<String> _blocked = const {};
  bool _isEnabled = false;
  bool _isLoading = true;
  bool _hasError = false;

  bool get isSupported => _blockerRepository.isSupported;
  List<BlockTarget> get targets => _targets;
  bool get isPermissionGranted => _isEnabled;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  bool isBlocked(String package) => _blocked.contains(package);

  Future<void> load() async {
    try {
      _targets = List.unmodifiable(await _blockerRepository.availableTargets());
      _blocked = await _blockerRepository.blockedPackages();
      _isEnabled = await _blockerRepository.isEnabled();
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setBlocked(String package, {required bool blocked}) async {
    final next = {..._blocked};
    blocked ? next.add(package) : next.remove(package);
    try {
      await _blockerRepository.setBlockedPackages(next);
      _blocked = next;
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    notifyListeners();
  }

  Future<void> openPermissionSettings() =>
      _blockerRepository.openPermissionSettings();

  /// Call when the user comes back from system settings.
  Future<void> refreshPermission() async {
    final enabled = await _blockerRepository.isEnabled();
    if (enabled == _isEnabled) return;
    _isEnabled = enabled;
    notifyListeners();
  }
}
