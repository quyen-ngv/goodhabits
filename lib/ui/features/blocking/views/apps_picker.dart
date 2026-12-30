import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/blocked_apps_view_model.dart';

/// Switch list of installed apps the companion can step in front of.
class AppsPicker extends StatelessWidget {
  const AppsPicker({super.key, required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyLarge?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    if (!viewModel.isSupported) {
      return Text(l10n.blockerUnsupported, style: muted);
    }
    if (viewModel.isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (viewModel.hasError) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.loadError, style: muted),
          TextButton(onPressed: viewModel.load, child: Text(l10n.retry)),
        ],
      );
    }
    if (viewModel.targets.isEmpty) {
      return Text(l10n.appsNoneInstalled, style: muted);
    }

    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final target in viewModel.targets)
            SwitchListTile(
              title: Text(target.label),
              value: viewModel.isBlocked(target.package),
              activeTrackColor: theme.colorScheme.secondary,
              onChanged: (blocked) =>
                  viewModel.setBlocked(target.package, blocked: blocked),
            ),
        ],
      ),
    );
  }
}
