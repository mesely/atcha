import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../domain/discussion.dart';
import '../../domain/emoji_only.dart';

/// The two bubble tones of a conversation: your partner's on cream paper with
/// ink, yours a deeper rose with cream words (Konuş's own hue), so the two
/// sides part at a glance. Text on each holds AA contrast in both looks.
@immutable
class KonusBubbleTones {
  const KonusBubbleTones._({
    required this.mine,
    required this.onMine,
    required this.theirs,
    required this.onTheirs,
  });

  factory KonusBubbleTones.of(AtColors at) => KonusBubbleTones._(
    mine: at.sun ? at.hue(AtHue.rose).deep : const Color(0xFFA23E66),
    onMine: at.sun ? at.paper : at.ivory,
    theirs: at.paper,
    onTheirs: at.ink,
  );

  final Color mine;
  final Color onMine;
  final Color theirs;
  final Color onTheirs;
}

/// The two of you talking, as the board draws it: cream bubbles for your
/// partner on the left, deep rose ones for you on the right, a quiet day-and-time
/// line when the day changes or a long while has passed, and the reactions
/// as small round chips under a bubble. A message still on its way says so;
/// a failed one offers a retry.
class MessageThread extends StatelessWidget {
  const MessageThread({
    super.key,
    required this.messages,
    required this.myName,
    required this.partnerName,
    required this.onRetry,
    this.myImage,
    this.partnerImage,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onReact,
    this.myUserId,
    this.unreadBoundary,
    this.boundaryKey,
    this.unreadLabel,
  });

  final List<DiscussionMessage> messages;
  final String myName;
  final String partnerName;

  /// Kept for callers; the board's thread carries the two faces in its top
  /// bar, not beside each bubble.
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;
  final ValueChanged<String> onRetry;

  /// Swipe a delivered message to the right (or pick "Reply" in its menu,
  /// or the screen reader's action) to answer it. Null: no replies here.
  final ValueChanged<DiscussionMessage>? onReply;

  /// Your own delivered messages: change the text, or delete it for both
  /// of you (the screen confirms). Null: not offered here.
  final ValueChanged<DiscussionMessage>? onEdit;
  final ValueChanged<DiscussionMessage>? onDelete;

  /// Put one of the quick emoji on a message (or take it back). Null: no
  /// reactions here.
  final void Function(DiscussionMessage message, String emoji)? onReact;

  /// The index of the first message you had not read when you opened the
  /// thread; a line is drawn above it ([unreadLabel]), keyed [boundaryKey].
  final int? unreadBoundary;
  final GlobalKey? boundaryKey;
  final String? unreadLabel;

  /// Names a quoted message's author ([myName] or [partnerName]).
  final String? myUserId;

  /// Messages closer than this (same sender) form one run.
  static const runGap = Duration(minutes: 5);

  /// A day-and-time line is drawn when this much time passed (or the day
  /// changed).
  static const stampGap = Duration(minutes: 30);

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    if (messages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Text(
          l10n.discussThreadEmpty,
          textAlign: TextAlign.center,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
      );
    }

    final locale = Localizations.localeOf(context).toLanguageTag();
    final now = DateTime.now();
    String dayLabel(DateTime d) {
      final local = d.toLocal();
      final today = DateTime(now.year, now.month, now.day);
      final that = DateTime(local.year, local.month, local.day);
      final diff = today.difference(that).inDays;
      if (diff == 0) return l10n.discussToday;
      if (diff == 1) return l10n.discussYesterday;
      return DateFormat.MMMMd(locale).format(local);
    }

