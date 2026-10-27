import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../../guides/presentation/guide_providers.dart';
import '../../../premium/data/entitlement_repository.dart';
import '../play_format.dart';
import '../play_providers.dart';
import 'atolye_looks.dart';
import 'explore_blocks.dart';
import 'explore_header.dart';
import 'hub_sections.dart';
import 'theme_providers.dart';

/// Opens Keşfet's search over the tabs (the board's round search button).
Future<void> showExploreSearch(BuildContext context) =>
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(builder: (_) => const ExploreSearchScreen()),
    );

/// Lowers a word and drops Turkish diacritics, so "gunluk" finds "Günlük".
String searchFold(String s) {
  const from = 'çğıöşü';
  const to = 'cgiosu';
  final lower = trLower(s);
  final out = StringBuffer();
  for (final r in lower.runes) {
    final ch = String.fromCharCode(r);
    final i = from.indexOf(ch);
    out.write(i < 0 ? ch : to[i]);
  }
  return out.toString();
}

/// Search over what Keşfet holds: topics, games, journeys and date ideas, by
/// their names. Nothing is sent anywhere; it reads the catalogues the page
/// already has.
class ExploreSearchScreen extends ConsumerStatefulWidget {
  const ExploreSearchScreen({super.key});

  @override
  ConsumerState<ExploreSearchScreen> createState() =>
      _ExploreSearchScreenState();
}

class _ExploreSearchScreenState extends ConsumerState<ExploreSearchScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final query = searchFold(_text.text.trim());
    bool hit(String title) =>
        query.isNotEmpty && searchFold(title).contains(query);

    final packs = ref.watch(packCatalogProvider).value?.packs ?? const [];
    final games = ref.watch(playCatalogProvider).value;
    final guides = ref.watch(guideCatalogProvider).value?.guides ?? const [];
    final ideas = ref.watch(dateIdeasProvider).value?.ideas ?? const [];
    final topicHits = [
      for (final p in packs)
        if (hit(localized(context, p.title))) p,
    ];
    final gameHits = [
      for (final g in [...?games?.quizzes, ...?games?.rounds])
        if (hit(localized(context, g.title))) g,
    ];
    final guideHits = [
      for (final g in guides)
        if (hit(localized(context, g.title))) g,
    ];
    final ideaHits = [
      for (final i in ideas)
        if (hit(localized(context, i.title))) i,
    ];
    final none =
        query.isNotEmpty &&
        topicHits.isEmpty &&
        gameHits.isEmpty &&
        guideHits.isEmpty &&
        ideaHits.isEmpty;

    Widget group(String title, List<Widget> rows) => rows.isEmpty
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ExploreSectionHeader(title, top: 20, bottom: 4),
              ...rows,
            ],
          );

    return AtPage(
      title: l10n.exploreSearchLabel,
      children: [
        AtFelt(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          radius: 26,
          child: SizedBox(
            height: 52,
            child: Row(
              children: [
                AtIcon(AtIcons.search, size: 22, color: at.ivory2),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const ValueKey('explore-search-field'),
                    controller: _text,
                    focusNode: _focus,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onChanged: (_) => setState(() {}),
                    style: AtType.body.copyWith(color: at.ivory),
                    cursorColor: at.ivory,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: l10n.exploreSearchHint,
                      hintStyle: AtType.small.copyWith(color: at.ivory3),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (none)
          Padding(
            padding: const EdgeInsets.only(top: 28),
            child: Text(
              l10n.exploreSearchEmpty,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        group(l10n.exploreSearchTopics, [
          for (final p in topicHits)
            AtRow(
              title: localized(context, p.title),
              hue: topicLook(p.id).hue,
              leading: TopicMedal(p.id, size: 46),
              onPressed: () => context.push(
                p.locked
                    ? Routes.premium(source: 'explore_topic')
                    : Routes.theme(p.id),
              ),
            ),
        ]),
        group(l10n.exploreSearchGames, [
          for (final g in gameHits)
            FamilyRow(
              game: g,
              locked: ref.read(exploreLockedProvider),
              onPressed: () => context.push(
                ref.read(exploreLockedProvider)
                    ? Routes.premium(source: 'explore_family')
                    : Routes.game(g.id),
              ),
            ),
        ]),
        group(l10n.exploreSearchJourneys, [
          for (final g in guideHits)
            AtRow(
              title: localized(context, g.title),
              meta: [
                l10n.guideMinutes(g.minutes),
                l10n.guideStepCount(g.stepCount),
              ].join(' · '),
              hue: journeyLook(g.category).$2,
              object: journeyLook(g.category).$1,
              onPressed: () => context.push(Routes.guide(g.id)),
            ),
        ]),
        group(l10n.exploreSearchIdeas, [
          for (final i in ideaHits)
            AtRow(
              title: localized(context, i.title),
              meta: ideaWhen(context, i),
              hue: ideaLook(i.id, i.art).$2,
              object: ideaLook(i.id, i.art).$1,
              onPressed: () => context.push(Routes.dateIdeas),
            ),
        ]),
      ],
    );
  }
}
