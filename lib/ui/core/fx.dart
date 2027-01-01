import 'dart:async';

import 'package:flutter/services.dart';

import '../../data/services/sound_service.dart';

/// What a touch feels and sounds like, in one place, so the same kind of
/// action answers the same way everywhere.
///
/// The app is quiet in daily use: a touch is only felt. Sound is kept for
/// the first tour and for the few big moments ([success]).
///
/// Things that repeat many times a second (wheels, stroking the companion)
/// keep to a buzz alone and do not come through here.
abstract final class Fx {
  static SoundService? _sounds;
  static bool Function() _isSoundOn = () => true;

  /// Gives the sounds to play; without it only the buzz is felt.
  static void attach(SoundService sounds, {required bool Function() isOn}) {
    _sounds = sounds;
    _isSoundOn = isOn;
    unawaited(sounds.warmUp());
  }

  /// Whether every touch sounds too; only during the first tour.
  static bool isLively = false;

  static void _play(Sfx sound, {double rate = 1}) {
    if (!isLively && sound != Sfx.success) return;
    if (_isSoundOn()) unawaited(_sounds?.play(sound, rate: rate));
  }

  /// Six notes of a major scale, so things in a row each have their own
  /// note and any two of them sound well together.
  static const _scale = [1.0, 9 / 8, 5 / 4, 3 / 2, 5 / 3, 15 / 8];

  /// Picking one of several things. [note] is its place among them: each
  /// place sounds its own note, going up over two octaves and then round
  /// again. The recorded note is the start of the upper octave.
  static void tap({int? note}) {
    HapticFeedback.selectionClick();
    if (note == null) return _play(Sfx.tap);
    final place = note % (_scale.length * 2);
    final rate = _scale[place % _scale.length];
    _play(Sfx.tap, rate: place < _scale.length ? rate / 2 : rate);
  }

  /// A switch going on or off.
  static void toggle() {
    HapticFeedback.selectionClick();
    _play(Sfx.toggle);
  }

  /// Something got finished.
  static void done() {
    HapticFeedback.mediumImpact();
    _play(Sfx.done);
  }

  /// A bigger moment: hatched, flowered, all set.
  static void success() {
    HapticFeedback.heavyImpact();
    _play(Sfx.success);
  }

  /// Something new appeared: an item added, a treat given.
  static void pop() {
    HapticFeedback.lightImpact();
    _play(Sfx.pop);
  }

  /// Something needs a look.
  static void warn() {
    HapticFeedback.mediumImpact();
    _play(Sfx.warn);
  }

  /// Going on to the next page, or opening a part of the screen.
  static void next() {
    HapticFeedback.selectionClick();
    _play(Sfx.next);
  }

  static void back() {
    HapticFeedback.selectionClick();
    _play(Sfx.back);
  }

  /// A knock on the egg.
  static void crack() {
    HapticFeedback.mediumImpact();
    _play(Sfx.crack);
  }
}
