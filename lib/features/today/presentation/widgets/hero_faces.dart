import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../question/domain/activity_item.dart';
import '../../../question/presentation/format_identity.dart';
import '../../../question/presentation/widgets/envelope.dart';
import '../../domain/today_card_state.dart';

/// Prompt sizing: short prompts get the big title, long ones stay calm.
TextStyle _promptStyle(BuildContext context, String prompt) {
  final type = context.type;
  final style = prompt.runes.length <= 64 ? type.title1 : type.title2;
  return style.copyWith(color: context.colors.onPaper);
}

Widget _prompt(BuildContext context, String prompt, {TextStyle? style}) =>
    Semantics(
      header: true,
      child: Text(
        prompt,
        style: style ?? _promptStyle(context, prompt),
        textScaler: AtchaType.displayScaler(context),
      ),
    );

// ───────────────────────────── invite ─────────────────────────────

/// What the paper shows before you answered: the prompt dressed in the
/// format's composition. Options are live: tapping one opens the composer
/// with it already chosen.
class FaceInvite extends StatelessWidget {
  const FaceInvite({
    super.key,
    required this.face,
    required this.item,
    required this.prompt,
    required this.yourName,
    required this.partnerName,
    this.onPick,
  });

  final DailyFace face;
  final ActivityItem item;
  final String prompt;
  final String yourName;
  final String partnerName;
  final ValueChanged<AnswerValue>? onPick;

  /// The composition is itself the control (a split, a scale, options):
  /// the paper then carries no separate button.
  static bool picksInline(DailyFace face, ActivityItem item) =>
      face != DailyFace.prediction &&
      switch (item.format) {
        AnswerFormat.binary => item.options.length == 2,
        AnswerFormat.scale => true,
        AnswerFormat.choice => item.options.length <= 4,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;

    Widget? control;
    if (face != DailyFace.prediction) {
      switch (item.format) {
        case AnswerFormat.binary when item.options.length == 2:
          control = SplitPair(
            a: item.options[0].label.resolve(lang),
            b: item.options[1].label.resolve(lang),
            onA: onPick == null
                ? null
                : () => onPick!(ChoiceAnswer(item.options[0].id)),
            onB: onPick == null
                ? null
                : () => onPick!(ChoiceAnswer(item.options[1].id)),
          );
        case AnswerFormat.scale:
          control = ScaleTrack(
            minLabel: item.scaleMin?.resolve(lang) ?? '',
            maxLabel: item.scaleMax?.resolve(lang) ?? '',
            onPick: onPick == null ? null : (v) => onPick!(ScaleAnswer(v)),
          );
        case AnswerFormat.choice:
          control = OptionList(
            labels: [for (final o in item.options) o.label.resolve(lang)],
            onPick: onPick == null
                ? null
                : (i) => onPick!(ChoiceAnswer(item.options[i].id)),
          );
        default:
          break;
      }
    }

    switch (face) {
      case DailyFace.tinyChallenge:
        final parts = splitChallenge(prompt);
        if (parts == null) break;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _prompt(
              context,
              parts.$1,
              style: type.title2.copyWith(color: colors.onPaper),
            ),
            const SizedBox(height: AtchaSpace.xl),
            const _Perforation(),
            const SizedBox(height: AtchaSpace.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: AtchaSpace.xxs),
                  child: Icon(
                    AtchaIcons.edit,
                    size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                    color: colors.onPaperTertiary,
                  ),
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Eyebrow(
                        l10n.faceChallengeThen,
                        color: colors.onPaperTertiary,
                      ),
                      const SizedBox(height: AtchaSpace.xs),
                      Text(
                        parts.$2,
                        style: type.callout.copyWith(
                          color: colors.onPaperSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      case DailyFace.conversation:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: Text(
                '“',
                style: type.moment.copyWith(
                  color: colors.roseDeep,
                  fontSize: type.moment.fontSize! * 1.6,
                  height: 0.9,
                ),
              ),
            ),
            _prompt(context, prompt),
            const SizedBox(height: AtchaSpace.lg),
            _Hint(icon: AtchaIcons.talk, text: l10n.faceConversationHint),
          ],
        );
      case DailyFace.prediction:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _prompt(context, prompt),
            const SizedBox(height: AtchaSpace.xl),
            StepStrip(
              yourName: yourName,
              partnerName: partnerName,
              text: item.format == AnswerFormat.text,
            ),
          ],
        );
      case DailyFace.wouldYouRather:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _prompt(
              context,
              prompt,
              style: type.title3.copyWith(color: colors.onPaper),
            ),
            if (control != null) ...[
              const SizedBox(height: AtchaSpace.xl),
              control,
            ],
          ],
        );
      default:
        break;
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _prompt(context, prompt),
        if (control != null) ...[
          const SizedBox(height: AtchaSpace.xl),
          control,
        ],
      ],
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Icon(
          icon,
          size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
          color: colors.onPaperTertiary,
        ),
        const SizedBox(width: AtchaSpace.sm),
        Flexible(
          child: Text(
            text,
            style: context.type.footnote.copyWith(
              color: colors.onPaperSecondary,
            ),
          ),
        ),
      ],
    );
  }
}

