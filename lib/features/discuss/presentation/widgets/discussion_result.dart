import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../notifications/presentation/widgets/activity_nudge.dart';
import '../../../play/presentation/play_format.dart' show personalizePrompt;
import '../../../question/domain/activity_item.dart';
import '../../../question/presentation/widgets/flag_pick.dart';
import '../../../question/presentation/widgets/hearts_rank.dart';
import '../../../question/presentation/widgets/rank_compare.dart';
import '../../../question/presentation/widgets/strengthen_link.dart';
import '../../../session/presentation/avatar_providers.dart';
import '../../../together/presentation/notes.dart';
import '../../domain/discussion.dart';
import '../discussion_labels.dart';
import '../discussion_screen.dart';

/// What you both answered: one question as two voices, or a round as a
/// compact list (each prompt with both picks and whether they matched).
class DiscussionResult extends StatelessWidget {
  const DiscussionResult({
    super.key,
    required this.detail,
    required this.myName,
    required this.partnerName,
    this.recap = false,
  });

  /// Geçmiş's read-only record: no nudge, the art even for one question.
  final bool recap;

  final DiscussionDetail detail;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final s = detail.summary;
    final (:title, :subtitle) = discussionTitle(context, s);
    final same = s.same;
    final single = detail.items.length == 1;
    final redGreen = s.gameTypeId == 'red_green';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The two of you, as faces, above what you answered, and as
        // yourselves (the couple) beside the heading.
        if ((recap && single) || !single) ...[
          LoveBand(
            love: _resultLove(s, redGreen: redGreen),
            height: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _Duet(myName: myName, partnerName: partnerName),
                if (!single) ...[
                  const SizedBox(height: AtchaSpace.md),
                  Text(
                    s.revealed
                        ? (context.l10n.resultAnswersSideBySide)
                        : (context.l10n.resultAnswersAreReady),
                    style: type.title2.copyWith(color: colors.textPrimary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.md),
        ],
        Semantics(
          header: true,
          child: Text(
            title,
            style: type.title3.copyWith(color: colors.textPrimary),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (subtitle != null && subtitle.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.xs),
          Text(
            subtitle,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
        ],
        if (!single && same != null) ...[
          const SizedBox(height: AtchaSpace.sm),
          Text(
            same.same == same.total
                ? (context.l10n.resultFoundCommonGroundThis)
                : same.same == 0
                ? (context.l10n.resultDifferentPerspectivesCanOpen)
                : (context.l10n.resultSomeAnswersMatchedOthers),
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
        const SizedBox(height: AtchaSpace.lg),
        if (single)
          _SingleResult(
            entry: detail.items.first,
            myName: myName,
            partnerName: partnerName,
            redGreen: redGreen,
          )
        else
          for (final (i, entry) in detail.items.indexed) ...[
            if (i > 0)
              Divider(height: AtchaSpace.xl, color: context.veil(0.08)),
            _RoundRow(
              index: i,
              entry: entry,
              myName: myName,
              partnerName: partnerName,
              redGreen: redGreen,
            ),
          ],
        // The activity page's one evidence box, right above Dürt.
        if (detail.items.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.lg),
          StrengthenLink(itemId: detail.items.first.item.id),
        ],
        if (!recap && s.myAnswered > 0 && !s.partnerDone && !s.revealed)
          ActivityNudge(activityId: s.id),
      ],
    );
  }
}

/// You and your partner, two overlapping faces (a photo, a character or an
/// initial): the Atcha mark made of the two of you.
class _Duet extends StatelessWidget {
  const _Duet({required this.myName, required this.partnerName});

  final String myName;
  final String partnerName;

  static const _size = 56.0;
  static const _overlap = 18.0;

  @override
  Widget build(BuildContext context) {
    final gap = context.colors.backgroundPrimary;
    return Semantics(
      label: '$myName, $partnerName',
      excludeSemantics: true,
      child: SizedBox(
        width: _size * 2 - _overlap,
        height: _size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PositionedDirectional(
              start: _size - _overlap,
              child: SessionAvatar(
                initial: partnerName,
                role: AvatarRole.partner,
                size: _size,
              ),
            ),
            PositionedDirectional(
              start: 0,
              child: SessionAvatar(initial: myName, size: _size, gapColor: gap),
            ),
          ],
        ),
      ),
    );
  }
}

class _SingleResult extends StatelessWidget {
  const _SingleResult({
    required this.entry,
    required this.myName,
    required this.partnerName,
    this.redGreen = false,
  });

