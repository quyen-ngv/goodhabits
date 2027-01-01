import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Says text out loud with the phone's own voices.
abstract interface class SpeakService {
  /// Says [text] in [language] (`vi`, `en`, ...). Whatever was being said
  /// stops first. Nothing is said when the phone has no voice for it. Comes
  /// back when all of it is said, so that listening can wait for the end.
  Future<void> speak(String text, {required String language});

  Future<void> stop();
}

class SystemSpeakService implements SpeakService {
  final _tts = FlutterTts();

  /// The voice asked for per language; the phone falls back to what it has.
  static const _locales = {
    'vi': 'vi-VN',
    'en': 'en-US',
    'de': 'de-DE',
    'es': 'es-ES',
    'fr': 'fr-FR',
    'it': 'it-IT',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'nl': 'nl-NL',
    'pt': 'pt-BR',
    'ru': 'ru-RU',
    'sv': 'sv-SE',
    'zh': 'zh-CN',
  };

  /// Signs that are written but not said.
  static final _unspoken = RegExp(r'[*_#`~>|]+');

  @override
  Future<void> speak(String text, {required String language}) async {
    final words = text.replaceAll(_unspoken, ' ').trim();
    if (words.isEmpty) return;
    try {
      await _tts.stop();
      await _tts.awaitSpeakCompletion(true);
      await _tts.setLanguage(_locales[language] ?? language);
      await _tts.speak(words);
    } on Exception catch (error) {
      debugPrint('SpeakService: $error');
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on Exception catch (error) {
      debugPrint('SpeakService: $error');
    }
  }
}
