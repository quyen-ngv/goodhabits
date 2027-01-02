import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../config/features.dart';
import '../../../data/repositories/receipt_repository.dart';
import '../../../data/services/assistant_service.dart';
import '../../../data/services/photo_picker_service.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/expense.dart';
import '../../../l10n/app_localizations.dart';
import '../assistant_consent.dart';
import '../fx.dart';
import '../theme/app_theme.dart';
import 'bill_actions.dart';
import 'entrance.dart';
import 'expense_category.dart';
import 'mic_button.dart';
import 'app_sheet.dart';
import 'photo_view.dart';

/// What the expense sheet closes with.
sealed class ExpenseSheetResult {
  const ExpenseSheetResult();
}

class SaveExpense extends ExpenseSheetResult {
  const SaveExpense({
    required this.amount,
    required this.note,
    required this.category,
    required this.day,
    this.photoPath,
    this.minutes,
    this.cycle,
  });

  final double amount;
  final String note;
  final ExpenseCategory category;
  final DateTime day;

  /// The photo the expense should have from now on, if any.
  final String? photoPath;

  /// The time of day in minutes after midnight, when the user set one.
  final int? minutes;

  /// How often it comes back; null for once.
  final BillingCycle? cycle;
}

class DeleteExpense extends ExpenseSheetResult {
  const DeleteExpense();
}

/// Opens the sheet that notes a new expense or changes [initial], with
/// the camera and the bill reader of this app wired in. With [scansFirst]
/// it starts by asking for a photo of the bill. [cycle] is how often
/// [initial] comes back, and [isAhead] says it is a payment not made yet.
/// A new one can start from a typed [line], a picked [category] and a [day].
Future<ExpenseSheetResult?> showExpenseSheet(
  BuildContext context, {
  Expense? initial,
  required DateTime today,
  bool scansFirst = false,
  BillingCycle? cycle,
  bool isAhead = false,
  String line = '',
  ExpenseCategory? category,
  DateTime? day,
}) {
  T? find<T>() {
    try {
      return Provider.of<T>(context, listen: false);
    } on ProviderNotFoundException {
      return null;
    }
  }

  final picker = find<PhotoPickerService>();
  final receipts = find<ReceiptRepository>();
  return showAppSheet<ExpenseSheetResult>(
    context: context,
    builder: (_) => ExpenseSheet(
      initial: initial,
      today: today,
      pickPhoto: picker?.pick,
      receipts: receipts,
      scansFirst: scansFirst,
      cycle: cycle,
      isAhead: isAhead,
      line: line,
      category: category,
      day: day,
    ),
  );
}

/// Notes an expense in one line, such as "cà phê 45k", or changes
/// [initial]. The amount is read out of the line and the category guessed
/// from its words until the user picks one. A photo of the bill can be
/// kept with it, and read by the companion to fill the line in.
class ExpenseSheet extends StatefulWidget {
  const ExpenseSheet({
    super.key,
    this.initial,
    required this.today,
    this.pickPhoto,
    this.receipts,
    this.scansFirst = false,
    this.cycle,
    this.isAhead = false,
    this.line = '',
    this.category,
    this.day,
  });

  final Expense? initial;

  /// What a new expense starts with.
  final String line;
  final ExpenseCategory? category;
  final DateTime? day;
  final DateTime today;

  /// Gets a photo; without it the sheet offers none.
  final Future<String?> Function({required bool fromCamera})? pickPhoto;

  /// Reads bills; without it the sheet cannot scan.
  final ReceiptRepository? receipts;
  final bool scansFirst;
  final BillingCycle? cycle;

  /// Whether [initial] is still to be paid: it may move to a later day, and
  /// there is no photo of it yet.
  final bool isAhead;

