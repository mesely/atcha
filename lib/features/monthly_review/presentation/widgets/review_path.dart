import 'package:flutter/widgets.dart';

import '../../../../design/design.dart';
import '../../domain/review_stage.dart';

/// What the flow's progress bar says to a screen reader: the chapter you are
/// in and, while answering, which step of how many.
String pathCaption(
  BuildContext context,
  ReviewStage stage, {
  int step = 0,
  int steps = 8,
}) {
  final l10n = context.l10n;
  final label = switch (chapterOf(stage)) {
    ReviewChapter.answers => l10n.monthlyChapterAnswers,
    ReviewChapter.envelope => l10n.monthlyChapterEnvelope,
    ReviewChapter.opening => l10n.monthlyChapterOpening,
    ReviewChapter.talk => l10n.monthlyChapterTalk,
    ReviewChapter.seal => l10n.monthlyChapterSeal,
  };
  return stage == ReviewStage.answering
      ? l10n.monthlyPathStep((step + 1).clamp(1, steps), steps, label)
      : label;
}
