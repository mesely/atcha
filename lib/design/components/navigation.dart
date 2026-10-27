import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../art/pigments.dart';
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
    this.hue = AtchaHue.daily,
  });

  /// The section's colour: the active tab takes it in a soft blob behind its
  /// glyph (Bugün daily, Keşfet play, Konuş talk, Geçmiş memories, Biz shared).
  final AtchaHue hue;

  /// Regular glyph.
  final IconData icon;

  /// Glyph when selected; defaults to the fill variant of [icon].
  final IconData? selectedIcon;
  final String label;

  /// A small rose dot beside the icon. Never a count.
  final bool hasNews;
}

/// Bottom navigation as a floating glass capsule, painted the way a gilded
/// frame is: a lit hairline that is bright where the window light
/// falls (upper left) and dull where it does not, a pane of blurred glass
/// with a soft sheen across the top, and, behind the chosen tab, a small
/// lamp of plain white (dark world) or black (light world) glass that glides
/// between tabs. The selected tab
/// takes the Phosphor fill style. On wide screens (≥ 600) it is a centred
/// pill of the same make.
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
      return SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: AtchaSpace.sm),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AtchaSpace.md,
            0,
            AtchaSpace.md,
            AtchaSpace.xs,
          ),
          child: _GildedCapsule(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AtchaSpace.navBarHeight,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.xs),
                child: items,
              ),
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
          child: _GildedCapsule(
            child: Padding(
              padding: const EdgeInsets.all(AtchaSpace.sm),
              child: SizedBox(
                height: AtchaSpace.navBarHeight - 8,
                child: items,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The row of destinations and the lamp behind the chosen one.
///
/// The lamp moves like a drop of liquid glass: when the tab changes, its
/// leading edge races ahead and the trailing edge follows a beat later, so
/// it stretches in flight and settles into its own width. You can also put a
/// finger on the bar and slide: the lamp follows, lifts a little (as a lens
/// does when touched), ticks at each tab, and the tab under it is chosen when
/// you let go. Reduced motion: it simply moves.
class _NavItems extends StatefulWidget {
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
  State<_NavItems> createState() => _NavItemsState();
}

class _NavItemsState extends State<_NavItems>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flight = AnimationController(vsync: this);
  int _from = 0;
  int _to = 0;

  /// While a finger slides along the bar: the lamp's centre, in tab units.
  double? _scrub;
  int _ticked = -1;

  @override
  void initState() {
    super.initState();
    _from = _to = widget.currentIndex;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _flight.duration = context.motion.reduced
        ? Duration.zero
        : const Duration(milliseconds: 460);
  }

  @override
  void didUpdateWidget(_NavItems old) {
    super.didUpdateWidget(old);
    if (old.currentIndex != widget.currentIndex) {
      _from = _scrub?.round() ?? _to;
      _to = widget.currentIndex;
      _scrub = null;
      unawaited(_flight.forward(from: 0));
    }
  }

  @override
  void dispose() {
    _flight.dispose();
    super.dispose();
  }

  void _slide(double dx, double itemWidth) {
    final pos = (dx / itemWidth - 0.5).clamp(
      0.0,
      widget.destinations.length - 1.0,
    );
    setState(() => _scrub = pos);
    final tab = pos.round();
    if (tab != _ticked) {
      _ticked = tab;
      unawaited(HapticFeedback.selectionClick());
    }
  }

  void _release() {
    final scrub = _scrub;
    if (scrub == null) return;
    final tab = scrub.round();
    setState(() => _scrub = null);
    _ticked = -1;
    if (tab != widget.currentIndex) widget.onSelected(tab);
  }

  @override
  Widget build(BuildContext context) {
    final horizontal = widget.horizontal;
    final n = widget.destinations.length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = constraints.maxWidth / n;
        final lampWidth = horizontal
            ? itemWidth - AtchaSpace.xs
            : math.max(itemWidth - 8, 40.0);
        double leftOf(double pos) =>
            itemWidth * pos + (itemWidth - lampWidth) / 2;
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onHorizontalDragStart: (d) => _slide(d.localPosition.dx, itemWidth),
          onHorizontalDragUpdate: (d) => _slide(d.localPosition.dx, itemWidth),
          onHorizontalDragEnd: (_) => _release(),
          onHorizontalDragCancel: () => setState(() => _scrub = null),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              AnimatedBuilder(
                animation: _flight,
                builder: (context, lamp) {
                  var left = leftOf(_to.toDouble());
                  var right = left + lampWidth;
                  final scrub = _scrub;
                  if (scrub != null) {
                    left = leftOf(scrub);
                    right = left + lampWidth;
                  } else if (_flight.isAnimating && _from != _to) {
                    final t = _flight.value;
                    final fromLeft = leftOf(_from.toDouble());
                    final forward = _to > _from;
                    // The edge the lamp leads with arrives early; the other
                    // one trails, so the drop stretches in flight.
                    final lead = Curves.easeOutCubic.transform(t);
                    final trail = Curves.easeInOutCubic.transform(
                      ((t - 0.14) / 0.86).clamp(0.0, 1.0),
                    );
                    final fromRight = fromLeft + lampWidth;
                    final toRight = leftOf(_to.toDouble()) + lampWidth;
                    final toLeft = leftOf(_to.toDouble());
                    left = forward
                        ? fromLeft + (toLeft - fromLeft) * trail
                        : fromLeft + (toLeft - fromLeft) * lead;
                    right = forward
                        ? fromRight + (toRight - fromRight) * lead
                        : fromRight + (toRight - fromRight) * trail;
                  }
                  return Positioned(
                    left: left,
                    width: right - left,
                    // On a phone the paper tab rises 10 pt above the shelf.
                    top: horizontal ? 0 : -10,
                    bottom: horizontal ? 0 : 4,
                    child: AnimatedScale(
                      duration: context.motion.fast,
                      scale: scrub == null ? 1 : 1.1,
                      child: lamp,
                    ),
                  );
                },
                child: _Lamp(bar: !horizontal),
              ),
              Row(
                children: [
                  for (var i = 0; i < n; i++)
                    Expanded(
                      child: _NavItem(
                        destination: widget.destinations[i],
                        active: i == (_scrub?.round() ?? widget.currentIndex),
                        horizontal: horizontal,
                        onPressed: () => widget.onSelected(i),
                      ),
                    ),
                ],
              ),
            ],
          ),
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
    // The chosen tab is ink on paper; the others recede into the shelf.
    final color = active ? colors.onPaper : colors.textTertiary;
    final tone = colors.hue(destination.hue);
    final glyph = active
        ? (destination.selectedIcon ?? AtchaIcons.fillOf(destination.icon))
        : destination.icon;

    final icon = Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        // The section's colour as a soft blob behind the chosen glyph.
        Positioned(
          left: -10,
          right: -10,
          top: -3,
          bottom: -3,
          child: AnimatedOpacity(
            duration: motion.fast,
            opacity: active ? 1 : 0,
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: tone.deepInk.withValues(alpha: 0.13),
              ),
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: motion.fast,
          child: Icon(glyph, key: ValueKey(active), size: 25, color: color),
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
              padding: const EdgeInsets.only(top: AtchaSpace.md + 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  icon,
                  const SizedBox(height: AtchaSpace.xs),
                  label,
                ],
              ),
            ),
    );
  }
}

