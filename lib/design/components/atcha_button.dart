import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'cards.dart';
import 'pressable.dart';

enum AtchaButtonVariant {
  /// Filled inverse pill. One per screen.
  primary,

  /// Hairline outline.
  secondary,

  /// Text only.
  tertiary,

  /// Error-colored outline and text. Never a filled red block.
  destructive,
}

/// Pill button. 56 dp, full width by default (except [AtchaButtonVariant.tertiary]).
///
/// States: default, pressed (0.98 + tint), focused (ring), disabled (38 %),
/// loading (spinner replaces the label, width kept, taps ignored).
class AtchaButton extends StatelessWidget {
  const AtchaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AtchaButtonVariant.primary,
    this.icon,
    this.loading = false,
    bool? expand,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
  }) : expand = expand ?? variant != AtchaButtonVariant.tertiary;

  const AtchaButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
  }) : variant = AtchaButtonVariant.primary;

  const AtchaButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
  }) : variant = AtchaButtonVariant.secondary;

  const AtchaButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
  }) : variant = AtchaButtonVariant.tertiary;

  const AtchaButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
  }) : variant = AtchaButtonVariant.destructive;

  final String label;
  final VoidCallback? onPressed;
  final AtchaButtonVariant variant;
  final IconData? icon;
  final bool loading;
  final bool expand;

  /// 48 dp instead of 56 dp, for inline actions inside cards.
  final bool compact;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final enabled = onPressed != null;
    final height = compact ? AtchaSpace.minTarget : AtchaSpace.buttonHeight;

    // On the inverse hero card the palette flips: the primary becomes a
    // light pill so it still reads as the one filled action.
    final onInverse = HeroScope.isInverse(context);
    final ink = onInverse ? colors.textOnInverse : colors.textPrimary;
    final paper = onInverse ? colors.surfaceInverse : colors.textOnInverse;
    final (
      Color fill,
      Color fg,
      Color? outline,
      Color tint,
    ) = switch (variant) {
      AtchaButtonVariant.primary => (
        ink,
        paper,
        null,
        onInverse ? colors.pressOverlay : colors.pressOverlayOnInverse,
      ),
      AtchaButtonVariant.secondary => (
        Colors.transparent,
        ink,
        ink,
        onInverse ? colors.pressOverlayOnInverse : colors.pressOverlay,
      ),
      AtchaButtonVariant.tertiary => (
        Colors.transparent,
        ink,
        null,
        onInverse ? colors.pressOverlayOnInverse : colors.pressOverlay,
      ),
      AtchaButtonVariant.destructive => (
        Colors.transparent,
        colors.error,
        colors.error,
        colors.error.withValues(alpha: 0.08),
      ),
    };

    final labelStyle = type.label.copyWith(color: fg);
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AtchaIcons.scaled(context, 18), color: fg),
          const SizedBox(width: AtchaSpace.sm),
        ],
        Flexible(
          child: Text(
            label,
            style: labelStyle,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    return AtchaPressable(
      onPressed: enabled && !loading ? onPressed : null,
      focusNode: focusNode,
      autofocus: autofocus,
      borderRadius: AtchaRadius.pillAll,
      semanticLabel: label,
      semanticValue: loading ? context.l10n.commonLoading : null,
      excludeChildSemantics: true,
      minSize: Size(expand ? double.infinity : AtchaSpace.minTarget, height),
      builder: (context, state) {
        final background = state.pressed
            ? Color.alphaBlend(tint, fill)
            : (state.hovered
                  ? Color.alphaBlend(tint.withValues(alpha: tint.a / 2), fill)
                  : fill);
        return AnimatedOpacity(
          opacity: enabled || loading ? 1 : 0.38,
          duration: motion.fast,
          child: AnimatedContainer(
            duration: motion.fast,
            curve: motion.fastCurve,
            constraints: BoxConstraints(minHeight: height),
            padding: EdgeInsets.symmetric(
              horizontal: variant == AtchaButtonVariant.tertiary
                  ? AtchaSpace.md
                  : AtchaSpace.xl,
              vertical: AtchaSpace.md,
            ),
            decoration: BoxDecoration(
              color: background,
              borderRadius: AtchaRadius.pillAll,
              border: outline == null ? null : Border.all(color: outline),
            ),
            // heightFactor 1: centred within the 56 dp minimum, but never
            // taller than its label in a loose parent (Center, Expanded).
            child: Align(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Visibility.maintain(visible: !loading, child: content),
                  if (loading) _InlineSpinner(color: fg),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InlineSpinner extends StatelessWidget {
  const _InlineSpinner({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final reduced = context.motion.reduced;
    return SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(
        // Reduced motion: a static three-quarter ring still reads as busy.
        value: reduced ? 0.75 : null,
        strokeWidth: 1.5,
        backgroundColor: color.withValues(alpha: 0.24),
        strokeCap: StrokeCap.round,
        color: color,
      ),
    );
  }
}
