import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';
import '../../domain/discussion.dart';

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
    this.myUserId,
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
            Icon(
              AtchaIcons.talk,
              size: AtchaIcons.sizeLarge,
              color: colors.textTertiary,
            ),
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
  const _DayLine({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: context.type.caption.copyWith(
          color: context.colors.textTertiary,
        ),
      ),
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
  });

  final DiscussionMessage message;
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

  bool get _hasActions =>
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

    final bubble = Container(
      constraints: BoxConstraints(maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.md,
        vertical: AtchaSpace.sm + 1,
      ),
      decoration: BoxDecoration(
        color: mine
            ? colors.paperHighlight
            : colors.isLight
            ? colors.todayGame
            : colors.blush,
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
              text: quote.body.isEmpty && quote.hasPhoto
                  ? l10n.discussQuotedPhoto
                  : quote.body,
            ),
          Text(
            widget.message.body,
            style: type.body.copyWith(
              color: colors.onPaper.withValues(alpha: sending ? 0.7 : 1),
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
              bubble,
              if (widget.showTime || failed || sending) meta,
            ],
          ),
        ),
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
                child: content,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The quoted message inside a reply: a rose rule, who wrote it, two lines.
class _Quote extends StatelessWidget {
  const _Quote({required this.name, required this.text});
  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Semantics(
      label: context.l10n.discussQuoteSemantics(name, text),
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: AtchaSpace.xs + 2),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.sm,
          AtchaSpace.xs,
          AtchaSpace.sm,
          AtchaSpace.xs,
        ),
        decoration: BoxDecoration(
          color: colors.onPaper.withValues(alpha: 0.06),
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          border: Border(left: BorderSide(color: colors.roseDeep, width: 3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (name.isNotEmpty)
              Text(
                name,
                style: type.caption.copyWith(
                  color: colors.onPaper.withValues(alpha: 0.75),
                  fontWeight: FontWeight.w600,
                ),
              ),
            Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: type.footnote.copyWith(
                color: colors.onPaper.withValues(alpha: 0.75),
              ),
            ),
          ],
        ),
      ),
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

  void _changed() => setState(() {});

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
