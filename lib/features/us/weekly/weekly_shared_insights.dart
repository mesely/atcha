import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_labels.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../question/domain/activity_item.dart';

/// Recent open-ended answers you both gave, each opening its conversation.
class WeeklySharedInsights extends ConsumerWidget {
  const WeeklySharedInsights({super.key});
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    final history = ref.watch(
      discussionHistoryProvider(DiscussionFilter.questions),
    );
    final rows = history.value?.rows
        .where(
          (r) =>
              r.item?.item.format == AnswerFormat.text &&
              r.item?.mine != null &&
              r.item?.partner != null,
        )
        .take(5)
        .toList();
    if (rows == null) {
      return history.hasError
          ? ErrorState(
              message: mapError(history.error!).message(c.l10n),
              onRetry: () => ref.invalidate(
                discussionHistoryProvider(DiscussionFilter.questions),
              ),
            )
          : const SkeletonBox(height: 120);
    }
    final at = c.at;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          c.l10n.weeklyRecentOpenEndedAnswers,
          style: AtType.section.copyWith(color: at.ivory),
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          Text(
            c.l10n.weeklyOpenQuestionsBothAnswer,
            style: AtType.body.copyWith(color: at.ivory2),
          ),
        for (final (i, row) in rows.indexed)
          AtRow(
            hue: AtHue.nar,
            icon: AtIcons.quote,
            title: discussionTitle(c, row).title,
            sub: [row.item?.mine, row.item?.partner]
                .whereType<TextAnswer>()
                .map((answer) => answer.text.trim())
                .where((text) => text.isNotEmpty)
                .map(
                  (text) =>
                      text.length > 90 ? '${text.substring(0, 90)}…' : text,
                )
                .join(' · '),
            divider: i < rows.length - 1,
            onPressed: () => c.push(Routes.discussion(row.id)),
          ),
      ],
    );
  }
}
