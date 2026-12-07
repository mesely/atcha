import 'package:flutter/material.dart';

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

/// What you both answered, as the board's papers: one question as two taped
/// cards (yours on the left, your partner's on the right), a round as a
/// stitched paper of slips, each prompt with both picks and whether they
/// matched.
class DiscussionResult extends StatelessWidget {
  const DiscussionResult({
    super.key,
    required this.detail,
    required this.myName,
    required this.partnerName,
    this.recap = false,
    this.showTitle = true,
    this.reactions,
  });

  /// The reactions on the result, pinned to the foot of the answers (your
  /// partner's paper, or the round's paper), not floating under them.
  final Widget? reactions;

  /// Geçmiş's read-only record: no nudge.
  final bool recap;

  /// The question (or the round's name) heads the papers. Off where the page
  /// already keeps it in sight (the thread's bar).
  final bool showTitle;

  final DiscussionDetail detail;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final s = detail.summary;
    final (:title, :subtitle) = discussionTitle(context, s);
    final same = s.same;
    final single = detail.items.length == 1;
    final redGreen = s.gameTypeId == 'red_green';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showTitle) ...[
          Semantics(
            header: true,
            child: Text(
              title,
              style: AtType.h3.copyWith(
                fontSize: 22,
                height: 28 / 22,
                color: at.ivory,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(subtitle, style: AtType.small.copyWith(color: at.ivory2)),
          ],
        ],
        if (!single && same != null) ...[
          SizedBox(height: showTitle ? 8 : 0),
          Text(
            same.same == same.total
                ? (context.l10n.resultFoundCommonGroundThis)
                : same.same == 0
                ? (context.l10n.resultDifferentPerspectivesCanOpen)
                : (context.l10n.resultSomeAnswersMatchedOthers),
            style: AtType.cap.copyWith(color: at.ivory3),
          ),
        ],
        SizedBox(height: showTitle || (!single && same != null) ? 22 : 12),
        if (single)
          _SingleResult(
            entry: detail.items.first,
            myName: myName,
            partnerName: partnerName,
            redGreen: redGreen,
            reactions: reactions,
          )
        else
          _PinnedReactions(
            reactions: reactions,
            child: _RoundPaper(
              entries: detail.items,
              myName: myName,
              partnerName: partnerName,
              redGreen: redGreen,
            ),
          ),
        // The activity page's one evidence box, right above Dürt.
        // (The box keeps its own 8 above and below when it shows; with no
        // research for the set nothing is left of it but this gap, a small
        // one under reactions, whose half under the paper is already air.)
        if (detail.items.isNotEmpty) ...[
          SizedBox(height: reactions == null ? 12 : 4),
          StrengthenLink(itemId: detail.items.first.item.id),
        ],
        if (!recap && s.myAnswered > 0 && !s.partnerDone && !s.revealed)
          ActivityNudge(activityId: s.id),
      ],
    );
  }
}

class _SingleResult extends StatelessWidget {
  const _SingleResult({
    required this.entry,
    required this.myName,
    required this.partnerName,
    this.redGreen = false,
    this.reactions,
  });

