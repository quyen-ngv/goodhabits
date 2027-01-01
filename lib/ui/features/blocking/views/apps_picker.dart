import 'package:flutter/material.dart';
import '../../../core/fx.dart';
import '../../../core/widgets/app_toast.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../domain/models/blocking.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/app_icon.dart';
import '../view_models/blocked_apps_view_model.dart';

/// The installed apps, each with its own icon and a switch: the ones that
/// are easy to lose time in first. With [showAll], every other app follows
/// and a search box helps to find one.
class AppsPicker extends StatelessWidget {
  const AppsPicker({super.key, required this.viewModel, this.showAll = false});

  final BlockedAppsViewModel viewModel;
  final bool showAll;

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
    if (viewModel.usesSystemShield) {
      return _SystemPicker(viewModel: viewModel);
    }
    if (viewModel.targets.isEmpty) {
      return Text(l10n.appsNoneInstalled, style: muted);
    }

    final tempting = viewModel.tempting;
    // Without anything tempting installed, the short list would be empty.
    final others =
        showAll || viewModel.tempting.isEmpty && viewModel.query.isEmpty
        ? viewModel.others
        : const <BlockTarget>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // In the short list every chosen app is in sight with its switch
        // on, and a strip growing above would push the list from under
        // the finger.
        // Always there, with words while nothing is chosen: a card that
        // came and went with the first app pushed the list from under the
        // finger.
        _Guarded(viewModel: viewModel),
        const SizedBox(height: AppSpacing.md),
        if (showAll) ...[
          TextField(
            onChanged: viewModel.search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: l10n.appsSearch,
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (tempting.isEmpty && others.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(l10n.appsNoMatch, style: muted),
          ),
        if (tempting.isNotEmpty) ...[
          _GroupTitle(l10n.appsSectionTempting),
          _AppGroup(apps: tempting, viewModel: viewModel),
        ],
        if (others.isNotEmpty) ...[
          if (tempting.isNotEmpty) const SizedBox(height: AppSpacing.md),
          _GroupTitle(l10n.appsSectionAll),
          _AppGroup(apps: others, viewModel: viewModel),
        ],
      ],
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpacing.xs, bottom: AppSpacing.sm),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

/// A card of apps, each with its icon and a switch.
class _AppGroup extends StatelessWidget {
  const _AppGroup({required this.apps, required this.viewModel});

  final List<BlockTarget> apps;
  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final app in apps)
            SwitchListTile(
              key: ValueKey(app.package),
              secondary: AppIcon(
                icon: viewModel.iconFor(app.package),
                label: app.label,
              ),
              title: Text(
                app.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              value: viewModel.isBlocked(app.package),
              onChanged: (blocked) =>
                  _setBlocked(context, viewModel, app, blocked: blocked),
            ),
        ],
      ),
    );
  }
}

/// The apps the companion stands guard at, as a row of their icons. A tap
/// on one lets it go.
class _Guarded extends StatelessWidget {
  const _Guarded({required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final chosen = viewModel.chosen;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.lead,
        image: AppPaint.lead,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.shield_moon_rounded,
                size: 18,
                color: scheme.onPrimary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  chosen.isEmpty
                      ? l10n.appsGuardingNone
                      : l10n.appsGuarding(chosen.length),
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: scheme.onPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
          if (chosen.isEmpty)
            // As tall as a row of icons, so the first app moves nothing.
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.appsGuardingHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onPrimary.withValues(alpha: 0.82),
                    height: 1.35,
                  ),
                ),
              ),
            )
          else
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final app in chosen)
                  Tooltip(
                    message: app.label,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () =>
                          _setBlocked(context, viewModel, app, blocked: false),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          AppIcon(
                            icon: viewModel.iconFor(app.package),
                            label: app.label,
                            size: 44,
                          ),
                          PositionedDirectional(
                            end: -4,
                            top: -4,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: scheme.surface,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                size: 14,
                                color: scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Where the system keeps the list of apps to itself: says how much is
/// chosen and opens the system's picker, which also asks for the permission.
class _SystemPicker extends StatelessWidget {
  const _SystemPicker({required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.appsChosenCount(viewModel.selection.total),
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.appsSystemPickerBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
          if (viewModel.isPermissionDenied) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.screenTimeDenied,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.tertiary,
                height: 1.5,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: () async {
              final toast = AppToast.of(context);
              final l10n = AppLocalizations.of(context);
              final factor = await viewModel.pickTargets();
              if (factor == null) return;
              toast.show(
                l10n.interceptPenalty(factor),
                tone: ToastTone.warning,
              );
            },
            child: Text(l10n.appsChoose),
          ),
        ],
      ),
    );
  }
}

/// Puts [app] on the list or takes it off, and says what that means: taking
/// an app off and putting it back to get around the pause makes the waits
/// longer.
Future<void> _setBlocked(
  BuildContext context,
  BlockedAppsViewModel viewModel,
  BlockTarget app, {
  required bool blocked,
}) async {
  final toast = AppToast.of(context);
  final l10n = AppLocalizations.of(context);
  Fx.toggle();
  final factor = await viewModel.setBlocked(app.package, blocked: blocked);
  final text = !blocked
      ? l10n.dodgeRemoveWarning(app.label)
      : factor != null
      ? l10n.dodgeCaught(app.label, factor)
      : null;
  if (text == null) return;
  toast.show(
    text,
    tone: factor != null ? ToastTone.warning : ToastTone.plain,
    icon: factor != null ? null : Icons.shield_moon_rounded,
  );
}
