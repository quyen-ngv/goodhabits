import 'dart:async';
import 'dart:math' as math;

import 'package:sensors_plus/sensors_plus.dart';

/// The phone could not say how it is being moved: it has no sensor for
/// it, or the sensor gave nothing.
class MotionUnavailable implements Exception {
  const MotionUnavailable();
}

/// What the phone feels of being moved, for the alarms that ask for it.
abstract interface class MotionService {
  /// One event for every shake. Ends in a [MotionUnavailable] error when
  /// the phone cannot feel any.
  Stream<void> shakes();

  /// One event for every step walked with the phone, with the same error.
  Stream<void> steps();
}

/// For platforms without the sensors, and for tests.
class NoMotionService implements MotionService {
  const NoMotionService();

  @override
  Stream<void> shakes() => Stream.error(const MotionUnavailable());

  @override
  Stream<void> steps() => Stream.error(const MotionUnavailable());
}

/// Shakes and steps read from the accelerometer, on the phone.
class SensorMotionService implements MotionService {
  /// How long the sensor may stay silent before it is given up on.
  static const _patience = Duration(seconds: 4);

  @override
  Stream<void> shakes() => _watch(
    userAccelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).map((event) => _length(event.x, event.y, event.z)),
    ShakeCounter(),
  );

  @override
  Stream<void> steps() => _watch(
    accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).map((event) => _length(event.x, event.y, event.z)),
    StepCounter(),
  );

  static double _length(double x, double y, double z) =>
      math.sqrt(x * x + y * y + z * z);

  /// Feeds what the sensor measures to [counter] and passes on what it
  /// counts.
  Stream<void> _watch(Stream<double> forces, MotionCounter counter) {
    late final StreamController<void> output;
    StreamSubscription<double>? input;
    Timer? silence;
    void giveUp() {
      if (output.isClosed) return;
      output.addError(const MotionUnavailable());
    }

    output = StreamController<void>(
      onListen: () {
        silence = Timer(_patience, giveUp);
        input = forces.listen((force) {
          silence?.cancel();
          if (counter.add(force, DateTime.now())) output.add(null);
        }, onError: (Object _) => giveUp());
      },
      onCancel: () {
        silence?.cancel();
        return input?.cancel();
      },
    );
    return output.stream;
  }
}

/// Turns a run of measured forces into counted movements.
abstract class MotionCounter {
  /// Takes one measurement, in m/s², made at [at]. True when it completes
  /// a movement.
  bool add(double force, DateTime at);
}

/// Counts shakes: a strong push, without gravity, and then no other for a
/// moment, so one swing of the arm is one shake.
class ShakeCounter implements MotionCounter {
  static const _threshold = 13.0;
  static const _gap = Duration(milliseconds: 280);

  DateTime? _last;

  @override
  bool add(double force, DateTime at) {
    if (force < _threshold) return false;
    final last = _last;
    if (last != null && at.difference(last) < _gap) return false;
    _last = at;
    return true;
  }
}

/// Counts steps from the force on the phone with gravity in it: each
/// step is a rise above the pull of the earth after a dip below it.
class StepCounter implements MotionCounter {
  static const _high = 11.2;
  static const _low = 9.2;
  static const _gap = Duration(milliseconds: 300);

  bool _isDipped = true;
  DateTime? _last;

  @override
  bool add(double force, DateTime at) {
    if (force < _low) {
      _isDipped = true;
      return false;
    }
    if (force < _high || !_isDipped) return false;
    final last = _last;
    if (last != null && at.difference(last) < _gap) return false;
    _isDipped = false;
    _last = at;
    return true;
  }
}