/// The ticket's tear line: a dashed rule between the challenge and its stub.
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AtchaSpace.xxs,
      child: CustomPaint(
        size: const Size(double.infinity, AtchaSpace.xxs),
        painter: _DashPainter(context.colors.onPaper.withValues(alpha: 0.22)),
      ),
    );
  }
}

class _DashPainter extends CustomPainter {
  const _DashPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;
    const dash = 5.0;
    const gap = 6.0;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += dash + gap) {
      canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Would-you-rather: the two options as opposed halves, "ya da" between.
class SplitPair extends StatelessWidget {
  const SplitPair({
    super.key,
    required this.a,
    required this.b,
    this.onA,
    this.onB,
  });

  final String a;
  final String b;
  final VoidCallback? onA;
  final VoidCallback? onB;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    const disc = AtchaSpace.x3l - AtchaSpace.xs;
    return Stack(
      alignment: Alignment.center,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _Half(label: a, side: 0, onPressed: onA),
              ),
              const SizedBox(width: AtchaSpace.sm),
              Expanded(
                child: _Half(label: b, side: 1, onPressed: onB),
              ),
            ],
          ),
        ),
        IgnorePointer(
          child: Container(
            width: disc,
            height: disc,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [colors.wine600, colors.wine800],
              ),
              border: Border.all(color: colors.paper, width: AtchaSpace.xs),
            ),
            child: Text(
              l10n.faceOr,
              textScaler: TextScaler.noScaling,
              style: context.type.caption.copyWith(
                color: colors.paperHighlight,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Half extends StatelessWidget {
  const _Half({required this.label, required this.side, this.onPressed});

  final String label;
  final int side;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final first = side == 0;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      selectionHaptic: true,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        constraints: const BoxConstraints(
          minHeight: AtchaSpace.x5l + AtchaSpace.x2l,
        ),
        padding: EdgeInsetsDirectional.fromSTEB(
          first ? AtchaSpace.lg : AtchaSpace.xl,
          AtchaSpace.lg,
          first ? AtchaSpace.xl : AtchaSpace.lg,
          AtchaSpace.lg,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.mdAll,
          gradient: LinearGradient(
            begin: first ? Alignment.topLeft : Alignment.topRight,
            end: first ? Alignment.bottomRight : Alignment.bottomLeft,
            colors: [
              colors.onPaper.withValues(alpha: state.highlighted ? 0.1 : 0.06),
              colors.onPaper.withValues(alpha: state.highlighted ? 0.05 : 0.02),
            ],
          ),
          border: Border.all(color: colors.onPaper.withValues(alpha: 0.08)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: first
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.end,
          children: [
            Text(
              first ? 'A' : 'B',
              style: context.type.overline.copyWith(
                color: colors.onPaperTertiary,
              ),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              label,
              textAlign: first ? TextAlign.start : TextAlign.end,
              style: context.type.headline.copyWith(color: colors.onPaper),
            ),
          ],
        ),
      ),
    );
  }
}

/// Check-in: five stops on a line, the feelings at either end. Tapping a
/// stop opens the composer on it.
class ScaleTrack extends StatelessWidget {
  const ScaleTrack({
    super.key,
    required this.minLabel,
    required this.maxLabel,
    this.onPick,
  });

