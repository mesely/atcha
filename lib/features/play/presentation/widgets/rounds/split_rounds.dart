import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../question/domain/activity_item.dart';
import 'round_turn.dart';

/// Would You Rather: two opposed halves, ivory paper above and the family's
/// deep champagne below, with a "ya da" medallion on the seam. Choosing
/// lights the side you took and lets the other recede.
class WouldYouRatherComposer extends StatelessWidget {
  const WouldYouRatherComposer({super.key, required this.turn});

  final RoundTurn turn;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final options = turn.item.options;
    final picked = turn.choice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          turn.prompt(context),
          textAlign: TextAlign.center,
          style: type.title2.copyWith(color: colors.textPrimary),
          textScaler: AtchaType.displayScaler(context),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, option) in options.take(2).indexed) ...[
                  if (i == 1) const SizedBox(height: AtchaSpace.md),
                  _WyrHalf(
                    turn: turn,
                    option: option,
                    index: i,
                    light: i == 0,
                    selected: picked == option.id,
                    dimmed: picked != null && picked != option.id,
                    medallion: i == 1,
                  ),
                ],
              ],
            ),
            // The balance, weighing the two, perched on the first card.
            Positioned(
              top: -AtchaSpace.x2l,
              right: -AtchaSpace.md,
              child: IgnorePointer(
                child: ArtObject(
                  turn.look.object,
                  size: 80,
                  tilt: 10,
                  glowColor: turn.look.world(context).ink,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _WyrHalf extends StatelessWidget {
  const _WyrHalf({
    required this.turn,
    required this.option,
    required this.index,
    required this.light,
    required this.selected,
    required this.dimmed,
    required this.medallion,
  });

  final RoundTurn turn;
  final ItemOption option;
  final int index;
  final bool light;
  final bool selected;
  final bool dimmed;
  final bool medallion;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final world = turn.look.world(context);
    final champagne = world.ink;
    final label = turn.optionLabel(context, option);

    Widget face(AtchaPressState state) {
      final card = AnimatedContainer(
        duration: motion.slow,
        curve: motion.snapCurve,
        width: double.infinity,
        alignment: Alignment.center,
        constraints: const BoxConstraints(minHeight: 184),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.xl,
          AtchaSpace.xl,
          AtchaSpace.xl,
          AtchaSpace.xl,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: light
                ? [colors.paperHighlight, colors.paper]
                : [
                    Color.lerp(world.deep, champagne, selected ? 0.22 : 0.08)!,
                    colors.backgroundPrimary,
                  ],
          ),
          border: Border.all(
            color: selected
                ? champagne
                : light
                ? colors.paperBorder
                : champagne.withValues(alpha: 0.28),
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            ...light ? colors.paperShadow : colors.floatingShadow,
            if (selected) ...colors.glowShadow(champagne, strength: 1.2),
          ],
        ),
        child: HeroScope(
          inverse: light,
          child: Builder(
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: type.title2.copyWith(color: context.ink),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ],
            ),
          ),
        ),
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          card,
          Positioned(
            top: AtchaSpace.md,
            right: AtchaSpace.md,
            child: AnimatedScale(
              duration: motion.slow,
              curve: motion.snapCurve,
              scale: selected ? 1 : 0,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: champagne,
                ),
                child: Icon(
                  AtchaIcons.check,
                  size: AtchaIcons.sizeSmall,
                  color: colors.onFamilyInk,
                ),
              ),
            ),
          ),
        ],
      );
    }

    final half = AnimatedOpacity(
      duration: motion.slow,
      opacity: dimmed ? 0.42 : 1,
      child: AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1.03 : (dimmed ? 0.94 : 1),
        child: Transform.rotate(
          angle: light ? -0.012 : 0.012,
          child: AtchaPressable(
            onPressed: () => turn.onChanged(ChoiceAnswer(option.id)),
            selected: selected,
            inMutuallyExclusiveGroup: true,
            selectionHaptic: true,
            semanticLabel: label,
            excludeChildSemantics: true,
            borderRadius: AtchaRadius.lgAll,
            pressScale: motion.pressScaleSubtle,
            builder: (context, state) => face(state),
          ),
        ),
      ),
    );
    if (!medallion) return half;
    // The seam belongs to neither side: it stays lit whichever recedes.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        half,
        Positioned(
          top: -AtchaSpace.md / 2 - 30,
          left: 0,
          right: 0,
          child: Center(child: _OrMedallion(color: champagne)),
        ),
      ],
    );
  }
}

