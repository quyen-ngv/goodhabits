import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/fx.dart';
import '../../../core/widgets/app_toast.dart';

import '../../../../data/repositories/journey_repository.dart';
import '../../../../domain/models/journey.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../domain/models/pet.dart';
import '../../../../domain/models/plant.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/scene_glass.dart';
import '../../../core/widgets/scene_things.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/companion_badge.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/home_art.dart';
import '../../plan/view_models/plan_view_model.dart';
import '../view_models/pet_view_model.dart';
import 'garden_section.dart';
import 'journey_card.dart';
import 'reward_celebration.dart';
import 'pet_texts.dart';

/// What the page under the scene shows. One thing at a time: what goes on
/// with the companion today, what has grown, or what it wears.
enum _RoomTab { today, garden, closet }

/// The companion's room: stroke it, feed it, and under it three short
/// pages: today, the garden, and the wardrobe with the missions that fill
/// it. Nothing here runs on a clock: it is a place the user comes to when
/// they feel like it.
class PetScreen extends StatefulWidget {
  const PetScreen({
    super.key,
    required this.viewModel,
    required this.companionName,
    required this.onChooseApps,
    this.journeys,
    this.opensAtGarden = false,
  });

  /// Whether the garden is what the user came for.
  final bool opensAtGarden;

  /// The companion's trips; the room shows them when given.
  final JourneyRepository? journeys;

  final PetViewModel viewModel;
  final String companionName;

  /// Opens the screen where the apps to pause are chosen.
  final VoidCallback onChooseApps;

  @override
  State<PetScreen> createState() => _PetScreenState();
}

class _PetScreenState extends State<PetScreen> {
  /// Missions that were new when the screen opened keep their badge until
  /// it closes, although they count as seen from then on.
  Set<String> _newOnOpen = const {};

  /// Whether the scene has gone under the bar on top, which then needs a
  /// ground of its own to stay readable.
  final _isScenePassed = ValueNotifier(false);

  late _RoomTab _tab = widget.opensAtGarden ? _RoomTab.garden : _RoomTab.today;

  final _scroll = ScrollController();
  final _garden = GlobalKey();

  PetViewModel get viewModel => widget.viewModel;

