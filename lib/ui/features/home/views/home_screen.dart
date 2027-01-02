import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../plan/plan_gate.dart';
import '../../../../data/repositories/journey_repository.dart';
import '../../../../data/services/reminder_service.dart';
import '../../../../data/services/surface_service.dart';
import '../../cutback/views/mission_tile.dart';
import 'guard_strip.dart';
import '../../pet/view_models/pet_view_model.dart';
import '../../pet/views/journey_texts.dart';
import '../../pet/views/reward_celebration.dart';
import '../../../core/launch_inbox.dart';
import '../../../core/fx.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/bill_actions.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/notice_repository.dart';
import '../../../../data/services/speech_service.dart';

import '../../../../domain/models/bill.dart';
import '../../../../domain/models/journey.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/lunar.dart';
import '../../../../domain/models/quick_command.dart';
import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/scene_glass.dart';
import '../../../core/widgets/scene_things.dart';
import '../../../core/widgets/centered_message.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/event_text.dart';
import '../../../core/widgets/expense_category.dart';
import '../../../core/widgets/expense_sheet.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../chat/view_models/chat_view_model.dart';
import '../../chat/views/chat_history_screen.dart';
import '../../chat/views/chat_panel.dart';
import '../../chat/views/command_list.dart';
import '../../chat/views/voice_screen.dart';
import '../../memory/memories_sheet.dart';
import '../../settings/view_models/settings_view_model.dart';
import '../../plan/view_models/plan_view_model.dart';
import '../../plan/views/credit_views.dart';
import '../view_models/home_view_model.dart';
import 'home_hud.dart';
import 'item_sheet.dart';
import 'today_item_tile.dart';