  final DiscussionItem entry;
  final String myName;
  final String partnerName;
  final bool redGreen;
  final Widget? reactions;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final item = entry.item;
    final short = item.format != AnswerFormat.text;
    final mineAnswer = entry.mine;
    final theirAnswer = entry.partner;
    if (mineAnswer is RankAnswer && theirAnswer is RankAnswer) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _PinnedReactions(
            reactions: reactions,
            child: RankCompare(
              item: item,
              mine: mineAnswer.order,
              theirs: theirAnswer.order,
              myName: myName,
              partnerName: partnerName,
            ),
          ),
          ..._notes(context, entry, myName, partnerName),
          if (resultInsight(context, entry, partnerName) case final note?) ...[
            const SizedBox(height: 14),
            Text(
              note,
              key: ValueKey('insight-${item.id}'),
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ],
        ],
      );
    }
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
    final mine = _AnswerPaper(
      name: myName,
      partner: false,
      hearts: _hearts(item, entry.mine),
      flag: flagOf(item, entry.mine, redGreen: redGreen),
      text: say(entry.mine, mine: true),
      short: short,
    );
    final theirs = _AnswerPaper(
      name: partnerName,
      partner: true,
      hearts: _hearts(item, entry.partner),
      flag: flagOf(item, entry.partner, redGreen: redGreen),
      text: say(entry.partner, mine: false),
      short: short,
      waitingLabel: context.l10n.discussPartnerPending(partnerName),
    );
    final same = entry.same;
    // Each note under the paper it belongs to, a breath below its tilt.
    final mineNote = entry.mineNote ?? '';
    final theirNote = entry.partnerNote ?? '';
    final followUp = entry.revealed ? entry.item.followUp : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        mine,
        if (mineNote.isNotEmpty) ...[
          const SizedBox(height: 8),
          _NoteLine(note: mineNote, name: myName, onGlass: true),
        ],
        const SizedBox(height: 18),
        _PinnedReactions(reactions: reactions, child: theirs),
        if (theirNote.isNotEmpty) ...[
          const SizedBox(height: 10),
          _NoteLine(
            note: theirNote,
            name: partnerName,
            partner: true,
            onGlass: true,
          ),
        ],
        if (followUp != null) ...[
          const SizedBox(height: 10),
          TalkLine(
            key: ValueKey('talk-${item.id}'),
            text: followUp.resolve(
              Localizations.localeOf(context).languageCode,
            ),
            onGlass: true,
          ),
        ],
        if (same != null) ...[
          const SizedBox(height: 18),
          _SameLine(same: same),
        ],
      ],
    );
  }
}

/// [reactions] hung on the foot of the paper [child]: half on its edge, at
/// its right-hand corner, like a reaction on a message. The whole 48 pt
/// target stays inside the block, so all of it answers a tap.
class _PinnedReactions extends StatelessWidget {
  const _PinnedReactions({required this.child, this.reactions});

  /// Half the 48 pt target: the 34 pt chip sits half on the paper's edge.
  static const double _half = 24;

  final Widget child;
  final Widget? reactions;

  @override
  Widget build(BuildContext context) {
    final r = reactions;
    if (r == null) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: _half),
          child: child,
        ),
        Positioned(right: 18, bottom: 0, child: r),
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
    _NoteLine(note: entry.mineNote!, name: myName, onGlass: true),
  if ((entry.partnerNote ?? '').isNotEmpty)
    _NoteLine(
      note: entry.partnerNote!,
      name: partnerName,
      partner: true,
      onGlass: true,
    ),
  if (entry.revealed && entry.item.followUp != null)
    TalkLine(
      key: ValueKey('talk-${entry.item.id}'),
      text: entry.item.followUp!.resolve(
        Localizations.localeOf(context).languageCode,
      ),
      onGlass: true,
    ),
];

/// One person's answer on a taped paper (the board's reveal): their face and
/// name, then what they said in the serif. Yours leans left under a rose
/// tape, your partner's right under a çini one. An answer still to come is a
/// quiet felt with a hourglass.
class _AnswerPaper extends StatelessWidget {
  const _AnswerPaper({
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
    final at = context.at;
    final waiting = text == null;
    final face = _Voice(name: name, partner: partner, color: at.ink);
    final Widget body;
    if (hearts != null) {
      body = HeartsAnswer(value: hearts!, size: 24);
    } else if (flag != null) {
      body = Align(
        alignment: Alignment.centerLeft,
        child: FlagPick(flag: flag!, label: text!, height: 72),
      );
    } else {
      body = Text(
        text ?? '',
        style: AtType.lead.copyWith(
          fontSize: 19,
          height: 26 / 19,
          color: at.ink,
        ),
      );
    }
    return Align(
      alignment: partner ? Alignment.centerRight : Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.84,
        child: waiting
            ? AtFelt(
                flat: true,
                radius: 22,
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Voice(name: name, partner: partner, color: at.ivory2),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        AtIcon(AtIcons.hourglass, size: 18, color: at.ivory3),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            waitingLabel ?? '',
                            style: AtType.small.copyWith(color: at.ivory2),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              )
            : AtPaper(
                // The two papers mirror each other: one tilt, one inset,
                // one tape, each to its own side.
                tilt: partner ? 1.6 : -1.6,
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
                tapes: [
                  if (partner)
                    const AtTapeSpec(
                      AtHue.cini,
                      right: 20,
                      top: -11,
                      tilt: 4,
                      width: 64,
                    )
                  else
                    const AtTapeSpec(
                      AtHue.rose,
                      left: 20,
                      top: -11,
                      tilt: -4,
                      width: 64,
                    ),
                ],
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [face, const SizedBox(height: 10), body],
                ),
              ),
      ),
    );
  }
}

