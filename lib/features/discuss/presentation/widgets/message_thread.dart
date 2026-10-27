import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../domain/discussion.dart';
import '../../domain/emoji_only.dart';

/// The two of you talking: chronological bubbles (yours on the right in
/// ivory, your partner's on the left in blush with their circle), a time
/// under each run, a day line when the day changes. A message still on its
/// way says so; a failed one offers a retry.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    if (messages.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AtchaSpace.lg),
        child: Column(
          children: [
            // "Say the first thing": a secret, whispered.
            const LoveFigure(AtchaLove.whisper, height: 150),
            const SizedBox(height: AtchaSpace.sm),
            Text(
              l10n.discussThreadEmpty,
              textAlign: TextAlign.center,
              style: type.subhead.copyWith(color: colors.textSecondary),
            ),
          ],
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
      if (newDay) {
        children.add(_DayLine(label: dayLabel(m.createdAt)));
      }
      if (unreadBoundary == i && unreadLabel != null) {
        children.add(
          _DayLine(key: boundaryKey, label: unreadLabel!, accent: true),
        );
      }
      final startsRun =
          newDay ||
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
          image: m.mine ? myImage : partnerImage,
          showName: startsRun && !m.mine,
          showTime: endsRun,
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
    // Once your partner has written, say quietly how to answer one message.
    if (onReply != null && messages.any((m) => !m.mine)) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.md),
          child: Text(
            l10n.discussReplyHint,
            textAlign: TextAlign.center,
            style: type.caption.copyWith(color: colors.textTertiary),
          ),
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

class _DayLine extends StatelessWidget {
  const _DayLine({super.key, required this.label, this.accent = false});

  final String label;

  /// The "new messages" line: rose, with a rule each side.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: context.type.caption.copyWith(
        color: accent ? colors.rose : colors.textTertiary,
        fontWeight: accent ? FontWeight.w600 : null,
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
      child: accent
          ? Row(
              children: [
                Expanded(
                  child: ColoredBox(
                    color: colors.rose.withValues(alpha: 0.5),
                    child: const SizedBox(height: 1),
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                text,
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: ColoredBox(
                    color: colors.rose.withValues(alpha: 0.5),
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
    required this.showName,
    required this.showTime,
    required this.time,
    required this.onRetry,
    this.image,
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
  final ImageProvider? image;
  final bool showName;
  final bool showTime;
  final String time;
  final VoidCallback onRetry;
  final String? quoteName;
  final VoidCallback? onReply;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  /// How far right a message must be pulled to reply, and how far it goes.
  static const swipeToReply = 56.0;
  static const swipeMax = 80.0;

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
          IconData icon,
          VoidCallback action, {
          bool destructive = false,
        }) => AtchaListTile(
          title: title,
          leading: icon,
          destructive: destructive,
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
              row(l10n.discussReply, AtchaIcons.reply, reply),
            if (m.body.isNotEmpty)
              row(l10n.discussCopy, AtchaIcons.copy, () => unawaited(_copy())),
            if (widget.onEdit case final edit?)
              row(l10n.discussEdit, AtchaIcons.edit, edit),
            if (widget.onDelete case final delete?)
              row(
                l10n.discussDelete,
                AtchaIcons.delete,
                delete,
                destructive: true,
              ),
          ],
        );
      },
    );
    picked?.call();
  }

  double get _reactionReserve {
    if (widget.reactions.isEmpty) return 0;
    final n = _Reactions.expand(widget.reactions, widget.myUserId).length;
    return _Reactions.sizeFor(n) - _Reactions.lap;
  }

  bool get _hasActions =>
      widget.onReact != null ||
      widget.message.body.isNotEmpty ||
      widget.onReply != null ||
      widget.onEdit != null ||
      widget.onDelete != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final mine = widget.message.mine;
    final failed = widget.message.status == MessageStatus.failed;
    final sending = widget.message.status == MessageStatus.sending;
    const avatarSize = 28.0;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.74;
    final ink = mine ? colors.onBubbleMine : colors.onBubblePartner;

