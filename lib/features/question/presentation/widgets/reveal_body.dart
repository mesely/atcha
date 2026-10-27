import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/design.dart';
import '../../../discuss/domain/discussion.dart';
import '../../../discuss/presentation/discussion_providers.dart';
import '../../../discuss/presentation/widgets/conversation_scope.dart';
import '../../../together/presentation/notes.dart';
import '../../../together/presentation/talk_later_chip.dart';
import '../../domain/activity_item.dart';
import 'answer_frame.dart';
import 'flag_pick.dart';
import 'hearts_rank.dart';
import 'rank_compare.dart';
import 'reveal_ceremony.dart';
import 'reveal_reactions.dart';
import 'why_this_question.dart';

/// After the reveal (the board's `reveal`): the question, the two answers on
/// taped, tilted papers (unveiled by the ceremony the first time), the round
/// reactions, a few starters and the message field: the conversation is part
/// of the result, so you can write the moment you have read them. Its thread
/// follows the starters; the field sits right under them while it is empty
/// and rides at the bottom of the page once there are messages.
class RevealedBody extends ConsumerStatefulWidget {
  const RevealedBody({
    super.key,
    required this.itemId,
    required this.activityId,
    required this.prompt,
    required this.myName,
    required this.partnerName,
    required this.partnerId,
    required this.yourText,
    required this.partnerText,
    required this.short,
    required this.same,
    required this.animate,
    required this.onRevealed,
    required this.onToggleReaction,
    this.yourHearts,
    this.partnerHearts,
    this.yourFlag,
    this.partnerFlag,
    this.yourNote,
    this.partnerNote,
    this.rank,
  });

  /// A ranking question once both orders are open.
  final ({ActivityItem item, List<String> mine, List<String> theirs})? rank;

  final String itemId;
  final String activityId;
  final String prompt;
  final String myName;
  final String partnerName;
  final String? partnerId;
  final String yourText;
  final String partnerText;
  final int? yourHearts;
  final int? partnerHearts;

  /// A Red/Green answer: the flag raised (`'red'` / `'green'`), drawn instead
  /// of its words.
  final String? yourFlag;
  final String? partnerFlag;

  /// The notes on the two answers (1.0.9), once both are open.
  final String? yourNote;
  final String? partnerNote;

  /// Picks (options, scale, people) rather than written answers.
  final bool short;
  final bool? same;
  final bool animate;
  final VoidCallback onRevealed;
  final void Function(String emoji, bool on) onToggleReaction;

  @override
  ConsumerState<RevealedBody> createState() => _RevealedBodyState();
}

class _RevealedBodyState extends ConsumerState<RevealedBody> {
  /// The message field keeps its state (text, focus) when it moves between
  /// the page and its bottom edge.
  final _composerKey = GlobalKey();
  final _focusScope = FocusScopeNode(debugLabel: 'reveal-composer');

  @override
  void dispose() {
    _focusScope.dispose();
    super.dispose();
  }

  /// The speech bubble: bring the field into view and put the cursor in it.
  void _talk() {
    final target = _composerKey.currentContext;
    if (target != null) {
      unawaited(
        Scrollable.ensureVisible(
          target,
          alignment: .6,
          duration: context.motion.durationStandard,
          curve: context.motion.curveShared,
        ),
      );
    }
    _focusScope.nextFocus();
  }

  Future<void> _pickOther(Set<String> mine) async {
    final picked = await showEmojiPicker(context, selected: mine);
    if (picked == null) return;
    widget.onToggleReaction(picked, !mine.contains(picked));
  }

  Widget _note(BuildContext context, String? note, String owner, bool partner) {
    final n = note;
    if (n == null || n.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label: '$owner: ${context.l10n.noteSemantics(n)}',
      excludeSemantics: true,
      child: ExcludeSemantics(
        child: AnswerNoteLine(note: n, partner: partner, onGlass: false),
      ),
    );
  }

