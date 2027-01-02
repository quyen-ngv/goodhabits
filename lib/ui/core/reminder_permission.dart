import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../data/services/reminder_service.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/app_toast.dart';

/// Says so when a reminder was just saved but the app may not show
/// notifications: otherwise it would simply never ring.
Future<void> warnIfSilent(BuildContext context) async {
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