    final children = <Widget>[];
    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      final prev = i > 0 ? messages[i - 1] : null;
      final next = i + 1 < messages.length ? messages[i + 1] : null;
      final local = m.createdAt.toLocal();
      final newDay =
          prev == null ||
          DateUtils.dateOnly(prev.createdAt.toLocal()) !=
              DateUtils.dateOnly(local);
      final stamp = newDay || m.createdAt.difference(prev.createdAt) > stampGap;
      if (stamp) {
        children.add(
          _StampLine(
            label:
                '${dayLabel(m.createdAt)} ${DateFormat.Hm(locale).format(local)}',
            first: i == 0,
          ),
        );
      }
      if (unreadBoundary == i && unreadLabel != null) {
        children.add(
          _StampLine(key: boundaryKey, label: unreadLabel!, accent: true),
        );
      }
      final startsRun =
          stamp ||
          prev.mine != m.mine ||
          m.createdAt.difference(prev.createdAt) > runGap;
      final endsRun =
          next == null ||
          next.mine != m.mine ||
          next.createdAt.difference(m.createdAt) > runGap ||
          DateUtils.dateOnly(next.createdAt.toLocal()) !=
              DateUtils.dateOnly(local);
      final quote = m.replyTo;
      children.add(
        _Bubble(
          key: ValueKey(m.clientId),
          message: m,
          name: m.mine ? myName : partnerName,
          startsRun: startsRun,
          endsRun: endsRun,
          afterStamp: stamp || (unreadBoundary == i && unreadLabel != null),
          time: DateFormat.Hm(locale).format(local),
          onRetry: () => onRetry(m.clientId),
          quoteName: quote == null
              ? null
              : (quote.userId == myUserId ? myName : partnerName),
          reactions: m.reactions,
          myUserId: myUserId,
          onReact: onReact == null || m.status != MessageStatus.sent
              ? null
              : (emoji) => onReact!(m, emoji),
          onReply: onReply == null || m.status != MessageStatus.sent
              ? null
              : () => onReply!(m),
          onEdit:
              onEdit == null ||
                  !m.mine ||
                  m.status != MessageStatus.sent ||
                  m.body.isEmpty
              ? null
              : () => onEdit!(m),
          onDelete:
              onDelete == null || !m.mine || m.status != MessageStatus.sent
              ? null
              : () => onDelete!(m),
        ),
      );
    }
    return Semantics(
      container: true,
      label: l10n.discussThreadLabel,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// "Bugün 20:41": the quiet line between two stretches of talk. The
/// "new messages" line ([accent]) is the section's rose with a rule each
/// side.
class _StampLine extends StatelessWidget {
  const _StampLine({
    super.key,
    required this.label,
    this.first = false,
    this.accent = false,
  });

  final String label;
  final bool first;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final rose = at.hue(AtHue.rose);
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: AtType.cap.copyWith(
        color: accent ? rose.deep : at.ivory2,
        fontWeight: accent ? FontWeight.w600 : null,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? 0 : 20, bottom: 8),
      child: accent
          ? Row(
              children: [
                Expanded(
                  child: ColoredBox(
                    color: rose.ink.withValues(alpha: 0.5),
                    child: const SizedBox(height: 1),
                  ),
                ),
                const SizedBox(width: 12),
                text,
                const SizedBox(width: 12),
                Expanded(
                  child: ColoredBox(
                    color: rose.ink.withValues(alpha: 0.5),
                    child: const SizedBox(height: 1),
                  ),
                ),
              ],
            )
          : text,
    );
  }
}

/// One message. Swipe it right to answer it (a reply arrow fades in, a
/// light tick at the point where letting go replies); press and hold for
/// Copy, and Reply on your partner's or Edit and Delete on your own.
/// The drag lives in this row's state only: dragging never rebuilds the
/// thread, and the spring back is an implicit animation (no controller per
/// message).
class _Bubble extends StatefulWidget {
  const _Bubble({
    super.key,
    required this.message,
    required this.name,
    required this.startsRun,
    required this.endsRun,
    required this.afterStamp,
    required this.time,
    required this.onRetry,
    this.quoteName,
    this.onReply,
    this.onEdit,
    this.onDelete,
    this.onReact,
    this.reactions = const [],
    this.myUserId,
  });

  final DiscussionMessage message;
  final void Function(String emoji)? onReact;
  final List<ReactionSummary> reactions;
  final String? myUserId;
  final String name;
  final bool startsRun;
  final bool endsRun;
  final bool afterStamp;
  final String time;
  final VoidCallback onRetry;
  final String? quoteName;
  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// How far right a message must be pulled to reply, and how far it goes.
  static const swipeToReply = 56.0;
  static const swipeMax = 80.0;

