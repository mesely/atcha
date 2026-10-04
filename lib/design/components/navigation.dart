import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import 'atcha_button.dart';
import 'pressable.dart';
import 'surfaces.dart';

/// A destination in [AtchaNavBar].
@immutable
class AtchaNavDestination {
  const AtchaNavDestination({
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.hasNews = false,
  });

  /// Regular glyph.
  final IconData icon;

  /// Glyph when selected; defaults to the fill variant of [icon].
  final IconData? selectedIcon;
  final String label;

  /// A small rose dot beside the icon. Never a count.
  final bool hasNews;
}

/// Bottom navigation in glass: three destinations over the wine, the
/// selected one in the Phosphor fill style with a soft lit pill behind it
/// that springs between tabs. On wide screens (≥ 600) it becomes a
/// centred floating pill.
///
/// The shell should set `Scaffold.extendBody: true` so content scrolls
/// under the glass.
class AtchaNavBar extends StatelessWidget {
  const AtchaNavBar({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
  });

  final List<AtchaNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;

  /// Labels stop growing here so the bar stays a bar at 2.0× text.
  static const double maxLabelScale = 1.3;

  /// Width of each destination in the wide-screen pill.
  static const double pillItemWidth = 128;

  @override
  Widget build(BuildContext context) {
    final wide = context.breakpoint.isWide;
    final items = _NavItems(
      destinations: destinations,
      currentIndex: currentIndex,
      onSelected: onSelected,
      horizontal: wide,
    );
    if (!wide) {
      final tones = context.colors.tones;
      return GlassBar(
        // On the dark world the bar keeps a wine backing, so cream paper
        // scrolling under it can't wash it grey and fade its labels.
        color: tones.isLight
            ? null
            : Color.alphaBlend(
                context.colors.glass,
                tones.worldBottom.withValues(alpha: 0.82),
              ),
        child: SafeArea(
          top: false,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AtchaSpace.navBarHeight,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
              child: items,
            ),
          ),
        ),
      );
    }
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AtchaSpace.lg),
      child: Center(
        heightFactor: 1,
        child: SizedBox(
          width: pillItemWidth * destinations.length + AtchaSpace.sm * 2,
          child: GlassSurface(
            borderRadius: AtchaRadius.pillAll,
            shadow: true,
            padding: const EdgeInsets.all(AtchaSpace.sm),
            child: SizedBox(height: AtchaSpace.navBarHeight - 8, child: items),
          ),
        ),
      ),
    );
  }
}

class _NavItems extends StatelessWidget {
  const _NavItems({
    required this.destinations,
    required this.currentIndex,
    required this.onSelected,
    required this.horizontal,
  });

  final List<AtchaNavDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = constraints.maxWidth / destinations.length;
        final indicatorWidth = horizontal ? itemWidth - AtchaSpace.xs : 60.0;
        return Stack(
          children: [
            AnimatedPositioned(
              duration: motion.slow,
              curve: motion.snapCurve,
              left: itemWidth * currentIndex + (itemWidth - indicatorWidth) / 2,
              top: horizontal ? 0 : AtchaSpace.sm - 2,
              bottom: horizontal ? 0 : null,
              width: indicatorWidth,
              height: horizontal ? null : 32,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: AtchaRadius.pillAll,
                  color: context.veil(0.1),
                ),
              ),
            ),
            Row(
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavItem(
                      destination: destinations[i],
                      active: i == currentIndex,
                      horizontal: horizontal,
                      onPressed: () => onSelected(i),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.active,
    required this.horizontal,
    required this.onPressed,
  });

  final AtchaNavDestination destination;
  final bool active;
  final bool horizontal;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final color = active ? colors.textPrimary : colors.textTertiary;
    final glyph = active
        ? (destination.selectedIcon ?? AtchaIcons.fillOf(destination.icon))
        : destination.icon;

