import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../data/repositories/notice_repository.dart';
import '../../../../data/repositories/penalty_repository.dart';
import '../../../../domain/models/notice.dart';
import '../../../../domain/models/block_window.dart';
import '../../../../domain/models/blocking.dart';

/// Which apps the companion steps in front of, and whether it is allowed to.
class BlockedAppsViewModel extends ChangeNotifier {
  BlockedAppsViewModel({
    required BlockerRepository blockerRepository,
    PenaltyRepository? penaltyRepository,
    NoticeRepository? noticeRepository,
  }) : _blockerRepository = blockerRepository,
       _penaltyRepository = penaltyRepository,
       _noticeRepository = noticeRepository;

  final BlockerRepository _blockerRepository;
  final PenaltyRepository? _penaltyRepository;
  final NoticeRepository? _noticeRepository;

  /// How many times longer the waits are now; 1 when there is no penalty.
  int get penaltyFactor => _penaltyRepository?.factor ?? 1;

  /// What was put on the list and taken off it lately, newest first.
  List<BlockChange> get changes => _changes;
  List<BlockChange> _changes = const [];

  /// Makes the waits longer when an app comes back that was taken off at
  /// [removedAt], and writes a notice about it.
  Future<int?> _judge(DateTime? removedAt, String label) async {
    final factor = await _penaltyRepository?.judge(removedAt);
    if (factor != null) {
      await _noticeRepository?.add(
        NoticeKind.dodge,
        label: label,
        count: factor,
      );
    }
    return factor;
  }

  List<BlockTarget> _targets = const [];
  Set<String> _blocked = const {};
  BlockSelection _selection = const BlockSelection();
  bool _isEnabled = false;
  bool? _isMuting;
  bool _hasAskedPermission = false;
  bool _isLoading = true;
  bool _hasError = false;

  bool get isSupported => _blockerRepository.isSupported;

  /// Whether the apps are picked in the system's own picker, which also
  /// asks for the permission. [targets] and [isBlocked] are then unused and
  /// [selection] says how much is chosen.
  bool get usesSystemShield => _blockerRepository.usesSystemShield;
  BlockSelection get selection => _selection;
  List<BlockTarget> get targets => _targets;
  bool get isPermissionGranted => _isEnabled;

  /// Whether the chosen apps are kept from notifying; null hides the switch.
  bool? get isMuting => _isMuting;

  /// The user was asked for the permission and it is still off.
  bool get isPermissionDenied => _hasAskedPermission && !_isEnabled;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  bool isBlocked(String package) => _blocked.contains(package);

  /// Whether any app is chosen at all; without one, quiet hours would hold
  /// nothing shut.
  bool get hasChosen =>
      usesSystemShield ? _selection.total > 0 : _blocked.isNotEmpty;

  /// The hours in which the chosen apps stay shut by themselves.
  List<BlockWindow> get windows => _blockerRepository.windows;

  Future<void> setWindow(BlockWindow changed) async {
    try {
      await _blockerRepository.setWindows([
        for (final window in windows)
          window.kind == changed.kind ? changed : window,
      ]);
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    notifyListeners();
  }

  /// Until when blocking is switched off, or null when it is on.
  DateTime? get breakUntil => _blockerRepository.breakUntil;

  /// Seconds to wait before blocking can be switched off.
  int get breakWaitSeconds => _blockerRepository.strictness.breakWaitSeconds;

  Timer? _breakTimer;

  /// Switches blocking off for [length], with the use still counted.
  Future<void> startBreak(Duration length) =>
      _changeBreak(() => _blockerRepository.startBreak(length));

  Future<void> endBreak() => _changeBreak(_blockerRepository.endBreak);

  Future<void> _changeBreak(Future<void> Function() change) async {
    try {
      await change();
      _changes = await _blockerRepository.changes();
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    _watchBreak();
    notifyListeners();
  }

  /// Shows blocking as on again the moment the break is over.
  void _watchBreak() {
    _breakTimer?.cancel();
    final until = breakUntil;
    if (until == null || _isDisposed) return;
    _breakTimer = Timer(
      until.difference(DateTime.now()) + const Duration(seconds: 1),
      notifyListeners,
    );
  }

  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    _breakTimer?.cancel();
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_isDisposed) super.notifyListeners();
  }

  String _query = '';

  /// What the user typed to find an app.
  String get query => _query;

  void search(String query) {
    _query = query.trim().toLowerCase();
    notifyListeners();
  }

  Iterable<BlockTarget> get _found => _query.isEmpty
      ? _targets
      : _targets.where((app) => app.label.toLowerCase().contains(_query));

  /// The apps the companion steps in front of.
  List<BlockTarget> get chosen => [
    for (final app in _targets)
      if (_blocked.contains(app.package)) app,
  ];

