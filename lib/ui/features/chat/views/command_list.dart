import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../data/repositories/chat_repository.dart';
import '../../../../domain/models/quick_command.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';

/// The signs that write something down, each with what it is for and a line
/// that shows how it is used. A tap hands the sign to [onPick].
class CommandList extends StatelessWidget {
  const CommandList({
    super.key,
    this.commands = quickCommands,
    required this.onPick,
  });

  final List<QuickCommand> commands;
  final ValueChanged<QuickCommand> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final command in commands)
          Builder(
            builder: (context) {
              final (icon, color, name) = switch (command) {
                QuickCommand.spend => (
                  LucideIcons.banknote,
                  AppColors.amber,
                  l10n.spendingTitle,
                ),
                QuickCommand.habit => (
                  LucideIcons.repeat,
                  AppColors.sky,
                  l10n.kindHabit,
                ),
                QuickCommand.event => (
                  LucideIcons.calendar_check,
                  AppColors.violet,
                  l10n.calendarTitle,
                ),
                QuickCommand.note => (
                  LucideIcons.sticky_note,
                  AppColors.lead,
                  l10n.notesTitle,
                ),
                QuickCommand.todo || QuickCommand.help => (
                  LucideIcons.circle_check_big,
                  AppColors.green,
                  l10n.kindTodo,
                ),
              };
              return InkWell(
                key: ValueKey('command-${command.name}'),
                borderRadius: BorderRadius.circular(14),
                onTap: () => onPick(command),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: kMinInteractiveDimension,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 20, color: color),
                        const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                quickExample(l10n, command),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                name,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// The sign being typed where the cursor is: "@sp".
final _typedSign = RegExp(r'(?:^|(?<=\s))[@＠]\S*$');

RegExpMatch? _signAt(TextEditingValue value) {
  final cursor = value.selection.isValid
      ? value.selection.baseOffset
      : value.text.length;
  return _typedSign.firstMatch(value.text.substring(0, cursor));
}

/// The commands the sign being typed in [value] may become; none while no
/// sign is being typed.
List<QuickCommand> commandsBeingTyped(TextEditingValue value) =>
    switch (_signAt(value)?.group(0)) {
      final typed? => quickCommandsFor(typed),
      null => const [],
    };

/// Puts the sign of [command] where one is being typed in [controller].
void completeCommand(TextEditingController controller, QuickCommand command) {
  final value = controller.value;
  final typed = _signAt(value);
  if (typed == null) return;
  final sign = '${quickSign(command)} ';
  controller.value = TextEditingValue(
    text: value.text.replaceRange(typed.start, typed.end, sign),
    selection: TextSelection.collapsed(offset: typed.start + sign.length),
  );
}

/// Types the "@" that brings up the list.
void startCommandSign(TextEditingController controller) {
  final text = controller.text;
  final needsSpace = text.isNotEmpty && !text.endsWith(' ');
  final signed = '$text${needsSpace ? ' ' : ''}@';
  controller.value = TextEditingValue(
    text: signed,
    selection: TextSelection.collapsed(offset: signed.length),
  );
}
