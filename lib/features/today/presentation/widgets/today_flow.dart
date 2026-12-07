import 'package:flutter/material.dart';

import '../../../../design/art/love.dart';
import '../../../../design/design.dart';
import '../../../question/presentation/widgets/answer_frame.dart';
import '../../../question/presentation/widgets/said_line.dart';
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
    this.locked = false,
  });

  final TodayFlowKind kind;

  /// "Isınma · Merdiven", "Soru": the step's name on the thread.
  final String label;
  final RailState state;

  /// A tap on the step itself (null: the step only shows where you are).
  final VoidCallback? onOpen;
  final bool locked;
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

/// The day's journey step: something to talk about tonight. Nothing to
/// answer in the app, and the day is done without it.
@immutable
class TodayFlowJourney {
  const TodayFlowJourney({
    required this.eyebrow,
    required this.title,
    this.prompt,
  });

  final String eyebrow;
  final String title;
  final String? prompt;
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
    this.ctaLocked = false,
    this.peek = true,
  });

  /// "Bugünün turu".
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
  final bool ctaLocked;

  /// Under the action (the skip link, a line about your partner being here).
  final Widget? footer;

  /// Both answers, once the question is opened.
  final TodayFlowReveal? reveal;
  final TodayFlowJourney? journey;

  /// The question's topic: the object on the card's corner.
  final String? topicId;

  /// Hilo & Selo over the card's edge (off on a short screen, where the
  /// action must stay on the first screen).
  final bool peek;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (object, objectHue) = topicSticker(topicId);
    final short = MediaQuery.sizeOf(context).height < 760;
    return LayoutBuilder(
      builder: (context, c) {
        const padding = EdgeInsets.fromLTRB(24, 26, 24, 22);
        final inner = c.maxWidth - padding.horizontal;
        final open = reveal;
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
              top: -28,
              child: AtSticker(
                tilt: 9,
                child: AtObject(object, objectHue, size: 66),
              ),
            ),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(eyebrow, onPaper: true),
              // The path first (what comes before the question), and only
              // while there is a path: two steps, the answers not yet open.
              if (open == null && steps.length > 1) ...[
                const SizedBox(height: 6),
                _FlowLine(steps: steps),
                const SizedBox(height: 6),
              ] else
                const SizedBox(height: 12),
              QuestionText(
                prompt,
                size: open != null ? 23 : (short ? 23 : 27),
                line: open != null ? 29 : (short ? 29 : 33),
                color: at.ink,
                maxWidth: inner,
              ),
              if (open != null) ...[
                const SizedBox(height: 16),
                _Reveal(reveal: open, maxWidth: inner),
              ],
              if (status != null)
                Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Text(
                    status!,
                    key: const ValueKey('today-flow-status'),
                    style: AtType.cap.copyWith(color: at.ink),
                  ),
                ),
              if (cta != null) ...[
                const SizedBox(height: 20),
                AtButton(
                  key: const ValueKey('today-flow-cta'),
                  label: cta!,
                  icon: ctaLocked ? AtIcons.key : null,
                  onPressed: onCta,
                ),
              ],
              if (footer != null) ...[
                const SizedBox(height: 4),
                Center(child: footer),
              ],
              if (journey != null) ...[
                const SizedBox(height: 20),
                const _Stitch(),
                const SizedBox(height: 18),
                _Journey(journey: journey!, maxWidth: inner),
              ],
            ],
          ),
        );
      },
    );
  }
}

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
            if (s.locked) ...[
              AtIcon(AtIcons.key, size: 13, color: at.ink2),
              const SizedBox(width: 3),
            ],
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

/// The journey step at the card's foot: its name and the thing to talk about.
class _Journey extends StatelessWidget {
  const _Journey({required this.journey, required this.maxWidth});

  final TodayFlowJourney journey;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final j = journey;
    return Semantics(
      key: const ValueKey('today-journey'),
      container: true,
      label: [j.eyebrow, j.title, ?j.prompt].join('. '),
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(j.eyebrow, onPaper: true),
                const SizedBox(height: 8),
                QuestionText(
                  j.title,
                  size: 21,
                  line: 27,
                  color: at.ink,
                  maxWidth: maxWidth - 60,
                ),
                if (j.prompt != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    j.prompt!,
                    style: AtType.small.copyWith(color: at.ink2, height: 1.4),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 10),
          const AtObject('letter', AtHue.cini, size: 48),
        ],
      ),
    );
  }
}

/// The week, Monday first (`bugun-hafta`): a small felt dot for every day the
/// two of you both took part in something, today ringed. No number, no streak,
/// no mark on an empty day; every Monday it starts clean.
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

  /// The full days (all three done): the dot wears a second ring.
  final List<bool> full;

  /// "Ritminiz: 5 gün", shown from two days on.
  final String? rhythm;

  /// 0 = Monday.
  final int todayIndex;

  /// The seven one-letter day names.
  final List<String> labels;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final fill = at.hue(AtHue.saffron).deep;
    final row = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var i = 0; i < 7; i++)
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                labels[i],
                style: AtType.cap.copyWith(
                  color: i == todayIndex ? at.ivory : at.ivory3,
                  fontWeight: i == todayIndex
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i < days.length && days[i]
                      ? fill
                      : at.ivory.withValues(
                          alpha: i > todayIndex ? (at.sun ? .1 : .05) : .1,
                        ),
                  border: i == todayIndex
                      ? Border.all(color: at.ivory, width: 1.6)
                      : null,
                ),
                child: i < days.length && days[i]
                    ? Center(
                        child: i < full.length && full[i]
                            ? AtIcon(
                                AtIcons.heart,
                                size: 12,
                                color: at.ivory.withValues(alpha: .92),
                              )
                            : Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: at.ivory.withValues(alpha: .85),
                                ),
                              ),
                      )
                    : null,
              ),
            ],
          ),
      ],
    );
    return Semantics(
      key: const ValueKey('today-week'),
      label: [semanticLabel, ?rhythm].join('. '),
      excludeSemantics: true,
      child: rhythm == null
          ? row
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                row,
                const SizedBox(height: 10),
                Row(
                  key: const ValueKey('today-rhythm'),
                  children: [
                    const AtObject('star', AtHue.saffron, size: 22),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rhythm!,
                        style: AtType.cap.copyWith(
                          color: at.ivory,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// The day's honest end: what tomorrow is about, in one quiet line.
class TodayTomorrowLine extends StatelessWidget {
  const TodayTomorrowLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      key: const ValueKey('today-tomorrow'),
      children: [
        const AtObject('moon', AtHue.lav, size: 34),
        const SizedBox(width: 12),
        Expanded(
          child: Text.rich(
            atRich(text, AtType.small.copyWith(color: at.ivory2, height: 1.35)),
          ),
        ),
      ],
    );
  }
}
