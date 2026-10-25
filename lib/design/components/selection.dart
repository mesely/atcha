import 'package:flutter/material.dart';

import '../icons.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// Filter pill. Unselected: a faint veil with a hairline. Selected: ivory
/// (the paper material) with wine ink, its icon switching to the fill
/// style. Paper-aware.
class AtchaChip extends StatelessWidget {
  const AtchaChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;

  /// Leading icon (regular; fill when selected).
  final IconData? icon;

  /// Optional trailing count ("Anılar 12").
  final int? count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final selectedFill = onPaper ? colors.paperSelection : colors.selectedFill;
    final selectedInk = onPaper ? colors.onPaperSelection : colors.onSelected;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      selectionHaptic: true,
      borderRadius: AtchaRadius.pillAll,
      semanticLabel: count == null ? label : '$label, $count',
      excludeChildSemantics: true,
      focusRingColor: onPaper ? colors.onPaper : null,
      builder: (context, state) {
        final fg = !state.enabled
            ? ink.withValues(alpha: 0.38)
            : (selected ? selectedInk : context.inkSecondary);
        return Center(
          widthFactor: 1,
          child: AnimatedContainer(
            duration: motion.base,
            curve: motion.snapCurve,
            constraints: const BoxConstraints(minHeight: 40),
            padding: EdgeInsets.fromLTRB(
              icon == null ? AtchaSpace.lg : AtchaSpace.md,
              AtchaSpace.sm,
              AtchaSpace.lg,
              AtchaSpace.sm,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? selectedFill
                  : context.veil(state.highlighted ? 0.15 : 0.095),
              borderRadius: AtchaRadius.pillAll,
              border: Border.all(
                color: selected
                    ? selectedFill
                    : (onPaper ? colors.paperBorder : colors.glassBorder),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(
                    selected ? AtchaIcons.fillOf(icon!) : icon,
                    size: AtchaIcons.scaled(context, 16),
                    color: fg,
                  ),
                  const SizedBox(width: AtchaSpace.xs + 2),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.subhead.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: AtchaSpace.xs + 2),
                  Text(
                    '$count',
                    style: type
                        .tabular(type.subhead)
                        .copyWith(color: fg.withValues(alpha: 0.6)),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A segment of [SegmentedControl].
@immutable
class Segment<T> {
  const Segment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// Pill segmented control. The thumb is a lit veil that snaps between
/// segments on a spring; the selected label is ivory 600, the rest
/// secondary 500. On paper the thumb is a raised paper chip.
class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<Segment<T>> segments;
  final T selected;
  final ValueChanged<T>? onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final index = segments.indexWhere((s) => s.value == selected);

    return Container(
      padding: const EdgeInsets.all(AtchaSpace.xs),
      decoration: BoxDecoration(
        color: context.veil(onPaper ? 0.06 : 0.07),
        borderRadius: AtchaRadius.pillAll,
        border: Border.all(
          color: onPaper ? colors.paperBorder : colors.glassBorder,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / segments.length;
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositioned(
                  duration: motion.slow,
                  curve: motion.snapCurve,
                  left: segmentWidth * index,
                  width: segmentWidth,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AtchaRadius.pillAll,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: onPaper
                            ? [colors.paperHighlight, colors.paperHighlight]
                            : [context.veil(0.2), context.veil(0.13)],
                      ),
                      border: Border.all(
                        color: onPaper
                            ? colors.paperBorder
                            : colors.textPrimary.withValues(alpha: 0.12),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: colors.shade(onPaper ? 0.12 : 0.35),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                  ),
                ),
              Row(
                children: [
                  for (final s in segments)
                    Expanded(
                      child: AtchaPressable(
                        onPressed: onChanged == null
                            ? null
                            : () => onChanged!(s.value),
                        selected: s.value == selected,
                        inMutuallyExclusiveGroup: true,
                        selectionHaptic: true,
                        scaleOnPress: false,
                        borderRadius: AtchaRadius.pillAll,
                        semanticLabel: s.label,
                        excludeChildSemantics: true,
                        minSize: const Size(AtchaSpace.minTarget, 40),
                        builder: (context, state) {
                          final on = s.value == selected;
                          final fg = on || state.highlighted
                              ? ink
                              : context.inkSecondary;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AtchaSpace.md,
                              vertical: AtchaSpace.sm,
                            ),
                            child: Center(
                              heightFactor: 1,
                              // Segments share the width equally; at large
                              // text a label shrinks rather than breaking.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (s.icon != null) ...[
                                      Icon(
                                        on
                                            ? AtchaIcons.fillOf(s.icon!)
                                            : s.icon,
                                        size: 16,
                                        color: fg,
                                      ),
                                      const SizedBox(width: AtchaSpace.xs + 2),
                                    ],
                                    AnimatedDefaultTextStyle(
                                      duration: motion.fast,
                                      style: type.buttonSmall.copyWith(
                                        color: fg,
                                        fontWeight: on
                                            ? FontWeight.w600
                                            : FontWeight.w500,
                                      ),
                                      child: Text(s.label, maxLines: 1),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The ATCHA switch: no Material. Off: a faint track, an ivory knob. On:
/// a rose track; the knob springs across. Shape and position carry the
/// state as well as hue. Visual only: wrap it in a pressable row
/// ([AtchaSwitchTile]) or pass [onChanged] to make it its own target.
class AtchaSwitch extends StatelessWidget {
  const AtchaSwitch({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
  });

  final bool value;

  /// Makes the switch itself tappable (with a 48 dp target).
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  static const double _width = 50;
  static const double _height = 30;
  static const double _knob = 24;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final onColor = onPaper ? colors.roseDeep : colors.rose;
    final track = AnimatedContainer(
      duration: motion.base,
      curve: motion.curve,
      width: _width,
      height: _height,
      padding: const EdgeInsets.all((_height - _knob) / 2),
      decoration: BoxDecoration(
        color: value
            ? onColor
            : context.ink.withValues(alpha: onPaper ? 0.1 : 0.14),
        borderRadius: AtchaRadius.pillAll,
      ),
      child: AnimatedAlign(
        duration: motion.slow,
        curve: motion.snapCurve,
        alignment: value
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: Container(
          width: _knob,
          height: _knob,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.paperHighlight,
            boxShadow: [
              BoxShadow(
                color: colors.shade(0.35),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
        ),
      ),
    );
    if (onChanged == null) return track;
    return AtchaPressable(
      onPressed: () => onChanged!(!value),
      toggled: value,
      selectionHaptic: true,
      scaleOnPress: false,
      borderRadius: AtchaRadius.pillAll,
      semanticLabel: semanticLabel,
      builder: (context, state) => Center(widthFactor: 1, child: track),
    );
  }
}

/// A rounded-square check. Off: a hairline box. On: rose fill and a check
/// that pops in on a spring. [onChanged] null renders it display-only.
class AtchaCheckbox extends StatelessWidget {
  const AtchaCheckbox({
    super.key,
    required this.value,
    this.onChanged,
    this.semanticLabel,
  });

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final mark = _CheckMark(selected: value, round: false);
    if (onChanged == null) return mark;
    return AtchaPressable(
      onPressed: () => onChanged!(!value),
      toggled: value,
      selectionHaptic: true,
      borderRadius: AtchaRadius.xsAll,
      semanticLabel: semanticLabel,
      builder: (context, state) => Center(widthFactor: 1, child: mark),
    );
  }
}

/// A radio dot. Off: a hairline ring. On: a rose ring with a springy core.
class AtchaRadio extends StatelessWidget {
  const AtchaRadio({
    super.key,
    required this.selected,
    this.onPressed,
    this.semanticLabel,
  });

  final bool selected;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final on = context.onPaper ? colors.roseDeep : colors.rose;
    final dot = AnimatedContainer(
      duration: motion.fast,
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? on : context.inkTertiary,
          width: selected ? 2 : 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedScale(
        duration: motion.slow,
        curve: motion.snapCurve,
        scale: selected ? 1 : 0,
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: on),
        ),
      ),
    );
    if (onPressed == null) return dot;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      borderRadius: AtchaRadius.pillAll,
      semanticLabel: semanticLabel,
      builder: (context, state) => Center(widthFactor: 1, child: dot),
    );
  }
}

/// The check badge shared by checkboxes and answer tiles: hollow when off,
/// filled with a check that pops in when on.
class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.selected, required this.round});

  final bool selected;
  final bool round;

  static const double size = 24;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final fill = onPaper ? colors.paperSelection : colors.rose;
    final glyph = onPaper
        ? colors.onPaperSelection
        : colors.isLight
        ? colors.onRose
        : colors.onSelected;
    final radius = round
        ? AtchaRadius.pillAll
        : BorderRadius.circular(size * 0.3);
    return AnimatedContainer(
      duration: motion.base,
      curve: motion.curve,
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        color: selected ? fill : Colors.transparent,
        border: Border.all(
          color: selected ? fill : context.inkTertiary,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: AnimatedScale(
        duration: motion.slow,
        curve: motion.reduced ? Curves.linear : AtchaMotion.pop,
        scale: selected ? 1 : 0,
        child: AnimatedRotation(
          duration: motion.slow,
          curve: motion.snapCurve,
          turns: selected ? 0 : -0.12,
          child: Icon(AtchaIcons.check, size: size * 0.62, color: glyph),
        ),
      ),
    );
  }
}

/// A large answer option: the tile you tap to answer a game item.
///
/// Unselected: a veil with a hairline. Selected: it becomes paper (ivory,
/// wine ink) with a spring, and the round badge morphs into a check. On
/// paper the selected tile turns wine. [leading] takes an emoji, a letter
/// or an icon; [detail] a quiet second line.
class AnswerOptionTile extends StatelessWidget {
  const AnswerOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.detail,
    this.leading,
    this.showCheck = true,
    this.accent,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final String? detail;
  final Widget? leading;

  /// The trailing badge (hollow → check).
  final bool showCheck;

  /// Tints the unselected hairline and the selected glow (a family world's
  /// ink).
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final selectedFill = onPaper ? colors.paperSelection : colors.selectedFill;
    final selectedInk = onPaper ? colors.onPaperSelection : colors.onSelected;
    final selectedInkSecondary = onPaper
        ? colors.paperSelectionSecondary
        : colors.onPaperSecondary;

    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: detail == null ? label : '$label. $detail',
      excludeChildSemantics: true,
      focusRingColor: onPaper ? colors.onPaper : null,
      minSize: const Size(double.infinity, AtchaSpace.buttonHeight),
      builder: (context, state) {
        final fg = selected ? selectedInk : ink;
        return AnimatedOpacity(
          duration: motion.fast,
          opacity: state.enabled || selected ? 1 : 0.45,
          child: AnimatedContainer(
            duration: motion.slow,
            curve: motion.snapCurve,
            constraints: const BoxConstraints(
              minHeight: AtchaSpace.buttonHeight + AtchaSpace.sm,
            ),
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.lg + 2,
              vertical: AtchaSpace.md + 2,
            ),
            decoration: BoxDecoration(
              // GÜNEŞ: unpicked options are lit ivory on the cream world,
              // not a brown wash; the dark theme keeps its veil.
              color: selected
                  ? selectedFill
                  : colors.isLight && !onPaper
                  ? colors.paperHighlight.withValues(
                      alpha: state.highlighted ? 0.95 : 0.78,
                    )
                  : ink.withValues(
                      alpha: onPaper
                          ? (state.highlighted ? 0.07 : 0.035)
                          : (state.highlighted ? 0.1 : 0.055),
                    ),
              borderRadius: AtchaRadius.mdAll,
              border: Border.all(
                color: selected
                    ? selectedFill
                    : (accent?.withValues(
                            alpha: colors.isLight && !onPaper ? 0.2 : 0.35,
                          ) ??
                          (onPaper ? colors.paperBorder : colors.glassBorder)),
              ),
              // Always the same shadow list, only the color changes: the
              // snap curve overshoots, and lerping a shadow to or from null
              // would pass through a negative blur radius.
              boxShadow: [
                for (final glow in colors.glowShadow(
                  accent ?? colors.paperHighlight,
                  strength: 0.5,
                ))
                  BoxShadow(
                    color: selected && !onPaper
                        ? glow.color
                        : glow.color.withValues(alpha: 0),
                    offset: glow.offset,
                    blurRadius: glow.blurRadius,
                    spreadRadius: glow.spreadRadius,
                  ),
              ],
            ),
            child: Row(
              children: [
                if (leading != null) ...[
                  IconTheme.merge(
                    data: IconThemeData(color: fg, size: 22),
                    child: DefaultTextStyle.merge(
                      style: type.title3.copyWith(color: fg),
                      child: leading!,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.md + 2),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: motion.fast,
                        style: type.body.copyWith(
                          color: fg,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                        child: Text(label),
                      ),
                      if (detail != null)
                        Text(
                          detail!,
                          style: type.subhead.copyWith(
                            color: selected
                                ? selectedInkSecondary
                                : context.inkTertiary,
                          ),
                        ),
                    ],
                  ),
                ),
                if (showCheck) ...[
                  const SizedBox(width: AtchaSpace.md),
                  // The badge sits on the tile's own material: paper when
                  // a wine tile is selected, wine when a paper tile is.
                  HeroScope(
                    inverse: selected ? !onPaper : onPaper,
                    child: _CheckMark(selected: selected, round: true),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