  /// The board's bubble: 78 % of the column at the most.
  static const widthFactor = 0.78;

  @override
  State<_Bubble> createState() => _BubbleState();
}

class _BubbleState extends State<_Bubble> {
  double _dx = 0;
  bool _dragging = false;

  /// Your message that has just left the composer slides up into its place,
  /// once (it is a moment old when it is first drawn: on its way, or just
  /// delivered). A message that was already there, or your partner's, simply
  /// is.
  late final bool _slidesIn =
      widget.message.mine &&
      DateTime.now().difference(widget.message.createdAt) <
          const Duration(seconds: 3);

  bool get _armed => _dx >= _Bubble.swipeToReply;

  void _drag(DragUpdateDetails d) {
    final wasArmed = _armed;
    setState(() {
      _dragging = true;
      _dx = (_dx + d.delta.dx).clamp(0.0, _Bubble.swipeMax);
    });
    if (_armed && !wasArmed) unawaited(AtchaHaptics.light());
  }

  void _release([Object? _]) {
    final reply = _armed;
    setState(() {
      _dragging = false;
      _dx = 0;
    });
    if (reply) widget.onReply?.call();
  }

  /// The double-tap like: a heart on the message, once.
  void _like() {
    const heart = '❤️';
    if (widget.reactions.any((r) => r.mine && r.emoji == heart)) return;
    unawaited(AtchaHaptics.selection());
    widget.onReact?.call(heart);
  }

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: widget.message.body));
    if (mounted) Toast.show(context, context.l10n.discussCopied);
  }

  Future<void> _actions() async {
    final l10n = context.l10n;
    final m = widget.message;
    unawaited(AtchaHaptics.light());
    final picked = await showAtchaBottomSheet<VoidCallback>(
      context,
      title: l10n.discussMessageActions,
      builder: (sheet) {
        Widget row(
          String title,
          String icon,
          VoidCallback action, {
          AtHue hue = AtHue.rose,
        }) => AtRow(
          title: title,
          icon: icon,
          hue: hue,
          trailing: const SizedBox(width: 4),
          onPressed: () => Navigator.of(sheet).pop(action),
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.onReact case final react?)
              _ReactionStrip(
                mineEmoji: {
                  for (final r in widget.reactions)
                    if (r.mine) r.emoji,
                },
                onPicked: (emoji) {
                  Navigator.of(sheet).pop(() => react(emoji));
                },
                // "+": every emoji, spicy ones first among them.
                onMore: () => Navigator.of(sheet).pop(() async {
                  final emoji = await showEmojiPicker(
                    context,
                    selected: {
                      for (final r in widget.reactions)
                        if (r.mine) r.emoji,
                    },
                  );
                  if (emoji != null) react(emoji);
                }),
              ),
            if (widget.onReply case final reply? when !m.mine)
              row(l10n.discussReply, AtIcons.forward, reply),
            if (m.body.isNotEmpty)
              row(
                l10n.discussCopy,
                AtIcons.copy,
                () => unawaited(_copy()),
                hue: AtHue.kraft,
              ),
            if (widget.onEdit case final edit?)
              row(l10n.discussEdit, AtIcons.edit, edit, hue: AtHue.lav),
            if (widget.onDelete case final delete?)
              row(l10n.discussDelete, AtIcons.trash, delete, hue: AtHue.nar),
          ],
        );
      },
    );
    picked?.call();
  }

  bool get _hasActions =>
      widget.onReact != null ||
      widget.message.body.isNotEmpty ||
      widget.onReply != null ||
      widget.onEdit != null ||
      widget.onDelete != null;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final tones = KonusBubbleTones.of(at);
    final mine = widget.message.mine;
    final failed = widget.message.status == MessageStatus.failed;
    final sending = widget.message.status == MessageStatus.sending;
    final ink = mine ? tones.onMine : tones.onTheirs;
    final textStyle = AtType.body.copyWith(fontSize: 15, height: 21 / 15);

    // One to three emoji and nothing else: large, without a bubble.
    final emojiCount = widget.message.replyTo == null
        ? emojiOnlyCount(widget.message.body)
        : null;

    Widget bubble(double maxWidth) => emojiCount != null
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Opacity(
              opacity: sending ? 0.7 : 1,
              child: Text(
                widget.message.body.trim(),
                key: const ValueKey('big-emoji'),
                style: TextStyle(
                  fontSize: emojiOnlySize(emojiCount),
                  height: 1.15,
                ),
                textScaler: TextScaler.noScaling,
              ),
            ),
          )
        : Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: mine ? tones.mine : tones.theirs,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(mine || !widget.endsRun ? 20 : 6),
                bottomRight: Radius.circular(mine && widget.endsRun ? 6 : 20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.message.replyTo case final quote?)
                  _Quote(
                    name: widget.quoteName ?? '',
                    ink: ink,
                    text: quote.body.isEmpty && quote.hasPhoto
                        ? l10n.discussQuotedPhoto
                        : quote.body,
                  ),
                Text(
                  widget.message.body,
                  style: textStyle.copyWith(
                    color: ink.withValues(alpha: sending ? 0.7 : 1),
                  ),
                ),
              ],
            ),
          );

    final String? meta = sending
        ? l10n.discussSending
        : widget.message.editedAt != null
        ? l10n.discussEdited
        : null;

    final reply = widget.onReply;
    return Padding(
      padding: EdgeInsets.only(
        top: widget.afterStamp ? 0 : (widget.startsRun ? 10 : 4),
      ),
      child: Semantics(
        label: '${widget.name}, ${widget.time}',
        customSemanticsActions: {
          CustomSemanticsAction(label: l10n.discussReply): ?reply,
          if (widget.message.body.isNotEmpty)
            CustomSemanticsAction(label: l10n.discussCopy): () =>
                unawaited(_copy()),
          CustomSemanticsAction(label: l10n.discussEdit): ?widget.onEdit,
          CustomSemanticsAction(label: l10n.discussDelete): ?widget.onDelete,
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onLongPress: _hasActions ? () => unawaited(_actions()) : null,
          // Double tap: a heart, like everywhere else (never takes it back).
          onDoubleTap: widget.onReact == null ? null : _like,
          // Only rightwards, only with replies: a vertical scroll is never
          // taken.
          onHorizontalDragUpdate: reply == null ? null : _drag,
          onHorizontalDragEnd: reply == null ? null : _release,
          onHorizontalDragCancel: reply == null ? null : _release,
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              if (_dx > 0)
                Opacity(
                  opacity: (_dx / _Bubble.swipeToReply).clamp(0.0, 1.0),
                  child: AtIcon(
                    AtIcons.forward,
                    size: 20,
                    color: _armed ? at.hue(AtHue.rose).ink : at.ivory3,
                  ),
                ),
              AnimatedContainer(
                duration: _dragging ? Duration.zero : context.motion.fast,
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(_dx, 0, 0),
                child: _SlideUp(
                  active: _slidesIn,
                  child: LayoutBuilder(
                    builder: (context, c) => Column(
                      crossAxisAlignment: mine
                          ? CrossAxisAlignment.end
                          : CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Align(
                          alignment: mine
                              ? Alignment.centerRight
                              : Alignment.centerLeft,
                          child: bubble(c.maxWidth * _Bubble.widthFactor),
                        ),
                        // The reactions hang on the bubble's lower corner,
                        // on its edge (never over its words), so they read
                        // as its own.
                        if (widget.reactions.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Transform.translate(
                              offset: const Offset(0, -6),
                              child: _Reactions(
                                reactions: widget.reactions,
                                myUserId: widget.myUserId,
                                alignEnd: mine,
                                onTap: widget.onReact == null
                                    ? null
                                    : () => unawaited(_actions()),
                              ),
                            ),
                          ),
                        if (failed)
                          _FailedLine(onRetry: widget.onRetry)
                        else if (meta != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              meta,
                              style: AtType.cap.copyWith(color: at.ivory3),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Gönderilemedi · Tekrar dene": the one tap that sends it again.
class _FailedLine extends StatelessWidget {
  const _FailedLine({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(AtHue.nar);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: AtchaPressable(
        onPressed: onRetry,
        semanticLabel: context.l10n.discussRetry,
        excludeChildSemantics: true,
        borderRadius: BorderRadius.circular(16),
        minSize: const Size(0, 48),
        builder: (context, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AtIcon(AtIcons.info, size: 16, color: tone.deep),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                context.l10n.discussFailedRetry,
                style: AtType.cap.copyWith(color: tone.deep),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A message leaving the composer: it rises the last stretch into its place
/// and settles (small, functional). Nothing animates when [active] is false
/// or motion is reduced; once it has landed it is inert.
class _SlideUp extends StatelessWidget {
  const _SlideUp({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    if (!active || motion.reduced) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: motion.durationSmall,
      curve: motion.curveFunctional,
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: 0.35 + 0.65 * t,
        child: Transform.translate(
          offset: Offset(0, (1 - t) * 20),
          child: child,
        ),
      ),
    );
  }
}

/// The quick emoji, one tap each, at the top of a message's menu. The ones
/// you have already put there are lit; tapping one takes it back.
class _ReactionStrip extends StatelessWidget {
  const _ReactionStrip({
    required this.mineEmoji,
    required this.onPicked,
    required this.onMore,
  });

  final Set<String> mineEmoji;
  final ValueChanged<String> onPicked;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final rose = at.hue(AtHue.rose);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final emoji in atchaQuickEmoji.take(6))
            AtchaPressable(
              key: ValueKey('reaction-$emoji'),
              onPressed: () {
                unawaited(HapticFeedback.selectionClick());
                onPicked(emoji);
              },
              semanticLabel: emoji,
              selected: mineEmoji.contains(emoji),
              excludeChildSemantics: true,
              borderRadius: BorderRadius.circular(24),
              builder: (context, state) => Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: mineEmoji.contains(emoji)
                      ? rose.ink.withValues(alpha: 0.28)
                      : at.ivory.withValues(alpha: 0.07),
                  border: Border.all(
                    color: mineEmoji.contains(emoji)
                        ? rose.ink
                        : at.ivory.withValues(alpha: 0.12),
                    width: 1.2,
                  ),
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 24, height: 1),
                ),
              ),
            ),
          AtchaPressable(
            key: const ValueKey('reaction-more'),
            onPressed: () {
              unawaited(HapticFeedback.selectionClick());
              onMore();
            },
            semanticLabel: context.l10n.reactionMore,
            excludeChildSemantics: true,
            borderRadius: BorderRadius.circular(24),
            builder: (context, state) => Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: at.ivory.withValues(alpha: 0.2),
                  width: 1.2,
                ),
              ),
              child: AtIcon(AtIcons.plus, size: 20, color: at.ivory2),
            ),
          ),
        ],
      ),
    );
  }
}

/// The quoted message inside a reply: a thin rule, who wrote it, two lines.
/// No box inside the bubble.
class _Quote extends StatelessWidget {
  const _Quote({required this.name, required this.text, required this.ink});
  final String name;
  final String text;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.discussQuoteSemantics(name, text),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 2, color: ink.withValues(alpha: 0.5)),
              const SizedBox(width: 8),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        style: AtType.cap.copyWith(
                          color: ink.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.small.copyWith(
                        color: ink.withValues(alpha: 0.8),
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

/// What is on a message, as small as it can be and still be felt: one
/// emoji is one larger round chip, two or three overlap a little, more fold
/// into counts. They sit under the bubble and never widen it.
class _Reactions extends StatelessWidget {
  const _Reactions({
    required this.reactions,
    required this.myUserId,
    required this.onTap,
    required this.alignEnd,
  });

  final List<ReactionSummary> reactions;
  final String? myUserId;
  final VoidCallback? onTap;
  final bool alignEnd;

  /// The height of one reaction: one is larger than two or three grouped.
  static double sizeFor(int entries) => entries <= 1 ? 36 : 28;

  /// Each emoji once per person who put it there: (emoji, mine).
  static List<(String, bool)> expand(
    List<ReactionSummary> reactions,
    String? me,
  ) => [
    for (final r in reactions)
      if (r.userIds.isEmpty)
        for (var i = 0; i < r.count; i++) (r.emoji, r.mine && i == 0)
      else
        for (final u in r.userIds) (r.emoji, u == me),
  ];

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final entries = expand(reactions, myUserId);
    if (entries.isEmpty) return const SizedBox.shrink();
    final few = entries.length <= 3;
    final Widget face;
    if (few) {
      // One reaction is one larger chip; two or three sit grouped, each a
      // little smaller, overlapping.
      final h = sizeFor(entries.length);
      final overlap = entries.length == 1 ? 0.0 : -4.0;
      final w = h * 34 / 28;
      face = SizedBox(
        width: w + (entries.length - 1) * (w - overlap),
        height: h,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < entries.length; i++)
              Positioned(
                left: i * (w - overlap),
                child: _Chip(
                  emoji: entries[i].$1,
                  mine: entries[i].$2,
                  width: w,
                  height: h,
                ),
              ),
          ],
        ),
      );
    } else {
      final counts = <String, int>{};
      for (final e in entries) {
        counts[e.$1] = (counts[e.$1] ?? 0) + 1;
      }
      face = Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          for (final e in counts.entries)
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: ShapeDecoration(
                color: at.ivory.withValues(alpha: 0.08),
                shape: StadiumBorder(
                  side: BorderSide(
                    color: at.ivory.withValues(alpha: 0.2),
                    width: 1.2,
                  ),
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                e.value > 1 ? '${e.key} ${e.value}' : e.key,
                style: AtType.cap.copyWith(color: at.ivory),
              ),
            ),
        ],
      );
    }
    // Keyed by what is on it, so a new reaction pops once and a quiet
    // rebuild does not.
    return Align(
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      child: KeyedSubtree(
        key: ValueKey(entries.map((e) => e.$1).join()),
        child: Semantics(
          label: entries.map((e) => e.$1).join(' '),
          button: onTap != null,
          onTap: onTap,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: face.atchaPop(),
          ),
        ),
      ),
    );
  }
}

