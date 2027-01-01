import 'package:flutter/foundation.dart';

import '../../../../data/repositories/week_repository.dart';
import '../../../../domain/models/week_report.dart';

/// The last finished week, for the companion to tell.
class WeekViewModel extends ChangeNotifier {
  WeekViewModel({required WeekRepository weekRepository})
    : _weekRepository = weekRepository;

  final WeekRepository _weekRepository;

  WeekReport? _report;
  bool _isLoading = true;

  /// Null while loading and when loading failed.
  WeekReport? get report => _report;
  bool get isLoading => _isLoading;

  Future<void> load() async {
    try {
      _report = await _weekRepository.load();
    } on Exception catch (error, stackTrace) {
      debugPrint('WeekViewModel failed: $error\n$stackTrace');
      _report = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Keeps the picture of the card as a file and returns where it is.
  Future<String> saveCard(Uint8List png) => _weekRepository.saveCard(png);
}
