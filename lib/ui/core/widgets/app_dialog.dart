import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// The app's dialog: an optional picture in a soft circle, a short centred
/// title, what follows from the choice in a quieter line, and two buttons
/// of the same size with the safe one first. One look for every question
/// the app asks.
class _DialogShell extends StatelessWidget {
  const _DialogShell({
    this.icon,
    this.iconColor,
    required this.title,
    this.message,
    this.body,
    required this.actions,
  });

  final IconData? icon;
  final Color? iconColor;
  final String title;
  final String? message;
  final Widget? body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = iconColor ?? scheme.primary;
    return Dialog(
      backgroundColor: scheme.surfaceContainerLow,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.md + AppSpacing.xs,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (icon != null) ...[
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: tint, size: 28),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              if (message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (body != null) ...[
                const SizedBox(height: AppSpacing.md),
                body!,
              ],
              const SizedBox(height: AppSpacing.lg),
              Row(
                spacing: AppSpacing.sm,
                children: [
                  for (final action in actions) Expanded(child: action),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _buttonSize = Size(0, 48);

/// Asks a yes-or-no question. True only when the user chose [confirmLabel].
/// With [isDestructive] the confirming button is red, for what cannot be
/// taken back. With [waitSeconds] it can only be pressed after a countdown.
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  String? message,
  required String confirmLabel,
  IconData? icon,
  Color? iconColor,
  bool isDestructive = false,
  int waitSeconds = 0,
}) async {
  final isSure = await showDialog<bool>(
    context: context,
    builder: (context) {
      final scheme = Theme.of(context).colorScheme;
      return _DialogShell(
        icon: icon,
        iconColor: iconColor ?? (isDestructive ? scheme.error : null),
        title: title,
        message: message,
        actions: [
          FilledButton.tonal(
            style: FilledButton.styleFrom(minimumSize: _buttonSize),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          _WaitingButton(
            seconds: waitSeconds,
            style: FilledButton.styleFrom(
              minimumSize: _buttonSize,
              backgroundColor: isDestructive ? scheme.error : null,
              foregroundColor: isDestructive ? scheme.onError : null,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            label: confirmLabel,
          ),
        ],
      );
    },
  );
  return isSure ?? false;
}

/// Asks before [title] is deleted.
Future<bool> confirmDelete(BuildContext context, String title) {
  final l10n = AppLocalizations.of(context);
  return showConfirmDialog(
    context,
    title: l10n.deleteQuestion(title),
    confirmLabel: l10n.delete,
    icon: LucideIcons.trash,
    isDestructive: true,
  );
}

/// A button that counts [seconds] down before it can be pressed.
class _WaitingButton extends StatefulWidget {
  const _WaitingButton({
    required this.seconds,
    required this.style,
    required this.onPressed,
    required this.label,
  });

  final int seconds;
  final ButtonStyle style;
  final VoidCallback onPressed;
  final String label;

  @override
  State<_WaitingButton> createState() => _WaitingButtonState();
}

class _WaitingButtonState extends State<_WaitingButton> {
  late int _left = widget.seconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (_left <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _left--);
      if (_left <= 0) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    style: widget.style,
    onPressed: _left > 0 ? null : widget.onPressed,
    child: Text(
      _left > 0
          ? '${_left ~/ 60}:${(_left % 60).toString().padLeft(2, '0')}'
          : widget.label,
    ),
  );
}

/// Asks for one short line of text. Null when the user backed out.
Future<String?> showTextDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initial = '',
  String? hint,
  IconData? icon,
  int maxLength = 60,
}) {
  final text = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (context) => _DialogShell(
      icon: icon,
      title: title,
      body: TextField(
        controller: text,
        autofocus: true,
        maxLength: maxLength,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(hintText: hint, counterText: ''),
        onSubmitted: (value) => Navigator.of(context).pop(value),
      ),
      actions: [
        FilledButton.tonal(
          style: FilledButton.styleFrom(minimumSize: _buttonSize),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: _buttonSize),
          onPressed: () => Navigator.of(context).pop(text.text),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}
