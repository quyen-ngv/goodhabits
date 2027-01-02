import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/social_progress.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_dialog.dart';
import '../view_models/blocked_apps_view_model.dart';

/// A wait as it reads in a line of text: 15s, 3 min.
String waitText(int seconds) =>
    seconds < 60 ? '${seconds}s' : '${seconds ~/ 60} min';

/// Switches blocking off for as long as the user says. The apps stay on the
/// list and their use is still counted; blocking comes back by itself.
class BreakSection extends StatelessWidget {
  const BreakSection({super.key, required this.viewModel});

  final BlockedAppsViewModel viewModel;

  /// Minutes offered with one tap; any other length is picked on the clock.
  static const _choices = [15, 30, 60, 120];

  /// Lets the wait of the chosen level pass first; true to go ahead.
  Future<bool> _isSure(BuildContext context) async {
    final wait = viewModel.breakWaitSeconds;
    if (wait == 0) return true;
    final l10n = AppLocalizations.of(context);
    return showConfirmDialog(
      context,
      icon: LucideIcons.circle_pause,
      title: l10n.breakAskTitle,
      message: l10n.breakAskBody,
      confirmLabel: l10n.breakAskConfirm,
      waitSeconds: wait,
    );
  }

  Future<void> _start(BuildContext context, int minutes) async {
    Fx.toggle();
    if (!await _isSure(context)) return;
    await viewModel.startBreak(Duration(minutes: minutes));
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        DateTime.now().add(const Duration(hours: 1)),
      ),
    );
    if (picked == null || !context.mounted) return;
    if (!await _isSure(context)) return;
    final now = DateTime.now();
    var until = DateTime(
      now.year,
      now.month,
      now.day,
      picked.hour,
      picked.minute,
    );
    // A time that is already past today means tomorrow.
    if (!until.isAfter(now)) {
      until = DateTime(
        now.year,
        now.month,
        now.day + 1,
        picked.hour,
        picked.minute,
      );
    }
    await viewModel.startBreak(until.difference(now));
  }

  static String _time(BuildContext context, DateTime until) {
    final localizations = MaterialLocalizations.of(context);
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(until),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return DateUtils.isSameDay(until, DateTime.now())
        ? time
        : '$time, ${localizations.formatShortMonthDay(until)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final until = viewModel.breakUntil;
    return Material(
      color: until == null ? scheme.surfaceContainer : scheme.tertiaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  LucideIcons.circle_pause,
                  color: until == null
                      ? scheme.onSurfaceVariant
                      : scheme.onTertiaryContainer,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    until == null
                        ? l10n.blockBreak
                        : l10n.blockBreakOn(_time(context, until)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: until == null ? null : scheme.onTertiaryContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (until == null)
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final minutes in _choices)
                    ActionChip(
                      key: ValueKey('break-$minutes'),
                      label: Text(
                        spanText(
                          minutes * 60,
                          minute: l10n.widgetUnitMin,
                          hour: l10n.widgetUnitHour,
                        ),
                      ),
                      onPressed: () => _start(context, minutes),
                    ),
                  ActionChip(
                    key: const ValueKey('break-pick'),
                    avatar: const Icon(LucideIcons.clock, size: 18),
                    label: Text(l10n.blockBreakPick),
                    onPressed: () => _pick(context),
                  ),
                ],
              )
            else
              FilledButton(
                key: const ValueKey('break-end'),
                onPressed: () {
                  Fx.toggle();
                  viewModel.endBreak();
                },
                child: Text(l10n.blockBreakEnd),
              ),
          ],
        ),
      ),
    );
  }
}
