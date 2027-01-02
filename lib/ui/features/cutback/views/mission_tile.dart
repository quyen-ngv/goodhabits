import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../pet/view_models/pet_view_model.dart';
import 'cutback_text.dart';

/// Today's one mission in a low row. Takes no room before it is known.
class MissionTile extends StatelessWidget {
  const MissionTile({
    super.key,
    required this.onOpen,
    this.padding = EdgeInsets.zero,
  });

  final VoidCallback onOpen;

  /// Room around the row, when there is one.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final pets = context.watch<PetViewModel?>();
    if (pets == null || !pets.isLoaded) return const SizedBox.shrink();
    final mission = pets.pet.mission;
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: padding,
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          key: const ValueKey('mission-tile'),
          dense: true,
          leading: Icon(
            mission.isDone
                ? LucideIcons.circle_check_big
                : mission is WithinMission
                ? LucideIcons.trending_down
                : LucideIcons.flag,
            size: 20,
            color: AppColors.meadow,
          ),
          title: Text(
            '${l10n.missionToday}: ${missionText(l10n, mission)}',
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Text(
            missionStanding(l10n, mission),
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          trailing: const Icon(LucideIcons.chevron_right),
          onTap: onOpen,
        ),
      ),
    );
  }
}
