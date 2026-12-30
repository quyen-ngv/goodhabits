import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../../../domain/models/companion_mood.dart';
import '../../../domain/models/plant.dart';
import 'companion_art.dart';

/// The companion: a single-colour pebble with two eyes and today's plant on
/// its head. It is drawn in code, so it stays crisp at any size.
///
/// It breathes, blinks and glances around on its own. It hops each time
/// [cheers] goes up, and its plant springs to a new [growth].
class CompanionCharacter extends StatefulWidget {
  const CompanionCharacter({
    super.key,
    required this.mood,
    this.size = 160,
    this.growth = 0,
    this.isBloomed = false,
    this.flower = FlowerKind.daisy,
    this.cheers = 0,
    this.isInteractive = false,
    this.colors,
  });

  final CompanionMood mood;
  final double size;

  /// Size of the plant on its head, 0..1.
  final double growth;
  final bool isBloomed;

  /// The flower the plant opens into.
  final FlowerKind flower;

  /// Increase to make the companion hop for joy.
  final int cheers;

  /// Whether a tap makes it wiggle.
  final bool isInteractive;

  /// Colours to draw with; the theme's when null.
  final CompanionColors? colors;

  @override
  State<CompanionCharacter> createState() => _CompanionCharacterState();
}

class _CompanionCharacterState extends State<CompanionCharacter>
    with SingleTickerProviderStateMixin {
  late final _rig = CompanionRig(
    mood: widget.mood,
    growth: widget.growth,
    isBloomed: widget.isBloomed,
  )..flower = widget.flower;
  late final Ticker _ticker = createTicker(_onTick);
  Duration _last = Duration.zero;
  bool _reduceMotion = false;

  void _onTick(Duration elapsed) {
    final seconds = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    _rig.advance(seconds);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _ticker.stop();
      _rig.settle();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(CompanionCharacter old) {
    super.didUpdateWidget(old);
    _rig
      ..mood = widget.mood
      ..growth = widget.growth
      ..isBloomed = widget.isBloomed
      ..flower = widget.flower;
    if (widget.isBloomed && !old.isBloomed) HapticFeedback.mediumImpact();
    if (_reduceMotion) {
      _rig.settle();
    } else if (widget.cheers > old.cheers) {
      _rig.cheer();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _rig.dispose();
    super.dispose();
  }

  void _onTap() {
    HapticFeedback.selectionClick();
    if (!_reduceMotion) _rig.boop();
  }

  @override
  Widget build(BuildContext context) {
    final picture = RepaintBoundary(
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _CompanionPainter(
          _rig,
          widget.colors ?? CompanionColors.of(Theme.of(context).colorScheme),
        ),
      ),
    );
    return ExcludeSemantics(
      child: widget.isInteractive
          ? GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _onTap,
              child: picture,
            )
          : picture,
    );
  }
}

class _CompanionPainter extends CustomPainter {
  _CompanionPainter(this.rig, this.colors) : super(repaint: rig);

  final CompanionRig rig;
  final CompanionColors colors;

  @override
  void paint(Canvas canvas, Size size) =>
      paintCompanion(canvas, size, rig.pose, colors);

  @override
  bool shouldRepaint(_CompanionPainter old) =>
      old.rig != rig || old.colors != colors;
}

/// Moves the companion: turns a mood, a plant size and the passing of time
/// into a [CompanionPose]. Springs give it weight, so a hop squashes before
/// it leaves the ground and again when it lands, and the plant lags behind.
class CompanionRig extends ChangeNotifier {
  CompanionRig({
    required this.mood,
    required this.growth,
    required this.isBloomed,
    math.Random? random,
  }) : _random = random ?? math.Random() {
    settle();
    _nextBlink = _between(1.2, 3.5);
    _nextGlance = _between(2.5, 5);
  }

  CompanionMood mood;
  double growth;
  bool isBloomed;
  FlowerKind flower = FlowerKind.daisy;

