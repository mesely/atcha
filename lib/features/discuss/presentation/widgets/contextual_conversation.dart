import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/supabase/failure.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../session/presentation/session_controller.dart';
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
    _poll = Timer.periodic(const Duration(seconds: 10), (_) {
      if (mounted &&
          _resumed &&
          TickerMode.valuesOf(context).enabled &&
          (ModalRoute.of(context)?.isCurrent ?? true)) {
        unawaited(_controller.refresh());
      }
    });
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
    await _controller.send(body);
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
          messages: detail.messages,
          myName: myName,
          partnerName: partnerName,
          myImage: ref.watch(myAvatarImageProvider),
          partnerImage: ref.watch(partnerAvatarImageProvider),
          onRetry: (id) => unawaited(_controller.retry(id)),
        ),
        const SizedBox(height: 16),
        MessageComposer(
          controller: _input,
          focusNode: _focus,
          hint: l10n.messageComposerHint,
          embedded: true,
          onSend: () => unawaited(_send()),
        ),
      ],
    );
  }
}
