import 'package:flutter/material.dart';

import '../../../../domain/models/companion_mood.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/companion_character.dart';
import '../../blocking/view_models/blocked_apps_view_model.dart';
import '../../blocking/views/apps_picker.dart';
import '../../blocking/views/permission_card.dart';
import '../../settings/view_models/settings_view_model.dart';

/// First run: meet the companion, pick apps to use less, grant the
/// permission that lets it step in.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.settings,
    required this.apps,
    required this.onFinished,
  });

  final SettingsViewModel settings;
  final BlockedAppsViewModel apps;
  final VoidCallback onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _welcome = 0;
  static const _apps = 1;
  static const _permission = 2;

  late final _name = TextEditingController(text: widget.settings.companionName);
  int _step = _welcome;

  /// Without blocking support there is no permission to ask for.
  int get _lastStep => widget.apps.isSupported ? _permission : _apps;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step == _welcome) await widget.settings.setCompanionName(_name.text);
    if (_step < _lastStep) {
      setState(() => _step++);
      return;
    }
    await widget.settings.completeOnboarding();
    widget.onFinished();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.apps,
          builder: (context, _) {
            final isLast = _step == _lastStep;
            final waitingForPermission =
                _step == _permission && !widget.apps.isPermissionGranted;
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: SingleChildScrollView(
                        key: ValueKey(_step),
                        child: switch (_step) {
                          _welcome => _WelcomeStep(name: _name),
                          _apps => _AppsStep(viewModel: widget.apps),
                          _ => _PermissionStep(viewModel: widget.apps),
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: _next,
                    child: Text(
                      waitingForPermission
                          ? l10n.notNow
                          : (isLast ? l10n.getStarted : l10n.next),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          body,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
      ],
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.name});

  final TextEditingController name;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.xl),
        const Center(
          child: CompanionCharacter(mood: CompanionMood.happy, size: 180),
        ),
        const SizedBox(height: AppSpacing.xl),
        _StepHeader(
          title: l10n.onboardingWelcomeTitle,
          body: l10n.onboardingWelcomeBody,
        ),
        TextField(
          controller: name,
          textCapitalization: TextCapitalization.words,
          maxLength: 20,
          decoration: InputDecoration(
            labelText: l10n.onboardingNameLabel,
            counterText: '',
          ),
        ),
      ],
    );
  }
}

class _AppsStep extends StatelessWidget {
  const _AppsStep({required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        _StepHeader(title: l10n.appsTitle, body: l10n.appsBody),
        AppsPicker(viewModel: viewModel),
      ],
    );
  }
}

class _PermissionStep extends StatelessWidget {
  const _PermissionStep({required this.viewModel});

  final BlockedAppsViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.permissionTitle,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.lg),
        PermissionCard(viewModel: viewModel),
      ],
    );
  }
}
