import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../core/fx.dart';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/alarm_mission.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../routing/routes.dart';
import '../../alarm/alarm_trial.dart';
import '../../alarm/views/mission_text.dart';
import '../../../../domain/models/pet.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/companion_badge.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/egg.dart';
import '../../../core/widgets/task_icon.dart';
import '../../blocking/view_models/blocked_apps_view_model.dart';
import '../../blocking/views/apps_picker.dart';
import '../../pet/views/pet_texts.dart';
import '../../plan/view_models/plan_view_model.dart';
import '../../plan/views/plan_tiles.dart';
import '../../plan/views/plan_widgets.dart';
import '../../plan/views/trial_offer_page.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../onboarding_answers.dart';
import 'permission_steps.dart';
import '../../../core/widgets/entrance.dart';

enum _Step {
  welcome,
  focus,
  egg,
  hatch,
  plan,
  alarm,
  apps,
  permission,
  time,
  trial,
  ready,
}

/// The steps nobody has to answer: they have a quiet way past them.
const _optional = {
  _Step.focus,
  _Step.plan,
  _Step.alarm,
  _Step.apps,
  _Step.permission,
  _Step.time,
};

/// First run, one small thing per screen: say what matters, meet the
/// companion that fits, hatch and name it, get a tiny plan, pick the apps to
/// use less, and allow what the companion needs to help.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.settings,
    required this.apps,
    required this.plan,
    required this.onSeePlans,
    required this.onChooseKind,
    required this.onAddHabit,
    required this.onFinished,
    this.onSkipApps,
    this.onAskNotifications,
    this.initialStep = 0,
  });

  final SettingsViewModel settings;
  final BlockedAppsViewModel apps;

  /// The free trial and the prices, for the page that explains them.
  final PlanViewModel plan;

  /// Shows the plans without leaving the walk-through.
  final VoidCallback onSeePlans;

  /// The companion that hatched.
  final Future<void> Function(CompanionKind kind) onChooseKind;

  /// Adds one daily habit with the picture named [icon].
  final Future<void> Function(String title, String icon) onAddHabit;
  final VoidCallback onFinished;

  /// Empties the list of apps without writing it down as apps taken off,
  /// which would count against the user when they are chosen later.
  final Future<void> Function()? onSkipApps;

  /// Asks the system for notifications, and says whether they are allowed.
  final Future<bool> Function()? onAskNotifications;

  /// Where to open, for previews.
  final int initialStep;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();

  /// The name the user typed; null while the suggested one stands.
  String? _typedName;
  int _index = 0;
  bool _goesBack = false;
  bool _isBusy = false;

  /// The companion the user chose by hand or hatched; null while the
  /// suggestion stands.
  CompanionKind? _pickedKind;
  CompanionKind get _kind => _pickedKind ?? suggestCompanion(_areas);
  bool _hasHatched = false;

  /// In the order they were picked; the first one decides the suggestion.
  final _areas = <OnboardingArea>{};

  /// How an alarm is turned off, once the user picked a way here.
  AlarmMission? _mission;

  /// Hours a day on the phone, as the user said. Kept in the draft only.
  int? _hours;

  /// The user went past the plan, so none of its habits are added.
  bool _skipsPlan = false;

  /// Habits of the plan the user switched off.
  final _dropped = <String>{};

  /// Habits of the plan already put on the list, by their picture. They
  /// are added once, at the very end, so going back and forth or leaving
  /// halfway never adds one twice.
  final _added = <String>{};

  @override
  void initState() {
    super.initState();
    Fx.isLively = true;
    _restore();
    _fillName();
    _suggestApps();
  }

  /// Picks up where the walk-through was left: the answers given and the
  /// page that was open.
  void _restore() {
    _index = widget.initialStep;
    final saved = widget.settings.onboardingDraft;
    if (saved == null) return;
    try {
      final draft = jsonDecode(saved) as Map<String, Object?>;
      final kind = CompanionKind.values.asNameMap()[draft['kind']];
      _hasHatched = draft['hatched'] == true;
      // Drafts of older versions do not say whether the egg was chosen.
      final isPicked =
          draft['picked'] as bool? ??
          (_hasHatched || kind != CompanionKind.pebble);
      if (isPicked) _pickedKind = kind;
      final areas = OnboardingArea.values.asNameMap();
      _areas.addAll([
        for (final name in draft['areas'] as List? ?? const []) ?areas[name],
      ]);
      _dropped.addAll((draft['dropped'] as List? ?? const []).cast<String>());
      _added.addAll((draft['added'] as List? ?? const []).cast<String>());
      _mission = AlarmMission.values.asNameMap()[draft['mission']];
      _hours = draft['hours'] as int?;
      _skipsPlan = draft['skipsPlan'] == true;
      final stepName = draft['step'];
      if (draft.containsKey('name')) {
        _typedName = draft['name'] as String?;
      } else if (!const {
        'welcome',
        'egg',
        'hatch',
        'name',
      }.contains(stepName)) {
        // An older version, past its page for the name: it has one already.
        _typedName = widget.settings.companionName;
      }
      if (widget.initialStep == 0) {
        final step = switch (stepName) {
          // Pages of older versions, and where what they asked is now. The
          // tour came right before the question of what matters.
          'tour' => _Step.focus,
          'name' => _Step.hatch,
          _ => _Step.values.asNameMap()[stepName],
        };
        final at = step == null ? -1 : _steps.indexOf(step);
        if (at > 0) _index = at;
      }
    } on Object catch (error) {
      debugPrint('Onboarding draft unreadable: $error');
    }
  }

  /// Once it is finished there is nothing left to come back to.
  bool _isFinished = false;

  Future<void> _saveDraft() async {
    if (_isFinished) return;
    await widget.settings.saveOnboardingDraft(
      jsonEncode({
        'step': _step.name,
        'kind': _kind.name,
        'picked': _pickedKind != null,
        'name': _typedName,
        'hatched': _hasHatched,
        'areas': [for (final area in _areas) area.name],
        'dropped': _dropped.toList(),
        'added': _added.toList(),
        'skipsPlan': _skipsPlan,
        'mission': _mission?.name,
        'hours': _hours,
      }),
    );
  }

  /// Every change here is an answer or a page turned, so each one is kept.
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    unawaited(_saveDraft());
    _suggestApps();
  }

  /// On the page of apps, social media is already chosen the first time.
  void _suggestApps() {
    if (_step == _Step.apps) unawaited(widget.apps.suggestSocial());
  }

  /// Puts the suggested name in the field until the user typed one.
  void _fillName() => _name.text = _typedName ?? suggestedName(_kind);

  List<_Step> get _steps => [
    _Step.welcome,
    _Step.focus,
    _Step.egg,
    _Step.hatch,
    _Step.plan,
    // Whoever wants to get up better is asked how an alarm is turned
    // off; the others are asked when they first switch one on.
    if (_areas.contains(OnboardingArea.sleep)) _Step.alarm,
    _Step.apps,
    if (_asksNotifications || _asksBlocker) _Step.permission,
    _Step.time,
    _Step.trial,
    _Step.ready,
  ];

  bool get _asksNotifications => widget.onAskNotifications != null;

  /// Without blocking support there is no permission to ask for, and the
  /// system's picker asks for it itself.
  bool get _asksBlocker =>
      widget.apps.isSupported && !widget.apps.usesSystemShield;

  _Step get _step => _steps[_index.clamp(0, _steps.length - 1)];

  String get _companionName {
    final typed = _name.text.trim();
    return typed.isEmpty ? suggestedName(_kind) : typed;
  }

  AlarmMission get _alarmMission => _mission ?? widget.settings.alarmMission;

  /// The plan: one habit anyone can do, then one for each thing that
  /// matters to the user, or two gentle ones when nothing was picked.
  List<(String, String)> _plan(AppLocalizations l10n) => [
    ('water', l10n.obHabitWater),
    for (final area
        in _areas.isEmpty
            ? const [OnboardingArea.move, OnboardingArea.learn]
            : OnboardingArea.values)
      if (_areas.isEmpty || _areas.contains(area))
        switch (area) {
          OnboardingArea.sleep => ('sleep', l10n.obHabitSleep),
          OnboardingArea.move => ('walk', l10n.obHabitMove),
          OnboardingArea.learn => ('book', l10n.obHabitLearn),
          OnboardingArea.focus => ('work', l10n.obHabitFocus),
          OnboardingArea.people => ('call', l10n.obHabitPeople),
          OnboardingArea.rest => ('calm', l10n.obHabitRest),
        },
  ];

  @override
  void dispose() {
    Fx.isLively = false;
    _name.dispose();
    super.dispose();
  }

  void _back() {
    if (_index == 0 || _isBusy) return;
    Fx.back();
    _turn(-1);
  }

  void _turn(int pages) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _goesBack = pages < 0;
      _index += pages;
      _fillName();
    });
  }

  /// Goes on without the answer to this page.
  Future<void> _skip() async {
    if (_isBusy) return;
    Fx.next();
    switch (_step) {
      case _Step.focus:
        _areas.clear();
        _dropped.clear();
      case _Step.plan:
        _skipsPlan = true;
      case _Step.alarm:
        _mission = null;
      case _Step.apps:
        widget.apps.dropSuggestion();
        // Social media was ticked for the user, who did not want that.
        if (widget.onSkipApps != null && widget.apps.chosen.isNotEmpty) {
          setState(() => _isBusy = true);
          try {
            await widget.onSkipApps!();
            await widget.apps.load();
          } finally {
            if (mounted) setState(() => _isBusy = false);
          }
          if (!mounted) return;
        }
      case _Step.time:
        _hours = null;
      default:
        break;
    }
    _turn(1);
  }

  Future<void> _next() async {
    if (_isBusy) return;
    final l10n = AppLocalizations.of(context);
    if (_step != _Step.ready) Fx.next();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isBusy = true);
    try {
      switch (_step) {
        case _Step.hatch:
          await widget.settings.setCompanionName(_companionName);
          // The page says what is sent and that going on allows it, so the
          // chat does not ask again.
          if (widget.settings.hasAssistantServer) {
            await widget.settings.setAllowsAssistant(true);
          }
        case _Step.plan:
          _skipsPlan = false;
        case _Step.alarm:
          if (_mission case final mission?) {
            await widget.settings.setAlarmMission(mission);
          }
        case _Step.ready:
          for (final (icon, title)
              in _skipsPlan ? const <(String, String)>[] : _plan(l10n)) {
            if (_dropped.contains(icon) || _added.contains(icon)) continue;
            await widget.onAddHabit(title, icon);
            _added.add(icon);
            await _saveDraft();
          }
          Fx.success();
          _isFinished = true;
          await widget.settings.completeOnboarding();
          widget.onFinished();
          return;
        default:
          break;
      }
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (mounted) _turn(1);
  }

  /// Free days the store gives on the chosen plan, when the page that
  /// offers them is open and no plan is running yet. The button then
  /// starts them through the store.
  int? get _storeTrialDays =>
      _step == _Step.trial && widget.plan.status != PlanStatus.pro
      ? widget.plan.storeTrialDays
      : null;

  /// Starts the store's free days. Goes on once the store says yes; stays
  /// when the user backs out, and says why when it did not go through.
  Future<void> _startStoreTrial() async {
    if (_isBusy) return;
    final toast = AppToast.of(context);
    final l10n = AppLocalizations.of(context);
    setState(() => _isBusy = true);
    final PlanMessage? message;
    try {
      message = await widget.plan.buy();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
    if (!mounted) return;
    if (message != null) {
      toast.show(planMessageText(l10n, message), tone: ToastTone.warning);
    } else if (widget.plan.status == PlanStatus.pro) {
      await _next();
    }
  }

  Future<void> _onHatched() async {
    Fx.success();
    setState(() {
      _hasHatched = true;
      // What is out of the egg does not change with other answers.
      _pickedKind = _kind;
    });
    await widget.onChooseKind(_kind);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        body: SafeArea(
          child: ContentWidth(
            maxWidth: 560,
            child: ListenableBuilder(
              listenable: Listenable.merge([widget.apps, widget.plan]),
              builder: (context, _) {
                final step = _step;
                final storeTrialDays = _storeTrialDays;
                final label = switch (step) {
                  _Step.egg when !_hasHatched => l10n.obEggCta,
                  _Step.welcome || _Step.ready => l10n.getStarted,
                  _ => l10n.next,
                };
                final canGoOn = step != _Step.hatch || _hasHatched;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TopBar(
                      progress: _index / (_steps.length - 1),
                      onBack: _index == 0 ? null : _back,
                    ),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final isEntering = child.key == ValueKey(step);
                          final from =
                              (isEntering ? 1 : -1) * (_goesBack ? -1 : 1);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween(
                                begin: Offset(from * 0.12, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: KeyedSubtree(
                          key: ValueKey(step),
                          child: _buildStep(step, l10n),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        _optional.contains(step) ? 0 : AppSpacing.lg,
                      ),
                      child: storeTrialDays != null
                          // The store's free days: one button starts them,
                          // a quiet one goes on without.
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                PlanBuyButton(
                                  label: l10n.planStartFree(storeTrialDays),
                                  isBusy: _isBusy,
                                  onPressed: _isBusy ? null : _startStoreTrial,
                                ),
                                TextButton(
                                  onPressed: _isBusy ? null : _next,
                                  child: Text(l10n.notNow),
                                ),
                              ],
                            )
                          : AnimatedOpacity(
                              duration: AppMotion.brisk,
                              opacity: canGoOn ? 1 : 0,
                              child: FilledButton(
                                onPressed: canGoOn ? _next : null,
                                style: FilledButton.styleFrom(
                                  disabledBackgroundColor:
                                      theme.colorScheme.primary,
                                  disabledForegroundColor:
                                      theme.colorScheme.onPrimary,
                                ),
                                child: Text(label),
                              ),
                            ),
                    ),
                    if (_optional.contains(step))
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.lg,
                          0,
                          AppSpacing.lg,
                          AppSpacing.sm,
                        ),
                        child: TextButton(
                          onPressed: _isBusy ? null : _skip,
                          child: Text(l10n.notNow),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(_Step step, AppLocalizations l10n) => switch (step) {
    _Step.welcome => _WelcomeStep(
      title: l10n.appTitle,
      body: l10n.onboardingWelcomeBody,
    ),
    _Step.focus => _Page(
      look: _hasHatched ? PetLook(kind: _kind) : null,
      title: l10n.obFocusAsk,
      body: l10n.obFocusBody,
      children: _areaRows(l10n),
    ),
    _Step.egg => _buildEggs(l10n),
    _Step.hatch => _HatchStep(
      kind: _kind,
      hasHatched: _hasHatched,
      label: kindName(l10n, _kind),
      hint: l10n.obHatchTap,
      announcement: l10n.obHatched(kindName(l10n, _kind)),
      onHatched: _onHatched,
      children: [
        Text(
          l10n.obWorldLine,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.obNameWhat,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _name,
          textAlign: TextAlign.center,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          maxLength: 20,
          style: Theme.of(context).textTheme.titleLarge,
          decoration: InputDecoration(
            hintText: l10n.onboardingNameLabel,
            counterText: '',
          ),
          onChanged: (text) {
            _typedName = text.trim().isEmpty ? null : text;
            unawaited(_saveDraft());
          },
          onSubmitted: (_) => _next(),
        ),
        if (widget.settings.hasAssistantServer) ...[
          const SizedBox(height: AppSpacing.md),
          // Follows the name as it is typed.
          ListenableBuilder(
            listenable: _name,
            builder: (context, _) => Text(
              l10n.aiOnNote(_companionName),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    ),
    _Step.plan => _Page(
      look: PetLook(kind: _kind),
      mood: CompanionMood.proud,
      title: l10n.obPlanTitle,
      body: l10n.obPlanBody,
      children: [
        for (final (icon, title) in _plan(l10n))
          _PickRow(
            icon: icon,
            label: title,
            isSelected: !_dropped.contains(icon),
            onTap: () => setState(() {
              _dropped.contains(icon)
                  ? _dropped.remove(icon)
                  : _dropped.add(icon);
            }),
          ),
      ],
    ),
    _Step.alarm => _Page(
      title: l10n.obAlarmTitle,
      body: l10n.obAlarmBody,
      children: [
        for (final mission in const [
          AlarmMission.hold,
          AlarmMission.match,
          AlarmMission.shake,
          AlarmMission.mathEasy,
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: ListTile(
              key: ValueKey('ob-mission-${mission.index}'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.card),
              ),
              tileColor: Theme.of(context).colorScheme.surfaceContainerHigh,
              selectedTileColor: Theme.of(context).colorScheme.primaryContainer,
              selected: _alarmMission == mission,
              leading: Icon(mission.icon, size: 30),
              title: Text(mission.label(l10n)),
              subtitle: Text(mission.body(l10n)),
              trailing: _alarmMission == mission
                  ? const Icon(LucideIcons.circle_check)
                  : null,
              onTap: () => setState(() => _mission = mission),
            ),
          ),
        Center(
          child: TextButton.icon(
            onPressed: () => context.push(
              Routes.alarmTest,
              extra: AlarmTrial(mission: _alarmMission),
            ),
            icon: const Icon(LucideIcons.play),
            label: Text(l10n.missionTry),
          ),
        ),
      ],
    ),
    _Step.apps => _Page(
      title: l10n.appsTitle,
      body: l10n.appsBody,
      children: [AppsPicker(viewModel: widget.apps)],
    ),
    _Step.permission => _Page(
      look: PetLook(kind: _kind),
      title: l10n.obPermTitle,
      body: l10n.obPermBody,
      children: [
        PermissionSteps(
          apps: _asksBlocker ? widget.apps : null,
          onAskNotifications: widget.onAskNotifications,
        ),
      ],
    ),
    _Step.time => _Page(
      look: PetLook(kind: _kind),
      title: l10n.obTimeAsk,
      body: l10n.obTimeBody,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (var hours = 1; hours <= 10; hours++)
              ChoiceChip(
                label: Text('$hours', semanticsLabel: l10n.obTimeHours(hours)),
                labelStyle: Theme.of(context).textTheme.titleMedium,
                showCheckmark: false,
                selected: _hours == hours,
                onSelected: (_) {
                  Fx.toggle();
                  setState(() => _hours = hours);
                },
              ),
          ],
        ),
        if (_hours case final hours?) ...[
          const SizedBox(height: AppSpacing.lg),
          Semantics(
            liveRegion: true,
            child: Text(
              l10n.obTimeYear(daysAYear(hours)),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ],
    ),
    _Step.trial => TrialOfferPage(
      plan: widget.plan,
      companionName: _companionName,
      look: PetLook(kind: _kind),
      appLabels: [for (final app in widget.apps.chosen.take(2)) app.label],
      scene: widget.settings.scene,
      onSeePlans: widget.onSeePlans,
    ),
    _Step.ready => _Page(
      look: PetLook(kind: _kind),
      mood: CompanionMood.proud,
      companionSize: 190,
      title: l10n.obReadyTitle(_companionName),
      body: l10n.obReadyBody(_companionName),
      children: const [],
    ),
  };

  /// What may matter to the user: two to a row, or one where the letters
  /// are big.
  List<Widget> _areaRows(AppLocalizations l10n) {
    final isTile = MediaQuery.textScalerOf(context).scale(1) <= 1.3;
    final areas = [
      for (final area in OnboardingArea.values)
        _PickRow(
          isTile: isTile,
          icon: switch (area) {
            OnboardingArea.sleep => 'sleep',
            OnboardingArea.move => 'walk',
            OnboardingArea.learn => 'book',
            OnboardingArea.focus => 'work',
            OnboardingArea.people => 'heart',
            OnboardingArea.rest => 'calm',
          },
          label: switch (area) {
            OnboardingArea.sleep => l10n.obAreaSleep,
            OnboardingArea.move => l10n.obAreaMove,
            OnboardingArea.learn => l10n.obAreaLearn,
            OnboardingArea.focus => l10n.obAreaFocus,
            OnboardingArea.people => l10n.obAreaPeople,
            OnboardingArea.rest => l10n.obAreaRest,
          },
          isSelected: _areas.contains(area),
          onTap: () => setState(() {
            _areas.contains(area) ? _areas.remove(area) : _areas.add(area);
            _dropped.clear();
          }),
        ),
    ];
    if (!isTile) return areas;
    return [
      for (var i = 0; i < areas.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: areas[i]),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: areas[i + 1]),
              ],
            ),
          ),
        ),
    ];
  }

  Widget _buildEggs(AppLocalizations l10n) {
    final isMatch = _kind == suggestCompanion(_areas);
    final name = _companionName;
    return _EggStep(
      title: isMatch ? l10n.obMatchTitle(name) : l10n.obEggTitle,
      body: !isMatch
          ? l10n.obEggBody
          : switch (_areas.firstOrNull) {
              null => l10n.obMatchAnyone(name),
              OnboardingArea.sleep => l10n.obMatchSleep(name),
              OnboardingArea.move => l10n.obMatchMove(name),
              OnboardingArea.learn => l10n.obMatchLearn(name),
              OnboardingArea.focus => l10n.obMatchFocus(name),
              OnboardingArea.people => l10n.obMatchPeople(name),
              OnboardingArea.rest => l10n.obMatchRest(name),
            },
      others: l10n.obEggOthers,
      labelOf: (kind) => kindName(l10n, kind),
      selected: _kind,
      onSelect: (kind) => setState(() {
        if (kind != _kind) _hasHatched = false;
        _pickedKind = kind;
        _fillName();
      }),
    );
  }
}

/// A back arrow and how far along the user is.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.progress, required this.onBack});

  final double progress;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          const SizedBox(width: AppSpacing.xs),
          AnimatedOpacity(
            duration: AppMotion.brisk,
            opacity: onBack == null ? 0 : 1,
            child: IconButton(
              onPressed: onBack,
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              icon: const Icon(LucideIcons.arrow_left),
            ),
          ),
          Expanded(
            child: AnimatedOpacity(
              duration: AppMotion.brisk,
              opacity: onBack == null ? 0 : 1,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: progress),
                  duration: const Duration(milliseconds: 350),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    backgroundColor: scheme.outlineVariant,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 56),
        ],
      ),
    );
  }
}