/// One reaction as the board's round chip: a faint felt, a thin line; the
/// heart and the smile are the board's own icons, every other emoji is
/// itself. Yours has a rose line.
class _Chip extends StatelessWidget {
  const _Chip({
    required this.emoji,
    required this.mine,
    required this.width,
    required this.height,
  });

  final String emoji;
  final bool mine;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final icon = switch (emoji) {
      '❤️' || '♥️' || '❤' => (AtIcons.heart, at.hue(AtHue.nar).ink),
      '🙂' || '😊' || '☺️' => (AtIcons.smile, at.hue(AtHue.saffron).ink),
      _ => null,
    };
    final glyph = height * 0.5;
    return Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      // The canvas colour under the veil parts a grouped chip from the one
      // it overlaps.
      decoration: ShapeDecoration(
        color: Color.alphaBlend(at.ivory.withValues(alpha: 0.08), at.wine1),
        shape: StadiumBorder(
          side: BorderSide(
            color: mine
                ? at.hue(AtHue.rose).ink
                : at.ivory.withValues(alpha: 0.2),
            width: mine ? 1.5 : 1.2,
          ),
        ),
      ),
      child: icon != null
          ? AtIcon(icon.$1, size: glyph * 1.1, color: icon.$2)
          : Text(emoji, style: TextStyle(fontSize: glyph, height: 1)),
    );
  }
}

