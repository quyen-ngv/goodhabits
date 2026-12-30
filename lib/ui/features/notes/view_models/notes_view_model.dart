import 'package:flutter/foundation.dart';

import '../../../../data/repositories/note_repository.dart';
import '../../../../domain/models/note.dart';

class NotesViewModel extends ChangeNotifier {
  NotesViewModel({required NoteRepository noteRepository})
    : _noteRepository = noteRepository;

  final NoteRepository _noteRepository;

  List<Note> _notes = const [];
  bool _isLoading = true;
  bool _hasError = false;

  List<Note> get notes => _notes;
  bool get isLoading => _isLoading;
  bool get hasError => _hasError;

  Future<void> load() => _run(() async {});

  Future<void> add(String body) {
    final trimmed = body.trim();
    if (trimmed.isEmpty) return Future.value();
    return _run(() => _noteRepository.add(trimmed));
  }

  Future<void> delete(Note note) => _run(() => _noteRepository.delete(note.id));

  Future<void> _run(Future<void> Function() change) async {
    try {
      await change();
      _notes = List.unmodifiable(await _noteRepository.all());
      _hasError = false;
    } on Exception catch (error, stackTrace) {
      debugPrint('NotesViewModel failed: $error\n$stackTrace');
      _hasError = true;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