/// The shelf of the bar (1.1): one solid strip in the theme's mid tone, a
/// hairline and a faint dashed stitch inside it. No blur (a backdrop filter
/// under a scrolling page costs a GPU pass per frame); the chosen tab is a
/// piece of paper that rises above it ([_Lamp]).
class _GildedCapsule extends StatelessWidget {
  const _GildedCapsule({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = !colors.tones.isLight;
    final radius = BorderRadius.circular(AtchaRadius.lg - 4);
    return DecoratedBox(
      key: const ValueKey('nav-shelf'),
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: (dark ? const Color(0xFF14030A) : AtchaPigments.umber)
                .withValues(alpha: dark ? 0.45 : 0.16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.backgroundSecondary,
          borderRadius: radius,
          border: Border.all(color: colors.glassBorder),
        ),
        child: CustomPaint(
          painter: _StitchPainter(
            color: colors.textTertiary.withValues(alpha: 0.28),
            radius: radius.topLeft.x - 5,
          ),
          // The indicator moves inside; it must not repaint the strip.
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }
}

/// A faint dashed line, 5 pt inside the shelf: the stitch of the paper craft.
class _StitchPainter extends CustomPainter {
  const _StitchPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = RRect.fromRectAndRadius(
      const Offset(5, 5) & Size(size.width - 10, size.height - 10),
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 4), paint);
        d += 8;
      }
    }
  }

  @override
  bool shouldRepaint(_StitchPainter old) =>
      old.color != color || old.radius != radius;
}

/// The chosen tab: a piece of paper that rises above the shelf (a phone) or
/// a paper pill (a wide bar). It glides between tabs; the glyph and label in
/// it are ink on paper.
class _Lamp extends StatelessWidget {
  const _Lamp({required this.bar});

  final bool bar;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dark = !colors.tones.isLight;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceInverse,
        borderRadius: bar
            ? const BorderRadius.vertical(
                top: Radius.circular(AtchaRadius.md),
                bottom: Radius.circular(AtchaRadius.sm),
              )
            : AtchaRadius.pillAll,
        boxShadow: [
          BoxShadow(
            color: (dark ? const Color(0xFF14030A) : AtchaPigments.umber)
                .withValues(alpha: dark ? 0.5 : 0.18),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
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