/// One screen of the walk-through: the companion on top, what it asks, and
/// the answers below.
class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.children,
    this.body,
    this.look,
    this.header,
    this.mood = CompanionMood.waiting,
    this.companionSize = 128,
  });

  final String title;
  final String? body;
  final List<Widget> children;

  /// The companion shown on top; none when null.
  final PetLook? look;

  /// Shown on top in place of the companion.
  final Widget? header;
  final CompanionMood mood;
  final double companionSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (look case final look?) ...[
            SizedBox(height: companionSize * 0.32),
            Center(
              child: CompanionCharacter(
                mood: mood,
                size: companionSize,
                look: look,
                growth: 0.25,
                isInteractive: true,
              ),
            ),
          ],
          ?header,
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          if (body case final body?) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          ...children,
          const SizedBox(height: AppSpacing.md),
        ],
      ),
    );
  }
}

/// A row to tick: a picture, a line of text, a check.
class _PickRow extends StatelessWidget {
  const _PickRow({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.isTile = false,
  });

  final String icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  /// A square for a grid, with the picture above the text, rather than a
  /// full-width row.
  final bool isTile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (data, tint) = taskIcons[icon]!;
    final picture = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(data, size: 22, color: tint),
    );
    final check = AnimatedSwitcher(
      duration: AppMotion.brisk,
      child: Icon(
        isSelected ? LucideIcons.circle_check : LucideIcons.circle,
        key: ValueKey(isSelected),
        color: isSelected ? AppColors.meadow : scheme.outlineVariant,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: isTile ? 0 : AppSpacing.sm),
      child: Semantics(
        button: true,
        selected: isSelected,
        child: AnimatedContainer(
          duration: AppMotion.brisk,
          constraints: BoxConstraints(minHeight: isTile ? 104 : 0),
          decoration: BoxDecoration(
            color: scheme.surfaceContainer,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(
              color: isSelected ? scheme.primary : scheme.outlineVariant,
              width: isSelected ? 2 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: () {
                Fx.toggle();
                onTap();
              },
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md - 4),
                child: isTile
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [picture, check],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Spacer(),
                          Text(label, style: theme.textTheme.titleSmall),
                        ],
                      )
                    : Row(
                        children: [
                          picture,
                          const SizedBox(width: AppSpacing.md - 4),
                          Expanded(
                            child: Text(
                              label,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          check,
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

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Widget badge(CompanionKind kind, double size) => CompanionBadge(
      look: PetLook(kind: kind),
      size: size,
    );
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        child: Column(
          children: [
            // A little crowd: one in front, four looking over its shoulders.
            SizedBox(
              width: 300,
              height: 236,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: badge(CompanionKind.fox, 92),
                  ),
                  Positioned(
                    right: 0,
                    top: 0,
                    child: badge(CompanionKind.bunny, 92),
                  ),
                  Positioned(
                    left: 6,
                    bottom: 0,
                    child: badge(CompanionKind.cloud, 92),
                  ),
                  Positioned(
                    right: 6,
                    bottom: 0,
                    child: badge(CompanionKind.penguin, 92),
                  ),
                  badge(CompanionKind.pebble, 148),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EggStep extends StatelessWidget {
  const _EggStep({
    required this.title,
    required this.body,
    required this.others,
    required this.labelOf,
    required this.selected,
    required this.onSelect,
  });

  final String title;
  final String body;

  /// Heading above the grid.
  final String others;
  final String Function(CompanionKind kind) labelOf;
  final CompanionKind selected;
  final ValueChanged<CompanionKind> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    void select(CompanionKind kind) {
      Fx.tap(note: kind.index);
      onSelect(kind);
    }

    return _Page(
      header: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: SizedBox(
          height: 168,
          child: AnimatedSwitcher(
            duration: AppMotion.brisk,
            child: Egg(key: ValueKey(selected), kind: selected),
          ),
        ),
      ),
      title: title,
      body: body,
      children: [
        Text(
          others,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 0.82,
          children: [
            for (final kind in CompanionKind.values)
              Semantics(
                container: true,
                excludeSemantics: true,
                label: labelOf(kind),
                button: true,
                selected: kind == selected,
                onTap: () => select(kind),
                child: GestureDetector(
                  onTap: () => select(kind),
                  child: AnimatedContainer(
                    duration: AppMotion.brisk,
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: kind == selected
                          ? scheme.surfaceContainer
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.card),
                      border: Border.all(
                        color: kind == selected
                            ? scheme.primary
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 260),
                      curve: Curves.easeOutBack,
                      scale: kind == selected ? 1.08 : 0.88,
                      child: Egg(kind: kind),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// The egg wobbles; three taps crack it open and the companion hops out,
/// with [children] under it.
class _HatchStep extends StatefulWidget {
  const _HatchStep({
    required this.kind,
    required this.hasHatched,
    required this.label,
    required this.hint,
    required this.announcement,
    required this.onHatched,
    required this.children,
  });

  final CompanionKind kind;
  final bool hasHatched;

  /// What a screen reader calls the egg.
  final String label;
  final String hint;
  final String announcement;
  final VoidCallback onHatched;
  final List<Widget> children;

  @override
  State<_HatchStep> createState() => _HatchStepState();
}

class _HatchStepState extends State<_HatchStep> with TickerProviderStateMixin {
  static const _tapsToHatch = 3;

  /// One shake of the egg, set off by a tap and, gently, by itself.
  late final _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );

  /// The burst of light once it is out.
  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
    value: widget.hasHatched ? 1 : 0,
  );
  int _cracks = 0;
  int _cheers = 0;

  @override
  void initState() {
    super.initState();
    _nudge();
  }

  /// Until it is tapped, the egg stirs every couple of seconds.
  Future<void> _nudge() async {
    while (mounted && _cracks == 0 && !widget.hasHatched) {
      await Future<void>.delayed(const Duration(milliseconds: 1600));
      if (!mounted || _cracks > 0 || widget.hasHatched) return;
      await _shake.forward(from: 0);
    }
  }

  void _tap() {
    if (widget.hasHatched) return;
    Fx.crack();
    _shake.forward(from: 0);
    setState(() => _cracks++);
    if (_cracks >= _tapsToHatch) {
      widget.onHatched();
      _reveal.forward(from: 0);
      // It hops once it has landed on its feet.
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        if (mounted) setState(() => _cheers++);
      });
    }
  }

  @override
  void dispose() {
    _shake.dispose();
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final hasHatched = widget.hasHatched;
    final art = SizedBox.square(
      dimension: 320,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (hasHatched) ...[
            AnimatedBuilder(
              animation: _reveal,
              builder: (context, _) => CustomPaint(
                size: const Size.square(320),
                painter: _RaysPainter(
                  Curves.easeOutCubic.transform(_reveal.value),
                  scheme.primary,
                ),
              ),
            ),
            ScaleTransition(
              scale: CurvedAnimation(parent: _reveal, curve: Curves.elasticOut),
              child: CompanionCharacter(
                mood: CompanionMood.happy,
                size: 190,
                look: PetLook(kind: widget.kind),
                cheers: _cheers,
                isInteractive: true,
              ),
            ),
          ] else
            Semantics(
              container: true,
              excludeSemantics: true,
              button: true,
              label: widget.label,
              hint: widget.hint,
              // Heard after each tap, as the cracks cannot be.
              value: '$_cracks/$_tapsToHatch',
              onTap: _tap,
              child: GestureDetector(
                onTap: _tap,
                child: AnimatedBuilder(
                  animation: _shake,
                  builder: (context, child) {
                    final t = _shake.value;
                    // Rocks on its base and dies down.
                    final strength = 0.09 + 0.05 * _cracks;
                    return Transform(
                      alignment: Alignment.bottomCenter,
                      transform: Matrix4.rotationZ(
                        math.sin(t * math.pi * 5) * (1 - t) * strength,
                      ),
                      child: child,
                    );
                  },
                  child: SizedBox(
                    width: 170,
                    height: 210,
                    child: Egg(kind: widget.kind, cracks: _cracks),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Once it is out it makes room for its name, and for the keyboard.
        final room = constraints.maxHeight;
        final side = hasHatched
            ? (room * 0.42).clamp(150.0, 260.0)
            : (room * 0.6).clamp(180.0, 320.0);
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  height: side,
                  child: FittedBox(child: art),
                ),
                const SizedBox(height: AppSpacing.sm),
                Semantics(
                  liveRegion: hasHatched,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      hasHatched ? widget.announcement : widget.hint,
                      key: ValueKey(hasHatched),
                      textAlign: TextAlign.center,
                      style: hasHatched
                          ? theme.textTheme.headlineSmall
                          : theme.textTheme.titleMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                    ),
                  ),
                ),
                if (hasHatched) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ...widget.children,
                ],
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Soft rays fanning out behind the newly hatched companion.
class _RaysPainter extends CustomPainter {
  _RaysPainter(this.progress, this.color);

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.shortestSide / 2 * (0.4 + 0.6 * progress);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          color.withValues(alpha: 0.22 * progress),
          color.withValues(alpha: 0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: reach));
    const rays = 12;
    for (var i = 0; i < rays; i++) {
      final angle = i * 2 * math.pi / rays + progress * 0.3;
      const half = math.pi / rays * 0.55;
      canvas.drawPath(
        Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(
            center.dx + math.cos(angle - half) * reach,
            center.dy + math.sin(angle - half) * reach,
          )
          ..lineTo(
            center.dx + math.cos(angle + half) * reach,
            center.dy + math.sin(angle + half) * reach,
          )
          ..close(),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) =>
      old.progress != progress || old.color != color;
}
