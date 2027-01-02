import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/centered_message.dart';
import '../../cutback/view_models/cutback_view_model.dart';
import '../../cutback/views/cutback_section.dart';
import '../../summary/view_models/summary_view_model.dart';
import '../../summary/views/social_progress_section.dart';
import '../view_models/pet_view_model.dart';
import 'fold.dart';

/// Today on the companion's page: the one mission, the time on the paused
/// apps, and folded away under them the plan for using them less.
class TodaySection extends StatelessWidget {
  const TodaySection({
    super.key,
    required this.summary,
    required this.cutback,
    required this.pets,
    required this.onChooseApps,
    required this.onOpenWeek,
  });

  final SummaryViewModel summary;
  final CutbackViewModel cutback;

  /// Knows today's mission and what was earned.
  final PetViewModel pets;

  /// Opens the list of apps; done when the user is back from it.
  final Future<void> Function() onChooseApps;
  final VoidCallback onOpenWeek;

  Future<void> _load() => Future.wait([summary.load(), cutback.load()]);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([summary, cutback, pets]),
      builder: (context, _) {
        if (summary.isLoading || cutback.isLoading || !pets.isLoaded) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.lg),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (summary.hasError || cutback.hasError) {
          return CenteredMessage(
            title: l10n.loadError,
            action: TextButton(onPressed: _load, child: Text(l10n.retry)),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MissionCard(pet: pets.pet),
            const SizedBox(height: AppSpacing.sm),
            SocialProgressSection(
              progress: summary.progress,
              iconFor: summary.iconFor,
            ),
            const SizedBox(height: AppSpacing.sm),
            Material(
              color: theme.colorScheme.surfaceContainer,
              borderRadius: BorderRadius.circular(AppRadius.card),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Fold(
                    title: l10n.cutbackTitle,
                    inset: AppSpacing.md,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: CutbackSection(
                        viewModel: cutback,
                        onChooseApps: () async {
                          await onChooseApps();
                          await _load();
                        },
                      ),
                    ),
                  ),
                  ListTile(
                    key: const ValueKey('summary-week'),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    title: Text(
                      l10n.weekReportOpen,
                      style: theme.textTheme.titleSmall,
                    ),
                    trailing: const Icon(LucideIcons.chevron_right, size: 20),
                    onTap: onOpenWeek,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
