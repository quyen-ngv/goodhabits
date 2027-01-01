import 'package:flutter/material.dart';

import '../../../../data/repositories/notice_repository.dart';
import '../../../../domain/models/notice.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/centered_message.dart';

/// What the app did or noticed lately, newest first. Opening the screen
/// marks everything as read.
class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key, required this.notices});

  final NoticeRepository notices;

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  /// What was unread when the screen opened, so it still stands out while
  /// it is being read.
  late final Set<int> _fresh = {
    for (final notice in widget.notices.all)
      if (!notice.isRead) notice.at.millisecondsSinceEpoch,
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => widget.notices.markAllRead(),
    );
  }

  Future<void> _clear(List<Notice> notices) async {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    await widget.notices.clear();
    toast.show(
      l10n.itemDeleted,
      icon: Icons.delete_outline_rounded,
      actionLabel: l10n.undo,
      onAction: () => widget.notices.restore(notices),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.notices,
      builder: (context, _) {
        final notices = widget.notices.all;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: WideLayout.titleSpacing(context),
            title: Text(l10n.noticesTitle),
            actions: [
              if (notices.isNotEmpty)
                IconButton(
                  tooltip: l10n.noticesClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _clear(notices),
                ),
            ],
          ),
          body: SafeArea(
            child: notices.isEmpty
                ? CenteredMessage(title: l10n.noticesEmpty)
                : ListView.separated(
                    padding: WideLayout.page(
                      context,
                      const EdgeInsets.all(AppSpacing.md),
                    ),
                    itemCount: notices.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final notice = notices[index];
                      return _NoticeTile(
                        notice: notice,
                        isFresh: _fresh.contains(
                          notice.at.millisecondsSinceEpoch,
                        ),
                      );
                    },
                  ),
          ),
        );
      },
    );
  }
}

class _NoticeTile extends StatelessWidget {
  const _NoticeTile({required this.notice, required this.isFresh});

  final Notice notice;
  final bool isFresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final (icon, tint, title, body) = switch (notice.kind) {
      NoticeKind.dodge => (
        Icons.hourglass_top_rounded,
        scheme.error,
        l10n.noticeDodgeTitle(notice.count),
        // The system's own picker never says which app it was.
        notice.label.isEmpty
            ? l10n.interceptPenalty(notice.count)
            : l10n.noticeDodgeBody(notice.label),
      ),
      NoticeKind.quickImported => (
        Icons.edit_note_rounded,
        AppColors.meadow,
        l10n.noticeQuickImportedTitle,
        l10n.noticeLines(notice.count),
      ),
      NoticeKind.quickReviewed => (
        Icons.auto_fix_high_rounded,
        scheme.tertiary,
        l10n.noticeQuickReviewedTitle,
        l10n.noticeLines(notice.count),
      ),
    };
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(notice.at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 22, color: tint),
          ),
          const SizedBox(width: AppSpacing.sm + AppSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(title, style: theme.textTheme.titleSmall),
                    ),
                    if (isFresh)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  body,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${localizations.formatMediumDate(notice.at)} · $time',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.outline,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
