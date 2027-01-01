import 'dart:io';

import 'package:path/path.dart' as p;

import '../../domain/models/day.dart';
import '../../domain/models/expense.dart';
import '../services/assistant_service.dart';

/// What a photo of a bill says was spent.
typedef Receipt = ({
  double amount,
  String note,
  ExpenseCategory category,
  DateTime? day,
});

/// Reads bills with the companion's model. The photo is sent to the app's
/// server for that one reading and is not kept there.
class ReceiptRepository {
  ReceiptRepository({
    required AssistantService assistantService,
    required String Function() language,
    required Currency Function() currency,
    DateTime Function() clock = DateTime.now,
  }) : _assistantService = assistantService,
       _language = language,
       _currency = currency,
       _clock = clock;

  final AssistantService _assistantService;
  final String Function() _language;
  final Currency Function() _currency;
  final DateTime Function() _clock;

  /// Whether there is a model to read bills at all.
  bool get isAvailable => _assistantService.isAvailable;

  /// The expense on the photo at [path], or null when no total can be read
  /// off it. Throws an [AssistantException] when the model is out of reach.
  Future<Receipt?> read(String path) async {
    final now = _clock();
    final reading = await _assistantService.readReceipt(
      bytes: await File(path).readAsBytes(),
      mediaType: switch (p.extension(path).toLowerCase()) {
        '.png' => 'image/png',
        '.webp' => 'image/webp',
        _ => 'image/jpeg',
      },
      language: _language(),
      currency: _currency().code,
      today: dayKey(now),
    );
    if (reading == null) return null;
    final day = reading.day;
    return (
      amount: reading.amount,
      note: reading.note,
      category:
          ExpenseCategory.values.asNameMap()[reading.category] ??
          ExpenseCategory.other,
      // A date in the future is a misreading.
      day: day == null || day.isAfter(now) ? null : day,
    );
  }
}
