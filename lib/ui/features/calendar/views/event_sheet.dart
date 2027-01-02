import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../domain/models/event.dart';
import '../../../../domain/models/lunar.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/entrance.dart';

/// What the event sheet closes with.
sealed class EventSheetResult {
  const EventSheetResult();
}

class SaveEvent extends EventSheetResult {
  const SaveEvent(this.event);

  final LifeEvent event;
}

class DeleteEvent extends EventSheetResult {
  const DeleteEvent();
}

/// Opens the sheet that adds a day to remember on [day], or changes
/// [initial].
Future<EventSheetResult?> showEventSheet(
  BuildContext context, {
  LifeEvent? initial,
  required DateTime day,
  required DateTime today,
}) => showModalBottomSheet<EventSheetResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => EventSheet(initial: initial, day: day, today: today),
);

/// A name and a save button are enough: the date is the day the sheet was
/// opened on. The date line opens the wheels, and three chips hold the
/// rest.
class EventSheet extends StatefulWidget {
  const EventSheet({
    super.key,
    this.initial,
    required this.day,
    required this.today,
  });

  final LifeEvent? initial;

  /// The day a new event starts on.
  final DateTime day;
  final DateTime today;

  @override
  State<EventSheet> createState() => _EventSheetState();
}

class _EventSheetState extends State<EventSheet> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late EventCalendar _calendar =
      widget.initial?.calendar ?? EventCalendar.solar;
  late bool _repeats = widget.initial?.repeatsYearly ?? false;
  late int _remindBefore =
      widget.initial?.remindBefore ?? LifeEvent.defaultRemindBefore;
  late int? _minutes = widget.initial?.minutes;

  /// The date in each calendar; switching between them keeps the same day.
  late int _day;
  late int _month;
  late int _year;
  late int _lunarDay;
  late int _lunarMonth;

  /// Whether the user moved the date. Until then an event keeps the day,
  /// month and year it was saved with.
  bool _isDateChanged = false;

  /// Changes when the wheels have to jump to a new date.
  int _wheelsKey = 0;

  /// Whether the wheels that change the date are open.
  bool _isPickingDate = false;

  bool get _isNew => widget.initial == null;
  bool get _isLunar => _calendar == EventCalendar.lunar;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    if (initial == null) {
      _setDate(widget.day);
      return;
    }
    // An event that exists opens on the next day it falls on, and one that
    // is over on the day it was.
    _setDate(
      initial.nextOn(widget.today) ??
          initial.dateIn(
            initial.year ??
                (initial.isLunar
                    ? lunarDate(widget.today).year
                    : widget.today.year),
          ),
    );
    // Its own day and month, not the ones it falls on this year: the 29th
    // of February stays the 29th in a year without one.
    if (initial.isLunar) {
      _lunarDay = initial.day;
      _lunarMonth = initial.month;
    } else {
      _day = initial.day;
      _month = initial.month;
    }
  }

  void _setDate(DateTime date) {
    _day = date.day;
    _month = date.month;
    _year = date.year;
    final lunar = lunarDate(date);
    _lunarDay = lunar.day;
    _lunarMonth = lunar.month;
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  /// The event as the sheet shows it now.
  LifeEvent get _event {
    final initial = widget.initial;
    final int? year;
    if (_repeats) {
      year = null;
    } else if (_isLunar &&
        !_isDateChanged &&
        initial != null &&
        initial.isLunar &&
        !initial.repeatsYearly &&
        initial.year != null) {
      // Only its name or its reminder changed: it stays in its year, even
      // when that day has passed.
      year = initial.year;
    } else if (_isLunar) {
      // The next time that lunar day comes.
      final now = lunarDate(widget.today).year;
      year =
          solarDate(
            _lunarDay,
            _lunarMonth,
            now,
          ).isBefore(DateUtils.dateOnly(widget.today))
          ? now + 1
          : now;
    } else {
      year = _year;
    }
    return LifeEvent(
      id: widget.initial?.id ?? 0,
      title: _title.text.trim(),
      calendar: _calendar,
      day: _isLunar ? _lunarDay : _day,
      month: _isLunar ? _lunarMonth : _month,
      year: year,
      repeatsYearly: _repeats,
      remindBefore: _remindBefore,
      minutes: _minutes,
    );
  }

  void _setCalendar(EventCalendar calendar) {
    if (calendar == _calendar) return;
    // The wheels move to the same day in the other calendar.
    final shown = _event.nextOn(widget.today);
    setState(() {
      _calendar = calendar;
      _isDateChanged = true;
      if (shown != null) _setDate(shown);
      _wheelsKey++;
    });
  }

  /// The next choice of when to remind, round and round. A tap on a chip
  /// leaves the keyboard alone, where a menu would close and reopen it.
  void _nextRemind() {
    const choices = LifeEvent.remindChoices;
    final index = choices.indexOf(_remindBefore);
    HapticFeedback.selectionClick();
    setState(() => _remindBefore = choices[(index + 1) % choices.length]);
  }

  Future<void> _pickTime() async {
    // Put away for good, so it does not jump back up after the clock.
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: (_minutes ?? 9 * 60) ~/ 60,
        minute: (_minutes ?? 0) % 60,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _minutes = picked.hour * 60 + picked.minute);
    }
  }

  void _save() {
    if (_title.text.trim().isEmpty) return;
    Navigator.of(context).pop(SaveEvent(_event));
  }

  String _clock(int minutes) => MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final next = _event.nextOn(widget.today);
    final lunar = next == null ? null : lunarDate(next);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _title,
              autofocus: _isNew,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(hintText: l10n.eventTitleHint),
            ),
            const SizedBox(height: AppSpacing.sm),
            // The date in both calendars; a tap opens the wheels.
            Material(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  FocusScope.of(context).unfocus();
                  setState(() => _isPickingDate = !_isPickingDate);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm + AppSpacing.xs,
                    vertical: AppSpacing.sm + AppSpacing.xs,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _isLunar ? LucideIcons.moon : LucideIcons.calendar,
                        size: 20,
                        color: scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          next == null || lunar == null
                              ? l10n.eventPassed
                              : '${material.formatMediumDate(next)} · '
                                    '${l10n.lunarDate(lunar.day, '${lunar.month}')}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: next == null ? scheme.error : null,
                          ),
                        ),
                      ),
                      Icon(
                        _isPickingDate
                            ? LucideIcons.chevron_up
                            : LucideIcons.chevron_down,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedSize(
              duration: AppMotion.brisk,
              alignment: Alignment.topCenter,
              child: !_isPickingDate
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SegmentedButton<EventCalendar>(
                            showSelectedIcon: false,
                            style: SegmentedButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                            ),
                            segments: [
                              ButtonSegment(
                                value: EventCalendar.solar,
                                label: Text(l10n.eventSolar),
                              ),
                              ButtonSegment(
                                value: EventCalendar.lunar,
                                label: Text(l10n.eventLunar),
                              ),
                            ],
                            selected: {_calendar},
                            onSelectionChanged: (picked) =>
                                _setCalendar(picked.first),
                          ),
                          SizedBox(
                            height: 116 * _wheelScale(context),
                            child: Row(
                              key: ValueKey(_wheelsKey),
                              children: [
                                Expanded(
                                  child: _Wheel(
                                    label: l10n.eventDay,
                                    first: 1,
                                    count: _isLunar ? 30 : 31,
                                    value: _isLunar ? _lunarDay : _day,
                                    onChanged: (value) => setState(() {
                                      _isDateChanged = true;
                                      _isLunar
                                          ? _lunarDay = value
                                          : _day = value;
                                    }),
                                  ),
                                ),
                                Expanded(
                                  child: _Wheel(
                                    label: l10n.eventMonth,
                                    first: 1,
                                    count: 12,
                                    value: _isLunar ? _lunarMonth : _month,
                                    onChanged: (value) => setState(() {
                                      _isDateChanged = true;
                                      _isLunar
                                          ? _lunarMonth = value
                                          : _month = value;
                                    }),
                                  ),
                                ),
                                // A day that comes every year has no year,
                                // and a lunar one takes the next time it
                                // comes.
                                if (!_isLunar && !_repeats)
                                  Expanded(
                                    child: _Wheel(
                                      label: l10n.eventYear,
                                      first: widget.today.year - 1,
                                      count: 22,
                                      value: _year,
                                      onChanged: (value) => setState(() {
                                        _isDateChanged = true;
                                        _year = value;
                                      }),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: AppSpacing.sm),
            // The rest on one line: every year, when to remind, what time.
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                FilterChip(
                  showCheckmark: false,
                  avatar: const Icon(LucideIcons.repeat, size: 18),
                  label: Text(l10n.eventYearly),
                  selected: _repeats,
                  onSelected: (value) => setState(() {
                    _repeats = value;
                    _wheelsKey++;
                  }),
                ),
                InputChip(
                  avatar: const Icon(LucideIcons.bell_ring, size: 18),
                  label: Text(_remindText(_remindBefore)),
                  onPressed: _nextRemind,
                ),
                InputChip(
                  avatar: const Icon(LucideIcons.clock, size: 18),
                  label: Text(
                    _minutes == null ? l10n.eventAllDay : _clock(_minutes!),
                  ),
                  onPressed: _pickTime,
                  deleteIcon: const Icon(LucideIcons.x, size: 18),
                  onDeleted: _minutes == null
                      ? null
                      : () => setState(() => _minutes = null),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (!_isNew) ...[
                  IconButton.filledTonal(
                    tooltip: material.deleteButtonTooltip,
                    color: scheme.error,
                    icon: const Icon(LucideIcons.trash),
                    onPressed: () =>
                        Navigator.of(context).pop(const DeleteEvent()),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: FilledButton(
                    // A day in the past cannot be picked, but one that is
                    // over can still get a better name.
                    onPressed:
                        _title.text.trim().isEmpty ||
                            (next == null && (_isNew || _isDateChanged))
                        ? null
                        : _save,
                    child: Text(material.saveButtonLabel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _remindText(int days) {
    final l10n = AppLocalizations.of(context);
    return days == 0 ? l10n.eventRemindOnDay : l10n.eventRemindDays(days);
  }
}

/// How much the wheels grow with large type, so their numbers are not cut
/// off; bounded so they still leave room for the rest of the sheet.
double _wheelScale(BuildContext context) =>
    (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);

/// A wheel of [count] numbers from [first], with its [label] on top.
class _Wheel extends StatefulWidget {
  const _Wheel({
    required this.label,
    required this.first,
    required this.count,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final int first;
  final int count;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _controller = FixedExtentScrollController(
    initialItem: (widget.value - widget.first).clamp(0, widget.count - 1),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: [
        Text(
          widget.label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        Expanded(
          child: CupertinoPicker(
            scrollController: _controller,
            itemExtent: 34 * _wheelScale(context),
            diameterRatio: 1.4,
            squeeze: 1.1,
            selectionOverlay: Container(
              margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.small),
              ),
            ),
            onSelectedItemChanged: (index) {
              HapticFeedback.selectionClick();
              widget.onChanged(widget.first + index);
            },
            children: [
              for (var index = 0; index < widget.count; index++)
                Center(
                  child: Text(
                    '${widget.first + index}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onSurface,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