  final DiscussionItem entry;
  final String myName;
  final String partnerName;
  final bool redGreen;

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final short = item.format != AnswerFormat.text;
    final mineAnswer = entry.mine;
    final theirAnswer = entry.partner;
    if (mineAnswer is RankAnswer && theirAnswer is RankAnswer) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RankCompare(
            item: item,
            mine: mineAnswer.order,
            theirs: theirAnswer.order,
            myName: myName,
            partnerName: partnerName,
          ),
          ..._notes(context, entry, myName, partnerName),
          if (resultInsight(context, entry, partnerName) case final note?) ...[
            const SizedBox(height: AtchaSpace.md),
            Text(
              note,
              key: ValueKey('insight-${item.id}'),
              style: context.type.footnote.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ],
      );
    }
    final mine = _AnswerCard(
      name: myName,
      partner: false,
      hearts: _hearts(item, entry.mine),
      flag: flagOf(item, entry.mine, redGreen: redGreen),
      text: entry.mine == null
          ? null
          : discussionAnswerText(
              context,
              item,
              entry.mine!,
              mine: true,
              myName: myName,
              partnerName: partnerName,
            ),
      short: short,
    );
    final theirs = _AnswerCard(
      name: partnerName,
      partner: true,
      hearts: _hearts(item, entry.partner),
      flag: flagOf(item, entry.partner, redGreen: redGreen),
      text: entry.partner == null
          ? null
          : discussionAnswerText(
              context,
              item,
              entry.partner!,
              mine: false,
              myName: myName,
              partnerName: partnerName,
            ),
      short: short,
      waitingLabel: context.l10n.discussPartnerPending(partnerName),
    );
    final same = entry.same;
    final cards = short && MediaQuery.textScalerOf(context).scale(1) < 1.4
        ? IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: mine),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(child: theirs),
              ],
            ),
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              mine,
              const SizedBox(height: AtchaSpace.sm),
              theirs,
            ],
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        cards,
        ..._notes(context, entry, myName, partnerName),
        if (same != null) ...[
          const SizedBox(height: AtchaSpace.md),
          _SameLine(same: same),
        ],
      ],
    );
  }
}

/// The two notes under an item (1.0.9): yours, and your partner's once the
/// server sends it (after the reveal). Nothing when neither wrote one.
List<Widget> _notes(
  BuildContext context,
  DiscussionItem entry,
  String myName,
  String partnerName,
) => [
  if ((entry.mineNote ?? '').isNotEmpty)
    AnswerNoteLine(note: entry.mineNote!, name: myName),
  if ((entry.partnerNote ?? '').isNotEmpty)
    AnswerNoteLine(note: entry.partnerNote!, name: partnerName, partner: true),
];

class _AnswerCard extends StatelessWidget {
  const _AnswerCard({
    required this.name,
    required this.partner,
    required this.text,
    required this.short,
    this.waitingLabel,
    this.hearts,
    this.flag,
  });

  final String name;
  final bool partner;
  final String? text;
  final bool short;
  final String? waitingLabel;

  /// A Red/Green answer: the flag raised, drawn instead of its words.
  final String? flag;

  /// A Kaç Kalp? answer: shown as the hearts, not as words.
  final int? hearts;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final waiting = text == null;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.lg,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: waiting
            ? context.veil(0.05)
            : partner
            ? colors.blush
            : colors.paperHighlight,
        border: waiting ? Border.all(color: context.veil(0.1)) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // You read from the left, your partner mirrors to the right.
          Row(
            mainAxisAlignment: partner
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            children: [
              if (!partner) ...[
                SessionAvatar(initial: name, size: 28),
                const SizedBox(width: AtchaSpace.sm),
              ],
              Flexible(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: type.caption.copyWith(
                    color: waiting
                        ? colors.textTertiary
                        : partner
                        ? colors.partnerOnPaper
                        : colors.onPaperSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (partner) ...[
                const SizedBox(width: AtchaSpace.sm),
                SessionAvatar(
                  initial: name,
                  role: AvatarRole.partner,
                  size: 28,
                ),
              ],
            ],
          ),
          const SizedBox(height: AtchaSpace.xs),
          if (waiting)
            Row(
              children: [
                Icon(
                  AtchaIcons.waiting,
                  size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                  color: colors.textTertiary,
                ),
                const SizedBox(width: AtchaSpace.xs),
                Expanded(
                  child: Text(
                    waitingLabel ?? '',
                    style: type.subhead.copyWith(color: colors.textSecondary),
                  ),
                ),
              ],
            )
          else if (hearts != null)
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.xxs),
              child: HeartsAnswer(value: hearts!, size: 26),
            )
          else if (flag != null)
            Align(
              alignment: partner
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              child: FlagPick(flag: flag!, label: text!, height: 72),
            )
          else
            Text(
              text!,
              style: (short ? type.bodyStrong : type.body).copyWith(
                color: colors.onPaper,
              ),
            ),
        ],
      ),
    );
  }
}

