import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';
import '../../data/typing_channel.dart';
import '../../domain/discussion.dart';
import '../discussion_providers.dart';

import 'message_thread.dart';

/// The existing conversation lives directly below the content that started it.
/// Uses the same provider, message IDs, pagination, send and retry behavior as
/// the full-screen thread. No second chat data model or nested scroll view.
class ContextualConversation extends ConsumerStatefulWidget {
  const ContextualConversation({super.key, required this.activityId});
  final String activityId;

  @override
  ConsumerState<ContextualConversation> createState() =>
      _ContextualConversationState();
}

class _ContextualConversationState extends ConsumerState<ContextualConversation>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _focus = FocusNode();
  Timer? _poll;
  late final AppLifecycleListener _lifecycle;
  bool _resumed = true;
  bool _older = false;
  StreamSubscription<bool>? _typingSub;
  bool _partnerTyping = false;

  /// The message being answered (press and hold on it), or null.
  DiscussionMessage? _replyTo;

  void _reply(DiscussionMessage message) {
    setState(() => _replyTo = message);
    _focus.requestFocus();
  }

  DateTime _lastPing = DateTime.fromMillisecondsSinceEpoch(0);

  DiscussionController get _controller =>
      ref.read(discussionProvider(widget.activityId).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(_revealInput);
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _resumed = true;
        unawaited(_controller.refresh());
      },
      onHide: () => _resumed = false,
    );
    _typingSub = ref
        .read(typingChannelProvider)
        .partnerTyping(widget.activityId)
        .listen((typing) {
          if (mounted && typing != _partnerTyping) {
            setState(() => _partnerTyping = typing);
          }
        });
    _input.addListener(_typing);
    _poll = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted &&
          _resumed &&
          TickerMode.valuesOf(context).enabled &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        unawaited(_controller.refresh());
      }
    });
  }

  /// At most one "typing" signal every two seconds, only with text.
  void _typing() {
    if (_input.text.trim().isEmpty) return;
    final now = DateTime.now();
    if (now.difference(_lastPing) < const Duration(seconds: 2)) return;
    _lastPing = now;
    ref.read(typingChannelProvider).ping(widget.activityId);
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
    _poll?.cancel();
    unawaited(_typingSub?.cancel());
    _input.removeListener(_typing);
    _lifecycle.dispose();
    _focus.removeListener(_revealInput);
    _focus.dispose();
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _input.text;
    if (body.trim().isEmpty) return;
    _input.clear();
    unawaited(AtchaHaptics.light());
    final replyTo = _replyTo;
    setState(() => _replyTo = null);
    await _controller.send(body, replyTo: replyTo);
    if (mounted) _revealInput();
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
    if (!detail.canDiscuss) return const SizedBox.shrink();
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
          EmojiReactionBar(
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
            onToggle: (emoji, on) => unawaited(_toggle(emoji, on)),
          ),
          const SizedBox(height: AtchaSpace.lg),
        ],
        Semantics(
          header: true,
          child: Text(
            l10n.discussThreadLabel,
            style: context.type.title3.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
        ),
        if (detail.summary.messageCount > detail.messages.length &&
            _controller.hasOlder)
          AtchaButton.tertiary(
            label: l10n.discussOlderMessages,
            onPressed: _older ? null : _loadOlder,
          ),
        MessageThread(
          onReply: _reply,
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
          child: _partnerTyping
              ? TypingBubble(name: partnerName)
              : const SizedBox(width: double.infinity),
        ),
        const SizedBox(height: 16),
        MessageComposer(
          controller: _input,
          focusNode: _focus,
          replyingTo: _replyTo == null
              ? null
              : l10n.discussReplyingTo(_replyTo!.mine ? myName : partnerName),
          replySnippet: _replyTo?.body,
          onCancelReply: () => setState(() => _replyTo = null),
          hint: l10n.messageComposerHint,
          embedded: true,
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
    final colors = context.colors;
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
              padding: const EdgeInsets.symmetric(
                horizontal: AtchaSpace.md,
                vertical: AtchaSpace.sm + 2,
              ),
              decoration: BoxDecoration(
                color: colors.glassBorder.withValues(alpha: 0.3),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                  bottomRight: Radius.circular(18),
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
                              color: colors.textSecondary,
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
