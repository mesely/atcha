import 'package:flutter/material.dart';

import '../../../../design/art/love.dart';
import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../../question/presentation/widgets/answer_frame.dart';
import '../../../question/presentation/widgets/said_line.dart';
import '../../../together/presentation/notes.dart';
import 'today_closure.dart';
import 'today_hero.dart' show topicSticker;
import 'today_peek.dart';

/// The three steps of the day's path (docs/release-1.2/ATCHA_1.2_BUGUN.md):
/// a short warm-up, the day's question (opened together), tonight's thing to
/// do together. The same three make a full day (Neşter III).
enum TodayFlowKind { warmup, question, together }

/// One step of the path, already reduced to what the card draws.
@immutable
class TodayFlowStep {
  const TodayFlowStep({
    required this.kind,
    required this.title,
    required this.status,
    required this.state,
    required this.short,
    this.onOpen,
    this.locked = false,
    this.line,
  });

  final TodayFlowKind kind;

  /// The step on the folded path's status line, when it differs from
  /// [status] (the warm-up names its game there: the node already says
  /// "Isınma").
  final String? line;

  /// "Isınma", "Soru", "Bu akşam": the step on a short screen's single line.
  final String short;

  /// "Isınma · Hangimiz Daha...?", "Günün sorusu", "Bu akşam · …".
  final String title;

  /// One line about the two of you on this step.
  final String status;
  final RailState state;

  /// A tap on the step itself (null: the step only shows where you are).
  final VoidCallback? onOpen;
  final bool locked;
}

/// The day as one card (`bugun-flow`): the day's question in the serif, the
/// path under it as three stitched steps, one action that always leads to the
/// next open step. Once your part is done the action gives way to the sealed
/// envelope: what is left is your partner's, and nothing asks you for more.
class TodayFlowCard extends StatelessWidget {
  const TodayFlowCard({
    super.key,
    required this.eyebrow,
    required this.meta,
    required this.prompt,
    required this.steps,
    this.cta,
    this.onCta,
    this.sealedTitle,
    this.sealedBody,
    this.footer,
    this.topicId,
    this.ctaLocked = false,
    this.peek = true,
  });

  /// "Bugünün turu".
  final String eyebrow;

  /// "3 adım · birkaç dakika".
  final String meta;

  /// The day's question.
  final String prompt;
  final List<TodayFlowStep> steps;

  /// The action (null while you wait on your partner).
  final String? cta;
  final VoidCallback? onCta;
  final bool ctaLocked;

  /// The sealed strip, shown instead of the action while you wait.
  final String? sealedTitle;
  final String? sealedBody;

  /// Under the action (the skip link, a line about your partner being here).
  final Widget? footer;

  /// The question's topic: the object on the card's corner.
  final String? topicId;