    final icon = Stack(
      clipBehavior: Clip.none,
      children: [
        AnimatedSwitcher(
          duration: motion.fast,
          child: Icon(glyph, key: ValueKey(active), size: 24, color: color),
        ),
        if (destination.hasNews)
          Positioned(
            right: -2,
            top: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.rose,
                border: Border.all(color: colors.backgroundPrimary, width: 1.5),
              ),
            ),
          ),
      ],
    );
    final label = AnimatedDefaultTextStyle(
      duration: motion.fast,
      style: context.type.caption.copyWith(
        color: color,
        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
      ),
      child: Text(
        destination.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textScaler: MediaQuery.textScalerOf(context)
            .clamp(maxScaleFactor: AtchaNavBar.maxLabelScale),
      ),
    );

    return AtchaPressable(
      onPressed: onPressed,
      selected: active,
      selectionHaptic: true,
      pressScale: 0.92,
      semanticLabel: destination.label,
      semanticValue: destination.hasNews ? context.l10n.badgeNew : null,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      minSize: Size(
        AtchaSpace.minTarget,
        horizontal ? 48 : AtchaSpace.navBarHeight,
      ),
      builder: (context, state) => horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                icon,
                const SizedBox(width: AtchaSpace.sm),
                Flexible(child: label),
              ],
            )
          : Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.sm + 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(height: AtchaSpace.xs + 2),
                  label,
                ],
              ),
            ),
    );
  }
}

/// A top bar that sits on the backdrop: a leading control (back/close in a
/// glass circle), an optional title, trailing actions. Transparent by
/// default; [glass] makes it a sticky glass header for content that
/// scrolls beneath.
class AtchaTopBar extends StatelessWidget {
  const AtchaTopBar({
    super.key,
    this.leading,
    this.title,
    this.actions = const [],
    this.glass = false,
    this.centerTitle = true,
  });

  final Widget? leading;
  final String? title;
  final List<Widget> actions;
  final bool glass;
  final bool centerTitle;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final titleText = title == null
        ? null
        : Text(
            title!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: centerTitle ? TextAlign.center : TextAlign.start,
            style: type.headline.copyWith(color: context.ink),
          );
    final bar = SizedBox(
      height: AtchaSpace.topBarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.md),
        child: NavigationToolbar(
          leading: leading,
          middle: titleText == null
              ? null
              : Semantics(header: true, child: titleText),
          trailing: actions.isEmpty
              ? null
              : Row(mainAxisSize: MainAxisSize.min, children: actions),
          centerMiddle: centerTitle,
          middleSpacing: AtchaSpace.md,
        ),
      ),
    );
    if (!glass) return bar;
    return GlassBar(edge: GlassEdge.bottom, child: bar);
  }
}

/// The standard exit control of a pushed page, in a glass circle.
class AtchaBackButton extends StatelessWidget {
  const AtchaBackButton({
    super.key,
    this.close = false,
    this.onPressed,
    this.semanticLabel,
  });

  /// A close glyph (a self-contained task) instead of back.
  final bool close;
  final VoidCallback? onPressed;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AtchaIconButton(
      icon: close ? AtchaIcons.close : AtchaIcons.back,
      style: AtchaIconButtonStyle.glass,
      size: 40,
      semanticLabel:
          semanticLabel ?? (close ? l10n.commonClose : l10n.commonBack),
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}

/// Onboarding progress: [total] slim segments, the first [current] lit.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total})
    : assert(current >= 0 && current <= total);

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final ink = context.ink;
    return Semantics(
      label: context.l10n.stepProgress(current, total),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: AtchaSpace.xs + 2),
            Expanded(
              child: AnimatedContainer(
                duration: motion.slow,
                curve: motion.curve,
                height: 3,
                decoration: BoxDecoration(
                  color: i < current
                      ? ink.withValues(alpha: 0.92)
                      : ink.withValues(alpha: 0.16),
                  borderRadius: AtchaRadius.pillAll,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "n of m" as dots: the current one a short pill, done dots bright, the
/// rest faint.
class ProgressDots extends StatelessWidget {
  const ProgressDots({
    super.key,
    required this.index,
    required this.total,
    this.color,
  }) : assert(index >= 0 && index < total);

  /// Zero-based position of the current item.
  final int index;
  final int total;

  /// The lit color (defaults to the surface ink; pass a family world's ink
  /// in a game).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final ink = color ?? context.ink;
    return Semantics(
      label: context.l10n.progressOf(index + 1, total),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: AtchaSpace.xs + 2),
            AnimatedContainer(
              duration: motion.slow,
              curve: motion.snapCurve,
              width: i == index ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == index
                    ? ink
                    : ink.withValues(alpha: i < index ? 0.55 : 0.2),
                borderRadius: AtchaRadius.pillAll,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
