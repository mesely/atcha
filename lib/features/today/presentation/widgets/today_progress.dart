import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// Where the two of you are with one of Today's three things.
enum TodayStep {
  open,

  /// You finished; your partner hasn't yet.
  mine,

  /// You both finished.
  both,
}

/// "2/3" above Today's cards: how many of the three you have finished.
class TodayProgressLabel extends StatelessWidget {
  const TodayProgressLabel({super.key, required this.steps});

  final List<TodayStep> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final done = steps.where((s) => s != TodayStep.open).length;
    final together = steps.where((s) => s == TodayStep.both).length;
    return Semantics(
      label: l10n.todayProgressSemantics(done, steps.length, together),
      excludeSemantics: true,
      child: Wrap(
        spacing: AtchaSpace.sm,
        children: [
          Text(
            l10n.todayProgress(done, steps.length),
            style: context.type.footnote.copyWith(
              color: context.colors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (together > 0)
            Text(
              l10n.todayProgressTogether(together),
              style: context.type.footnote.copyWith(
                color: context.colors.textTertiary,
              ),
            ),
        ],
      ),
    );
  }
}

/// One of Today's cards with its piece of the vertical progress rail on the
/// left: empty while open, faint once you finished, full once you both did.
class TodayRailRow extends StatelessWidget {
  const TodayRailRow({
    super.key,
    required this.step,
    required this.child,
    this.first = false,
    this.last = false,
  });

  final TodayStep step;
  final Widget child;
  final bool first;
  final bool last;

  static const double railWidth = 4;
  static const double gap = 12;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fill = switch (step) {
      TodayStep.open => context.veil(0.10),
      TodayStep.mine => colors.rose.withValues(alpha: 0.38),
      TodayStep.both => colors.rose,
    };
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExcludeSemantics(
            child: AnimatedContainer(
              duration: context.motion.base,
              curve: context.motion.curve,
              width: railWidth,
              margin: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(railWidth),
              ),
            ),
          ),
          const SizedBox(width: gap),
          Expanded(child: child),
        ],
      ),
    );
  }
}
