import 'package:flutter/material.dart';

/// A card that answers a deliberate swipe: it has to be dragged most of the
/// way across, and a quick flick does nothing. The card always slides back;
/// what the swipe asked for is up to [onSwiped].
class SteadyDismissible extends StatefulWidget {
  const SteadyDismissible({
    required super.key,
    required this.child,
    this.direction = DismissDirection.horizontal,
    this.background,
    this.secondaryBackground,
    required this.onSwiped,
  });

  /// How far across the card must be dragged, as a share of its width.
  static const threshold = 0.6;

  final Widget child;
  final DismissDirection direction;
  final Widget? background;
  final Widget? secondaryBackground;
  final DismissDirectionCallback onSwiped;

  @override
  State<SteadyDismissible> createState() => _SteadyDismissibleState();
}

class _SteadyDismissibleState extends State<SteadyDismissible> {
  /// Changed while the card moves. A threshold of 1 is the only thing that
  /// makes the framework ignore a flick, so it stays there until the finger
  /// itself has carried the card far enough.
  final _thresholds = {
    DismissDirection.startToEnd: 1.0,
    DismissDirection.endToStart: 1.0,
  };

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
          dismissThresholds: _thresholds,
          onUpdate: (details) {
            final isFar = details.progress > SteadyDismissible.threshold;
            _thresholds.updateAll(
              (_, _) => isFar ? SteadyDismissible.threshold : 1.0,
            );
            final direction = details.progress > 0 ? details.direction : null;
            if (direction != _direction) {
              setState(() => _direction = direction);
            }
          },
          confirmDismiss: (direction) async {
            widget.onSwiped(direction);
            return false;
          },
          child: widget.child,
        ),
      ],
    );
  }
}
