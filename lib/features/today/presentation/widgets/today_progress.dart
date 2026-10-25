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
