import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../capsule/capsule_nudge.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_labels.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../discuss/presentation/discussion_screen.dart'
    show discussionAnswerText;
import '../../discuss/presentation/widgets/conversation_scope.dart';
import '../../discuss/presentation/widgets/discussion_result.dart'
    show resultInsight;
import '../../notifications/presentation/widgets/activity_nudge.dart';
import '../../question/domain/activity_item.dart';
import '../../question/presentation/widgets/strengthen_link.dart';
import '../../session/presentation/avatar_providers.dart';
import '../../session/presentation/session_controller.dart';
import '../../together/presentation/notes.dart';
import '../domain/tr_numbers.dart';
import 'hub/atolye_looks.dart';
import 'hub/bond_blocks.dart';
import 'hub/paper_bits.dart';
import 'play_format.dart' show personalizePrompt;
import 'widgets/rounds/hearts_rounds.dart';
import 'widgets/rounds/ladder_rounds.dart';

/// A round's result (the board's `sonuc`): the two of you standing, the
/// sentence that says where you met ("Beş sorunun dördünde aynı yerdeydiniz":
/// a place, never a score), the answers on a taped paper, question by
/// question with both faces and a tick or a wave. Under it the conversation
/// about it: its message field is on the page (not behind a button), so you
/// can write the moment you have read it. "Sonra" leaves.
class GameResultScreen extends ConsumerStatefulWidget {
  const GameResultScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<GameResultScreen> createState() => _GameResultScreenState();
}