  Widget _voice(
    BuildContext context, {
    required bool partner,
    required String name,
    required String text,
    required int? hearts,
    required String? flag,
    required String? note,
    required List<String>? order,
    required List<String>? other,
  }) {
    final item = widget.rank?.item;
    return VoiceCard(
      name: name,
      label: name,
      role: partner ? AvatarRole.partner : AvatarRole.you,
      text: text,
      short: widget.short,
      note: note == null || note.isEmpty
          ? null
          : _note(context, note, name, partner),
      visual: item != null && order != null && other != null
          ? RankColumn(
              item: item,
              order: order,
              other: other,
              name: name,
              role: partner ? AvatarRole.partner : AvatarRole.you,
              showHeader: false,
            )
          : hearts != null
          ? HeartsAnswer(value: hearts, size: 30)
          : flag == null
          ? null
          : FlagPick(flag: flag, label: text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final discussion = ref.watch(discussionProvider(widget.activityId)).value;
    final reactions =
        discussion?.summary.reactions ?? const <ReactionSummary>[];
    final hasThread = discussion?.messages.isNotEmpty ?? false;
    return ConversationScope(
      activityId: widget.activityId,
      builder: (context, parts) {
        final composer = parts.composer == null
            ? null
            : KeyedSubtree(
                key: _composerKey,
                child: FocusScope(node: _focusScope, child: parts.composer!),
              );
        return _page(
          context,
          reactions: reactions,
          thread: parts.thread,
          composer: composer,
          pinned: hasThread,
        );
      },
    );
  }

  Widget _page(
    BuildContext context, {
    required List<ReactionSummary> reactions,
    required Widget thread,
    required Widget? composer,
    required bool pinned,
  }) {
    final rank = widget.rank;
    final mineEmoji = {
      for (final r in reactions)
        if (r.mine) r.emoji,
    };
    // Double tap an answer: a heart, once (it never takes it back). Only the
    // answers listen, so no control is ever kept waiting for a second tap.
    final hearted = reactions.any((r) => r.mine && r.emoji == '❤️');
    Widget liked(Widget child) => _LikeOnDoubleTap(
      liked: hearted,
      onLike: () => widget.onToggleReaction('❤️', true),
      child: child,
    );

    final after = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.same != null) ...[
          const SizedBox(height: 18),
          AgreeLine(same: widget.same!),
        ],
        const SizedBox(height: 20),
        RevealReactions(
          reactions: [
            for (final r in reactions)
              AtchaEmojiReaction(
                emoji: r.emoji,
                count: r.count,
                mine: r.mine,
                partner:
                    widget.partnerId != null &&
                    r.userIds.contains(widget.partnerId),
              ),
          ],
          partnerName: widget.partnerName,
          onToggle: widget.onToggleReaction,
          onTalk: _talk,
          onPickOther: () => unawaited(_pickOther(mineEmoji)),
        ),
        const SizedBox(height: 18),
        RevealBridge(itemId: widget.itemId, activityId: widget.activityId),
        if (pinned) ...[const SizedBox(height: 24), thread],
        if (!pinned && composer != null) ...[
          const SizedBox(height: 14),
          composer,
          const SizedBox(height: 6),
          Center(child: TalkLaterChip(activityId: widget.activityId)),
        ],
      ],
    );

    return AnswerPage(
      top: 16,
      bottom: pinned ? composer : null,
      children: [
        QuestionText(widget.prompt, size: 22, line: 28),
        const SizedBox(height: 22),
        RevealCeremony(
          animate: widget.animate,
          onRevealed: widget.onRevealed,
          motifLabel: context.l10n.revealCompleted,
          yours: liked(
            _voice(
              context,
              partner: false,
              name: widget.myName,
              text: widget.yourText,
              hearts: widget.yourHearts,
              flag: widget.yourFlag,
              note: widget.yourNote,
              order: rank?.mine,
              other: rank?.theirs,
            ),
          ),
          theirs: liked(
            _voice(
              context,
              partner: true,
              name: widget.partnerName,
              text: widget.partnerText,
              hearts: widget.partnerHearts,
              flag: widget.partnerFlag,
              note: widget.partnerNote,
              order: rank?.theirs,
              other: rank?.mine,
            ),
          ),
          after: after,
        ),
      ],
    );
  }
}

/// An answer that takes a double tap as a like.
class _LikeOnDoubleTap extends StatelessWidget {
  const _LikeOnDoubleTap({
    required this.liked,
    required this.onLike,
    required this.child,
  });

  final bool liked;
  final VoidCallback onLike;
  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onDoubleTap: () {
      if (liked) return;
      unawaited(AtchaHaptics.light());
      onLike();
    },
    child: child,
  );
}