/// The message field pinned above the keyboard: a felt, rounded input and a
/// round send button that lights once there is something to send.
class MessageComposer extends StatefulWidget {
  const MessageComposer({
    super.key,
    required this.controller,
    required this.onSend,
    required this.hint,
    this.focusNode,
    this.embedded = false,
    this.replyingTo,
    this.replySnippet,
    this.onCancelReply,
    this.editing = false,
    this.onTextChanged,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final String hint;
  final FocusNode? focusNode;
  final bool embedded;

  /// Set while answering a message: "Replying to Hilal" and its first line,
  /// with a way back out.
  final String? replyingTo;
  final String? replySnippet;
  final VoidCallback? onCancelReply;

  /// The bar above is an edit, not a reply (its close button says so).
  final bool editing;

  /// Called as the text changes (the conversation tells your partner you are
  /// typing).
  final VoidCallback? onTextChanged;

  /// What the server accepts.
  static const maxLength = 1000;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    setState(() {});
    widget.onTextChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final ready = widget.controller.text.trim().isNotEmpty;
    final rose = at.hue(AtHue.rose);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final field = AtFelt(
      radius: 26,
      padding: const EdgeInsets.only(left: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: TextField(
                controller: widget.controller,
                focusNode: widget.focusNode,
                minLines: 1,
                maxLines: 5,
                maxLength: MessageComposer.maxLength,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                style: AtType.body.copyWith(
                  fontSize: 15,
                  height: 20 / 15,
                  color: at.ivory,
                ),
                cursorColor: rose.ink,
                // Collapsed and borderless in every state: the felt around
                // it is the field, not the theme's outline.
                decoration:
                    InputDecoration.collapsed(
                      hintText: widget.hint,
                      hintStyle: AtType.body.copyWith(
                        fontSize: 15,
                        height: 20 / 15,
                        color: at.ivory2,
                      ),
                    ).copyWith(
                      counterText: '',
                      filled: false,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      disabledBorder: InputBorder.none,
                      errorBorder: InputBorder.none,
                      focusedErrorBorder: InputBorder.none,
                    ),
              ),
            ),
          ),
          AtchaPressable(
              key: const ValueKey('message-send'),
              onPressed: ready ? widget.onSend : null,
              semanticLabel: l10n.discussSend,
              excludeChildSemantics: true,
              borderRadius: BorderRadius.circular(26),
              scaleOnPress: false,
              // The round button is 40 inside a 52 square: the felt's own
              // height is the target.
              builder: (context, state) => SizedBox(
                width: 52,
                height: 52,
                child: Center(
                  // Two clear states: a quiet outlined circle while there is
                  // nothing to send, the full rose once there is.
                  child: AnimatedContainer(
                    duration: context.motion.fast,
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ready ? rose.ink : Colors.transparent,
                      border: ready
                          ? null
                          : Border.all(
                              color: at.ivory.withValues(alpha: .3),
                              width: 1.4,
                            ),
                    ),
                    alignment: Alignment.center,
                    child: AtIcon(
                      AtIcons.send,
                      size: 20,
                      color: ready ? at.ink : at.ivory2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.replyingTo case final replying?)
          _ReplyBar(
            title: replying,
            snippet: widget.replySnippet ?? '',
            onCancel: widget.onCancelReply,
            cancelLabel: widget.editing
                ? l10n.discussCancelEdit
                : l10n.discussCancelReply,
          ),
        field,
      ],
    );
    if (widget.embedded) return content;
    return Padding(
      // The board's composer floats 30 above the bottom edge.
      padding: EdgeInsets.fromLTRB(
        24,
        8,
        24,
        (bottom - 4).clamp(14.0, 40.0).toDouble(),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
          child: content,
        ),
      ),
    );
  }
}

class _ReplyBar extends StatelessWidget {
  const _ReplyBar({
    required this.title,
    required this.snippet,
    required this.cancelLabel,
    this.onCancel,
  });
  final String title;
  final String snippet;
  final String cancelLabel;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final rose = at.hue(AtHue.rose);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: rose.ink,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AtType.cap.copyWith(
                    color: at.ivory2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  snippet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.small.copyWith(color: at.ivory3),
                ),
              ],
            ),
          ),
          AtchaPressable(
            onPressed: onCancel,
            semanticLabel: cancelLabel,
            excludeChildSemantics: true,
            borderRadius: BorderRadius.circular(24),
            builder: (context, state) => SizedBox(
              width: 48,
              height: 48,
              child: Center(
                child: AtIcon(AtIcons.close, size: 20, color: at.ivory2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