  final String minLabel;
  final String maxLabel;
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    const stop = AtchaSpace.minTarget;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: stop,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: stop / 2),
                child: Container(
                  height: AtchaSpace.xxs,
                  decoration: BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    gradient: LinearGradient(
                      colors: [
                        colors.onPaper.withValues(alpha: 0.08),
                        colors.onPaper.withValues(alpha: 0.24),
                      ],
                    ),
                  ),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var v = 1; v <= 5; v++)
                    _Stop(
                      value: v,
                      onPressed: onPick == null ? null : () => onPick!(v),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                minLabel,
                style: type.caption.copyWith(color: colors.onPaperSecondary),
              ),
            ),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Text(
                maxLabel,
                textAlign: TextAlign.end,
                style: type.caption.copyWith(color: colors.onPaperSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({required this.value, this.onPressed});

  final int value;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // The coins grow from the quiet end to the full one.
    final size = AtchaSpace.x2l + (value - 1) * AtchaSpace.xxs;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$value',
      excludeChildSemantics: true,
      selectionHaptic: true,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => SizedBox.square(
        dimension: AtchaSpace.minTarget,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state.highlighted ? colors.wine700 : colors.paperHighlight,
              border: Border.all(color: colors.onPaper.withValues(alpha: 0.18)),
              boxShadow: [
                BoxShadow(
                  color: colors.wine950.withValues(alpha: 0.12),
                  blurRadius: AtchaSpace.sm,
                  offset: const Offset(0, AtchaSpace.xxs),
                ),
              ],
            ),
            child: Text(
              '$value',
              textScaler: TextScaler.noScaling,
              style: context.type
                  .tabular(context.type.buttonSmall)
                  .copyWith(
                    color: state.highlighted
                        ? colors.paperHighlight
                        : colors.onPaper,
                  ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A question with options: each one a quiet lettered line, live.
class OptionList extends StatelessWidget {
  const OptionList({super.key, required this.labels, this.onPick});

  final List<String> labels;
  final ValueChanged<int>? onPick;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, label) in labels.indexed) ...[
          if (i > 0)
            Container(
              height: AtchaSpace.hairline,
              margin: const EdgeInsetsDirectional.only(
                start: AtchaSpace.x2l + AtchaSpace.md,
              ),
              color: colors.paperBorder,
            ),
          AtchaPressable(
            onPressed: onPick == null ? null : () => onPick!(i),
            semanticLabel: label,
            excludeChildSemantics: true,
            selectionHaptic: true,
            borderRadius: AtchaRadius.smAll,
            builder: (context, state) => Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
              child: Row(
                children: [
                  Container(
                    width: AtchaSpace.x2l,
                    height: AtchaSpace.x2l,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: state.highlighted
                          ? colors.wine700
                          : colors.onPaper.withValues(alpha: 0.06),
                    ),
                    child: Text(
                      String.fromCharCode(0x41 + i),
                      textScaler: TextScaler.noScaling,
                      style: context.type.caption.copyWith(
                        color: state.highlighted
                            ? colors.paperHighlight
                            : colors.onPaperSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: Text(
                      label,
                      style: context.type.callout.copyWith(
                        color: colors.onPaper,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Prediction day: the two steps, side by side. First you, then your guess
/// about your partner.
class StepStrip extends StatelessWidget {
  const StepStrip({
    super.key,
    required this.yourName,
    required this.partnerName,
    required this.text,
  });

  final String yourName;
  final String partnerName;

  /// A written answer ("ne yazar") rather than a pick ("ne seçer").
  final bool text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    Widget step(int n, Widget avatar, String label, {bool rose = false}) =>
        Expanded(
          child: Row(
            children: [
              avatar,
              const SizedBox(width: AtchaSpace.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$n',
                      style: context.type.overline.copyWith(
                        color: rose ? colors.roseDeep : colors.onPaperTertiary,
                      ),
                    ),
                    Text(
                      label,
                      style: context.type.footnote.copyWith(
                        color: colors.onPaper,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
    return Container(
      padding: const EdgeInsets.all(AtchaSpace.md),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.mdAll,
        color: colors.onPaper.withValues(alpha: 0.04),
        border: Border.all(color: colors.paperBorder),
      ),
      child: Row(
        children: [
          step(
            1,
            Avatar(initial: yourName, size: AtchaSpace.x2l),
            l10n.faceStepYou,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
            child: Icon(
              AtchaIcons.forward,
              size: AtchaIcons.sizeSmall,
              color: colors.onPaperTertiary,
            ),
          ),
          step(
            2,
            Avatar(
              initial: partnerName,
              role: AvatarRole.partner,
              size: AtchaSpace.x2l,
            ),
            text
                ? l10n.faceStepPartnerText(partnerName)
                : l10n.faceStepPartner(partnerName),
            rose: true,
          ),
        ],
      ),
    );
  }
}

/// Memory prompt: the paper becomes a polaroid; its window holds the
/// camera on a soft light.
class PolaroidWindow extends StatelessWidget {
  const PolaroidWindow({super.key, required this.object, required this.accent});

  final AtchaObject object;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AspectRatio(
      aspectRatio: 1.6,
      child: ClipRRect(
        borderRadius: AtchaRadius.xsAll,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.2, -0.3),
              radius: 1.1,
              colors: [
                Color.lerp(colors.wine500, accent, 0.25)!,
                colors.wine800,
                colors.wine950,
              ],
              stops: const [0, 0.55, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(child: AtchaGrain()),
              Center(
                child: ArtObject(
                  object,
                  size: AtchaSpace.x5l + AtchaSpace.x3l,
                  tilt: -8,
                  glowColor: accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── sealed ─────────────────────────────

/// Two envelopes side by side in [available] width, never wider than the
/// envelope's natural size.
double envelopeWidthFor(double available) {
  const natural = AtchaSpace.x5l + AtchaSpace.x3l;
  final fit = (available - AtchaSpace.lg) / 2 - AtchaSpace.sm;
  return fit < natural ? fit : natural;
}

/// Your sealed envelope beside your partner's: theirs sealed too, or an
/// empty dashed place with their breathing ring.
class SealedPair extends StatelessWidget {
  const SealedPair({
    super.key,
    required this.partnerName,
    required this.connected,
    required this.partnerAnswered,
    required this.yourText,
    required this.delivery,
    required this.onEdit,
    this.onRetry,
  });

  final String partnerName;
  final bool connected;
  final bool partnerAnswered;
  final String yourText;
  final TodayDelivery delivery;
  final VoidCallback onEdit;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final status = switch (delivery) {
      TodayDelivery.none => null,
      TodayDelivery.sending => StatusKind.sending,
      TodayDelivery.waiting => StatusKind.waiting,
      TodayDelivery.failed => StatusKind.failed,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final width = envelopeWidthFor(constraints.maxWidth);
            return Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SealedEnvelope(
                  owner: EnvelopeOwner.you,
                  width: width,
                  tilt: -0.05,
                  semanticLabel: l10n.sealedYours,
                ).atchaPop(),
                const SizedBox(width: AtchaSpace.lg),
                if (!connected || !partnerAnswered)
                  EnvelopeSlot(
                    partnerName: partnerName,
                    width: width,
                    semanticLabel: connected
                        ? l10n.presenceYouAnswered(partnerName)
                        : l10n.presenceSoloSealed,
                  )
                else
                  SealedEnvelope(
                    owner: EnvelopeOwner.partner,
                    width: width,
                    tilt: 0.05,
                    semanticLabel: l10n.sealedTheirs(partnerName),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: AtchaSpace.lg),
        Row(
          children: [
            Icon(
              AtchaIcons.lockFill,
              size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
              color: colors.onPaperSecondary,
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Text(
                l10n.sealedYours,
                style: type.subhead.copyWith(color: colors.onPaper),
              ),
            ),
            AtchaButton.tertiary(
              label: l10n.answerEdit,
              compact: true,
              onPressed: onEdit,
            ),
          ],
        ),
        if (status != null) ...[
          const SizedBox(height: AtchaSpace.xs),
          StatusLine(kind: status, onRetry: onRetry),
        ],
      ],
    );
  }
}

/// Both answers in, both seals lit: the moment before the reveal.
class EnvelopePairReady extends StatelessWidget {
  const EnvelopePairReady({super.key, this.yourName, this.partnerName});

  final String? yourName;
  final String? partnerName;

  @override
  Widget build(BuildContext context) {
    const width = AtchaSpace.x5l + AtchaSpace.x3l + AtchaSpace.sm;
    return SizedBox(
      height: width * SealedEnvelope.aspect + AtchaSpace.lg,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: const Offset(-width * 0.36, 0),
            child: const SealedEnvelope(
              owner: EnvelopeOwner.you,
              width: width,
              glow: true,
              tilt: -0.08,
            ),
          ),
          Transform.translate(
            offset: const Offset(width * 0.36, AtchaSpace.sm),
            child: const SealedEnvelope(
              owner: EnvelopeOwner.partner,
              width: width,
              glow: true,
              tilt: 0.07,
            ),
          ),
        ],
      ).atchaBreathe(depth: 0.025),
    );
  }
}

// ───────────────────────────── revealed ─────────────────────────────

/// The two answers as two voices: you on the left, your partner on the
/// right in rose. Picks sit side by side with what they share between
/// them; written answers stack, your partner's set in on a rose rule.
class TwoVoices extends StatelessWidget {
  const TwoVoices({
    super.key,
    required this.item,
    required this.yourName,
    required this.partnerName,
    required this.yourText,
    required this.partnerText,
    this.same,
    this.myReaction,
    this.partnerReaction,
    this.partnerNote,
    this.maxLines,
  });

  final ActivityItem item;
  final String yourName;
  final String partnerName;
  final String yourText;
  final String partnerText;
  final bool? same;
  final AtchaReaction? myReaction;
  final AtchaReaction? partnerReaction;
  final String? partnerNote;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final structured = item.format != AnswerFormat.text;

    final Widget pair;
    if (structured) {
      pair = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _PickVoice(
                    name: yourName,
                    role: AvatarRole.you,
                    text: yourText,
                    reaction: myReaction,
                  ),
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: _PickVoice(
                    name: partnerName,
                    role: AvatarRole.partner,
                    text: partnerText,
                    reaction: partnerReaction,
                  ),
                ),
              ],
            ),
          ),
          if (same != null) ...[
            const SizedBox(height: AtchaSpace.md),
            AgreeLine(same: same!),
          ],
        ],
      );
    } else {
      pair = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TextVoice(
            name: yourName,
            label: l10n.you,
            role: AvatarRole.you,
            text: yourText,
            maxLines: maxLines,
            reaction: myReaction,
          ),
          const SizedBox(height: AtchaSpace.lg),
          Container(
            padding: const EdgeInsetsDirectional.only(start: AtchaSpace.lg),

            decoration: BoxDecoration(
              border: BorderDirectional(
                start: BorderSide(
                  color: colors.roseDeep.withValues(alpha: 0.5),
                  width: AtchaSpace.xxs,
                ),
              ),
            ),
            child: _TextVoice(
              name: partnerName,
              label: partnerName,
              role: AvatarRole.partner,
              text: partnerText,
              maxLines: maxLines,
              reaction: partnerReaction,
            ),
          ),
        ],
      );
    }

    final note = partnerNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        pair,
        if (note != null && note.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.lg),
          Container(
            padding: const EdgeInsets.all(AtchaSpace.md),
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.smAll,
              color: colors.roseDeep.withValues(alpha: 0.07),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  AtchaIcons.letter,
                  size: AtchaIcons.scaled(context, AtchaIcons.sizeSmall),
                  color: colors.roseDeep,
                ),
                const SizedBox(width: AtchaSpace.sm),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '$partnerName  ',
                          style: type.footnote.copyWith(
                            color: colors.roseDeep,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(text: note),
                      ],
                    ),
                    style: type.footnote.copyWith(color: colors.onPaper),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Agree / differ, said once and gently: sage when you landed on the same
/// thing, terracotta when you didn't. Ink-darkened so it reads on paper.
class AgreeLine extends StatelessWidget {
  const AgreeLine({super.key, required this.same});

  final bool same;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final base = same ? colors.sage : colors.terracotta;
    final ink = context.onPaper
        ? Color.lerp(base, colors.onPaper, 0.55)!
        : base;
    // A soft tinted pill, not a control: a check when you landed together,
    // a sparkle when you didn't (a difference is something to talk about).
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AtchaSpace.md,
          vertical: AtchaSpace.xs + 2,
        ),
        decoration: BoxDecoration(
          color: base.withValues(alpha: context.onPaper ? 0.16 : 0.14),
          borderRadius: AtchaRadius.pillAll,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              same ? AtchaIcons.checkFill : AtchaIcons.sparkleFill,
              size: AtchaIcons.sizeSmall,
              color: ink,
            ),
            const SizedBox(width: AtchaSpace.xs + 2),
            Flexible(
              child: Text(
                same ? l10n.voicesSame : l10n.voicesDiffer,
                style: context.type.footnote.copyWith(
                  color: ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PickVoice extends StatelessWidget {
  const _PickVoice({
    required this.name,
    required this.role,
    required this.text,
    this.reaction,
  });

  final String name;
  final AvatarRole role;
  final String text;
  final AtchaReaction? reaction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final partner = role == AvatarRole.partner;
    return Container(
      padding: const EdgeInsets.all(AtchaSpace.md),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.mdAll,
        color: partner
            ? colors.roseDeep.withValues(alpha: 0.08)
            : colors.onPaper.withValues(alpha: 0.05),
        border: Border.all(
          color: partner
              ? colors.roseDeep.withValues(alpha: 0.22)
              : colors.paperBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initial: name, role: role, size: AtchaSpace.xl),
              const Spacer(),
              if (reaction != null) _ReactionMark(reaction: reaction!),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            text,
            style: context.type.bodyStrong.copyWith(color: colors.onPaper),
          ),
        ],
      ),
    );
  }
}

class _TextVoice extends StatelessWidget {
  const _TextVoice({
    required this.name,
    required this.label,
    required this.role,
    required this.text,
    required this.maxLines,
    this.reaction,
  });

  final String name;
  final String label;
  final AvatarRole role;
  final String text;
  final int? maxLines;
  final AtchaReaction? reaction;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Avatar(initial: name, role: role, size: AtchaSpace.xl),
              const SizedBox(width: AtchaSpace.sm),
              Expanded(
                child: Text(
                  label,
                  style: type.caption.copyWith(
                    color: role == AvatarRole.partner
                        ? colors.roseDeep
                        : colors.onPaperSecondary,
                  ),
                ),
              ),
              if (reaction != null) _ReactionMark(reaction: reaction!),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            text,
            maxLines: maxLines,
            // Ellipsis without maxLines would clip to one line: the full
            // answer is the point of the reveal.
            overflow: maxLines == null ? null : TextOverflow.ellipsis,
            style: type.callout.copyWith(color: colors.onPaper),
          ),
        ],
      ),
    );
  }
}