/// A person's face and name heading what they said.
class _Voice extends StatelessWidget {
  const _Voice({
    required this.name,
    required this.partner,
    required this.color,
  });

  final String name;
  final bool partner;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 28),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SessionAvatar(
              initial: name,
              role: partner ? AvatarRole.partner : AvatarRole.you,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AtType.small.copyWith(
                fontSize: 13,
                height: 18 / 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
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
    final at = context.at;
    final l10n = context.l10n;
    return Row(
      children: [
        AtIcon(
          same ? AtIcons.check : AtIcons.wave,
          size: 18,
          color: same ? at.hue(AtHue.sage).ink : at.hue(AtHue.saffron).ink,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            same ? l10n.discussSame : l10n.discussDifferent,
            style: AtType.small.copyWith(color: at.ivory2),
          ),
        ),
      ],
    );
  }
}

/// A round: one stitched paper under a coral tape, a slip for each item
/// (its prompt, both picks, a check where you met) with a dashed line
/// between (the board's result slips).
class _RoundPaper extends StatelessWidget {
  const _RoundPaper({
    required this.entries,
    required this.myName,
    required this.partnerName,
    this.redGreen = false,
  });

  final List<DiscussionItem> entries;
  final String myName;
  final String partnerName;
  final bool redGreen;

