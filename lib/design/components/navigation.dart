import 'package:flutter/material.dart';

import '../theme.dart';
import '../tokens.dart';
import 'pressable.dart';

/// A destination in [AtchaNavBar].
@immutable
class AtchaNavDestination {
  const AtchaNavDestination({
    required this.icon,
    required this.label,
    this.hasNews = false,
  });

  final IconData icon;
  final String label;

  /// A neutral dot beside the icon. Never a count.
  final bool hasNews;
}

/// Bottom navigation: three destinations, hairline top edge, no pill, no
/// tint. Active is primary text with a small dot beneath; inactive is
/// tertiary. 64 dp plus the bottom safe area.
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

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      decoration: BoxDecoration(
        color: colors.backgroundPrimary,
        border: Border(top: BorderSide(color: colors.borderSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AtchaSpace.navBarHeight),
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: _NavItem(
                    destination: destinations[i],
                    active: i == currentIndex,
                    onPressed: () => onSelected(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.active,
    required this.onPressed,
  });

  final AtchaNavDestination destination;
  final bool active;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final color = active ? colors.textPrimary : colors.textTertiary;
    return AtchaPressable(
      onPressed: onPressed,
      selected: active,
      scaleOnPress: false,
      semanticLabel: destination.label,
      semanticValue: destination.hasNews ? context.l10n.badgeNew : null,
      excludeChildSemantics: true,
      minSize: const Size(AtchaSpace.minTarget, AtchaSpace.navBarHeight),
      builder: (context, state) => AnimatedOpacity(
        duration: motion.fast,
        opacity: state.pressed ? 0.6 : 1,
        child: Padding(
          padding: const EdgeInsets.only(top: AtchaSpace.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(destination.icon, size: 22, color: color),
                  if (destination.hasNews)
                    Positioned(
                      right: -3,
                      top: -1,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: colors.textPrimary,
                          border: Border.all(
                            color: colors.backgroundPrimary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AtchaSpace.xs),
              AnimatedDefaultTextStyle(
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
              ),
              const SizedBox(height: AtchaSpace.xs),
              AnimatedContainer(
                duration: motion.base,
                curve: motion.curve,
                width: active ? 4 : 0,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.textPrimary,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Round 48 dp icon button. [outlined] adds a hairline ring.
class AtchaIconButton extends StatelessWidget {
  const AtchaIconButton({
    super.key,
    required this.icon,
    required this.semanticLabel,
    required this.onPressed,
    this.outlined = false,
  });

  final IconData icon;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        width: AtchaSpace.minTarget,
        height: AtchaSpace.minTarget,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: state.highlighted ? colors.pressOverlay : null,
          border: outlined ? Border.all(color: colors.borderSubtle) : null,
        ),
        child: Opacity(
          opacity: state.enabled ? 1 : 0.38,
          child: Icon(icon, size: 22, color: colors.textPrimary),
        ),
      ),
    );
  }
}

/// Onboarding progress: [total] thin segments, the first [current] filled.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.current, required this.total})
    : assert(current >= 0 && current <= total);

  final int current;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return Semantics(
      label: context.l10n.stepProgress(current, total),
      excludeSemantics: true,
      child: Row(
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: AtchaSpace.xs),
            Expanded(
              child: AnimatedContainer(
                duration: motion.slow,
                curve: motion.curve,
                height: 2,
                decoration: BoxDecoration(
                  color: i < current ? colors.textPrimary : colors.borderSubtle,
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

/// "n of m" as dots: done dots solid, the current one a short bar, the rest
/// hollow-toned.
class ProgressDots extends StatelessWidget {
  const ProgressDots({super.key, required this.index, required this.total})
    : assert(index >= 0 && index < total);

  /// Zero-based position of the current item.
  final int index;
  final int total;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    return Semantics(
      label: context.l10n.progressOf(index + 1, total),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < total; i++) ...[
            if (i > 0) const SizedBox(width: AtchaSpace.sm),
            AnimatedContainer(
              duration: motion.base,
              curve: motion.curve,
              width: i == index ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i <= index ? colors.textPrimary : colors.borderSubtle,
                borderRadius: AtchaRadius.pillAll,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
