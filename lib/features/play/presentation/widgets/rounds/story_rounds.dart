import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../core/text/tr_case.dart';
import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/presentation/widgets/hearts_rank.dart';
import '../../play_format.dart';
import 'person_rounds.dart';
import 'round_stage.dart';
import 'round_turn.dart';

/// Kırmızı Bayrak / Yeşil Bayrak: the statement on paper, then two flags.
/// Raising one plants it: it lifts and leans into the wind, the paper
/// leans toward it and takes its colour along the top edge.
class FlagsComposer extends StatelessWidget {
  const FlagsComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final options = turn.item.options;
    ItemOption? find(String id, int fallback) {
      for (final o in options) {
        if (o.id == id) return o;
      }
      return options.length > fallback ? options[fallback] : null;
    }

    final red = find('red', 0);
    final green = find('green', 1);
    final picked = turn.choice;
    final redPicked = red != null && picked == red.id;
    final greenPicked = green != null && picked == green.id;
    final edge = redPicked
        ? colors.terracotta
        : greenPicked
        ? colors.sage
        : Colors.transparent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: redPicked ? -1 : (greenPicked ? 1 : 0)),
          duration: motion.base,
          curve: motion.snapCurve,
          builder: (context, lean, child) => Transform.rotate(
            angle: 0.022 * lean,
            child: Transform.translate(
              offset: Offset(6 * lean, 0),
              child: child,
            ),
          ),
          child: Stack(
            children: [
              PaperCard(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.xl,
                  AtchaSpace.x2l,
                  AtchaSpace.xl,
                  AtchaSpace.x2l,
                ),
                child: Column(
                  children: [
                    Icon(
                      AtchaIcons.fillOf(AtchaIcons.quote),
                      size: AtchaIcons.sizeLarge,
                      color: colors.roseDeep,
                    ),
                    const SizedBox(height: AtchaSpace.md),
                    Text(
                      turn.prompt(context),
                      textAlign: TextAlign.center,
                      style: type.title2.copyWith(color: colors.onPaper),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 0,
                left: AtchaSpace.xl,
                right: AtchaSpace.xl,
                child: AnimatedContainer(
                  duration: motion.fast,
                  height: 4,
                  decoration: BoxDecoration(
                    color: edge,
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          context.l10n.roundFlagAsk,
          textAlign: TextAlign.center,
          style: type.subhead.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (red != null)
                Expanded(
                  child: _FlagTile(
                    turn: turn,
                    option: red,
                    object: AtchaObject.redFlag,
                    color: colors.terracotta,
                    selected: redPicked,
                    dimmed: greenPicked,
                    lean: -1,
                  ),
                ),
              const SizedBox(width: AtchaSpace.md),
              if (green != null)
                Expanded(
                  child: _FlagTile(
                    turn: turn,
                    option: green,
                    object: AtchaObject.greenFlag,
                    color: colors.sage,
                    selected: greenPicked,
                    dimmed: redPicked,
                    lean: 1,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FlagTile extends StatelessWidget {
  const _FlagTile({
    required this.turn,
    required this.option,
    required this.object,
    required this.color,
    required this.selected,
    required this.dimmed,
    required this.lean,
  });

  final RoundTurn turn;
  final ItemOption option;
  final AtchaObject object;
  final Color color;
  final bool selected;
  final bool dimmed;
  final double lean;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final label = turn
        .optionLabel(context, option)
        .replaceAll(
          RegExp(
            r'[\u{1F6A9}\u{1F7E2}\u{1F7E9}\u{1F7E5}\u{1F534}\u{FE0F}]',
            unicode: true,
          ),
          '',
        )
        .trim();
    return AtchaPressable(
      onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedOpacity(
        duration: motion.fast,
        opacity: dimmed ? 0.8 : 1,
        child: AnimatedContainer(
          duration: motion.fast,
          curve: motion.snapCurve,
          transform: Matrix4.translationValues(0, selected ? -3 : 0, 0),
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.md,
            AtchaSpace.md,
            AtchaSpace.md,
            AtchaSpace.xl,
          ),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.xlAll,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                color.withValues(alpha: selected ? 0.14 : 0.06),
                colors.backgroundPrimary.withValues(alpha: 0.6),
              ],
            ),
            border: Border.all(
              color: color.withValues(alpha: selected ? 1 : 0.35),
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              AnimatedRotation(
                duration: motion.base,
                curve: AtchaMotion.pop,
                turns: selected ? lean * 0.025 : 0,
                child: _FlagArt(
                  green: object == AtchaObject.greenFlag,
                  height: 84,
                  tilt: lean * 6,
                ),
              ),
              const SizedBox(height: AtchaSpace.sm),
              Text(
                label,
                textAlign: TextAlign.center,
                style: context.type.headline.copyWith(
                  color: selected ? color : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Sen Olsan Ne Yapardın?: the situation read like a few lines of a short
/// story on a page, then the question, then the paths you could take,
/// lettered and joined like a branching route.
class ScenarioComposer extends StatelessWidget {
  const ScenarioComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = turn.look.world(context);
    final (situation, question) = splitScenario(turn.prompt(context));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AtchaSpace.xl),
          child: _StoryPage(
            situation: situation,
            eyebrow: l10n.roundScenarioEyebrow(turn.index),
            ink: world.ink,
            object: turn.look.object,
          ),
        ),
        Text(
          question ?? l10n.roundScenarioYou,
          style: type.title3.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        _Paths(turn: turn, ink: world.ink),
      ],
    );
  }
}

class _StoryPage extends StatelessWidget {
  const _StoryPage({
    required this.situation,
    required this.eyebrow,
    required this.ink,
    required this.object,
  });

  final String situation;
  final String eyebrow;
  final Color ink;
  final AtchaObject object;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        PaperCard(
          tilt: 0.008,
          stack: 2,
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.xl,
            AtchaSpace.xl,
            AtchaSpace.xl,
            AtchaSpace.x2l,
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The page's margin rule, in the family's lavender.
                Container(
                  width: 2,
                  margin: const EdgeInsets.only(right: AtchaSpace.lg),
                  color: Color.lerp(ink, colors.onPaper, 0.35),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localUpper(context, eyebrow),
                        style: type.overline.copyWith(
                          color: colors.onPaperTertiary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.md),
                      Padding(
                        padding: const EdgeInsets.only(right: AtchaSpace.xl),
                        child: Text(
                          situation,
                          style: type.quote.copyWith(color: colors.onPaper),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: -AtchaSpace.xl,
          right: -AtchaSpace.sm,
          child: ObjectGlyph(object, size: 56, color: ink),
        ),
      ],
    );
  }
}

/// The choices of a scenario as a route: lettered stops joined by a line.
class _Paths extends StatelessWidget {
  const _Paths({required this.turn, required this.ink});

  final RoundTurn turn;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final options = turn.item.options;
    final accent = ink;
    return Stack(
      children: [
        // The route joining the stops.
        Positioned(
          left: 21,
          top: 28,
          bottom: 28,
          child: Container(width: 1.5, color: accent.withValues(alpha: 0.35)),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, option) in options.indexed) ...[
              if (i > 0) const SizedBox(height: AtchaSpace.sm),
              Builder(
                builder: (context) {
                  final selected = turn.choice == option.id;
                  final dimmed = turn.choice != null && !selected;
                  final label = turn.optionLabel(context, option);
                  return AtchaPressable(
                    onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
                    selected: selected,
                    inMutuallyExclusiveGroup: true,
                    selectionHaptic: true,
                    semanticLabel: label,
                    excludeChildSemantics: true,
                    minSize: const Size(double.infinity, AtchaSpace.minTarget),
                    builder: (context, state) => AnimatedOpacity(
                      duration: motion.base,
                      opacity: dimmed ? 0.55 : 1,
                      child: Row(
                        children: [
                          AnimatedContainer(
                            duration: motion.fast,
                            curve: motion.snapCurve,
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected ? accent : colors.surfacePrimary,
                              border: Border.all(
                                color: accent.withValues(
                                  alpha: selected ? 1 : 0.5,
                                ),
                              ),
                            ),
                            child: Text(
                              optionLetter(i),
                              style: type.headline.copyWith(
                                color: selected ? colors.onFamilyInk : accent,
                              ),
                            ),
                          ),
                          const SizedBox(width: AtchaSpace.md),
                          Expanded(
                            child: AnimatedContainer(
                              duration: motion.fast,
                              curve: motion.snapCurve,
                              constraints: const BoxConstraints(
                                minHeight: AtchaSpace.buttonHeight,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: AtchaSpace.lg,
                                vertical: AtchaSpace.md,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.horizontal(
                                  left: Radius.circular(AtchaRadius.xs),
                                  right: Radius.circular(AtchaRadius.md),
                                ),
                                color: selected
                                    ? colors.paperHighlight
                                    : colors.textPrimary.withValues(
                                        alpha: state.highlighted ? 0.1 : 0.05,
                                      ),
                                border: Border.all(
                                  color: selected
                                      ? Colors.transparent
                                      : colors.borderSubtle,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      label,
                                      style:
                                          (selected
                                                  ? type.bodyStrong
                                                  : type.body)
                                              .copyWith(
                                                color: selected
                                                    ? colors.onPaper
                                                    : colors.textPrimary,
                                              ),
                                    ),
                                  ),
                                  const SizedBox(width: AtchaSpace.sm),
                                  Icon(
                                    selected
                                        ? AtchaIcons.checkFill
                                        : AtchaIcons.chevron,
                                    size: AtchaIcons.sizeSmall,
                                    color: selected
                                        ? colors.onPaper
                                        : colors.textTertiary,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Tahmin Et (merged into the self-answer quiz; its rounds remain in
/// history): your own answer, each format with its own instrument: a meter
/// for a scale, a grid of cards for choices, an index card for words.
class GuessComposer extends StatelessWidget {
  const GuessComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = turn.look.world(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ObjectGlyph(turn.look.object, size: 48, color: world.ink),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: RoundStepLabel(
                label: turn.guessing
                    ? guessLabel(context, turn.partnerName)
                    : l10n.roundStepYou,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          turn.prompt(context),
          style: type.title2.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.xl),
        switch (turn.item.format) {
          AnswerFormat.scale when turn.item.hearts => HeartsComposer(
            value: turn.scale,
            onChanged: (v) => turn.onChanged(ScaleAnswer(v)),
          ),
          AnswerFormat.scale => GuessMeter(turn: turn),
          AnswerFormat.text => _IndexCard(turn: turn),
          AnswerFormat.choice || AnswerFormat.binary => _GuessGrid(turn: turn),
          AnswerFormat.who => WhoMoreComposer(turn: turn),
          AnswerFormat.rank => RankComposer(
            item: turn.item,
            value: turn.rank,
            onChanged: (order) => turn.onChanged(RankAnswer(order)),
          ),
        },
      ],
    );
  }
}

/// A five-step meter: an arc of segments with a needle that swings to the
/// one you pick, the scale's ends written beneath. The numbered coins
/// under it are the accessible way to pick.
class GuessMeter extends StatelessWidget {
  const GuessMeter({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final world = turn.look.world(context);
    final needle = colors.paperHighlight;
    final value = turn.scale;
    const steps = 5;

    void pickAt(Offset local, Size size) {
      final center = Offset(size.width / 2, size.width / 2 + 2);
      final d = local - center;
      if (d.dy > 0) return;
      final angle = math.atan2(-d.dy, d.dx); // π (left) … 0 (right)
      final t = 1 - (angle / math.pi).clamp(0.0, 1.0);
      final v = (t * steps).floor().clamp(0, steps - 1) + 1;
      turn.onChanged(ScaleAnswer(v));
    }

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final width = math.min(c.maxWidth, 320.0);
            final size = Size(width, width / 2 + 52);
            return ExcludeSemantics(
              child: GestureDetector(
                onTapUp: (d) => pickAt(d.localPosition, size),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: (value ?? 3).toDouble()),
                  duration: motion.base,
                  curve: motion.snapCurve,
                  builder: (context, v, _) => CustomPaint(
                    size: size,
                    painter: _MeterPainter(
                      value: value == null ? null : v,
                      steps: steps,
                      segment: world.ink,
                      track: colors.textPrimary.withValues(alpha: 0.1),
                      needle: needle,
                      hub: colors.backgroundPrimary,
                    ),
                    child: SizedBox.fromSize(
                      size: size,
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Text(
                          value == null ? '?' : '$value',
                          style: type
                              .tabular(type.number)
                              .copyWith(
                                color: value == null
                                    ? colors.textTertiary
                                    : colors.textPrimary,
                              ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AtchaSpace.lg),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 1; i <= steps; i++)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: AtchaPressable(
                  onPressed: () => turn.onChanged(ScaleAnswer(i)),
                  selected: value == i,
                  inMutuallyExclusiveGroup: true,
                  selectionHaptic: true,
                  semanticLabel: context.l10n.answerScale(i, steps),
                  excludeChildSemantics: true,
                  borderRadius: AtchaRadius.pillAll,
                  builder: (context, state) => AnimatedContainer(
                    duration: motion.base,
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: value == i ? needle : Colors.transparent,
                      border: Border.all(
                        color: value == i ? needle : colors.borderSubtle,
                      ),
                    ),
                    child: Text(
                      '$i',
                      style: type.bodyStrong.copyWith(
                        color: value == i
                            ? colors.onPaper
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AtchaSpace.md),
        Row(
          children: [
            Expanded(
              child: Text(
                turn.scaleLabel(context, max: false),
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Text(
                turn.scaleLabel(context, max: true),
                textAlign: TextAlign.end,
                style: type.caption.copyWith(color: colors.textTertiary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MeterPainter extends CustomPainter {
  const _MeterPainter({
    required this.value,
    required this.steps,
    required this.segment,
    required this.track,
    required this.needle,
    required this.hub,
  });

  final double? value;
  final int steps;
  final Color segment;
  final Color track;
  final Color needle;
  final Color hub;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.width / 2 + 2);
    final radius = size.width / 2 - 10;
    const gap = 0.05;
    final sweep = (math.pi - gap * (steps - 1)) / steps;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    final rect = Rect.fromCircle(center: center, radius: radius);
    for (var i = 0; i < steps; i++) {
      final start = math.pi + i * (sweep + gap);
      final lit = value != null && i < value!.round();
      stroke.color = lit
          ? Color.lerp(segment.withValues(alpha: 0.45), segment, i / steps)!
          : track;
      canvas.drawArc(rect, start + 0.02, sweep - 0.04, false, stroke);
    }
    final v = value;
    if (v != null) {
      // The needle points at the middle of the chosen segment.
      final angle = math.pi + (v - 0.5) * (sweep + gap) - gap / 2;
      final tip =
          center + Offset(math.cos(angle), math.sin(angle)) * (radius - 22);
      canvas.drawLine(
        center,
        tip,
        Paint()
          ..color = needle
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.drawCircle(center, 9, Paint()..color = needle);
    canvas.drawCircle(center, 4, Paint()..color = hub);
  }

  @override
  bool shouldRepaint(_MeterPainter old) =>
      old.value != value ||
      old.segment != segment ||
      old.needle != needle ||
      old.track != track;
}

/// Choices as a grid of cards, a big letter on each.
class _GuessGrid extends StatelessWidget {
  const _GuessGrid({required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final options = turn.item.options;
    final lit = colors.paperHighlight;
    final world = turn.look.world(context);
    return LayoutBuilder(
      builder: (context, c) {
        final width = (c.maxWidth - AtchaSpace.md) / 2;
        return Wrap(
          spacing: AtchaSpace.md,
          runSpacing: AtchaSpace.md,
          children: [
            for (final (i, option) in options.indexed)
              SizedBox(
                width: width,
                child: Builder(
                  builder: (context) {
                    final selected = turn.choice == option.id;
                    final label = turn.optionLabel(context, option);
                    return AtchaPressable(
                      onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
                      selected: selected,
                      inMutuallyExclusiveGroup: true,
                      selectionHaptic: true,
                      semanticLabel: label,
                      excludeChildSemantics: true,
                      borderRadius: AtchaRadius.lgAll,
                      builder: (context, state) => AnimatedContainer(
                        duration: motion.fast,
                        curve: motion.snapCurve,
                        constraints: const BoxConstraints(minHeight: 116),
                        padding: const EdgeInsets.all(AtchaSpace.lg),
                        decoration: BoxDecoration(
                          borderRadius: AtchaRadius.lgAll,
                          color: selected
                              ? lit
                              : Color.lerp(
                                  world.deep,
                                  colors.backgroundPrimary,
                                  state.highlighted ? 0.2 : 0.4,
                                ),
                          border: Border.all(
                            color: selected
                                ? lit
                                : world.ink.withValues(alpha: 0.28),
                          ),
                          boxShadow: selected
                              ? colors.glowShadow(lit, strength: 0.7)
                              : null,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              optionLetter(i),
                              style: type.title1.copyWith(
                                color: selected ? colors.onPaper : world.ink,
                              ),
                            ),
                            const SizedBox(height: AtchaSpace.sm),
                            Text(
                              label,
                              style: type.subhead.copyWith(
                                color: selected
                                    ? colors.onPaper
                                    : colors.textPrimary,
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Words on an index card: ruled lines, a margin rule, the text on them.
class _IndexCard extends StatelessWidget {
  const _IndexCard({required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final margin = colors.onPaperTertiary;
    return PaperCard(
      tilt: 0.01,
      padding: EdgeInsets.zero,
      child: CustomPaint(
        painter: _RulePainter(
          line: colors.onPaper.withValues(alpha: 0.08),
          margin: margin.withValues(alpha: 0.45),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.x2l + AtchaSpace.sm,
            AtchaSpace.md,
            AtchaSpace.xl,
            AtchaSpace.lg,
          ),
          child: TextField(
            controller: turn.textController,
            minLines: 4,
            maxLines: 8,
            maxLength: 1000,
            style: type.quote.copyWith(color: colors.onPaper, height: 32 / 20),
            cursorColor: margin,
            decoration: InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              isCollapsed: true,
              filled: false,
              hintText: l10n.answerTextHint,
              hintStyle: type.quote.copyWith(
                color: colors.onPaperTertiary,
                height: 32 / 20,
              ),
              counterStyle: type.caption.copyWith(
                color: colors.onPaperTertiary,
              ),
            ),
            onChanged: (text) =>
                turn.onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
          ),
        ),
      ),
    );
  }
}

class _RulePainter extends CustomPainter {
  const _RulePainter({required this.line, required this.margin});

  final Color line;
  final Color margin;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = line;
    for (var y = 12.0 + 30; y < size.height - 24; y += 32) {
      canvas.drawRect(Rect.fromLTWH(16, y, size.width - 32, 1), p);
    }
    canvas.drawRect(
      Rect.fromLTWH(AtchaSpace.xl + 2, 0, 1.5, size.height),
      Paint()..color = margin,
    );
  }

  @override
  bool shouldRepaint(_RulePainter old) =>
      old.line != line || old.margin != margin;
}

/// One flag from the Red/Green family artwork of the current theme (the
/// muted glass pair: red or honey on the left, sage on the right), so the
/// choice uses the same art as the round's header instead of loud glyphs.
class _FlagArt extends StatelessWidget {
  const _FlagArt({
    required this.green,
    required this.height,
    required this.tilt,
  });

  final bool green;
  final double height;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    const artwork = AtchaArtwork.gameRedGreen;
    final variant = context.colors.variant;
    final fullWidth = height * artwork.aspectFor(variant);
    final image = Image(
      image: atchaArtworkImage(
        artwork,
        variant,
        physicalWidth: fullWidth * MediaQuery.devicePixelRatioOf(context),
      ),
      width: fullWidth,
      height: height,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      gaplessPlayback: true,
    );
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: tilt * math.pi / 180,
        child: SizedBox(
          width: fullWidth / 2,
          height: height,
          child: ClipRect(
            child: OverflowBox(
              minWidth: fullWidth,
              maxWidth: fullWidth,
              alignment: green ? Alignment.centerRight : Alignment.centerLeft,
              child: image,
            ),
          ),
        ),
      ),
    );
  }
}
