import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../data/repositories/notice_repository.dart';
import '../../../../domain/models/notice.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/fx.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/centered_message.dart';

/// What the app did or noticed lately, newest first. A dot marks what has
/// not been seen; a tap on the notice takes it away.
class NoticesScreen extends StatelessWidget {
  const NoticesScreen({super.key, required this.notices});

  final NoticeRepository notices;

  Future<void> _clear(BuildContext context, List<Notice> cleared) async {
    final l10n = AppLocalizations.of(context);
    final toast = AppToast.of(context);
    await notices.clear();
    toast.show(
      l10n.itemDeleted,
      icon: LucideIcons.trash,
      actionLabel: l10n.undo,
      onAction: () => notices.restore(cleared),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: notices,
      builder: (context, _) {
        final all = notices.all;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: WideLayout.titleSpacing(context),
            title: Text(l10n.noticesTitle),
            actions: [
              if (all.any((notice) => !notice.isRead))
                IconButton(
                  tooltip: l10n.noticesReadAll,
                  icon: const Icon(LucideIcons.check_check),
                  onPressed: () {
                    Fx.tap();
                    notices.markAllRead();
                  },
                ),
              if (all.isNotEmpty)
                IconButton(
                  tooltip: l10n.noticesClear,
                  icon: const Icon(LucideIcons.list_x),
                  onPressed: () => _clear(context, all),
                ),
            ],
          ),
          body: SafeArea(
            child: all.isEmpty
                ? CenteredMessage(title: l10n.noticesEmpty)
                : ListView.separated(
                    padding: WideLayout.page(
                      context,
                      const EdgeInsets.all(AppSpacing.md),
                    ),
                    itemCount: all.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final notice = all[index];
                      return _NoticeTile(
                        notice: notice,
                        onTap: notice.isRead
                            ? null
                            : () {
                                Fx.tap();
                                notices.markRead(notice);
                              },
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
  const _NoticeTile({required this.notice, required this.onTap});

  final Notice notice;

  /// Marks it as seen; null once it is.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final localizations = MaterialLocalizations.of(context);
    final (icon, tint, title, body) = switch (notice.kind) {
      NoticeKind.dodge => (
        LucideIcons.hourglass,
        scheme.error,
        l10n.noticeDodgeTitle(notice.count),
        // The system's own picker never says which app it was.
        notice.label.isEmpty
            ? l10n.interceptPenalty(notice.count)
            : l10n.noticeDodgeBody(notice.label),
      ),
      NoticeKind.quickImported => (
        LucideIcons.notebook_pen,
        AppColors.meadow,
        l10n.noticeQuickImportedTitle,
        l10n.noticeLines(notice.count),
      ),
      NoticeKind.quickReviewed => (
        LucideIcons.wand_sparkles,
        scheme.tertiary,
        l10n.noticeQuickReviewedTitle,
        l10n.noticeLines(notice.count),
      ),
    };
    final time = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(notice.at),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return Material(
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm + AppSpacing.xs),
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
                        if (!notice.isRead)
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
        ),
      ),
    );
  }
}