class _GameResultScreenState extends ConsumerState<GameResultScreen> {
  Future<void> _toggle(String emoji, {required bool on}) async {
    try {
      await ref
          .read(discussionProvider(widget.activityId).notifier)
          .toggleReaction(emoji, on: on);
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

  void _leave() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      context.go(Routes.play);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(discussionProvider(widget.activityId));
    final detail = async.value;
    if (detail == null) {
      return AtPage(
        exit: AtchaPageExit.close,
        children: [
          if (async.hasError && !async.isLoading)
            mapError(async.error!) == const BackendFailure(BackendCode.notFound)
                ? EmptyState(
                    title: l10n.discussNotFoundTitle,
                    motif: AtchaStateKind.missing,
                    message: l10n.discussNotFoundBody,
                  )
                : ErrorState(
                    message: mapError(async.error!).message(l10n),
                    onRetry: () =>
                        ref.invalidate(discussionProvider(widget.activityId)),
                  )
          else
            const _ResultSkeleton(),
        ],
      );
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
    final title = discussionTitle(context, summary).title;

    return ConversationScope(
      activityId: widget.activityId,
      builder: (context, parts) => AtPage(
        exit: AtchaPageExit.close,
        title: title,
        actions: [
          // The flag reports the round; a long press says so in words.
          Tooltip(
            message: l10n.reportTitle,
            excludeFromSemantics: true,
            child: AtIconButton(
              AtIcons.flag,
              key: const ValueKey('result-report'),
              semanticLabel: l10n.reportTitle,
              onPressed: () => unawaited(
                context.push(
                  Routes.report(kind: 'activity', target: widget.activityId),
                ),
              ),
            ),
          ),
        ],
        bottom: parts.composer == null
            ? null
            : _FadedAbove(child: parts.composer!),
        children: [
          _Hero(detail: detail),
          const SizedBox(height: 22),
          _AnswerPaper(
            detail: detail,
            myName: myName,
            partnerName: partnerName,
          ),
          if (detail.items.isNotEmpty) ...[
            const SizedBox(height: 16),
            StrengthenLink(itemId: detail.items.first.item.id),
          ],
          if (summary.myAnswered > 0 &&
              !summary.partnerDone &&
              !summary.revealed)
            ActivityNudge(activityId: summary.id),
          if (detail.canDiscuss) ...[
            const SizedBox(height: 20),
            EmojiReactionBar(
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
              onToggle: (emoji, on) => unawaited(_toggle(emoji, on: on)),
            ),
            const SizedBox(height: 28),
            parts.thread,
          ] else
            _AnswerFirst(
              onAnswer: () => context.push(Routes.session(widget.activityId)),
            ),
          // A round just opened: the next step is one tap away, in a kindred
          // topic.
          if (summary.gameTypeId != null &&
              summary.packId != null &&
              summary.revealed) ...[
            const SizedBox(height: 24),
            NextBondCard(after: summary.packId!),
          ],
          // Neşter IV: something played together, opened together: a
          // capsule could keep it (an invitation; it never blocks the way).
          if (summary.revealed) ...[
            const SizedBox(height: 24),
            const CapsuleNudge(source: 'game'),
          ],
          const SizedBox(height: 12),
          Center(
            child: AtLink(
              l10n.resultLater,
              key: const ValueKey('result-later'),
              onPressed: _leave,
            ),
          ),
        ],
      ),
    );
  }
}

/// The pinned message field with a 32 pt fade of the canvas rising above
/// it, so the paper scrolling under it melts away instead of being cut.
class _FadedAbove extends StatelessWidget {
  const _FadedAbove({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    // The canvas near the foot of the page (wine2 at the top, wine0 at the
    // bottom).
    final ground = Color.lerp(at.wine2, at.wine0, .86)!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Over the 12 pt above the field and 32 pt of the page; as wide as
        // the screen, past the page's gutters.
        Positioned(
          left: -24,
          right: -24,
          top: -12 - 32,
          height: 32 + 12,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [ground.withValues(alpha: 0), ground],
                  stops: const [0, 32 / 44],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}

/// The couple over the result and the sentence that says where you met.
class _Hero extends StatelessWidget {
  const _Hero({required this.detail});

  final DiscussionDetail detail;

  /// The sentence, its italic word marked: "<i>Çoğunda</i> aynı
  /// yerdeydiniz". Never a score or a count; when your partner has not
  /// answered yet, only that your answers are ready.
  String _headline(BuildContext context) {
    final l10n = context.l10n;
    final s = detail.summary;
    final same = s.same;
    if (!s.revealed) return l10n.resultHeadlineWaiting;
    // A ladder and gifts of hearts are not a count of agreements.
    final items = detail.items.map((e) => e.item);
    if (s.gameTypeId == 'merdiven' &&
        items.any((i) => i.format == AnswerFormat.rank)) {
      return l10n.resultHeadlineLadder;
    }
    if (s.gameTypeId == 'fark_ettim' && items.any((i) => i.hearts)) {
      return l10n.resultHeadlineHearts;
    }
    if (same == null) return l10n.resultHeadlineOpen;
    final turkish = Localizations.localeOf(context).languageCode == 'tr';
    if (same.total == 1) {
      return same.same == 1
          ? l10n.resultHeadlineOneSame
          : l10n.resultHeadlineOneDiff;
    }
    if (same.same == 0) return l10n.resultHeadlineNone;
    final total = turkish
        ? TrNumbers.word(same.total, capital: true)
        : '${same.total}';
    if (same.same == same.total) return l10n.resultHeadlineAll(total);
    final share = turkish ? TrNumbers.shareIn(same.same) : '${same.same}';
    // "Most of them" is Turkish copy only so far: other languages keep
    // their own "some" line rather than fall back to Turkish.
    return turkish && same.same * 2 > same.total
        ? l10n.resultHeadlineMost(total, share)
        : l10n.resultHeadlineSome(total, share);
  }

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final s = detail.summary;
    // 1.2: an all-same round is not celebrated over a mixed one (agreement is
    // not compatibility; docs/release-1.2/ATCHA_1.2_NESTER.md §2.3): every
    // round stands under its own game's scene.
    final love = s.gameTypeId == 'red_green'
        ? AtchaLove.flags
        : loveForGame(s.gameTypeId);
    return Column(
      children: [
        // The pair stands at one height whatever the words under it.
        SizedBox(
          height: 152,
          child: Center(
            child: LoveFigure(
              love,
              height: love.rests ? 120 : 152,
              settle: false,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Semantics(
          header: true,
          child: Text.rich(
            atRich(_headline(context), AtType.h2.copyWith(color: at.ivory)),
            textAlign: TextAlign.center,
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
      ],
    );
  }
}

/// The answers on one taped paper: a slip per question, with both faces and
/// what each picked, and a tick when you met or a wave when you did not.
class _AnswerPaper extends ConsumerWidget {
  const _AnswerPaper({
    required this.detail,
    required this.myName,
    required this.partnerName,
  });

  final DiscussionDetail detail;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine =
        ref.watch(myAvatarImageProvider) ??
        const AssetImage('assets/atcha/cast/avatar_hilo.webp');
    final theirs =
        ref.watch(partnerAvatarImageProvider) ??
        const AssetImage('assets/atcha/cast/avatar_selo.webp');
    final look = gameLook(detail.summary.gameTypeId ?? '');
    final open = [
      for (final e in detail.items)
        if (e.revealed && e.item.followUp != null) e,
    ];
    final talkItem =
        (open.where((e) => e.same == false).firstOrNull ?? open.firstOrNull)
            ?.item
            .id;
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
      tapes: [AtTapeSpec(look.hue, left: 30)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in detail.items.indexed)
            _Slip(
              // Neşter III: one conversation line a round, on the card where
              // you two differ most (else the first), not three talks.
              talk: entry.item.id == talkItem,
              entry: entry,
              myName: myName,
              partnerName: partnerName,
              myFace: mine,
              partnerFace: theirs,
              last: i == detail.items.length - 1,
              gifts: detail.summary.gameTypeId == 'fark_ettim',
            ),
        ],
      ),
    );
  }
}

class _Slip extends StatelessWidget {
  const _Slip({
    required this.entry,
    required this.myName,
    required this.partnerName,
    required this.myFace,
    required this.partnerFace,
    required this.last,
    required this.gifts,
    this.talk = true,
  });

  final DiscussionItem entry;
  final bool talk;
  final String myName;
  final String partnerName;
  final ImageProvider myFace;
  final ImageProvider partnerFace;
  final bool last;

  /// Fark Ettim: the hearts are gifts to each other, not two opinions.
  final bool gifts;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final item = entry.item;
    final lang = Localizations.localeOf(context).languageCode;
    final prompt = item.target == ItemTarget.partner
        ? personalizePrompt(item.promptForMe.resolve(lang), partnerName, lang)
        : item.promptForMe.resolve(lang);
    String? say(AnswerValue? v, {required bool mine}) => v == null
        ? null
        : discussionAnswerText(
            context,
            item,
            v,
            mine: mine,
            myName: myName,
            partnerName: partnerName,
          );
    final mine = entry.mine;
    final theirs = entry.partner;
    // A ladder and gifts of hearts say where you met in their own line.
    final ladder = mine is RankAnswer;
    final hearts = gifts && item.hearts && mine is ScaleAnswer;
    final own = ladder || hearts;
    final same = own ? null : entry.same;
    final insight = own ? null : resultInsight(context, entry, partnerName);
    final sage = Color.lerp(at.hue(AtHue.sage).ink, at.ink, .38)!;
    // "≈" (close, not the same) is read as a mark, not a decoration: darker
    // than the tick's sage so it holds on the paper.
    final saffron = Color.lerp(at.hue(AtHue.saffron).ink, at.ink, .6)!;
    final notes = [
      if ((entry.mineNote ?? '').isNotEmpty)
        l10n.resultNoteFrom(myName, entry.mineNote!),
      if ((entry.partnerNote ?? '').isNotEmpty)
        l10n.resultNoteFrom(partnerName, entry.partnerNote!),
    ];
    return DashedRuleBelow(
      color: last ? const Color(0x00000000) : at.ink.withValues(alpha: .14),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    prompt,
                    style: AtType.lead.copyWith(
                      fontSize: 17,
                      height: 22 / 17,
                      color: at.ink,
                    ),
                  ),
                  SizedBox(height: own ? 12 : 8),
                  if (mine is RankAnswer)
                    LadderReveal(
                      item: item,
                      mine: mine.order,
                      theirs: theirs is RankAnswer ? theirs.order : null,
                      myName: myName,
                      partnerName: partnerName,
                      myFace: myFace,
                      partnerFace: partnerFace,
                    )
                  else if (hearts)
                    HeartsGiftReveal(
                      itemId: item.id,
                      given: mine.value,
                      received: theirs is ScaleAnswer ? theirs.value : null,
                      partnerName: partnerName,
                      myFace: myFace,
                      partnerFace: partnerFace,
                    )
                  else
                    _Voices(
                      myFace: myFace,
                      partnerFace: partnerFace,
                      mine: say(mine, mine: true),
                      theirs: say(theirs, mine: false),
                      myName: myName,
                      partnerName: partnerName,
                    ),
                  for (final n in notes)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        n,
                        style: AtType.cap.copyWith(
                          color: at.ink2,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  if (insight != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        insight,
                        key: ValueKey('insight-${item.id}'),
                        style: AtType.cap.copyWith(color: at.ink2),
                      ),
                    ),
                  // 1.2 Neşter II: the card's own conversation line, once
                  // both answers are open (every Hangi Bayrak? card has one).
                  if (talk && entry.revealed && item.followUp != null)
                    TalkLine(
                      key: ValueKey('talk-${item.id}'),
                      text: item.followUp!.resolve(lang),
                    ),
                ],
              ),
            ),
            if (same != null && item.key == null) ...[
              const SizedBox(width: 10),
              Semantics(
                label: same ? l10n.resultMarkSame : l10n.resultMarkDifferent,
                child: AtIcon(
                  same ? AtIcons.check : AtIcons.wave,
                  size: 18,
                  color: same ? sage : saffron,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "[face] Sabah [face] Sabah": the two picks, each with its owner's face. On
/// a narrow line or at large text they go one under the other.
class _Voices extends StatelessWidget {
  const _Voices({
    required this.myFace,
    required this.partnerFace,
    required this.mine,
    required this.theirs,
    required this.myName,
    required this.partnerName,
  });

  final ImageProvider myFace;
  final ImageProvider partnerFace;
  final String? mine;
  final String? theirs;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    // Not answered yet: the face alone, faded; no word for it.
    Widget voice(ImageProvider face, String name, String? text) {
      final avatar = Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: at.felt,
          border: Border.all(color: at.paper, width: 2),
          image: DecorationImage(image: face, fit: BoxFit.cover),
        ),
      );
      if (text == null) return Opacity(opacity: .4, child: avatar);
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          avatar,
          const SizedBox(width: 6),
          Flexible(
            child: Text(text, style: AtType.cap.copyWith(color: at.ink2)),
          ),
        ],
      );
    }

    return LayoutBuilder(
      builder: (context, c) => Wrap(
        spacing: 10,
        runSpacing: 6,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth),
            child: voice(myFace, myName, mine),
          ),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth),
            child: voice(partnerFace, partnerName, theirs),
          ),
        ],
      ),
    );
  }
}

/// Your answers are not all in: the way back to them.
class _AnswerFirst extends StatelessWidget {
  const _AnswerFirst({required this.onAnswer});

  final VoidCallback onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.discussAnswerFirst,
            textAlign: TextAlign.center,
            style: AtType.small.copyWith(color: context.at.ivory2),
          ),
          const SizedBox(height: 16),
          AtButton(
            label: l10n.discussAnswerAction,
            kind: AtButtonKind.canvas,
            onPressed: onAnswer,
          ),
        ],
      ),
    );
  }
}

class _ResultSkeleton extends StatelessWidget {
  const _ResultSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: SkeletonBox(width: 90, height: 152)),
          SizedBox(height: 24),
          Center(child: SkeletonBox(width: 260, height: 32)),
          SizedBox(height: 22),
          SkeletonBox(
            height: 220,
            radius: BorderRadius.all(Radius.circular(22)),
          ),
        ],
      ),
    );
  }
}
