import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/wake_repository.dart';
import '../../../../domain/models/wake.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import 'mission_text.dart';

/// Shows how getting up has gone: the days in a row on time and the last
/// alarms that were answered.
Future<void> showWakeHistory(BuildContext context) => showModalBottomSheet(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  builder: (context) =>
      WakeHistory(wakeRepository: context.read<WakeRepository>()),
);

class WakeHistory extends StatefulWidget {
  const WakeHistory({super.key, required this.wakeRepository, this.clock});

  final WakeRepository wakeRepository;
  final DateTime Function()? clock;

  @override
  State<WakeHistory> createState() => _WakeHistoryState();
}

class _WakeHistoryState extends State<WakeHistory> {
  late final Future<(int, List<Wake>)> _loaded = _load();

  Future<(int, List<Wake>)> _load() async {
    final today = (widget.clock ?? DateTime.now)();
    return (
      await widget.wakeRepository.streak(today),
      await widget.wakeRepository.recent(),
    );
  }

  static String _span(int seconds) {
    final minutes = seconds ~/ 60;
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return SafeArea(
      child: FutureBuilder(
        future: _loaded,
        builder: (context, snapshot) {
          final (streak, wakes) = snapshot.data ?? (0, const <Wake>[]);
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.7,
            ),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              children: [
                Text(l10n.wakeTitle, style: theme.textTheme.titleLarge),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Icon(
                      LucideIcons.sunset,
                      size: 32,
                      color: scheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.sm + 4),
                    Expanded(
                      child: Text(
                        l10n.wakeStreak(streak),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                if (wakes.isEmpty &&
                    snapshot.connectionState == ConnectionState.done)
                  Text(
                    l10n.wakeEmpty,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                for (final wake in wakes)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      wake.isEmergency
                          ? LucideIcons.triangle_exclamation_point
                          : wake.mission.icon,
                      color: wake.isOnTime ? AppColors.meadow : scheme.outline,
                    ),
                    title: Text(
                      DateFormat.MMMEd(locale).add_Hm().format(wake.rangAt),
                    ),
                    subtitle: Text(
                      wake.isEmergency
                          ? l10n.wakeEmergency
                          : l10n.wakeUpIn(_span(wake.seconds)),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
