import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../data/repositories/chat_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/wide_layout.dart';
import '../../../core/widgets/centered_message.dart';
import 'chat_panel.dart';

/// When [chat] was held, as the user reads dates and times.
String oldChatWhen(BuildContext context, OldChat chat) {
  final localizations = MaterialLocalizations.of(context);
  final at = chat.at;
  if (at != null) {
    return '${localizations.formatMediumDate(at)} · '
        '${TimeOfDay.fromDateTime(at).format(context)}';
  }
  final day = DateTime.tryParse(chat.day);
  return day == null ? chat.day : localizations.formatMediumDate(day);
}

/// The chats that are over, newest first.
class ChatHistoryScreen extends StatelessWidget {
  const ChatHistoryScreen({super.key, required this.chats});

  final List<OldChat> chats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(l10n.chatHistory),
      ),
      body: chats.isEmpty
          ? CenteredMessage(title: l10n.chatHistoryEmpty)
          : ListView.builder(
              padding: WideLayout.page(
                context,
                const EdgeInsets.symmetric(vertical: AppSpacing.sm),
              ),
              itemCount: chats.length,
              itemBuilder: (context, index) => OldChatTile(chat: chats[index]),
            ),
    );
  }
}

/// One chat that is over, as a line that opens it.
class OldChatTile extends StatelessWidget {
  const OldChatTile({super.key, required this.chat});

  final OldChat chat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(
        LucideIcons.message_circle,
        color: theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(chat.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(oldChatWhen(context, chat)),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => _OldChatScreen(chat: chat)),
      ),
    );
  }
}

/// What was said in one chat that is over, to read.
class _OldChatScreen extends StatelessWidget {
  const _OldChatScreen({required this.chat});

  final OldChat chat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: WideLayout.titleSpacing(context),
        title: Text(oldChatWhen(context, chat)),
      ),
      body: ListView(
        padding: WideLayout.page(context, const EdgeInsets.all(AppSpacing.md)),
        children: [
          if (chat.summary.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                chat.summary,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
          for (final message in chat.messages)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ChatBubble(message: message),
            ),
        ],
      ),
    );
  }
}
