import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../art/atcha_state_motif.dart';
import '../icons.dart';
import '../motion.dart';
import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';
import 'surfaces.dart';

enum AtchaButtonVariant {
  /// The one main action: an ivory pill with wine ink (on paper, a wine
  /// pill with ivory ink). One per screen.
  primary,

  /// Glass: a faint ivory veil with a hairline edge.
  secondary,

  /// Text only.
  tertiary,

  /// Restrained: terracotta ink on a veil, never a filled red block.
  destructive,

  /// Champagne, for premium only (the paywall's purchase action).
  premium,
}

/// Pill button. 56 dp (44 dp [compact]), full width by default (except
/// [AtchaButtonVariant.tertiary]).
///
/// **Why ivory for primary:** on deep wine the ivory pill is the highest
/// contrast surface on the screen (17:1 ink), it reads as the same material
/// as the paper card it acts on, and it leaves rose free to mean "partner"
/// and champagne to mean "premium". A rose pill would compete with both.
///
/// States: pressed (sinks to 0.97, springs back), focused (ring), disabled
/// (a muted veil, label at 45 %), loading (a fine spinner replaces the
/// label, width kept, taps ignored).
class AtchaButton extends StatelessWidget {
  const AtchaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AtchaButtonVariant.primary,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    bool? expand,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
    this.haptic = AtchaHaptic.none,
  }) : expand = expand ?? variant != AtchaButtonVariant.tertiary;

  const AtchaButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
    this.haptic = AtchaHaptic.none,
  }) : variant = AtchaButtonVariant.primary;

  const AtchaButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
    this.haptic = AtchaHaptic.none,
  }) : variant = AtchaButtonVariant.secondary;

  const AtchaButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = false,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
    this.haptic = AtchaHaptic.none,
  }) : variant = AtchaButtonVariant.tertiary;

  const AtchaButton.destructive({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
    this.haptic = AtchaHaptic.none,
  }) : variant = AtchaButtonVariant.destructive;

  const AtchaButton.premium({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.expand = true,
    this.compact = false,
    this.focusNode,
    this.autofocus = false,
    this.haptic = AtchaHaptic.light,
  }) : variant = AtchaButtonVariant.premium;

  final String label;
  final VoidCallback? onPressed;
  final AtchaButtonVariant variant;

  /// Leading icon (regular weight).
  final IconData? icon;

  /// Trailing icon, e.g. [AtchaIcons.forward] on a "continue".
  final IconData? trailingIcon;
  final bool loading;
  final bool expand;

  /// 44 dp instead of 56 dp, for inline actions inside cards.
  final bool compact;
  final FocusNode? focusNode;
  final bool autofocus;

  /// Haptic on press. Screens usually play their own submit haptic, so the
  /// default is none (premium: light).
  final AtchaHaptic haptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final motion = context.motion;
    final enabled = onPressed != null;
    final onPaper = context.onPaper;
    final height = compact
        ? AtchaSpace.buttonHeightCompact
        : AtchaSpace.buttonHeight;
    final skin = _ButtonSkin.of(colors, variant, onPaper: onPaper);

    final labelStyle = (compact ? type.buttonSmall : type.button);

    Widget content(Color fg) => Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(
            icon,
            size: AtchaIcons.scaled(context, compact ? 16 : 18),
            color: fg,
          ),
          const SizedBox(width: AtchaSpace.sm),
        ],
        Flexible(
          child: Text(
            label,
            style: labelStyle.copyWith(color: fg),
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: AtchaSpace.sm),
          Icon(
            trailingIcon,
            size: AtchaIcons.scaled(context, compact ? 16 : 18),
            color: fg,
          ),
        ],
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
      haptic: haptic,
      focusRingColor: onPaper ? colors.onPaper : null,
      // A compact pill looks 44 dp tall but is touched in a 48 dp box.
      minSize: Size(
        expand ? double.infinity : AtchaSpace.minTarget,
        math.max(height, AtchaSpace.minTarget),
      ),
      builder: (context, state) {
        final live = enabled || loading;
        final fg = live ? skin.foreground : skin.disabledForeground;
        final overlay = state.pressed
            ? skin.pressTint
            : (state.hovered
                  ? skin.pressTint.withValues(alpha: skin.pressTint.a / 2)
                  : null);
        return Align(
          widthFactor: expand ? null : 1,
          heightFactor: 1,
          child: AnimatedContainer(
            duration: motion.fast,
            curve: motion.fastCurve,
            constraints: BoxConstraints(minHeight: height),
            padding: EdgeInsets.symmetric(
              horizontal: variant == AtchaButtonVariant.tertiary
                  ? AtchaSpace.md
                  : (compact ? AtchaSpace.lg : AtchaSpace.xl),
              vertical: AtchaSpace.sm,
            ),
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.pillAll,
              color: live ? skin.fill : skin.disabledFill,
              gradient: live ? skin.gradient : null,
              border: switch (live ? skin.border : skin.disabledBorder) {
                final color? => Border.all(color: color),
                null => null,
              },
              boxShadow: live && !compact ? skin.shadow : null,
            ),
            foregroundDecoration: overlay == null
                ? null
                : BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    color: overlay,
                  ),
            // heightFactor 1: centred within the minimum height, but never
            // taller than its label in a loose parent (Center, Expanded).
            child: Align(
              widthFactor: expand ? null : 1,
              heightFactor: 1,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Visibility.maintain(visible: !loading, child: content(fg)),
                  if (loading) AtchaSpinner(color: skin.foreground),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Resolved colors of a button variant on wine or on paper.
class _ButtonSkin {
  const _ButtonSkin({
    required this.foreground,
    required this.pressTint,
    required this.disabledFill,
    required this.disabledForeground,
    this.disabledBorder,
    this.fill,
    this.gradient,
    this.border,
    this.shadow,
  });

  final Color foreground;
  final Color? fill;
  final Gradient? gradient;
  final Color? border;
  final List<BoxShadow>? shadow;
  final Color pressTint;
  final Color disabledFill;
  final Color disabledForeground;
  final Color? disabledBorder;

  static _ButtonSkin of(
    AtchaColors c,
    AtchaButtonVariant variant, {
    required bool onPaper,
  }) {
    final ink = onPaper ? c.onPaper : c.textPrimary;
    // Milky white on a light world, a breath of ink elsewhere (see
    // `BuildContext.veil`).
    Color veilOf(double alpha) => !onPaper && c.isLight
        ? c.paperHighlight.withValues(
            alpha: (0.42 + alpha * 3.2).clamp(0, 0.92),
          )
        : ink.withValues(alpha: alpha);
    final veil = veilOf(onPaper ? 0.06 : 0.08);
    final disabledFill = veilOf(onPaper ? 0.07 : 0.1);
    final disabledFg = ink.withValues(alpha: 0.42);
    switch (variant) {
      case AtchaButtonVariant.primary:
        if (onPaper) {
          return _ButtonSkin(
            foreground: c.isLight ? c.onPaper : c.paperHighlight,
            gradient: c.isLight ? c.actionGradient : c.inkGradient,
            shadow: [
              BoxShadow(
                color: c.ink.withValues(alpha: 0.32),
                blurRadius: 16,
                spreadRadius: -6,
                offset: const Offset(0, 8),
              ),
            ],
            pressTint: c.textPrimary.withValues(alpha: 0.1),
            disabledFill: disabledFill,
            disabledForeground: disabledFg,
          );
        }
        // The main action on the world: a lit gradient (blush-lit ivory
        // in red, deep amber in yellow) with a warm halo.
        return _ButtonSkin(
          foreground: c.onAction,
          gradient: c.actionGradient,
          shadow: [
            BoxShadow(
              color: c.shade(0.55),
              blurRadius: 24,
              spreadRadius: -8,
              offset: const Offset(0, 12),
            ),
            ...c.glowShadow(c.isLight ? c.action : c.rose, strength: 0.5),
          ],
          pressTint: c.onAction.withValues(alpha: 0.08),
          disabledFill: disabledFill,
          disabledForeground: disabledFg,
        );
      case AtchaButtonVariant.secondary:
        return _ButtonSkin(
          foreground: ink,
          fill: veil,
          border: onPaper ? c.paperBorder : c.glassBorder,
          pressTint: ink.withValues(alpha: 0.08),
          disabledFill: Colors.transparent,
          disabledForeground: disabledFg,
          disabledBorder: onPaper ? c.paperBorder : c.glassBorder,
        );
      case AtchaButtonVariant.tertiary:
        return _ButtonSkin(
          foreground: ink,
          pressTint: ink.withValues(alpha: 0.08),
          disabledFill: Colors.transparent,
          disabledForeground: disabledFg,
        );
      case AtchaButtonVariant.destructive:
        final danger = onPaper ? c.roseDeep : c.terracotta;
        return _ButtonSkin(
          foreground: danger,
          fill: danger.withValues(alpha: 0.08),
          border: danger.withValues(alpha: 0.32),
          pressTint: danger.withValues(alpha: 0.1),
          disabledFill: danger.withValues(alpha: 0.04),
          disabledForeground: danger.withValues(alpha: 0.45),
          disabledBorder: danger.withValues(alpha: 0.16),
        );
      case AtchaButtonVariant.premium:
        return _ButtonSkin(
          foreground: c.onChampagne,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(c.champagneFill, c.paperHighlight, 0.35)!,
              c.champagneFill,
            ],
          ),
          shadow: c.glowShadow(c.champagneFill, strength: 1.2),
          pressTint: c.onChampagne.withValues(alpha: 0.08),
          disabledFill: disabledFill,
          disabledForeground: disabledFg,
        );
    }
  }
}

