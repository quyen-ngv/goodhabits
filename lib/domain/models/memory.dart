import 'package:flutter/foundation.dart';

/// One lasting thing the companion knows about the user.
@immutable
class Memory {
  const Memory({required this.id, required this.fact, required this.createdAt});

  final int id;
  final String fact;
  final DateTime createdAt;
}
