import 'package:flutter/material.dart';

import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/entrance.dart';
import '../view_models/intercept_view_model.dart';

/// Shown in front of an app the user wants to use less.
class InterceptScreen extends StatelessWidget {
  const InterceptScreen({
    super.key,
    required this.viewModel,
    required this.companionName,
    required this.onDone,
  });

  final InterceptViewModel viewModel;
  final String companionName;

  /// Called after the user has made a choice, to leave this screen.
  final VoidCallback onDone;

  Future<void> _choose(Future<void> Function() choice) async {
    await choice();
    onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return PopScope(
      canPop: false,
      // Going back would land in the paused app, so it counts as skipping.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _choose(viewModel.leave);
      },
      child: Scaffold(
        body: SafeArea(
          child: ListenableBuilder(
            listenable: viewModel,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: Entrance(
                      child: CompanionCharacter(
                        mood: CompanionMood.waiting,
                        size: 150,
                        growth: viewModel.plant.growth,
                        isBloomed: viewModel.plant.isBloomed,
                        flower: viewModel.plant.kind,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    companionName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    l10n.interceptTitle(viewModel.appLabel),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    viewModel.suggestions.isEmpty
                        ? l10n.interceptNoSuggestions
                        : l10n.interceptSuggest,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Expanded(
                    child: ListView.separated(
                      itemCount: viewModel.suggestions.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final item = viewModel.suggestions[index];
                        return Material(
                          color: scheme.surfaceContainer,
                          borderRadius: BorderRadius.circular(AppRadius.card),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            minTileHeight: 64,
                            title: Text(item.task.title),
                            trailing: const Icon(Icons.arrow_forward_rounded),
                            onTap: () => _choose(viewModel.resist),
                          ),
                        );
                      },
                    ),
                  ),
                  Text(
                    l10n.interceptPlantHint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.secondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => _choose(viewModel.leave),
                    child: Text(l10n.interceptLeave),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    style: TextButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      foregroundColor: scheme.onSurfaceVariant,
                    ),
                    onPressed: viewModel.canContinue
                        ? () => _choose(viewModel.continueAnyway)
                        : null,
                    child: Text(
                      viewModel.secondsLeft > 0
                          ? l10n.interceptWait(viewModel.secondsLeft)
                          : l10n.interceptContinue(
                              viewModel.appLabel,
                              passMinutes,
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
