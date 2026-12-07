import 'package:flutter/material.dart';

import '../../../../design/art/love.dart';
import '../../../../design/design.dart';
import '../../../question/presentation/widgets/answer_frame.dart';
import '../../../question/presentation/widgets/said_line.dart';
import '../../../question/presentation/widgets/session_faces.dart';
import '../../../together/presentation/notes.dart';
import 'starter_chip.dart';
import 'today_hero.dart' show topicSticker;
import 'today_peek.dart';

/// The two steps of the day's path, both on the day's topic: a warm-up game,
/// then the day's question (opened together). The day is done when both are.
enum TodayFlowKind { warmup, question }

/// One step of the path, already reduced to what the card draws.
@immutable
class TodayFlowStep {
  const TodayFlowStep({
    required this.kind,
    required this.label,
    required this.state,
    this.onOpen,
  });

  final TodayFlowKind kind;

  /// "Isınma · Merdiven", "Soru": the step's name on the thread.
  final String label;
  final RailState state;

  /// A tap on the step itself (null: the step only shows where you are).
  final VoidCallback? onOpen;
}

/// The two answers, opened, inside the day's card: what each of you said,
/// the question's own conversation line, a few ways to begin talking.
@immutable
class TodayFlowReveal {
  const TodayFlowReveal({
    required this.myName,
    required this.partnerName,
    required this.mine,
    required this.theirs,
    required this.openLabel,
    required this.onOpen,
    required this.onStarter,
    this.talk,
  });

  final String myName;
  final String partnerName;

  /// Your answer and your partner's, as words (null: not readable here).
  final String? mine;
  final String? theirs;
  final String? talk;
  final String openLabel;
  final VoidCallback onOpen;
  final ValueChanged<String> onStarter;
}

/// The day's journey step: something to do together tonight, spoken, with a
/// short line written afterwards in its guide session. Optional: the day is
/// done without it.
@immutable
class TodayFlowJourney {
  const TodayFlowJourney({
    required this.eyebrow,
    required this.title,
    required this.action,
    this.done = false,
    this.onOpen,
  });

  final String eyebrow;
  final String title;

  /// "Birlikte yap", or "Yaptınız" once [done].
  final String action;
  final bool done;

  /// Opens the step's guide session.
  final VoidCallback? onOpen;
}

/// The day as one card (`today-flow`): the day's question in the serif (and,
/// once opened, both answers under it), the path as two stitched steps with
/// one line on where the two of you are, one action that always leads to the
/// next open step, and the journey step at the foot of the card.
class TodayFlowCard extends StatelessWidget {
  const TodayFlowCard({
    super.key,
    required this.eyebrow,
    required this.prompt,
    required this.steps,
    this.status,
    this.cta,
    this.onCta,
    this.footer,
    this.reveal,
    this.journey,
    this.topicId,
    this.peek = true,
    this.settled = false,
    this.questionNote,
    this.questionAhead = false,
    this.tomorrow,
  });

  /// "Bugünün turu" (shown when the path is not: the path names itself).
  final String eyebrow;

  /// The day's question.
  final String prompt;
  final List<TodayFlowStep> steps;

  /// Where the two of you are, when there is something to say
  /// ("Hilal cevapladı, sıra sende").
  final String? status;

  /// The action (null when nothing is asked of you right now).
  final String? cta;
  final VoidCallback? onCta;

  /// Under the action (the skip link, a line about your partner being here).
  final Widget? footer;

  /// Both answers, once the question is opened.
  final TodayFlowReveal? reveal;

  /// The day is full: the opened answers fold into one line each (the whole
  /// of them is in the conversation), so the card stays on one screen.
  final bool settled;
  final TodayFlowJourney? journey;

  /// Over the question while the warm-up is the step at hand: how the two
  /// relate ("Isınmadan sonra").
  final String? questionNote;

  /// The question comes after the warm-up (not answered yet): drawn a shade
  /// quieter. Once it is answered it stands at full contrast.
  final bool questionAhead;

  /// The day's honest end, at the card's foot once the day is full ("Yarın
  /// yeni bir konu var."), so it stays above the tab bar.
  final String? tomorrow;

  /// The question's topic: the object on the card's corner.
  final String? topicId;

