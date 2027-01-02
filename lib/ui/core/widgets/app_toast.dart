import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../fx.dart';
import '../theme/app_theme.dart';
import 'entrance.dart';

/// What a toast is about, which picks its icon and colour.
enum ToastTone { plain, good, warning }

/// Short words that drop in from the top of the screen and leave by
/// themselves: what just happened, with at most one thing to do about it.
///
/// Only one shows at a time; a new one takes the place of the last. A swipe
/// up sends it away early. Get it with [AppToast.of] before an `await`, as
/// the place it is shown in outlives the screen that asked.
class AppToast {
  AppToast._(this._overlay);

  final OverlayState? _overlay;

  static OverlayEntry? _current;
  static OverlayState? _shownIn;

  static AppToast of(BuildContext context) =>
      AppToast._(Overlay.maybeOf(context, rootOverlay: true));

  /// Takes away the toast on screen, if there is one.
  static void dismiss() {
    // The place it was shown in may be gone by now, with the toast.
    if (_shownIn?.mounted ?? false) _current?.remove();
    _current = null;
    _shownIn = null;
  }

  void show(
    String text, {
    ToastTone tone = ToastTone.plain,
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = _overlay;
    if (overlay == null || !overlay.mounted) return;
    dismiss();
    late final OverlayEntry entry;
    void close() {
      if (_current == entry) dismiss();
    }

    entry = OverlayEntry(
      builder: (context) => _ToastView(
        text: text,
        tone: tone,
        icon: icon,
        actionLabel: actionLabel,
        onAction: onAction,
        onClosed: close,
      ),
    );
    _current = entry;
    _shownIn = overlay;
    overlay.insert(entry);
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.text,
    required this.tone,
    required this.onClosed,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  final String text;
  final ToastTone tone;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final VoidCallback onClosed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView> with TickerProviderStateMixin {
  /// Coming in and going out.
  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    reverseDuration: AppMotion.brisk,
  );

  /// How long it stays: longer with more to read or something to tap.
  late final AnimationController _life = AnimationController(
    vsync: this,
    duration: Duration(
      milliseconds:
          (2600 + widget.text.length * 35).clamp(2600, 6000) +
          (widget.actionLabel == null ? 0 : 2000),
    ),
  );

  double _dragged = 0;

  @override
  void initState() {
    super.initState();
    _slide.forward();
    _life
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _leave();
      })
      ..forward();
    if (widget.tone == ToastTone.warning) Fx.warn();
  }

  Future<void> _leave() async {
    if (!mounted) return;
    _life.stop();
    await _slide.reverse();
    widget.onClosed();
  }

  @override
  void dispose() {
    _slide.dispose();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final (IconData icon, Color accent) = switch (widget.tone) {
      ToastTone.plain => (LucideIcons.info, scheme.onSurfaceVariant),
      ToastTone.good => (LucideIcons.circle_check, AppColors.meadow),
      ToastTone.warning => (LucideIcons.circle_exclamation_point, scheme.error),
    };
    final position = CurvedAnimation(
      parent: _slide,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeIn,
    );

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              0,
            ),
            child: AnimatedBuilder(
              animation: position,
              builder: (context, child) => Opacity(
                opacity: position.value.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, (position.value - 1) * 72 + _dragged),
                  child: child,
                ),
              ),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                // Only upwards: it came from there and leaves that way.
                onVerticalDragUpdate: (details) => setState(
                  () => _dragged = (_dragged + details.delta.dy).clamp(-200, 0),
                ),
                onVerticalDragEnd: (details) {
                  if (_dragged < -24 || (details.primaryVelocity ?? 0) < -200) {
                    _leave();
                  } else {
                    setState(() => _dragged = 0);
                  }
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.45 : 0.14,
                          ),
                          blurRadius: 28,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Material(
                          color: scheme.surface.withValues(
                            alpha: isDark ? 0.78 : 0.86,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(22),
                            side: BorderSide(
                              color: scheme.outlineVariant.withValues(
                                alpha: 0.6,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: EdgeInsetsDirectional.fromSTEB(
                              AppSpacing.sm + 2,
                              AppSpacing.sm + 2,
                              widget.actionLabel == null
                                  ? AppSpacing.md
                                  : AppSpacing.xs,
                              AppSpacing.sm + 2,
                            ),
                            child: Semantics(
                              liveRegion: true,
                              container: true,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: accent.withValues(alpha: 0.14),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(6),
                                      child: Icon(
                                        widget.icon ?? icon,
                                        size: 18,
                                        color: accent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm + 2),
                                  Flexible(
                                    child: Text(
                                      widget.text,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: scheme.onSurface,
                                            fontWeight: FontWeight.w600,
                                            height: 1.3,
                                          ),
                                    ),
                                  ),
                                  if (widget.actionLabel case final label?)
                                    TextButton(
                                      onPressed: () {
                                        widget.onAction?.call();
                                        _leave();
                                      },
                                      child: Text(label),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
