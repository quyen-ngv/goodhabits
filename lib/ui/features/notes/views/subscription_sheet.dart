import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/event.dart';
import '../../../../domain/models/expense.dart';
import '../../../../domain/models/subscription.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/expense_category.dart';

/// What the sheet closes with.
sealed class SubscriptionSheetResult {
  const SubscriptionSheetResult();
}

class SaveSubscription extends SubscriptionSheetResult {
  const SaveSubscription(this.subscription);

  final Subscription subscription;
}

class DeleteSubscription extends SubscriptionSheetResult {
  const DeleteSubscription();
}

Future<SubscriptionSheetResult?> showSubscriptionSheet(
  BuildContext context, {
  Subscription? initial,
  required DateTime today,
}) => showModalBottomSheet<SubscriptionSheetResult>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (_) => SubscriptionSheet(initial: initial, today: today),
);

/// A name, a price, how often, and the next day it is paid.
class SubscriptionSheet extends StatefulWidget {
  const SubscriptionSheet({super.key, this.initial, required this.today});

  final Subscription? initial;
  final DateTime today;

  @override
  State<SubscriptionSheet> createState() => _SubscriptionSheetState();
}

class _SubscriptionSheetState extends State<SubscriptionSheet> {
  late final _name = TextEditingController(text: widget.initial?.name ?? '');
  late final _amount = TextEditingController(
    text: switch (widget.initial?.amount) {
      null => '',
      final amount when amount == amount.roundToDouble() =>
        amount.toStringAsFixed(0),
      final amount => amount.toString(),
    },
  );
  late BillingCycle _cycle = widget.initial?.cycle ?? BillingCycle.month;
  late int _remindBefore = widget.initial?.remindBefore ?? 1;

  /// The day the user picked; until then a saved one keeps its own, so the
  /// 31st stays the 31st after a short month.
  DateTime? _picked;

  DateTime get _firstDay =>
      _picked ?? widget.initial?.firstDay ?? DateUtils.dateOnly(widget.today);

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  double? get _price => ExpenseDraft.parse(_amount.text)?.amount;

  /// The subscription as the sheet shows it, or null while it lacks a name
  /// or a price.
  Subscription? get _subscription {
    final name = _name.text.trim();
    final price = _price;
    if (name.isEmpty || price == null) return null;
    return Subscription(
      id: widget.initial?.id ?? 0,
      name: name,
      amount: price,
      cycle: _cycle,
      firstDay: _firstDay,
      remindBefore: _remindBefore,
    );
  }

  DateTime get _next => Subscription(
    id: 0,
    name: '',
    amount: 0,
    cycle: _cycle,
    firstDay: _firstDay,
  ).nextOn(widget.today);

  Future<void> _pickDay() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final today = DateUtils.dateOnly(widget.today);
    final picked = await showDatePicker(
      context: context,
      initialDate: _next,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (picked != null && mounted) setState(() => _picked = picked);
  }

  /// The next choice, round and round: a menu would close the keyboard and
  /// open it again.
  void _nextRemind() {
    const choices = LifeEvent.remindChoices;
    HapticFeedback.selectionClick();
    setState(
      () => _remindBefore =
          choices[(choices.indexOf(_remindBefore) + 1) % choices.length],
    );
  }

  void _save() {
    final subscription = _subscription;
    if (subscription == null) return;
    Navigator.of(context).pop(SaveSubscription(subscription));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final price = _price;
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
              key: const ValueKey('subscription-name'),
              controller: _name,
              autofocus: widget.initial == null,
              maxLength: 60,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: l10n.subsNameHint,
                counterText: '',
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              key: const ValueKey('subscription-amount'),
              controller: _amount,
              maxLength: 20,
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _save(),
              decoration: InputDecoration(
                hintText: l10n.subsAmountHint,
                counterText: '',
                // The price as it was understood: "70k" is 70.000 đ.
                suffixText: price == null
                    ? null
                    : formatMoney(price, l10n.localeName, currencyOf(context)),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SegmentedButton<BillingCycle>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
              ),
              segments: [
                for (final (cycle, label) in [
                  (BillingCycle.week, l10n.subsWeekly),
                  (BillingCycle.month, l10n.subsMonthly),
                  (BillingCycle.year, l10n.subsYearly),
                ])
                  ButtonSegment(
                    value: cycle,
                    label: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              selected: {_cycle},
              onSelectionChanged: (picked) =>
                  setState(() => _cycle = picked.first),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                InputChip(
                  avatar: const Icon(Icons.event_rounded, size: 18),
                  label: Text(l10n.subsNext(material.formatMediumDate(_next))),
                  onPressed: _pickDay,
                ),
                InputChip(
                  avatar: const Icon(
                    Icons.notifications_active_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _remindBefore == 0
                        ? l10n.eventRemindOnDay
                        : l10n.eventRemindDays(_remindBefore),
                  ),
                  onPressed: _nextRemind,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                if (widget.initial != null) ...[
                  IconButton.filledTonal(
                    tooltip: material.deleteButtonTooltip,
                    color: Theme.of(context).colorScheme.error,
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () =>
                        Navigator.of(context).pop(const DeleteSubscription()),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: _subscription == null ? null : _save,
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
}
