import 'package:flutter/material.dart';
import '../../alarm/views/mission_picker.dart';
import '../../alarm/views/mission_text.dart';
import '../../alarm/views/wake_history.dart';
import '../../blocking/views/break_section.dart' show waitText;
import '../../../core/fx.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../config/app_info.dart';
import '../../../../config/features.dart';
import '../../../../config/links.dart';
import '../../../../data/repositories/credit_repository.dart';
import '../../../../data/repositories/event_repository.dart';
import '../../../../data/repositories/lock_screen_repository.dart';
import '../../../../data/repositories/task_repository.dart';
import '../../../../data/repositories/user_data_repository.dart';
import '../../../core/widgets/app_dialog.dart';
import '../../../core/widgets/quick_guide.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../../domain/models/blocking.dart';
import '../../../../domain/models/pet.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/companion_badge.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../plan/view_models/plan_view_model.dart';
import '../view_models/settings_view_model.dart';
import 'lock_screen_sheet.dart';
import '../../../../domain/models/expense.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/app_sheet.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.viewModel,
    required this.plan,
    required this.onOpenPet,
    required this.onOpenMemories,
    this.userData,
    this.lockScreen,
  });

  /// The picture on the lock screen; null where there is none.
  final LockScreenRepository? lockScreen;

  /// Everything kept about the user, to export or delete. Without it the
  /// rows for that are not shown.
  final UserDataRepository? userData;

  final SettingsViewModel viewModel;
  final PlanViewModel plan;

  /// Opens the room where the character, outfits and home are chosen.
  final VoidCallback onOpenPet;

  /// Shows what the companion remembers about the user.
  final VoidCallback onOpenMemories;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Turns a place to write lines on or off; who turns it on is shown how
  /// the lines have to look.
  Future<void> _setWithGuide(
    Future<void> Function(bool) change,
    bool isOn,
  ) async {
    await change(isOn);
    if (isOn && mounted) await showQuickGuide(context);
  }

  /// Each language is shown in its own name so it can be found from any
  /// current language.
  static const _nativeNames = {
    'en': 'English',
    'de': 'Deutsch',
    'fr': 'Français',
    'es': 'Español',
    'it': 'Italiano',
    'nl': 'Nederlands',
    'pt': 'Português',
    'sv': 'Svenska',
    'ru': 'Русский',
    'vi': 'Tiếng Việt',
    'ja': '日本語',
    'ko': '한국어',
    'zh': '中文',
  };

  late final _name = TextEditingController(
    text: widget.viewModel.companionName,
  );

  late final _aiServer = TextEditingController(
    text: widget.viewModel.assistantServerUrl,
  );

  @override
  void dispose() {
    _name.dispose();
    _aiServer.dispose();
    super.dispose();
  }

  String _sceneName(AppLocalizations l10n, SceneKind? scene) => switch (scene) {
    null => l10n.sceneAuto,
    SceneKind.hills => l10n.sceneHills,
    SceneKind.rice => l10n.sceneRice,
    SceneKind.beach => l10n.sceneBeach,
    SceneKind.mountains => l10n.sceneMountains,
    SceneKind.city => l10n.sceneCity,
    SceneKind.lavender => l10n.sceneLavender,
    SceneKind.canal => l10n.sceneCanal,
    SceneKind.lighthouse => l10n.sceneLighthouse,
    SceneKind.canyon => l10n.sceneCanyon,
    SceneKind.autumn => l10n.sceneAutumn,
    SceneKind.fuji => l10n.sceneFuji,
    SceneKind.torii => l10n.sceneTorii,
    SceneKind.hanok => l10n.sceneHanok,
    SceneKind.jeju => l10n.sceneJeju,
    // The home of a companion is only ever shown as "with my companion".
    _ => l10n.sceneAuto,
  };

  /// A short sheet for one choice, so the page itself stays a short list.
  Future<void> _openSheet(String title, WidgetBuilder body) =>
      showAppSheet<void>(
        context: context,
        builder: (context) => SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.75,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.sm,
                  ),
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                Flexible(child: body(context)),
              ],
            ),
          ),
        ),
      );

  void _pickLanguage(AppLocalizations l10n) {
    final viewModel = widget.viewModel;
    _openSheet(
      l10n.language,
      (context) => SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: RadioGroup<String?>(
          groupValue: viewModel.locale?.languageCode,
          onChanged: (code) {
            viewModel.setLocale(code == null ? null : Locale(code));
            Navigator.of(context).pop();
          },
          child: Column(
            children: [
              RadioListTile<String?>(
                value: null,
                title: Text(l10n.languageSystem),
              ),
              for (final locale in AppLocalizations.supportedLocales)
                RadioListTile<String?>(
                  value: locale.languageCode,
                  title: Text(
                    _nativeNames[locale.languageCode] ?? locale.languageCode,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _pickCurrency(AppLocalizations l10n) {
    final viewModel = widget.viewModel;
    _openSheet(
      l10n.settingsCurrency,
      (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          children: [
            for (final currency in Currency.values)
              ChoiceChip(
                showCheckmark: false,
                label: Text('${currency.code} ${currency.sign}'),
                selected: viewModel.currencyFor(l10n.localeName) == currency,
                onSelected: (_) {
                  viewModel.setCurrency(currency);
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  void _pickScene(AppLocalizations l10n) {
    final viewModel = widget.viewModel;
    _openSheet(
      l10n.settingsScene,
      (context) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        // Stays open: the picture above shows each choice as it is made.
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Every scenery as a small picture of now, so the choice is
              // made by looking.
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: AppSpacing.sm + AppSpacing.xs,
                crossAxisSpacing: AppSpacing.sm + AppSpacing.xs,
                childAspectRatio: 1.25,
                children: [
                  for (final scene in <SceneKind?>[null, ...SceneKind.places])
                    _SceneChoice(
                      name: _sceneName(l10n, scene),
                      kind:
                          scene ??
                          SceneKind.homeOf(
                            (PetLookScope.maybeOf(context) ?? const PetLook())
                                .kind,
                          ),
                      isSelected: viewModel.scene == scene,
                      onTap: () => viewModel.setScene(scene),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final viewModel = widget.viewModel;
    final look = PetLookScope.maybeOf(context) ?? const PetLook();
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.settingsTitle),
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([viewModel, widget.plan]),
        builder: (context, _) => ListView(
          padding: WideLayout.page(
            context,
            EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xl + MediaQuery.paddingOf(context).bottom,
            ),
          ),
          children: [
            _Section(
              title: l10n.settingsCompanion,
              children: [
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      CompanionBadge(look: look, size: 64),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: TextField(
                          controller: _name,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.done,
                          maxLength: 20,
                          decoration: InputDecoration(
                            labelText: l10n.settingsCompanionName,
                            counterText: '',
                          ),
                          onSubmitted: viewModel.setCompanionName,
                          onTapOutside: (_) {
                            viewModel.setCompanionName(_name.text);
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                _Row(
                  icon: LucideIcons.shirt,
                  label: l10n.settingsChangeLook,
                  onTap: widget.onOpenPet,
                ),
                if (Features.assistant)
                  _Row(
                    icon: LucideIcons.brain,
                    label: l10n.memoriesTitle(viewModel.companionName),
                    onTap: widget.onOpenMemories,
                  ),
                _Row(
                  icon: LucideIcons.award,
                  label: l10n.planTitle,
                  value: switch (widget.plan.status) {
                    PlanStatus.pro => l10n.planPro,
                    PlanStatus.trial => l10n.planTrialLeft(
                      widget.plan.trialDaysLeft,
                    ),
                    PlanStatus.expired => l10n.planTrialOver,
                  },
                  onTap: () => context.push(Routes.plan),
                ),
                if (context.watch<CreditRepository?>()?.status case final now?
                    when viewModel.allowsAssistant)
                  _Row(
                    icon: LucideIcons.zap,
                    label: l10n.creditsTitle,
                    value: '${now.left} / ${now.limit}',
                    onTap: () => context.push(Routes.plan),
                  ),
              ],
            ),
            _Section(
              title: l10n.settingsLimits,
              children: [
                _Row(
                  icon: LucideIcons.layout_grid,
                  label: l10n.settingsApps,
                  onTap: () => context.push(Routes.apps),
                ),
                _Choice(
                  label: l10n.settingsStrictness,
                  footer: _LevelFacts(level: viewModel.strictness),
                  children: [
                    for (final level in Strictness.values)
                      ChoiceChip(
                        showCheckmark: false,
                        label: Text(switch (level) {
                          Strictness.gentle => l10n.strictnessGentle,
                          Strictness.balanced => l10n.strictnessBalanced,
                          Strictness.strict => l10n.strictnessStrict,
                          Strictness.locked => l10n.strictnessLocked,
                        }),
                        selected: viewModel.strictness == level,
                        onSelected: (_) => viewModel.setStrictness(level),
                      ),
                  ],
                ),
                _Row(
                  icon: LucideIcons.alarm_clock,
                  label: l10n.settingsAlarmMission,
                  value: viewModel.alarmMission.label(l10n),
                  onTap: () async {
                    final choice = await showMissionPicker(
                      context,
                      initial: viewModel.alarmMission,
                      allowsScan: false,
                    );
                    if (choice != null) {
                      await viewModel.setAlarmMission(choice.mission);
                    }
                  },
                ),
                _Row(
                  icon: LucideIcons.sunset,
                  label: l10n.wakeTitle,
                  onTap: () => showWakeHistory(context),
                ),
                SwitchListTile(
                  title: Text(l10n.settingsAskAwake),
                  subtitle: Text(l10n.settingsAskAwakeHint),
                  value: viewModel.asksAwake,
                  onChanged: viewModel.setAsksAwake,
                ),
                SwitchListTile(
                  key: const ValueKey('settings-heads-up'),
                  title: Text(l10n.settingsHeadsUp),
                  subtitle: Text(l10n.settingsHeadsUpHint),
                  value: viewModel.sendsHeadsUp,
                  onChanged: _setHeadsUp,
                ),
                SwitchListTile(
                  title: Text(l10n.settingsSounds),
                  value: viewModel.hasSounds,
                  onChanged: viewModel.setHasSounds,
                ),
              ],
            ),
            _Section(
              title: l10n.settingsLook,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.sm,
                  ),
                  child: Row(
                    children: [
                      for (final (mode, label) in [
                        (ThemeMode.system, l10n.themeSystem),
                        (ThemeMode.light, l10n.themeLight),
                        (ThemeMode.dark, l10n.themeDark),
                      ]) ...[
                        if (mode != ThemeMode.system)
                          const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _ThemeChoice(
                            mode: mode,
                            label: label,
                            selected: viewModel.themeMode == mode,
                            onTap: () => viewModel.setThemeMode(mode),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                _Row(
                  icon: LucideIcons.mountain,
                  label: l10n.settingsScene,
                  value: _sceneName(l10n, viewModel.scene),
                  onTap: () => _pickScene(l10n),
                ),
                if (widget.lockScreen case final lockScreen?)
                  _Row(
                    icon: LucideIcons.smartphone,
                    label: l10n.lockTitle,
                    onTap: () => showLockScreenSheet(context, lockScreen),
                  ),
              ],
            ),
            _Section(
              title: l10n.settingsGeneral,
              children: [
                _Row(
                  icon: LucideIcons.languages,
                  label: l10n.language,
                  value: viewModel.locale == null
                      ? l10n.languageSystem
                      : _nativeNames[viewModel.locale!.languageCode] ??
                            viewModel.locale!.languageCode,
                  onTap: () => _pickLanguage(l10n),
                ),
                _Row(
                  icon: LucideIcons.banknote,
                  label: l10n.settingsCurrency,
                  value: viewModel.currencyFor(l10n.localeName).code,
                  onTap: () => _pickCurrency(l10n),
                ),
                SwitchListTile(
                  secondary: const Icon(LucideIcons.moon),
                  title: Text(l10n.settingsLunar),
                  value: viewModel.showsLunarFor(l10n.localeName),
                  onChanged: viewModel.setShowsLunar,
                ),
                // Only iPhones have a Dynamic Island and Live Activities.
                if (theme.platform == TargetPlatform.iOS)
                  SwitchListTile(
                    key: const ValueKey('settings-live-day'),
                    secondary: const Icon(LucideIcons.rows_3),
                    title: Text(l10n.settingsLiveDay),
                    subtitle: Text(l10n.settingsLiveDayHint),
                    value: viewModel.hasLiveDay,
                    onChanged: (isOn) =>
                        _setWithGuide(viewModel.setHasLiveDay, isOn),
                  ),
                // Only Android lets a notification take typed text.
                if (theme.platform == TargetPlatform.android)
                  SwitchListTile(
                    secondary: const Icon(LucideIcons.notebook_pen),
                    title: Text(l10n.settingsQuickNotice),
                    subtitle: Text(l10n.settingsQuickNoticeHint),
                    value: viewModel.hasQuickNotice,
                    onChanged: (isOn) =>
                        _setWithGuide(viewModel.setHasQuickNotice, isOn),
                  ),
                _Row(
                  icon: LucideIcons.circle_question_mark,
                  label: l10n.quickGuideTitle,
                  onTap: () => showQuickGuide(context),
                ),
              ],
            ),
            // A build with its own chat server has nothing to set here.
            if (viewModel.showsAssistantServer)
              _Section(
                title: l10n.settingsAiTitle,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: TextField(
                      controller: _aiServer,
                      keyboardType: TextInputType.url,
                      autocorrect: false,
                      enableSuggestions: false,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l10n.settingsAiServer,
                        hintText: 'http://192.168.1.10:8787',
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        helperText: l10n.settingsAiHelp,
                        helperMaxLines: 4,
                      ),
                      onSubmitted: viewModel.setAssistantServerUrl,
                      onTapOutside: (_) {
                        viewModel.setAssistantServerUrl(_aiServer.text);
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                    ),
                  ),
                ],
              ),
            _Section(
              title: l10n.settingsDataTitle,
              children: [
                ListTile(
                  key: const ValueKey('settings-notes'),
                  leading: const Icon(LucideIcons.sticky_note),
                  title: Text(l10n.homeAllNotes),
                  trailing: const Icon(LucideIcons.chevron_right),
                  onTap: () => context.push(Routes.notes),
                ),
                if (viewModel.hasAssistantServer)
                  SwitchListTile(
                    key: const ValueKey('settings-ai'),
                    secondary: const Icon(LucideIcons.sparkles),
                    title: Text(l10n.settingsAiUse),
                    subtitle: Text(l10n.settingsAiUseHint),
                    value: viewModel.allowsAssistant,
                    onChanged: viewModel.setAllowsAssistant,
                  ),
                if (widget.userData case final userData?) ...[
                  ListTile(
                    key: const ValueKey('settings-export'),
                    leading: const Icon(LucideIcons.share),
                    title: Text(l10n.settingsExport),
                    subtitle: Text(l10n.settingsExportHint),
                    onTap: () => _export(userData),
                  ),
                  ListTile(
                    key: const ValueKey('settings-delete'),
                    leading: Icon(
                      LucideIcons.trash,
                      color: theme.colorScheme.error,
                    ),
                    title: Text(l10n.settingsDelete),
                    subtitle: Text(l10n.settingsDeleteHint),
                    onTap: () => _deleteAll(userData),
                  ),
                ],
                for (final (icon, label, url) in [
                  (LucideIcons.lock, l10n.planPrivacy, Links.privacy),
                  (LucideIcons.file_text, l10n.planTerms, Links.terms),
                ])
                  if (url.isNotEmpty)
                    ListTile(
                      leading: Icon(icon),
                      title: Text(label),
                      onTap: () => Links.open(url),
                    ),
                if (supportEmail.isNotEmpty)
                  ListTile(
                    key: const ValueKey('settings-support'),
                    leading: const Icon(LucideIcons.mail),
                    title: Text(l10n.settingsSupport),
                    onTap: () =>
                        launchUrl(Uri(scheme: 'mailto', path: supportEmail)),
                  ),
                ListTile(
                  key: const ValueKey('settings-version'),
                  leading: const Icon(LucideIcons.info),
                  title: Text(l10n.settingsVersion(appVersion)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Sets or takes back the messages that are already planned, too.
  Future<void> _setHeadsUp(bool value) async {
    final tasks = context.read<TaskRepository?>();
    final events = context.read<EventRepository?>();
    await widget.viewModel.setSendsHeadsUp(value);
    await tasks?.syncReminders();
    await events?.syncReminders();
  }

  Future<void> _export(UserDataRepository userData) async {
    try {
      final path = await userData.exportFile();
      await SharePlus.instance.share(ShareParams(files: [XFile(path)]));
    } on Exception catch (error) {
      debugPrint('Export failed: $error');
    }
  }

  Future<void> _deleteAll(UserDataRepository userData) async {
    final l10n = AppLocalizations.of(context);
    final isSure = await showConfirmDialog(
      context,
      title: l10n.settingsDeleteQuestion,
      message: l10n.settingsDeleteBody,
      confirmLabel: l10n.settingsDeleteConfirm,
      icon: LucideIcons.trash,
      isDestructive: true,
    );
    if (!isSure || !mounted) return;
    await userData.deleteAll();
    if (!mounted) return;
    // What is still in memory would be written back, so nothing more can
    // be done here until the app is opened again.
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: AlertDialog(
          key: const ValueKey('settings-deleted'),
          content: Text(l10n.settingsDeleteDone),
        ),
      ),
    );
  }
}

/// One scenery to pick: a small moving picture of it with its name.
class _SceneChoice extends StatelessWidget {
  const _SceneChoice({
    required this.name,
    required this.kind,
    required this.isSelected,
    required this.onTap,
  });

  final String name;
  final SceneKind kind;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      // The ripple lies over the whole tile, or the picture would hide it.
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The name is already said by the tile.
          ExcludeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: AppMotion.brisk,
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isSelected ? scheme.primary : Colors.transparent,
                        width: 2.5,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.tile),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DayScene(
                            phase: DayPhase.at(DateTime.now()),
                            kind: kind,
                            borderRadius: BorderRadius.zero,
                            child: const SizedBox.expand(),
                          ),
                          if (isSelected)
                            Align(
                              alignment: AlignmentDirectional.topEnd,
                              child: Padding(
                                padding: const EdgeInsets.all(6),
                                child: Icon(
                                  LucideIcons.circle_check,
                                  color: AppColors.meadow,
                                  size: 22,
                                  shadows: const [
                                    Shadow(color: Colors.white, blurRadius: 6),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isSelected ? scheme.primary : scheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                Fx.tap();
                onTap();
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Who a level of strictness is for, and what it fixes in short lines.
class _LevelFacts extends StatelessWidget {
  const _LevelFacts({required this.level});

  final Strictness level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final facts = [
      (
        LucideIcons.pointer,
        level.opens == 0 ? l10n.levelOpensNone : l10n.levelOpens(level.opens),
      ),
      (LucideIcons.hourglass, l10n.levelFirstWait(waitText(level.waits.first))),
      (
        LucideIcons.triangle_exclamation_point,
        l10n.levelPasses(level.emergencyPasses),
      ),
      if (level.breakWaitSeconds > 0)
        (
          LucideIcons.circle_pause,
          l10n.levelBreakWait(waitText(level.breakWaitSeconds)),
        ),
    ];
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.xs),
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(AppRadius.tile),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (level) {
            Strictness.gentle => l10n.levelForGentle,
            Strictness.balanced => l10n.levelForBalanced,
            Strictness.strict => l10n.levelForStrict,
            Strictness.locked => l10n.levelForLocked,
          }, style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          for (final (icon, text) in facts)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(text, style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 2),
          Text(
            l10n.levelWaitGrows,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// A named choice made on a row of chips.
class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.children, this.footer});

  final String label;
  final List<Widget> children;

  /// A line under the chips that explains the chosen one.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.sm,
      AppSpacing.md,
      AppSpacing.xs,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: AppSpacing.sm),
        Wrap(spacing: AppSpacing.sm, children: children),
        if (footer != null) ...[const SizedBox(height: AppSpacing.xs), footer!],
      ],
    ),
  );
}

/// A titled group of settings on one rounded card.
class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.sm,
          ),
          child: Text(
            title,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Material(
          color: theme.colorScheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onTap,
    this.value,
  });

  final IconData icon;
  final String label;

  /// What is chosen now, shown small at the end of the row.
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                value!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const Icon(LucideIcons.chevron_right),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// One look to pick: a small picture of a screen in that look, and its name.
class _ThemeChoice extends StatelessWidget {
  const _ThemeChoice({
    required this.mode,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final light = AppTheme.light.colorScheme;
    final dark = AppTheme.dark.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: Column(
          children: [
            AnimatedContainer(
              duration: AppMotion.brisk,
              height: 76,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(
                  width: selected ? 2.5 : 1,
                  color: selected
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outlineVariant,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  if (mode != ThemeMode.dark)
                    Expanded(child: _MiniScreen(scheme: light)),
                  if (mode != ThemeMode.light)
                    Expanded(child: _MiniScreen(scheme: dark)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A few bars standing for a screen, in the colours of [scheme].
class _MiniScreen extends StatelessWidget {
  const _MiniScreen({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: scheme.surface,
    child: Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (final (width, color) in [
            (26.0, scheme.primary),
            (40.0, scheme.onSurface.withValues(alpha: 0.55)),
            (32.0, scheme.onSurface.withValues(alpha: 0.25)),
          ])
            Container(
              width: width,
              height: 7,
              margin: const EdgeInsets.symmetric(vertical: 3),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    ),
  );
}
