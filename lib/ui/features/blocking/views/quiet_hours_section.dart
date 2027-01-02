import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';

import '../../../../domain/models/block_window.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import '../view_models/blocked_apps_view_model.dart';

/// Hours in which the chosen apps stay shut by themselves every week: the
/// companion sleeps, works or studies, and the apps rest with it.
class QuietHoursSection extends StatelessWidget {
  const QuietHoursSection({super.key, required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(l10n.blockWindows, style: theme.textTheme.titleSmall),
        ),
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final window in viewModel.windows)
                _WindowTile(
                  window: window,
                  onChanged: (changed) => _change(context, changed),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _change(BuildContext context, BlockWindow changed) {
    // With no app chosen it would look like a guard and hold nothing shut.
    if (changed.isOn && !viewModel.hasChosen) {
      AppToast.of(context).show(
        AppLocalizations.of(context).blockWindowsNeedApps,
        tone: ToastTone.warning,
      );
      return;
    }
    viewModel.setWindow(changed);
  }
}

class _WindowTile extends StatelessWidget {
  const _WindowTile({required this.window, required this.onChanged});

  final BlockWindow window;
  final ValueChanged<BlockWindow> onChanged;

  static String _time(BuildContext context, int minutes) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  Future<void> _pick(BuildContext context, {required bool isStart}) async {
    final minutes = isStart ? window.startMinutes : window.endMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked == null) return;
    final at = picked.hour * 60 + picked.minute;
    var next = isStart
        ? window.copyWith(startMinutes: at)
        : window.copyWith(endMinutes: at);
    if (next.length < BlockWindow.minMinutes) {
      // Too short to run at all: the other end moves an hour away.
      next = isStart
          ? next.copyWith(endMinutes: (at + 60) % Duration.minutesPerDay)
          : next.copyWith(
              startMinutes:
                  (at - 60 + Duration.minutesPerDay) % Duration.minutesPerDay,
            );
    }
    onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final start = _time(context, window.startMinutes);
    final end = _time(context, window.endMinutes);
    final (icon, title) = switch (window.kind) {
      BlockWindowKind.sleep => (LucideIcons.moon, l10n.blockWindowSleep),
      BlockWindowKind.work => (LucideIcons.briefcase, l10n.blockWindowWork),
      BlockWindowKind.study => (LucideIcons.book_open, l10n.blockWindowStudy),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          key: ValueKey('window-${window.kind.name}'),
          secondary: Icon(icon, color: scheme.onSurfaceVariant),
          title: Text(title),
          // Once it is on, the two times stand below with their days.
          subtitle: window.isOn ? null : Text('$start – $end'),
          value: window.isOn,
          onChanged: (isOn) {
            Fx.toggle();
            onChanged(window.copyWith(isOn: isOn));
          },
        ),
        if (window.isOn)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    OutlinedButton(
                      onPressed: () => _pick(context, isStart: true),
                      child: Text(l10n.blockWindowFrom(start)),
                    ),
                    OutlinedButton(
                      onPressed: () => _pick(context, isStart: false),
                      child: Text(l10n.blockWindowTo(end)),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    for (var weekday = 1; weekday <= 7; weekday++)
                      Expanded(
                        child: _Day(
                          weekday: weekday,
                          isOn: window.hasWeekday(weekday),
                          onTap: () => onChanged(window.toggleWeekday(weekday)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One day of the week it starts on.
class _Day extends StatelessWidget {
  const _Day({required this.weekday, required this.isOn, required this.onTap});

  final int weekday;
  final bool isOn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    void tap() {
      Fx.tap();
      onTap();
    }

    return Semantics(
      button: true,
      selected: isOn,
      // The first of January 2024 was a Monday.
      label: DateFormat.EEEE(
        AppLocalizations.of(context).localeName,
      ).format(DateTime(2024, 1, weekday)),
      onTap: tap,
      excludeSemantics: true,
      child: InkResponse(
        onTap: tap,
        radius: 24,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: CircleAvatar(
              radius: 18,
              backgroundColor: isOn
                  ? scheme.primaryContainer
                  : Colors.transparent,
              child: Text(
                MaterialLocalizations.of(context).narrowWeekdays[weekday % 7],
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isOn
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
