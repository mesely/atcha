import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import '../../../../question/domain/answer_rules.dart';
import '../../play_format.dart';
import 'round_look.dart';

/// What a family's composer needs for one step of one item.
@immutable
class RoundTurn {
  const RoundTurn({
    required this.look,
    required this.item,
    required this.step,
    required this.value,
    required this.onChanged,
    required this.textController,
    required this.myName,
    required this.partnerName,
    required this.index,
    required this.total,
    this.sealed,
    this.onCommit,
  });

  final RoundLook look;
  final ActivityItem item;
  final RoundStep step;

  /// The value of this step (your answer, or your guess).
  final AnswerValue? value;
  final ValueChanged<AnswerValue?> onChanged;
  final TextEditingController textController;
  final String myName;
  final String partnerName;

  /// The card you are on, 1-based, and the round's size.
  final int index;
  final int total;

  /// The other step's value, already given in this item (shown sealed).
  final AnswerValue? sealed;

  /// Quick-fire families send without a button; null when a button sends.
  final VoidCallback? onCommit;

  bool get guessing => step == RoundStep.guess;

  /// The step after this one exists (a prediction's second half).
  bool get firstOfTwo =>
      roundSteps(look, item).length == 2 &&
      roundSteps(look, item).first == step;

  String prompt(BuildContext context) => localized(context, item.prompt);

  String? get choice => switch (value) {
    ChoiceAnswer(:final optionId) => optionId,
    _ => null,
  };

  int? get scale => switch (value) {
    ScaleAnswer(value: final v) => v,
    _ => null,
  };

  WhoPick? get who => switch (value) {
    WhoAnswer(:final pick) => pick,
    _ => null,
  };

  String optionLabel(BuildContext context, ItemOption option) =>
      option.label.resolve(Localizations.localeOf(context).languageCode);

  String scaleLabel(BuildContext context, {required bool max}) =>
      (max ? item.scaleMax : item.scaleMin)?.resolve(
        Localizations.localeOf(context).languageCode,
      ) ??
      '';
}

/// The letter of the [index]-th option (A, B, C…).
String optionLetter(int index) => String.fromCharCode(0x41 + index);

/// Two steps of a prediction item, you then your partner (or the other way
/// round in Guess): which one is current and which is done.
class StepTrack extends StatelessWidget {
  const StepTrack({
    super.key,
    required this.steps,
    required this.current,
    required this.myName,
    required this.partnerName,
  });

  final List<RoundStep> steps;
  final RoundStep current;
  final String myName;
  final String partnerName;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final at = steps.indexOf(current);
    Widget node(int i) {
      final step = steps[i];
      final mine = step == RoundStep.answer;
      final active = i == at;
      final done = i < at;
      final color = mine ? colors.you : colors.partner;
      return AnimatedOpacity(
        duration: motion.base,
        opacity: active || done ? 1 : 0.45,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Avatar(
              initial: mine ? myName : partnerName,
              role: mine ? AvatarRole.you : AvatarRole.partner,
              size: 26,
            ),
            const SizedBox(width: AtchaSpace.sm),
            Flexible(
              child: Text(
                mine ? context.l10n.roundStepYouShort : partnerName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: (active ? type.bodyStrong : type.subhead).copyWith(
                  color: active ? color : colors.textSecondary,
                ),
              ),
            ),
            if (done) ...[
              const SizedBox(width: AtchaSpace.xs),
              Icon(
                AtchaIcons.check,
                size: AtchaIcons.sizeSmall,
                color: colors.textSecondary,
              ),
            ],
          ],
        ),
      );
    }

    return Semantics(
      label: context.l10n.roundStepSemantics(at + 1, steps.length),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(child: node(0)),
          Container(
            width: 36,
            height: 1,
            margin: const EdgeInsets.symmetric(horizontal: AtchaSpace.md),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  steps[0] == RoundStep.answer ? colors.you : colors.partner,
                  steps[1] == RoundStep.answer ? colors.you : colors.partner,
                ].map((c) => c.withValues(alpha: 0.5)).toList(),
              ),
            ),
          ),
          Flexible(child: node(1)),
        ],
      ),
    );
  }
}

/// The half of an item already given, folded away: a small strip with a
/// lock ("Senin cevabın · Elle yazılmış bir not").
class SealedStrip extends StatelessWidget {
  const SealedStrip({
    super.key,
    required this.label,
    required this.text,
    required this.role,
    required this.name,
  });

  final String label;
  final String text;
  final AvatarRole role;
  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final mine = role == AvatarRole.you;
    return Semantics(
      container: true,
      label: '$label: $text',
      excludeSemantics: true,
      child: Transform.rotate(
        angle: mine ? -0.012 : 0.012,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.md,
          ),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.mdAll,
            gradient: mine
                ? LinearGradient(colors: [colors.paperHighlight, colors.paper])
                : null,
            color: mine ? null : colors.rose.withValues(alpha: 0.12),
            border: mine ? null : Border.all(color: colors.rose),
            boxShadow: mine ? colors.paperShadow : null,
          ),
          child: HeroScope(
            inverse: mine,
            child: Builder(
              builder: (context) => Row(
                children: [
                  Avatar(initial: name, role: role, size: 24),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: type.caption.copyWith(
                            color: mine ? context.inkTertiary : colors.rose,
                          ),
                        ),
                        Text(
                          text,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.subhead.copyWith(color: context.ink),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Icon(
                    AtchaIcons.lock,
                    size: AtchaIcons.sizeSmall,
                    color: context.inkSecondary,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded rectangle drawn in dashes: the outline of something that
/// belongs to your partner and isn't known yet.
class DashedOutline extends StatelessWidget {
  const DashedOutline({
    super.key,
    required this.child,
    required this.color,
    this.radius = AtchaRadius.lg,
    this.width = 1.5,
  });

  final Widget child;
  final Color color;
  final double radius;
  final double width;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: _DashedRRectPainter(color, radius, width),
    child: child,
  );
}

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter(this.color, this.radius, this.width);

  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(width / 2);
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        final end = math.min(d + 7, metric.length);
        canvas.drawPath(metric.extractPath(d, end), paint);
        d = end + 6;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) =>
      old.color != color || old.radius != radius || old.width != width;
}

/// A text answer: the area, its hint and the counter, ready for either
/// step. [onPaper] callers wrap it in paper themselves.
class RoundTextInput extends StatelessWidget {
  const RoundTextInput({super.key, required this.turn, this.minLines = 4});

  final RoundTurn turn;
  final int minLines;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtchaTextArea(
      controller: turn.textController,
      maxLength: AnswerRules.maxTextLength,
      minLines: minLines,
      hint: turn.guessing ? l10n.predictionHint : l10n.answerTextHint,
      onChanged: (text) =>
          turn.onChanged(text.trim().isEmpty ? null : TextAnswer(text)),
    );
  }
}