  /// Hilo & Selo over the card's edge (off on a short screen, where the
  /// action must stay on the first screen).
  final bool peek;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (object, objectHue) = topicSticker(topicId);
    final sealed = cta == null && sealedTitle != null;
    // Below a Pro Max the path folds into one line (and on a short screen
    // the question goes a size smaller), so the action stays on the first
    // screen even under a five-line question (found on an iPhone 12).
    final height = MediaQuery.sizeOf(context).height;
    final compact =
        height < 900 && MediaQuery.textScalerOf(context).scale(1) < 1.3;
    final short = height < 760;
    return LayoutBuilder(
      builder: (context, c) {
        const padding = EdgeInsets.fromLTRB(24, 26, 24, 20);
        final inner = c.maxWidth - padding.horizontal;
        return AtPaper(
          key: const ValueKey('today-flow'),
          radius: 24,
          padding: footer == null ? padding : padding.copyWith(bottom: 6),
          tapes: const [
            AtTapeSpec(
              AtHue.saffron,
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
              Row(
                children: [
                  Flexible(child: AtEyebrow(eyebrow, onPaper: true)),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              QuestionText(
                prompt,
                size: short ? 23 : 27,
                line: short ? 29 : 33,
                color: at.ink,
                maxWidth: inner,
              ),
              SizedBox(height: compact ? 12 : 18),
              if (compact)
                _FlowLine(steps: steps)
              else
                for (final (i, s) in steps.indexed)
                  _FlowStepRow(
                    step: s,
                    first: i == 0,
                    last: i == steps.length - 1,
                    next: i == steps.length - 1 ? null : steps[i + 1].state,
                  ),
              SizedBox(height: compact ? 12 : 16),
              if (sealed) ...[
                TodaySealedStrip(title: sealedTitle!, body: sealedBody ?? ''),
                // What is still yours, offered, never owed.
                if (footer != null) ...[
                  const SizedBox(height: 4),
                  Center(child: footer),
                ],
              ] else if (cta != null) ...[
                AtButton(
                  key: const ValueKey('today-flow-cta'),
                  label: cta!,
                  icon: ctaLocked ? AtIcons.key : null,
                  onPressed: onCta,
                ),
                if (footer != null) ...[
                  const SizedBox(height: 4),
                  Center(child: footer),
                ],
              ],
            ],
          ),
        );
      },
    );
  }
}

/// The path on one line (a short screen): three nodes on a thread, each with
/// its short name; a tap on a step does what the row would.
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
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: steps[i - 1].state == RailState.both
                  ? fill
                  : at.ink.withValues(alpha: .22),
            ),
          ),
        );
      }
      final label = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 34,
            child: CustomPaint(
              painter: _StepPainter(
                state: s.state,
                first: true,
                last: true,
                lineFilled: false,
                ink: at.ink,
                fill: fill,
              ),
            ),
          ),
          const SizedBox(width: 4),
          if (s.locked) ...[
            AtIcon(AtIcons.key, size: 13, color: at.ink2),
            const SizedBox(width: 3),
          ],
          Text(
            s.short,
            style: AtType.cap.copyWith(
              color: at.ink,
              fontWeight: s.state == RailState.current
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
          ),
        ],
      );
      children.add(
        s.onOpen == null
            ? Semantics(
                key: ValueKey('today-flow-step-${s.kind.name}'),
                label: '${s.title}. ${s.status}',
                excludeSemantics: true,
                child: label,
              )
            : AtchaPressable(
                key: ValueKey('today-flow-step-${s.kind.name}'),
                onPressed: s.onOpen,
                semanticLabel: '${s.title}. ${s.status}',
                excludeChildSemantics: true,
                scaleOnPress: false,
                builder: (context, _) => label,
              ),
      );
    }
    // Where the two of you are on the next step, in one quiet line.
    final focus =
        steps.where((s) => s.state == RailState.current).firstOrNull ??
        steps.where((s) => s.state != RailState.both).firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: children),
        if (focus != null)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              focus.line ?? focus.status,
              key: const ValueKey('today-flow-line-status'),
              // Ink, not the faded ink: it says what comes next (the panel's
              // 50s couple could not read it without glasses).
              style: AtType.cap.copyWith(color: at.ink),
            ),
          ),
      ],
    );
  }
}

/// One step: a stitched node on a thread that fills as the day goes, the
/// step's name and one quiet line.
class _FlowStepRow extends StatelessWidget {
  const _FlowStepRow({
    required this.step,
    required this.first,
    required this.last,
    required this.next,
  });

  final TodayFlowStep step;
  final bool first;
  final bool last;
  final RailState? next;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final s = step;
    final current = s.state == RailState.current;
    final row = IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: CustomPaint(
              painter: _StepPainter(
                state: s.state,
                first: first,
                last: last,
                lineFilled: next != null && s.state == RailState.both,
                ink: at.ink,
                fill: at.hue(AtHue.saffron).deep,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    s.title,
                    style: AtType.small.copyWith(
                      color: at.ink,
                      fontWeight: current ? FontWeight.w700 : FontWeight.w600,
                      height: 19 / 14,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(s.status, style: AtType.cap.copyWith(color: at.ink2)),
                ],
              ),
            ),
          ),
          if (s.locked)
            const Center(child: AtchaPlusPill(onPaper: true, dense: true))
          else if (s.onOpen != null)
            Center(child: AtIcon(AtIcons.chevR, size: 16, color: at.ink2)),
        ],
      ),
    );
    if (s.onOpen == null) {
      return Semantics(
        key: ValueKey('today-flow-step-${s.kind.name}'),
        label: '${s.title}. ${s.status}',
        excludeSemantics: true,
        child: row,
      );
    }
    return AtchaPressable(
      key: ValueKey('today-flow-step-${s.kind.name}'),
      onPressed: s.onOpen,
      semanticLabel: '${s.title}. ${s.status}',
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, _) => row,
    );
  }
}

