import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';
import '../discussion_providers.dart';
import '../thread_actions.dart';
import '../thread_live.dart';

import 'message_thread.dart';
import 'result_reactions.dart';

/// The existing conversation lives directly below the content that started it.
/// Uses the same provider, message IDs, pagination, send and retry behavior as
/// the full-screen thread. No second chat data model or nested scroll view.
class ContextualConversation extends ConsumerStatefulWidget {
  const ContextualConversation({
    super.key,
    required this.activityId,
    this.waitingNote,
    this.compact = false,
  });
  final String activityId;

  /// A conversation that is one part of a longer page (a journey's
  /// reveal): a small eyebrow instead of the section title, no "no messages
  /// yet" line, and the input right under the last message.
  final bool compact;

  /// Said quietly in place of the conversation while it is not open to you
  /// yet (the rest of a journey still to answer). Nothing when null.
  final String? waitingNote;

  @override
  ConsumerState<ContextualConversation> createState() =>
      _ContextualConversationState();
}

class _ContextualConversationState extends ConsumerState<ContextualConversation>
    with
        WidgetsBindingObserver,
        ThreadActions<ContextualConversation>,
        ThreadLive<ContextualConversation> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  bool _older = false;

  @override
  TextEditingController get threadInput => _input;
  @override
  FocusNode get threadFocus => _focus;
  @override
  DiscussionController get threadController => _controller;
  @override
  String get liveThreadId => widget.activityId;
  @override
  Future<void> liveRefresh() => _controller.refresh();

  DiscussionController get _controller =>
      ref.read(discussionProvider(widget.activityId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(_revealInput);
  }

  @override
  void didChangeMetrics() => _revealInput();

  void _revealInput() {
    if (!_focus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _focus.context;
      if (mounted && target != null) {
        unawaited(
          Scrollable.ensureVisible(
            target,
            alignment: 1,
            duration: context.motion.base,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus.removeListener(_revealInput);
    _focus.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (await submitCompose() && mounted) _revealInput();
  }

  Future<void> _toggle(String emoji, bool on) async {
    try {
      await _controller.toggleReaction(emoji, on: on);
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    }
  }

  Future<void> _loadOlder() async {
    if (_older) return;
    final position = Scrollable.maybeOf(context)?.position;
    final offset = position?.pixels;
    final extent = position?.maxScrollExtent;
    setState(() => _older = true);
    try {
      await _controller.loadOlder();
      if (mounted && position != null && offset != null && extent != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !position.hasPixels) return;
          position.jumpTo(
            (offset + position.maxScrollExtent - extent).clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            ),
          );
        });
      }
    } on Object catch (e) {
      if (mounted) {
        Toast.show(
          context,
          mapError(e).message(context.l10n),
          kind: ToastKind.error,
        );
      }
    } finally {
      if (mounted) setState(() => _older = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(discussionProvider(widget.activityId));
    final detail = data.value;
    final session = ref.watch(sessionProvider).value;
    final l10n = context.l10n;
    if (detail == null) {
      return data.hasError && !data.isLoading
          ? ErrorState(
              message: mapError(data.error!).message(l10n),
              onRetry: () => unawaited(_controller.refresh()),
            )
          : const Center(child: AtchaPairLoader());
    }
    if (!detail.canDiscuss) {
      final note = widget.waitingNote;
      return note == null
          ? const SizedBox.shrink()
          : Text(
              note,
              key: const ValueKey('conversation-waiting'),
              style: AtType.small.copyWith(color: context.at.ivory2),
            );
    }
    final myName = session?.me.firstName.isNotEmpty == true
        ? session!.me.firstName
        : l10n.you;
    final partner = session?.partner?.firstName;
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.activityId.startsWith('memory:')) ...[
          ResultReactions(
            reactions: [
              for (final r in detail.summary.reactions)
                AtchaEmojiReaction(
                  emoji: r.emoji,
                  count: r.count,
                  mine: r.mine,
                  partner: r.userIds.contains(session?.partner?.id),
                ),
            ],
            partnerName: partnerName,
            addLabel: true,
            onToggle: (emoji, on) => unawaited(_toggle(emoji, on)),
          ),
          const SizedBox(height: 20),
        ],
        Padding(
          padding: EdgeInsets.only(bottom: widget.compact ? 10 : 14),
          child: Semantics(
            header: true,
            child: widget.compact
                ? AtEyebrow(l10n.discussThreadLabel)
                : Text(
                    l10n.discussThreadLabel,
                    style: AtType.section.copyWith(color: context.at.ivory),
                  ),
          ),
        ),
        if (detail.summary.messageCount > detail.messages.length &&
            _controller.hasOlder)
          Align(
            alignment: Alignment.centerLeft,
            child: AtLink(
              l10n.discussOlderMessages,
              onPressed: _older ? null : _loadOlder,
            ),
          ),
        if (!widget.compact || detail.messages.isNotEmpty)
          MessageThread(
            onReply: reply,
            onEdit: edit,
            onDelete: (m) => unawaited(delete(m)),
            onReact: (m, e) => unawaited(react(m, e)),
            myUserId: ref.watch(sessionProvider).value?.userId,
            messages: detail.messages,
            myName: myName,
            partnerName: partnerName,
            myImage: ref.watch(myAvatarImageProvider),
            partnerImage: ref.watch(partnerAvatarImageProvider),
            onRetry: (id) => unawaited(_controller.retry(id)),
          ),
        AnimatedSize(
          duration: context.motion.fast,
          alignment: Alignment.topLeft,
          child: partnerTyping
              ? TypingBubble(name: partnerName)
              : const SizedBox(width: double.infinity),
        ),
        SizedBox(height: widget.compact ? 8 : 16),
        MessageComposer(
          controller: _input,
          focusNode: _focus,
          replyingTo: composeTitle(myName, partnerName),
          replySnippet: composeSnippet,
          editing: editing != null,
          onCancelReply: cancelCompose,
          hint: l10n.messageComposerHint,
          embedded: true,
          onTextChanged: pingTyping,
          onSend: () => unawaited(_send()),
        ),
      ],
    );
  }
}

/// The partner is writing: three soft dots in a bubble, on their side.
class TypingBubble extends StatefulWidget {
  const TypingBubble({super.key, required this.name});

  final String name;

  @override
  State<TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _dots = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _dots.stop();
    } else if (!_dots.isAnimating) {
      unawaited(_dots.repeat());
    }
  }

  @override
  void dispose() {
    _dots.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tones = KonusBubbleTones.of(context.at);
    return Semantics(
      liveRegion: true,
      label: context.l10n.convoTyping(widget.name),
      child: ExcludeSemantics(
        child: Padding(
          key: const ValueKey('typing-bubble'),
          padding: const EdgeInsets.only(top: AtchaSpace.sm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: tones.theirs,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                  bottomLeft: Radius.circular(6),
                ),
              ),
              child: AnimatedBuilder(
                animation: _dots,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 4),
                        child: Opacity(
                          opacity:
                              0.35 +
                              0.65 *
                                  (((_dots.value * 3 - i) % 3) < 1
                                      ? 1 - ((_dots.value * 3 - i) % 3)
                                      : 0),
                          child: Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: tones.onTheirs.withValues(alpha: .55),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
