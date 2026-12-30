import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../view_models/settings_view_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.viewModel});

  final SettingsViewModel viewModel;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// Each language is shown in its own name so it can be found from any
  /// current language.
  static const _nativeNames = {
    'en': 'English',
    'de': 'Deutsch',
    'fr': 'Français',
    'es': 'Español',
    'vi': 'Tiếng Việt',
  };

  late final _name = TextEditingController(
    text: widget.viewModel.companionName,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = widget.viewModel;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) => RadioGroup<String?>(
          groupValue: viewModel.locale?.languageCode,
          onChanged: (code) =>
              viewModel.setLocale(code == null ? null : Locale(code)),
          child: ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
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
              ListTile(
                title: Text(l10n.settingsApps),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(Routes.apps),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                child: Text(
                  l10n.language,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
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
}
