import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'day_scene.dart';

/// How a screen uses the room it has: a phone, an unfolded phone, a tablet,
/// or a part of either shared with another app. Only the size of the window
/// counts, never the name of the device.
abstract final class WideLayout {
  /// Lines longer than this are hard to read, and rows this wide already
  /// have their ends far apart.
  static const readingWidth = 640.0;

  static const _twoPaneWidth = 700.0;

  /// A fold that runs from top to bottom, which nothing should lie across.
  static Rect? _fold(MediaQueryData media) {
    for (final feature in media.displayFeatures) {
      final bounds = feature.bounds;
      if (bounds.height >= media.size.height * 0.9 &&
          bounds.left > media.size.width * 0.3 &&
          bounds.right < media.size.width * 0.7) {
        return bounds;
      }
    }
    return null;
  }

  /// Whether two columns stand side by side. An upright tablet is wide
  /// enough, but so tall that one column over the other looks better.
  static bool isTwoPane(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return size.width >= _twoPaneWidth && size.width >= size.height * 0.85;
  }

  /// [base] with what is left over at the sides of a wide window added, so
  /// a list keeps to the middle but scrolls from anywhere.
  static EdgeInsets page(BuildContext context, EdgeInsets base) {
    final side = math.max(
      0.0,
      (MediaQuery.sizeOf(context).width - readingWidth) / 2,
    );
    return base + EdgeInsets.symmetric(horizontal: side);
  }

  /// Where the title of a page begins, so it stands over the column [page]
  /// makes instead of far off in the corner of a wide window.
  static double titleSpacing(BuildContext context) {
    final hasBack = Navigator.canPop(context);
    final back = hasBack ? kToolbarHeight : 0;
    final side = (MediaQuery.sizeOf(context).width - readingWidth) / 2;
    return math.max(
      // The button already has room of its own around its arrow.
      hasBack ? 0 : NavigationToolbar.kMiddleSpacing,
      side + AppSpacing.md - back,
    );
  }
}

/// Keeps [child] to a readable width in the middle of a wide window.
class ContentWidth extends StatelessWidget {
  const ContentWidth({
    super.key,
    this.maxWidth = WideLayout.readingWidth,
    required this.child,
  });

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Padding(
      padding: EdgeInsets.symmetric(
        horizontal: math.max(0, (box.maxWidth - maxWidth) / 2),
      ),
      child: child,
    ),
  );
}

/// Two columns side by side. They meet at the fold of a phone that has one.
class TwoPane extends StatelessWidget {
  const TwoPane({super.key, required this.start, required this.end});

  final Widget start;
  final Widget end;

  static double _startWidth(MediaQueryData media) =>
      WideLayout._fold(media)?.left ??
      (media.size.width * 0.42).clamp(300.0, 560.0);

  /// Where the second column begins, from the left edge of the window.
  static double endLeft(MediaQueryData media) =>
      WideLayout._fold(media)?.right ?? _startWidth(media);

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final fold = WideLayout._fold(media);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(width: _startWidth(media), child: start),
        SizedBox(width: fold?.width ?? 0),
        Expanded(child: end),
      ],
    );
  }
}

/// The shade at the top of a scene, which keeps the clock of the phone and
/// the white words there readable on a bright sky. It is a deeper tone of the
/// sky of [phase], so that it does not make the picture look dull.
class SceneShade extends StatelessWidget {
  const SceneShade({super.key, required this.phase, required this.height});

  final DayPhase phase;
  final double height;

  Color get _color => switch (phase) {
    DayPhase.morning || DayPhase.day => const Color(0xFF106CB8),
    DayPhase.evening => const Color(0xFF4A2E8F),
    DayPhase.night => const Color(0xFF0F1E4C),
  };

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: SizedBox(
      height: height,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              _color.withValues(alpha: 0.35),
              _color.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The shadow under white words and icons that lie on a scene.
const onSceneShadows = [
  Shadow(color: Color(0x8C1B2456), blurRadius: 7),
  Shadow(color: Color(0x73221C50), blurRadius: 2, offset: Offset(0, 1)),
];

/// Warm white lettering on a painted sky, with the blue of its shadows.
const onSceneInk = Color(0xFFFFFBF0);

/// The phone's own icons on top: white over a scene, else as the theme
/// needs them.
SystemUiOverlayStyle statusBarStyle(
  BuildContext context, {
  required bool isOverScene,
}) =>
    (isOverScene || Theme.of(context).brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark)
        .copyWith(statusBarColor: Colors.transparent);

/// The corners of a scene: round all about as a card, and only below where
/// it goes up behind the status bar.
BorderRadius sceneCorners({required bool isCard}) => isCard
    ? const BorderRadius.all(Radius.circular(28))
    : const BorderRadius.vertical(bottom: Radius.circular(24));

/// The height of the scene that leads a page, below the status bar. The same
/// on every page, so going from one to the other nothing jumps.
double leadSceneHeight(MediaQueryData media) =>
    media.size.width >= 600 ? 256 : 212;

/// The margins of a scene that stands as a card in a column of its own.
const sceneCardMargin = EdgeInsets.fromLTRB(
  AppSpacing.md,
  AppSpacing.sm,
  AppSpacing.sm,
  AppSpacing.md,
);