  @override
  void dispose() {
    _isScenePassed.dispose();
    _scroll.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification scroll) {
    // The strips inside scroll too, sideways.
    if (scroll.metrics.axis == Axis.vertical) {
      final media = MediaQuery.of(context);
      _isScenePassed.value =
          scroll.metrics.pixels > leadSceneHeight(media) - kToolbarHeight;
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    if (widget.opensAtGarden) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _showGarden());
    }
    _open();
  }

  /// Goes down page by page until the garden is built, for the list builds
  /// only what is near, then brings it under the bar.
  void _showGarden() {
    if (!mounted || !_scroll.hasClients) return;
    final position = _scroll.position;
    if (_garden.currentContext case final garden?) {
      final inset = Scaffold.of(garden).appBarMaxHeight ?? 0;
      Scrollable.ensureVisible(garden);
      if (!WideLayout.isTwoPane(context)) {
        _scroll.jumpTo(math.max(0, position.pixels - inset));
      }
      return;
    }
    if (position.pixels >= position.maxScrollExtent) return;
    _scroll.jumpTo(
      math.min(
        position.pixels + position.viewportDimension,
        position.maxScrollExtent,
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _showGarden());
  }

  Future<void> _open() async {
    await viewModel.load();
    if (!mounted) return;
    setState(() {
      _newOnOpen = viewModel.pet.finished.difference(viewModel.pet.seen);
    });
    // What is new is celebrated, then counts as seen.
    await celebrateRewards(
      context,
      viewModel: viewModel,
      companionName: widget.companionName,
    );
    await viewModel.markSeen();
  }

  void _showLocked(Mission mission) {
    final l10n = AppLocalizations.of(context);
    AppToast.of(context).show(
      l10n.petLockedBy(missionTitle(l10n, mission)),
      icon: Icons.lock_rounded,
    );
  }

  void _feed() {
    if (viewModel.pet.treats == 0) {
      AppToast.of(context).show(AppLocalizations.of(context).petNoTreats);
      return;
    }
    Fx.pop();
    viewModel.feed();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isPlanLocked = context.watch<PlanViewModel?>()?.isLocked ?? false;
    final isTwoPane = WideLayout.isTwoPane(context);
    return Scaffold(
      extendBodyBehindAppBar: !isTwoPane,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: ValueListenableBuilder(
          valueListenable: _isScenePassed,
          builder: (context, isPassed, _) => _RoomBar(
            title: widget.companionName,
            isOverScene: !isPassed && !isTwoPane,
          ),
        ),
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: ListenableBuilder(
          listenable: Listenable.merge([viewModel, widget.journeys]),
          builder: (context, _) {
            final pet = viewModel.pet;
            final journey = widget.journeys?.journey ?? const Journey();
            final isAway =
                journey.statusAt(DateTime.now()) == JourneyStatus.away;
            final isAsleep = isBedtime(DateTime.now());
            // The room is the first thing in the list and scrolls away
            // with it. The companion takes strokes in every direction, so
            // a stroke over it is never taken for scrolling.
            final room = _Room(
              isCard: isTwoPane,
              topInset: MediaQuery.viewPaddingOf(this.context).top,
              pet: pet,
              garden: viewModel.garden,
              stage: journey.stage,
              isAway: isAway,
              isAsleep: isAsleep,
              hint: isAsleep
                  ? l10n.petSleeping(widget.companionName)
                  : viewModel.isResting && !isAway
                  ? l10n.restLine(widget.companionName)
                  : null,
              treatsGiven: viewModel.treatsGiven,
              treatsLabel: l10n.petTreats(pet.treats),
              feedLabel: l10n.petFeed,
              onFeed: _feed,
            );
            final sections = <Widget>[
              _Tabs(
                selected: _tab,
                onSelected: (tab) => setState(() => _tab = tab),
              ),
              ...switch (_tab) {
                _RoomTab.today => [
                  if (viewModel.isResting)
                    Center(
                      child: FilledButton.tonalIcon(
                        onPressed: () => viewModel.setResting(false),
                        icon: const Icon(Icons.wb_sunny_rounded),
                        label: Text(l10n.restEnd),
                      ),
                    ),
                  if (widget.journeys case final journeys?)
                    JourneyCard(
                      repository: journeys,
                      companionName: widget.companionName,
                    ),
                  _SectionTitle(l10n.dayGoalsTitle),
                  _Goals(
                    hint: l10n.dayGoalsHint,
                    goals: [
                      for (final goal in DailyGoal.values)
                        (
                          text: switch (goal) {
                            DailyGoal.items => l10n.weekItems(goal.target),
                            DailyGoal.walkAways => l10n.dayWalk,
                            DailyGoal.bloom => l10n.dayBloom,
                          },
                          progress: pet.todayProgress(goal),
                          target: goal.target,
                          reward: '+${l10n.rewardTreats(DailyGoal.treats)}',
                        ),
                    ],
                  ),
                  _Fold(
                    title: l10n.weekTitle,
                    child: _Goals(
                      hint: l10n.weekHint,
                      goals: [
                        for (final goal in WeeklyGoal.values)
                          (
                            text: switch (goal) {
                              WeeklyGoal.items => l10n.weekItems(goal.target),
                              WeeklyGoal.walkAways => l10n.weekWalks(
                                goal.target,
                              ),
                              WeeklyGoal.blooms => l10n.weekBlooms(goal.target),
                            },
                            progress: pet.weekProgress(goal),
                            target: goal.target,
                            reward: l10n.weekReward(goal.treats),
                          ),
                      ],
                    ),
                  ),
                ],
                _RoomTab.garden => [
                  Padding(
                    key: _garden,
                    padding: _sectionPadding,
                    child: GardenSection(
                      garden: viewModel.garden,
                      companionName: widget.companionName,
                    ),
                  ),
                  Padding(
                    padding: _sectionPadding,
                    child: CollectionSection(
                      found: viewModel.garden.collection,
                    ),
                  ),
                ],
                _RoomTab.closet => [
                  _SectionTitle(l10n.petSectionCharacter),
                  _Strip(
                    children: [
                      for (final kind in CompanionKind.values)
                        _Choice(
                          label: kindName(l10n, kind),
                          isSelected: pet.look.kind == kind,
                          onTap: () => viewModel.choose(kind),
                          child: CompanionBadge(look: PetLook(kind: kind)),
                        ),
                    ],
                  ),
                  _SectionTitle(l10n.petSectionOutfit),
                  _Strip(
                    children: [
                      _Choice(
                        label: l10n.petNone,
                        isSelected: pet.look.accessory == null,
                        onTap: () => viewModel.wear(null),
                        child: _MiniCompanion(
                          look: PetLook(kind: pet.look.kind),
                        ),
                      ),
                      for (final accessory in Accessory.values)
                        _Choice(
                          label: accessoryName(l10n, accessory),
                          isSelected: pet.look.accessory == accessory,
                          isLocked: !pet.owns(accessory),
                          onTap: pet.owns(accessory)
                              ? () => viewModel.wear(accessory)
                              : () => _showLocked(
                                  pet.missionFor(accessory: accessory),
                                ),
                          child: _MiniCompanion(
                            look: PetLook(
                              kind: pet.look.kind,
                              accessory: accessory,
                            ),
                          ),
                        ),
                    ],
                  ),
                  _SectionTitle(l10n.petSectionHome),
                  _Strip(
                    children: [
                      _Choice(
                        label: l10n.petNone,
                        isSelected: pet.home == null,
                        onTap: () => viewModel.moveInto(null),
                        child: Icon(
                          Icons.landscape_rounded,
                          size: 36,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      for (final home in HomeKind.values)
                        _Choice(
                          label: homeName(l10n, home),
                          isSelected: pet.home == home,
                          isLocked: !pet.ownsHome(home),
                          onTap: pet.ownsHome(home)
                              ? () => viewModel.moveInto(home)
                              : () => _showLocked(pet.missionFor(home: home)),
                          child: HomeSprite(kind: home, size: 52),
                        ),
                    ],
                  ),
                  _Fold(
                    title: l10n.petSectionMissions,
                    detail:
                        '${missions.where(pet.isDone).length}/${missions.length}',
                    child: Column(
                      children: [
                        for (final mission in missions)
                          _MissionTile(
                            mission: mission,
                            pet: pet,
                            isNew: _newOnOpen.contains(mission.id),
                            onChooseApps: widget.onChooseApps,
                          ),
                      ],
                    ),
                  ),
                  _Fold(
                    title: l10n.petSectionRoom,
                    child: Column(
                      children: [
                        _RoomSwitch(
                          title: l10n.restTitle,
                          text: l10n.restBody(widget.companionName),
                          value: viewModel.isResting,
                          onChanged: viewModel.setResting,
                        ),
                        _RoomSwitch(
                          title: l10n.seasonTitle,
                          text: isPlanLocked
                              ? l10n.seasonLocked
                              : l10n.seasonBody,
                          value: viewModel.showsSeasons && !isPlanLocked,
                          onChanged: isPlanLocked
                              ? null
                              : viewModel.setShowsSeasons,
                        ),
                      ],
                    ),
                  ),
                ],
              },
            ];
            final bottom =
                AppSpacing.lg + MediaQuery.viewPaddingOf(this.context).bottom;
            if (isTwoPane) {
              return TwoPane(
                start: Padding(
                  padding: sceneCardMargin.copyWith(bottom: bottom),
                  child: room,
                ),
                end: ListView(
                  controller: _scroll,
                  padding: EdgeInsets.only(bottom: bottom),
                  children: sections,
                ),
              );
            }
            final sides = WideLayout.page(context, EdgeInsets.zero);
            return ListView(
              controller: _scroll,
              padding: EdgeInsets.only(bottom: bottom),
              children: [
                room,
                const SizedBox(height: AppSpacing.sm),
                for (final section in sections)
                  Padding(padding: sides, child: section),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The bar on top: clear over the scene, solid once the scene is gone.
class _RoomBar extends StatelessWidget {
  const _RoomBar({required this.title, required this.isOverScene});

  final String title;
  final bool isOverScene;

  @override
  Widget build(BuildContext context) {
    if (!isOverScene) {
      return AppBar(title: Text(title), flexibleSpace: const PaintedStrip());
    }
    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      iconTheme: const IconThemeData(
        color: Colors.white,
        shadows: onSceneShadows,
      ),
      systemOverlayStyle: statusBarStyle(context, isOverScene: true),
      title: Text(title, style: const TextStyle(shadows: onSceneShadows)),
    );
  }
}

/// The scene with the companion in it, its home and garden around it, and
/// the treats. It
/// fills the width and goes up behind the status bar.
class _Room extends StatelessWidget {
  const _Room({
    required this.isCard,
    required this.topInset,
    required this.pet,
    required this.garden,
    required this.stage,
    required this.isAway,
    required this.isAsleep,
    required this.hint,
    required this.treatsGiven,
    required this.treatsLabel,
    required this.feedLabel,
    required this.onFeed,
  });

  final Pet pet;
  final Garden garden;

  /// Asleep, it is not fed; it still likes a gentle stroke.
  /// How grown it is: a young one is smaller.
  final GrowthStage stage;

  /// Out on a trip: the room is empty until it is back.
  final bool isAway;
  final bool isAsleep;

  /// What it is doing when it cannot play; null while it can.
  final String? hint;
  final int treatsGiven;
  final String treatsLabel;
  final String feedLabel;
  final VoidCallback onFeed;

  /// Whether it fills a column of its own instead of leading the page.
  final bool isCard;

  /// The height of the status bar. Given from outside the scaffold, whose
  /// body no longer knows it.
  final double topInset;

  /// How far above the lower edge the companion stands.
  static const _foot = 20.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final phase = DayPhase.at(DateTime.now());
    final media = MediaQuery.of(context);
    final size = isCard
        ? (media.size.height * 0.28).clamp(110.0, 240.0)
        // Up to the middle of the bar, where nothing else stands.
        : leadSceneHeight(media) - kToolbarHeight / 2 - _foot;
    return DayScene(
      phase: phase,
      borderRadius: sceneCorners(isCard: isCard),
      world: SceneWorld(
        garden: garden,
        home: pet.home,
        homes: pet.homes,
        plan: WorldPlan.room,
      ),
      child: SizedBox(
        height: isCard ? double.infinity : topInset + leadSceneHeight(media),
        child: Stack(
          children: [
            SceneShade(phase: phase, height: isCard ? 72 : topInset + 88),
            if (!isAway)
              Align(
                alignment: const Alignment(0.25, 1),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: _foot),
                  child: CompanionCharacter(
                    mood: isAsleep ? CompanionMood.sleepy : CompanionMood.happy,
                    size: size * (0.79 + 0.07 * stage.index),
                    look: pet.look,
                    growth: 0.35,
                    treats: treatsGiven,
                    isInteractive: true,
                    isPettable: true,
                    colors: sceneCompanionColors(phase),
                  ),
                ),
              ),
            if (treatsGiven > 0)
              Align(
                alignment: const Alignment(0.25, 1),
                child: _TreatDrop(key: ValueKey(treatsGiven), fall: size * 0.9),
              ),
            if (hint case final hint?)
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    isCard ? AppSpacing.md : topInset + kToolbarHeight,
                    AppSpacing.md,
                    0,
                  ),
                  child: Text(
                    hint,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      shadows: onSceneShadows,
                    ),
                  ),
                ),
              ),
            if (!isAsleep)
              PositionedDirectional(
                end: AppSpacing.sm + AppSpacing.xs,
                bottom: AppSpacing.sm + AppSpacing.xs,
                child: Semantics(
                  button: true,
                  label: '$feedLabel. $treatsLabel',
                  child: SceneGlass(
                    child: InkWell(
                      onTap: onFeed,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm + 2,
                        ),
                        child: ExcludeSemantics(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const ThingImage('icon_cookie', size: 28),
                              const SizedBox(width: AppSpacing.sm),
                              Text(
                                '${pet.treats}',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: onSceneInk,
                                  fontWeight: FontWeight.w900,
                                  shadows: onSceneShadows,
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
          ],
        ),
      ),
    );
  }
}

/// A treat falling to the companion, then gone.
class _TreatDrop extends StatelessWidget {
  const _TreatDrop({super.key, required this.fall});

  final double fall;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeIn,
      builder: (context, value, child) => Padding(
        padding: EdgeInsets.only(
          bottom: _Room._foot + fall * (1.25 - value * 0.9),
        ),
        child: Opacity(
          opacity: value < 0.85 ? 1 : (1 - value) / 0.15,
          child: child,
        ),
      ),
      child: const ThingImage('icon_cookie', size: 30),
    ),
  );
}

const _sectionPadding = EdgeInsets.fromLTRB(
  AppSpacing.md,
  AppSpacing.sm,
  AppSpacing.md,
  AppSpacing.sm,
);

/// The three pages of the room, side by side as one pill.
class _Tabs extends StatelessWidget {
  const _Tabs({required this.selected, required this.onSelected});

  final _RoomTab selected;
  final ValueChanged<_RoomTab> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Material(
        color: scheme.surfaceContainerHigh,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xs),
          child: Row(
            children: [
              for (final tab in _RoomTab.values)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: tab == selected,
                    child: Material(
                      key: ValueKey('room-${tab.name}'),
                      color: tab == selected
                          ? scheme.surfaceContainerLow
                          : Colors.transparent,
                      shape: const StadiumBorder(),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () {
                          Fx.tap();
                          onSelected(tab);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: AppSpacing.sm + 2,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              switch (tab) {
                                _RoomTab.today => l10n.sectionToday,
                                _RoomTab.garden => l10n.petTabGarden,
                                _RoomTab.closet => l10n.petTabCloset,
                              },
                              maxLines: 1,
                              style: theme.textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: tab == selected
                                    ? scheme.onSurface
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A section that stays closed until it is asked for, so the page shows
/// only what matters now.
class _Fold extends StatelessWidget {
  const _Fold({required this.title, this.detail, required this.child});

  final String title;
  final String? detail;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Theme(
      data: theme.copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.sm),
        title: Row(
          children: [
            Flexible(
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (detail case final detail?) ...[
              const SizedBox(width: AppSpacing.sm),
              Text(
                detail,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
        children: [child],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.lg,
      AppSpacing.sm,
    ),
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

/// A row of choices that scrolls sideways.
class _Strip extends StatelessWidget {
  const _Strip({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    // 112 at normal text size; the rest is room for the name under the
    // picture as the type grows.
    height: 96 + MediaQuery.textScalerOf(context).scale(16),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
      itemBuilder: (_, index) => children[index],
    ),
  );
}

/// One thing to pick: a picture over its name, ringed when chosen, dimmed
/// under a lock when not earned yet.
class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.isSelected,
    required this.onTap,
    required this.child,
    this.isLocked = false,
  });

  final String label;
  final bool isSelected;
  final bool isLocked;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      enabled: !isLocked,
      label: label,
      child: Material(
        color: isSelected
            ? scheme.primary.withValues(alpha: 0.12)
            : scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: isSelected ? scheme.primary : scheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Fx.tap();
            onTap();
          },
          child: SizedBox(
            // Wider with large type, so the name is not cut to a letter
            // or two.
            width:
                92 *
                (MediaQuery.textScalerOf(context).scale(12) / 12).clamp(
                  1.0,
                  1.5,
                ),
            child: ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: 64,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Opacity(opacity: isLocked ? 0.35 : 1, child: child),
                          if (isLocked)
                            Icon(
                              Icons.lock_rounded,
                              size: 22,
                              color: scheme.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniCompanion extends StatelessWidget {
  const _MiniCompanion({required this.look});

  final PetLook look;

  @override
  Widget build(BuildContext context) => CompanionCharacter(
    mood: CompanionMood.happy,
    size: 62,
    look: look,
    growth: 0.2,
  );
}

class _MissionTile extends StatelessWidget {
  const _MissionTile({
    required this.mission,
    required this.pet,
    required this.isNew,
    required this.onChooseApps,
  });

  final Mission mission;
  final Pet pet;
  final bool isNew;
  final VoidCallback onChooseApps;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDone = pet.isDone(mission);
    final progress = pet.progressOf(mission);
    final needsBlocker =
        mission.metric == MissionMetric.quietDays &&
        !pet.stats.countsQuietDays &&
        !isDone;
    final icon = switch (mission.metric) {
      MissionMetric.walkAways => Icons.directions_walk_rounded,
      MissionMetric.quietDays => Icons.phonelink_erase_rounded,
      MissionMetric.blooms => Icons.local_florist_rounded,
      MissionMetric.itemsDone => Icons.task_alt_rounded,
      MissionMetric.streak => Icons.local_fire_department_rounded,
      MissionMetric.wakeUps => Icons.alarm_on_rounded,
    };
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Material(
        color: scheme.surfaceContainer,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.card),
          side: BorderSide(
            color: isDone
                ? AppColors.meadow.withValues(alpha: 0.5)
                : scheme.outlineVariant,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: needsBlocker ? onChooseApps : null,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDone
                        ? AppColors.meadow
                        : scheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    isDone ? Icons.check_rounded : icon,
                    color: isDone ? Colors.white : scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        missionTitle(l10n, mission),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (needsBlocker)
                        Text(
                          l10n.missionNeedsBlocker,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        )
                      else
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: progress / mission.target,
                                  minHeight: 8,
                                  backgroundColor: scheme.outlineVariant,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              '$progress/${mission.target}',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
                _RewardBadge(
                  text: isNew
                      ? '${l10n.petRewardNew}: '
                            '${rewardName(l10n, mission.reward)}'
                      : rewardName(l10n, mission.reward),
                  isEarned: isDone,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RewardBadge extends StatelessWidget {
  const _RewardBadge({required this.text, required this.isEarned});

  final String text;
  final bool isEarned;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 104),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isEarned ? AppGradients.reward : null,
          color: isEarned ? null : scheme.outlineVariant,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: isEarned ? const Color(0xFF7C2D12) : scheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

/// One choice about the room; off and still when [onChanged] is null.
class _RoomSwitch extends StatelessWidget {
  const _RoomSwitch({
    required this.title,
    required this.text,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String text;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      0,
      AppSpacing.md,
      AppSpacing.sm,
    ),
    child: Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        title: Text(title),
        subtitle: Text(text),
        value: value,
        onChanged: onChanged,
      ),
    ),
  );
}

/// The goals of a day or a week: how far each is and the treats it gives.
class _Goals extends StatelessWidget {
  const _Goals({required this.goals, required this.hint});

  final List<({String text, int progress, int target, String reward})> goals;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Material(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final goal in goals) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(goal.text, style: theme.textTheme.bodyMedium),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    if (goal.progress >= goal.target)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: AppColors.meadow,
                      )
                    else
                      Text(
                        '${goal.progress}/${goal.target}',
                        style: theme.textTheme.labelMedium,
                      ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      goal.reward,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    minHeight: 6,
                    backgroundColor: scheme.outlineVariant,
                    value: goal.progress / goal.target,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm + 2),
              ],
              Text(
                hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
