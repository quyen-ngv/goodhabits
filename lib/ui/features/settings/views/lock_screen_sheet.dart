import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../../config/links.dart';
import '../../../../data/repositories/lock_screen_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/day_scene.dart';
import '../../../core/widgets/lock_picture.dart';

/// Shows how the lock screen would look and switches the picture on or off.
Future<void> showLockScreenSheet(
  BuildContext context,
  LockScreenRepository repository,
) => showAppSheet<void>(
  context: context,
  builder: (_) => LockScreenSheet(repository: repository),
);

class LockScreenSheet extends StatefulWidget {
  const LockScreenSheet({super.key, required this.repository});

  final LockScreenRepository repository;

  @override
  State<LockScreenSheet> createState() => _LockScreenSheetState();
}

class _LockScreenSheetState extends State<LockScreenSheet> {
  late final Future<LockPreview?> _preview = widget.repository.preview(
    DayPhase.at(DateTime.now()).name,
  );
  late bool _isOn = widget.repository.isOn;
  bool _isBusy = false;

  Future<void> _switch(bool isOn) async {
    setState(() {
      _isOn = isOn;
      _isBusy = true;
    });
    final isDone = await widget.repository.setOn(isOn);
    if (!mounted) return;
    setState(() {
      _isOn = widget.repository.isOn;
      _isBusy = false;
    });
    if (!isDone) {
      AppToast.of(context).show(AppLocalizations.of(context).lockFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.lockTitle, style: theme.textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Center(
            child: SizedBox(height: 340, child: _Phone(preview: _preview)),
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            key: const ValueKey('lock-screen-switch'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.lockShow),
            value: _isOn,
            onChanged: _isBusy ? null : _switch,
          ),
          Text(
            theme.platform == TargetPlatform.iOS
                ? l10n.lockShowHintIos
                : l10n.lockShowHint,
            style: muted,
          ),
          if (theme.platform == TargetPlatform.iOS && _isOn) ...[
            const SizedBox(height: AppSpacing.md),
            Text(l10n.lockIosIntro, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            for (final (index, step) in [
              l10n.lockIosTime,
              // The name it has in the Shortcuts app, which is not translated.
              l10n.lockIosAction('Lock screen picture'),
              l10n.lockIosSet,
              l10n.lockIosRepeat,
            ].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 28,
                      child: Text(
                        '${index + 1}.',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Expanded(
                      child: Text(step, style: theme.textTheme.bodyMedium),
                    ),
                  ],
                ),
              ),
            FilledButton.icon(
              onPressed: () => Links.open('shortcuts://'),
              icon: const Icon(LucideIcons.external_link, size: 18),
              label: Text(l10n.lockIosOpen),
            ),
          ],
        ],
      ),
    );
  }
}

/// The picture as it looks on the phone, with the system's clock over it.
class _Phone extends StatelessWidget {
  const _Phone({required this.preview});

  final Future<LockPreview?> preview;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: preview,
    builder: (context, snapshot) {
      final layers = snapshot.data;
      final now = DateTime.now();
      final language = AppLocalizations.of(context).localeName;
      Widget picture(Uint8List bytes, {BoxFit fit = BoxFit.fill}) =>
          Image.memory(
            bytes,
            fit: fit,
            alignment: Alignment.bottomCenter,
            gaplessPlayback: true,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          );
      return AspectRatio(
        aspectRatio: layers == null ? 9 / 19.5 : layers.width / layers.height,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.tile),
          child: ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: layers == null
                ? null
                : LayoutBuilder(
                    builder: (context, box) {
                      final w = box.maxWidth;
                      final h = box.maxHeight;
                      const stand = lockCompanionBox;
                      Widget line(String text, double top, double size) =>
                          Positioned(
                            top: h * top,
                            left: 0,
                            right: 0,
                            child: Text(
                              text,
                              textAlign: TextAlign.center,
                              textScaler: TextScaler.noScaling,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: h * size,
                                height: 1,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          );
                      return Stack(
                        fit: StackFit.expand,
                        children: [
                          picture(layers.back),
                          Positioned.fromRect(
                            rect: Rect.fromLTRB(
                              w * stand.left,
                              h * stand.top,
                              w * stand.right,
                              h * stand.bottom,
                            ),
                            child: picture(
                              layers.companion,
                              fit: BoxFit.contain,
                            ),
                          ),
                          picture(layers.words),
                          line(
                            DateFormat.MMMEd(language).format(now),
                            0.10,
                            0.022,
                          ),
                          line(DateFormat('H:mm').format(now), 0.145, 0.10),
                        ],
                      );
                    },
                  ),
          ),
        ),
      );
    },
  );
}