  /// Found apps that are easy to lose time in, and all the other ones.
  List<BlockTarget> get tempting => [
    for (final app in _found)
      if (app.isTempting) app,
  ];
  List<BlockTarget> get others => [
    for (final app in _found)
      if (!app.isTempting) app,
  ];

  /// The icon of [package] as a PNG, or null.
  Future<Uint8List?> iconFor(String package) =>
      _blockerRepository.iconFor(package);

  Future<void> load() async {
    try {
      if (usesSystemShield) {
        _selection = await _blockerRepository.selection();
      } else {
        _targets = List.unmodifiable(
          await _blockerRepository.availableTargets(),
        );
        _blocked = await _blockerRepository.blockedPackages();
      }
      _isEnabled = await _blockerRepository.isEnabled();
      _isMuting = await _blockerRepository.isMuting();
      _changes = await _blockerRepository.changes();
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      _watchBreak();
      notifyListeners();
    }
    if (_suggestsSocial) await suggestSocial();
  }

  bool _suggestsSocial = false;

  /// The user wants no apps chosen for them, so a suggestion that still
  /// waits for the list to load is dropped.
  void dropSuggestion() => _suggestsSocial = false;

  /// Chooses the installed social media apps for a user who has never
  /// chosen anything, so the walk-through starts from a list to trim
  /// instead of an empty one. Does nothing once the list was ever changed.
  Future<void> suggestSocial() async {
    if (_isLoading) {
      _suggestsSocial = true;
      return;
    }
    _suggestsSocial = false;
    if (usesSystemShield || _blocked.isNotEmpty || _changes.isNotEmpty) return;
    final social = [
      for (final app in _targets)
        if (app.isSocial) app,
    ];
    if (social.isEmpty) return;
    _blocked = {for (final app in social) app.package};
    notifyListeners();
    try {
      await _blockerRepository.setBlockedPackages(_blocked);
      for (final app in social) {
        await _blockerRepository.logChange(
          app.package,
          label: app.label,
          blocked: true,
        );
      }
      _changes = await _blockerRepository.changes();
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
      _blocked = const {};
    }
    notifyListeners();
  }

  /// Puts [package] on the list or takes it off. Returns how many times
  /// longer the waits became when putting it back was a way around the
  /// pause, and null otherwise.
  Future<int?> setBlocked(String package, {required bool blocked}) async {
    final next = {..._blocked};
    blocked ? next.add(package) : next.remove(package);
    int? factor;
    // Shown at once, so the switch follows the finger; the saving and the
    // history come after.
    final before = _blocked;
    _blocked = next;
    notifyListeners();
    try {
      // The history says when it was taken off, if it was.
      final removedAt = blocked
          ? await _blockerRepository.removedAt(package)
          : null;
      await _blockerRepository.setBlockedPackages(next);
      _hasError = false;
      final label =
          _targets
              .where((app) => app.package == package)
              .map((app) => app.label)
              .firstOrNull ??
          package;
      await _blockerRepository.logChange(
        package,
        label: label,
        blocked: blocked,
      );
      if (blocked) factor = await _judge(removedAt, label);
      _changes = await _blockerRepository.changes();
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
      _blocked = before;
    }
    notifyListeners();
    return factor;
  }

  /// Opens the system's picker; it asks for the permission first if needed.
  ///
  /// The system does not say which apps were picked, only how many, so the
  /// history keeps the count: fewer than before is something taken off,
  /// more is something put back. Returns how many times longer the waits
  /// became when that was a way around the pause.
  Future<int?> pickTargets() async {
    int? factor;
    try {
      final picked = await _blockerRepository.pickTargets();
      if (picked != null) {
        final before = _selection.total;
        _selection = picked;
        if (picked.total != before) {
          final grew = picked.total > before;
          final removedAt = grew
              ? await _blockerRepository.removedAt('')
              : null;
          await _blockerRepository.logChange(
            '',
            label: '${picked.total}',
            blocked: grew,
          );
          if (grew) factor = await _judge(removedAt, '');
          _changes = await _blockerRepository.changes();
        }
      }
      _isEnabled = await _blockerRepository.isEnabled();
      _hasAskedPermission = true;
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('BlockedAppsViewModel failed: $error\n$stackTrace');
      _hasError = true;
    }
    notifyListeners();
    return factor;
  }

  Future<void> openPermissionSettings() =>
      _blockerRepository.openPermissionSettings();

  /// Call when the user comes back from system settings.
  Future<void> refreshPermission() async {
    final enabled = await _blockerRepository.isEnabled();
    final muting = await _blockerRepository.isMuting();
    if (enabled == _isEnabled && muting == _isMuting) return;
    _isEnabled = enabled;
    _isMuting = muting;
    notifyListeners();
  }

  /// Keeps the chosen apps from notifying, or lets them again. Without the
  /// permission the system settings open, and the switch moves when the
  /// user comes back with it.
  Future<void> setMuting(bool isMuting) async {
    await _blockerRepository.setMuting(isMuting);
    await refreshPermission();
  }
}
