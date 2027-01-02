import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../../../core/fx.dart';

import '../../../../domain/models/expense.dart';
import '../../../core/widgets/expense_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/wide_layout.dart';
import '../view_models/spending_view_model.dart';
import '../view_models/wallet_view_model.dart';
import 'spending_tab.dart';
import 'wallet_tab.dart';
import '../../../core/widgets/entrance.dart';

/// The wallet: the money that went out, and the papers kept at hand. Its
/// top is the wallet itself, two pockets stacked: the one in front is open
/// and the other peeks out behind it. A swipe up on the wallet, or a tap on
/// the pocket behind, brings the papers to the front; a swipe down brings
/// the money back. The papers show only after [unlock] said the phone's
/// owner is holding it.
class WalletScreen extends StatefulWidget {
  const WalletScreen({
    super.key,
    required this.spending,
    required this.wallet,
    required this.unlock,
    this.setPrivate,
    this.initialTab = 0,
  });

  final SpendingViewModel spending;
  final WalletViewModel wallet;

  /// Asks for the fingerprint, face or screen lock. True when it was given.
  final Future<bool> Function() unlock;

  /// Told true while the papers show, to keep them out of screenshots.
  final void Function(bool isPrivate)? setPrivate;

  /// The pocket in front at first: 0 money, 1 papers.
  final int initialTab;

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  /// Keeps what is typed, and the papers unlocked, when a phone is folded
  /// or a tablet turned.
  final _content = GlobalKey();

  late bool _isPapers = widget.initialTab == 1;

  /// The papers are built, and asked for, only once they were opened.
  late bool _hasOpenedPapers = _isPapers;

  void _show({required bool papers}) {
    if (papers == _isPapers) return;
    papers ? Fx.next() : Fx.back();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _isPapers = papers;
      _hasOpenedPapers = _hasOpenedPapers || papers;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    // With the keyboard up, the list needs every line it can get.
    final hasKeyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final isTwoPane = WideLayout.isTwoPane(context);
    final stack = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.md,
        AppSpacing.sm,
      ),
      child: _WalletStack(
        spending: widget.spending,
        wallet: widget.wallet,
        isPapers: _isPapers,
        onShow: _show,
      ),
    );
    final content = IndexedStack(
      key: _content,
      index: _isPapers ? 1 : 0,
      children: [
        SpendingTab(viewModel: widget.spending, showsMonthCard: false),
        if (_hasOpenedPapers)
          SafeArea(
            top: false,
            child: _Locked(
              unlock: widget.unlock,
              setPrivate: widget.setPrivate,
              child: WalletTab(viewModel: widget.wallet),
            ),
          )
        else
          const SizedBox.shrink(),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 44,
        titleSpacing: WideLayout.isTwoPane(context)
            ? null
            : WideLayout.titleSpacing(context),
        title: Text(l10n.walletScreenTitle, style: theme.textTheme.titleMedium),
      ),
      body: SafeArea(
        // The list runs on behind the bar at the foot.
        bottom: false,
        child: isTwoPane
            // The wallet lies open on one side, what is in it on the other.
            ? TwoPane(
                start: SingleChildScrollView(
                  child: SafeArea(top: false, child: stack),
                ),
                end: content,
              )
            : ContentWidth(
                child: Column(
                  children: [
                    AnimatedSize(
                      duration: AppMotion.brisk,
                      curve: Curves.easeOutCubic,
                      alignment: Alignment.topCenter,
                      child: hasKeyboard
                          ? const SizedBox(width: double.infinity)
                          : stack,
                    ),
                    Expanded(child: content),
                  ],
                ),
              ),
      ),
    );
  }
}

/// What the two pockets are made of: painted leather for the money, and
/// the green lining for the documents.
const _leather = BoxDecoration(
  color: Color(0xFF8A4A2E),
  image: AppPaint.leather,
);
const _lining = BoxDecoration(color: Color(0xFF2A6468), image: AppPaint.lining);

