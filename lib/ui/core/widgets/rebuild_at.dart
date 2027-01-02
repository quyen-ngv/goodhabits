import 'dart:async';

import 'package:flutter/material.dart';

/// Builds again once the clock reaches [at], for what depends on the time
/// of day and on nothing else that changes.
class RebuildAt extends StatefulWidget {
  const RebuildAt({super.key, required this.at, required this.builder});

  /// Null when there is nothing to wait for.
  final DateTime? at;
  final WidgetBuilder builder;

  @override
  State<RebuildAt> createState() => _RebuildAtState();
}

class _RebuildAtState extends State<RebuildAt> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _wait();
  }

  @override
  void didUpdateWidget(RebuildAt old) {
    super.didUpdateWidget(old);
    if (widget.at != old.at) _wait();
  }

  void _wait() {
    _timer?.cancel();
    final left = widget.at?.difference(DateTime.now());
    if (left == null || left.isNegative) return;
    // A moment late, so that the clock is surely past it.
    _timer = Timer(left + const Duration(seconds: 1), () => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
