import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/hub/bond_blocks.dart';
import '../../question/domain/activity_item.dart';
import '../../question/presentation/answer_text.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/data/presence.dart';
import '../../together/presentation/couple_faces.dart';
import '../domain/discussion.dart';
import 'discussion_labels.dart';
import 'discussion_providers.dart';
import 'thread_actions.dart';
import 'thread_live.dart';
import 'widgets/contextual_conversation.dart' show TypingBubble;
import 'widgets/conversation_header.dart';
import 'widgets/discussion_result.dart';
import 'widgets/message_thread.dart';
import 'widgets/reply_choice.dart';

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

  /// Opens a conversation that has not begun with the keyboard up (the
  /// "Konuşmayı aç" button on a result). A thread with messages in it opens
  /// on its newest message and never raises the keyboard by itself.
  final bool focusComposer;

  @override
  ConsumerState<DiscussionScreen> createState() => _DiscussionScreenState();
}

class _DiscussionScreenState extends ConsumerState<DiscussionScreen>
    with ThreadActions<DiscussionScreen>, ThreadLive<DiscussionScreen> {
  final _scroll = ScrollController();
  final _input = TextEditingController();
  final _focus = FocusNode();
  int _seenMessages = -1;
  bool _loadingOlder = false;

  /// Where the thread opens: at the newest message, or, when some of what
  /// your partner wrote had not been read, at the line above it.
  int? _unreadAtOpen;
  bool _positioned = false;
  final _boundaryKey = GlobalKey();
  final _showJump = ValueNotifier<bool>(false);

  @override
  TextEditingController get threadInput => _input;
  @override
  FocusNode get threadFocus => _focus;
  @override
  DiscussionController get threadController => _controller;
  @override
  String get liveThreadId => widget.activityId;
  @override
  bool get liveEnabled => !widget.recap;
  @override
  Future<void> liveRefresh() => _controller.refresh();

  DiscussionController get _controller =>
      ref.read(discussionProvider(widget.activityId).notifier);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackJump);
  }

  /// "Jump to the latest" appears once you are well above the end.
  void _trackJump() {
    if (!_scroll.hasClients) return;
    final p = _scroll.position;
    // Only well above the end of a long thread: more than a screen away.
    _showJump.value =
        p.maxScrollExtent - p.pixels > math.max(480, p.viewportDimension);
  }

  /// Opens the thread where it should be: never half way up an old
  /// conversation. The extents settle over a few frames (images, fonts), so
  /// the jump is repeated on the next frames (asked for explicitly, so they
  /// really come) until they have, or until you take the scroll yourself.
  void _positionOnOpen({required bool toBoundary}) {
    var tries = 0;
    void settle() {
      if (!mounted || !_scroll.hasClients) return;
      // You started scrolling: the thread is yours now.
      if (_scroll.position.userScrollDirection != ScrollDirection.idle) return;
      final boundary = _boundaryKey.currentContext;
      if (toBoundary && boundary != null) {
        unawaited(Scrollable.ensureVisible(boundary, alignment: 0.12));
      } else {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      }
      if (++tries < 4) {
        WidgetsBinding.instance
          ..addPostFrameCallback((_) => settle())
          ..scheduleFrame();
      }
    }

    WidgetsBinding.instance
      ..addPostFrameCallback((_) => settle())
      ..scheduleFrame();
  }

  @override
  void dispose() {
    _showJump.dispose();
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
    // The first time: opening is positioning (see _positionOnOpen).
    if (first) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final position = _scroll.position;
      final nearEnd = position.maxScrollExtent - position.pixels < 240;
      if (!nearEnd) return;
      unawaited(
        _scroll.animateTo(
          position.maxScrollExtent,
          duration: context.motion.durationStandard,
          curve: context.motion.curveShared,
        ),
      );
    });
  }

  Future<void> _send() async {
    if (_input.text.trim().isEmpty) return;
    // Always follow your own new message down (an edit stays in place).
    if (editing == null) _seenMessages = -2;
    await submitCompose();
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

  /// The first of the [_unreadAtOpen] newest messages of your partner's.
  int? _unreadBoundary(List<DiscussionMessage> messages) {
    final n = _unreadAtOpen ?? 0;
    if (n <= 0) return null;
    var seen = 0;
    for (var i = messages.length - 1; i >= 0; i--) {
      if (!messages[i].mine && ++seen == n) return i;
    }
    return null;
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
    _unreadAtOpen ??= detail.summary.unreadCount;
    if (!_positioned && !widget.recap && detail.canDiscuss) {
      _positioned = true;
      if (detail.messages.isNotEmpty) {
        _positionOnOpen(toBoundary: (_unreadAtOpen ?? 0) > 0);
      } else if (widget.focusComposer) {
        // A conversation not begun yet, opened to begin it: the keyboard is
        // already up. A thread with something in it opens on its newest
        // message and waits for you.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focus.requestFocus();
        });
      }
    }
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

    final thread = Scaffold(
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
              child: Stack(
                children: [
                  AtchaRefresh(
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
                                if (!widget.activityId.startsWith(
                                  'memory:',
                                )) ...[
                                  DiscussionResult(
                                    detail: detail,
                                    myName: myName,
                                    partnerName: partnerName,
                                  ),
                                  if (detail.canDiscuss &&
                                      detail.items.any((i) => i.revealed)) ...[
                                    const SizedBox(height: AtchaSpace.lg),
                                    _TogetherLine(
                                      activityId: widget.activityId,
                                      partnerName: partnerName,
                                    ),
                                  ],
                                  // A round just opened: the next step is one
                                  // tap away, in a kindred topic.
                                  if (summary.gameTypeId != null &&
                                      summary.packId != null &&
                                      summary.revealed) ...[
                                    const SizedBox(height: AtchaSpace.lg),
                                    NextBondCard(after: summary.packId!),
                                  ],
                                ],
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
                                    )
                                  else
                                    // The result's own conversation, with
                                    // the quiet "Sonra konuşalım mı?".
                                    ConversationHeader(
                                      activityId: widget.activityId,
                                    ),
                                  if (summary.messageCount >
                                          detail.messages.length &&
                                      _controller.hasOlder)
                                    AtchaButton.tertiary(
                                      label: l10n.discussOlderMessages,
                                      onPressed: _loadingOlder
                                          ? null
                                          : _loadOlder,
                                    ),
                                  if (detail.messages.isEmpty &&
                                      !widget.activityId.startsWith('memory:'))
                                    _Starters(
                                      onPick: (text) {
                                        _input.text = text;
                                        _input.selection =
                                            TextSelection.collapsed(
                                              offset: text.length,
                                            );
                                        _focus.requestFocus();
                                      },
                                    ),
                                  MessageThread(
                                    onReply: reply,
                                    onEdit: edit,
                                    onDelete: (m) => unawaited(delete(m)),
                                    onReact: (m, e) => unawaited(react(m, e)),
                                    unreadBoundary: _unreadBoundary(
                                      detail.messages,
                                    ),
                                    boundaryKey: _boundaryKey,
                                    unreadLabel: l10n.discussNewMessages,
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
                                  AnimatedSize(
                                    duration: context.motion.durationSmall,
                                    curve: context.motion.curveFunctional,
                                    alignment: Alignment.topLeft,
                                    child: partnerTyping
                                        ? TypingBubble(name: partnerName)
                                        : const SizedBox(
                                            width: double.infinity,
                                          ),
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
                  if (detail.canDiscuss)
                    PositionedDirectional(
                      end: AtchaSpace.lg,
                      bottom: AtchaSpace.md,
                      child: ValueListenableBuilder<bool>(
                        valueListenable: _showJump,
                        builder: (context, show, _) {
                          final motion = context.motion;
                          return IgnorePointer(
                            ignoring: !show,
                            child: ExcludeSemantics(
                              excluding: !show,
                              // Subtle: it fades in, a touch smaller, and
                              // only after you have scrolled well up.
                              child: AnimatedOpacity(
                                opacity: show ? 1 : 0,
                                duration: motion.durationSmall,
                                curve: motion.curveFunctional,
                                child: AnimatedScale(
                                  scale: show || motion.reduced ? 1 : 0.85,
                                  duration: motion.durationSmall,
                                  curve: motion.curveFunctional,
                                  child: AtchaIconButton(
                                    icon: AtchaIcons.chevronDown,
                                    style: AtchaIconButtonStyle.glass,
                                    semanticLabel: l10n.discussJumpLatest,
                                    onPressed: show
                                        ? () => unawaited(
                                            _scroll.animateTo(
                                              _scroll.position.maxScrollExtent,
                                              duration: motion.durationStandard,
                                              curve: motion.curveShared,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
            if (detail.canDiscuss)
              MessageComposer(
                controller: _input,
                focusNode: _focus,
                replyingTo: composeTitle(myName, partnerName),
                replySnippet: composeSnippet,
                editing: editing != null,
                onCancelReply: cancelCompose,
                hint: l10n.messageComposerHint,
                onTextChanged: pingTyping,
                onSend: () => unawaited(_send()),
              ),
          ],
        ),
      ),
    );
    if (widget.activityId.startsWith('memory:')) return thread;
    // The thread is announced to your partner while it is open (presence).
    return PresenceScope(
      surface: PresenceSurface.activity(widget.activityId),
      child: thread,
    );
  }
}

/// "Hilal burada": your partner is in this very conversation right now
/// (or at least in Atcha). Nothing when they are away.
class _TogetherLine extends ConsumerWidget {
  const _TogetherLine({required this.activityId, required this.partnerName});

  final String activityId;
  final String partnerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final presence = ref.watch(partnerPresenceProvider).value;
    if (presence == null || !presence.inApp) return const SizedBox.shrink();
    final here = presence.on(PresenceSurface.activity(activityId));
    return Row(
      children: [
        CoupleFaces(
          size: 22,
          you: FaceState.done,
          partner: here ? FaceState.here : FaceState.done,
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Text(
              here
                  ? context.l10n.presenceOnThis
                  : context.l10n.presenceHere(partnerName),
              style: context.type.footnote.copyWith(
                color: here
                    ? context.colors.rose
                    : context.colors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// An empty thread offers three ways in. A tap only fills the composer;
/// nothing is sent until you send it.
class _Starters extends StatelessWidget {
  const _Starters({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final starters = [
      l10n.konusStarterWhy,
      l10n.konusStarterDidntKnow,
      l10n.konusStarterRemind,
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.konusStartersTitle,
            style: context.type.subhead.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          ReplyChoice.grid([
            for (final t in starters)
              ReplyChoice(label: t, onPressed: () => onPick(t)),
          ]),
        ],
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
            // One line, even at large text: it shrinks rather than wraps
            // into the thread beneath it.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Eyebrow.parts([
                memory
                    ? context.l10n.memoryConversation
                    : discussionCategoryLabel(context, summary),
                if (day != null) DateFormat.MMMMd(locale).format(day),
              ]),
            ),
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