/// The busy state of buttons and inline loads: the two circles orbiting
/// each other ([AtchaPairLoader]). A still, overlapped pair under reduced
/// motion.
class AtchaSpinner extends StatelessWidget {
  const AtchaSpinner({super.key, this.color, this.size = 18});

  /// One ink for both circles (a button's foreground); the theme's ink and
  /// rose when null.
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      AtchaPairLoader(size: size, color: color);
}

/// How an [AtchaIconButton] is drawn.
enum AtchaIconButtonStyle {
  /// Bare glyph (inline, in rows).
  plain,

  /// A glass circle: top bars over the backdrop, over photos.
  glass,

  /// An ivory circle with a wine glyph: a small primary action.
  filled,
}

/// Round icon button, 48 dp target. [outlined] (legacy) adds a hairline
/// ring to the plain style.
class AtchaIconButton extends StatelessWidget {
  const AtchaIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.outlined = false,
    this.style = AtchaIconButtonStyle.plain,
    this.size = 44,
    this.selected = false,
    this.haptic = AtchaHaptic.none,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool outlined;
  final AtchaIconButtonStyle style;

  /// Diameter of the visible circle (the target stays ≥ 48).
  final double size;

  /// Shows the fill variant of [icon] (saved, liked).
  final bool selected;
  final AtchaHaptic haptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final onPaper = context.onPaper;
    final ink = context.ink;
    final glyph = selected ? AtchaIcons.fillOf(icon) : icon;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      selected: selected ? true : null,
      borderRadius: AtchaRadius.pillAll,
      haptic: haptic,
      focusRingColor: onPaper ? colors.onPaper : null,
      builder: (context, state) {
        final (Color? fill, Color fg, Color? border) = switch (style) {
          AtchaIconButtonStyle.plain => (
            state.highlighted ? ink.withValues(alpha: 0.08) : null,
            ink,
            outlined ? context.hairline : null,
          ),
          AtchaIconButtonStyle.glass => (
            context.veil(state.highlighted ? 0.16 : 0.1),
            ink,
            onPaper ? colors.paperBorder : colors.glassBorder,
          ),
          AtchaIconButtonStyle.filled => (
            state.highlighted
                ? (onPaper
                      ? colors.paperSelection
                      : Color.lerp(
                          colors.selectedFill,
                          colors.onSelected,
                          0.08,
                        )!)
                : (onPaper ? colors.paperSelection : colors.selectedFill),
            onPaper ? colors.onPaperSelection : colors.onSelected,
            null,
          ),
        };
        return Center(
          widthFactor: 1,
          heightFactor: 1,
          child: AnimatedContainer(
            duration: context.motion.fast,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              border: border == null ? null : Border.all(color: border),
            ),
            child: Icon(
              glyph,
              size: size * 0.5,
              color: state.enabled ? fg : fg.withValues(alpha: 0.4),
            ),
          ),
        );
      },
    );
  }
}

