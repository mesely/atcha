import 'package:flutter/widgets.dart';

import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../domain/discussion.dart';

/// The type of an activity in words: Günün sorusu, Sizin sorunuz, Rehber,
/// Quiz, Oyun.
String discussionCategoryLabel(BuildContext context, DiscussionSummary s) {
  final l10n = context.l10n;
  return switch (s.kind) {
    ActivityKind.daily => l10n.discussKindDaily,
    ActivityKind.custom => l10n.discussKindCustom,
    ActivityKind.guide => l10n.discussKindGuide,
    _ => switch (s.category) {
      DiscussionCategory.quiz => l10n.discussKindQuiz,
      DiscussionCategory.game => l10n.discussKindGame,
      DiscussionCategory.question => l10n.discussKindDaily,
    },
  };
}

/// The line that names an activity: the question itself for a single
/// item, the family (and topic) for a round or a guide.
({String title, String? subtitle}) discussionTitle(
  BuildContext context,
  DiscussionSummary s,
) {
  final lang = Localizations.localeOf(context).languageCode;
  final prompt = s.prompt?.resolve(lang);
  final family = s.title?.resolve(lang);
  final topic = s.packTitle?.resolve(lang);
  if (s.single && prompt != null && s.kind != ActivityKind.guide) {
    return (title: prompt, subtitle: family);
  }
  return (title: family ?? prompt ?? '', subtitle: topic);
}

/// Icon for an activity's category.
IconData discussionIcon(DiscussionSummary s) => switch (s.kind) {
  ActivityKind.guide => AtchaIcons.guides,
  ActivityKind.custom => AtchaIcons.ask,
  ActivityKind.daily => AtchaIcons.today,
  _ => switch (s.category) {
    DiscussionCategory.quiz => AtchaIcons.sparkle,
    DiscussionCategory.game => AtchaIcons.play,
    DiscussionCategory.question => AtchaIcons.chat,
  },
};
