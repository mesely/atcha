import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';

import '../domain/pack_catalog.dart';
import '../domain/topic_bond.dart';
import 'hub/explore_blocks.dart';
import 'hub/theme_providers.dart';

/// Image-led topics with centered content filters. Empty packs are omitted
/// by the catalog; flirty visibility still follows mutual opt-in.
const _quizFamilies = {'predict', 'who_more', 'kac_kalp', 'hizli_tur'};

enum _TopicFilter { all, questions, quizzes, games }

class ThemesScreen extends ConsumerStatefulWidget {
  const ThemesScreen({super.key});
  @override
  ConsumerState<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends ConsumerState<ThemesScreen> {
  _TopicFilter filter = _TopicFilter.all;
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(packCatalogProvider);
    final data = async.value;
    final together = ref.watch(topicBondsProvider).value ?? const {};
    TopicBond bondOf(ThemePack p) =>
        TopicBond(together: together[p.id] ?? 0, total: p.questionCount);

    final List<Widget> content;
    if (data == null) {
      content = [
        if (async.hasError && !async.isLoading)
          ErrorState(
            title: l10n.themesLoadErrorTitle,
            message: mapError(async.error!).message(l10n),
            onRetry: () => ref.invalidate(packCatalogProvider),
          )
        else
          Skeleton(
            child: BalancedGrid(
              minTileWidth: 72,
              columns: 3,
              runSpacing: AtchaSpace.xl,
              partialRow: PartialRow.center,
              children: [
                for (var i = 0; i < 9; i++)
                  const Column(
                    children: [
                      SkeletonBox(
                        width: 88,
                        height: 88,
                        radius: AtchaRadius.pillAll,
                      ),
                      SizedBox(height: AtchaSpace.sm),
                      SkeletonBox(width: 64, height: 12),
                    ],
                  ),
              ],
            ),
          ),
      ];
    } else {
      final packs = data.packs
          .where(
            (p) => switch (filter) {
              _TopicFilter.all => true,
              _TopicFilter.questions => p.questionCount > 0,
              _TopicFilter.quizzes => p.games.any(
                (g) => _quizFamilies.contains(g.id),
              ),
              _TopicFilter.games => p.games.any(
                (g) => !_quizFamilies.contains(g.id) && g.id != 'guess',
              ),
            },
          )
          .toList();
      content = [
        const SizedBox(height: AtchaSpace.xl),
        SegmentedControl<_TopicFilter>(
          selected: filter,
          onChanged: (v) => setState(() => filter = v),
          segments: [
            Segment(value: _TopicFilter.all, label: context.l10n.themesAll),
            Segment(
              value: _TopicFilter.questions,
              label: context.l10n.themesQuestions,
            ),
            Segment(
              value: _TopicFilter.quizzes,
              label: context.l10n.themesQuizzes,
            ),
            Segment(value: _TopicFilter.games, label: context.l10n.themesGames),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        if (packs.isEmpty)
          EmptyState(
            message: l10n.themesLead,
            title: context.l10n.themesNoTopicsInThis,
            icon: AtchaIcons.guides,
          ),
        TopicMedalGrid(
          packs: sortedByStars(leadTopicsFirst(packs), together),
          bondOf: bondOf,
          onSelected: (p) => context.push(
            p.locked ? Routes.premium(source: 'topic') : Routes.theme(p.id),
          ),
        ),
      ];
    }

    return AtchaPage(
      maxWidth: AtchaSpace.hub,
      onRefresh: () async {
        ref
          ..invalidate(packCatalogProvider)
          ..invalidate(topicBondsProvider);
        await ref
            .read(packCatalogProvider.future)
            .catchError((Object _) => PackCatalog.empty);
      },
      children: [
        AtchaPageTitle(title: l10n.themesTitle, lead: l10n.themesLead),
        ...content,
      ],
    );
  }
}
