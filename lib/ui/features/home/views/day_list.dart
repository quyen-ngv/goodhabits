import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../domain/models/task.dart';
import '../../../core/theme/app_theme.dart';

/// The day's items as slivers: what is still to do first, by the clock and
/// then in the user's own order, and what is done at the end.
///
/// An item that is ticked shows its tick for a moment, closes up where it
/// stood and opens at its new place, so nothing jumps.
class DayList extends StatefulWidget {
  const DayList({
    super.key,
    required this.items,
    required this.clock,
    required this.tile,
    required this.onReorder,
  });

  final List<TodayItem> items;
  final DateTime Function() clock;

  /// Draws one item; `isLate` when it is not done and its time has passed.
  final Widget Function(TodayItem item, {required bool isLate}) tile;

  /// Moves an item among those without a time, done ones included. Both
  /// places are counted before the move.
  final void Function(int from, int to) onReorder;

  @override
  State<DayList> createState() => _DayListState();
}

class _DayListState extends State<DayList> {
  /// How long the tick is seen before the item leaves.
  static const _look = Duration(milliseconds: 480);

  /// Where each item stands now: true among the done ones. It follows
  /// [TodayItem.isDone] a moment later.
  final _places = <int, bool>{};

  /// The items on their way out of their old place, and those that open at
  /// their new one.
  final _leaving = <int>{};
  final _arriving = <int>{};
  final _timers = <int, Timer>{};

  /// Goes off when the next item turns late.
  Timer? _lateTimer;

  @override
  void initState() {
    super.initState();
    for (final item in widget.items) {
      _places[item.task.id] = item.isDone;
    }
    _waitForLate();
  }

  @override
  void didUpdateWidget(DayList old) {
    super.didUpdateWidget(old);
    _waitForLate();
    final ids = {for (final item in widget.items) item.task.id};
    for (final id in _places.keys.toList()) {
      if (!ids.contains(id)) _forget(id);
    }
    final isStill = MediaQuery.disableAnimationsOf(context);
    for (final item in widget.items) {
      final id = item.task.id;
      final place = _places[id];
      if (place == null || isStill) {
        _places[id] = item.isDone;
      } else if (place == item.isDone) {
        // Taken back before it left.
        if (_arriving.contains(id)) continue;
        _timers.remove(id)?.cancel();
        _leaving.remove(id);
      } else if (!_leaving.contains(id) &&
          (_timers[id] == null || _arriving.contains(id))) {
        _arriving.remove(id);
        _after(id, _look, () {
          _leaving.add(id);
          _after(id, _Room.duration, () => _arrive(id));
        });
      }
    }
  }

  void _arrive(int id) {
    _leaving.remove(id);
    _arriving.add(id);
    for (final item in widget.items) {
      if (item.task.id == id) _places[id] = item.isDone;
    }
    _after(id, _Room.duration, () => _arriving.remove(id));
  }

  void _after(int id, Duration wait, VoidCallback change) {
    _timers[id]?.cancel();
    _timers[id] = Timer(wait, () {
      _timers.remove(id);
      setState(change);
    });
  }

  void _forget(int id) {
    _timers.remove(id)?.cancel();
    _places.remove(id);
    _leaving.remove(id);
    _arriving.remove(id);
  }

  @override
  void dispose() {
    _lateTimer?.cancel();
    for (final timer in _timers.values) {
      timer.cancel();
    }
    super.dispose();
  }

  void _waitForLate() {
    _lateTimer?.cancel();
    final now = widget.clock();
    DateTime? next;
    for (final item in widget.items) {
      final minutes = item.task.reminderMinutes;
      if (minutes == null || item.isDone) continue;
      final at = DateTime(now.year, now.month, now.day, 0, minutes + 1);
      if (at.isAfter(now) && (next == null || at.isBefore(next))) next = at;
    }
    if (next == null) return;
    // A moment late, so that the clock is surely past it.
    _lateTimer = Timer(next.difference(now) + const Duration(seconds: 1), () {
      setState(() {});
      _waitForLate();
    });
  }

  @override
  Widget build(BuildContext context) {
    final now = widget.clock();
    final timed = <TodayItem>[];
    final untimed = <TodayItem>[];
    final allUntimed = <TodayItem>[];
    final done = <TodayItem>[];
    for (final item in widget.items) {
      final hasTime = item.task.reminderMinutes != null;
      if (!hasTime) allUntimed.add(item);
      if (_places[item.task.id] ?? item.isDone) {
        done.add(item);
      } else {
        (hasTime ? timed : untimed).add(item);
      }
    }
    Widget room(TodayItem item) => _Room(
      key: ValueKey(item.task.id),
      isOpen: !_leaving.contains(item.task.id),
      startsClosed: _arriving.contains(item.task.id),
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: widget.tile(item, isLate: item.isLateAt(now)),
      ),
    );
    Widget plain(List<TodayItem> items) => SliverList.builder(
      itemCount: items.length,
      // Keeps the neighbours of one that leaves as they are.
      findChildIndexCallback: (key) {
        final index = items.indexWhere((item) => ValueKey(item.task.id) == key);
        return index < 0 ? null : index;
      },
      itemBuilder: (context, index) => room(items[index]),
    );
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      sliver: SliverMainAxisGroup(
        slivers: [
          plain(timed),
          // Only what has no time can be dragged: the clock orders the rest.
          SliverReorderableList(
            itemCount: untimed.length,
            onReorder: (from, to) {
              HapticFeedback.selectionClick();
              // The done ones keep their places among the rest, so the
              // positions are those among every item without a time.
              widget.onReorder(
                allUntimed.indexOf(untimed[from]),
                to >= untimed.length
                    ? allUntimed.indexOf(untimed.last) + 1
                    : allUntimed.indexOf(untimed[to]),
              );
            },
            proxyDecorator: (child, _, animation) => ScaleTransition(
              scale: Tween(begin: 1.0, end: 1.03).animate(animation),
              child: child,
            ),
            itemBuilder: (context, index) =>
                ReorderableDelayedDragStartListener(
                  key: ValueKey(untimed[index].task.id),
                  index: index,
                  child: room(untimed[index]),
                ),
          ),
          plain(done),
        ],
      ),
    );
  }
}

/// The place of one item, which opens and closes softly.
class _Room extends StatefulWidget {
  const _Room({
    super.key,
    required this.isOpen,
    required this.startsClosed,
    required this.child,
  });

  static const duration = Duration(milliseconds: 320);

  final bool isOpen;
  final bool startsClosed;
  final Widget child;

  @override
  State<_Room> createState() => _RoomState();
}

class _RoomState extends State<_Room> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: _Room.duration,
    value: widget.startsClosed || !widget.isOpen ? 0 : 1,
  );
  late final _size = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeInOut,
  );

  @override
  void initState() {
    super.initState();
    if (widget.isOpen && widget.startsClosed) _controller.forward();
  }

  @override
  void didUpdateWidget(_Room old) {
    super.didUpdateWidget(old);
    if (widget.isOpen != old.isOpen) {
      widget.isOpen ? _controller.forward() : _controller.reverse();
    }
  }

  @override
  void dispose() {
    _size.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _size,
    builder: (context, child) => ClipRect(
      // At rest nothing is cut off, such as the glow of a new item.
      clipBehavior: _size.isCompleted ? Clip.none : Clip.hardEdge,
      child: Align(
        alignment: Alignment.topCenter,
        heightFactor: _size.value,
        child: child,
      ),
    ),
    child: FadeTransition(opacity: _size, child: widget.child),
  );
}
