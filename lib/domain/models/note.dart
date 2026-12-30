import 'package:flutter/foundation.dart';

@immutable
class Note {
  const Note({required this.id, required this.body, required this.createdAt});

  final int id;
  final String body;
  final DateTime createdAt;
}
