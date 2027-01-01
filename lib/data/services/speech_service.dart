import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Why listening did not give any words.
enum SpeechProblem {
  /// The phone has no speech recognition, or it refused to start.
  unavailable,

  /// The user did not allow the microphone.
  noPermission,

  /// Nothing was said, or nothing was understood.
  noSpeech,

  /// The phone cannot recognise the language asked for.
  language,

  /// Recognition needs a network that is not there.
  network,
}

/// Turns what the user says into text.
abstract interface class SpeechService {
  /// Starts listening in the language [localeId] (like `vi_VN`). [onText]
  /// gets everything heard so far each time it grows, [onProblem] says why
  /// nothing came, and [onDone] is called once when listening has ended,
  /// however it ended. [onLevel] gets how loud the voice is right now, from
  /// 0 to 1, where the phone tells.
  ///
  /// False when listening could not start; [onProblem] has said why.
  Future<bool> start({
    required String localeId,
    required ValueChanged<String> onText,
    required ValueChanged<SpeechProblem> onProblem,
    required VoidCallback onDone,
    ValueChanged<double>? onLevel,
  });

  Future<void> stop();
}

/// Uses the speech recognition that comes with the phone, so the app ships
/// no model of its own. On many phones the sound is sent to the maker of
/// the phone's system to be recognised.
class SystemSpeechService implements SpeechService {
  final _speech = SpeechToText();
  bool _isReady = false;
  VoidCallback? _onDone;
  ValueChanged<SpeechProblem>? _onProblem;
  Timer? _quiet;

  void _finish() {
    _quiet?.cancel();
    final onDone = _onDone;
    _onDone = null;
    _onProblem = null;
    onDone?.call();
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus) {
      _finish();
    } else if (status == SpeechToText.notListeningStatus) {
      // The last words may still be on their way; "done" follows them. If
      // it never comes, this ends the listening.
      _quiet?.cancel();
      _quiet = Timer(const Duration(seconds: 2), _finish);
    } else {
      _quiet?.cancel();
    }
  }

  void _onError(SpeechRecognitionError error) {
    debugPrint('SystemSpeechService: ${error.errorMsg}');
    _onProblem?.call(switch (error.errorMsg) {
      'error_no_match' || 'error_speech_timeout' => SpeechProblem.noSpeech,
      'error_permission' => SpeechProblem.noPermission,
      'error_language_not_supported' ||
      'error_language_unavailable' => SpeechProblem.language,
      'error_network' ||
      'error_network_timeout' ||
      'error_server' ||
      'error_server_disconnected' => SpeechProblem.network,
      _ => SpeechProblem.unavailable,
    });
    _finish();
  }

  /// The phone's name for [localeId], or null to listen in the phone's own
  /// language when it has none for it.
  Future<String?> _localeFor(String localeId) async {
    String plain(String id) => id.replaceAll('-', '_').toLowerCase();
    final locales = await _speech.locales();
    if (locales.isEmpty) return localeId;
    final wanted = plain(localeId);
    final language = wanted.split('_').first;
    for (final locale in locales) {
      if (plain(locale.localeId) == wanted) return locale.localeId;
    }
    for (final locale in locales) {
      if (plain(locale.localeId).split('_').first == language) {
        return locale.localeId;
      }
    }
    return null;
  }

  @override
  Future<bool> start({
    required String localeId,
    required ValueChanged<String> onText,
    required ValueChanged<SpeechProblem> onProblem,
    required VoidCallback onDone,
    ValueChanged<double>? onLevel,
  }) async {
    try {
      _isReady =
          _isReady ||
          await _speech.initialize(onStatus: _onStatus, onError: _onError);
      if (!_isReady) {
        onProblem(
          await _speech.hasPermission
              ? SpeechProblem.unavailable
              : SpeechProblem.noPermission,
        );
        return false;
      }
      _onDone = onDone;
      _onProblem = onProblem;
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: await _localeFor(localeId),
          listenFor: const Duration(seconds: 60),
          pauseFor: const Duration(seconds: 4),
          partialResults: true,
          cancelOnError: true,
        ),
        onResult: (result) => onText(result.recognizedWords),
        // The phone reports decibels from about -2 (quiet) to 10 (loud).
        onSoundLevelChange: onLevel == null
            ? null
            : (level) => onLevel(((level + 2) / 12).clamp(0.0, 1.0)),
      );
      return true;
    } on Exception catch (error) {
      debugPrint('SystemSpeechService failed: $error');
      _onDone = null;
      _onProblem = null;
      onProblem(SpeechProblem.unavailable);
      return false;
    }
  }

  @override
  Future<void> stop() async {
    await _speech.stop();
    _finish();
  }
}