class _StepPainter extends CustomPainter {
  _StepPainter({
    required this.state,
    required this.first,
    required this.last,
    required this.lineFilled,
    required this.ink,
    required this.fill,
  });

  final RailState state;
  final bool first;
  final bool last;
  final bool lineFilled;
  final Color ink;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const cy = 17.0;
    const r = 7.0;
    final thread = Paint()
      ..color = ink.withValues(alpha: .22)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    if (!first) canvas.drawLine(Offset(cx, 0), Offset(cx, cy - r - 3), thread);
    if (!last) {
      canvas.drawLine(
        Offset(cx, cy + r + 3),
        Offset(cx, size.height),
        lineFilled
            ? (Paint()
                ..color = fill
                ..strokeWidth = 2)
            : thread,
      );
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = switch (state) {
        RailState.upcoming => ink.withValues(alpha: .3),
        _ => fill,
      };
    switch (state) {
      case RailState.upcoming:
        canvas.drawCircle(Offset(cx, cy), r, ring);
      case RailState.current:
        canvas.drawCircle(Offset(cx, cy), r, ring);
        canvas.drawCircle(
          Offset(cx, cy),
          3,
          Paint()..color = fill.withValues(alpha: .7),
        );
      case RailState.mine:
        canvas.drawCircle(Offset(cx, cy), r, ring);
        canvas.drawArc(
          Rect.fromCircle(center: Offset(cx, cy), radius: r - 1),
          -1.5708,
          4.7,
          true,
          Paint()..color = fill,
        );
      case RailState.both:
        canvas.drawCircle(
          Offset(cx, cy),
          r + 3,
          Paint()..color = fill.withValues(alpha: .18),
        );
        canvas.drawCircle(Offset(cx, cy), r, Paint()..color = fill);
    }
  }

  @override
  bool shouldRepaint(_StepPainter old) =>
      old.state != state ||
      old.first != first ||
      old.last != last ||
      old.lineFilled != lineFilled ||
      old.ink != ink ||
      old.fill != fill;
}

