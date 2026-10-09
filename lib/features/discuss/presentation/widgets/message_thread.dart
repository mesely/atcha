import 'package:flutter/material.dart';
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
  });

  final List<DiscussionMessage> messages;
  final String myName;
  final String partnerName;
  final ImageProvider? myImage;
  final ImageProvider? partnerImage;
  final ValueChanged<String> onRetry;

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

class _Bubble extends StatelessWidget {
  const _Bubble({
    super.key,
    required this.message,
    required this.name,
    required this.showName,
    required this.showTime,
    required this.time,
    required this.onRetry,
    this.image,
  });

  final DiscussionMessage message;
  final String name;
  final ImageProvider? image;
  final bool showName;
  final bool showTime;
  final String time;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final mine = message.mine;
    final failed = message.status == MessageStatus.failed;
    final sending = message.status == MessageStatus.sending;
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
          bottomLeft: Radius.circular(mine || !showTime ? 18 : 6),
          bottomRight: Radius.circular(mine && showTime ? 6 : 18),
        ),
      ),
      child: Text(
        message.body,
        style: type.body.copyWith(
          color: colors.onPaper.withValues(alpha: sending ? 0.7 : 1),
        ),
      ),
    );

    final meta = Padding(
      padding: const EdgeInsets.only(top: AtchaSpace.xs),
      child: failed
          ? AtchaPressable(
              onPressed: onRetry,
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
              sending ? l10n.discussSending : time,
              style: type.caption.copyWith(color: colors.textTertiary),
            ),
    );

    return Padding(
      padding: EdgeInsets.only(top: showName ? AtchaSpace.md : AtchaSpace.xs),
      child: Semantics(
        label: '$name, $time',
        child: Row(
          mainAxisAlignment: mine
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine) ...[
              SizedBox(
                width: avatarSize,
                child: showTime
                    ? AtchaAvatar(
                        name: name,
                        role: AvatarRole.partner,
                        image: image,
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
                  if (showName)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: AtchaSpace.xs,
                        bottom: AtchaSpace.xs,
                      ),
                      child: Text(
                        name,
                        style: type.caption.copyWith(
                          color: colors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  bubble,
                  if (showTime || failed || sending) meta,
                ],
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
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final String hint;
  final FocusNode? focusNode;
  final bool embedded;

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
          child: Row(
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
                    borderRadius: const BorderRadius.all(Radius.circular(24)),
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
        ),
      ),
    );
    return widget.embedded ? content : GlassBar(child: content);
  }
}
