import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderProxyBox, ScrollDirection;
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
import '../domain/discussion.dart';
import 'discussion_labels.dart';
import 'discussion_providers.dart';
import 'thread_actions.dart';
import 'thread_live.dart';
import 'widgets/contextual_conversation.dart' show TypingBubble;
import 'widgets/conversation_header.dart';
import 'widgets/discussion_result.dart';
import 'widgets/konus_row.dart' show KonusMiniPair;
import 'widgets/message_thread.dart';
import 'widgets/result_reactions.dart';

/// One thing you did together, its result, your reactions and the two of
/// you talking about it. Opens from Konuş, from Today after a reveal and
/// at the end of a round.
///
/// The page is the board's thread: a top bar with the two of you in the
/// middle, cream and rose bubbles, a felt input with a round send button,
/// and, while the conversation is short, the pair sitting on a stool above
/// the input.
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

  /// Whether the thread has scrolled under the bar (its 1 px rule shows).
  final _under = ValueNotifier<bool>(false);

  /// The air above the first paper: its tape stays well clear of the bar's
  /// foot.
  static const double _listTop = 15;

  /// How tall the page's content is: the pair sits above the composer only
  /// while there is room for them.
  final _contentHeight = ValueNotifier<double>(double.infinity);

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
    // The list's own top air may pass under the bar without the rule:
    // it shows once something real goes under.
    _under.value = p.pixels > _listTop - 4;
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
      final p = _scroll.position;
      if (toBoundary && boundary != null) {
        unawaited(Scrollable.ensureVisible(boundary, alignment: 0.12));
      } else if (p.maxScrollExtent > p.viewportDimension * .4 ||
          p.maxScrollExtent <= 32) {
        // A long conversation opens on its newest message; a short one stays
        // at the top: both answers whole, the talk right under them (its end
        // a short scroll away). One that only just runs past the composer
        // opens at its end, so the last message is never cut by it.
        _scroll.jumpTo(p.maxScrollExtent);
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
    _under.dispose();
    _contentHeight.dispose();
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
    final memory = widget.activityId.startsWith('memory:');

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
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ThreadBar(
                summary: null,
                activityId: widget.activityId,
                memory: memory,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                  children: [body],
                ),
              ),
            ],
          ),
        ),
      );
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

    final reactions = ResultReactions(
      reactions: [
        for (final r in summary.reactions)
          AtchaEmojiReaction(
            emoji: r.emoji,
            count: r.count,
            mine: r.mine,
            partner: partnerId != null && r.userIds.contains(partnerId),
          ),
      ],
      partnerName: partnerName,
      onToggle: (emoji, on) => unawaited(_toggle(emoji, on)),
    );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!memory) ...[
          // The question itself stays in the bar above, in sight however
          // far down the conversation the thread opens. The reactions hang
          // on the answers' paper.
          DiscussionResult(
            detail: detail,
            myName: myName,
            partnerName: partnerName,
            showTitle: false,
            reactions: detail.canDiscuss ? reactions : null,
          ),
          if (detail.canDiscuss && detail.items.any((i) => i.revealed))
            _TogetherLine(
              activityId: widget.activityId,
              partnerName: partnerName,
            ),
          // A round just opened: the next step is one tap away, in a kindred
          // topic.
          if (summary.gameTypeId != null &&
              summary.packId != null &&
              summary.revealed) ...[
            const SizedBox(height: 20),
            NextBondCard(after: summary.packId!),
          ],
        ],
        // A memory's conversation shows its reactions once there are some
        // (its name is already in the bar).
        if (detail.canDiscuss && memory && summary.reactions.isNotEmpty) ...[
          const SizedBox(height: 20),
          reactions,
        ],
        // (Under a result the reactions' target already leaves the air the
        // conversation needs: its heading follows straight on.)
        SizedBox(
          height: memory
              ? (summary.reactions.isEmpty ? 0 : 16)
              : (detail.canDiscuss ? 0 : 28),
        ),
        if (detail.canDiscuss) ...[
          if (!memory)
            // The result's own conversation, with the quiet "Sonra
            // konuşalım mı?".
            ConversationHeader(activityId: widget.activityId),
          if (summary.messageCount > detail.messages.length &&
              _controller.hasOlder)
            Align(
              alignment: Alignment.centerLeft,
              child: AtLink(
                l10n.discussOlderMessages,
                onPressed: _loadingOlder ? null : _loadOlder,
              ),
            ),
          if (detail.messages.isEmpty && !memory)
            _Starters(
              onPick: (text) {
                _input.text = text;
                _input.selection = TextSelection.collapsed(offset: text.length);
                _focus.requestFocus();
              },
            ),
          MessageThread(
            onReply: reply,
            onEdit: edit,
            onDelete: (m) => unawaited(delete(m)),
            onReact: (m, e) => unawaited(react(m, e)),
            unreadBoundary: _unreadBoundary(detail.messages),
            boundaryKey: _boundaryKey,
            unreadLabel: l10n.discussNewMessages,
            myUserId: ref.watch(sessionProvider).value?.userId,
            messages: detail.messages,
            myName: myName,
            partnerName: partnerName,
            myImage: ref.watch(myAvatarImageProvider),
            partnerImage: ref.watch(partnerAvatarImageProvider),
            onRetry: (clientId) => unawaited(_controller.retry(clientId)),
          ),
          AnimatedSize(
            duration: context.motion.durationSmall,
            curve: context.motion.curveFunctional,
            alignment: Alignment.topLeft,
            child: partnerTyping
                ? TypingBubble(name: partnerName)
                : const SizedBox(width: double.infinity),
          ),
        ] else
          _AnswerFirst(onAnswer: () => _answer(detail)),
      ],
    );

    final thread = Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ThreadBar(
              summary: summary,
              activityId: widget.activityId,
              memory: memory,
            ),
            Expanded(
              child: Stack(
                children: [
                  AtchaRefresh(
                    onRefresh: _controller.refresh,
                    child: ListView(
                      controller: _scroll,
                      physics: const AlwaysScrollableScrollPhysics(),
                      // The composer under the list keeps its own air above
                      // it; the last message's reactions keep a clear breath
                      // over it.
                      padding: const EdgeInsets.fromLTRB(24, _listTop, 24, 14),
                      children: [
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: AtchaSpace.readable,
                            ),
                            child: _MeasureHeight(
                              onChange: (h) {
                                if (_contentHeight.value != h) {
                                  _contentHeight.value = h;
                                }
                              },
                              child: content,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // What scrolls up passes under a hairline at the bar's
                  // foot (no fade: a half-faded paper read as a shadow).
                  Positioned(
                    left: 24,
                    right: 24,
                    top: 0,
                    child: ValueListenableBuilder<bool>(
                      valueListenable: _under,
                      builder: (context, under, _) => AnimatedOpacity(
                        opacity: under ? 1 : 0,
                        duration: context.motion.durationSmall,
                        child: Container(
                          height: 1,
                          color: context.at.ivory.withValues(alpha: .14),
                        ),
                      ),
                    ),
                  ),
                  if (detail.canDiscuss)
                    _PairOnStool(contentHeight: _contentHeight),
                  if (detail.canDiscuss)
                    PositionedDirectional(
                      end: 24,
                      bottom: 12,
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
                                  child: AtIconButton(
                                    AtIcons.chevD,
                                    key: const ValueKey('thread-jump'),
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
    if (memory) return thread;
    // The thread is announced to your partner while it is open (presence).
    return PresenceScope(
      surface: PresenceSurface.activity(widget.activityId),
      child: thread,
    );
  }
}

/// Reports the height of its child after layout.
class _MeasureHeight extends SingleChildRenderObjectWidget {
  const _MeasureHeight({required this.onChange, required super.child});

  final ValueChanged<double> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureHeight(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderMeasureHeight renderObject,
  ) => renderObject.onChange = onChange;
}

class _RenderMeasureHeight extends RenderProxyBox {
  _RenderMeasureHeight(this.onChange);

  ValueChanged<double> onChange;
  double? _last;

  @override
  void performLayout() {
    super.performLayout();
    final h = size.height;
    if (h == _last) return;
    _last = h;
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(h));
  }
}

/// The pair, sitting on a stool above the input: a small reward while the
/// conversation is short. It leaves (fades and gives its place) as soon as
/// the messages, or the keyboard, would reach it.
class _PairOnStool extends StatelessWidget {
  const _PairOnStool({required this.contentHeight});

  final ValueNotifier<double> contentHeight;

  static const _height = 118.0;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return Positioned.fill(
      child: IgnorePointer(
        child: LayoutBuilder(
          builder: (context, c) => ValueListenableBuilder<double>(
            valueListenable: contentHeight,
            builder: (context, content, _) {
              // The figure needs its height, its 36 above the input and a
              // breath above the last message.
              final room = c.maxHeight - content - 36;
              final show = room >= _height + 24;
              return Align(
                alignment: AlignmentDirectional.bottomEnd,
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: 30,
                    bottom: 36,
                  ),
                  child: ExcludeSemantics(
                    child: AnimatedOpacity(
                      opacity: show ? 1 : 0,
                      duration: motion.durationSmall,
                      curve: motion.curveFunctional,
                      child: Image.asset(
                        AtchaLove.lap.asset,
                        height: _height,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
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
    final at = context.at;
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = ref.watch(partnerAvatarImageProvider);
    // Its gap comes with it: nothing is left behind while they are away.
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Row(
        children: [
          KonusMiniPair(
            size: 22,
            me: mine ?? const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
            partner:
                theirs ??
                const AssetImage('assets/atcha/cast/avatar_selo.webp'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(
                here
                    ? context.l10n.presenceOnThis
                    : context.l10n.presenceHere(partnerName),
                style: AtType.cap.copyWith(
                  color: here ? at.hue(AtHue.rose).deep : at.ivory2,
                ),
              ),
            ),
          ),
        ],
      ),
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
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        children: [
          for (final t in starters)
            AtChip(t, hue: AtHue.rose, onPressed: () => onPick(t)),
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
    final at = context.at;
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
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ThreadBar(summary: summary, activityId: activityId),
            Expanded(
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 48),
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
                              style: AtType.cap.copyWith(color: at.ivory3),
                            ),
                            const SizedBox(height: 14),
                          ],
                          DiscussionResult(
                            detail: detail,
                            myName: myName,
                            partnerName: partnerName,
                            recap: true,
                          ),
                          if (reactions.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 12,
                              children: [
                                for (final r in reactions)
                                  Text(
                                    r.count > 1
                                        ? '${r.emoji} ${r.count}'
                                        : r.emoji,
                                    style: AtType.lead.copyWith(
                                      color: at.ivory,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          if (detail.messages.isNotEmpty) ...[
                            const SizedBox(height: 32),
                            Column(
                              key: const ValueKey('recap-messages'),
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    AtIcon(
                                      AtIcons.quote,
                                      size: 18,
                                      color: at.hue(AtHue.rose).ink,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        context.l10n.threadWhatSaidEachOther,
                                        style: AtType.section.copyWith(
                                          color: at.ivory,
                                          fontSize: 20,
                                          height: 26 / 20,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                if (hasOlder)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: AtLink(
                                      context.l10n.discussOlderMessages,
                                      onPressed: loadingOlder
                                          ? null
                                          : onLoadOlder,
                                    ),
                                  ),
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

/// The board's top bar of a thread: back and more at the edges, the two of
/// you in the middle and, under them, what the conversation is about.
class _ThreadBar extends ConsumerWidget {
  const _ThreadBar({
    required this.summary,
    required this.activityId,
    this.memory = false,
  });

  final DiscussionSummary? summary;
  final bool memory;
  final String activityId;

  Future<void> _more(BuildContext context) async {
    final l10n = context.l10n;
    final report = await showAtchaBottomSheet<bool>(
      context,
      builder: (sheet) => AtRow(
        title: l10n.reportTitle,
        icon: AtIcons.flag,
        hue: AtHue.nar,
        divider: false,
        trailing: const SizedBox(width: 4),
        onPressed: () => Navigator.of(sheet).pop(true),
      ),
    );
    if (report == true && context.mounted) {
      unawaited(
        context.push(
          Routes.report(
            kind: memory ? 'memory' : 'activity',
            target: memory ? activityId.substring(7) : activityId,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final s = summary;
    final day = s?.day;
    final parts = [
      if (memory)
        (s?.title?.resolve(Localizations.localeOf(context).languageCode) ??
            l10n.memoryConversation)
      else if (s != null)
        discussionCategoryLabel(context, s),
      if (!memory && day != null) DateFormat.MMMMd(locale).format(day),
    ].join(' · ');
    final mine = ref.watch(myAvatarImageProvider);
    final theirs = ref.watch(partnerAvatarImageProvider);
    final at = context.at;
    final question = memory || s == null
        ? null
        : discussionTitle(context, s).title;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SizedBox(
            height: 44,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  child: AtIconButton(
                    AtIcons.back,
                    key: const ValueKey('thread-back'),
                    semanticLabel: l10n.commonBack,
                    onPressed: () =>
                        unawaited(Navigator.of(context).maybePop()),
                  ),
                ),
                Positioned(
                  right: 0,
                  top: 0,
                  child: AtIconButton(
                    AtIcons.more,
                    key: const ValueKey('thread-more'),
                    semanticLabel: l10n.konusThreadMore,
                    onPressed: () => unawaited(_more(context)),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: 2,
                  child: Center(
                    child: KonusMiniPair(
                      size: 36,
                      me:
                          mine ??
                          const AssetImage(
                            'assets/atcha/cast/avatar_hilo.webp',
                          ),
                      partner:
                          theirs ??
                          const AssetImage(
                            'assets/atcha/cast/avatar_selo.webp',
                          ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          // One line even at large text: it eases back (to 1.3x at most)
          // and shrinks rather than wrapping into the thread beneath it.
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Semantics(header: true, child: AtEyebrow(parts)),
            ),
          ),
          // What the two of you answered, under its kind and day: the
          // question stays in sight above the answers and the talk.
          if (question != null && question.isNotEmpty) ...[
            const SizedBox(height: 4),
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Text(
                question,
                key: const ValueKey('thread-question'),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AtType.lead.copyWith(
                  fontSize: 18,
                  height: 23 / 18,
                  color: at.ivory,
                ),
              ),
            ),
            const SizedBox(height: 4),
          ],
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.discussAnswerFirst,
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: context.at.ivory2),
        ),
        const SizedBox(height: 20),
        AtButton(
          label: l10n.discussAnswerAction,
          kind: AtButtonKind.canvas,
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