/// "Senin cevabın mühürlendi": the sealed envelope and what it means.
class TodaySealedStrip extends StatelessWidget {
  const TodaySealedStrip({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      container: true,
      liveRegion: true,
      label: '$title. $body',
      excludeSemantics: true,
      child: Container(
        key: const ValueKey('today-flow-sealed'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: at.ink.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            const AtObject('letter', AtHue.rose, size: 54),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AtType.small.copyWith(
                      fontWeight: FontWeight.w600,
                      height: 19 / 14,
                      color: at.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(body, style: AtType.cap.copyWith(color: at.ink2)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The day's question, opened (`bugun-acildi`): both answers side by side on
/// Today itself, the conversation line the question carries, and three ways
/// to begin talking. The reward of the day is your partner's words, so they
/// are shown where you already are, not one more tap away.
class TodayRevealPaper extends StatelessWidget {
  const TodayRevealPaper({
    super.key,
    required this.eyebrow,
    required this.prompt,
    required this.myName,
    required this.partnerName,
    required this.mine,
    required this.theirs,
    required this.openLabel,
    required this.onOpen,
    required this.onStarter,
    this.talk,
  });

  final String eyebrow;
  final String prompt;
  final String myName;
  final String partnerName;

  /// Your answer and your partner's, as words (null: not readable here).
  final String? mine;
  final String? theirs;

  /// The question's own conversation line (Hangi Bayrak? and others).
  final String? talk;
  final String openLabel;
  final VoidCallback onOpen;
  final ValueChanged<String> onStarter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final starters = [
      l10n.revealStarterWhy,
      l10n.microDidntKnow,
      l10n.todayStarterRemind,
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final inner = c.maxWidth - 44;
        return AtPaper(
          key: const ValueKey('today-reveal'),
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 10),
          tapes: const [AtTapeSpec(AtHue.nar, left: 26, tilt: -4)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtEyebrow(eyebrow, onPaper: true),
              const SizedBox(height: 10),
              QuestionText(
                prompt,
                size: 23,
                line: 29,
                color: at.ink,
                maxWidth: inner,
              ),
              const SizedBox(height: 16),
              if (theirs != null)
                SaidLine(name: partnerName, text: theirs!, partner: true),
              if (theirs != null && mine != null) const SizedBox(height: 12),
              if (mine != null) SaidLine(name: myName, text: mine!),
              if (talk != null) ...[
                const SizedBox(height: 14),
                TalkLine(key: const ValueKey('today-reveal-talk'), text: talk!),
              ],
              const SizedBox(height: 14),
              Wrap(
                spacing: 6,
                runSpacing: 2,
                children: [
                  for (final s in starters)
                    TodayStarterChip(
                      s,
                      maxWidth: inner,
                      onPressed: () => onStarter(s),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AtLink(
                  openLabel,
                  key: const ValueKey('today-reveal-open'),
                  onPressed: onOpen,
                  onPaper: true,
                ),
              ),
            ],
          ),
        );
      },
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
                      : at.ivory.withValues(alpha: i > todayIndex ? .04 : .1),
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

/// "Bu akşam birlikte" (`bugun-birlikte`, 1.2): one small thing to do
/// together tonight, as an invitation. Either of you marks it done ("Yaptık")
/// and it is done for both; one that tends to end in a photo offers Geçmiş.
class TodayTogetherCard extends StatelessWidget {
  const TodayTogetherCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.setting,
    required this.done,
    required this.doneLabel,
    required this.onDone,
    this.doneLine,
    this.onSwap,
    this.swapLabel,
    this.onPhoto,
    this.photoLabel,
    this.onUndo,
    this.undoLabel,
  });

  final String eyebrow;
  final String title;
  final String body;

  /// `evde`, `disarida`, `uzaktan`, `her_yerde`: the object on the corner.
  final String setting;
  final bool done;
  final String doneLabel;
  final VoidCallback onDone;

  /// What the card says once it is done.
  final String? doneLine;
  final VoidCallback? onSwap;
  final String? swapLabel;
  final VoidCallback? onPhoto;
  final String? photoLabel;
  final VoidCallback? onUndo;
  final String? undoLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final (object, hue) = switch (setting) {
      'evde' => ('mug', AtHue.saffron),
      'disarida' => ('sunset', AtHue.coral),
      'uzaktan' => ('headphones', AtHue.cini),
      _ => ('balloons', AtHue.sage),
    };
    return LayoutBuilder(
      builder: (context, c) => AtPaper(
        key: const ValueKey('today-together'),
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 12),
        tapes: [AtTapeSpec(hue, left: 26, tilt: 3)],
        over: [
          Positioned(
            right: -10,
            top: -22,
            child: AtSticker(tilt: -8, child: AtObject(object, hue, size: 58)),
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(eyebrow, onPaper: true),
            const SizedBox(height: 10),
            QuestionText(
              title,
              size: 23,
              line: 29,
              color: at.ink,
              maxWidth: c.maxWidth - 44,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: AtType.small.copyWith(color: at.ink2, height: 1.4),
            ),
            const SizedBox(height: 16),
            if (!done) ...[
              AtButton(
                key: const ValueKey('today-together-done'),
                label: doneLabel,
                onPressed: onDone,
              ),
              if (onSwap != null && swapLabel != null)
                Center(
                  child: AtLink(
                    swapLabel!,
                    key: const ValueKey('today-together-swap'),
                    onPressed: onSwap,
                    onPaper: true,
                  ),
                ),
            ] else ...[
              Semantics(
                liveRegion: true,
                child: Container(
                  key: const ValueKey('today-together-did'),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: at.ink.withValues(alpha: .06),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const AtObject('star', AtHue.saffron, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          doneLine ?? '',
                          style: AtType.small.copyWith(
                            color: at.ink,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                children: [
                  if (onPhoto != null && photoLabel != null)
                    AtLink(
                      photoLabel!,
                      key: const ValueKey('today-together-photo'),
                      onPressed: onPhoto,
                      onPaper: true,
                    ),
                  if (onUndo != null && undoLabel != null)
                    AtLink(
                      undoLabel!,
                      key: const ValueKey('today-together-undo'),
                      onPressed: onUndo,
                      onPaper: true,
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
