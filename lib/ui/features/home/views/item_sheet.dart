import 'package:flutter/material.dart';

import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/task_icon.dart';

/// What the user decided in an [ItemSheet].
sealed class ItemSheetResult {
  const ItemSheetResult();
}

/// Keep the item with these values.
class SaveItem extends ItemSheetResult {
  const SaveItem({
    required this.title,
    required this.kind,
    this.reminderMinutes,
    this.icon,
  });

  final String title;
  final TaskKind kind;

  /// Daily reminder time as minutes after midnight, or null for none.
  final int? reminderMinutes;
  final String? icon;
}

/// Remove the item that was being edited.
class DeleteItem extends ItemSheetResult {
  const DeleteItem();
}

/// Bottom sheet that adds a to-do or habit, or edits [initial]. It pops
/// with an [ItemSheetResult], or with nothing when dismissed.
class ItemSheet extends StatefulWidget {
  const ItemSheet({super.key, this.initial});

  final Task? initial;

  @override
  State<ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<ItemSheet> {
  late final _title = TextEditingController(text: widget.initial?.title);
  late TaskKind _kind = widget.initial?.kind ?? TaskKind.todo;
  late String? _icon = widget.initial?.icon;
  late TimeOfDay? _reminder = switch (widget.initial?.reminderMinutes) {
    final minutes? => TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    null => null,
  };

  bool get _isNew => widget.initial == null;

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
      SaveItem(
        title: title,
        kind: _kind,
        icon: _icon,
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

  /// Fills the sheet with a ready-made habit; the user can still change it.
  void _usePreset(String title, String icon) => setState(() {
    _title.text = title;
    _icon = icon;
    _kind = TaskKind.habit;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final reminder = _reminder;
    final label = theme.textTheme.labelLarge?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final presets = [
      (l10n.presetWater, 'water'),
      (l10n.presetRead, 'book'),
      (l10n.presetWalk, 'walk'),
      (l10n.presetCalm, 'calm'),
      (l10n.presetSleep, 'sleep'),
      (l10n.presetPhone, 'phone'),
    ];
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_isNew) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(l10n.ideasLabel, style: label),
              ),
              const SizedBox(height: AppSpacing.sm),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  itemCount: presets.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(width: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final (title, icon) = presets[index];
                    final (data, color) = taskIconFor(icon, TaskKind.habit);
                    return ActionChip(
                      avatar: Icon(data, size: 18, color: color),
                      label: Text(title),
                      onPressed: () => _usePreset(title, icon),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Row(
                children: [
                  TaskIconBadge(icon: _icon, kind: _kind, size: 52),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: TextField(
                      controller: _title,
                      autofocus: _isNew,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      maxLength: 120,
                      decoration: InputDecoration(
                        labelText: l10n.addItemHint,
                        counterText: '',
                      ),
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: SegmentedButton<TaskKind>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: TaskKind.todo,
                    label: Text(l10n.kindTodo),
                  ),
                  ButtonSegment(
                    value: TaskKind.habit,
                    label: Text(l10n.kindHabit),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: (selection) =>
                    setState(() => _kind = selection.first),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(l10n.iconLabel, style: label),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                itemCount: taskIcons.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final name = taskIcons.keys.elementAt(index);
                  final isSelected = name == _icon;
                  return Semantics(
                    button: true,
                    selected: isSelected,
                    label: name,
                    child: GestureDetector(
                      // Tapping the chosen one again goes back to the
                      // default picture.
                      onTap: () =>
                          setState(() => _icon = isSelected ? null : name),
                      child: TaskIconBadge(
                        icon: name,
                        kind: _kind,
                        size: 48,
                        isSelected: isSelected,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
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
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: ListenableBuilder(
                listenable: _title,
                builder: (context, _) => FilledButton(
                  onPressed: _title.text.trim().isEmpty ? null : _submit,
                  child: Text(_isNew ? l10n.addItem : l10n.saveItem),
                ),
              ),
            ),
            if (!_isNew) ...[
              const SizedBox(height: AppSpacing.xs),
              Center(
                child: TextButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pop(const DeleteItem()),
                  icon: const Icon(Icons.delete_outline_rounded),
                  label: Text(l10n.delete),
                  style: TextButton.styleFrom(foregroundColor: scheme.error),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