  final pose = CompanionPose();
  final math.Random _random;

  double _time = 0;
  final _stretch = _Spring(stiffness: 220, damping: 15);
  final _tilt = _Spring(stiffness: 150, damping: 9);
  final _sway = _Spring(stiffness: 70, damping: 5.5);
  final _growth = _Spring(stiffness: 90, damping: 11);
  final _bloom = _Spring(stiffness: 110, damping: 10);

  // Petals thrown out when the flower opens.
  bool _wasBloomed = false;
  double _burstStart = -1;
  static const _burstSeconds = 1.1;

  // Hop.
  double _crouchLeft = 0;
  bool _isAirborne = false;
  double _height = 0;
  double _rise = 0;

  // Face.
  double _joyLeft = 0;
  double _nextBlink = 0;
  double _blinkStart = -1;
  bool _blinksTwice = false;
  double _nextGlance = 0;
  double _glanceEnd = 0;
  Offset _lookAt = Offset.zero;

  static const _blinkSeconds = 0.16;
  static const _gravity = 6.0;
  static const _jumpSpeed = 1.5;

  double _between(double low, double high) =>
      low + _random.nextDouble() * (high - low);

  /// Hop for joy: crouch, jump, land, settle.
  void cheer() {
    if (_isAirborne || _crouchLeft > 0) return;
    _crouchLeft = 0.11;
    _stretch.velocity -= 2.3;
    _joyLeft = 1.0;
  }

  /// A friendly wiggle in answer to a tap.
  void boop() {
    final side = _random.nextBool() ? 1.0 : -1.0;
    _stretch.velocity -= 2.0;
    _tilt.velocity += side * 1.1;
    _sway.velocity -= side * 2.2;
    _joyLeft = math.max(_joyLeft, 0.55);
  }

  /// Jumps straight to the resting pose, for reduced motion.
  void settle() {
    final face = _Face.of(mood);
    _stretch.reset(0);
    _tilt.reset(0);
    _sway.reset(0);
    _growth.reset(growth);
    _bloom.reset(isBloomed ? 1 : 0);
    _height = 0;
    _isAirborne = false;
    _crouchLeft = 0;
    _joyLeft = 0;
    _restingOpen = face.open;
    _wasBloomed = isBloomed;
    _burstStart = -1;
    pose
      ..flower = flower
      ..burst = 0
      ..stretch = 1
      ..lift = 0
      ..tilt = 0
      ..sway = 0
      ..look = Offset.zero
      ..growth = growth
      ..bloom = isBloomed ? 1 : 0
      ..eyeOpen = face.open
      ..eyeScale = face.scale
      ..lidCurve = face.lid
      ..smile = face.smile
      ..sleep = face.sleep
      ..sparkle = face.sparkle;
    notifyListeners();
  }

  void advance(double seconds) {
    // Long gaps (the app was in the background) would make springs explode.
    final dt = seconds.clamp(0.0, 1 / 30);
    if (dt == 0) return;
    _time += dt;

    _advanceHop(dt);
    _stretch.advance(dt, 0);
    _tilt.advance(dt, 0);
    _sway.advance(dt, 0);
    _growth.advance(dt, growth);
    _bloom.advance(dt, isBloomed ? 1 : 0);
    if (isBloomed && !_wasBloomed) _burstStart = _time;
    _wasBloomed = isBloomed;
    final burst = _burstStart < 0 ? 0.0 : (_time - _burstStart) / _burstSeconds;
    if (burst >= 1) _burstStart = -1;

    final isAsleep = mood == CompanionMood.sleepy;
    final breath = math.sin(_time * 2 * math.pi / (isAsleep ? 4.6 : 3.2));
    pose
      ..time = _time
      ..flower = flower
      ..burst = burst.clamp(0.0, 1.0)
      ..stretch = 1 + breath * 0.022 + _stretch.value
      ..lift = _height
      ..tilt = _tilt.value
      ..sway = _sway.value + math.sin(_time * 0.9) * 0.03
      ..growth = math.max(0, _growth.value)
      ..bloom = math.max(0, _bloom.value);
    _advanceFace(dt);
    notifyListeners();
  }