  @override
  State<ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<ExpenseSheet> {
  /// A new expense is one line, "coffee 4.50", and the amount is read out
  /// of it.
  late final _line = TextEditingController(text: widget.line);

  /// One that already has its amount, from before or off a bill, keeps the
  /// words and the money apart: a note such as "cable 2 m" would otherwise
  /// be read as two million when it is saved again.
  late final _note = TextEditingController(text: widget.initial?.note ?? '');
  late final _amount = TextEditingController(
    text: switch (widget.initial) {
      final expense? => _plain(expense.amount),
      null => '',
    },
  );
  late bool _isSplit = widget.initial != null;
  late ExpenseCategory? _picked = widget.initial?.category ?? widget.category;
  late DateTime _day = widget.initial?.day ?? widget.day ?? widget.today;
  late String? _photoPath = widget.initial?.photoPath;

  /// The time of day the user set; null keeps the one it has, which for a
  /// new expense is the moment it is saved.
  int? _minutes;
  late BillingCycle? _cycle = widget.cycle;

  /// Whether the choices of how often it comes back are open.
  bool _picksCycle = false;
  bool _isScanning = false;

  /// What went wrong with the last scan, in words.
  String? _scanMessage;

  bool get _isNew => widget.initial == null;

  static String _plain(double amount) => amount == amount.roundToDouble()
      ? amount.toStringAsFixed(0)
      : amount.toString();

  @override
  void initState() {
    super.initState();
    if (widget.scansFirst) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _addPhoto(scan: true),
      );
    }
  }

  @override
  void dispose() {
    _line.dispose();
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// What the fields say was spent, or null without an amount.
  ExpenseDraft? get _draft {
    if (!_isSplit) return ExpenseDraft.parse(_line.text);
    final amount = ExpenseDraft.parse(_amount.text)?.amount;
    if (amount == null) return null;
    final note = _note.text.trim();
    return ExpenseDraft(
      amount: amount,
      note: note,
      category: ExpenseDraft.guessCategory(note),
    );
  }

  void _submit() {
    final draft = _draft;
    if (draft == null) return;
    Navigator.of(context).pop(
      SaveExpense(
        amount: draft.amount,
        note: draft.note,
        category: _picked ?? draft.category,
        day: _day,
        photoPath: _photoPath,
        minutes: _minutes,
        cycle: _cycle,
      ),
    );
  }

  /// The last day that can be picked: money is noted once it is spent, and
  /// only what comes back can start later.
  DateTime get _lastDay => _cycle != null && (_isNew || widget.isAhead)
      ? DateTime(widget.today.year + 5, 12, 31)
      : widget.today;

  void _setCycle(BillingCycle? cycle) {
    Fx.toggle();
    setState(() {
      _cycle = cycle;
      _picksCycle = false;
      if (_day.isAfter(_lastDay)) _day = widget.today;
    });
  }

  /// When it is paid next, for one that is about to start coming back. One
  /// that already does keeps its own days.
  DateTime? get _nextPayment => switch (_cycle) {
    final cycle? when widget.cycle == null || _isNew => Bill(
      id: 0,
      name: '',
      amount: 0,
      cycle: cycle,
      firstDay: _day,
    ).nextAfter(widget.today),
    _ => null,
  };

  /// The time of day on show, in minutes after midnight.
  int get _shownMinutes {
    final now = TimeOfDay.now();
    return _minutes ??
        widget.initial?.timeMinutes ??
        now.hour * 60 + now.minute;
  }

  Future<void> _pickTime() async {
    final shown = _shownMinutes;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: shown ~/ 60, minute: shown % 60),
    );
    if (picked != null) {
      setState(() => _minutes = picked.hour * 60 + picked.minute);
    }
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(widget.today.year - 5),
      lastDate: _lastDay,
    );
    if (picked != null) setState(() => _day = picked);
  }

  /// Attaches a photo, and with [scan] lets the companion read it.
  Future<void> _addPhoto({required bool scan}) async {
    final pick = widget.pickPhoto;
    if (pick == null) return;
    final l10n = AppLocalizations.of(context);
    final receipts = widget.receipts;
    if (scan && !await mayAskAssistant(context)) return;
    if (!mounted) return;
    if (scan && !(receipts?.isAvailable ?? false)) {
      setState(() => _scanMessage = l10n.expenseScanNoServer);
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final fromCamera = await showAppSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(LucideIcons.camera),
              title: Text(l10n.walletCamera),
              onTap: () => Navigator.of(context).pop(true),
            ),
            ListTile(
              leading: const Icon(LucideIcons.images),
              title: Text(l10n.walletGallery),
              onTap: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
    if (fromCamera == null) return;
    final path = await pick(fromCamera: fromCamera);
    if (path == null || !mounted) return;
    setState(() {
      _photoPath = path;
      _scanMessage = null;
      _isScanning = scan;
    });
    if (!scan || receipts == null) return;
    String? message;
    try {
      final receipt = await receipts.read(path);
      if (!mounted) return;
      if (receipt == null) {
        message = l10n.expenseScanFailed;
      } else {
        _note.text = receipt.note;
        _amount.text = _plain(receipt.amount);
        _isSplit = true;
        _picked = receipt.category;
        _day = receipt.day ?? _day;
      }
    } on AssistantException catch (error) {
      debugPrint('ExpenseSheet: scan failed: $error');
      message = error.isLimit ? l10n.chatErrorLimit : l10n.expenseScanError;
    } on FileSystemException catch (error) {
      debugPrint('ExpenseSheet: photo unreadable: $error');
      message = l10n.expenseScanFailed;
    }
    if (!mounted) return;
    setState(() {
      _isScanning = false;
      _scanMessage = message;
    });
  }

  String _dayText(BuildContext context) =>
      MaterialLocalizations.of(context).formatMediumDate(_day);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final photoPath = _photoPath;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          // Room for the label on the edge of the first field.
          top: AppSpacing.sm,
          bottom: AppSpacing.md,
        ),
        child: ListenableBuilder(
          listenable: Listenable.merge([_line, _note, _amount]),
          builder: (context, _) {
            final draft = _draft;
            final category = _picked ?? draft?.category;
            // The amount as it was understood, so a slip shows before it
            // is saved.
            final understood = draft == null
                ? l10n.spendingNeedAmount
                : formatMoney(
                    draft.amount,
                    l10n.localeName,
                    currencyOf(context),
                  );
            final understoodStyle = draft == null
                ? null
                : theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w800,
                  );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: _isSplit
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: TextField(
                                key: const ValueKey('expense-note'),
                                controller: _note,
                                textCapitalization:
                                    TextCapitalization.sentences,
                                textInputAction: TextInputAction.next,
                                maxLength: 120,
                                decoration: InputDecoration(
                                  labelText: l10n.expenseNote,
                                  counterText: '',
                                  suffixIcon: MicButton(controller: _note),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              flex: 2,
                              child: TextField(
                                key: const ValueKey('expense-amount'),
                                controller: _amount,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                textInputAction: TextInputAction.done,
                                maxLength: 20,
                                decoration: InputDecoration(
                                  labelText: l10n.expenseAmount,
                                  counterText: '',
                                  helperText: understood,
                                  helperMaxLines: 2,
                                  helperStyle: understoodStyle,
                                ),
                                onSubmitted: (_) => _submit(),
                              ),
                            ),
                          ],
                        )
                      : TextField(
                          controller: _line,
                          autofocus: !widget.scansFirst && widget.line.isEmpty,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          maxLength: 120,
                          decoration: InputDecoration(
                            labelText: l10n.spendingAdd,
                            hintText: l10n.spendingHint,
                            counterText: '',
                            suffixIcon: MicButton(controller: _line),
                            helperText: understood,
                            helperStyle: understoodStyle,
                          ),
                          onSubmitted: (_) => _submit(),
                        ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  // A full touch target, and room for the chips to grow
                  // with large type.
                  height: math.max(
                    48.0,
                    MediaQuery.textScalerOf(context).scale(24) + 16,
                  ),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    itemCount: ExpenseCategory.values.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final value = ExpenseCategory.values[index];
                      final (icon, color) = expenseCategoryLook(value);
                      return ChoiceChip(
                        avatar: Icon(icon, size: 18, color: color),
                        showCheckmark: false,
                        label: Text(expenseCategoryName(l10n, value)),
                        selected: value == category,
                        onSelected: (_) => setState(() => _picked = value),
                      );
                    },
                  ),
                ),
                if (photoPath != null || _isScanning || _scanMessage != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      // The thumbnail brings its own room above it, for the
                      // cross that sticks out of its corner.
                      photoPath == null ? AppSpacing.md : 0,
                      AppSpacing.lg,
                      0,
                    ),
                    child: Row(
                      children: [
                        if (photoPath != null) ...[
                          _PhotoThumb(
                            path: photoPath,
                            removeLabel: l10n.expensePhotoRemove,
                            onOpen: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    PhotoViewScreen(path: photoPath),
                              ),
                            ),
                            onRemove: () => setState(() {
                              _photoPath = null;
                              _scanMessage = null;
                            }),
                          ),
                        ],
                        Expanded(
                          child: Padding(
                            // Keeps the words level with the middle of the
                            // picture, which sits low in its box.
                            padding: EdgeInsets.only(
                              top: photoPath == null ? 0 : AppSpacing.md,
                            ),
                            child: _isScanning
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        l10n.expenseScanning,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      const LinearProgressIndicator(),
                                    ],
                                  )
                                : Text(
                                    _scanMessage ?? '',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onSurfaceVariant,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // When, and how often, on one line.
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: [
                          ActionChip(
                            key: const ValueKey('expense-day'),
                            avatar: const Icon(LucideIcons.calendar, size: 18),
                            // Once it comes back, this is where it begins.
                            label: Text(
                              _isNew && _cycle != null
                                  ? l10n.billStarts(_dayText(context))
                                  : _dayText(context),
                            ),
                            onPressed: _pickDay,
                          ),
                          ActionChip(
                            label: Text(
                              MaterialLocalizations.of(context).formatTimeOfDay(
                                TimeOfDay(
                                  hour: _shownMinutes ~/ 60,
                                  minute: _shownMinutes % 60,
                                ),
                                alwaysUse24HourFormat:
                                    MediaQuery.alwaysUse24HourFormatOf(context),
                              ),
                            ),
                            onPressed: _pickTime,
                          ),
                          ChoiceChip(
                            key: const ValueKey('expense-repeat'),
                            showCheckmark: false,
                            avatar: const Icon(LucideIcons.repeat, size: 18),
                            label: Text(
                              _cycle == null
                                  ? l10n.billRepeat
                                  : cycleName(l10n, _cycle),
                            ),
                            selected: _cycle != null,
                            onSelected: (_) =>
                                setState(() => _picksCycle = !_picksCycle),
                          ),
                        ],
                      ),
                      AnimatedSize(
                        duration: AppMotion.brisk,
                        alignment: Alignment.topCenter,
                        child: !_picksCycle
                            ? const SizedBox(width: double.infinity)
                            : Wrap(
                                spacing: AppSpacing.sm,
                                children: [
                                  for (final cycle in [
                                    null,
                                    ...BillingCycle.values,
                                  ])
                                    ChoiceChip(
                                      key: ValueKey(
                                        'cycle-${cycle?.name ?? 'once'}',
                                      ),
                                      showCheckmark: false,
                                      label: Text(cycleName(l10n, cycle)),
                                      selected: cycle == _cycle,
                                      onSelected: (_) => _setCycle(cycle),
                                    ),
                                ],
                              ),
                      ),
                      if (_nextPayment case final next?)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.xs),
                          child: Text(
                            l10n.billNext(
                              DateFormat.yMMMEd(l10n.localeName).format(next),
                            ),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          if (!_isNew)
                            IconButton(
                              tooltip: l10n.delete,
                              color: scheme.error,
                              icon: const Icon(LucideIcons.trash),
                              onPressed: () => Navigator.of(
                                context,
                              ).pop(const DeleteExpense()),
                            ),
                          if (widget.pickPhoto != null && !widget.isAhead) ...[
                            if (Features.assistant)
                              IconButton(
                                tooltip: l10n.expenseScan,
                                icon: const Icon(LucideIcons.scan_text),
                                onPressed: _isScanning
                                    ? null
                                    : () => _addPhoto(scan: true),
                              ),
                            if (photoPath == null)
                              IconButton(
                                tooltip: l10n.expensePhotoAdd,
                                icon: const Icon(LucideIcons.image_plus),
                                onPressed: _isScanning
                                    ? null
                                    : () => _addPhoto(scan: false),
                              ),
                            const SizedBox(width: AppSpacing.sm),
                          ],
                          Expanded(
                            child: FilledButton(
                              onPressed: draft == null || _isScanning
                                  ? null
                                  : _submit,
                              child: Text(
                                _isNew ? l10n.addItem : l10n.saveItem,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The photo kept with an expense, small, with a cross to take it away.
class _PhotoThumb extends StatelessWidget {
  const _PhotoThumb({
    required this.path,
    required this.removeLabel,
    required this.onOpen,
    required this.onRemove,
  });

  final String path;
  final String removeLabel;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Larger than the picture: the cross needs a full touch target, and
    // taps only arrive inside the box. The room is on the top and right, so
    // the middle of the picture still opens it.
    return SizedBox(
      width: 88,
      height: 88,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            bottom: 0,
            width: 72,
            height: 72,
            child: Material(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onOpen,
                child: Image.file(
                  File(path),
                  fit: BoxFit.cover,
                  cacheWidth: 216,
                  errorBuilder: (_, _, _) => Icon(
                    LucideIcons.receipt_text,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            width: 48,
            height: 48,
            child: Semantics(
              button: true,
              label: removeLabel,
              child: Material(
                type: MaterialType.transparency,
                child: InkResponse(
                  onTap: onRemove,
                  radius: 24,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 8, right: 8),
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: scheme.inverseSurface,
                          shape: BoxShape.circle,
                          border: Border.all(color: scheme.surface, width: 2),
                        ),
                        child: Icon(
                          LucideIcons.x,
                          size: 14,
                          color: scheme.onInverseSurface,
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
    );
  }
}
