import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../data/services/surface_service.dart';
import '../../../../routing/routes.dart';
import '../../../core/launch_inbox.dart';
import '../../../core/widgets/wide_layout.dart';
import '../view_models/home_view_model.dart';
import 'home_bar.dart';

/// A page the bar of today leads to, with the bar staying at its foot: from
/// here to the other page, or back to today by a tap on the lit one.
class BarPage extends StatefulWidget {
  const BarPage({
    super.key,
    required this.place,
    this.onAddExpense,
    required this.child,
  });

  final BarPlace place;

  /// Notes an expense without leaving the page. Without it, today opens and
  /// does it, as it does for a to-do.
  final VoidCallback? onAddExpense;
  final Widget child;

  @override
  State<BarPage> createState() => _BarPageState();
}

class _BarPageState extends State<BarPage> {
  /// A window lower than this has no room for the bar.
  static const _barHeight = 560.0;

  bool _isAdding = false;

  void _goTo(BarPlace place) {
    if (place == widget.place) {
      context.canPop() ? context.pop() : context.go(Routes.home);
      return;
    }
    context.pushReplacement(switch (place) {
      BarPlace.wallet => Routes.wallet,
      BarPlace.settings => Routes.settings,
    });
  }

  /// Today shows what was added, so it is added there.
  void _addOnToday(LaunchAction action) {
    final inbox = context.read<LaunchInbox>();
    context.go(Routes.home);
    // Once today is in front: a sheet over this page would go with it.
    WidgetsBinding.instance.addPostFrameCallback((_) => inbox.put(action));
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final isTwoPane = WideLayout.isTwoPane(context);
    // Sharing the phone with another app, the page needs all its height;
    // its own arrow leads back.
    final hasBar = isTwoPane || media.size.height >= _barHeight;
    final bar = HomeBar(
      current: widget.place,
      isOpen: _isAdding,
      onOpenChanged: (isOpen) => setState(() => _isAdding = isOpen),
      onAddTodo: () => _addOnToday(LaunchAction.todo),
      onAddExpense:
          widget.onAddExpense ?? () => _addOnToday(LaunchAction.expense),
      onOpenWallet: () => _goTo(BarPlace.wallet),
      onOpenSettings: () => _goTo(BarPlace.settings),
    );
    // Above the keyboard there is no bar to keep clear of.
    final foot =
        media.viewPadding.bottom +
        (hasBar ? HomeBar.height : 0) -
        media.viewInsets.bottom;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        // What was spent or set here may change today.
        if (didPop) context.read<HomeViewModel>().load();
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(bottom: foot < 0 ? 0 : foot),
              ),
              child: widget.child,
            ),
          ),
          if (hasBar)
            Positioned(
              left: 0,
              right: 0,
              bottom: media.viewPadding.bottom,
              // Where the bar of today is, so that it seems to stay.
              child: isTwoPane
                  ? Row(
                      children: [
                        SizedBox(width: TwoPane.endLeft(media)),
                        Expanded(child: bar),
                      ],
                    )
                  : bar,
            ),
        ],
      ),
    );
  }
}
