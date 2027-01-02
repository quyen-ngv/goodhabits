import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_toast.dart';
import 'week_card.dart';

/// Shows the card as it will be sent, with a button to send it.
Future<void> showWeekCardSheet(
  BuildContext context, {
  required WeekCardContent content,
  required Future<String> Function(Uint8List png) save,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => _WeekCardSheet(content: content, save: save),
);

class _WeekCardSheet extends StatefulWidget {
  const _WeekCardSheet({required this.content, required this.save});

  final WeekCardContent content;

  /// Keeps the picture as a file and returns where it is.
  final Future<String> Function(Uint8List png) save;

  @override
  State<_WeekCardSheet> createState() => _WeekCardSheetState();
}

class _WeekCardSheetState extends State<_WeekCardSheet> {
  final _button = GlobalKey();
  Uint8List? _picture;
  bool _hasError = false;
  bool _isSharing = false;

  @override
  void initState() {
    super.initState();
    _draw();
  }

  Future<void> _draw() async {
    try {
      final picture = await renderWeekCardPng(widget.content);
      if (mounted) setState(() => _picture = picture);
    } on Exception catch (error, stackTrace) {
      debugPrint('Drawing the week card failed: $error\n$stackTrace');
      if (mounted) setState(() => _hasError = true);
    }
  }

  Future<void> _share(Uint8List picture) async {
    final toast = AppToast.of(context);
    final failed = AppLocalizations.of(context).loadError;
    // On an iPad the share sheet points at what opened it.
    final box = _button.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _isSharing = true);
    try {
      final path = await widget.save(picture);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path, mimeType: 'image/png')],
          sharePositionOrigin: origin,
        ),
      );
    } on Exception catch (error) {
      debugPrint('Sharing the week card failed: $error');
      toast.show(failed, tone: ToastTone.warning);
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picture = _picture;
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
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.55,
              ),
              child: AspectRatio(
                aspectRatio: weekCardWidth / weekCardHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  child: picture != null
                      ? Image.memory(
                          picture,
                          semanticLabel: widget.content.spoken,
                        )
                      : Center(
                          child: _hasError
                              ? Text(l10n.loadError)
                              : const CircularProgressIndicator(),
                        ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          KeyedSubtree(
            key: _button,
            child: FilledButton.icon(
              key: const ValueKey('week-share'),
              onPressed: picture == null || _isSharing
                  ? null
                  : () => _share(picture),
              icon: const Icon(LucideIcons.share),
              label: Text(l10n.weekCardShare),
            ),
          ),
        ],
      ),
    );
  }
}
