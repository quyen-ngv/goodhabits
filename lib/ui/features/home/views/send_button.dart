import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';

/// The round arrow at the end of a message box; grey while [onPressed] is
/// null.
class SendButton extends StatelessWidget {
  const SendButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final canSend = onPressed != null;
    return Semantics(
      button: true,
      enabled: canSend,
      label: AppLocalizations.of(context).chatSend,
      child: SizedBox.square(
        dimension: kMinInteractiveDimension,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xs),
              // Ink, so the ripple shows on the disc.
              child: Ink(
                decoration: BoxDecoration(
                  image: canSend ? AppPaint.lead : null,
                  color: canSend ? AppColors.lead : scheme.outlineVariant,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.arrow_up,
                  color: canSend ? Colors.white : scheme.onSurfaceVariant,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
