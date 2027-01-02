import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../data/repositories/chat_repository.dart';
import '../../../../domain/models/chat.dart';
import '../../../../domain/models/quick_command.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../routing/routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/paint.dart';
import '../../../core/widgets/entrance.dart';
import '../../plan/view_models/plan_view_model.dart';
import '../view_models/chat_view_model.dart';
import 'chat_history_screen.dart';
import 'command_list.dart';

/// The conversation with the companion, newest message at the bottom.
class ChatPanel extends StatelessWidget {
  const ChatPanel({
    super.key,
    required this.viewModel,
    required this.companionName,
    required this.onCommand,
  });

  final ChatViewModel viewModel;
  final String companionName;

  /// Puts the sign of a command into the message box.
  final ValueChanged<QuickCommand> onCommand;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final messages = viewModel.messages;
        return Column(
          children: [
            Expanded(
              child: messages.isEmpty && !viewModel.isThinking
                  ? _EmptyChat(
                      companionName: companionName,
                      chats: viewModel.oldChats(),
                      onCommand: onCommand,
                    )
                  : ListView.builder(
                      // Newest first from the bottom, so the list stays
                      // pinned to the latest message as it grows.
                      reverse: true,
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.md,
                        AppSpacing.sm,
                      ),
                      itemCount:
                          messages.length + (viewModel.isThinking ? 2 : 1),
                      itemBuilder: (context, index) {
                        // On top of everything: this conversation is
                        // today's, a new one starts tomorrow.
                        if (index ==
                            messages.length + (viewModel.isThinking ? 1 : 0)) {
                          return _DayNote(text: l10n.chatNewDay);
                        }
                        if (viewModel.isThinking) {
                          if (index == 0) {
                            return Row(
                              children: [
                                Expanded(
                                  child: _Thinking(
                                    label: l10n.chatThinking(companionName),
                                    words: l10n.chatThinkingWords.split('|'),
                                  ),
                                ),
                                TextButton.icon(
                                  key: const ValueKey('chat-stop'),
                                  onPressed: viewModel.stop,
                                  icon: const Icon(LucideIcons.square),
                                  label: Text(l10n.focusStop),
                                ),
                              ],
                            );
                          }
                          index--;
                        }
                        final message = messages[messages.length - 1 - index];
                        final bubble = ChatBubble(
                          // Its own key, so the letters go on appearing
                          // when the list is drawn again.
                          key: ObjectKey(message),
                          message: message,
                          isTyped: identical(message, viewModel.freshReply),
                          onTyped: viewModel.markReplyShown,
                          onAcceptOffer: () => viewModel.acceptOffer(message),
                        );
                        return Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                          // Under the last message, when it got no answer.
                          child: index == 0 && viewModel.canRetry
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    bubble,
                                    TextButton.icon(
                                      key: const ValueKey('chat-retry'),
                                      onPressed: viewModel.retry,
                                      icon: const Icon(LucideIcons.refresh_cw),
                                      label: Text(l10n.retry),
                                    ),
                                  ],
                                )
                              : bubble,
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DayNote extends StatelessWidget {
  const _DayNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// A new chat: a word of welcome with what can be written down, and under
/// it the chats that are over.
class _EmptyChat extends StatelessWidget {
  const _EmptyChat({
    required this.companionName,
    required this.chats,
    required this.onCommand,
  });

  final String companionName;
  final List<OldChat> chats;
  final ValueChanged<QuickCommand> onCommand;

  /// Enough to find the last few; the rest are behind the menu.
  static const _shown = 8;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final greeting = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.chatEmptyTitle(companionName),
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.chatEmptyBody,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: CommandList(onPick: onCommand),
        ),
      ],
    );
    if (chats.isEmpty) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: greeting,
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: greeting,
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text(
            l10n.chatHistory,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final chat in chats.take(_shown)) OldChatTile(chat: chat),
      ],
    );
  }
}

