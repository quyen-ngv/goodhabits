import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/task_icon.dart';

class TodayItemTile extends StatefulWidget {
  const TodayItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TodayItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  State<TodayItemTile> createState() => _TodayItemTileState();
}

class _TodayItemTileState extends State<TodayItemTile> {
  bool _isPressed = false;

  void _toggle() {
    // Finishing something should be felt; undoing it only acknowledged.
    widget.item.isDone
        ? HapticFeedback.selectionClick()
        : HapticFeedback.lightImpact();
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = widget.item;
    final reminderMinutes = item.task.reminderMinutes;
    final details = [
      if (item.task.kind == TaskKind.habit)
        item.streak > 0 ? l10n.streakDays(item.streak) : l10n.habitRepeatsDaily,
      if (reminderMinutes != null)
        l10n.reminderAt(
          TimeOfDay(
            hour: reminderMinutes ~/ 60,
            minute: reminderMinutes % 60,
          ).format(context),
        ),
    ];
    final titleColor = item.isDone ? scheme.onSurfaceVariant : scheme.onSurface;

    return Dismissible(
      key: ValueKey('dismiss-${item.task.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => widget.onDelete(),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(
          Icons.delete_outline_rounded,
          color: scheme.onError,
          semanticLabel: l10n.delete,
        ),
      ),
      child: AnimatedScale(
        scale: _isPressed ? 0.975 : 1,
        duration: AppMotion.quick,
        curve: Curves.easeOut,
        child: Material(
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            checked: item.isDone,
            button: true,
            child: InkWell(
              onTap: _toggle,
              onHighlightChanged: (isPressed) =>
                  setState(() => _isPressed = isPressed),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.sm + AppSpacing.xs,
                    AppSpacing.sm + 2,
                    AppSpacing.md,
                    AppSpacing.sm + 2,
                  ),
                  child: Row(
                    children: [
                      TaskIconBadge(
                        icon: item.task.icon,
                        kind: item.task.kind,
                        size: 44,
                        isDimmed: item.isDone,
                      ),
                      const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedDefaultTextStyle(
                              duration: AppMotion.standard,
                              // The line is always there and only changes
                              // colour, so it can fade instead of snapping.
                              style: theme.textTheme.bodyLarge!.copyWith(
                                height: 1.3,
                                color: titleColor,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: item.isDone
                                    ? titleColor
                                    : titleColor.withValues(alpha: 0),
                              ),
                              child: Text(item.task.title),
                            ),
                            if (details.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                details.join(' · '),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: item.streak > 0
                                      ? scheme.tertiary
                                      : scheme.onSurfaceVariant,
                                  fontWeight: item.streak > 0
                                      ? FontWeight.w600
                                      : null,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.editItem,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          color: scheme.onSurfaceVariant,
                        ),
                        onPressed: widget.onEdit,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      _CheckMark(isDone: item.isDone),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A ring that fills with a little overshoot while the tick draws itself.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.isDone});

  final bool isDone;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isDone ? 1 : 0),
      duration: isDone
          ? const Duration(milliseconds: 360)
          : const Duration(milliseconds: 200),
      builder: (context, progress, _) => CustomPaint(
        size: const Size.square(28),
        painter: _CheckPainter(
          progress: progress,
          ring: scheme.onSurfaceVariant,
          fill: scheme.secondary,
          tick: scheme.onSecondary,
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  _CheckPainter({
    required this.progress,
    required this.ring,
    required this.fill,
    required this.tick,
  });

  final double progress;
  final Color ring;
  final Color fill;
  final Color tick;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width / 2;
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = ring.withValues(alpha: ring.a * (1 - progress)),
    );
    if (progress <= 0) return;

    final grow = AppMotion.spring.transform((progress / 0.65).clamp(0.0, 1.0));
    canvas.drawCircle(center, radius * grow, Paint()..color = fill);

    final drawn = ((progress - 0.3) / 0.7).clamp(0.0, 1.0);
    if (drawn <= 0) return;
    final path = Path()
      ..moveTo(size.width * 0.29, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.66)
      ..lineTo(size.width * 0.72, size.height * 0.37);
    final PathMetric metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * Curves.easeOut.transform(drawn)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = tick,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.progress != progress ||
      old.ring != ring ||
      old.fill != fill ||
      old.tick != tick;
}
