import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';

import '../../../../data/repositories/note_repository.dart';
import '../../../../domain/models/note.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/app_toast.dart';

/// Every note, newest first, with a box to search them.
class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.noteRepository});

  final NoteRepository noteRepository;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  List<Note>? _notes;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final notes = await widget.noteRepository.all();
    if (mounted) setState(() => _notes = notes);
  }

  /// Deleted at once; the toast is the way back.
  Future<void> _delete(Note note) async {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    await widget.noteRepository.delete(note.id);
    await _load();
    toast.show(
      l10n.noteDeleted,
      icon: LucideIcons.trash,
      actionLabel: l10n.undo,
      onAction: () async {
        await widget.noteRepository.add(note.body);
        await _load();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final notes = _notes;
    final needle = _query.trim().toLowerCase();
    final shown = notes == null
        ? const <Note>[]
        : needle.isEmpty
        ? notes
        : [
            for (final note in notes)
              if (note.body.toLowerCase().contains(needle)) note,
          ];
    final dates = DateFormat.yMMMd(l10n.localeName).add_Hm();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.notesTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: WideLayout.page(
                context,
                const EdgeInsets.all(AppSpacing.md),
              ),
              child: TextField(
                key: const ValueKey('notes-search'),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(LucideIcons.search),
                  hintText: l10n.notesSearchHint,
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            Expanded(
              child: notes == null
                  ? const Center(child: CircularProgressIndicator())
                  : shown.isEmpty
                  ? Center(
                      child: Text(
                        notes.isEmpty ? l10n.notesEmpty : l10n.notesNoMatch,
                        style: theme.textTheme.bodyLarge,
                      ),
                    )
                  : ListView.separated(
                      padding: WideLayout.page(
                        context,
                        const EdgeInsets.only(bottom: AppSpacing.lg),
                      ),
                      itemCount: shown.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final note = shown[index];
                        return ListTile(
                          key: ValueKey('note-${note.id}'),
                          title: Text(note.body),
                          subtitle: Text(dates.format(note.createdAt)),
                          trailing: IconButton(
                            key: ValueKey('note-delete-${note.id}'),
                            icon: const Icon(LucideIcons.trash),
                            tooltip: l10n.delete,
                            onPressed: () => _delete(note),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