/// The seam between two halves: "ya da" in a medallion.
class _OrMedallion extends StatelessWidget {
  const _OrMedallion({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: 60,
        height: 60,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.backgroundPrimary,
          border: Border.all(color: color, width: 1.5),
          boxShadow: colors.floatingShadow,
        ),
        child: Text(
          context.l10n.roundOr,
          style: context.type.subhead.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

/// This or That: quick-fire. The screen splits in two; tap a half (or
/// swipe toward it) and the round moves on by itself a beat later. A
/// second tap in that beat changes your mind. With a screen reader the
/// beat waits for the send button instead ([RoundTurn.onCommit] null).
class ThisOrThatComposer extends StatefulWidget {
  const ThisOrThatComposer({super.key, required this.turn});

  final RoundTurn turn;

  /// How long a pick stays changeable before it is sent.
  static const commitDelay = Duration(milliseconds: 750);

  @override
  State<ThisOrThatComposer> createState() => _ThisOrThatComposerState();
}

class _ThisOrThatComposerState extends State<ThisOrThatComposer> {
  Timer? _commit;

  @override
  void dispose() {
    _commit?.cancel();
    super.dispose();
  }

  void _pick(ItemOption option) {
    widget.turn.onChanged(ChoiceAnswer(option.id));
    final commit = widget.turn.onCommit;
    if (commit == null) return;
    _commit?.cancel();
    _commit = Timer(ThisOrThatComposer.commitDelay, () {
      if (mounted) commit();
    });
  }

  @override
  Widget build(BuildContext context) {
    final turn = widget.turn;
    final colors = context.colors;
    final type = context.type;
    final world = turn.look.world(context);
    final options = turn.item.options.take(2).toList();
    final picked = turn.choice;
    final height = (MediaQuery.sizeOf(context).height * 0.42).clamp(
      260.0,
      400.0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DeckPips(index: turn.index, total: turn.total, color: world.ink),
        const SizedBox(height: AtchaSpace.xl),
        Text(
          turn.prompt(context),
          textAlign: TextAlign.center,
          style: type.headline.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        GestureDetector(
          onHorizontalDragEnd: options.length < 2
              ? null
              : (d) {
                  final v = d.primaryVelocity ?? 0;
                  if (v.abs() < 150) return;
                  _pick(v < 0 ? options[0] : options[1]);
                },
          child: SizedBox(
            height: height,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, option) in options.indexed) ...[
                      if (i == 1) const SizedBox(width: AtchaSpace.sm),
                      _TotHalf(
                        turn: turn,
                        option: option,
                        left: i == 0,
                        selected: picked == option.id,
                        dimmed: picked != null && picked != option.id,
                        onPressed: () => _pick(option),
                      ),
                    ],
                  ],
                ),
                IgnorePointer(
                  child: AnimatedOpacity(
                    duration: context.motion.base,
                    opacity: picked == null ? 1 : 0,
                    child: ArtObject(
                      AtchaObject.highVoltage,
                      size: 76,
                      tilt: 8,
                      glowColor: world.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.lg),
        Text(
          turn.onCommit == null
              ? context.l10n.roundTotHintButton
              : context.l10n.roundTotHint,
          textAlign: TextAlign.center,
          style: type.caption.copyWith(color: colors.textTertiary),
        ),
      ],
    );
  }
}

class _TotHalf extends StatelessWidget {
  const _TotHalf({
    required this.turn,
    required this.option,
    required this.left,
    required this.selected,
    required this.dimmed,
    required this.onPressed,
  });

  final RoundTurn turn;
  final ItemOption option;
  final bool left;
  final bool selected;
  final bool dimmed;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final world = turn.look.world(context);
    final apricot = world.ink;
    final label = turn.optionLabel(context, option);
    const big = Radius.circular(AtchaRadius.xl);
    const small = Radius.circular(AtchaRadius.sm);
    final radius = left
        ? const BorderRadius.horizontal(left: big, right: small)
        : const BorderRadius.horizontal(left: small, right: big);
    final warm = left;
    final style = label.characters.length > 12 ? type.title2 : type.title1;

    return Expanded(
      flex: selected ? 13 : (dimmed ? 7 : 10),
      child: AtchaPressable(
        onPressed: onPressed,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        selectionHaptic: true,
        semanticLabel: label,
        excludeChildSemantics: true,
        borderRadius: radius,
        builder: (context, state) => AnimatedContainer(
          duration: motion.slow,
          curve: motion.snapCurve,
          padding: const EdgeInsets.all(AtchaSpace.lg),
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: left ? Alignment.topLeft : Alignment.topRight,
              end: left ? Alignment.bottomRight : Alignment.bottomLeft,
              colors: selected
                  ? [colors.paperHighlight, colors.paper]
                  : warm
                  // The warm option in the family's hue: its ink as light
                  // on a deep world, its pale tile on a light world.
                  ? (colors.isLight
                        ? [Color.lerp(world.deep, apricot, 0.16)!, world.deep]
                        : [apricot, Color.lerp(apricot, colors.wine600, 0.45)!])
                  : colors.raisedGradient.colors,
            ),
            border: warm || selected
                ? null
                : Border.all(color: apricot.withValues(alpha: 0.45)),
            boxShadow: selected
                ? colors.glowShadow(apricot, strength: 1.2)
                : colors.floatingShadow,
          ),
          child: AnimatedOpacity(
            duration: motion.base,
            opacity: dimmed ? 0.5 : 1,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  duration: motion.slow,
                  curve: motion.snapCurve,
                  scale: selected ? 1 : 0,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: apricot,
                    ),
                    child: Icon(
                      AtchaIcons.check,
                      size: AtchaIcons.size,
                      color: colors.onFamilyInk,
                    ),
                  ),
                ),
                const SizedBox(height: AtchaSpace.sm),
                _TotLabel(
                  label: label,
                  shrink: dimmed,
                  style: style.copyWith(
                    color: selected
                        ? colors.onPaper
                        : warm
                        ? (colors.isLight ? apricot : colors.onFamilyInk)
                        : colors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The quick-fire deck: one pip per card, played ones filled.
class _DeckPips extends StatelessWidget {
  const _DeckPips({
    required this.index,
    required this.total,
    required this.color,
  });

  final int index;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 1; i <= total; i++)
            AnimatedContainer(
              duration: motion.slow,
              curve: motion.snapCurve,
              width: i == index ? 22 : 14,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                borderRadius: AtchaRadius.pillAll,
                color: i < index
                    ? color
                    : i == index
                    ? colors.textPrimary
                    : colors.textPrimary.withValues(alpha: 0.16),
              ),
            ),
        ],
      ),
    );
  }
}

/// A half's word. A receding half is narrow: its word shrinks to fit
/// instead of breaking mid-word.
class _TotLabel extends StatelessWidget {
  const _TotLabel({
    required this.label,
    required this.shrink,
    required this.style,
  });

  final String label;
  final bool shrink;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: style,
      textScaler: AtchaType.displayScaler(context),
    );
    if (!shrink) return text;
    return FittedBox(fit: BoxFit.scaleDown, child: text);
  }
}
