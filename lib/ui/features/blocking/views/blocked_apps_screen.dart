import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/blocked_apps_view_model.dart';
import 'apps_picker.dart';
import 'permission_card.dart';

class BlockedAppsScreen extends StatelessWidget {
  const BlockedAppsScreen({super.key, required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsApps)),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(
              l10n.appsBody,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppsPicker(viewModel: viewModel),
            if (viewModel.isSupported && !viewModel.isLoading) ...[
              const SizedBox(height: AppSpacing.lg),
              PermissionCard(viewModel: viewModel),
            ],
          ],
        ),
      ),
    );
  }
}
