import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_character.dart';
import '../../cutback/views/mission_tile.dart';
import '../view_models/summary_view_model.dart';
import 'social_progress_section.dart';

class SummaryScreen extends StatelessWidget {
  const SummaryScreen({super.key, required this.viewModel});

  final SummaryViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.summaryTitle),
      ),
      body: ListenableBuilder(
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
          return ListView(
            padding: WideLayout.page(
              context,
              const EdgeInsets.all(AppSpacing.md),
            ),
            children: [
              SocialProgressSection(
                progress: viewModel.progress,
                iconFor: viewModel.iconFor,
                companion: CompanionCharacter(
                  mood: viewModel.mood,
                  size: 96,
                  growth: viewModel.plants.last.growth,
                  isBloomed: viewModel.plants.last.isBloomed,
                  flower: viewModel.plants.last.kind,
                  isInteractive: true,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              MissionTile(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                onOpen: () => context.push(Routes.cutback),
              ),
              Material(
                color: theme.colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.card),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  key: const ValueKey('summary-week'),
                  dense: true,
                  title: Text(
                    l10n.weekReportOpen,
                    style: theme.textTheme.titleSmall,
                  ),
                  trailing: const Icon(LucideIcons.chevron_right),
                  onTap: () => context.push(Routes.week),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
