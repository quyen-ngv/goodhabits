import 'package:flutter/material.dart';

/// Shared motion timings, so the whole app moves with one rhythm.
abstract final class AppMotion {
  static const quick = Duration(milliseconds: 140);
  static const brisk = Duration(milliseconds: 200);
  static const standard = Duration(milliseconds: 260);
  static const entrance = Duration(milliseconds: 420);

  /// Delay between neighbours that enter one after the other.
  static const stagger = Duration(milliseconds: 45);

  static const enter = Curves.easeOutCubic;
  static const exit = Curves.easeInCubic;
  static const spring = Curves.easeOutBack;
}

/// Fades its child in while it rises into place, once, when first shown.
/// With reduced motion the child is simply there.
class Entrance extends StatefulWidget {
  const Entrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.rise = 16,
  });

  final Widget child;
  final Duration delay;

  /// Distance travelled upwards, in logical pixels.
  final double rise;

  @override
  State<Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<Entrance>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + AppMotion.entrance,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    // The delay is part of the animation, so nothing is left pending if the
    // widget goes away early.
    curve: Interval(
      widget.delay.inMicroseconds / _controller.duration!.inMicroseconds,
      1,
      curve: AppMotion.enter,
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    child: widget.child,
    builder: (context, child) => Opacity(
      opacity: _progress.value,
      child: Transform.translate(
        offset: Offset(0, widget.rise * (1 - _progress.value)),
        child: child,
      ),
    ),
  );
}
