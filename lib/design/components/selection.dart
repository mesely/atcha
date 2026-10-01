import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';

/// Filter chip. Unselected is a quiet fill; selected gains a `border.strong`
/// outline and primary text (no fill, so it never competes with the one
/// inverse element on the screen).
class AtchaChip extends StatelessWidget {
  const AtchaChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final fg = selected ? colors.textPrimary : colors.textSecondary;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      selectionHaptic: true,
      borderRadius: AtchaRadius.smAll,
      semanticLabel: label,
      excludeChildSemantics: true,
      builder: (context, state) => Center(
        widthFactor: 1,
        child: AnimatedOpacity(
          duration: motion.fast,
          opacity: state.enabled ? 1 : 0.38,
          child: AnimatedContainer(
            duration: motion.fast,
            curve: motion.fastCurve,
            constraints: const BoxConstraints(minHeight: 40),
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.lg,
              vertical: AtchaSpace.sm,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? colors.backgroundPrimary
                  : (state.highlighted
                        ? Color.alphaBlend(
                            colors.pressOverlay,
                            colors.surfaceSecondary,
                          )
                        : colors.surfaceSecondary),
              borderRadius: AtchaRadius.smAll,
              border: Border.all(
                color: selected ? colors.borderStrong : colors.surfaceSecondary,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AtchaIcons.scaled(context, 16), color: fg),
                  const SizedBox(width: AtchaSpace.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    style: type.bodySmall.copyWith(
                      color: fg,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    ),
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

/// A segment of [SegmentedControl].
@immutable
class Segment<T> {
  const Segment({required this.value, required this.label});

  final T value;
  final String label;
}

/// Pill segmented control with a sliding thumb.
///
/// The selected segment uses the same grammar as a selected [AtchaChip] and
/// [ChoiceOption]: a `border.strong` hairline and a heavier label, on a quiet
/// track. No floating white thumb with a soft border (that is the stock
/// platform look), and no inverse fill (the one inverse element on a screen
/// is its primary action).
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
    final index = segments.indexWhere((s) => s.value == selected);

    return Container(
      padding: const EdgeInsets.all(AtchaSpace.xs),
      decoration: BoxDecoration(
        color: colors.surfaceSecondary,
        borderRadius: AtchaRadius.pillAll,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / segments.length;
          return Stack(
            children: [
              if (index >= 0)
                AnimatedPositioned(
                  duration: motion.base,
                  curve: motion.curve,
                  left: segmentWidth * index,
                  width: segmentWidth,
                  top: 0,
                  bottom: 0,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.backgroundPrimary,
                      borderRadius: AtchaRadius.pillAll,
                      border: Border.all(color: colors.borderStrong),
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
                        builder: (context, state) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AtchaSpace.md,
                            vertical: AtchaSpace.sm,
                          ),
                          child: Center(
                            heightFactor: 1,
                            child: AnimatedDefaultTextStyle(
                              duration: motion.fast,
                              style: type.label.copyWith(
                                color: s.value == selected
                                    ? colors.textPrimary
                                    : (state.highlighted
                                          ? colors.textPrimary
                                          : colors.textSecondary),
                                fontWeight: s.value == selected
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                              ),
                              // Segments share the width equally; at large text a label
                              // shrinks rather than breaking mid-word.
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(s.label, maxLines: 1),
                              ),
                            ),
                          ),
                        ),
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

/// Monochrome switch. Off: hollow track, tertiary knob. On: inverse track,
/// knob in the inverse text color. Shape (fill) carries the state, not hue.
class AtchaSwitch extends StatelessWidget {
  const AtchaSwitch({super.key, required this.value});

  final bool value;

  static const double _width = 44;
  static const double _height = 26;
  static const double _knob = 18;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return AnimatedContainer(
      duration: motion.base,
      curve: motion.curve,
      width: _width,
      height: _height,
      padding: const EdgeInsets.all((_height - _knob) / 2 - 1),
      decoration: BoxDecoration(
        color: value ? colors.surfaceInverse : null,
        borderRadius: AtchaRadius.pillAll,
        border: Border.all(
          color: value ? colors.surfaceInverse : colors.textTertiary,
        ),
      ),
      child: AnimatedAlign(
        duration: motion.base,
        curve: motion.curve,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: _knob,
          height: _knob,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: value ? colors.textOnInverse : colors.textTertiary,
          ),
        ),
      ),
    );
  }
}
