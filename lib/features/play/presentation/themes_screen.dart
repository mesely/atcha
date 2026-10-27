import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../premium/data/entitlement_repository.dart';
import '../domain/explore_time.dart';
import '../domain/pack_catalog.dart';
import '../domain/topic_bond.dart';
import 'hub/explore_blocks.dart';
import 'hub/explore_header.dart';
import 'hub/explore_time_chips.dart';
import 'hub/paper_bits.dart';
import 'hub/theme_providers.dart';
import 'hub/topic_tiles.dart';
import 'play_providers.dart';

/// Image-led topics with content filters. Empty packs are omitted by the
/// catalog; flirty visibility still follows mutual opt-in.
const _quizFamilies = {'predict', 'who_more', 'kac_kalp', 'hizli_tur'};

enum _TopicFilter { all, questions, quizzes, games }

/// Konular (the board's `kesfet-konular`): every topic as a tile of the
/// grid, three across, with the stars of the couple's bond; and under them
/// "Kısa bir şey", the quick games. The round button on the right narrows the
/// topics (all, with questions, with quizzes, with games).
class ThemesScreen extends ConsumerStatefulWidget {
  const ThemesScreen({super.key});
  @override
  ConsumerState<ThemesScreen> createState() => _ThemesScreenState();
}

class _ThemesScreenState extends ConsumerState<ThemesScreen> {
  _TopicFilter filter = _TopicFilter.all;

  String _label(BuildContext context, _TopicFilter f) => switch (f) {
    _TopicFilter.all => context.l10n.themesAll,
    _TopicFilter.questions => context.l10n.themesQuestions,
    _TopicFilter.quizzes => context.l10n.themesQuizzes,
    _TopicFilter.games => context.l10n.themesGames,
  };

  Future<void> _pickFilter() => showPaperSheet<void>(
    context,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setSheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.themesFilterTitle,
            style: AtType.h3.copyWith(color: context.at.ink),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final f in _TopicFilter.values)
                SizedBox(
                  height: 48,
                  child: AtChip(
                    _label(context, f),
                    on: f == filter,
                    hue: AtHue.cini,
                    onPaper: true,
                    onPressed: () {
                      setState(() => filter = f);
                      setSheet(() {});
                      Navigator.of(sheet).pop();
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final async = ref.watch(packCatalogProvider);
    final data = async.value;
    final together = ref.watch(topicBondsProvider).value ?? const {};
    TopicBond bondOf(ThemePack p) =>
        TopicBond(together: together[p.id] ?? 0, total: p.questionCount);
    final locked = ref.watch(exploreLockedProvider);
    final time = ref.watch(exploreTimeProvider);
    final games = ref.watch(playCatalogProvider).value;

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
              spacing: 14,
              runSpacing: 22,
              partialRow: PartialRow.center,
              children: [
                for (var i = 0; i < 9; i++)
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SkeletonBox(
                        height: 112,
                        radius: BorderRadius.all(Radius.circular(22)),
                      ),
                      SizedBox(height: 10),
                      SkeletonBox(width: 64, height: 14),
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
      final quick = [...?games?.quizzes, ...?games?.rounds];
      final ordered = orderForTime(
        quick,
        time,
        gameFamilyMinutes,
        fill: quick.length,
      );
      content = [
        if (packs.isEmpty)
          EmptyState(
            message: l10n.bondStarsNote,
            title: l10n.themesNoTopicsInThis,
            icon: AtchaIcons.guides,
          )
        else
          TopicGrid(
            packs: sortedByStars(leadTopicsFirst(packs), together),
            bondOf: bondOf,
            onSelected: (p) => context.push(
              p.locked ? Routes.premium(source: 'topic') : Routes.theme(p.id),
            ),
          ),
        if (ordered.isNotEmpty) ...[
          const SizedBox(height: 14),
          ExploreSectionHeader(
            l10n.exploreQuickTitle,
            meta: l10n.exploreQuickMeta,
          ),
          for (final (i, g) in ordered.indexed)
            FamilyRow(
              game: g,
              locked: locked,
              last: i == ordered.length - 1,
              onPressed: () => context.push(
                locked
                    ? Routes.premium(source: 'explore_family')
                    : Routes.game(g.id),
              ),
            ),
        ],
      ];
    }

    return AtPage(
      actions: [
        AtIconButton(
          AtIcons.filter,
          key: const ValueKey('themes-filter'),
          semanticLabel: l10n.themesFilterLabel,
          onPressed: _pickFilter,
        ),
      ],
      onRefresh: () async {
        ref
          ..invalidate(packCatalogProvider)
          ..invalidate(topicBondsProvider);
        await ref
            .read(packCatalogProvider.future)
            .catchError((Object _) => PackCatalog.empty);
      },
      children: [
        ExploreTitleRow(title: l10n.themesTitle),
        const SizedBox(height: 4),
        Text(
          l10n.bondStarsNote,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 18),
        ...content,
      ],
    );
  }
}
