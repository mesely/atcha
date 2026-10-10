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

/// One natural sentence about the viewer's remaining activities, or null
/// when all three are still open (the cards already say so).
String? todaySummary(List<TodayStep> steps, {bool english = false}) {
  final left = [
    for (var i = 0; i < steps.length; i++)
      if (steps[i] == TodayStep.open) i,
  ];
  if (left.isEmpty) {
    return english
        ? "You finished today's activities."
        : 'Bugünün etkinliklerini tamamladınız.';
  }
  if (english) {
    return switch (left.join(',')) {
      '0' => 'Today’s question is waiting for you.',
      '1' => 'Today’s quiz is waiting for you.',
      '2' => 'The game is waiting for you.',
      '1,2' => 'Answer the quiz and play the game.',
      '0,1' => 'Today’s question and quiz are waiting for you.',
      '0,2' => 'Today’s question and game are waiting for you.',
      _ => null,
    };
  }
  return switch (left.join(',')) {
    '0' => 'Günün sorusu sizi bekliyor.',
    '1' => 'Bugünün quiz’i sizi bekliyor.',
    '2' => 'Oyun sizi bekliyor.',
    '1,2' => 'Quiz ve oyunu cevaplayın.',
    '0,1' => 'Günün sorusu ve quiz sizi bekliyor.',
    '0,2' => 'Günün sorusu ve oyun sizi bekliyor.',
    _ => null,
  };
}

class TodayProgressLabel extends StatelessWidget {
  const TodayProgressLabel({super.key, required this.steps});
  final List<TodayStep> steps;
  @override
  Widget build(BuildContext context) {
    final text = todaySummary(
      steps,
      english: Localizations.localeOf(context).languageCode == 'en',
    );
    if (text == null) return const SizedBox.shrink();
    return Text(
      text,
      style: context.type.footnote.copyWith(
        color: context.colors.textSecondary,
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
