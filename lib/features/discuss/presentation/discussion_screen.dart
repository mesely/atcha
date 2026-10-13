import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/discussion.dart';
import 'discussion_labels.dart';
import 'discussion_providers.dart';
import 'widgets/discussion_result.dart';
import 'widgets/message_thread.dart';

/// How often an open conversation asks for your partner's new messages.
const discussionPollInterval = Duration(seconds: 10);

/// One thing you did together, its result, your reactions and the two of
/// you talking about it. Opens from Konuş, from Today after a reveal and
/// at the end of a round.
class DiscussionScreen extends ConsumerStatefulWidget {
  const DiscussionScreen({
    super.key,
    required this.activityId,
    this.focusComposer = false,
    this.recap = false,
  });

  final String activityId;

  /// Opened from Geçmiş: the moment as it was saved (its result, its art,
  /// the messages of the time), read-only. Konuş keeps the live thread.
  final bool recap;

  /// Opens with the keyboard up (the "Konuş" button on a result).
  final bool focusComposer;

  @override
  ConsumerState<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends ConsumerState<DiscussionScreen> {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  final _focus = FocusNode();
  late final AppLifecycleListener _lifecycle;
  Timer? _poll;
  bool _resumed = true;
  int _seenMessages = -1;
  bool _loadingOlder = false;

  /// The message being answered (press and hold on it), or null.
  DiscussionMessage? _replyTo;

  void _reply(DiscussionMessage message) {
    setState(() => _replyTo = message);
    _focus.requestFocus();
  }

  DiscussionController get _controller =>
      ref.read(discussionProvider(widget.activityId).notifier);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _resumed = true;
        unawaited(_controller.refresh());
      },
      onHide: () => _resumed = false,
    );
    if (!widget.recap) {
      _poll = Timer.periodic(discussionPollInterval, (_) {
        final visible = mounted && (ModalRoute.of(context)?.isCurrent ?? true);
        if (_resumed && visible) unawaited(_controller.refresh());
      });
    }
    if (widget.focusComposer && !widget.recap) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focus.requestFocus();
      });
    }
  }

  @override
  void dispose() {
    _poll?.cancel();
    _lifecycle.dispose();
    _scroll.dispose();
    _input.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Follows the conversation down when a message arrives (yours, or
  /// theirs while you are near the end).
  void _followNewMessages(int count) {
    if (_loadingOlder) {
      _seenMessages = count;
      return;
    }
    if (_seenMessages == count) return;
    final first = _seenMessages < 0;
    _seenMessages = count;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      final nearEnd = position.maxScrollExtent - position.pixels < 240;
      if (!first && !nearEnd) return;
      if (first && !widget.focusComposer) return;
      unawaited(
        _scroll.animateTo(
          position.maxScrollExtent,
          duration: context.motion.base,
          curve: context.motion.curve,
        ),
      );
    });
  }

  Future<void> _send() async {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    unawaited(AtchaHaptics.light());
    _seenMessages = -2; // always follow your own message down
    final replyTo = _replyTo;
    setState(() => _replyTo = null);
    await _controller.send(text, replyTo: replyTo);
  }

  Future<void> _loadOlder() async {
    if (_loadingOlder || !_scroll.hasClients) return;
    final offset = _scroll.offset;
    final extent = _scroll.position.maxScrollExtent;
    setState(() => _loadingOlder = true);
    try {
      await _controller.loadOlder();
      if (!mounted) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_scroll.hasClients) return;
        final position = _scroll.position;
        _scroll.jumpTo(
          (offset + position.maxScrollExtent - extent).clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          ),
        );
        setState(() => _loadingOlder = false);
      });
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _loadingOlder = false);
      Toast.show(
        context,
        mapError(e).message(context.l10n),
        kind: ToastKind.error,
      );
    }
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

  void _answer(DiscussionDetail detail) {
    final s = detail.summary;
    if (s.kind == ActivityKind.guide) {
      context.push(Routes.guideSession(s.id));
    } else if (s.single && detail.items.isNotEmpty) {
      context.push(Routes.answer(detail.items.first.item.id));
    } else {
      context.push(Routes.session(s.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(discussionProvider(widget.activityId));
    final detail = async.value;

    if (detail == null) {
      Widget body;
      if (async.hasError && !async.isLoading) {
        final failure = mapError(async.error!);
        body = failure == const BackendFailure(BackendCode.notFound)
            ? EmptyState(
                title: l10n.discussNotFoundTitle,
                motif: AtchaStateKind.missing,
                message: l10n.discussNotFoundBody,
              )
            : ErrorState(
                message: failure.message(l10n),
                onRetry: () =>
                    ref.invalidate(discussionProvider(widget.activityId)),
              );
      } else {
        body = const _DiscussionSkeleton();
      }
      return AtchaPage(children: [body]);
    }

    _followNewMessages(detail.messages.length);
    final session = ref.watch(sessionProvider).value;
    final myName = (session?.me.firstName.isNotEmpty ?? false)
        ? session!.me.firstName
        : l10n.you;
    final partnerName = (session?.partner?.firstName.isNotEmpty ?? false)
        ? session!.partner!.firstName
        : l10n.partnerFallbackName;
    final partnerId = session?.partner?.id;
    final summary = detail.summary;
    if (widget.recap) {
      return _Recap(
        activityId: widget.activityId,
        detail: detail,
        myName: myName,
        partnerName: partnerName,
        loadingOlder: _loadingOlder,
        hasOlder:
            summary.messageCount > detail.messages.length &&
            _controller.hasOlder,
        onLoadOlder: _loadOlder,
        scroll: _scroll,
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopBar(
              summary: summary,
              activityId: widget.activityId,
              memory: widget.activityId.startsWith('memory:'),
            ),
            Expanded(
              child: AtchaRefresh(
                onRefresh: _controller.refresh,
                child: ListView(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AtchaSpace.gutter,
                    AtchaSpace.sm,
                    AtchaSpace.gutter,
                    AtchaSpace.xl,
                  ),
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: AtchaSpace.readable,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (!widget.activityId.startsWith('memory:'))
                              DiscussionResult(
                                detail: detail,
                                myName: myName,
                                partnerName: partnerName,
                              ),
                            const SizedBox(height: AtchaSpace.lg),
                            if (detail.canDiscuss)
                              EmojiReactionBar(
                                reactions: [
                                  for (final r in summary.reactions)
                                    AtchaEmojiReaction(
                                      emoji: r.emoji,
                                      count: r.count,
                                      mine: r.mine,
                                      partner:
                                          partnerId != null &&
                                          r.userIds.contains(partnerId),
                                    ),
                                ],
                                partnerName: partnerName,
                                onToggle: (emoji, on) =>
                                    unawaited(_toggle(emoji, on)),
                              ),
                            const SizedBox(height: AtchaSpace.x2l),
                            if (detail.canDiscuss) ...[
                              if (summary.messageCount >
                                      detail.messages.length &&
                                  _controller.hasOlder)
                                AtchaButton.tertiary(
                                  label: l10n.discussOlderMessages,
                                  onPressed: _loadingOlder ? null : _loadOlder,
                                ),
                              if (widget.activityId.startsWith('memory:'))
                                Text(
                                  summary.title?.resolve(
                                        Localizations.localeOf(context)
                                            .languageCode,
                                      ) ??
                                      '',
                                  style: context.type.title3.copyWith(
                                    color: context.colors.textPrimary,
                                  ),
                                ),
                              MessageThread(
                                onReply: _reply,
                                myUserId: ref
                                    .watch(sessionProvider)
                                    .value
                                    ?.userId,
                                messages: detail.messages,
                                myName: myName,
                                partnerName: partnerName,
                                myImage: ref.watch(myAvatarImageProvider),
                                partnerImage: ref.watch(
                                  partnerAvatarImageProvider,
                                ),
                                onRetry: (clientId) =>
                                    unawaited(_controller.retry(clientId)),
                              ),
                            ] else
                              _AnswerFirst(onAnswer: () => _answer(detail)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (detail.canDiscuss)
              MessageComposer(
                controller: _input,
                focusNode: _focus,
                replyingTo: _replyTo == null
                    ? null
                    : l10n.discussReplyingTo(
                        _replyTo!.mine ? myName : partnerName,
                      ),
                replySnippet: _replyTo?.body,
                onCancelReply: () => setState(() => _replyTo = null),
                hint: l10n.messageComposerHint,
                onSend: () => unawaited(_send()),
              ),
          ],
        ),
      ),
    );
  }
}

/// Geçmiş's record of one thing you did: the art, the day, both answers,
/// the reactions and what you wrote to each other then, quietly framed.
/// Nothing here can be changed or added to.
class _Recap extends ConsumerWidget {
  const _Recap({
    required this.activityId,
    required this.detail,
    required this.myName,
    required this.partnerName,
    required this.loadingOlder,
    required this.hasOlder,
    required this.onLoadOlder,
    required this.scroll,
  });

  final String activityId;
  final DiscussionDetail detail;
  final String myName;
  final String partnerName;
  final bool loadingOlder;
  final bool hasOlder;
  final VoidCallback onLoadOlder;
  final ScrollController scroll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final type = context.type;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final summary = detail.summary;
    final day = summary.day;
    final reactions = [
      for (final r in summary.reactions)
        if (r.count > 0) r,
    ];
    return Scaffold(
      key: const ValueKey('discussion-recap'),
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _TopBar(summary: summary, activityId: activityId),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.gutter,
                  AtchaSpace.sm,
                  AtchaSpace.gutter,
                  AtchaSpace.x3l,
                ),
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: AtchaSpace.readable,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (day != null) ...[
                            Text(
                              DateFormat.yMMMMEEEEd(locale).format(day),
                              key: const ValueKey('recap-date'),
                              style: type.footnote.copyWith(
                                color: colors.textTertiary,
                              ),
                            ),
                            const SizedBox(height: AtchaSpace.md),
                          ],
                          DiscussionResult(
                            detail: detail,
                            myName: myName,
                            partnerName: partnerName,
                            recap: true,
                          ),
                          if (reactions.isNotEmpty) ...[
                            const SizedBox(height: AtchaSpace.md),
                            Wrap(
                              spacing: AtchaSpace.sm,
                              children: [
                                for (final r in reactions)
                                  Text(
                                    r.count > 1
                                        ? '${r.emoji} ${r.count}'
                                        : r.emoji,
                                    style: type.title3,
                                  ),
                              ],
                            ),
                          ],
                          if (detail.messages.isNotEmpty) ...[
                            const SizedBox(height: AtchaSpace.x2l),
                            GlassSurface(
                              key: const ValueKey('recap-messages'),
                              padding: const EdgeInsets.fromLTRB(
                                AtchaSpace.md,
                                AtchaSpace.lg,
                                AtchaSpace.md,
                                AtchaSpace.md,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        AtchaIcons.quote,
                                        size: 18,
                                        color: colors.rose,
                                      ),
                                      const SizedBox(width: AtchaSpace.sm),
                                      Expanded(
                                        child: Text(
                                          context.l10n.threadWhatSaidEachOther,
                                          style: type.subhead.copyWith(
                                            color: colors.textSecondary,
                                            fontStyle: FontStyle.italic,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (hasOlder)
                                    AtchaButton.tertiary(
                                      label: context.l10n.discussOlderMessages,
                                      onPressed: loadingOlder
                                          ? null
                                          : onLoadOlder,
                                    ),
                                  const SizedBox(height: AtchaSpace.sm),
                                  MessageThread(
                                    messages: detail.messages,
                                    myName: myName,
                                    partnerName: partnerName,
                                    myImage: ref.watch(myAvatarImageProvider),
                                    partnerImage: ref.watch(
                                      partnerAvatarImageProvider,
                                    ),
                                    onRetry: (_) {},
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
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

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.summary,
    required this.activityId,
    this.memory = false,
  });

  final DiscussionSummary summary;
  final bool memory;
  final String activityId;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toLanguageTag();
    final day = summary.day;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.md,
        AtchaSpace.xs,
        AtchaSpace.md,
        0,
      ),
      child: Row(
        children: [
          const AtchaBackButton(),
          IconButton(
            tooltip: context.l10n.reportTitle,
            icon: const Icon(AtchaIcons.privacy),
            onPressed: () => context.push(
              Routes.report(
                kind: memory ? 'memory' : 'activity',
                target: memory ? activityId.substring(7) : activityId,
              ),
            ),
          ),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Eyebrow.parts([
              memory
                  ? context.l10n.memoryConversation
                  : discussionCategoryLabel(context, summary),
              if (day != null) DateFormat.MMMMd(locale).format(day),
            ]),
          ),
          const SizedBox(width: AtchaSpace.minTarget),
        ],
      ),
    );
  }
}

class _AnswerFirst extends StatelessWidget {
  const _AnswerFirst({required this.onAnswer});

  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.discussAnswerFirst,
          textAlign: TextAlign.center,
          style: context.type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        AtchaButton.primary(
          label: l10n.discussAnswerAction,
          onPressed: onAnswer,
        ),
      ],
    );
  }
}

class _DiscussionSkeleton extends StatelessWidget {
  const _DiscussionSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(width: 140, height: 12),
          const SizedBox(height: AtchaSpace.lg),
          const SkeletonBox(height: 22),
          const SizedBox(height: AtchaSpace.sm),
          const SkeletonBox(width: 220, height: 22),
          const SizedBox(height: AtchaSpace.xl),
          for (var i = 0; i < 2; i++) ...[
            const SkeletonBox(height: 72, radius: AtchaRadius.lgAll),
            const SizedBox(height: AtchaSpace.md),
          ],
        ],
      ),
    );
  }
}

/// The words of an answer for [item] (text, option label, scale, person).
String discussionAnswerText(
  BuildContext context,
  ActivityItem item,
  AnswerValue value, {
  required bool mine,
  required String myName,
  required String partnerName,
}) => answerText(
  context,
  item,
  value,
  answererName: mine ? myName : partnerName,
  otherName: mine ? partnerName : myName,
);