/// Today and the conversation with the companion, on one screen.
///
/// It opens on today: the companion's world, what was spent, and the
/// list. The message box at the bottom is always there; writing in it, or
/// swiping it up, turns the screen into the chat, where today shrinks to a
/// strip of open items above the conversation.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.viewModel,
    required this.settings,
    required this.chat,
    this.plan,
  });

  /// The free trial, for the quiet line shown on its last day.
  final PlanViewModel? plan;

  final HomeViewModel viewModel;
  final SettingsViewModel settings;
  final ChatViewModel chat;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _isChat = false;

  /// The item added a moment ago, which is lit up.
  int? _highlighted;

  /// Whether the finished items are unfolded. They start folded away, so
  /// the list shows what is still to do.
  bool _showsDone = false;
  Timer? _highlightTimer;

  /// Whether the scene has been scrolled away from under the status bar.
  final _isScenePassed = ValueNotifier(false);
  final _scene = GlobalKey();

  bool _onScroll(ScrollNotification scroll) {
    if (scroll.metrics.axis != Axis.vertical) return false;
    // Scrolled far enough, the scene is not even built.
    final height = _scene.currentContext?.size?.height;
    _isScenePassed.value =
        height == null ||
        scroll.metrics.pixels > height - MediaQuery.viewPaddingOf(context).top;
    return false;
  }

  HomeViewModel get viewModel => widget.viewModel;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    _launches = context.read<LaunchInbox?>()?..addListener(_onLaunch);
    // The app may have been opened by a widget's button.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onLaunch());
  }

  LaunchInbox? _launches;

  /// Opens what a button outside the app asked for.
  void _onLaunch() {
    if (!mounted) return;
    switch (_launches?.take()) {
      case LaunchAction.expense:
        _addExpense(context);
      case LaunchAction.todo:
        _openSheet(context);
      case LaunchAction.voice:
        _talk();
      case LaunchAction.note:
        _focus.requestFocus();
      case null:
    }
  }

  @override
  void dispose() {
    _launches?.removeListener(_onLaunch);
    _focus
      ..removeListener(_onFocus)
      ..dispose();
    _input.dispose();
    _highlightTimer?.cancel();
    _isScenePassed.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus) _setChat(true);
  }

  void _setChat(bool isChat) {
    if (!isChat) _focus.unfocus();
    if (isChat == _isChat) return;
    isChat ? Fx.next() : Fx.back();
    // A chat that is over makes room for a new one.
    if (isChat) widget.chat.refresh();
    setState(() => _isChat = isChat);
  }

  void _send() {
    final text = _input.text;
    if (text.trim().isEmpty || widget.chat.isThinking) return;
    if (!mayAdd(context)) return;
    _input.clear();
    _setChat(true);
    widget.chat.send(text);
  }

  /// Begins a line with the sign of [command], for the user to finish.
  void _startCommand(QuickCommand command) {
    _input.text = '${quickSign(command)} ';
    _focus.requestFocus();
  }

  /// Opens the screen where the companion listens; what is said there is
  /// sent by itself, so coming back lands in the conversation.
  Future<void> _talk() async {
    _focus.unfocus();
    final hasSent = await Navigator.of(context).push<bool>(
      PageRouteBuilder(
        opaque: true,
        transitionDuration: AppMotion.standard,
        reverseTransitionDuration: AppMotion.quick,
        pageBuilder: (context, _, _) => VoiceScreen(
          chat: widget.chat,
          companionName: widget.settings.companionName,
        ),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    if (mounted && (hasSent ?? false)) _setChat(true);
  }

  @override
  Widget build(BuildContext context) {
    final isTwoPane = WideLayout.isTwoPane(context);
    return PopScope(
      // Back leaves the chat before it leaves the app.
      canPop: !_isChat,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setChat(false);
      },
      child: Scaffold(
        // Side by side, only the column being typed in makes room for the
        // keyboard; the scene keeps its height.
        resizeToAvoidBottomInset: !isTwoPane,
        body: SafeArea(
          // The scene goes up behind the status bar where it leads the page.
          top: isTwoPane,
          child: ListenableBuilder(
            listenable: Listenable.merge([
              viewModel,
              widget.settings,
              widget.chat,
            ]),
            builder: (context, _) {
              final name = widget.settings.companionName;
              final page = Column(
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 340),
                      reverseDuration: AppMotion.quick,
                      switchInCurve: AppMotion.enter,
                      switchOutCurve: AppMotion.exit,
                      // The chat rises from the message box it grew out
                      // of; today settles back from a little further away.
                      transitionBuilder: (child, animation) {
                        final isChat = child.key == const ValueKey('chat');
                        return FadeTransition(
                          opacity: animation,
                          child: isChat
                              ? SlideTransition(
                                  position: Tween(
                                    begin: const Offset(0, 0.10),
                                    end: Offset.zero,
                                  ).animate(animation),
                                  child: child,
                                )
                              : ScaleTransition(
                                  scale: Tween(
                                    begin: 0.96,
                                    end: 1.0,
                                  ).animate(animation),
                                  child: child,
                                ),
                        );
                      },
                      child: _isChat
                          ? SafeArea(
                              key: const ValueKey('chat'),
                              bottom: false,
                              child: ContentWidth(
                                child: _ChatMode(
                                  viewModel: viewModel,
                                  chat: widget.chat,
                                  companionName: name,
                                  onBack: () => _setChat(false),
                                  onCommand: _startCommand,
                                ),
                              ),
                            )
                          : _today(context, hasScene: !isTwoPane),
                    ),
                  ),
                  ContentWidth(
                    child: _Composer(
                      isChat: _isChat,
                      controller: _input,
                      focusNode: _focus,
                      hint: AppLocalizations.of(context).chatHintSigns,
                      isBusy: widget.chat.isThinking,
                      onSend: _send,
                      onSwipeUp: () => _setChat(true),
                      onAddItem: () => _openSheet(context),
                      onAddAlarm: () => _openSheet(context, asAlarm: true),
                      onAddExpense: () => _addExpense(context),
                      onScanBill: () => _addExpense(context, scan: true),
                      // No microphone where the phone cannot listen.
                      onTalk:
                          Provider.of<SpeechService?>(context, listen: false) ==
                              null
                          ? null
                          : _talk,
                    ),
                  ),
                ],
              );
              return CelebrationOverlay(
                cheers: viewModel.celebrations,
                level: viewModel.level.level,
                child: Column(
                  children: [
                    // A gift earned is announced here, where the user
                    // lands, with what it is for.
                    RewardWatcher(
                      cheers: viewModel.celebrations,
                      companionName: name,
                      onOpenPet: () => context.push(Routes.pet),
                    ),
                    Expanded(
                      child: isTwoPane
                          ? AnnotatedRegion<SystemUiOverlayStyle>(
                              value: statusBarStyle(
                                context,
                                isOverScene: false,
                              ),
                              child: TwoPane(
                                // The companion stays in sight, in the chat
                                // as well.
                                start: Padding(
                                  padding: sceneCardMargin,
                                  child: _buildScene(context, isCard: true),
                                ),
                                end: Padding(
                                  padding: EdgeInsets.only(
                                    bottom: MediaQuery.viewInsetsOf(
                                      context,
                                    ).bottom,
                                  ),
                                  child: page,
                                ),
                              ),
                            )
                          : _underStatusBar(page),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Covers the status bar once the list has come up to it.
  Widget _underStatusBar(Widget page) => ValueListenableBuilder(
    valueListenable: _isScenePassed,
    child: page,
    builder: (context, isPassed, page) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarStyle(context, isOverScene: !_isChat && !isPassed),
      child: Stack(
        children: [
          Positioned.fill(child: page!),
          if (!_isChat && isPassed)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: MediaQuery.viewPaddingOf(context).top,
              child: PaintedStrip(),
            ),
        ],
      ),
    ),
  );

  /// Opens the calendar; what was added there shows when coming back.
  Future<void> _openCalendar() async {
    await context.push(Routes.calendar);
    if (mounted) await viewModel.load();
  }

  /// The companion's world with the greeting on its sky.
  Widget _buildScene(BuildContext context, {bool isCard = false}) {
    final l10n = AppLocalizations.of(context);
    final phase = DayPhase.at(viewModel.today);
    final name = widget.settings.companionName;
    final journey = context.watch<JourneyRepository?>()?.journey;
    final now = DateTime.now();
    final journeyText = journey == null
        ? null
        : journeyLine(
            l10n,
            MaterialLocalizations.of(context),
            journey,
            now,
            name,
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          );
    return HomeScene(
      isCard: isCard,
      topInset: isCard ? 0 : MediaQuery.viewPaddingOf(context).top,
      header: _TopBar(
        today: viewModel.today,
        phase: phase,
        onOpenWallet: () => _openNotebook(Routes.wallet),
        showsLunar: widget.settings.showsLunarFor(l10n.localeName),
      ),
      phase: phase,
      mood: viewModel.mood,
      garden: viewModel.garden,
      pet: context.watch<PetViewModel?>()?.pet,
      level: viewModel.level,
      cheers: viewModel.celebrations,
      onOpenGarden: () => context.push(Routes.garden),
      onOpenPet: () => context.push(Routes.pet),
      petLabel: l10n.petOpen(name),
      petNews: journeyText,
      petIcon: switch (journey?.statusAt(now)) {
        JourneyStatus.away => LucideIcons.mountain_snow,
        JourneyStatus.back => LucideIcons.book_open_text,
        JourneyStatus.home || null => LucideIcons.house,
      },
      eventLine: switch (viewModel.upcoming.firstOrNull) {
        final upcoming? => upcomingLine(l10n, upcoming),
        null => null,
      },
    );
  }

  Widget _today(BuildContext context, {required bool hasScene}) {
    final below = [
      if (widget.plan case final plan?)
        SliverToBoxAdapter(child: _PlanHint(plan: plan)),
      SliverToBoxAdapter(
        child: GuardStrip(onOpen: () => context.push(Routes.apps)),
      ),
      SliverToBoxAdapter(
        child: MissionTile(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            0,
          ),
          onOpen: () => context.push(Routes.cutback),
        ),
      ),
      SliverToBoxAdapter(
        child: Entrance(
          delay: AppMotion.stagger,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm + AppSpacing.xs,
              AppSpacing.md,
              0,
            ),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 148),
                    child: _FocusButton(
                      label: AppLocalizations.of(context).focusTitle,
                      onPressed: () => context.push(Routes.focus),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _SpendingRow(
                      spent: viewModel.spentToday,
                      onOpen: () => _openNotebook(Routes.spending),
                      onAdd: () => _addExpense(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      ..._listSlivers(context),
      const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.md)),
    ];
    return NotificationListener<ScrollNotification>(
      key: const ValueKey('today'),
      onNotification: _onScroll,
      // The list keeps to the middle of a wide window; the scene does not.
      child: LayoutBuilder(
        builder: (context, box) => CustomScrollView(
          // Pulled down, there would be a gap over the scene.
          physics: hasScene ? const ClampingScrollPhysics() : null,
          slivers: [
            if (hasScene)
              SliverToBoxAdapter(
                child: KeyedSubtree(key: _scene, child: _buildScene(context)),
              ),
            SliverPadding(
              padding: EdgeInsets.symmetric(
                horizontal: math.max(
                  0,
                  (box.maxWidth - WideLayout.readingWidth) / 2,
                ),
              ),
              sliver: SliverMainAxisGroup(slivers: below),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _listSlivers(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (viewModel.isLoading) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (viewModel.hasError) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: CenteredMessage(
            title: l10n.loadError,
            action: TextButton(
              onPressed: viewModel.load,
              child: Text(l10n.retry),
            ),
          ),
        ),
      ];
    }
    final theme = Theme.of(context);
    // "Today" with its plus next to it, and the calendar at the far end.
    final header = SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.md,
          0,
        ),
        child: Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Flexible(
                    child: Text(
                      l10n.sectionToday,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (viewModel.total > 0) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '${viewModel.doneCount}/${viewModel.total}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                  const SizedBox(width: AppSpacing.xs),
                  IconButton(
                    tooltip: l10n.addItem,
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(LucideIcons.plus),
                    onPressed: () => _openSheet(context),
                  ),
                ],
              ),
            ),
            // With long words or large letters it shrinks instead of
            // running out of a narrow screen.
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: MediaQuery.sizeOf(context).width * 0.5,
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    // How the day went: the paused apps first.
                    IconButton(
                      key: const ValueKey('home-summary'),
                      tooltip: l10n.summaryTitle,
                      icon: const Icon(LucideIcons.chart_line),
                      onPressed: () => context.push(Routes.summary),
                    ),
                    TextButton.icon(
                      icon: const Icon(LucideIcons.calendar_days, size: 20),
                      label: Text(l10n.calendarTitle),
                      onPressed: _openCalendar,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    if (viewModel.items.isEmpty) {
      return [
        header,
        SliverToBoxAdapter(
          child: Entrance(
            delay: AppMotion.stagger * 3,
            child: Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xl),
              child: CenteredMessage(
                title: l10n.emptyTodayTitle,
                body: l10n.emptyTodayBody,
              ),
            ),
          ),
        ),
      ];
    }
    final allUntimed = viewModel.untimed;
    final timed = [
      for (final item in viewModel.timed)
        if (!item.isDone) item,
    ];
    final untimed = [
      for (final item in allUntimed)
        if (!item.isDone) item,
    ];
    final done = [
      for (final item in viewModel.items)
        if (item.isDone) item,
    ];
    Widget tile(TodayItem item) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: _JustAdded(
        isOn: item.task.id == _highlighted,
        child: TodayItemTile(
          item: item,
          onToggle: () => _toggle(context, item),
          onEdit: () => _openSheet(context, item: item),
          onDelete: () => _delete(context, item),
        ),
      ),
    );
    return [
      header,
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        sliver: SliverList.builder(
          itemCount: timed.length,
          itemBuilder: (context, index) => KeyedSubtree(
            key: ValueKey(timed[index].task.id),
            child: tile(timed[index]),
          ),
        ),
      ),
      // Only what has no time can be dragged: the clock orders the rest.
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        sliver: SliverReorderableList(
          itemCount: untimed.length,
          onReorder: (from, to) {
            HapticFeedback.selectionClick();
            // The finished ones are folded away but keep their places, so
            // the positions are those among every item without a time.
            viewModel.reorder(
              allUntimed.indexOf(untimed[from]),
              to >= untimed.length
                  ? allUntimed.indexOf(untimed.last) + 1
                  : allUntimed.indexOf(untimed[to]),
            );
          },
          proxyDecorator: (child, _, animation) => ScaleTransition(
            scale: Tween(begin: 1.0, end: 1.03).animate(animation),
            child: child,
          ),
          itemBuilder: (context, index) => ReorderableDelayedDragStartListener(
            key: ValueKey(untimed[index].task.id),
            index: index,
            child: tile(untimed[index]),
          ),
        ),
      ),
      if (done.isNotEmpty)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: _DoneGroup(
              title: l10n.todayDone,
              count: done.length,
              isOpen: _showsDone,
              onToggle: () {
                Fx.tap();
                setState(() => _showsDone = !_showsDone);
              },
              children: [for (final item in done) tile(item)],
            ),
          ),
        ),
    ];
  }

  /// Lights up the item just added for a moment, so the eye finds it.
  void _highlight(int taskId) {
    _highlightTimer?.cancel();
    setState(() => _highlighted = taskId);
    _highlightTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _highlighted = null);
    });
  }

  static DateTime _tomorrow() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  /// Opens the sheet to add an item, or to edit [item].
  /// The payment of a bill goes to what was spent, so say so.
  Future<void> _toggle(BuildContext context, TodayItem item) async {
    final toast = AppToast.of(context);
    final l10n = AppLocalizations.of(context);
    final isPayment = !item.isDone && await _billOf(item) != null;
    await viewModel.toggle(item);
    if (isPayment) {
      toast.show(
        l10n.quickAddedSpending,
        tone: ToastTone.good,
        icon: LucideIcons.banknote,
      );
    }
  }

  /// The bill [item] is a payment of, while it still comes back.
  Future<Bill?> _billOf(TodayItem item) async => switch (item.task.billId) {
    final billId? => await viewModel.bills?.find(billId),
    null => null,
  };

  Future<void> _openSheet(
    BuildContext context, {
    TodayItem? item,
    bool asAlarm = false,
  }) async {
    if (item == null && !mayAdd(context)) return;
    if (item != null) {
      final bill = await _billOf(item);
      if (!context.mounted) return;
      if (bill != null) {
        return openBill(
          context,
          bills: viewModel.bills!,
          bill: bill,
          due: item.task.dueDate ?? viewModel.today,
          today: viewModel.today,
          reload: viewModel.load,
          task: item.task,
          deleteTask: () => _deleteOne(context, item),
        );
      }
    }
    final result = await showModalBottomSheet<ItemSheetResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ItemSheet(initial: item?.task, startsAsAlarm: asAlarm),
    );
    if (!context.mounted) return;
    if (item == null) {
      if (result is! SaveItem) return;
      final known = {for (final item in viewModel.items) item.task.id};
      await viewModel.add(
        result.title,
        result.kind,
        reminderMinutes: result.reminderMinutes,
        icon: result.icon,
        schedule: result.schedule,
        dueDate: result.dueDate,
      );
      if (result.reminderMinutes != null && context.mounted) {
        await _warnIfSilent(context);
      }
      final due = result.dueDate;
      if (due != null && !due.isBefore(_tomorrow()) && context.mounted) {
        // It waits out of sight until its day, so say where it went.
        final l10n = AppLocalizations.of(context);
        AppToast.of(context).show(
          l10n.chatActionEvent(DateFormat.MMMEd(l10n.localeName).format(due)),
          tone: ToastTone.good,
          icon: LucideIcons.calendar_check,
        );
      }
      final added = viewModel.items
          .where((item) => !known.contains(item.task.id))
          .firstOrNull;
      if (added != null && mounted) _highlight(added.task.id);
      return;
    }
    switch (result) {
      case SaveItem():
        await viewModel.edit(
          item,
          title: result.title,
          kind: result.kind,
          reminderMinutes: result.reminderMinutes,
          icon: result.icon,
          schedule: result.schedule,
          dueDate: result.dueDate,
        );
        if (result.reminderMinutes != null && context.mounted) {
          await _warnIfSilent(context);
        }
      case DeleteItem():
        await _delete(context, item);
      case null:
    }
  }

  /// Opens the notebook at [route]; what was spent may have changed by the
  /// time the user comes back.
  Future<void> _openNotebook(String route) async {
    await context.push(route);
    await viewModel.load();
  }

  /// Notes an expense; with [scan] it starts from a photo of the bill.
  Future<void> _addExpense(BuildContext context, {bool scan = false}) async {
    if (!mayAdd(context)) return;
    final result = await showExpenseSheet(
      context,
      today: viewModel.today,
      scansFirst: scan,
    );
    if (result is SaveExpense) {
      await viewModel.addExpense(
        amount: result.amount,
        note: result.note,
        category: result.category,
        day: result.day,
        photoPath: result.photoPath,
        minutes: result.minutes,
        cycle: result.cycle,
      );
      if (result.cycle case final cycle? when context.mounted) {
        showNextPayment(
          context,
          Bill(
            id: 0,
            name: result.note,
            amount: result.amount,
            cycle: cycle,
            firstDay: result.day,
          ),
          viewModel.today,
        );
      }
    }
  }

  /// One payment of a bill may go alone or with all that are to come.
  Future<void> _delete(BuildContext context, TodayItem item) async {
    final bill = await _billOf(item);
    if (!context.mounted) return;
    if (bill != null) {
      final which = await askBillDelete(context);
      if (which == null || !context.mounted) return;
      if (which == BillDelete.all) {
        return stopBill(
          context,
          bills: viewModel.bills!,
          bill: bill,
          reload: viewModel.load,
        );
      }
    }
    await _deleteOne(context, item);
  }

  /// Deleted at once, with a way back, as everywhere in the app.
  Future<void> _deleteOne(BuildContext context, TodayItem item) async {
    final toast = AppToast.of(context);
    final l10n = AppLocalizations.of(context);
    await viewModel.delete(item);
    toast.show(
      l10n.itemDeleted,
      icon: LucideIcons.trash,
      actionLabel: l10n.undo,
      onAction: () => viewModel.restore(item),
    );
  }
}

