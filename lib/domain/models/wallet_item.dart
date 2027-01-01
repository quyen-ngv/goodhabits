import 'package:flutter/foundation.dart';

/// A photo the user keeps at hand: an ID card, a ticket, a note on paper.
@immutable
class WalletItem {
  const WalletItem({
    required this.id,
    required this.title,
    required this.path,
    required this.createdAt,
  });

  final int id;
  final String title;

  /// Where the photo is, inside the app's own storage.
  final String path;
  final DateTime createdAt;
}
