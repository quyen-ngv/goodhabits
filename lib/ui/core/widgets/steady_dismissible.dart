import 'package:flutter/material.dart';

/// A [Dismissible] that takes a deliberate swipe: the card has to be
/// dragged most of the way across. A quick flick, which the plain widget
/// accepts at any distance, does nothing.
class SteadyDismissible extends StatefulWidget {
  const SteadyDismissible({
    required super.key,
    required this.child,
    this.direction = DismissDirection.horizontal,
    this.background,
    this.secondaryBackground,
    this.confirmDismiss,
    this.onDismissed,
  });

  /// How far across the card must be dragged, as a share of its width.
  static const threshold = 0.6;

  final Widget child;
  final DismissDirection direction;
  final Widget? background;
  final Widget? secondaryBackground;
  final ConfirmDismissCallback? confirmDismiss;
  final DismissDirectionCallback? onDismissed;

  @override
  State<SteadyDismissible> createState() => _SteadyDismissibleState();
}

class _SteadyDismissibleState extends State<SteadyDismissible> {
  var _progress = 0.0;

  /// The way the card is being dragged, while it is.
  DismissDirection? _direction;

  @override
  Widget build(BuildContext context) {
    final behind = switch (_direction) {
      DismissDirection.startToEnd => widget.background,
      DismissDirection.endToStart =>
        widget.secondaryBackground ?? widget.background,
      _ => null,
    };
    // The colour behind the card is drawn here and not by the framework,
    // which cuts it off at the card's edge and so leaves the card's round
    // corners bare.
    return Stack(
      children: [
        if (behind != null) Positioned.fill(child: behind),
        Dismissible(
          key: widget.key!,
          direction: widget.direction,
          dismissThresholds: const {
            DismissDirection.startToEnd: SteadyDismissible.threshold,
            DismissDirection.endToStart: SteadyDismissible.threshold,
          },
          onUpdate: (details) {
            _progress = details.progress;
            final direction = details.progress > 0 ? details.direction : null;
            if (direction != _direction) {
              setState(() => _direction = direction);
            }
          },
          confirmDismiss: (direction) async {
            // A flick is let through by the framework however short it was.
            if (_progress < SteadyDismissible.threshold) return false;
            return await widget.confirmDismiss?.call(direction) ?? true;
          },
          onDismissed: widget.onDismissed,
          child: widget.child,
        ),
      ],
    );
  }
}
