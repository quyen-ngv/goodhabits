import 'package:flutter/material.dart';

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
  'water': (Icons.water_drop_rounded, _sky),
  'book': (Icons.menu_book_rounded, _violet),
  'walk': (Icons.directions_walk_rounded, _green),
  'run': (Icons.directions_run_rounded, _orange),
  'calm': (Icons.self_improvement_rounded, _teal),
  'sleep': (Icons.bedtime_rounded, _indigo),
  'phone': (Icons.phonelink_erase_rounded, _rose),
  'food': (Icons.restaurant_rounded, _amber),
  'paw': (Icons.pets_rounded, _orange),
  'rabbit': (Icons.cruelty_free_rounded, _pink),
  'bird': (Icons.flutter_dash_rounded, _sky),
  'bee': (Icons.emoji_nature_rounded, _amber),
  'leaf': (Icons.eco_rounded, _green),
  'sun': (Icons.wb_sunny_rounded, _amber),
  'heart': (Icons.favorite_rounded, _rose),
  'star': (Icons.star_rounded, _amber),
  'study': (Icons.school_rounded, _indigo),
  'write': (Icons.edit_note_rounded, _violet),
  'work': (Icons.work_rounded, _teal),
  'code': (Icons.code_rounded, _sky),
  'music': (Icons.music_note_rounded, _pink),
  'art': (Icons.brush_rounded, _violet),
  'bike': (Icons.pedal_bike_rounded, _green),
  'gym': (Icons.fitness_center_rounded, _orange),
  'clean': (Icons.cleaning_services_rounded, _teal),
  'shop': (Icons.shopping_bag_rounded, _pink),
  'call': (Icons.call_rounded, _green),
  'pill': (Icons.medication_rounded, _rose),
};

/// The picture for [icon], or the default of [kind] when it has none.
(IconData, Color) taskIconFor(String? icon, TaskKind kind) =>
    taskIcons[icon] ??
    switch (kind) {
      // The to-do of a bill; not one to pick.
      _ when icon == 'money' => (Icons.payments_rounded, _amber),
      TaskKind.habit => (Icons.autorenew_rounded, _green),
      TaskKind.todo => (Icons.task_alt_rounded, _sky),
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
