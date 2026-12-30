import '../../domain/models/blocking.dart';
import '../../domain/models/day.dart';
import '../services/blocker_service.dart';
import '../services/database_service.dart';

/// The apps the companion steps in front of, and what the user chose each
/// time it did.
class BlockerRepository {
  BlockerRepository({
    required BlockerService blockerService,
    required DatabaseService databaseService,
    DateTime Function() clock = DateTime.now,
  }) : _blockerService = blockerService,
       _databaseService = databaseService,
       _clock = clock;

  final BlockerService _blockerService;
  final DatabaseService _databaseService;
  final DateTime Function() _clock;

  bool get isSupported => _blockerService.isSupported;
  Stream<String> get intercepts => _blockerService.intercepts;

  Future<String?> consumePendingIntercept() =>
      _blockerService.consumePendingIntercept();

  Future<bool> isEnabled() => _blockerService.isEnabled();
  Future<void> openPermissionSettings() =>
      _blockerService.openPermissionSettings();

  /// Supported apps that are installed on this phone.
  Future<List<BlockTarget>> availableTargets() =>
      _blockerService.installedTargets(supportedBlockPackages);

  Future<Set<String>> blockedPackages() => _blockerService.blockedPackages();
  Future<void> setBlockedPackages(Set<String> packages) =>
      _blockerService.setBlockedPackages(packages);

  /// Display name of [package], falling back to the package name.
  Future<String> labelFor(String package) async {
    final targets = await _blockerService.installedTargets([package]);
    return targets.isEmpty ? package : targets.first.label;
  }

  /// The user picked something better; nothing else happens.
  Future<void> resist(String package) =>
      _record(package, InterceptOutcome.resisted);

  /// The user walked away to the phone's home screen.
  Future<void> leave(String package) async {
    await _record(package, InterceptOutcome.resisted);
    await _blockerService.goHome();
  }

  /// The user opens the app anyway, for a limited time.
  Future<void> continueTo(String package) async {
    await _record(package, InterceptOutcome.continued);
    await _blockerService.grantPass(package, passMinutes);
  }

  Future<InterceptCounts> countsFor(DateTime day) async {
    final db = await _databaseService.database;
    final rows = await db.rawQuery(
      'SELECT outcome, COUNT(*) AS n FROM intercept_events '
      'WHERE day = ? GROUP BY outcome',
      [dayKey(day)],
    );
    final byOutcome = {
      for (final row in rows) row['outcome']! as String: row['n']! as int,
    };
    return InterceptCounts(
      resisted: byOutcome[InterceptOutcome.resisted.name] ?? 0,
      continued: byOutcome[InterceptOutcome.continued.name] ?? 0,
    );
  }

  Future<void> _record(String package, InterceptOutcome outcome) async {
    final db = await _databaseService.database;
    final now = _clock();
    await db.insert('intercept_events', {
      'package': package,
      'outcome': outcome.name,
      'day': dayKey(now),
      'created_at': now.millisecondsSinceEpoch,
    });
  }
}
