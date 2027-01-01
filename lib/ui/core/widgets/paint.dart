import 'package:flutter/material.dart';

import 'scene_things.dart';

/// The pictures that stand in for plain colours, painted with the brush of
/// the sceneries by `tool/paint_surfaces.py`.
abstract final class AppPaint {
  /// The evening indigo of the main action and of hero cards. White words
  /// are readable all over it. Give the box the lead colour as well, for
  /// the moment before the picture is there.
  static const lead = DecorationImage(
    image: AssetImage('assets/things/paint_lead.webp'),
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,
  );

  /// The two pockets of the wallet.
  static const leather = DecorationImage(
    image: AssetImage('assets/things/paint_leather.webp'),
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,
  );
  static const lining = DecorationImage(
    image: AssetImage('assets/things/paint_lining.webp'),
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,
  );

  static const _page = DecorationImage(
    image: AssetImage('assets/things/paint_page.webp'),
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,
  );

  static const _night = DecorationImage(
    image: AssetImage('assets/things/paint_night.webp'),
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,
  );

  static DecorationImage page(Brightness brightness) =>
      brightness == Brightness.light ? _page : _night;

  /// Loads them before the first screen shows, so none changes its look a
  /// moment later.
  static Future<void> warmUp(BuildContext context) => Future.wait([
    for (final picture in const [lead, leather, lining, _page, _night])
      precacheImage(picture.image, context),
    SceneThings.load(),
  ]);
}

/// The painted sky every screen lies on.
class PaintedPage extends StatelessWidget {
  const PaintedPage({super.key, this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        image: AppPaint.page(theme.brightness),
      ),
      child: child,
    );
  }
}

/// The upper part of the page once more, to lay over what scrolls by under
/// a bar. It continues the page behind it without an edge.
class PaintedStrip extends StatelessWidget {
  const PaintedStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: size.width,
        maxWidth: size.width,
        minHeight: size.height,
        maxHeight: size.height,
        child: const PaintedPage(),
      ),
    );
  }
}

/// Puts the painted page behind every screen: [inner] moves the two
/// together.
class PaintedTransitionsBuilder extends PageTransitionsBuilder {
  const PaintedTransitionsBuilder(this.inner);

  final PageTransitionsBuilder inner;

  @override
  Duration get transitionDuration => inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => inner.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition =>
      inner.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => inner.buildTransitions(
    route,
    context,
    animation,
    secondaryAnimation,
    PaintedPage(child: child),
  );
}

/// Paints a filled button. Tonal ones, and those given a colour of their
/// own, keep it.
Widget paintedButtonBackground(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) {
  final button = context.widget;
  final isLead =
      button is FilledButton &&
      button.style?.backgroundColor == null &&
      // Tonal buttons are told apart only by their default colour.
      // ignore: invalid_use_of_protected_member
      button.defaultStyleOf(context).backgroundColor?.resolve(const {}) ==
          Theme.of(context).colorScheme.primary;
  if (!isLead || states.contains(WidgetState.disabled)) {
    return child ?? const SizedBox.shrink();
  }
  final shape =
      button.style?.shape ?? FilledButtonTheme.of(context).style?.shape;
  return Ink(
    // In the shape of the button, which does not clip what is inside it.
    decoration: ShapeDecoration(
      image: AppPaint.lead,
      shape: shape?.resolve(states) ?? const StadiumBorder(),
    ),
    // White reads on the picture in the dark theme as well.
    child: IconTheme.merge(
      data: const IconThemeData(color: Colors.white),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: Colors.white),
        child: child ?? const SizedBox.shrink(),
      ),
    ),
  );
}

/// Paints a round icon button that is the main action of its place.
Widget paintedDisc(
  BuildContext context,
  Set<WidgetState> states,
  Widget? child,
) => Ink(
  decoration: const ShapeDecoration(
    image: AppPaint.lead,
    shape: CircleBorder(),
  ),
  child: child,
);