/// A floating pill: a compact action that hovers over content (add a
/// memory over a gallery, "continue" over a scrolling list). Ivory by
/// default; [glass] for a secondary float.
class AtchaPillButton extends StatelessWidget {
  const AtchaPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.glass = false,
    this.haptic = AtchaHaptic.light,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool glass;
  final AtchaHaptic haptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final fg = glass ? colors.textPrimary : colors.onAction;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AtchaIcons.scaled(context, 18), color: fg),
          const SizedBox(width: AtchaSpace.sm),
        ],
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.buttonSmall.copyWith(color: fg),
          ),
        ),
      ],
    );
    const padding = EdgeInsets.symmetric(
      horizontal: AtchaSpace.xl - 4,
      vertical: AtchaSpace.md + 2,
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      haptic: haptic,
      builder: (context, state) => Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Opacity(
          opacity: state.enabled ? 1 : 0.5,
          child: glass
              ? GlassSurface(
                  floating: true,
                  borderRadius: AtchaRadius.pillAll,
                  shadow: true,
                  padding: padding,
                  child: row,
                )
              : AnimatedContainer(
                  duration: context.motion.fast,
                  padding: padding,
                  decoration: BoxDecoration(
                    borderRadius: AtchaRadius.pillAll,
                    gradient: state.highlighted
                        ? LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [colors.action, colors.action],
                          )
                        : colors.actionGradient,
                    boxShadow: colors.floatingShadow,
                  ),
                  child: row,
                ),
        ),
      ),
    );
  }
}
