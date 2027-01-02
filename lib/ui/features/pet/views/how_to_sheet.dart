import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/flower_icon.dart';
import '../../../core/widgets/home_art.dart';
import '../../../core/widgets/scene_things.dart';
import '../../cutback/views/cutback_text.dart';
import 'pet_texts.dart';

/// Shows a gift not earned yet and how many missions it takes.
Future<void> showGiftSheet(
  BuildContext context, {
  required Gift gift,
  required Pet pet,
}) {
  final l10n = AppLocalizations.of(context);
  final reward = gift.reward;
  return _show(
    context,
    picture: switch (reward) {
      AccessoryReward() => CompanionCharacter(
        mood: CompanionMood.happy,
        size: 96,
        look: PetLook(kind: pet.look.kind, accessory: reward.accessory),
        growth: 0.2,
      ),
      HomeReward() => HomeSprite(kind: reward.home),
      TreatReward() => const ThingImage('icon_cookie', size: 72),
    },
    title: rewardName(l10n, reward),
    builder: (context) {
      final theme = Theme.of(context);
      return [
        Text(
          l10n.giftAfter(gift.missions),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.md),
        StepBar(
          progress: pet.missionsDone.clamp(0, gift.missions),
          target: gift.missions,
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.missionHow,
          style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
        ),
      ];
    },
  );
}

/// Shows every way to get treats, today's [mission] among them.
Future<void> showTreatsSheet(
  BuildContext context, {
  required DailyMission mission,
}) {
  final l10n = AppLocalizations.of(context);
  return _show(
    context,
    picture: const ThingImage('icon_cookie', size: 72),
    title: l10n.treatsHowTitle,
    builder: (_) => [
      GoodChoices(reward: '+${l10n.rewardTreats(1)}'),
      _WayToTreats(
        icon: LucideIcons.flag,
        text: '${l10n.missionToday}: ${missionText(l10n, mission)}',
        reward: '+${l10n.rewardTreats(DailyMission.treats)}',
      ),
    ],
  );
}

/// Says how a flower that was never grown is met.
Future<void> showUnknownFlowerSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return _show(
    context,
    picture: const FlowerIcon(kind: null, size: 64),
    title: l10n.flowerUnknownTitle,
    builder: (context) => [
      Text(
        '${l10n.flowerUnknownBody}\n\n${l10n.howBlooms}',
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.5),
      ),
    ],
  );
}

Future<void> _show(
  BuildContext context, {
  required Widget picture,
  required String title,
  required List<Widget> Function(BuildContext context) builder,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      AppSpacing.lg,
      0,
      AppSpacing.lg,
      AppSpacing.lg + MediaQuery.viewPaddingOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(child: ExcludeSemantics(child: picture)),
        const SizedBox(height: AppSpacing.sm),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...builder(context),
      ],
    ),
  ),
);

/// The three things that count as a good choice. Each grows the plant of
/// the day a step and gives a treat.
class GoodChoices extends StatelessWidget {
  const GoodChoices({super.key, this.reward});

  /// What each of them gives, when that is the point.
  final String? reward;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        for (final (icon, text) in [
          (LucideIcons.circle_check_big, l10n.goodItem),
          (LucideIcons.footprints, l10n.goodWalk),
          (LucideIcons.leaf, l10n.goodFocus),
        ])
          _WayToTreats(icon: icon, text: text, reward: reward),
      ],
    );
  }
}

class _WayToTreats extends StatelessWidget {
  const _WayToTreats({required this.icon, required this.text, this.reward});

  final IconData icon;
  final String text;
  final String? reward;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
      child: Row(
        children: [
          Icon(icon, size: 22, color: scheme.primary),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          if (reward case final reward?) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              reward,
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// How far something is, as a bar with its numbers.
class StepBar extends StatelessWidget {
  const StepBar({super.key, required this.progress, required this.target});

  final int progress;
  final int target;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress / target,
              minHeight: 8,
              backgroundColor: scheme.outlineVariant,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$progress/$target',
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