class _SameLine extends StatelessWidget {
  const _SameLine({required this.same});

  final bool same;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Row(
      children: [
        Icon(
          same ? AtchaIcons.check : AtchaIcons.sparkle,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: same ? colors.sage : colors.rose,
        ),
        const SizedBox(width: AtchaSpace.xs),
        Flexible(
          child: Text(
            same ? l10n.discussSame : l10n.discussDifferent,
            style: context.type.footnote.copyWith(color: colors.textSecondary),
          ),
        ),
      ],
    );
  }
}

/// One item of a round: the prompt, then both picks side by side (or
/// stacked when long), with a quiet mark for a match.
class _RoundRow extends StatelessWidget {
  const _RoundRow({
    required this.index,
    required this.entry,
    required this.myName,
    required this.partnerName,
    this.redGreen = false,
  });

  final int index;
  final DiscussionItem entry;
  final String myName;
  final String partnerName;
  final bool redGreen;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final item = entry.item;
    final lang = Localizations.localeOf(context).languageCode;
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
    final same = entry.same;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: AtchaSpace.xl,
              child: Text(
                '${index + 1}',
                style: type
                    .tabular(type.footnote)
                    .copyWith(color: colors.textTertiary),
              ),
            ),
            Expanded(
              child: Text(
                item.target == ItemTarget.partner
                    ? personalizePrompt(
                        item.promptForMe.resolve(lang),
                        partnerName,
                        lang,
                      )
                    : item.promptForMe.resolve(lang),
                style: type.bodyStrong.copyWith(color: colors.textPrimary),
              ),
            ),
            if (same != null && item.key == null) ...[
              const SizedBox(width: AtchaSpace.sm),
              Semantics(
                label: same ? l10n.discussSame : l10n.discussDifferent,
                child: Icon(
                  same ? AtchaIcons.check : AtchaIcons.sparkle,
                  size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                  color: same ? colors.sage : colors.rose,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: AtchaSpace.sm),
        Padding(
          padding: const EdgeInsets.only(left: AtchaSpace.xl),
          child: entry.mine is RankAnswer && entry.partner is RankAnswer
              ? RankCompare(
                  item: item,
                  mine: (entry.mine! as RankAnswer).order,
                  theirs: (entry.partner! as RankAnswer).order,
                  myName: myName,
                  partnerName: partnerName,
                )
              // You on the left, your partner on the right.
              : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Pick(
                        name: myName,
                        text: say(entry.mine, mine: true),
                        hearts: _hearts(item, entry.mine),
                        flag: flagOf(item, entry.mine, redGreen: redGreen),
                        partner: false,
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.md),
                    Expanded(
                      child: _Pick(
                        name: partnerName,
                        text: say(entry.partner, mine: false),
                        hearts: _hearts(item, entry.partner),
                        flag: flagOf(item, entry.partner, redGreen: redGreen),
                        partner: true,
                        pending: l10n.discussPartnerPendingShort,
                      ),
                    ),
                  ],
                ),
        ),
        if ((entry.mineNote ?? '').isNotEmpty ||
            (entry.partnerNote ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(left: AtchaSpace.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _notes(context, entry, myName, partnerName),
            ),
          ),
        if (resultInsight(context, entry, partnerName) case final note?) ...[
          const SizedBox(height: AtchaSpace.xs),
          Padding(
            padding: const EdgeInsets.only(left: AtchaSpace.xl),
            child: Text(
              note,
              key: ValueKey('insight-${item.id}'),
              style: type.footnote.copyWith(color: colors.textSecondary),
            ),
          ),
        ],
      ],
    );
  }
}

