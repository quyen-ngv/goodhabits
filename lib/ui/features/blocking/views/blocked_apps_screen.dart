import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../cutback/views/mission_tile.dart';
import '../view_models/blocked_apps_view_model.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/social_progress.dart';
import 'apps_picker.dart';
import 'break_section.dart';
import 'permission_card.dart';
import 'quiet_hours_section.dart';

class BlockedAppsScreen extends StatelessWidget {
  const BlockedAppsScreen({super.key, required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.settingsApps),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => ListView(
          padding: WideLayout.page(
            context,
            const EdgeInsets.all(AppSpacing.md),
          ),
          children: [
            // Above the list, which can be long. The system's picker asks
            // for the permission itself.
            if (viewModel.isSupported &&
                !viewModel.usesSystemShield &&
                !viewModel.isLoading)
              PermissionCard(viewModel: viewModel),
            // Before the list of every app, which can be very long.
            if (viewModel.isSupported && !viewModel.isLoading) ...[
              if (viewModel.hasChosen) ...[
                MissionTile(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  onOpen: () => context.push(Routes.cutback),
                ),
                BreakSection(viewModel: viewModel),
                if (viewModel.isMuting case final isMuting?) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Material(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(AppRadius.card),
                    clipBehavior: Clip.antiAlias,
                    child: SwitchListTile(
                      key: const ValueKey('mute-notifications'),
                      secondary: const Icon(LucideIcons.bell_off),
                      title: Text(l10n.muteTitle),
                      subtitle: Text(l10n.muteBody),
                      value: isMuting,
                      onChanged: viewModel.setMuting,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
              ],
              QuietHoursSection(viewModel: viewModel),
              const SizedBox(height: AppSpacing.lg),
            ],
            AppsPicker(viewModel: viewModel, showAll: true),
            if (viewModel.changes.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              _History(viewModel: viewModel),
            ],
          ],
        ),
      ),
    );
  }
}

/// What was put on the list and taken off it lately, with the time, so the
/// user sees what the app sees. Taking an app off and putting it back makes
/// the waits longer.
class _History extends StatelessWidget {
  const _History({required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final factor = viewModel.penaltyFactor;

    String line(BlockChange change) => change.isBreak
        ? change.isBlocked
              ? l10n.blockBreakEndLog
              : l10n.blockBreakLog(
                  spanText(
                    (int.tryParse(change.label) ?? 0) * 60,
                    minute: l10n.widgetUnitMin,
                    hour: l10n.widgetUnitHour,
                  ),
                )
        : change.package.isEmpty
        ? l10n.appsHistoryCount(int.tryParse(change.label) ?? 0)
        : change.isBlocked
        ? l10n.appsHistoryAdded(change.label)
        : l10n.appsHistoryRemoved(change.label);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Text(l10n.appsHistory, style: theme.textTheme.titleSmall),
        ),
        if (factor > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.sm,
              AppSpacing.xs,
              AppSpacing.sm,
              0,
            ),
            child: Text(
              l10n.interceptPenalty(factor),
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.error),
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Material(
          color: scheme.surfaceContainer,
          borderRadius: BorderRadius.circular(AppRadius.card),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              children: [
                for (final change in viewModel.changes)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Icon(
                          change.isBlocked
                              ? LucideIcons.circle_plus
                              : LucideIcons.circle_minus,
                          size: 18,
                          color: change.isBlocked
                              ? AppColors.meadow
                              : scheme.error,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            line(change),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${localizations.formatShortMonthDay(change.at)} · '
                          '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(change.at), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