/// The reaction someone left, as a small still object beside their voice.
class _ReactionMark extends StatelessWidget {
  const _ReactionMark({required this.reaction});

  final AtchaReaction reaction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: reaction.label(context),
      child: ArtObject(
        AtchaObject.forReaction(reaction.apiValue),
        size: AtchaSpace.x2l,
        glow: false,
        shadow: false,
        objectScale: 0.8,
        tilt: 0,
      ).atchaPop(),
    );
  }
}

/// The brand's two circles as a tiny glyph: overlapping when you landed on
/// the same thing, apart when you didn't.
class LensGlyph extends StatelessWidget {
  const LensGlyph({super.key, required this.together, required this.color});

  final bool together;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final h = AtchaIcons.scaled(context, AtchaIcons.sizeSmall);
    return CustomPaint(
      size: Size(h * 1.7, h),
      painter: _LensPainter(together: together, color: color),
    );
  }
}

class _LensPainter extends CustomPainter {
  const _LensPainter({required this.together, required this.color});

  final bool together;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.42;
    final cy = size.height / 2;
    final gap = together ? r * 0.9 : r * 2.3;
    final mid = size.width / 2;
    final a = Offset(mid - gap / 2, cy);
    final b = Offset(mid + gap / 2, cy);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.height * 0.11;
    canvas.drawCircle(a, r, Paint()..color = color.withValues(alpha: 0.85));
    canvas.drawCircle(b, r, stroke);
  }

  @override
  bool shouldRepaint(_LensPainter old) =>
      old.together != together || old.color != color;
}