/// One line under a revealed 1.0.5 item, in plain words: who knew the
/// right answer (Bizim Quizimiz), whether the guess was right (Tahmin Et),
/// where two rankings part most (Sırala) or a heart gap worth talking about
/// (Kaç Kalp?). Null for everything else.
String? resultInsight(
  BuildContext context,
  DiscussionItem entry,
  String partnerName,
) {
  final item = entry.item;
  final mine = entry.mine;
  final theirs = entry.partner;
  if (mine == null || theirs == null) return null;
  final lang = Localizations.localeOf(context).languageCode;
  final key = item.key;
  if (key != null) {
    final label = switch (key) {
      ChoiceAnswer(:final optionId) =>
        item.option(optionId)?.label.resolve(lang),
      _ => null,
    };
    final me = mine == key;
    final them = theirs == key;
    final who = me && them
        ? (context.l10n.resultBothKnewIt)
        : me
        ? (context.l10n.resultKnewIt)
        : them
        ? (context.l10n.resultKnewIt2(partnerName))
        : (context.l10n.resultNeitherThisTime);
    return label == null ? who : '$who · ${context.l10n.resultAnswer}: $label';
  }
  if (item.target != null) {
    final right = mine == theirs;
    return item.target == ItemTarget.partner
        ? (right
              ? (context.l10n.resultGuessedRight)
              : (context.l10n.resultNotThisTime))
        : (right
              ? (context.l10n.resultKnows(partnerName))
              : (context.l10n.resultGuessedDifferently(partnerName)));
  }
  if (mine is RankAnswer && theirs is RankAnswer) {
    String? apart;
    var gap = 0;
    for (final id in mine.order) {
      final d = (mine.order.indexOf(id) - theirs.order.indexOf(id)).abs();
      if (d > gap) {
        gap = d;
        apart = item.option(id)?.label.resolve(lang);
      }
    }
    if (apart == null || gap == 0) {
      return context.l10n.resultExactlySameOrder;
    }
    return context.l10n.resultDifferMostOn(apart);
  }
  if (item.hearts && mine is ScaleAnswer && theirs is ScaleAnswer) {
    final gap = (mine.value - theirs.value).abs();
    if (gap >= 2) {
      return context.l10n.resultHeartsApartWorthTalking(gap);
    }
    return gap == 0
        ? (context.l10n.resultSameNumberHearts)
        : (context.l10n.resultClose);
  }
  return null;
}

/// One person's answer, on the canvas: their name, then what they said (or
/// their hearts). No box: the two answers stand side by side.
class _Pick extends StatelessWidget {
  const _Pick({
    required this.name,
    required this.text,
    required this.partner,
    this.pending,
    this.hearts,
    this.flag,
  });

  final String name;
  final String? text;
  final bool partner;
  final String? pending;
  final int? hearts;

  /// A Red/Green answer: the flag raised, drawn instead of its words.
  final String? flag;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final waiting = text == null;
    final face = SessionAvatar(
      initial: name,
      role: partner ? AvatarRole.partner : AvatarRole.you,
      size: 26,
    );
    final label = Flexible(
      child: Text(
        name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: type.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: partner ? colors.rose : colors.textSecondary,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: partner
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!partner) ...[
              face,
              const SizedBox(width: AtchaSpace.xs),
              label,
            ],
            if (partner) ...[label, const SizedBox(width: AtchaSpace.xs), face],
          ],
        ),
        const SizedBox(height: AtchaSpace.xs),
        if (hearts != null && !waiting)
          HeartsAnswer(value: hearts!, size: 22)
        else if (flag != null && !waiting)
          FlagPick(flag: flag!, label: text!, height: 52)
        else
          Text(
            text ?? pending ?? '',
            textAlign: partner ? TextAlign.end : TextAlign.start,
            style: type.subhead.copyWith(
              color: waiting ? colors.textTertiary : colors.textPrimary,
              fontWeight: waiting ? null : FontWeight.w600,
            ),
          ),
      ],
    );
  }
}

/// The hearts of a Kaç Kalp? answer, or null for any other answer.
int? _hearts(ActivityItem item, AnswerValue? value) =>
    item.hearts && value is ScaleAnswer ? value.value : null;

/// The couple over a result: when you landed together it is a celebration
/// (a lift, a kiss, a hug), otherwise the game's own scene, so a difference
/// still looks like the two of you at play.
AtchaLove _resultLove(DiscussionSummary s, {required bool redGreen}) {
  if (redGreen) return AtchaLove.flags;
  final same = s.same;
  final together = same != null && same.total > 0 && same.same == same.total;
  if (together) return pickLove(LoveSpot.result, loveClock());
  return loveForGame(s.gameTypeId);
}
