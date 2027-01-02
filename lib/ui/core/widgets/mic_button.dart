import 'package:flutter/material.dart';
import 'app_toast.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../../data/services/speech_service.dart';
import '../../../l10n/app_localizations.dart';

/// The phone's name for the recogniser of the app language [languageCode].
String speechLocaleFor(String languageCode) =>
    const {
      'vi': 'vi_VN',
      'en': 'en_US',
      'de': 'de_DE',
      'es': 'es_ES',
      'fr': 'fr_FR',
      'ja': 'ja_JP',
      'ko': 'ko_KR',
      'zh': 'zh_CN',
      'pt': 'pt_BR',
      'it': 'it_IT',
      'nl': 'nl_NL',
      'ru': 'ru_RU',
      'sv': 'sv_SE',
    }[languageCode] ??
    'en_US';

/// Why listening gave no words, said in the user's language.
String speechProblemText(AppLocalizations l10n, SpeechProblem problem) =>
    switch (problem) {
      SpeechProblem.unavailable => l10n.voiceUnavailable,
      SpeechProblem.noPermission => l10n.voiceNoPermission,
      SpeechProblem.noSpeech => l10n.voiceNoSpeech,
      SpeechProblem.language => l10n.voiceLanguage,
      SpeechProblem.network => l10n.voiceNetwork,
    };

/// Lets the user speak into the text field of [controller]: what is heard
/// is written after what was already there, growing while they talk. Tap
/// again to stop; it also stops by itself after a pause.
///
/// Shows nothing where no [SpeechService] is provided.
class MicButton extends StatefulWidget {
  const MicButton({super.key, required this.controller});

  final TextEditingController controller;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> {
  SpeechService? _speech;
  bool _isListening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speech = Provider.of<SpeechService?>(context, listen: false);
  }

  @override
  void dispose() {
    if (_isListening) _speech?.stop();
    super.dispose();
  }

  Future<void> _toggle() async {
    final speech = _speech;
    if (speech == null) return;
    HapticFeedback.selectionClick();
    if (_isListening) {
      await speech.stop();
      return;
    }
    final before = widget.controller.text.trimRight();
    final toast = AppToast.of(context);
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    setState(() => _isListening = true);
    final hasStarted = await speech.start(
      localeId: speechLocaleFor(language),
      onText: (heard) {
        if (!mounted) return;
        final text = [before, heard].where((part) => part.isNotEmpty).join(' ');
        widget.controller.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
      },
      // Said in words, so a mic that stays silent explains itself.
      onProblem: (problem) => toast.show(
        speechProblemText(l10n, problem),
        tone: ToastTone.warning,
        icon: LucideIcons.mic_off,
      ),
      onDone: () {
        if (mounted) setState(() => _isListening = false);
      },
    );
    if (hasStarted || !mounted) return;
    setState(() => _isListening = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_speech == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: _isListening ? l10n.voiceStop : l10n.voiceStart,
      onPressed: _toggle,
      style: IconButton.styleFrom(
        backgroundColor: _isListening ? scheme.error : null,
        foregroundColor: _isListening
            ? scheme.onError
            : scheme.onSurfaceVariant,
      ),
      icon: Icon(_isListening ? LucideIcons.square : LucideIcons.mic),
    );
  }
}