  /// Hilo & Selo over the card's edge (off on a short screen, where the
  /// action must stay on the first screen).
  final bool peek;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (object, objectHue) = topicSticker(topicId);
    final short = todayShort(context);
    return LayoutBuilder(
      builder: (context, c) {
        final padding = short
            ? const EdgeInsets.fromLTRB(22, 18, 22, 16)
            : const EdgeInsets.fromLTRB(24, 22, 24, 20);
        final inner = c.maxWidth - padding.horizontal;
        final open = reveal;
        final path = open == null && steps.length > 1;
        // The skip link's room is kept when there is none (shared around the
        // action), so the card keeps its height from one state of the day
        // to the next.
        final keep = footer == null && cta != null && journey != null;
        return AtPaper(
          key: const ValueKey('today-flow'),
          radius: 24,
          padding: padding,
          tapes: [
            AtTapeSpec(
              at.sun ? AtHue.coral : AtHue.saffron,
              left: -16,
              top: -6,
              tilt: -40,
              width: 64,
              height: 22,
            ),
          ],
          under: [
            if (peek)
              TodayPeek(
                love: pickLove(LoveSpot.today, loveClock()),
                stickerOnCorner: true,
              ),
          ],
          over: [
            Positioned(
              right: -12,
              top: short ? -26 : -30,
              child: AtSticker(
                tilt: 9,
                child: AtObject(object, objectHue, size: short ? 54 : 62),
              ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The path first (what comes before the question), and only
              // while there is a path: two steps, the answers not yet open.
              // It names the card itself; otherwise the eyebrow does.
              if (path) ...[
                _FlowLine(steps: steps),
                const SizedBox(height: 4),
                // While the warm-up is the step at hand, the question is
                // what comes after it: said so, and (until it is answered) a
                // shade quieter.
                if (questionNote != null) ...[
                  Text(
                    questionNote!,
                    key: const ValueKey('today-flow-question-note'),
                    style: AtType.cap.copyWith(
                      color: at.ink2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
              ] else ...[
                AtEyebrow(eyebrow, onPaper: true),
                const SizedBox(height: 12),
              ],
              QuestionText(
                prompt,
                size: open != null || short ? (settled && short ? 21 : 23) : 27,
                line: open != null || short ? (settled && short ? 27 : 29) : 33,
                color: questionAhead && path
                    ? at.ink.withValues(alpha: .72)
                    : at.ink,
                maxWidth: inner,
              ),
              if (open != null) ...[
                SizedBox(height: settled ? 12 : 16),
                if (settled)
                  _Glimpse(reveal: open, lines: short ? 1 : 3)
                else
                  _Reveal(reveal: open, maxWidth: inner),
              ],
              if (status != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    status!,
                    key: const ValueKey('today-flow-status'),
                    style: AtType.cap.copyWith(color: at.ink),
                  ),
                ),
              if (cta != null) ...[
                SizedBox(height: (short ? 16 : 18) + (keep ? _slot / 2 : 0)),
                AtButton(
                  key: const ValueKey('today-flow-cta'),
                  label: cta!,
                  onPressed: onCta,
                ),
              ],
              if (footer != null) ...[
                const SizedBox(height: 2),
                Center(child: footer),
              ] else if (keep)
                const SizedBox(height: 2 + _slot / 2),
              if (journey != null) ...[
                // The skip link brings its own air.
                SizedBox(
                  height: footer != null || cta != null ? 4 : (short ? 14 : 18),
                ),
                const _Stitch(),
                SizedBox(height: short ? 10 : 12),
                _Journey(journey: journey!),
              ],
              if (tomorrow != null) ...[
                SizedBox(height: journey != null ? 10 : 16),
                TodayTomorrowLine(text: tomorrow!, onPaper: true),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The height of the line under the action (the skip link).
const _slot = 48.0;

/// A phone short enough that Bugün tightens (a 360 × 690 Android, an SE):
/// no scene over the card, a smaller question.
bool todayShort(BuildContext context) =>
    MediaQuery.sizeOf(context).height < 760;

/// The path on one line: two nodes on a thread, each with its name; a tap on
/// a step opens it.
class _FlowLine extends StatelessWidget {
  const _FlowLine({required this.steps});

  final List<TodayFlowStep> steps;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fill = at.hue(AtHue.saffron).deep;
    final children = <Widget>[];
    for (final (i, s) in steps.indexed) {
      if (i > 0) {
        children.add(
          Expanded(
            child: Container(
              height: 1.6,
              margin: const EdgeInsets.symmetric(horizontal: 8),
              color: steps[i - 1].state == RailState.both
                  ? fill
                  : at.ink.withValues(alpha: .22),
            ),
          ),
        );
      }
      final label = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 22,
              height: 34,
              child: CustomPaint(
                painter: _StepPainter(state: s.state, ink: at.ink, fill: fill),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                s.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AtType.small.copyWith(
                  color: at.ink,
                  fontWeight: s.state == RailState.current
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
      final step = s.onOpen == null
          ? Semantics(
              key: ValueKey('today-flow-step-${s.kind.name}'),
              label: s.label,
              excludeSemantics: true,
              child: label,
            )
          : AtchaPressable(
              key: ValueKey('today-flow-step-${s.kind.name}'),
              onPressed: s.onOpen,
              semanticLabel: s.label,
              excludeChildSemantics: true,
              scaleOnPress: false,
              builder: (context, _) => label,
            );
      children.add(i == 0 ? Flexible(flex: 3, child: step) : step);
    }
    return Row(children: children);
  }
}

class _StepPainter extends CustomPainter {
  _StepPainter({required this.state, required this.ink, required this.fill});

  final RailState state;
  final Color ink;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    const r = 7.0;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = state == RailState.upcoming ? ink.withValues(alpha: .3) : fill;
    switch (state) {
      case RailState.upcoming:
        canvas.drawCircle(c, r, ring);
      case RailState.current:
        canvas.drawCircle(c, r, ring);
        canvas.drawCircle(c, 3, Paint()..color = fill.withValues(alpha: .7));
      case RailState.mine:
        canvas.drawCircle(c, r, ring);
        canvas.drawArc(
          Rect.fromCircle(center: c, radius: r - 1),
          -1.5708,
          4.7,
          true,
          Paint()..color = fill,
        );
      case RailState.both:
        canvas.drawCircle(
          c,
          r + 3,
          Paint()..color = fill.withValues(alpha: .18),
        );
        canvas.drawCircle(c, r, Paint()..color = fill);
    }
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.state != state || old.ink != ink || old.fill != fill;
}

/// Both answers, opened: your partner's first, then yours, the question's
/// own line, three ways to begin talking and the way into the conversation.
class _Reveal extends StatelessWidget {
  const _Reveal({required this.reveal, required this.maxWidth});

  final TodayFlowReveal reveal;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final r = reveal;
    final starters = [l10n.revealStarterWhy, l10n.todayStarterRemind];
    return Column(
      key: const ValueKey('today-reveal'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (r.theirs != null)
          SaidLine(name: r.partnerName, text: r.theirs!, partner: true),
        if (r.theirs != null && r.mine != null) const SizedBox(height: 18),
        if (r.mine != null) SaidLine(name: r.myName, text: r.mine!),
        if (r.talk != null) ...[
          const SizedBox(height: 14),
          TalkLine(key: const ValueKey('today-reveal-talk'), text: r.talk!),
        ],
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 2,
          children: [
            for (final s in starters)
              TodayStarterChip(
                s,
                maxWidth: maxWidth,
                onPressed: () => r.onStarter(s),
              ),
          ],
        ),
        const SizedBox(height: 14),
        AtButton(
          key: const ValueKey('today-reveal-open'),
          label: r.openLabel,
          onPressed: r.onOpen,
        ),
      ],
    );
  }
}

/// Both answers, folded once the day is full: yours first, then theirs, a
/// face and the first words of each, cut between words; a tap on either (or
/// the button) opens the conversation, where the whole answers are.
class _Glimpse extends StatelessWidget {
  const _Glimpse({required this.reveal, required this.lines});

  final TodayFlowReveal reveal;
  final int lines;

  @override
  Widget build(BuildContext context) {
    final r = reveal;
    final said = [
      if (r.mine != null) '${r.myName}: ${r.mine}',
      if (r.theirs != null) '${r.partnerName}: ${r.theirs}',
    ];
    return Column(
      key: const ValueKey('today-reveal'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AtchaPressable(
          key: const ValueKey('today-reveal-said'),
          onPressed: r.onOpen,
          semanticLabel: said.join('. '),
          excludeChildSemantics: true,
          scaleOnPress: false,
          builder: (context, _) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (r.mine != null)
                _SaidGlimpse(name: r.myName, text: r.mine!, lines: lines),
              if (r.theirs != null && r.mine != null) const SizedBox(height: 8),
              if (r.theirs != null)
                _SaidGlimpse(
                  name: r.partnerName,
                  text: r.theirs!,
                  partner: true,
                  lines: lines,
                ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        AtButton(
          key: const ValueKey('today-reveal-open'),
          label: r.openLabel,
          onPressed: r.onOpen,
        ),
      ],
    );
  }
}

/// One folded answer: the face, the name, as many whole words as [lines]
/// hold.
class _SaidGlimpse extends StatelessWidget {
  const _SaidGlimpse({
    required this.name,
    required this.text,
    required this.lines,
    this.partner = false,
  });

  final String name;
  final String text;
  final int lines;
  final bool partner;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final style = AtType.small.copyWith(color: at.ink);
    TextSpan span(String said) => TextSpan(
      children: [
        TextSpan(
          text: '$name  ',
          style: style.copyWith(
            color: at.ink.withValues(alpha: .74),
            fontWeight: FontWeight.w600,
          ),
        ),
        TextSpan(text: said),
      ],
      style: style,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SessionFace(partner: partner, size: 26, onPaper: true),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3),
            child: LayoutBuilder(
              builder: (context, c) {
                final scaler = MediaQuery.textScalerOf(context);
                final said = wordClip(
                  text,
                  span,
                  maxWidth: c.maxWidth,
                  maxLines: lines,
                  textScaler: scaler,
                );
                return Text.rich(span(said), maxLines: lines);
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// [text] cut at a word so that [build] of it, with "…", fits [maxLines]
/// lines of [maxWidth]; the whole text when it already fits.
@visibleForTesting
String wordClip(
  String text,
  InlineSpan Function(String text) build, {
  required double maxWidth,
  required int maxLines,
  TextScaler textScaler = TextScaler.noScaling,
}) {
  bool fits(String t) {
    final painter = TextPainter(
      text: build(t),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
    )..layout(maxWidth: maxWidth);
    final ok = !painter.didExceedMaxLines;
    painter.dispose();
    return ok;
  }

  if (fits(text)) return text;
  final words = text.split(RegExp(r'\s+'));
  var lo = 0;
  var hi = words.length - 1;
  // The most words that fit with the ellipsis (binary search).
  while (lo < hi) {
    final mid = (lo + hi + 1) ~/ 2;
    if (fits('${words.take(mid).join(' ')}…')) {
      lo = mid;
    } else {
      hi = mid - 1;
    }
  }
  final kept = words.take(lo).join(' ').replaceAll(RegExp(r'[,;:.\-–—]+$'), '');
  return '$kept…';
}

/// A dashed seam across the card: what is under it is the day's extra.
class _Stitch extends StatelessWidget {
  const _Stitch();

  @override
  Widget build(BuildContext context) {
    final color = context.at.ink.withValues(alpha: .22);
    return SizedBox(
      height: 2,
      width: double.infinity,
      child: CustomPaint(painter: _StitchPainter(color)),
    );
  }
}

class _StitchPainter extends CustomPainter {
  _StitchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var x = 0.0; x < size.width; x += 9) {
      canvas.drawLine(Offset(x, 1), Offset(x + 4, 1), paint);
    }
  }

  @override
  bool shouldRepaint(_StitchPainter old) => old.color != color;
}

/// The journey step at the card's foot: its name and a way in ("Birlikte
/// yap ›"); the whole row opens its guide session.
class _Journey extends StatelessWidget {
  const _Journey({required this.journey});

  final TodayFlowJourney journey;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final j = journey;
    final action = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (j.done) ...[
          AtIcon(AtIcons.check, size: 14, color: at.hue(AtHue.saffron).deep),
          const SizedBox(width: 4),
        ],
        Text(
          j.action,
          style: AtType.cap.copyWith(
            color: j.done ? at.ink2 : at.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (!j.done) AtIcon(AtIcons.chevR, size: 14, color: at.ink),
      ],
    );
    final body = Row(
      children: [
        // Spoken together: a conversation, not a letter.
        const AtTile(hue: AtHue.cini, icon: AtIcons.talk, size: 40, radius: 13),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: AtEyebrow(j.eyebrow, onPaper: true)),
                  const SizedBox(width: 8),
                  action,
                ],
              ),
              const SizedBox(height: 3),
              Text(
                j.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AtType.lead.copyWith(
                  color: at.ink,
                  fontSize: 18,
                  height: 23 / 18,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final label = '${j.eyebrow}. ${j.title}. ${j.action}';
    if (j.onOpen == null) {
      return Semantics(
        key: const ValueKey('today-journey'),
        container: true,
        label: label,
        excludeSemantics: true,
        child: body,
      );
    }
    return AtchaPressable(
      key: const ValueKey('today-journey'),
      onPressed: j.onOpen,
      semanticLabel: label,
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, _) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: body,
      ),
    );
  }
}

/// The week, Monday first (`bugun-hafta`), on one line: a small felt dot for
/// every day, its letter inside; filled on a day the two of you both took
/// part in something, haloed on a full day, today ringed. The run, from its
/// second day on, beside it ("★ Ritim sürüyor", never its length). No mark
/// on an empty day; every Monday it starts clean.
class TodayWeekStrip extends StatelessWidget {
  const TodayWeekStrip({
    super.key,
    required this.days,
    required this.todayIndex,
    required this.labels,
    required this.semanticLabel,
    this.full = const [],
    this.rhythm,
  });

  /// Seven days, Monday first: together or not.
  final List<bool> days;

  /// The full days (all three done): the dot wears a halo.
  final List<bool> full;

  /// "Ritim sürüyor", shown while the run goes on.
  final String? rhythm;

  /// 0 = Monday.
  final int todayIndex;

  /// The seven one-letter day names.
  final List<String> labels;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return LayoutBuilder(
      builder: (context, c) => _strip(at, narrow: c.maxWidth < 340),
    );
  }

  Widget _strip(AtColors at, {required bool narrow}) {
    // A narrow phone keeps the run beside the week on the same line.
    final dots = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 7; i++) ...[
          if (i > 0) SizedBox(width: narrow ? 4 : 7),
          _WeekDot(
            size: narrow ? 23 : 26,
            label: labels[i],
            together: i < days.length && days[i],
            full: i < full.length && full[i],
            today: i == todayIndex,
            ahead: i > todayIndex,
          ),
        ],
      ],
    );
    return Semantics(
      key: const ValueKey('today-week'),
      label: [semanticLabel, ?rhythm].join('. '),
      excludeSemantics: true,
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            dots,
            if (rhythm != null)
              Row(
                key: const ValueKey('today-rhythm'),
                mainAxisSize: MainAxisSize.min,
                children: [
                  const AtObject('star', AtHue.saffron, size: 20),
                  const SizedBox(width: 6),
                  Text(
                    rhythm!,
                    style: AtType.cap.copyWith(
                      color: at.ivory,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// One day of the week strip.
class _WeekDot extends StatelessWidget {
  const _WeekDot({
    required this.size,
    required this.label,
    required this.together,
    required this.full,
    required this.today,
    required this.ahead,
  });

  final double size;
  final String label;
  final bool together;
  final bool full;
  final bool today;
  final bool ahead;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fill = at.hue(AtHue.saffron).deep;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: together
            ? fill
            : at.ivory.withValues(alpha: ahead ? (at.sun ? .1 : .05) : .1),
        border: today ? Border.all(color: at.ivory, width: 1.6) : null,
        // A full day: the halo the path's finished steps wear.
        boxShadow: full
            ? [BoxShadow(color: fill.withValues(alpha: .3), spreadRadius: 3)]
            : null,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
        style: AtType.cap.copyWith(
          fontSize: 11,
          height: 1,
          color: together
              ? at.ivory.withValues(alpha: .95)
              : (today ? at.ivory : at.ivory3),
          fontWeight: today || together ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
    );
  }
}

/// The day's honest end: what tomorrow is about, in one quiet line.
class TodayTomorrowLine extends StatelessWidget {
  const TodayTomorrowLine({
    super.key,
    required this.text,
    this.onPaper = false,
  });

  final String text;

  /// At the foot of the day's card (ink on paper, a smaller moon) rather than
  /// on the page.
  final bool onPaper;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      key: const ValueKey('today-tomorrow'),
      children: [
        AtObject('moon', AtHue.lav, size: onPaper ? 28 : 34),
        SizedBox(width: onPaper ? 10 : 12),
        Expanded(
          child: Text.rich(
            atRich(
              text,
              AtType.small.copyWith(
                color: onPaper ? at.ink2 : at.ivory2,
                height: 1.35,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