/// One message of the chat. Without [onAcceptOffer] it is only read.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    this.onAcceptOffer,
    this.isTyped = false,
    this.onTyped,
  });

  final ChatMessage message;

  /// Whether the words appear little by little, as if being written.
  final bool isTyped;

  /// Called once the words have begun to appear.
  final VoidCallback? onTyped;
  final VoidCallback? onAcceptOffer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isUser = message.role == ChatRole.user;
    const corner = Radius.circular(AppRadius.pill);
    const tail = Radius.circular(6);
    final offer = message.offerTask;

    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: LayoutBuilder(
        builder: (context, box) => ConstrainedBox(
          constraints: BoxConstraints(maxWidth: box.maxWidth * 0.88),
          child: Column(
            crossAxisAlignment: isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  image: isUser ? AppPaint.lead : null,
                  color: isUser
                      ? AppColors.lead
                      : message.isError
                      ? scheme.error.withValues(alpha: 0.10)
                      : scheme.surfaceContainer,
                  border: isUser
                      ? null
                      : Border.all(
                          color: message.isError
                              ? scheme.error.withValues(alpha: 0.4)
                              : scheme.outlineVariant,
                        ),
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: corner,
                    topEnd: corner,
                    bottomStart: isUser ? corner : tail,
                    bottomEnd: isUser ? tail : corner,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm + 2,
                  ),
                  child: TypedText(
                    text: message.text,
                    isTyped: isTyped,
                    onStarted: onTyped,
                    builder: (text) => SelectableText(
                      text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        height: 1.4,
                        color: isUser ? Colors.white : scheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ),
              for (final action in message.actions)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: _ActionCard(action: action),
                ),
              if (offer != null && onAcceptOffer != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: ActionChip(
                    avatar: const Icon(LucideIcons.list_plus, size: 18),
                    label: Text(l10n.chatOfferAdd),
                    shape: const StadiumBorder(),
                    onPressed: onAcceptOffer,
                  ),
                ),
              // Out of answers for the day: a plan has more of them.
              if (message.isLimit &&
                  context.watch<PlanViewModel?>()?.status != PlanStatus.pro)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: ActionChip(
                    avatar: const Icon(LucideIcons.award, size: 18),
                    label: Text(l10n.chatErrorLimitPlans),
                    shape: const StadiumBorder(),
                    onPressed: () => context.push(Routes.plan),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the companion did, as a small card under its message.
class _ActionCard extends StatelessWidget {
  const _ActionCard({required this.action});

  final ChatAction action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, text) = switch (action.kind) {
      ChatActionKind.taskAdded => (
        LucideIcons.list_plus,
        l10n.chatActionAdded(action.label),
      ),
      ChatActionKind.taskDone => (
        LucideIcons.circle_check,
        l10n.chatActionDone(action.label),
      ),
      ChatActionKind.noteAdded => (
        LucideIcons.sticky_note,
        l10n.chatActionNote(action.label),
      ),
      ChatActionKind.expenseAdded => (
        LucideIcons.banknote,
        l10n.chatActionExpense(action.label),
      ),
      ChatActionKind.updated => (
        LucideIcons.pencil,
        l10n.chatActionUpdated(action.label),
      ),
      ChatActionKind.deleted => (
        LucideIcons.trash,
        l10n.chatActionDeleted(action.label),
      ),
      ChatActionKind.remembered => (
        LucideIcons.brain,
        l10n.chatActionRemembered(action.label),
      ),
      ChatActionKind.forgot => (
        LucideIcons.brain,
        l10n.chatActionForgot(action.label),
      ),
      ChatActionKind.eventAdded => (
        LucideIcons.calendar_check,
        l10n.chatActionEvent(action.label),
      ),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm + AppSpacing.xs,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: scheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Shows [text] whole, or with [isTyped] lets it appear little by little
/// the first time it is shown, the way an answer is written out.
class TypedText extends StatefulWidget {
  const TypedText({
    super.key,
    required this.text,
    required this.builder,
    this.isTyped = false,
    this.onStarted,
  });

  final String text;
  final bool isTyped;

  /// Called once when the writing out begins, so whoever asked for it can
  /// stop asking: the next time the text is shown, it is shown whole.
  final VoidCallback? onStarted;
  final Widget Function(String shown) builder;

  @override
  State<TypedText> createState() => _TypedTextState();
}

class _TypedTextState extends State<TypedText>
    with SingleTickerProviderStateMixin {
  /// Letters a second; long answers are still out within [_longest].
  static const _speed = 55;
  static const _longest = Duration(seconds: 6);

  AnimationController? _controller;

  @override
  void initState() {
    super.initState();
    if (!widget.isTyped || widget.text.isEmpty) return;
    final wanted = Duration(
      milliseconds: widget.text.characters.length * 1000 ~/ _speed,
    );
    _controller = AnimationController(
      vsync: this,
      duration: wanted > _longest ? _longest : wanted,
    )..addListener(() => setState(() {}));
    widget.onStarted?.call();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = _controller;
    if (controller == null ||
        controller.isAnimating ||
        controller.isCompleted) {
      return;
    }
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.value = 1;
    } else {
      controller.forward();
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || controller.isCompleted) {
      return widget.builder(widget.text);
    }
    final letters = widget.text.characters;
    final shown = (letters.length * controller.value).ceil();
    return widget.builder(letters.take(shown).toString());
  }
}

/// Three dots that take turns rising while the companion writes, with a
/// word next to them for what it is up to, which changes as it goes on.
class _Thinking extends StatefulWidget {
  const _Thinking({required this.label, required this.words});

  final String label;

  /// Ways to say "thinking", shown one after the other.
  final List<String> words;

  @override
  State<_Thinking> createState() => _ThinkingState();
}

class _ThinkingState extends State<_Thinking>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  Timer? _timer;

  /// Starts somewhere else each time, so it is not always the same word.
  late int _word = DateTime.now().millisecond % widget.words.length;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
      if (mounted) setState(() => _word = (_word + 1) % widget.words.length);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Semantics(
          label: widget.label,
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xs,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var dot = 0; dot < 3; dot++)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: Transform.translate(
                              offset: Offset(0, -4 * _lift(dot)),
                              child: Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  AnimatedSwitcher(
                    duration: AppMotion.quick,
                    child: Text(
                      '${widget.words[_word]}…',
                      key: ValueKey(_word),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// How high [dot] is right now, 0..1; each dot follows the one before.
  double _lift(int dot) {
    final phase = (_controller.value - dot * 0.18) % 1.0;
    return phase < 0.4
        ? Curves.easeInOut.transform(1 - (phase - 0.2).abs() / 0.2)
        : 0;
  }
}
