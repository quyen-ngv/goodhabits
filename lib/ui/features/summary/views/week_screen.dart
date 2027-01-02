import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/pet.dart';
import '../../../../domain/models/plant.dart';
import '../../../../domain/models/week_report.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_art.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../view_models/week_view_model.dart';
import 'week_card.dart';
import 'week_card_sheet.dart';
import 'week_texts.dart';

/// The last finished week, told by the companion.
class WeekScreen extends StatelessWidget {
  const WeekScreen({
    super.key,
    required this.viewModel,
    required this.companionName,
  });

  final WeekViewModel viewModel;
  final String companionName;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.weekReportTitle),
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final report = viewModel.report;
          if (report == null) {
            return CenteredMessage(
              title: l10n.loadError,
              action: TextButton(
                onPressed: viewModel.load,
                child: Text(l10n.retry),
              ),
            );
          }
          return _Story(
            report: report,
            companionName: companionName,
            viewModel: viewModel,
          );
        },
      ),
    );
  }
}

class _Story extends StatelessWidget {
  const _Story({
    required this.report,
    required this.companionName,
    required this.viewModel,
  });

  final WeekReport report;
  final String companionName;
  final WeekViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final dates = MaterialLocalizations.of(context);
    final lines = weekStory(l10n, report);
    final bloomDays = report.week.bloomDays;
    final flower = bloomDays.isEmpty ? null : flowerFor(bloomDays.last);
    final numbers = report.cardNumbers;
    // Read here: what is above in the tree can only be watched in a build.
    final scene = sceneOf(context);
    final look = PetLookScope.maybeOf(context) ?? const PetLook();

    return SafeArea(
      top: false,
      child: ListView(
        padding: WideLayout.page(context, const EdgeInsets.all(AppSpacing.lg)),
        children: [
          Semantics(
            image: true,
            label: l10n.weekReportPicture(companionName),
            child: _Scene(
              phase: DayPhase.at(DateTime.now()),
              scene: scene,
              flower: flower,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '${dates.formatShortMonthDay(report.start)} – '
            '${dates.formatShortMonthDay(report.end)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final (index, line) in lines.indexed) ...[
            if (index > 0) const SizedBox(height: AppSpacing.md),
            Text(
              line,
              style: index == 0
                  ? theme.textTheme.titleLarge
                  : theme.textTheme.bodyLarge,
            ),
          ],
          if (numbers.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              key: const ValueKey('week-open-card'),
              onPressed: () => showWeekCardSheet(
                context,
                save: viewModel.saveCard,
                content: WeekCardContent(
                  title: l10n.weekCardTitle(companionName),
                  stats: [
                    for (final (kind, amount) in numbers)
                      weekCardStat(l10n, kind, amount),
                  ],
                  appName: l10n.appTitle,
                  look: look,
                  flower: flower ?? FlowerKind.daisy,
                  scene: scene,
                ),
              ),
              icon: const Icon(LucideIcons.image),
              label: Text(l10n.weekCardOpen),
            ),
          ],
        ],
      ),
    );
  }
}

/// The companion on its land, beside the last flower of the week.
class _Scene extends StatelessWidget {
  const _Scene({required this.phase, required this.scene, this.flower});

  final DayPhase phase;
  final SceneKind scene;

  /// Null when no plant flowered.
  final FlowerKind? flower;

  static const _height = 240.0;
  static const _size = 150.0;

  @override
  Widget build(BuildContext context) {
    final colors = sceneCompanionColors(phase);
    return DayScene(
      phase: phase,
      kind: scene,
      child: SizedBox(
        height: _height,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            if (flower case final flower?)
              Positioned.fill(
                child: CustomPaint(painter: _FlowerPainter(flower, colors)),
              ),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: CompanionCharacter(
                mood: CompanionMood.happy,
                size: _size,
                isInteractive: true,
                colors: colors,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FlowerPainter extends CustomPainter {
  _FlowerPainter(this.kind, this.colors);

  final FlowerKind kind;
  final CompanionColors colors;

  @override
  void paint(Canvas canvas, Size size) => paintPlant(
    canvas,
    Offset(size.width / 2 + 96, size.height - AppSpacing.lg),
    170,
    growth: 1,
    bloom: 1,
    kind: kind,
    plant: colors.plant,
    flower: colors.flower,
    flowerHeart: const Color(0xFFFFF4DC),
  );

  @override
  bool shouldRepaint(_FlowerPainter old) =>
      old.kind != kind || old.colors != colors;
}
