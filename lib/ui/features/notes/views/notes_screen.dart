import 'package:flutter/material.dart';

import '../../../../domain/models/note.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/centered_message.dart';
import '../view_models/notes_view_model.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.viewModel});

  final NotesViewModel viewModel;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final body = _input.text;
    if (body.trim().isEmpty) return;
    _input.clear();
    await widget.viewModel.add(body);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = widget.viewModel;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.notesTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) {
                  if (viewModel.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (viewModel.hasError) {
                    return CenteredMessage(
                      title: l10n.loadError,
                      action: TextButton(
                        onPressed: viewModel.load,
                        child: Text(l10n.retry),
                      ),
                    );
                  }
                  if (viewModel.notes.isEmpty) {
                    return CenteredMessage(
                      title: l10n.notesEmptyTitle,
                      body: l10n.notesEmptyBody,
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: viewModel.notes.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final note = viewModel.notes[index];
                      return _NoteTile(
                        key: ValueKey(note.id),
                        note: note,
                        onDelete: () => viewModel.delete(note),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.sm,
                AppSpacing.md,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      minLines: 1,
                      maxLines: 4,
                      maxLength: 2000,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l10n.notesHint,
                        counterText: '',
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  IconButton.filled(
                    tooltip: l10n.addItem,
                    icon: const Icon(Icons.arrow_upward_rounded),
                    onPressed: _submit,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteTile extends StatelessWidget {
  const _NoteTile({super.key, required this.note, required this.onDelete});

  final Note note;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final stamp =
        '${localizations.formatShortDate(note.createdAt)} · '
        '${TimeOfDay.fromDateTime(note.createdAt).format(context)}';

    return Dismissible(
      key: ValueKey('dismiss-note-${note.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: scheme.onError,
          semanticLabel: l10n.delete,
        ),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(note.body, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              stamp,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
