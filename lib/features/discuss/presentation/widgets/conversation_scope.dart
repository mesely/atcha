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
import 'contextual_conversation.dart' show TypingBubble;
import 'conversation_header.dart';
import 'message_thread.dart';

/// What a result page needs to hold its conversation: the thread to put in
/// the scroll, and the composer to pin under it.
class ConversationParts {
  const ConversationParts({required this.thread, required this.composer});

  /// The conversation: its header, the messages, "yazıyor…". Empty when the
  /// thread is not open to you yet.
  final Widget thread;

  /// The message field, pinned at the bottom of the page so you can type the
  /// moment you have read the result; null when you cannot discuss yet.
  final Widget? composer;
}

/// Owns one conversation's live state (reply, edit, send, polling, typing)
/// for a result page that scrolls and pins its composer: the page puts
/// [ConversationParts.thread] in its scroll and [ConversationParts.composer]
/// under it. The same data, ids, pagination, send and retry as the thread
/// screen: no second chat model.
class ConversationScope extends ConsumerStatefulWidget {
  const ConversationScope({
    super.key,
    required this.activityId,
    required this.builder,
  });

  final String activityId;
  final Widget Function(BuildContext context, ConversationParts parts) builder;

  @override
  ConsumerState<ConversationScope> createState() => _ConversationScopeState();
}

class _ConversationScopeState extends ConsumerState<ConversationScope>
    with ThreadActions<ConversationScope>, ThreadLive<ConversationScope> {
  final _input = TextEditingController();
  final _focus = FocusNode();
  final _end = GlobalKey();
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
  void dispose() {
    _focus.dispose();
    _input.dispose();
    super.dispose();
  }

  /// Brings the end of the conversation into view (your new message).
  void _showEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _end.currentContext;
      if (!mounted || target == null) return;
      unawaited(
        Scrollable.ensureVisible(
          target,
          duration: context.motion.durationStandard,
          curve: context.motion.curveShared,
        ),
      );
    });
  }

  Future<void> _send() async {
    if (await submitCompose() && mounted) _showEnd();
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
    final l10n = context.l10n;
    final data = ref.watch(discussionProvider(widget.activityId));
    final detail = data.value;
    final session = ref.watch(sessionProvider).value;
    if (detail == null) {
      return widget.builder(
        context,
        ConversationParts(
          thread: data.hasError && !data.isLoading
              ? ErrorState(
                  compact: true,
                  message: mapError(data.error!).message(l10n),
                  onRetry: () => unawaited(_controller.refresh()),
                )
              : const Center(child: AtchaPairLoader()),
          composer: null,
        ),
      );
    }
    if (!detail.canDiscuss) {
      return widget.builder(
        context,
        const ConversationParts(thread: SizedBox.shrink(), composer: null),
      );
    }
    final myName = session?.me.firstName.isNotEmpty == true
        ? session!.me.firstName
        : l10n.you;
    final partner = session?.partner?.firstName;
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;
    final thread = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ConversationHeader(activityId: widget.activityId),
        if (detail.summary.messageCount > detail.messages.length &&
            _controller.hasOlder)
          Align(
            alignment: Alignment.centerLeft,
            child: AtLink(
              l10n.discussOlderMessages,
              onPressed: _older ? null : _loadOlder,
            ),
          ),
        MessageThread(
          onReply: reply,
          onEdit: edit,
          onDelete: (m) => unawaited(delete(m)),
          onReact: (m, e) => unawaited(react(m, e)),
          myUserId: session?.userId,
          messages: detail.messages,
          myName: myName,
          partnerName: partnerName,
          myImage: ref.watch(myAvatarImageProvider),
          partnerImage: ref.watch(partnerAvatarImageProvider),
          onRetry: (id) => unawaited(_controller.retry(id)),
        ),
        AnimatedSize(
          duration: context.motion.durationSmall,
          curve: context.motion.curveFunctional,
          alignment: Alignment.topLeft,
          child: partnerTyping
              ? TypingBubble(name: partnerName)
              : const SizedBox(width: double.infinity),
        ),
        SizedBox.shrink(key: _end),
      ],
    );
    final composer = MessageComposer(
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
    );
    return widget.builder(
      context,
      ConversationParts(thread: thread, composer: composer),
    );
  }
}
