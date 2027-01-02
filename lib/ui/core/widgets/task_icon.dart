import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../domain/models/task.dart';
import '../theme/app_theme.dart';
import 'entrance.dart';

const _green = AppColors.emerald;
const _sky = AppColors.sky;
const _violet = AppColors.violet;
const _pink = Color(0xFFEC4899);
const _orange = Color(0xFFF97316);
const _amber = AppColors.amber;
const _teal = Color(0xFF14B8A6);
const _rose = Color(0xFFF43F5E);
const _indigo = Color(0xFF6366F1);

/// The pictures a task can carry, by the name stored with the task. The
/// order is the order of the picker.
const taskIcons = <String, (IconData, Color)>{
  'water': (LucideIcons.droplet, _sky),
  'book': (LucideIcons.book_open, _violet),
  'walk': (LucideIcons.footprints, _green),
  'run': (LucideIcons.activity, _orange),
  'calm': (LucideIcons.flower, _teal),
  'sleep': (LucideIcons.moon, _indigo),
  'phone': (LucideIcons.smartphone, _rose),
  'food': (LucideIcons.utensils, _amber),
  'paw': (LucideIcons.paw_print, _orange),
  'rabbit': (LucideIcons.rabbit, _pink),
  'bird': (LucideIcons.bird, _sky),
  'bee': (LucideIcons.bug, _amber),
  'leaf': (LucideIcons.leaf, _green),
  'sun': (LucideIcons.sun, _amber),
  'heart': (LucideIcons.heart, _rose),
  'star': (LucideIcons.star, _amber),
  'study': (LucideIcons.graduation_cap, _indigo),
  'write': (LucideIcons.notebook_pen, _violet),
  'work': (LucideIcons.briefcase, _teal),
  'code': (LucideIcons.code, _sky),
  'music': (LucideIcons.eighth_notes, _pink),
  'art': (LucideIcons.brush, _violet),
  'bike': (LucideIcons.person_cycling, _green),
  'gym': (LucideIcons.dumbbell, _orange),
  'clean': (LucideIcons.brush_cleaning, _teal),
  'shop': (LucideIcons.shopping_bag, _pink),
  'call': (LucideIcons.phone, _green),
  'pill': (LucideIcons.pill, _rose),
};

/// The picture for [icon], or the default of [kind] when it has none.
(IconData, Color) taskIconFor(String? icon, TaskKind kind) =>
    taskIcons[icon] ??
    switch (kind) {
      // The to-do of a bill; not one to pick.
      _ when icon == 'money' => (LucideIcons.banknote, _amber),
      TaskKind.habit => (LucideIcons.refresh_cw, _green),
      TaskKind.todo => (LucideIcons.circle_check_big, _sky),
    };

/// A task's picture on a soft tile of its own colour.
class TaskIconBadge extends StatelessWidget {
  const TaskIconBadge({
    super.key,
    required this.icon,
    required this.kind,
    this.size = 40,
    this.isDimmed = false,
    this.isSelected = false,
  });

  final String? icon;
  final TaskKind kind;
  final double size;

  /// Greyed out, for a finished item.
  final bool isDimmed;

  /// Ringed, for the chosen one in a picker.
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (data, tint) = taskIconFor(icon, kind);
    final color = isDimmed ? scheme.onSurfaceVariant : tint;
    return AnimatedContainer(
      duration: AppMotion.brisk,
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDimmed ? 0.10 : 0.16),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: isSelected ? Border.all(color: color, width: 2) : null,
      ),
      child: ExcludeSemantics(
        child: Icon(data, size: size * 0.56, color: color),
      ),
    );
  }
}
