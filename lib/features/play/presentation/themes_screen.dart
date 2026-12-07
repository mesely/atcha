import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../domain/pack_catalog.dart';
import '../domain/topic_bond.dart';
import 'hub/explore_header.dart';
import 'hub/paper_bits.dart';
import 'hub/theme_providers.dart';
import 'hub/topic_decks.dart' show quizFamilies;
import 'hub/topic_tiles.dart';

/// Image-led topics with content filters. Empty packs are omitted by the
/// catalog; flirty visibility still follows mutual opt-in.
enum _TopicFilter { all, questions, quizzes, games }

/// Konular (the board's `kesfet-konular`): every topic as a tile of the
/// grid, three across, with the stars of the couple's bond; the ones you have
/// started first, under "Başladıklarınız", then "Keşfedilecekler". The games are on
/// Keşfet itself, not repeated here. The round button on the right narrows
/// the topics (all, with questions, with quizzes, with games).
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

  /// The topics you have started (with their stars) first, under their own
  /// small heading, then the ones still to discover; one grid without
  /// headings while every topic is on one side.
  List<Widget> _groups(BuildContext context, List<ThemePack> sorted) {
    final l10n = context.l10n;
    final together = ref.watch(topicBondsProvider).value ?? const {};
    TopicBond bondOf(ThemePack p) =>
        TopicBond(together: together[p.id] ?? 0, total: p.questionCount);
    void open(ThemePack p) => context.push(
      p.locked ? Routes.premium(source: 'topic') : Routes.theme(p.id),
    );
    final started = [
      for (final p in sorted)
        if (!p.locked && bondOf(p).started) p,
    ];
    final rest = [
      for (final p in sorted)
        if (!started.contains(p)) p,
    ];
    Widget grid(List<ThemePack> packs, {bool started = false}) => TopicGrid(
      packs: packs,
      bondOf: bondOf,
      onSelected: open,
      started: started,
    );
    if (started.isEmpty || rest.isEmpty) return [grid(sorted)];
    return [
      AtEyebrow(l10n.themesStartedGroup),
      const SizedBox(height: 14),
      grid(started, started: true),
      const SizedBox(height: atchaSectionGap),
      AtEyebrow(l10n.themesDiscoverGroup),
      const SizedBox(height: 14),
      grid(rest),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final async = ref.watch(packCatalogProvider);
    final data = async.value;
    final together = ref.watch(topicBondsProvider).value ?? const {};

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
                (g) => quizFamilies.contains(g.id),
              ),
              _TopicFilter.games => p.games.any(
                (g) => !quizFamilies.contains(g.id) && g.id != 'guess',
              ),
            },
          )
          .toList();
      content = [
        if (packs.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.themesNoTopicsInThis,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          )
        else
          ..._groups(context, sortedByStars(leadTopicsFirst(packs), together)),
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
        const SizedBox(height: 18),
        ...content,
      ],
    );
  }
}