/// The finished items, folded into one quiet line until it is tapped.
class _DoneGroup extends StatelessWidget {
  const _DoneGroup({
    required this.title,
    required this.count,
    required this.isOpen,
    required this.onToggle,
    required this.children,
  });

  final String title;
  final int count;
  final bool isOpen;
  final VoidCallback onToggle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soft = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: isOpen,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.small),
            onTap: onToggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: kMinInteractiveDimension,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(LucideIcons.circle_check, size: 18, color: soft),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      title,
                      style: theme.textTheme.labelLarge?.copyWith(color: soft),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      '$count',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: soft,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const Spacer(),
                    AnimatedRotation(
                      turns: isOpen ? 0.5 : 0,
                      duration: AppMotion.brisk,
                      child: Icon(
                        LucideIcons.chevron_down,
                        size: 22,
                        color: soft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedSize(
          duration: AppMotion.brisk,
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: isOpen
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

/// Lights [child] up while [isOn]: a soft glow in the lead colour that
/// beats twice and a small swell, then it is as before.
class _JustAdded extends StatelessWidget {
  const _JustAdded({required this.isOn, required this.child});

  final bool isOn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return TweenAnimationBuilder<double>(
      tween: Tween(end: isOn ? 1 : 0),
      duration: isOn ? const Duration(milliseconds: 1500) : AppMotion.quick,
      child: child,
      builder: (context, value, child) {
        if (value == 0) return child!;
        // Two beats over the time it is on, fading out when it goes off.
        final beat = isOn
            ? (0.5 - 0.5 * math.cos(value * 4 * math.pi)) * (1 - value * 0.4)
            : value;
        return Transform.scale(
          scale: 1 + 0.02 * beat,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppRadius.card),
              boxShadow: [
                BoxShadow(
                  color: color.withValues(alpha: 0.45 * beat),
                  blurRadius: 18 * beat,
                  spreadRadius: 1.5 * beat,
                ),
              ],
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.today,
    required this.phase,
    required this.onOpenWallet,
    required this.showsLunar,
  });

  /// Whether the lunar date stands next to the date.
  final bool showsLunar;
  final DateTime today;
  final DayPhase phase;

  /// Opens the photos of documents the user keeps at hand.
  final VoidCallback onOpenWallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final String? lunar;
    if (showsLunar) {
      final date = lunarDate(today);
      lunar = l10n.lunarDate(
        date.day,
        date.isLeapMonth ? l10n.lunarLeapMonth(date.month) : '${date.month}',
      );
    } else {
      lunar = null;
    }
    final greeting = switch (phase) {
      DayPhase.morning => l10n.greetingMorning,
      DayPhase.day => l10n.greetingDay,
      DayPhase.evening || DayPhase.night => l10n.greetingEvening,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        AppSpacing.md + AppSpacing.xs,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Smaller rather than cut off in a narrow column.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    greeting,
                    maxLines: 1,
                    style: theme.textTheme.titleLarge?.copyWith(
                      // Painted with a brush, like the sky it is on. What
                      // it has no letters for is in the usual ones.
                      fontFamily: 'Pacifico',
                      fontFamilyFallback: const ['Nunito'],
                      fontWeight: FontWeight.w400,
                      fontSize: 23,
                      height: 1.6,
                      color: onSceneInk,
                      shadows: onSceneShadows,
                    ),
                  ),
                ),
                Text(
                  [
                    MaterialLocalizations.of(context).formatMediumDate(today),
                    ?lunar,
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: onSceneInk,
                    fontWeight: FontWeight.w800,
                    shadows: onSceneShadows,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          SceneGlass(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  GlassIconButton(
                    tooltip: l10n.noticesTitle,
                    onPressed: () => context.push(Routes.notices),
                    child: Badge(
                      isLabelVisible:
                          (context.watch<NoticeRepository?>()?.unread ?? 0) > 0,
                      smallSize: 9,
                      child: const ThingImage('icon_bell', size: 28),
                    ),
                  ),
                  GlassIconButton(
                    tooltip: l10n.walletScreenTitle,
                    onPressed: onOpenWallet,
                    child: const ThingImage('icon_wallet', size: 29),
                  ),
                  GlassIconButton(
                    tooltip: l10n.settingsTitle,
                    onPressed: () => context.push(Routes.settings),
                    child: const ThingImage('icon_gear', size: 30),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The way into a focus session: a painted tile with a timer ring that has a
/// leaf growing in it, so it is the first thing seen under the scene.
class _FocusButton extends StatelessWidget {
  const _FocusButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.card),
        color: AppColors.lead,
        image: AppPaint.lead,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Fx.tap();
            onPressed();
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.sm,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox.square(
                  dimension: 36,
                  child: CustomPaint(
                    painter: _FocusRingPainter(),
                    child: Icon(
                      LucideIcons.leaf,
                      size: 18,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A timer ring three quarters run, with a bright dot where it stands.
class _FocusRingPainter extends CustomPainter {
  const _FocusRingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 2.5;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(centre, radius, Paint()..color = const Color(0x33FFFFFF));
    canvas.drawCircle(centre, radius, stroke..color = const Color(0x4DFFFFFF));
    const start = -1.5708;
    const sweep = 4.7124;
    canvas.drawArc(
      Rect.fromCircle(center: centre, radius: radius),
      start,
      sweep,
      false,
      stroke..color = Colors.white,
    );
    canvas.drawCircle(
      centre + Offset.fromDirection(start + sweep, radius),
      3.2,
      Paint()..color = const Color(0xFFFFD977),
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter old) => false;
}

/// What was spent today, in one slim row: a tap opens the month, the plus
/// notes a new expense.
class _SpendingRow extends StatelessWidget {
  const _SpendingRow({
    required this.spent,
    required this.onOpen,
    required this.onAdd,
  });

  final double spent;
  final VoidCallback onOpen;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surfaceContainer,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.xs,
            AppSpacing.xs,
            AppSpacing.xs,
          ),
          child: Row(
            children: [
              // No picture in front: beside the focus button the words
              // need the room.
              Expanded(
                child: Text(
                  l10n.spendingToday,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              // A very long sum shrinks; the words keep the rest.
              ConstrainedBox(
                constraints: BoxConstraints(
                  // What the focus button at its widest, the plus and the
                  // margins leave on a narrow screen.
                  maxWidth: math.max(
                    48,
                    math.min(160, MediaQuery.sizeOf(context).width - 264),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    formatMoney(spent, l10n.localeName, currencyOf(context)),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.spendingAdd,
                icon: const Icon(LucideIcons.plus),
                onPressed: onAdd,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The chat with the companion: who it is and how today stands on top,
/// today's open items as a strip, then the conversation.
class _ChatMode extends StatelessWidget {
  const _ChatMode({
    required this.viewModel,
    required this.chat,
    required this.companionName,
    required this.onBack,
    required this.onCommand,
  });

  final HomeViewModel viewModel;
  final ChatViewModel chat;
  final String companionName;
  final VoidCallback onBack;
  final ValueChanged<QuickCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final level = viewModel.level;
    final plant = viewModel.plant;
    return Column(
      children: [
        // A swipe down on the header goes back to today, like the swipe up
        // on the message box that leads here.
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onVerticalDragEnd: (details) {
            if ((details.primaryVelocity ?? 0) > 200) onBack();
          },
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.chatBack,
                  icon: const Icon(LucideIcons.chevron_down),
                  onPressed: onBack,
                ),
                SizedBox(
                  width: 76,
                  height: 76,
                  child: Align(
                    alignment: Alignment.bottomCenter,
                    child: CompanionCharacter(
                      mood: viewModel.mood,
                      size: 66,
                      growth: plant.growth,
                      isBloomed: plant.isBloomed,
                      flower: plant.kind,
                      cheers: viewModel.celebrations,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        companionName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        '${l10n.levelShort(level.level)} · '
                        '${rankName(l10n, level)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                if (chat.hasAssistant) const CreditPill(),
                PopupMenuButton<VoidCallback>(
                  icon: const Icon(LucideIcons.ellipsis_vertical),
                  tooltip: l10n.chatMenu,
                  onSelected: (open) => open(),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              ChatHistoryScreen(chats: chat.oldChats()),
                        ),
                      ),
                      child: Text(l10n.chatHistory),
                    ),
                    PopupMenuItem(
                      value: () => showMemoriesSheet(
                        context,
                        companionName: companionName,
                      ),
                      child: Text(l10n.memoriesTitle(companionName)),
                    ),
                    PopupMenuItem(
                      value: () => context.push(Routes.settings),
                      child: Text(l10n.chatSettings),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ChatPanel(
            viewModel: chat,
            companionName: companionName,
            onCommand: onCommand,
          ),
        ),
      ],
    );
  }
}

/// The message box, built like the ones people know from chat assistants:
/// the words on top with room to grow, and under them one quiet row with
/// what else can be done on the left (in the chat) and speaking and sending
/// on the right.
class _Composer extends StatefulWidget {
  const _Composer({
    required this.isChat,
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.isBusy,
    required this.onSend,
    required this.onSwipeUp,
    required this.onAddItem,
    required this.onAddAlarm,
    required this.onAddExpense,
    required this.onScanBill,
    required this.onTalk,
  });

  /// Whether the chat is open. Only there are the shortcuts offered: today
  /// has its own buttons for the same things.
  final bool isChat;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;

  /// Whether an answer is on its way, so nothing new can be sent yet.
  final bool isBusy;
  final VoidCallback onSend;
  final VoidCallback onSwipeUp;

  /// Shortcuts for doing by hand what could also be asked for.
  final VoidCallback onAddItem;
  final VoidCallback onAddAlarm;
  final VoidCallback onAddExpense;
  final VoidCallback onScanBill;

  /// Opens the screen for talking, or null where the phone cannot listen.
  final VoidCallback? onTalk;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  /// Whether the shortcuts are laid open above the text.
  bool _showsShortcuts = false;

  TextEditingController get controller => widget.controller;
  bool get isBusy => widget.isBusy;
  VoidCallback get onSend => widget.onSend;

  @override
  void didUpdateWidget(_Composer old) {
    super.didUpdateWidget(old);
    if (!widget.isChat) _showsShortcuts = false;
  }

  /// The sign being typed where the cursor is: "@sp".
  static final _typedSign = RegExp(r'(?:^|(?<=\s))[@＠]\S*$');

  RegExpMatch? _signAt(TextEditingValue value) {
    final cursor = value.selection.isValid
        ? value.selection.baseOffset
        : value.text.length;
    return _typedSign.firstMatch(value.text.substring(0, cursor));
  }

  /// Puts the sign of [command] where one is being typed.
  void _complete(QuickCommand command) {
    final value = controller.value;
    final typed = _signAt(value);
    if (typed == null) return;
    final sign = '${quickSign(command)} ';
    controller.value = TextEditingValue(
      text: value.text.replaceRange(typed.start, typed.end, sign),
      selection: TextSelection.collapsed(offset: typed.start + sign.length),
    );
  }

  /// Types the "@" that brings up the list.
  void _startSign() {
    final text = controller.text;
    final needsSpace = text.isNotEmpty && !text.endsWith(' ');
    controller.text = '$text${needsSpace ? ' ' : ''}@';
    widget.focusNode.requestFocus();
  }

  void _run(VoidCallback action) {
    setState(() => _showsShortcuts = false);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final focusNode = widget.focusNode;
    final hint = widget.hint;
    final onSwipeUp = widget.onSwipeUp;
    return GestureDetector(
      onVerticalDragEnd: (details) {
        if ((details.primaryVelocity ?? 0) < -200) onSwipeUp();
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.md,
          AppSpacing.sm + AppSpacing.xs,
        ),
        child: Material(
          color: scheme.surfaceContainer,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
              AppSpacing.xs,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The shortcuts open inside the box, above the text, so
                // nothing is laid over what is being typed.
                AnimatedSize(
                  duration: AppMotion.standard,
                  curve: AppMotion.enter,
                  alignment: Alignment.topCenter,
                  child: _showsShortcuts
                      ? Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.xs,
                            AppSpacing.xs,
                            AppSpacing.xs,
                            0,
                          ),
                          child: Row(
                            children: [
                              for (final (icon, color, label, action) in [
                                (
                                  LucideIcons.circle_check_big,
                                  AppColors.green,
                                  l10n.kindTodo,
                                  widget.onAddItem,
                                ),
                                (
                                  LucideIcons.alarm_clock_plus,
                                  AppColors.sky,
                                  l10n.alarmChip,
                                  widget.onAddAlarm,
                                ),
                                (
                                  LucideIcons.banknote,
                                  AppColors.amber,
                                  l10n.spendingAdd,
                                  widget.onAddExpense,
                                ),
                                (
                                  LucideIcons.scan_text,
                                  AppColors.violet,
                                  l10n.expenseScan,
                                  widget.onScanBill,
                                ),
                              ])
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.xs,
                                    ),
                                    child: _Shortcut(
                                      icon: icon,
                                      color: color,
                                      label: label,
                                      onPressed: () => _run(action),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                if (widget.isChat)
                  ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) {
                      final typed = _signAt(controller.value)?.group(0);
                      final commands = typed == null
                          ? const <QuickCommand>[]
                          : quickCommandsFor(typed);
                      if (commands.isEmpty) return const SizedBox.shrink();
                      // Room is scarce over an open keyboard.
                      return ConstrainedBox(
                        constraints: const BoxConstraints(maxHeight: 200),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xs,
                          ),
                          child: CommandList(
                            commands: commands,
                            onPick: _complete,
                          ),
                        ),
                      );
                    },
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + AppSpacing.xs,
                  ),
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    minLines: 1,
                    maxLines: 5,
                    // As much as the server takes in one message.
                    maxLength: ChatViewModel.maxMessageLength,
                    buildCounter:
                        (
                          _, {
                          required currentLength,
                          required isFocused,
                          required maxLength,
                        }) => null,
                    textCapitalization: TextCapitalization.sentences,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.3),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintMaxLines: 1,
                      filled: false,
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.only(
                        top: AppSpacing.sm + 2,
                        bottom: AppSpacing.xs,
                      ),
                    ),
                  ),
                ),
                Row(
                  children: [
                    if (widget.isChat)
                      IconButton(
                        tooltip: l10n.composerShortcuts,
                        onPressed: () =>
                            setState(() => _showsShortcuts = !_showsShortcuts),
                        style: IconButton.styleFrom(
                          backgroundColor: _showsShortcuts
                              ? scheme.primaryContainer
                              : null,
                        ),
                        // The plus turns into a cross while they are open.
                        icon: AnimatedRotation(
                          turns: _showsShortcuts ? 0.125 : 0,
                          duration: AppMotion.standard,
                          curve: AppMotion.enter,
                          child: const Icon(LucideIcons.plus),
                        ),
                      ),
                    if (widget.isChat)
                      IconButton(
                        key: const ValueKey('chat-signs'),
                        tooltip: l10n.chatSigns,
                        onPressed: _startSign,
                        icon: const Icon(LucideIcons.at_sign),
                      ),
                    const Spacer(),
                    if (widget.onTalk case final onTalk?)
                      IconButton(
                        tooltip: l10n.voiceStart,
                        onPressed: onTalk,
                        icon: const Icon(LucideIcons.audio_lines),
                      ),
                    const SizedBox(width: AppSpacing.xs),
                    ListenableBuilder(
                      listenable: controller,
                      builder: (context, _) {
                        final canSend =
                            controller.text.trim().isNotEmpty && !isBusy;
                        return Semantics(
                          button: true,
                          enabled: canSend,
                          label: l10n.chatSend,
                          child: SizedBox.square(
                            dimension: kMinInteractiveDimension,
                            child: Material(
                              type: MaterialType.transparency,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: canSend ? onSend : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.xs),
                                  // Ink, so the ripple shows on the disc.
                                  child: Ink(
                                    decoration: BoxDecoration(
                                      image: canSend ? AppPaint.lead : null,
                                      color: canSend
                                          ? AppColors.lead
                                          : scheme.outlineVariant,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      LucideIcons.arrow_up,
                                      color: canSend
                                          ? Colors.white
                                          : scheme.onSurfaceVariant,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One thing the plus offers: its picture in a bright disc of its own
/// colour, the name under it.
class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.color,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm + 2,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(icon, color: Colors.white, size: 22),
              ),
              const SizedBox(height: AppSpacing.xs + 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One quiet line on the last free day and after it; nothing before.
class _PlanHint extends StatelessWidget {
  const _PlanHint({required this.plan});

  final PlanViewModel plan;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: plan,
    builder: (context, _) {
      final l10n = AppLocalizations.of(context);
      final text = switch (plan.status) {
        PlanStatus.trial when plan.trialDaysLeft <= 1 => l10n.planTrialLeft(
          plan.trialDaysLeft,
        ),
        PlanStatus.expired => l10n.planTrialOver,
        _ => null,
      };
      if (text == null) return const SizedBox.shrink();
      return Align(
        child: TextButton(
          onPressed: () => context.push(Routes.plan),
          child: Text('$text · ${l10n.planSeePlans}'),
        ),
      );
    },
  );
}

/// Says so when a reminder was just saved but the app may not show
/// notifications: otherwise it would simply never ring.
Future<void> _warnIfSilent(BuildContext context) async {
  final reminders = context.read<ReminderService?>();
  if (reminders == null) return;
  final toast = AppToast.of(context);
  final message = AppLocalizations.of(context).reminderNoPermission;
  try {
    if (await reminders.requestPermission()) return;
  } on Exception catch (error) {
    debugPrint('Asking for notifications failed: $error');
    return;
  }
  toast.show(message, icon: LucideIcons.bell_off);
}