/// The wallet: the open pocket in front, and the edge of the other one
/// showing behind it with its name and what it holds.
class _WalletStack extends StatelessWidget {
  const _WalletStack({
    required this.spending,
    required this.wallet,
    required this.isPapers,
    required this.onShow,
  });

  final SpendingViewModel spending;
  final WalletViewModel wallet;
  final bool isPapers;
  final void Function({required bool papers}) onShow;

  /// How much of the pocket behind shows above the one in front.
  static const _peek = 42.0;
  static const _swap = Duration(milliseconds: 380);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const ink = Colors.white;
    final soft = Colors.white.withValues(alpha: 0.76);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -120) onShow(papers: true);
        if (velocity > 120) onShow(papers: false);
      },
      child: Stack(
        children: [
          // The pocket behind: narrower, so it reads as lying further back.
          Positioned(
            top: 0,
            left: 14,
            right: 14,
            height: _peek + 28,
            child: Semantics(
              button: true,
              child: AnimatedContainer(
                duration: _swap,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                decoration: (isPapers ? _leather : _lining).copyWith(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.pill),
                  ),
                ),
                // Its own surface, so the ripple shows over the gradient.
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.pill),
                    ),
                    onTap: () => onShow(papers: !isPapers),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: SizedBox(
                        height: _peek,
                        child: AnimatedSwitcher(
                          duration: _swap,
                          child: ListenableBuilder(
                            key: ValueKey(isPapers),
                            listenable: Listenable.merge([spending, wallet]),
                            builder: (context, _) => Row(
                              children: [
                                Icon(
                                  isPapers
                                      ? LucideIcons.banknote
                                      : LucideIcons.id_card,
                                  size: 18,
                                  color: ink,
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Text(
                                    isPapers
                                        ? l10n.walletMoneyTab
                                        : l10n.walletPapersTab,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      color: ink,
                                    ),
                                  ),
                                ),
                                Text(
                                  isPapers
                                      ? formatMoney(
                                          spending.total,
                                          l10n.localeName,
                                          currencyOf(context),
                                        )
                                      : '${wallet.count}',
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: soft,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Icon(
                                  isPapers
                                      ? LucideIcons.chevron_down
                                      : LucideIcons.chevron_up,
                                  size: 20,
                                  color: soft,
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
          // The pocket in front.
          Padding(
            padding: const EdgeInsets.only(top: _peek),
            child: AnimatedContainer(
              duration: _swap,
              curve: Curves.easeOutCubic,
              clipBehavior: Clip.antiAlias,
              decoration: (isPapers ? _lining : _leather).copyWith(
                borderRadius: BorderRadius.circular(AppRadius.card),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3A2418).withValues(alpha: 0.28),
                    blurRadius: 22,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              foregroundDecoration: const _Seam(),
              child: AnimatedSize(
                duration: _swap,
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: _swap,
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeIn,
                  // The pocket coming to the front slides down from where
                  // it was peeking out.
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween(
                        begin: const Offset(0, -0.14),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  layoutBuilder: (current, previous) => Stack(
                    alignment: Alignment.topCenter,
                    children: [...previous, ?current],
                  ),
                  child: isPapers
                      ? _PapersPocket(
                          key: const ValueKey('papers'),
                          wallet: wallet,
                        )
                      : ListenableBuilder(
                          key: const ValueKey('money'),
                          listenable: spending,
                          builder: (context, _) => SpendingMonthCard(
                            viewModel: spending,
                            isOnBrand: true,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The front of the papers pocket: how many are kept, and card edges
/// standing in it.
class _PapersPocket extends StatelessWidget {
  const _PapersPocket({super.key, required this.wallet});

  final WalletViewModel wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final soft = Colors.white.withValues(alpha: 0.76);
    return ListenableBuilder(
      listenable: wallet,
      builder: (context, _) => Padding(
        padding: const EdgeInsets.all(AppSpacing.md + 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.walletPapersTab,
                    style: theme.textTheme.titleSmall?.copyWith(color: soft),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${wallet.count}',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
            // Three cards standing in the pocket, each a little lower.
            SizedBox(
              width: 92,
              height: 58,
              child: Stack(
                children: [
                  for (final (index, alpha) in const [0.16, 0.26, 0.4].indexed)
                    Positioned(
                      left: index * 12.0,
                      top: index * 9.0,
                      width: 68,
                      height: 40,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: alpha),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: index == 2
                            ? const Icon(
                                LucideIcons.id_card,
                                size: 20,
                                color: Colors.white,
                              )
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A dashed line just inside the edge, like the seam of a wallet.
class _Seam extends Decoration {
  const _Seam();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _SeamPainter();
}

class _SeamPainter extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final size = configuration.size;
    if (size == null) return;
    const inset = 6.0;
    const dash = 5.0;
    const gap = 4.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            offset.dx + inset,
            offset.dy + inset,
            size.width - inset * 2,
            size.height - inset * 2,
          ),
          const Radius.circular(AppRadius.card - inset),
        ),
      );
    final paint = Paint()
      ..color = const Color(0x52FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash + gap) {
        canvas.drawPath(metric.extractPath(at, at + dash), paint);
      }
    }
  }
}

/// How long the app may be left before the papers lock again. Long enough
/// to take a photo of one and come back.
const walletRelockAfter = Duration(minutes: 1);

/// The time, replaceable in tests.
@visibleForTesting
DateTime Function() walletClock = DateTime.now;

/// Shows [child] once [unlock] succeeded. It asks by itself when it comes
/// into view. Leaving the app covers the papers at once, and locks them
/// again when it lasts longer than [walletRelockAfter].
class _Locked extends StatefulWidget {
  const _Locked({required this.unlock, required this.child, this.setPrivate});

  final Future<bool> Function() unlock;
  final void Function(bool isPrivate)? setPrivate;
  final Widget child;

  @override
  State<_Locked> createState() => _LockedState();
}

class _LockedState extends State<_Locked> with AutomaticKeepAliveClientMixin {
  bool _isOpen = false;
  bool _isAsking = false;

  /// Whether the app is not in front, so the list of recent apps shows a
  /// blank page instead of the papers.
  bool _isAway = false;
  DateTime? _leftAt;
  late final AppLifecycleListener _lifecycle;

  /// Kept while the other tab shows, so the papers are asked for once.
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    if (_isOpen) widget.setPrivate?.call(false);
    super.dispose();
  }

  void _onLifecycle(AppLifecycleState state) {
    // The system's own question for the fingerprint also takes the app
    // out of the front; that is not the user leaving.
    if (_isAsking) return;
    if (state != AppLifecycleState.resumed) {
      _leftAt ??= walletClock();
      if (!_isAway) setState(() => _isAway = true);
      return;
    }
    final leftAt = _leftAt;
    _leftAt = null;
    final wasLong =
        leftAt != null && walletClock().difference(leftAt) >= walletRelockAfter;
    setState(() {
      _isAway = false;
      if (wasLong && _isOpen) {
        _isOpen = false;
        widget.setPrivate?.call(false);
      }
    });
    if (wasLong) _ask();
  }

  Future<void> _ask() async {
    if (_isOpen || _isAsking || !mounted) return;
    _isAsking = true;
    final isOpen = await widget.unlock();
    _isAsking = false;
    if (mounted && isOpen) {
      widget.setPrivate?.call(true);
      setState(() => _isOpen = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isOpen) {
      // Kept in the tree while covered, so nothing typed or scrolled is lost.
      return Stack(
        fit: StackFit.expand,
        children: [widget.child, if (_isAway) const PaintedPage()],
      );
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              LucideIcons.lock,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.walletLocked,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonalIcon(
              onPressed: _ask,
              icon: const Icon(LucideIcons.fingerprint_pattern),
              label: Text(l10n.walletUnlock),
            ),
          ],
        ),
      ),
    );
  }
}
