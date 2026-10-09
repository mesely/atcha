import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/design.dart';
import '../../question/domain/activity_item.dart';
import '../domain/pack_catalog.dart';
import 'hub/hub_cards.dart';
import 'hub/theme_providers.dart';

/// Every theme to browse, grouped by tone: light, deep and (when both
/// opted in) flirty. Image-led cards; locked themes say so quietly.
class ThemesScreen extends ConsumerWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
      content = [
        for (final tone in Tone.values)
          if (_ofTone(data, tone) case final packs when packs.isNotEmpty) ...[
            const SizedBox(height: atchaSectionGap),
            SectionHeader(title: _toneTitle(context, tone)),
            const SizedBox(height: AtchaSpace.lg),
            AtchaGrid(
              minTileWidth: 150,
              runSpacing: AtchaSpace.xl,
              children: [
                for (final p in packs)
                  ThemeCard(
                    pack: p,
                    onPressed: () => context.push(
                      p.locked
                          ? Routes.premium(source: 'topic')
                          : Routes.theme(p.id),
                    ),
                  ),
              ],
            ),
          ],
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

  static List<ThemePack> _ofTone(PackCatalog data, Tone tone) => [
    for (final p in data.packs)
      if (p.tone == tone) p,
  ];

  static String _toneTitle(BuildContext context, Tone tone) => switch (tone) {
    Tone.light => context.l10n.themeToneLightTitle,
    Tone.deep => context.l10n.themeToneDeepTitle,
    Tone.flirty => context.l10n.themeToneFlirtyTitle,
  };
}
