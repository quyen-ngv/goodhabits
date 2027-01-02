import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Opens a sheet from the bottom that is only as tall as what is in it. It
/// never comes near the status bar: past [_tallest] of the screen its
/// content scrolls.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  // The one of the framework takes 48 pixels.
  showDragHandle: false,
  builder: (context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * _tallest,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Handle(),
        Flexible(
          child: SafeArea(top: false, child: Builder(builder: builder)),
        ),
      ],
    ),
  ),
);

const _tallest = 0.85;

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
    child: Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.outlineVariant,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    ),
  );
}
