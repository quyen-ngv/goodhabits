import 'package:flutter/material.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/blocked_apps_view_model.dart';

/// Explains why the accessibility permission is needed, shows whether it is
/// on, and opens system settings. Re-checks when the user comes back.
class PermissionCard extends StatefulWidget {
  const PermissionCard({super.key, required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  State<PermissionCard> createState() => _PermissionCardState();
}

class _PermissionCardState extends State<PermissionCard> {
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: widget.viewModel.refreshPermission,
  );

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viewModel = widget.viewModel;
    final granted = viewModel.isPermissionGranted;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                granted
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
                color: granted ? scheme.secondary : scheme.tertiary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  granted ? l10n.permissionGranted : l10n.permissionMissing,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          if (!granted) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.permissionBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.permissionSteps,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: viewModel.openPermissionSettings,
              child: Text(l10n.permissionOpenSettings),
            ),
          ],
        ],
      ),
    );
  }
}
