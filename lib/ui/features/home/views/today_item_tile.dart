import 'dart:ui' show PathMetric;

import 'package:flutter/semantics.dart';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/fx.dart';

import '../../../core/widgets/steady_dismissible.dart';
import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/task_icon.dart';

class TodayItemTile extends StatefulWidget {
  const TodayItemTile({
    super.key,
    required this.item,
    this.isLate = false,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  final TodayItem item;

  /// Whether its time has passed and it is not done.
  final bool isLate;
  final VoidCallback onToggle;
  final VoidCallback onEdit;

  /// Asks the user whether the item may go; it stays unless this is true.
  final VoidCallback onDelete;

  @override
  State<TodayItemTile> createState() => _TodayItemTileState();
}

class _TodayItemTileState extends State<TodayItemTile> {
  bool _isPressed = false;

  void _toggle() {
    // Finishing something should be felt; undoing it only acknowledged.
    widget.item.isDone ? Fx.toggle() : Fx.done();
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = widget.item;
    final reminderMinutes = item.task.reminderMinutes;
    final isHabit = item.task.kind == TaskKind.habit;
    final time = reminderMinutes == null
        ? null
        : TimeOfDay(
            hour: reminderMinutes ~/ 60,
            minute: reminderMinutes % 60,
          ).format(context);
    final titleColor = item.isDone ? scheme.onSurfaceVariant : scheme.onSurface;

    return SteadyDismissible(
      key: ValueKey('dismiss-${item.task.id}'),
      // To the left deletes, which asks first; to the right opens the item
      // to change it.
      onSwiped: (direction) => direction == DismissDirection.endToStart
          ? widget.onDelete()
          : widget.onEdit(),
      background: Container(
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.meadow,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(
          LucideIcons.pencil,
          color: Colors.white,
          semanticLabel: l10n.editItem,
        ),
      ),
      secondaryBackground: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        decoration: BoxDecoration(
          color: scheme.error,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Icon(
          LucideIcons.trash,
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
            button: true,
            // What a swipe does, for those who cannot swipe.
            customSemanticsActions: {
              CustomSemanticsAction(label: l10n.editItem): widget.onEdit,
              CustomSemanticsAction(label: l10n.delete): widget.onDelete,
            },
            child: InkWell(
              // Only the ring ticks it off; the rest opens the item, where
              // it can be changed or deleted.
              onTap: () {
                Fx.tap();
                widget.onEdit();
              },
              onHighlightChanged: (isPressed) =>
                  setState(() => _isPressed = isPressed),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.sm + AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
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
                            const SizedBox(height: AppSpacing.xs),
                            Wrap(
                              spacing: AppSpacing.sm,
                              runSpacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                _Tag(
                                  label: isHabit
                                      ? l10n.kindHabit
                                      : l10n.tagTodo,
                                  color: isHabit
                                      ? scheme.tertiary
                                      : scheme.onSurfaceVariant,
                                ),
                                if (time != null)
                                  _Time(
                                    time: time,
                                    isAlarm: item.task.isAlarm,
                                    isLate: widget.isLate,
                                  ),
                                if (item.streak > 0)
                                  Text(
                                    l10n.streakDays(item.streak),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.tertiary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Semantics(
                        container: true,
                        checked: item.isDone,
                        label: item.task.title,
                        onTap: _toggle,
                        excludeSemantics: true,
                        child: InkResponse(
                          key: ValueKey('tick-${item.task.id}'),
                          onTap: _toggle,
                          radius: 26,
                          child: SizedBox.square(
                            dimension: 52,
                            child: Center(
                              child: _CheckMark(isDone: item.isDone),
                            ),
                          ),
                        ),
                      ),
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

/// Says whether an item is a habit or a to-do, now that both share a list.
class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// The time of an item. Once it has passed and the item is not done, it
/// stands out in red and says so.
class _Time extends StatelessWidget {
  const _Time({
    required this.time,
    required this.isAlarm,
    required this.isLate,
  });

  final String time;
  final bool isAlarm;
  final bool isLate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = isLate ? scheme.error : scheme.onSurfaceVariant;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isLate ? color.withValues(alpha: 0.12) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: isLate
            ? const EdgeInsets.symmetric(horizontal: 7, vertical: 1.5)
            : EdgeInsets.zero,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isLate
                  ? LucideIcons.clock_exclamation_point
                  : isAlarm
                  ? LucideIcons.alarm_clock
                  : LucideIcons.clock,
              size: 14,
              color: color,
              semanticLabel: isAlarm ? l10n.alarmChip : null,
            ),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                isLate ? '$time · ${l10n.itemLate}' : time,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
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
      duration: isDone ? const Duration(milliseconds: 360) : AppMotion.brisk,
      builder: (context, progress, _) => CustomPaint(
        size: const Size.square(28),
        painter: _CheckPainter(
          progress: progress,
          ring: scheme.onSurfaceVariant,
          fill: AppColors.meadow,
          tick: Colors.white,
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
