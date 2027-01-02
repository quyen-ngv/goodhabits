import 'package:flutter/cupertino.dart' show CupertinoPicker;
import 'package:flutter/material.dart';
import '../../../core/fx.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../data/repositories/settings_repository.dart';
import '../../../../domain/models/alarm_mission.dart';
import '../../../../domain/models/day.dart';
import '../../../../domain/models/schedule.dart';
import '../../../../domain/models/task.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/mic_button.dart';
import '../../../core/widgets/task_icon.dart';
import '../../alarm/alarm_support.dart';
import '../../alarm/alarm_trial.dart';
import '../../alarm/views/mission_picker.dart';
import '../../alarm/views/mission_text.dart';
import 'package:provider/provider.dart';

/// What the user decided in an [ItemSheet].
sealed class ItemSheetResult {
  const ItemSheetResult();
}

/// Keep the item with these values.
class SaveItem extends ItemSheetResult {
  const SaveItem({
    required this.title,
    required this.kind,
    this.reminderMinutes,
    this.icon,
    this.schedule = const Schedule(),
    this.dueDate,
  });

  final String title;
  final TaskKind kind;

  /// The day a to-do is for, or null for one that is simply open.
  final DateTime? dueDate;

  /// The days the item is due on, and whether its time rings as an alarm.
  final Schedule schedule;

  /// Daily reminder time as minutes after midnight, or null for none.
  final int? reminderMinutes;
  final String? icon;
}

/// Remove the item that was being edited.
class DeleteItem extends ItemSheetResult {
  const DeleteItem();
}

/// Bottom sheet that adds to-dos and habits, or edits [initial].
///
/// Nothing in the sheet opens a dialog or takes the focus away, and the
/// time is chosen on a wheel inside the sheet.
///
/// Pops with an [ItemSheetResult], or with nothing when dismissed.
class ItemSheet extends StatefulWidget {
  const ItemSheet({
    super.key,
    this.initial,
    this.startsAsAlarm = false,
    this.day,
  });

  /// The day a new to-do starts out with, or null for one simply open.
  final DateTime? day;

  final Task? initial;

  /// Opens with the alarm on and its time to choose. An alarm needs no
  /// name.
  final bool startsAsAlarm;

  @override
  State<ItemSheet> createState() => _ItemSheetState();
}

/// The extra row the sheet shows under the chips.
enum _Panel { none, time, icon, days, day }

class _ItemSheetState extends State<ItemSheet> {
  static const _minuteStep = 5;

  late final _title = TextEditingController(text: widget.initial?.title);
  final _focus = FocusNode();
  late TaskKind _kind = widget.initial?.kind ?? TaskKind.todo;
  late String? _icon = widget.initial?.icon;
  late int? _reminderMinutes = widget.initial?.reminderMinutes;
  late Schedule _schedule = widget.initial?.schedule ?? const Schedule();
  late DateTime? _dueDate = widget.initial?.dueDate ?? widget.day;
  _Panel _panel = _Panel.none;

  bool get _isNew => widget.initial == null;

  @override
  void initState() {
    super.initState();
    if (widget.startsAsAlarm) {
      _schedule = _schedule.copyWith(isAlarm: true);
      _reminderMinutes ??= _nextHour;
      _panel = _Panel.time;
    }
  }

  /// The next full hour, the likeliest wish.
  static int get _nextHour => ((TimeOfDay.now().hour + 1) % 24) * 60;

  bool get _isAlarm => _schedule.isAlarm && _reminderMinutes != null;