  void _advanceHop(double dt) {
    if (_crouchLeft > 0) {
      _crouchLeft -= dt;
      if (_crouchLeft <= 0) {
        _isAirborne = true;
        _rise = _jumpSpeed;
        _stretch.velocity += 2.7;
        _sway.velocity += 2.2;
      }
    }
    if (!_isAirborne) return;
    _rise -= _gravity * dt;
    _height += _rise * dt;
    if (_height <= 0) {
      _height = 0;
      _isAirborne = false;
      _stretch.velocity -= 2.5;
      _sway.velocity -= 2.0;
    }
  }

  void _advanceFace(double dt) {
    var face = _Face.of(mood);
    if (_joyLeft > 0) {
      _joyLeft -= dt;
      face = _Face.joy;
    }
    final ease = 1 - math.exp(-dt * 11);
    pose
      ..eyeScale += (face.scale - pose.eyeScale) * ease
      ..lidCurve += (face.lid - pose.lidCurve) * ease
      ..smile += (face.smile - pose.smile) * ease
      ..sleep += (face.sleep - pose.sleep) * ease
      ..sparkle += (face.sparkle - pose.sparkle) * ease;
    _restingOpen += (face.open - _restingOpen) * ease;

    // Blink at uneven intervals so it never looks like a loop.
    var lids = 1.0;
    if (_blinkStart < 0 && _time >= _nextBlink) {
      _blinkStart = _time;
      _blinksTwice = _random.nextDouble() < 0.18;
    }
    if (_blinkStart >= 0) {
      final phase = (_time - _blinkStart) / _blinkSeconds;
      if (phase >= 1) {
        _blinkStart = -1;
        _nextBlink = _time + (_blinksTwice ? 0.12 : _between(2.2, 6));
        _blinksTwice = false;
      } else {
        lids = phase < 0.4 ? 1 - phase / 0.4 : (phase - 0.4) / 0.6;
      }
    }
    pose.eyeOpen = _restingOpen * lids;

    // Glance somewhere now and then, then look back.
    if (_time >= _nextGlance) {
      _lookAt = Offset(_between(-1, 1), _between(-0.5, 0.4));
      _glanceEnd = _time + _between(0.7, 1.6);
      _nextGlance = _glanceEnd + _between(2.5, 6);
    }
    final target = _time < _glanceEnd && face.open > 0.5
        ? _lookAt
        : Offset.zero;
    pose.look += (target - pose.look) * (1 - math.exp(-dt * 12));
  }

  double _restingOpen = 1;
}

/// The face each mood rests in.
class _Face {
  const _Face({
    required this.open,
    this.scale = 1,
    this.lid = 0,
    this.smile = 0,
    this.sleep = 0,
    this.sparkle = 0,
  });

  final double open;
  final double scale;
  final double lid;
  final double smile;
  final double sleep;
  final double sparkle;

  static const joy = _Face(open: 0, lid: -1, smile: 1);

  static _Face of(CompanionMood mood) => switch (mood) {
    CompanionMood.sleepy => const _Face(open: 0, lid: 0.8, sleep: 1),
    CompanionMood.waiting => const _Face(open: 1),
    CompanionMood.happy => const _Face(open: 1, scale: 1.12, smile: 1),
    CompanionMood.proud => const _Face(open: 0, lid: -1, smile: 1, sparkle: 1),
  };
}

/// A damped spring pulled towards a target.
class _Spring {
  _Spring({required this.stiffness, required this.damping});

  final double stiffness;
  final double damping;
  double value = 0;
  double velocity = 0;

  void reset(double to) {
    value = to;
    velocity = 0;
  }

  void advance(double dt, double target) {
    velocity += (-stiffness * (value - target) - damping * velocity) * dt;
    value += velocity * dt;
  }
}
