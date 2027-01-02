import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/blocker_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_icon.dart';

/// The apps that are being held back, in one low row under the scene. When
/// the permission that makes it work has been switched off, which otherwise
/// fails without a word, it says that instead.
///
/// Looks again every time the app comes back to the front.
class GuardStrip extends StatefulWidget {
  const GuardStrip({super.key, required this.onOpen});

  /// Opens the screen where the apps are chosen and the permission is
  /// given; done when the user is back from it.
  final Future<void> Function() onOpen;

  @override
  State<GuardStrip> createState() => _GuardStripState();
}

typedef _Guard = ({
  List<({String package, String label})> apps,

  /// How much is chosen, where the system keeps to itself what.
  int count,
  bool isBroken,
  DateTime? breakUntil,
});

class _GuardStripState extends State<GuardStrip> with WidgetsBindingObserver {
  /// Null until it was looked up, and where nothing can be held back.
  _Guard? _guard;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  Future<void> _check() async {
    final blocker = context.read<BlockerRepository?>();
    if (blocker == null || !blocker.isSupported) return;
    try {
      final packages = await blocker.blockedPackages();
      final count = packages.length + (await blocker.selection()).total;
      final apps = [
        for (final package in packages)
          (package: package, label: await blocker.labelFor(package)),
      ]..sort((a, b) => a.label.compareTo(b.label));
      final guard = (
        apps: apps,
        count: count,
        isBroken: count > 0 && !await blocker.isEnabled(),
        breakUntil: blocker.breakUntil,
      );
      if (mounted) setState(() => _guard = guard);
    } on Exception catch (error) {
      debugPrint('GuardStrip: could not check: $error');
    }
  }

  Future<void> _open() async {
    await widget.onOpen();
    if (mounted) await _check();
  }

  @override
  Widget build(BuildContext context) {
    final guard = _guard;
    if (guard == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm + AppSpacing.xs,
        AppSpacing.md,
        0,
      ),
      child: guard.isBroken ? _warning(context) : _row(context, guard),
    );
  }

  Widget _row(BuildContext context, _Guard guard) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final until = guard.breakUntil;
    final text = until != null
        ? l10n.blockBreakOn(TimeOfDay.fromDateTime(until).format(context))
        : guard.count == 0
        ? l10n.appsGuardingNone
        : l10n.appsGuarding(guard.count);
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('guard-strip'),
        onTap: _open,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.sm + 2,
            AppSpacing.sm,
            AppSpacing.sm + 2,
          ),
          child: Row(
            children: [
              Icon(
                until != null
                    ? LucideIcons.circle_pause
                    : guard.count == 0
                    ? LucideIcons.circle_plus
                    : LucideIcons.shield,
                size: 20,
                color: AppColors.meadow,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  text,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              ExcludeSemantics(child: _icons(context, guard)),
              Icon(LucideIcons.chevron_right, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  /// The first few icons, and how many more there are.
  Widget _icons(BuildContext context, _Guard guard) {
    final blocker = context.read<BlockerRepository>();
    final theme = Theme.of(context);
    final room = MediaQuery.sizeOf(context).width < 400 ? 3 : 5;
    final shown = guard.apps.take(room);
    final more = guard.apps.length - shown.length;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final app in shown)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.xs),
            child: AppIcon(
              key: ValueKey(app.package),
              icon: blocker.iconFor(app.package),
              label: app.label,
              size: 26,
            ),
          ),
        if (more > 0)
          Text(
            '+$more',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  Widget _warning(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.errorContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const ValueKey('guard-warning'),
        onTap: _open,
        leading: Icon(LucideIcons.shield, color: scheme.onErrorContainer),
        title: Text(
          l10n.guardOffTitle,
          style: theme.textTheme.titleSmall?.copyWith(
            color: scheme.onErrorContainer,
          ),
        ),
        subtitle: Text(
          l10n.guardOffBody,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onErrorContainer,
          ),
        ),
        trailing: Icon(
          LucideIcons.chevron_right,
          color: scheme.onErrorContainer,
        ),
      ),
    );
  }
}
