import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../blocking/view_models/blocked_apps_view_model.dart';

/// What the phone has to allow, one card each: what it is for, and a button
/// that asks. Nothing here has to be answered to go on.
class PermissionSteps extends StatefulWidget {
  const PermissionSteps({
    super.key,
    required this.apps,
    required this.onAskNotifications,
  });

  /// For stepping in front of apps; null where the system asks by itself.
  final BlockedAppsViewModel? apps;

  /// Asks for notifications; null where there are none.
  final Future<bool> Function()? onAskNotifications;

  @override
  State<PermissionSteps> createState() => _PermissionStepsState();
}

class _PermissionStepsState extends State<PermissionSteps> {
  /// The switch for the apps is in the settings of the phone, so it is
  /// looked at again when the user comes back.
  late final AppLifecycleListener _lifecycle;

  /// What the user answered here; null before that.
  bool? _notifies;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => widget.apps?.refreshPermission(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _askNotifications() async {
    bool isAllowed;
    try {
      isAllowed = await widget.onAskNotifications!();
    } on Exception catch (error) {
      debugPrint('Asking for notifications failed: $error');
      isAllowed = false;
    }
    if (mounted) setState(() => _notifies = isAllowed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.onAskNotifications != null)
          _PermissionTile(
            key: const ValueKey('ob-allow-notifications'),
            icon: LucideIcons.bell_ring,
            title: l10n.permNotifyTitle,
            body: l10n.permNotifyBody,
            warning: _notifies == false ? l10n.permNotifyOff : null,
            isGranted: _notifies ?? false,
            buttonLabel: l10n.permAllow,
            onAsk: _askNotifications,
          ),
        if (widget.apps case final apps?)
          _PermissionTile(
            key: const ValueKey('ob-allow-apps'),
            icon: LucideIcons.hand,
            title: l10n.permissionTitle,
            body: '${l10n.permissionBody}\n\n${l10n.permissionSteps}',
            isGranted: apps.isPermissionGranted,
            buttonLabel: l10n.permissionOpenSettings,
            onAsk: apps.openPermissionSettings,
          ),
      ],
    );
  }
}

class _PermissionTile extends StatelessWidget {
  const _PermissionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.isGranted,
    required this.buttonLabel,
    required this.onAsk,
    this.warning,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isGranted;
  final String buttonLabel;
  final VoidCallback onAsk;

  /// What is wrong after the user said no.
  final String? warning;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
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
                isGranted ? LucideIcons.circle_check : icon,
                color: isGranted ? AppColors.meadow : scheme.primary,
              ),
              const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isGranted)
            Text(l10n.permGranted, style: theme.textTheme.bodyMedium)
          else ...[
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.5,
              ),
            ),
            if (warning case final warning?) ...[
              const SizedBox(height: AppSpacing.sm),
              Semantics(
                liveRegion: true,
                child: Text(warning, style: theme.textTheme.bodyMedium),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonal(onPressed: onAsk, child: Text(buttonLabel)),
          ],
        ],
      ),
    );
  }
}