  @override
  Widget build(BuildContext context) {
    return AtPaper(
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),
      tapes: const [AtTapeSpec(AtHue.coral, left: 30)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, entry) in entries.indexed)
            _Slip(
              entry: entry,
              myName: myName,
              partnerName: partnerName,
              redGreen: redGreen,
              last: i == entries.length - 1,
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
    required this.last,
    this.redGreen = false,
  });

  final DiscussionItem entry;
  final String myName;
  final String partnerName;
  final bool last;
  final bool redGreen;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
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
    final prompt = item.target == ItemTarget.partner
        ? personalizePrompt(item.promptForMe.resolve(lang), partnerName, lang)
        : item.promptForMe.resolve(lang);
    return CustomPaint(
      painter: last ? null : _DashedLine(at.ink.withValues(alpha: .14)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    prompt,
                    style: AtType.body.copyWith(
                      fontSize: 14,
                      height: 19 / 14,
                      fontWeight: FontWeight.w500,
                      color: at.ink,
                    ),
                  ),
                ),
                if (same != null && item.key == null) ...[
                  const SizedBox(width: 10),
                  Semantics(
                    label: same ? l10n.discussSame : l10n.discussDifferent,
                    child: AtIcon(
                      same ? AtIcons.check : AtIcons.wave,
                      size: 18,
                      color: same
                          ? at.hue(AtHue.sage).ink
                          : at.hue(AtHue.saffron).ink,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            if (entry.mine is RankAnswer && entry.partner is RankAnswer)
              RankCompare(
                item: item,
                mine: (entry.mine! as RankAnswer).order,
                theirs: (entry.partner! as RankAnswer).order,
                myName: myName,
                partnerName: partnerName,
              )
            else
              Row(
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
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Pick(
                      name: partnerName,
                      text: say(entry.partner, mine: false),
                      hearts: _hearts(item, entry.partner),
                      flag: flagOf(item, entry.partner, redGreen: redGreen),
                      partner: true,
                    ),
                  ),
                ],
              ),
            if ((entry.mineNote ?? '').isNotEmpty ||
                (entry.partnerNote ?? '').isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if ((entry.mineNote ?? '').isNotEmpty)
                    _NoteLine(note: entry.mineNote!, name: myName),
                  if ((entry.partnerNote ?? '').isNotEmpty)
                    _NoteLine(
                      note: entry.partnerNote!,
                      name: partnerName,
                      partner: true,
                    ),
                ],
              ),
            if (resultInsight(context, entry, partnerName) case final note?)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  note,
                  key: ValueKey('insight-${item.id}'),
                  style: AtType.cap.copyWith(color: at.ink2),
                ),
              ),
            if (entry.revealed && item.followUp != null)
              TalkLine(
                key: ValueKey('talk-${item.id}'),
                text: item.followUp!.resolve(
                  Localizations.localeOf(context).languageCode,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The dashed rule between two slips.
class _DashedLine extends CustomPainter {
  const _DashedLine(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    final y = size.height - .8;
    for (var x = 0.0; x < size.width; x += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset((x + 5).clamp(0, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedLine old) => old.color != color;
}

/// One line under a revealed 1.0.5 item, in plain words: who knew the
/// right answer (Bizim Quizimiz), where two rankings part most (Sırala) or a
/// heart gap worth talking about (Kaç Kalp?). Null for everything else; a
/// round of the retired partner-guessing family reads as two plain answers.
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

/// One person's pick on a slip: their small face and what they chose (or
/// their hearts, or the flag they raised).
class _Pick extends StatelessWidget {
  const _Pick({
    required this.name,
    required this.text,
    required this.partner,
    this.hearts,
    this.flag,
  });

  final String name;
  final String? text;
  final bool partner;
  final int? hearts;

  /// A Red/Green answer: the flag raised, drawn instead of its words.
  final String? flag;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final waiting = text == null;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: SessionAvatar(
            initial: name,
            role: partner ? AvatarRole.partner : AvatarRole.you,
            size: 20,
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1),
            child: hearts != null && !waiting
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: HeartsAnswer(value: hearts!, size: 16),
                  )
                : flag != null && !waiting
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: FlagPick(flag: flag!, label: text!, height: 44),
                  )
                : Text(
                    text ?? '',
                    style: AtType.cap.copyWith(
                      fontSize: 13,
                      height: 17 / 13,
                      color: waiting ? at.ink3 : at.ink2,
                      fontWeight: waiting ? null : FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// The hearts of a Kaç Kalp? answer, or null for any other answer.
int? _hearts(ActivityItem item, AnswerValue? value) =>
    item.hearts && value is ScaleAnswer ? value.value : null;

/// A note under an answer: an open quotation mark in the serif (a real "“",
/// at 60 %), who wrote it, then the words in a quiet italic; read aloud as
/// "Not: …". On the wine page by default, on paper with [onPaper].
class _NoteLine extends StatelessWidget {
  const _NoteLine({
    required this.note,
    required this.name,
    this.partner = false,
    this.onGlass = false,
  });

  final String note;
  final String name;
  final bool partner;

  /// On the wine page (under a card) rather than on a slip of paper.
  final bool onGlass;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final rose = at.hue(AtHue.rose);
    final accent = onGlass
        ? (partner ? rose.deep : at.ivory2)
        : (partner ? (at.sun ? rose.deep : const Color(0xFF9C2F57)) : at.ink2);
    final body = onGlass ? at.ivory2 : at.ink2;
    return Semantics(
      label: [name, context.l10n.noteSemantics(note)].join(', '),
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The mark's ink sits high in its line: set a size up and
            // lowered onto the words' cap height.
            Transform.translate(
              offset: const Offset(0, 6),
              child: Text(
                '\u201C',
                textScaler: TextScaler.noScaling,
                style: AtType.lead.copyWith(
                  fontSize: 32,
                  height: 20 / 32,
                  color: accent.withValues(alpha: accent.a * .6),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$name  ',
                      style: AtType.cap.copyWith(
                        color: accent,
                        fontWeight: FontWeight.w600,
                        fontStyle: FontStyle.normal,
                      ),
                    ),
                    TextSpan(text: note),
                  ],
                ),
                style: AtType.small.copyWith(
                  color: body,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