    // One to three emoji and nothing else: large, without a bubble.
    final emojiCount = widget.message.replyTo == null
        ? emojiOnlyCount(widget.message.body)
        : null;
    final bubble = emojiCount != null
        ? Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.xs,
              vertical: AtchaSpace.xxs,
            ),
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
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.md,
              vertical: AtchaSpace.sm + 1,
            ),
            decoration: BoxDecoration(
              color: mine ? colors.bubbleMine : colors.bubblePartner,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(mine || !widget.showTime ? 18 : 6),
                bottomRight: Radius.circular(mine && widget.showTime ? 6 : 18),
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
                  style: type.body.copyWith(
                    color: ink.withValues(alpha: sending ? 0.7 : 1),
                  ),
                ),
              ],
            ),
          );

    final meta = Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xs),
      child: failed
          ? AtchaPressable(
              onPressed: widget.onRetry,
              semanticLabel: l10n.discussRetry,
              excludeChildSemantics: true,
              borderRadius: AtchaRadius.pillAll,
              minSize: const Size(0, AtchaSpace.minTarget - 12),
              builder: (context, _) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AtchaIcons.failed,
                    size: AtchaIcons.sizeSmall,
                    color: colors.error,
                  ),
                  const SizedBox(width: AtchaSpace.xs),
                  Flexible(
                    child: Text(
                      l10n.discussFailedRetry,
                      style: type.caption.copyWith(color: colors.error),
                    ),
                  ),
                ],
              ),
            )
          : Text(
              sending
                  ? l10n.discussSending
                  : widget.message.editedAt == null
                  ? widget.time
                  : '${widget.time} · ${l10n.discussEdited}',
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
    );

    final reply = widget.onReply;
    final content = Row(
      mainAxisAlignment: mine ? MainAxisAlignment.end : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (!mine) ...[
          SizedBox(
            width: avatarSize,
            child: widget.showTime
                ? AtchaAvatar(
                    name: widget.name,
                    role: AvatarRole.partner,
                    image: widget.image,
                    size: avatarSize,
                  )
                : null,
          ),
          const SizedBox(width: AtchaSpace.sm),
        ],
        Flexible(
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.showName)
                Padding(
                  padding: const EdgeInsets.only(
                    left: AtchaSpace.xs,
                    bottom: AtchaSpace.xs,
                  ),
                  child: Text(
                    widget.name,
                    style: type.caption.copyWith(
                      color: colors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  // The reactions hang on the bubble's lower edge, touching
                  // only its padding (never its words); the room they need
                  // below is reserved, so nothing jumps when one arrives.
                  Padding(
                    padding: EdgeInsets.only(bottom: _reactionReserve),
                    child: bubble,
                  ),
                  if (widget.reactions.isNotEmpty)
                    PositionedDirectional(
                      bottom: 0,
                      start: mine ? null : AtchaSpace.md,
                      end: mine ? AtchaSpace.md : null,
                      child: _Reactions(
                        reactions: widget.reactions,
                        myUserId: widget.myUserId,
                        onTap: widget.onReact == null
                            ? null
                            : () => unawaited(_actions()),
                      ),
                    ),
                ],
              ),
              if (widget.showTime || failed || sending) meta,
            ],
          ),
        ),
        // Your own face closes your run on the right, as your partner's
        // opens theirs on the left.
        if (mine) ...[
          const SizedBox(width: AtchaSpace.sm),
          SizedBox(
            width: avatarSize,
            child: widget.showTime
                ? AtchaAvatar(
                    name: widget.name,
                    image: widget.image,
                    size: avatarSize,
                  )
                : null,
          ),
        ],
      ],
    );
    return Padding(
      padding: EdgeInsets.only(
        top: widget.showName ? AtchaSpace.md : AtchaSpace.xs,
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
                  child: Icon(
                    AtchaIcons.reply,
                    size: AtchaIcons.scaled(context, 20),
                    color: _armed ? colors.rose : colors.textTertiary,
                  ),
                ),
              AnimatedContainer(
                duration: _dragging ? Duration.zero : context.motion.fast,
                curve: Curves.easeOutCubic,
                transform: Matrix4.translationValues(_dx, 0, 0),
                child: _SlideUp(active: _slidesIn, child: content),
              ),
            ],
          ),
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
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.md),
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
              borderRadius: AtchaRadius.pillAll,
              builder: (context, state) => Container(
                width: AtchaSpace.minTarget,
                height: AtchaSpace.minTarget,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: mineEmoji.contains(emoji)
                      ? colors.rose.withValues(alpha: 0.28)
                      : context.veil(0.06),
                  border: mineEmoji.contains(emoji)
                      ? Border.all(color: colors.rose)
                      : null,
                ),
                child: Text(
                  emoji,
                  style: const TextStyle(fontSize: 26, height: 1),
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
            borderRadius: AtchaRadius.pillAll,
            builder: (context, state) => Container(
              width: AtchaSpace.minTarget,
              height: AtchaSpace.minTarget,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.veil(0.18)),
              ),
              child: Icon(
                AtchaIcons.add,
                size: 20,
                color: colors.textSecondary,
              ),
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
    final type = context.type;
    return Semantics(
      label: context.l10n.discussQuoteSemantics(name, text),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 2, color: ink.withValues(alpha: 0.5)),
              const SizedBox(width: AtchaSpace.sm),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (name.isNotEmpty)
                      Text(
                        name,
                        style: type.caption.copyWith(
                          color: ink.withValues(alpha: 0.8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.footnote.copyWith(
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

/// What is on a message, as small as it can be and still be felt: one emoji
/// is one big emoji, two or three overlap a little, more fold into counts.
class _Reactions extends StatelessWidget {
  const _Reactions({
    required this.reactions,
    required this.myUserId,
    required this.onTap,
  });

  final List<ReactionSummary> reactions;
  final String? myUserId;
  final VoidCallback? onTap;

  /// How far a reaction overlaps the bubble above it: the bubble's own
  /// padding, never its text.
  static const double lap = 8;

  /// The diameter of one reaction: one is larger than two or three grouped.
  static double sizeFor(int entries) => entries <= 1 ? 34 : 28;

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
    final colors = context.colors;
    final entries = expand(reactions, myUserId);
    if (entries.isEmpty) return const SizedBox.shrink();
    final few = entries.length <= 3;
    final Widget face;
    if (few) {
      // One reaction is one larger emoji; two or three sit grouped, each
      // a little smaller, overlapping. They hang on the bubble's lower edge
      // and never widen it.
      final size = sizeFor(entries.length);
      final overlap = entries.length == 1 ? 0.0 : 10.0;
      face = SizedBox(
        width: size + (entries.length - 1) * (size - overlap),
        height: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < entries.length; i++)
              Positioned(
                left: i * (size - overlap),
                child: _Pip(
                  emoji: entries[i].$1,
                  mine: entries[i].$2,
                  size: size,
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
        spacing: AtchaSpace.xs,
        children: [
          for (final e in counts.entries)
            Container(
              height: 28,
              padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
              decoration: BoxDecoration(
                color: colors.backgroundPrimary,
                borderRadius: AtchaRadius.pillAll,
                border: Border.all(color: colors.glassBorder),
              ),
              alignment: Alignment.center,
              child: Text(
                e.value > 1 ? '${e.key} ${e.value}' : e.key,
                style: context.type.footnote.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
        ],
      );
    }
    // Keyed by what is on it, so a new reaction pops once and a quiet
    // rebuild does not.
    return KeyedSubtree(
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
    );
  }
}

/// One emoji in a round chip that sits on the bubble's lower edge.
class _Pip extends StatelessWidget {
  const _Pip({required this.emoji, required this.mine, required this.size});

  final String emoji;
  final bool mine;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        // The canvas colour around it parts it from the bubble; yours has a
        // rose ring.
        color: colors.backgroundPrimary,
        border: Border.all(
          color: mine ? colors.rose : colors.glassBorder,
          width: mine ? 1.5 : 1,
        ),
      ),
      child: Text(emoji, style: TextStyle(fontSize: size * 0.58, height: 1)),
    );
  }
}

/// The message field pinned above the keyboard, with a send button that
/// lights once there is something to send.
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
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final ready = widget.controller.text.trim().isNotEmpty;
    final content = Padding(
      padding: widget.embedded
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(
              AtchaSpace.gutter,
              AtchaSpace.sm,
              AtchaSpace.md,
              AtchaSpace.sm,
            ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AtchaSpace.readable),
          child: Column(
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
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 56),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AtchaSpace.md,
                        vertical: AtchaSpace.sm + 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.isLight
                            ? colors.surfacePrimary
                            : colors.todayQuiz,
                        borderRadius: const BorderRadius.all(
                          Radius.circular(24),
                        ),
                      ),
                      child: TextField(
                        controller: widget.controller,
                        focusNode: widget.focusNode,
                        minLines: 1,
                        maxLines: 5,
                        maxLength: MessageComposer.maxLength,
                        textCapitalization: TextCapitalization.sentences,
                        keyboardType: TextInputType.multiline,
                        style: type.body.copyWith(color: colors.textPrimary),
                        cursorColor: colors.rose,
                        // Collapsed and borderless in every state: the pill
                        // around it is the field, not the theme's outline.
                        decoration:
                            InputDecoration.collapsed(
                              hintText: widget.hint,
                              hintStyle: type.body.copyWith(
                                color: colors.textTertiary,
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
                  const SizedBox(width: AtchaSpace.sm),
                  AnimatedOpacity(
                    duration: context.motion.fast,
                    opacity: ready ? 1 : 0.45,
                    child: AtchaIconButton(
                      icon: AtchaIcons.send,
                      size: 56,
                      style: AtchaIconButtonStyle.filled,
                      semanticLabel: l10n.discussSend,
                      onPressed: ready ? widget.onSend : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return widget.embedded ? content : GlassBar(child: content);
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
    final colors = context.colors;
    final type = context.type;
    return Padding(
      padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
      child: Row(
        children: [
          Container(width: 3, height: 36, color: colors.rose),
          const SizedBox(width: AtchaSpace.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: type.caption.copyWith(
                    color: colors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  snippet,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.footnote.copyWith(color: colors.textTertiary),
                ),
              ],
            ),
          ),
          AtchaIconButton(
            icon: AtchaIcons.close,
            semanticLabel: cancelLabel,
            onPressed: onCancel,
          ),
        ],
      ),
    );
  }
}