  /// What it is saved as: an alarm may go without a name.
  String get _name {
    final title = _title.text.trim();
    return title.isEmpty && _isAlarm
        ? AppLocalizations.of(context).alarmChip
        : title;
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// What quiets this alarm: its own way, else the one from the settings.
  AlarmMission get _mission =>
      _schedule.mission ??
      context.read<SettingsRepository?>()?.alarmMission ??
      AlarmMission.standard;

  /// Asks how the alarm is turned off. Returns whether a way was chosen.
  Future<bool> _chooseMission() async {
    final settings = context.read<SettingsRepository?>();
    final choice = await showMissionPicker(
      context,
      initial: _mission,
      scanCode: _schedule.scanCode,
      title: _title.text.trim(),
    );
    if (choice == null || !mounted) return false;
    // The first way ever chosen is also the one new alarms start with.
    if (settings != null &&
        settings.alarmMission == null &&
        choice.mission != AlarmMission.scan) {
      await settings.setAlarmMission(choice.mission);
    }
    setState(
      () => _schedule = _schedule.withMission(
        choice.mission,
        scanCode: choice.scanCode,
      ),
    );
    return true;
  }

  Future<void> _setAlarm(bool isOn) async {
    setState(() {
      _schedule = _schedule.copyWith(isAlarm: isOn);
      // Only a time can ring, so the wheel opens with it.
      if (isOn && _reminderMinutes == null) {
        _reminderMinutes = _nextHour;
        _panel = _Panel.time;
      }
    });
    final settings = context.read<SettingsRepository?>();
    // The first alarm ever: ask how it should be turned off, so nobody
    // wakes up to a task they did not choose.
    if (isOn && settings != null && settings.alarmMission == null) {
      await _chooseMission();
    }
  }

  void _submit() {
    final title = _name;
    if (title.isEmpty) return;
    final result = SaveItem(
      title: title,
      kind: _kind,
      icon: _icon,
      reminderMinutes: _reminderMinutes,
      dueDate: _kind == TaskKind.todo ? _dueDate : null,
      // Days belong to habits, and only a time can ring.
      schedule: Schedule(
        weekdays: _kind == TaskKind.habit
            ? _schedule.weekdays
            : Schedule.everyDay,
        skipDays: _kind == TaskKind.habit ? _schedule.skipDays : const {},
        isAlarm: _isAlarm,
        mission: _schedule.mission,
        scanCode: _schedule.scanCode,
      ),
    );
    if (_isNew) Fx.pop();
    Navigator.of(context).pop(result);
  }

  void _toggle(_Panel panel) => setState(() {
    _panel = _panel == panel ? _Panel.none : panel;
    if (_panel == _Panel.time && _reminderMinutes == null) {
      _reminderMinutes = _nextHour;
    }
  });

  /// The chosen days in a few letters: "Every day", or "Mon, Wed, Fri".
  String _daysLabel(AppLocalizations l10n) {
    final days = _schedule.isEveryDay
        ? l10n.repeatEveryDay
        : [
            for (var weekday = 1; weekday <= 7; weekday++)
              if (_schedule.hasWeekday(weekday))
                // The first of January 2024 was a Monday.
                DateFormat.E(
                  l10n.localeName,
                ).format(DateTime(2024, 1, weekday)),
          ].join(', ');
    final today = dayKey(DateTime.now());
    final rests = _schedule.skipDays
        .where((day) => day.compareTo(today) >= 0)
        .length;
    return rests == 0 ? days : '$days · ${l10n.repeatRestCount(rests)}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final minutes = _reminderMinutes;
    const side = EdgeInsets.symmetric(horizontal: AppSpacing.md);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: side,
              child: Row(
                children: [
                  Semantics(
                    button: true,
                    label: l10n.iconLabel,
                    child: GestureDetector(
                      onTap: () => _toggle(_Panel.icon),
                      child: TaskIconBadge(
                        icon: _icon,
                        kind: _kind,
                        size: 48,
                        isSelected: _panel == _Panel.icon,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextField(
                      controller: _title,
                      focusNode: _focus,
                      // The keyboard would cover the wheel of an alarm.
                      autofocus: !widget.startsAsAlarm,
                      // Two lines at most; Enter saves, so the keyboard is
                      // a one-line one.
                      minLines: 1,
                      maxLines: 2,
                      keyboardType: TextInputType.text,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: _isNew
                          ? TextInputAction.send
                          : TextInputAction.done,
                      maxLength: 120,
                      decoration: InputDecoration(
                        hintText: l10n.addItemHint,
                        counterText: '',
                        suffixIcon: MicButton(controller: _title),
                      ),
                      // Empty on purpose: the default would drop the focus
                      // and with it the keyboard.
                      onEditingComplete: () {},
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ListenableBuilder(
                    listenable: _title,
                    builder: (context, _) => FilledButton(
                      // The theme makes buttons as wide as they can be.
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                      ),
                      onPressed: _name.isEmpty ? null : _submit,
                      child: Text(_isNew ? l10n.addItem : l10n.saveItem),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Wrapped, not scrolled: every choice stays in sight.
            Padding(
              padding: side,
              child: Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final kind in TaskKind.values) ...[
                    ChoiceChip(
                      showCheckmark: false,
                      label: Text(
                        kind == TaskKind.todo ? l10n.kindTodo : l10n.kindHabit,
                      ),
                      selected: _kind == kind,
                      onSelected: (_) => setState(() => _kind = kind),
                    ),
                  ],
                  InputChip(
                    avatar: Icon(
                      LucideIcons.clock,
                      size: 18,
                      color: scheme.onSurfaceVariant,
                    ),
                    label: Text(
                      minutes == null
                          ? l10n.reminderAdd
                          : TimeOfDay(
                              hour: minutes ~/ 60,
                              minute: minutes % 60,
                            ).format(context),
                    ),
                    selected: _panel == _Panel.time,
                    showCheckmark: false,
                    onPressed: () => _toggle(_Panel.time),
                    deleteButtonTooltipMessage: l10n.reminderRemove,
                    deleteIcon: const Icon(LucideIcons.x, size: 18),
                    onDeleted: minutes == null
                        ? null
                        : () => setState(() {
                            _reminderMinutes = null;
                            _schedule = _schedule.copyWith(isAlarm: false);
                            _panel = _Panel.none;
                          }),
                  ),
                  FilterChip(
                    key: const ValueKey('item-alarm'),
                    avatar: Icon(
                      LucideIcons.alarm_clock,
                      size: 18,
                      color: _isAlarm
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    label: Text(l10n.alarmChip),
                    showCheckmark: false,
                    selected: _isAlarm,
                    onSelected: _setAlarm,
                  ),
                  if (_isAlarm) ...[
                    // How this alarm is turned off; it can be tried from
                    // the sheet this opens, and nothing rings.
                    ActionChip(
                      key: const ValueKey('item-mission'),
                      avatar: Icon(
                        _mission.icon,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      label: Text(_mission.label(l10n)),
                      onPressed: _chooseMission,
                    ),
                    ActionChip(
                      avatar: Icon(
                        LucideIcons.play,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      label: Text(l10n.alarmTest),
                      onPressed: () => context.push(
                        Routes.alarmTest,
                        extra: AlarmTrial(
                          title: _title.text.trim(),
                          mission: _mission,
                          scanCode: _schedule.scanCode,
                        ),
                      ),
                    ),
                  ],
                  if (_kind == TaskKind.todo)
                    InputChip(
                      avatar: Icon(
                        LucideIcons.calendar,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      label: Text(
                        _dueDate == null
                            ? l10n.itemDay
                            : DateFormat.MMMEd(
                                l10n.localeName,
                              ).format(_dueDate!),
                      ),
                      selected: _panel == _Panel.day,
                      showCheckmark: false,
                      onPressed: () => _toggle(_Panel.day),
                      deleteIcon: const Icon(LucideIcons.x, size: 18),
                      onDeleted: _dueDate == null
                          ? null
                          : () => setState(() {
                              _dueDate = null;
                              _panel = _Panel.none;
                            }),
                    ),
                  if (_kind == TaskKind.habit) ...[
                    InputChip(
                      avatar: Icon(
                        LucideIcons.calendar_sync,
                        size: 18,
                        color: scheme.onSurfaceVariant,
                      ),
                      label: Text(_daysLabel(l10n)),
                      selected: _panel == _Panel.days,
                      showCheckmark: false,
                      onPressed: () => _toggle(_Panel.days),
                    ),
                  ],
                ],
              ),
            ),
            if (_isAlarm && !canRingAlarms)
              Padding(
                padding: side.copyWith(top: AppSpacing.xs),
                child: Text(
                  l10n.alarmRepeatNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            AnimatedSize(
              duration: AppMotion.quick,
              alignment: Alignment.topCenter,
              child: switch (_panel) {
                _Panel.none => const SizedBox(width: double.infinity),
                _Panel.time => _TimeWheel(
                  minutes: minutes ?? 0,
                  minuteStep: _minuteStep,
                  onChanged: (value) =>
                      setState(() => _reminderMinutes = value),
                ),
                _Panel.day => _DayStrip(
                  selected: _dueDate,
                  onChanged: (day) => setState(() => _dueDate = day),
                ),
                _Panel.days => _DaysPanel(
                  schedule: _schedule,
                  onChanged: (value) => setState(() => _schedule = value),
                ),
                _Panel.icon => Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: side,
                      itemCount: taskIcons.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(width: AppSpacing.sm),
                      itemBuilder: (context, index) {
                        final name = taskIcons.keys.elementAt(index);
                        final isSelected = name == _icon;
                        // Spoken names, in the order of [taskIcons]. A
                        // translation that lost count falls back to the
                        // stored name rather than naming the wrong picture.
                        final spoken = l10n.iconNames.split('|');
                        return Semantics(
                          button: true,
                          selected: isSelected,
                          label: spoken.length == taskIcons.length
                              ? spoken[index]
                              : name,
                          // The badge is see-through, so the ripple under
                          // it shows.
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(48 * 0.32),
                              // Tapping the chosen one again goes back to
                              // the default picture.
                              onTap: () => setState(
                                () => _icon = isSelected ? null : name,
                              ),
                              child: TaskIconBadge(
                                icon: name,
                                kind: _kind,
                                size: 48,
                                isSelected: isSelected,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              },
            ),
            if (!_isNew)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.sm,
                    right: AppSpacing.sm,
                    top: AppSpacing.xs,
                  ),
                  child: TextButton.icon(
                    onPressed: () =>
                        Navigator.of(context).pop(const DeleteItem()),
                    icon: const Icon(LucideIcons.trash),
                    label: Text(l10n.delete),
                    style: TextButton.styleFrom(foregroundColor: scheme.error),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// How much the wheel and the days grow with large type, so their numbers
/// are not cut off; bounded so they still leave room for the rest.
double _typeScale(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);

/// The coming weeks in one row to slide through, for the day a to-do is
/// for. Like the time wheel it never takes the focus.
class _DayStrip extends StatelessWidget {
  const _DayStrip({required this.selected, required this.onChanged});

  static const _days = 60;

  final DateTime? selected;
  final ValueChanged<DateTime?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = AppLocalizations.of(context).localeName;
    final now = DateTime.now();
    final scale = _typeScale(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: SizedBox(
        height: 64 * scale,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          itemCount: _days,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
          itemBuilder: (context, index) {
            final day = DateTime(now.year, now.month, now.day + index);
            final isSelected =
                selected != null && dayKey(selected!) == dayKey(day);
            final color = isSelected ? scheme.onPrimary : scheme.onSurface;
            void pick() => onChanged(isSelected ? null : day);
            return Semantics(
              button: true,
              selected: isSelected,
              label: DateFormat.MMMEd(locale).format(day),
              excludeSemantics: true,
              onTap: pick,
              child: GestureDetector(
                onTap: pick,
                child: AnimatedContainer(
                  duration: AppMotion.quick,
                  width: 52 * scale,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(AppRadius.button),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        // The month takes the weekday's place on a first.
                        day.day == 1
                            ? DateFormat.MMM(locale).format(day)
                            : DateFormat.E(locale).format(day),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: color.withValues(alpha: 0.75),
                        ),
                      ),
                      Text(
                        '${day.day}',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: color,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The days of the week an item is due on, and a month to tap the single
/// dates on which it rests. Like the time wheel it never takes the focus.
class _DaysPanel extends StatefulWidget {
  const _DaysPanel({required this.schedule, required this.onChanged});

  final Schedule schedule;
  final ValueChanged<Schedule> onChanged;

  @override
  State<_DaysPanel> createState() => _DaysPanelState();
}

class _DaysPanelState extends State<_DaysPanel> {
  final _today = DateUtils.dateOnly(DateTime.now());
  late DateTime _month = DateTime(_today.year, _today.month);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final schedule = widget.schedule;
    final narrow = MaterialLocalizations.of(context).narrowWeekdays;
    final isFirstMonth =
        _month.year == _today.year && _month.month == _today.month;
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    // Empty cells before the first, in a week that starts on Monday.
    final lead = _month.weekday - 1;
    final rows = ((lead + daysInMonth) / 7).ceil();

    Widget dot({
      required String text,
      required Color? fill,
      required Color color,
      required VoidCallback? onTap,
      bool isStruck = false,
      String? label,
      bool isSelected = false,
    }) {
      final tap = onTap == null
          ? null
          : () {
              Fx.tap();
              onTap();
            };
      return Expanded(
        child: Semantics(
          button: onTap != null,
          selected: isSelected,
          label: label,
          excludeSemantics: label != null,
          // With a label the child is silent, its tap included.
          onTap: label != null ? tap : null,
          child: InkResponse(
            onTap: tap,
            radius: 22,
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: fill, shape: BoxShape.circle),
                child: Text(
                  text,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: color,
                    decoration: isStruck ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        0,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: kMinInteractiveDimension,
            child: Row(
              children: [
                for (var weekday = 1; weekday <= 7; weekday++)
                  dot(
                    text: narrow[weekday % 7],
                    label: DateFormat.EEEE(
                      l10n.localeName,
                    ).format(DateTime(2024, 1, weekday)),
                    isSelected: schedule.hasWeekday(weekday),
                    fill: schedule.hasWeekday(weekday)
                        ? scheme.primary
                        : scheme.surfaceContainerHighest,
                    color: schedule.hasWeekday(weekday)
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                    onTap: () =>
                        widget.onChanged(schedule.toggleWeekday(weekday)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.repeatRestDays,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: MaterialLocalizations.of(context).previousMonthTooltip,
                onPressed: isFirstMonth
                    ? null
                    : () => setState(
                        () => _month = DateTime(_month.year, _month.month - 1),
                      ),
                icon: const Icon(LucideIcons.chevron_left),
              ),
              Text(
                DateFormat.yM(l10n.localeName).format(_month),
                style: theme.textTheme.labelLarge,
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: MaterialLocalizations.of(context).nextMonthTooltip,
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
                icon: const Icon(LucideIcons.chevron_right),
              ),
            ],
          ),
          for (var row = 0; row < rows; row++)
            SizedBox(
              height: 36,
              child: Row(
                children: [
                  for (var cell = row * 7; cell < row * 7 + 7; cell++)
                    if (cell < lead || cell >= lead + daysInMonth)
                      const Spacer()
                    else
                      () {
                        final day = DateTime(
                          _month.year,
                          _month.month,
                          cell - lead + 1,
                        );
                        final isPast = day.isBefore(_today);
                        final isChosen = schedule.hasWeekday(day.weekday);
                        final isRest = schedule.skipDays.contains(dayKey(day));
                        return dot(
                          text: '${day.day}',
                          isStruck: isRest,
                          isSelected: isRest,
                          fill: isRest
                              ? scheme.errorContainer
                              : isChosen && !isPast
                              ? scheme.primary.withValues(alpha: 0.12)
                              : null,
                          color: isRest
                              ? scheme.onErrorContainer
                              : isChosen && !isPast
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant.withValues(alpha: 0.45),
                          // Only a day the item is due on can be a rest day.
                          onTap: isPast || !isChosen
                              ? null
                              : () =>
                                    widget.onChanged(schedule.toggleSkip(day)),
                        );
                      }(),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Hours and minutes on two wheels. It never takes the focus, so the
/// keyboard stays where it is while the time is chosen.
class _TimeWheel extends StatefulWidget {
  const _TimeWheel({
    required this.minutes,
    required this.minuteStep,
    required this.onChanged,
  });

  /// The time shown at first, as minutes after midnight.
  final int minutes;
  final int minuteStep;
  final ValueChanged<int> onChanged;

  @override
  State<_TimeWheel> createState() => _TimeWheelState();
}

class _TimeWheelState extends State<_TimeWheel> {
  late int _hour = widget.minutes ~/ 60;
  late int _minute = widget.minutes % 60 ~/ widget.minuteStep;
  late final _hours = FixedExtentScrollController(initialItem: _hour);
  late final _minutes = FixedExtentScrollController(initialItem: _minute);

  @override
  void dispose() {
    _hours.dispose();
    _minutes.dispose();
    super.dispose();
  }

  void _changed() => widget.onChanged(_hour * 60 + _minute * widget.minuteStep);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.titleLarge?.copyWith(
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final scale = _typeScale(context);
    Widget wheel({
      required FixedExtentScrollController controller,
      required int count,
      required int step,
      required ValueChanged<int> onPicked,
    }) => SizedBox(
      width: 72,
      child: CupertinoPicker(
        scrollController: controller,
        itemExtent: 36 * scale,
        looping: true,
        selectionOverlay: null,
        onSelectedItemChanged: (index) {
          HapticFeedback.selectionClick();
          onPicked(index);
          _changed();
        },
        children: [
          for (var i = 0; i < count; i++)
            Center(
              child: Text((i * step).toString().padLeft(2, '0'), style: style),
            ),
        ],
      ),
    );
    return SizedBox(
      height: 120 * scale,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 40 * scale,
            width: 190,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              wheel(
                controller: _hours,
                count: 24,
                step: 1,
                onPicked: (index) => _hour = index,
              ),
              Text(':', style: style),
              wheel(
                controller: _minutes,
                count: 60 ~/ widget.minuteStep,
                step: widget.minuteStep,
                onPicked: (index) => _minute = index,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
