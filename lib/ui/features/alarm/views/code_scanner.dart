import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';

/// The camera, reading barcodes and QR codes on the phone itself. Every
/// code it reads goes to [onCode]; [onUnavailable] is called when the
/// camera cannot be used.
class CodeScanner extends StatelessWidget {
  const CodeScanner({super.key, required this.onCode, this.onUnavailable});

  final ValueChanged<String> onCode;
  final VoidCallback? onUnavailable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: MobileScanner(
        onDetect: (capture) {
          for (final barcode in capture.barcodes) {
            final code = barcode.rawValue;
            if (code != null && code.isNotEmpty) onCode(code);
          }
        },
        errorBuilder: (context, error) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => onUnavailable?.call(),
          );
          return ColoredBox(
            color: theme.colorScheme.surfaceContainerHighest,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Text(
                  l10n.missionScanNoCamera,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A page that reads one code and closes with it: for choosing the code
/// that will quiet an alarm.
class ScanCodeScreen extends StatefulWidget {
  const ScanCodeScreen({super.key});

  @override
  State<ScanCodeScreen> createState() => _ScanCodeScreenState();
}

class _ScanCodeScreenState extends State<ScanCodeScreen> {
  bool _isDone = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.missionScanChoose)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.missionScanPrompt,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: CodeScanner(
                  onCode: (code) {
                    // The camera goes on reading the same code many times.
                    if (_isDone) return;
                    _isDone = true;
                    Navigator.of(context).pop(code);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
