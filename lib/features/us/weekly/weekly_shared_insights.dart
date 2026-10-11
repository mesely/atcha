import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../discuss/domain/discussion.dart';
import '../../discuss/presentation/discussion_labels.dart';
import '../../discuss/presentation/discussion_providers.dart';
import '../../insights/presentation/insights_providers.dart';
import '../../question/domain/activity_item.dart';
import 'weekly_screen.dart';

/// Distinct historical insights; not passed off as this week's counts.
class WeeklySharedInsights extends ConsumerWidget {
  const WeeklySharedInsights({super.key, required this.learned});
  final bool learned;
  @override
  Widget build(BuildContext c, WidgetRef ref) {
    if (learned) {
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
    final async = ref.watch(insightsOverviewProvider);
    final data = async.value;
    if (data == null) {
      if (async.hasError) {
        return ErrorState(
          message: mapError(async.error!).message(c.l10n),
          onRetry: () => ref.invalidate(insightsOverviewProvider),
        );
      }
      if (async.hasValue) return const SizedBox.shrink();
      return const SkeletonBox(height: 120);
    }
    final lang = Localizations.localeOf(c).languageCode;
    final alike =
        data.packs
            .where((p) => p.sameTotal >= insightsMinimumSameTotal)
            .toList()
          ..sort((a, b) {
            final ratio = (b.same / b.sameTotal).compareTo(
              a.same / a.sameTotal,
            );
            return ratio != 0 ? ratio : b.sameTotal.compareTo(a.sameTotal);
          });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          wt(
            c,
            'Birlikte geçirdiğiniz tüm zamanlardan',
            'From all your time together',
          ),
          style: c.type.caption.copyWith(color: c.inkSecondary),
        ),
        const SizedBox(height: 16),
        Text(
          wt(
            c,
            'En çok ortaklaştığınız konular',
            'Where you found common ground',
          ),
          style: c.type.title3.copyWith(color: c.ink),
        ),
        const SizedBox(height: 12),
        if (alike.isEmpty)
          Text(
            wt(
              c,
              'Ortak seçimleriniz biriktikçe burada görünecek.',
              'Your shared choices will take shape here.',
            ),
            style: c.type.body.copyWith(color: c.inkSecondary),
          ),
        for (final p in alike.take(3))
          AtchaListTile(
            title: p.title.resolve(lang),
            value: '${p.same} / ${p.sameTotal}',
            onPressed: () => c.push(Routes.theme(p.packId)),
          ),
        if (data.themesOverall.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(
            wt(
              c,
              'En çok paylaştığınız 3 konu',
              'Your three most shared topics',
            ),
            style: c.type.title3.copyWith(color: c.ink),
          ),
          for (final topic in data.themesOverall.take(3))
            AtchaListTile(
              title: topic.title.resolve(lang),
              value: wt(
                c,
                '${topic.count} ortak cevap',
                '${topic.count} shared answers',
              ),
              onPressed: () => c.push(Routes.theme(topic.packId)),
            ),
        ],
      ],
    );
  }
}
