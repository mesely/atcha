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
import 'weekly_screen.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          wt(c, 'Son açık uçlu paylaşımlarınız', 'Recent open-ended answers'),
          style: c.type.title3.copyWith(color: c.ink),
        ),
        const SizedBox(height: 12),
        if (rows.isEmpty)
          Text(
            wt(
              c,
              'İkinizin de cevapladığı açık uçlu sorular burada yer alacak.',
              'Open questions you both answer will appear here.',
            ),
            style: c.type.body.copyWith(color: c.inkSecondary),
          ),
        for (final row in rows)
          AtchaListTile(
            title: discussionTitle(c, row).title,
            subtitle: [row.item?.mine, row.item?.partner]
                .whereType<TextAnswer>()
                .map((answer) => answer.text.trim())
                .where((text) => text.isNotEmpty)
                .map(
                  (text) =>
                      text.length > 90 ? '${text.substring(0, 90)}…' : text,
                )
                .join(' · '),
            onPressed: () => c.push(Routes.discussion(row.id)),
          ),
      ],
    );
  }
}
