import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../../l10n/locale_registry.dart';

/// Where the two of you are with one of Today's three things.
enum TodayStep {
  open,

  /// You finished; your partner hasn't yet.
  mine,

  /// You both finished.
  both,
}

/// Both of you finished all of Today's activities (server progress for
/// each side; one finished phone is not enough).
bool todayAllDone(List<TodayStep> steps) =>
    steps.isNotEmpty && steps.every((s) => s == TodayStep.both);

/// One natural sentence about where the viewer is with the day: a warm
/// invitation before anything is done, what is left, waiting for the
/// partner, or done. Null only for an unexpected combination.
String? todaySummary(
  List<TodayStep> steps, {
  String language = 'tr',
  String? partnerName,
  bool complete = true,
}) {
  final l10n = l10nForTag(language);
  if (todayAllDone(steps)) return l10n.todaySummaryAllDone;
  final left = [
    for (var i = 0; i < steps.length; i++)
      if (steps[i] == TodayStep.open) i,
  ];
  // The invitation counts three things, so only when all three are there.
  if (left.length == 3) return complete ? l10n.todayInviteStart : null;
  if (left.isEmpty) {
    // Your part is done; the day is complete only when theirs is too.
    return l10n.todaySummaryWaitingFor(
      partnerName ?? l10n.todaySummaryPartnerFallback,
    );
  }
  return switch (left.join(',')) {
    '0' => l10n.todaySummaryQuestion,
    '1' => l10n.todaySummaryQuiz,
    '2' => l10n.todaySummaryGame,
    '1,2' => l10n.todaySummaryQuizAndGame,
    '0,1' => l10n.todaySummaryQuestionAndQuiz,
    '0,2' => l10n.todaySummaryQuestionAndGame,
    _ => null,
  };
}

class TodayProgressLabel extends StatelessWidget {
  const TodayProgressLabel({
    super.key,
    required this.steps,
    this.partnerName,
    this.complete = true,
  });
  final List<TodayStep> steps;
  final String? partnerName;

  /// The question, the quiz and the game are all on Today.
  final bool complete;
  @override
  Widget build(BuildContext context) {
    // When a round could not be prepared (or no sentence fits the day), the
    // line still says something kind instead of leaving the row empty.
    final text =
        todaySummary(
          steps,
          language: Localizations.localeOf(context).toLanguageTag(),
          partnerName: partnerName,
          complete: complete,
        ) ??
        context.l10n.todaySummaryBrowse;
    return Text(
      text,
      key: const ValueKey('today-summary'),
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
