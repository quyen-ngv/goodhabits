import 'package:flutter/material.dart';

import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';

class NewItemDraft {
  const NewItemDraft({
    required this.title,
    required this.kind,
    this.reminderMinutes,
  });

  final String title;
  final TaskKind kind;

  /// Daily reminder time as minutes after midnight, or null for none.
  final int? reminderMinutes;
}

/// Bottom sheet that returns a [NewItemDraft] when the user confirms.
class AddItemSheet extends StatefulWidget {
  const AddItemSheet({super.key});

  @override
  State<AddItemSheet> createState() => _AddItemSheetState();
}

class _AddItemSheetState extends State<AddItemSheet> {
  final _title = TextEditingController();
  TaskKind _kind = TaskKind.todo;
  TimeOfDay? _reminder;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final reminder = _reminder;
    Navigator.of(context).pop(
      NewItemDraft(
        title: title,
        kind: _kind,
        reminderMinutes: reminder == null
            ? null
            : reminder.hour * 60 + reminder.minute,
      ),
    );
  }

  Future<void> _pickReminder() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminder ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _reminder = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reminder = _reminder;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 120,
            decoration: InputDecoration(
              labelText: l10n.addItemHint,
              counterText: '',
            ),
            onSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<TaskKind>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: TaskKind.todo, label: Text(l10n.kindTodo)),
              ButtonSegment(value: TaskKind.habit, label: Text(l10n.kindHabit)),
            ],
            selected: {_kind},
            onSelectionChanged: (selection) =>
                setState(() => _kind = selection.first),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: _pickReminder,
                    icon: const Icon(Icons.notifications_none_rounded),
                    label: Text(
                      reminder == null
                          ? l10n.reminderAdd
                          : l10n.reminderAt(reminder.format(context)),
                    ),
                  ),
                ),
              ),
              if (reminder != null)
                IconButton(
                  tooltip: l10n.reminderRemove,
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => _reminder = null),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          ListenableBuilder(
            listenable: _title,
            builder: (context, _) => FilledButton(
              onPressed: _title.text.trim().isEmpty ? null : _submit,
              child: Text(l10n.addItem),
            ),
          ),
        ],
      ),
    );
  }
}
