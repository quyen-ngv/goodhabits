import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../data/repositories/settings_repository.dart';
import '../../l10n/app_localizations.dart';
import 'widgets/app_dialog.dart';

/// Whether something may be sent to the companion's model. That is allowed
/// while the app is set up; whoever turned it off, or set the app up before
/// it was said there, is told what is sent and to whom, and asked. Where there is no server nothing is sent, so nothing is
/// asked.
Future<bool> mayAskAssistant(BuildContext context) async {
  final settings = context.read<SettingsRepository?>();
  if (settings == null || settings.assistantServerUrl.trim().isEmpty) {
    return true;
  }
  if (settings.allowsAssistant ?? false) return true;
  final l10n = AppLocalizations.of(context);
  final isAllowed = await showConfirmDialog(
    context,
    title: l10n.aiConsentTitle(settings.companionName),
    message: l10n.aiConsentBody(settings.companionName),
    confirmLabel: l10n.aiConsentAllow,
    icon: LucideIcons.sparkles,
  );
  if (isAllowed) await settings.setAllowsAssistant(true);
  return isAllowed;
}
