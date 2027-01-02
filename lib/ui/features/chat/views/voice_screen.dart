import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:provider/provider.dart';

import '../../plan/plan_gate.dart';
import '../../../../data/services/speak_service.dart';
import '../../../../data/services/speech_service.dart';
import '../../../../domain/models/companion_mood.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/companion_art.dart';
import '../../../core/widgets/companion_character.dart';
import '../../../core/widgets/entrance.dart';
import '../../../core/widgets/mic_button.dart';
import '../view_models/chat_view_model.dart';
import 'chat_panel.dart';

/// Talking to the companion: it stands in the middle and listens, the rings
/// around it follow the voice, and what was said is sent by itself once the
/// user stops speaking. The answer shows under it and is said out loud, and
/// then it listens again by itself. A tap cuts in while it speaks.
///
/// Nothing is heard or said once the screen or the app is out of sight.
///
/// Pops with true when something was sent.
class VoiceScreen extends StatefulWidget {
  const VoiceScreen({
    super.key,
    required this.chat,
    required this.companionName,
  });

  final ChatViewModel chat;
  final String companionName;

  @override
  State<VoiceScreen> createState() => _VoiceScreenState();
}

enum _Stage { listening, thinking, speaking, resting }

class _VoiceScreenState extends State<VoiceScreen>
    with SingleTickerProviderStateMixin {
  /// Bars of the wave under the companion.
  static const _bars = 31;

  SpeechService? _speech;
  SpeakService? _voice;

  /// Whether answers are said out loud as well as shown.
  bool _speaks = true;
  late final Ticker _ticker = createTicker(_onTick);
  late final AppLifecycleListener _lifecycle;

  /// Whether the app is in the background.
  bool _isAway = false;

  /// Whether the phone asks for less motion: nothing swings then.
  bool _isStill = false;

  /// Goes up with each answer said or cut short, to tell the end of an
  /// earlier one from the current.
  int _spoken = 0;

  /// What the picture is drawn from: seconds passed, the voice smoothed, and
  /// the last moments of it for the wave.
  final _wave = ValueNotifier<_Wave>(
    _Wave(0, 0, List<double>.filled(_bars, 0)),
  );
  Duration _last = Duration.zero;
  double _level = 0;

  _Stage _stage = _Stage.resting;
  String _heard = '';
  String? _reply;
  String? _problem;
  bool _hasSent = false;
  bool _hasStarted = false;
  int _cheers = 0;

  /// Goes up with each answer, so each one is written out anew.
  int _replies = 0;

  @override
  void initState() {
    super.initState();
    // Hidden, not merely inactive: asking for the microphone is that too.
    _lifecycle = AppLifecycleListener(
      onHide: _goAway,
      onShow: () => _isAway = false,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _isStill = MediaQuery.disableAnimationsOf(context);
    _syncTicker();
    _speech = Provider.of<SpeechService?>(context, listen: false);
    _voice = Provider.of<SpeakService?>(context, listen: false);
    if (!_hasStarted) {
      _hasStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _listen());
    }
  }

  @override
  void dispose() {
    final wasListening = _stage == _Stage.listening;
    // At rest first: the end of the listening may be told right away.
    _stage = _Stage.resting;
    if (wasListening) _speech?.stop();
    _voice?.stop();
    _lifecycle.dispose();
    _ticker.dispose();
    _wave.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    // About 30 pictures a second are plenty for a wave.
    if (elapsed - _last < const Duration(milliseconds: 33)) return;
    _last = elapsed;
    final before = _wave.value;
    final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    // Rises with the voice at once, falls back slowly. The phone does not
    // tell how loud its own voice is, so that one is made up.
    final target = switch (_stage) {
      _Stage.listening => _level,
      _Stage.speaking =>
        0.3 + 0.35 * (math.sin(seconds * 9) * math.sin(seconds * 3.7)).abs(),
      _ => 0.0,
    };
    final smooth = target > before.level
        ? before.level + (target - before.level) * 0.6
        : before.level + (target - before.level) * 0.18;
    _wave.value = _Wave(seconds, smooth, [...before.history.skip(1), smooth]);
  }

  void _setStage(_Stage stage) {
    if (!mounted) return;
    setState(() => _stage = stage);
    _syncTicker();
  }

  /// Runs the picture while something is going on, unless it has to be
  /// still.
  void _syncTicker() {
    final moves = _stage != _Stage.resting && !_isStill;
    if (moves && !_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    } else if (!moves && _ticker.isActive) {
      _ticker.stop();
      _level = 0;
      _wave.value = _Wave(0, 0, List<double>.filled(_bars, 0));
    }
  }

  /// Starts listening. [isFollowUp] when it does so by itself after an
  /// answer: silence is then no problem to speak of.
  Future<void> _listen({bool isFollowUp = false}) async {
    final speech = _speech;
    if (speech == null || _stage != _Stage.resting || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    HapticFeedback.selectionClick();
    setState(() {
      _heard = '';
      _problem = null;
    });
    _setStage(_Stage.listening);
    // It does not listen to itself.
    await _voice?.stop();
    if (!mounted || _stage != _Stage.listening) return;
    final hasStarted = await speech.start(
      localeId: speechLocaleFor(language),
      onText: (heard) {
        if (mounted) setState(() => _heard = heard);
      },
      onLevel: (level) => _level = level,
      onProblem: (problem) {
        if (!mounted) return;
        if (isFollowUp && problem == SpeechProblem.noSpeech) return;
        setState(() => _problem = speechProblemText(l10n, problem));
      },
      onDone: _onHeard,
    );
    if (!hasStarted) {
      _setStage(_Stage.resting);
    } else if (!mounted || _isAway) {
      // Left while the microphone was still being opened.
      await speech.stop();
    }
  }

  /// The app went to the background: no listening and no talking there.
  void _goAway() {
    _isAway = true;
    _spoken++;
    final wasListening = _stage == _Stage.listening;
    // An answer on its way still comes, to be read on return. What was half
    // said is dropped, which is why it rests before the listening ends.
    if (_stage != _Stage.thinking) _setStage(_Stage.resting);
    if (wasListening) _speech?.stop();
    _voice?.stop();
  }

  /// Whether the talk may go on by itself: the screen is in front.
  bool get _isInFront =>
      mounted && !_isAway && (ModalRoute.of(context)?.isCurrent ?? true);

  /// Says [reply] out loud, and comes back when it is said or cut short.
  /// True when nothing came in between.
  Future<bool> _say(String reply, String language) async {
    final voice = _voice;
    if (voice == null || !_speaks) return true;
    final turn = ++_spoken;
    _setStage(_Stage.speaking);
    // A voice that broke off may never report its end.
    await voice
        .speak(reply, language: language)
        .timeout(
          Duration(seconds: 5, milliseconds: reply.length * 200),
          onTimeout: () {},
        );
    return mounted && turn == _spoken;
  }

  /// Cuts the answer short and listens.
  void _interrupt() {
    if (_stage != _Stage.speaking) return;
    _spoken++;
    _setStage(_Stage.resting);
    _listen(isFollowUp: true);
  }

  /// Listening is over: what was heard goes to the companion by itself.
  Future<void> _onHeard() async {
    if (!mounted || _stage != _Stage.listening) return;
    final text = _heard.trim();
    if (text.isEmpty) {
      _setStage(_Stage.resting);
      return;
    }
    if (!mayAdd(context)) {
      _setStage(_Stage.resting);
      return;
    }
    _setStage(_Stage.thinking);
    _hasSent = true;
    final chat = widget.chat;
    final language = Localizations.localeOf(context).languageCode;
    // An earlier answer may still be on its way; what was just said waits
    // for it instead of being dropped.
    // It is sent even when the screen was closed meanwhile.
    await _whenChatIsFree();
    await chat.send(text);
    if (!mounted) return;
    final reply = chat.lastReply;
    final hasFailed = chat.messages.lastOrNull?.isError ?? true;
    setState(() {
      _reply = reply;
      _replies++;
      _cheers++;
    });
    HapticFeedback.lightImpact();
    if (reply == null || !_isInFront) {
      _setStage(_Stage.resting);
      return;
    }
    final isReadByPhone =
        (_voice == null || !_speaks) &&
        MediaQuery.accessibleNavigationOf(context);
    if (!await _say(reply, language)) return;
    _setStage(_Stage.resting);
    // A screen reader that reads the answer would be heard as the user.
    if (hasFailed || isReadByPhone || !_isInFront) return;
    await _listen(isFollowUp: true);
  }

  Future<void> _whenChatIsFree() async {
    final chat = widget.chat;
    if (!chat.isThinking) return;
    final free = Completer<void>();
    void check() {
      if (!chat.isThinking && !free.isCompleted) free.complete();
    }

    chat.addListener(check);
    try {
      await free.future;
    } finally {
      chat.removeListener(check);
    }
  }

  /// One of the ways to say "thinking", another for each thing said.
  String _thinkingWord(AppLocalizations l10n) {
    final words = l10n.chatThinkingWords.split('|');
    return words[_replies % words.length];
  }

  void _onMic() {
    switch (_stage) {
      case _Stage.listening:
        HapticFeedback.selectionClick();
        _speech?.stop();
      case _Stage.resting:
        _listen();
      case _Stage.speaking:
        _interrupt();
      case _Stage.thinking:
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isListening = _stage == _Stage.listening;
    final isThinking = _stage == _Stage.thinking;
    final isSpeaking = _stage == _Stage.speaking;
    final status = switch (_stage) {
      _Stage.listening => l10n.voiceListening,
      _Stage.thinking => '${_thinkingWord(l10n)}…',
      _Stage.speaking => l10n.voiceSpeaking(widget.companionName),
      _Stage.resting => l10n.voiceTapToSpeak,
    };
    // The words heard as they come; the answer until the next ones do.
    final showsHeard =
        isThinking || (isListening && (_heard.isNotEmpty || _reply == null));
    final words = showsHeard ? _heard : _problem ?? _reply ?? '';
    return PopScope<bool>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(_hasSent);
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: const Color(0xFF0B1030),
          body: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1B1F5C), Color(0xFF0B1030)],
              ),
            ),
            child: SafeArea(
              // A tap anywhere cuts in; the key below says so to screen
              // readers.
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                excludeFromSemantics: true,
                onTap: isSpeaking ? _interrupt : null,
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          icon: const Icon(LucideIcons.x),
                          color: Colors.white,
                          onPressed: () => Navigator.of(context).pop(_hasSent),
                        ),
                        const Spacer(),
                        if (_voice != null)
                          IconButton(
                            tooltip: _speaks
                                ? l10n.voiceMute
                                : l10n.voiceUnmute,
                            icon: Icon(
                              _speaks
                                  ? LucideIcons.volume_2
                                  : LucideIcons.volume_x,
                            ),
                            color: Colors.white,
                            onPressed: () {
                              setState(() => _speaks = !_speaks);
                              if (!_speaks) _interrupt();
                            },
                          ),
                      ],
                    ),
                    Expanded(
                      flex: 5,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          painter: _RingsPainter(_wave, isThinking: isThinking),
                          child: Center(
                            child: _Swaying(
                              wave: _wave,
                              isThinking: isThinking,
                              child: CompanionCharacter(
                                mood: _stage == _Stage.resting
                                    ? CompanionMood.waiting
                                    : CompanionMood.happy,
                                size: 168,
                                growth: 0.35,
                                cheers: _cheers,
                                // While it speaks a tap on it cuts in.
                                isInteractive: !isSpeaking,
                                isPettable: !isSpeaking,
                                colors: const CompanionColors(
                                  body: Color(0xFFFFFBEB),
                                  face: Color(0xFF0F172A),
                                  plant: Color(0xFF34D399),
                                  flower: Color(0xFFFBBF24),
                                  muted: Color(0xD9FFFFFF),
                                  shadow: Color(0x33000000),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 56,
                      child: RepaintBoundary(
                        child: CustomPaint(
                          size: const Size(double.infinity, 56),
                          painter: _BarsPainter(_wave),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    // Each change of turn is announced.
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        status,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Center(
                        child: ContentWidth(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                              vertical: AppSpacing.sm,
                            ),
                            child: AnimatedSwitcher(
                              duration: AppMotion.quick,
                              child: TypedText(
                                key: ValueKey(showsHeard ? 0 : _replies + 1),
                                text: words,
                                // The answer is written out while it is said.
                                isTyped:
                                    !showsHeard &&
                                    _problem == null &&
                                    _reply != null,
                                builder: (shown) => Text(
                                  shown,
                                  semanticsLabel: words,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: Colors.white,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    _MicKey(
                      isListening: isListening,
                      isBusy: isThinking,
                      label: isListening
                          ? l10n.voiceStop
                          : isSpeaking
                          ? l10n.voiceInterrupt
                          : l10n.voiceStart,
                      onPressed: _onMic,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.voiceAutoSend,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.55),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One moment of the picture.
@immutable
class _Wave {
  const _Wave(this.time, this.level, this.history);

  /// Seconds since the picture started moving.
  final double time;

  /// How loud the voice is, 0..1, smoothed.
  final double level;

  /// The last moments of [level], oldest first.
  final List<double> history;
}

/// Moves the companion with the voice: it stretches with each word, its own
/// or the user's, and rocks from side to side while it thinks.
class _Swaying extends StatelessWidget {
  const _Swaying({
    required this.wave,
    required this.isThinking,
    required this.child,
  });

  final ValueListenable<_Wave> wave;
  final bool isThinking;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<_Wave>(
    valueListenable: wave,
    builder: (context, now, child) => Transform.rotate(
      angle: isThinking ? math.sin(now.time * 2.4) * 0.05 : 0,
      alignment: Alignment.bottomCenter,
      child: Transform.scale(
        scaleX: 1 - now.level * 0.03,
        scaleY: 1 + now.level * 0.08,
        alignment: Alignment.bottomCenter,
        child: child,
      ),
    ),
    child: child,
  );
}

/// Rings that spread from the companion like sound: wider and brighter the
/// louder the voice. While it thinks, a light runs around it instead.
class _RingsPainter extends CustomPainter {
  _RingsPainter(this.wave, {required this.isThinking}) : super(repaint: wave);

  final ValueListenable<_Wave> wave;
  final bool isThinking;

  static const _colors = [
    Color(0xFF7C9BFF),
    Color(0xFFB07CFF),
    Color(0xFF5BE3C4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final now = wave.value;
    final centre = size.center(Offset.zero);
    final reach = math.min(size.width, size.height) / 2;
    const inner = 96.0;
    // A soft light behind the companion that swells with the voice.
    canvas.drawCircle(
      centre,
      inner + 28 + now.level * 30,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                const Color(
                  0xFF7C9BFF,
                ).withValues(alpha: 0.30 + now.level * 0.25),
                const Color(0x007C9BFF),
              ],
            ).createShader(
              Rect.fromCircle(
                center: centre,
                radius: inner + 28 + now.level * 30,
              ),
            ),
    );
    if (isThinking) {
      final rect = Rect.fromCircle(center: centre, radius: inner + 14);
      canvas.drawArc(
        rect,
        now.time * 3.2,
        math.pi * 0.9,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..shader = SweepGradient(
            transform: GradientRotation(now.time * 3.2),
            colors: const [Color(0x007C9BFF), Color(0xFFB07CFF)],
            stops: const [0, 0.25],
          ).createShader(rect),
      );
      return;
    }
    for (var ring = 0; ring < 3; ring++) {
      // Each ring travels outwards and fades, one after the other.
      final travel = (now.time * 0.45 + ring / 3) % 1.0;
      final radius =
          inner + (reach - inner) * travel * (0.45 + now.level * 0.55);
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2 + now.level * 3
          ..color = _colors[ring].withValues(
            alpha: (1 - travel) * (0.18 + now.level * 0.6),
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) => old.isThinking != isThinking;
}

/// The voice of the last moments as bars, tallest in the middle.
class _BarsPainter extends CustomPainter {
  _BarsPainter(this.wave) : super(repaint: wave);

  final ValueListenable<_Wave> wave;

  @override
  void paint(Canvas canvas, Size size) {
    final now = wave.value;
    final count = now.history.length;
    const gap = 5.0;
    const width = 4.0;
    final total = count * width + (count - 1) * gap;
    final left = (size.width - total) / 2;
    final paint = Paint()..strokeCap = StrokeCap.round;
    for (var bar = 0; bar < count; bar++) {
      // The newest moment is in the middle and runs out to both sides.
      final age = (bar - count ~/ 2).abs();
      final level = now.history[count - 1 - age.clamp(0, count - 1)];
      final ripple = 0.5 + 0.5 * math.sin(now.time * 7 + bar * 0.9);
      final height = 4 + (size.height - 4) * level * (0.55 + 0.45 * ripple);
      final x = left + bar * (width + gap) + width / 2;
      paint
        ..strokeWidth = width
        ..color = Color.lerp(
          const Color(0xFF7C9BFF),
          const Color(0xFFB07CFF),
          bar / count,
        )!.withValues(alpha: 0.35 + 0.65 * level);
      canvas.drawLine(
        Offset(x, size.height / 2 - height / 2),
        Offset(x, size.height / 2 + height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => false;
}

/// The round key that starts and stops listening.
class _MicKey extends StatelessWidget {
  const _MicKey({
    required this.isListening,
    required this.isBusy,
    required this.label,
    required this.onPressed,
  });

  final bool isListening;
  final bool isBusy;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: !isBusy,
    label: label,
    child: AnimatedContainer(
      duration: AppMotion.quick,
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        image: isListening || isBusy ? null : AppPaint.lead,
        color: isListening
            ? const Color(0xFFFF5D73)
            : isBusy
            ? Colors.white.withValues(alpha: 0.14)
            : AppColors.lead,
        boxShadow: [
          if (!isBusy)
            BoxShadow(
              color:
                  (isListening
                          ? const Color(0xFFFF5D73)
                          : const Color(0xFF5F47FF))
                      .withValues(alpha: 0.45),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: isBusy ? null : onPressed,
          child: Icon(
            isListening ? LucideIcons.square : LucideIcons.mic,
            color: Colors.white.withValues(alpha: isBusy ? 0.4 : 1),
            size: 34,
          ),
        ),
      ),
    ),
  );
}
