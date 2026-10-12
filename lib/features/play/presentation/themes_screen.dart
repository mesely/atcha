import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';

import '../domain/pack_catalog.dart';
import 'hub/hub_cards.dart';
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
            child: AtchaGrid(
              minTileWidth: 150,
              children: [
                for (var i = 0; i < 4; i++)
                  const SkeletonBox(height: 180, radius: AtchaRadius.lgAll),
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
            Segment(
              value: _TopicFilter.all,
              label: Localizations.localeOf(context).languageCode == 'en'
                  ? 'All'
                  : 'Tümü',
            ),
            Segment(
              value: _TopicFilter.questions,
              label: Localizations.localeOf(context).languageCode == 'en'
                  ? 'Questions'
                  : 'Sorular',
            ),
            const Segment(value: _TopicFilter.quizzes, label: 'Quiz'),
            Segment(
              value: _TopicFilter.games,
              label: Localizations.localeOf(context).languageCode == 'en'
                  ? 'Games'
                  : 'Oyunlar',
            ),
          ],
        ),
        const SizedBox(height: AtchaSpace.xl),
        if (packs.isEmpty)
          EmptyState(
            message: l10n.themesLead,
            title: Localizations.localeOf(context).languageCode == 'en'
                ? 'No topics in this filter.'
                : 'Bu filtrede konu yok.',
            icon: AtchaIcons.guides,
          ),
        AtchaGrid(
          minTileWidth: 96,
          maxColumns: 5,
          runSpacing: AtchaSpace.lg,
          tones: [
            for (final p in packs) topicTone(p.id, context.colors.variant),
          ],
          // Selman's arrangement on top of the balance: Flörtöz ↔ Anılar,
          // then Anılar ↔ Gelenekler & Değerler.
          swaps: const [
            (ValueKey('topic-flortoz'), ValueKey('topic-anilar')),
            (ValueKey('topic-anilar'), ValueKey('topic-gelenek_degerler')),
          ],
          children: [
            for (final p in packs)
              ThemeCard(
                key: ValueKey('topic-${p.id}'),
                pack: p,
                onPressed: () => context.push(
                  p.locked
                      ? Routes.premium(source: 'topic')
                      : Routes.theme(p.id),
                ),
              ),
          ],
        ),
      ];
    }

    return AtchaPage(
      maxWidth: AtchaSpace.hub,
      onRefresh: () async {
        ref.invalidate(packCatalogProvider);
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
