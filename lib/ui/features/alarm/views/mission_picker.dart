import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';

import '../../../../domain/models/alarm_mission.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../alarm_trial.dart';
import 'code_scanner.dart';
import 'mission_text.dart';

/// Asks how an alarm is turned off. Gives back what was chosen, or null
/// when the sheet was closed without choosing.
///
/// [allowsScan] is off where no code can be kept with the choice.
Future<AlarmTrial?> showMissionPicker(
  BuildContext context, {
  required AlarmMission initial,
  String? scanCode,
  String title = '',
  bool allowsScan = true,
}) => showModalBottomSheet<AlarmTrial>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) => MissionPicker(
    initial: initial,
    scanCode: scanCode,
    title: title,
    allowsScan: allowsScan,
    onDone: (choice) => Navigator.of(context).pop(choice),
  ),
);

/// The ways of turning an alarm off, each with a line that says what it
/// asks for, the easiest first.
class MissionPicker extends StatefulWidget {
  const MissionPicker({
    super.key,
    required this.initial,
    required this.onDone,
    this.scanCode,
    this.title = '',
    this.allowsScan = true,
  });

  final AlarmMission initial;
  final String? scanCode;

  /// The name of the alarm, shown when it is tried out.
  final String title;
  final bool allowsScan;
  final ValueChanged<AlarmTrial> onDone;

  @override
  State<MissionPicker> createState() => _MissionPickerState();
}

class _MissionPickerState extends State<MissionPicker> {
  static const _plain = [
    AlarmMission.hold,
    AlarmMission.match,
    AlarmMission.shake,
    AlarmMission.steps,
  ];
  static const _sums = [
    AlarmMission.mathEasy,
    AlarmMission.mathMedium,
    AlarmMission.mathHard,
  ];

  late AlarmMission _mission =
      widget.initial == AlarmMission.scan && !widget.allowsScan
      ? AlarmMission.standard
      : widget.initial;
  late String? _scanCode = widget.scanCode;

  /// A scan with no code chosen could never be done.
  bool get _isReady => _mission != AlarmMission.scan || _scanCode != null;

  AlarmTrial get _choice => AlarmTrial(
    title: widget.title,
    mission: _mission,
    scanCode: _mission == AlarmMission.scan ? _scanCode : null,
  );

  Future<void> _chooseCode() async {
    final code = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const ScanCodeScreen()),
    );
    if (code == null || !mounted) return;
    setState(() {
      _scanCode = code;
      _mission = AlarmMission.scan;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.alarmMissionTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    l10n.alarmMissionBody,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final mission in _plain)
                    _Option(
                      key: ValueKey('mission-${mission.name}'),
                      icon: mission.icon,
                      title: mission.label(l10n),
                      body: mission.body(l10n),
                      isSelected: _mission == mission,
                      onTap: () => setState(() => _mission = mission),
                    ),
                  _Option(
                    key: const ValueKey('mission-math'),
                    icon: LucideIcons.calculator,
                    title: l10n.missionMath,
                    body: l10n.missionMathBody(AlarmGoal.rounds),
                    isSelected: _mission.isMath,
                    onTap: () => setState(() {
                      if (!_mission.isMath) _mission = AlarmMission.mathEasy;
                    }),
                    footer: !_mission.isMath
                        ? null
                        : Wrap(
                            spacing: AppSpacing.sm,
                            children: [
                              for (final level in _sums)
                                ChoiceChip(
                                  showCheckmark: false,
                                  label: Text(switch (level) {
                                    AlarmMission.mathEasy =>
                                      l10n.missionMathEasy,
                                    AlarmMission.mathMedium =>
                                      l10n.missionMathMedium,
                                    _ => l10n.missionMathHard,
                                  }),
                                  selected: _mission == level,
                                  onSelected: (_) =>
                                      setState(() => _mission = level),
                                ),
                            ],
                          ),
                  ),
                  if (widget.allowsScan)
                    _Option(
                      key: const ValueKey('mission-scan'),
                      icon: AlarmMission.scan.icon,
                      title: l10n.missionScan,
                      body: l10n.missionScanBody,
                      isSelected: _mission == AlarmMission.scan,
                      onTap: () {
                        if (_scanCode == null) {
                          _chooseCode();
                        } else {
                          setState(() => _mission = AlarmMission.scan);
                        }
                      },
                      footer: _mission != AlarmMission.scan
                          ? null
                          : Row(
                              children: [
                                if (_scanCode != null) ...[
                                  Icon(
                                    LucideIcons.circle_check,
                                    size: 18,
                                    color: AppColors.meadow,
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Expanded(child: Text(l10n.missionScanSaved)),
                                ],
                                TextButton(
                                  onPressed: _chooseCode,
                                  child: Text(
                                    _scanCode == null
                                        ? l10n.missionScanChoose
                                        : l10n.missionScanChange,
                                  ),
                                ),
                              ],
                            ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const ValueKey('mission-try'),
                    onPressed: !_isReady
                        ? null
                        : () => context.push(Routes.alarmTest, extra: _choice),
                    icon: const Icon(LucideIcons.play),
                    label: Text(l10n.missionTry),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 4),
                Expanded(
                  child: FilledButton(
                    key: const ValueKey('mission-save'),
                    onPressed: !_isReady ? null : () => widget.onDone(_choice),
                    child: Text(
                      MaterialLocalizations.of(context).saveButtonLabel,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.isSelected,
    required this.onTap,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String body;
  final bool isSelected;
  final VoidCallback onTap;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Semantics(
        selected: isSelected,
        button: true,
        child: Material(
          color: isSelected
              ? scheme.primaryContainer
              : scheme.surfaceContainerHigh,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.card),
            side: BorderSide(
              color: isSelected ? scheme.primary : Colors.transparent,
              width: 2,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        icon,
                        size: 32,
                        color: isSelected
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: isSelected
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurface,
                              ),
                            ),
                            Text(
                              body,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isSelected
                                    ? scheme.onPrimaryContainer
                                    : scheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isSelected)
                        Icon(
                          LucideIcons.circle_check,
                          color: scheme.onPrimaryContainer,
                        ),
                    ],
                  ),
                  if (footer != null) ...[
                    const SizedBox(height: AppSpacing.sm),
                    footer!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
