import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../guides/data/guides_repository.dart';
import '../../guides/domain/guide.dart';
import '../../session/presentation/session_controller.dart';
import '../data/pack_catalog_repository.dart';
import '../domain/pack_catalog.dart';
import 'play_format.dart';

/// One theme (content pack): its games and guides. The header is editorial
/// with the pack's art object and metadata; below it the available game
/// families tile, and any guides for this pack are listed.
class ThemeScreen extends ConsumerWidget {
  const ThemeScreen({super.key, required this.packId});

  final String packId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(_catalogProvider);
    final guideCatalog = ref.watch(_guidesCatalogProvider);
    final l10n = context.l10n;
    final pack = catalog.value?.pack(packId);
    final guides = guideCatalog.value?.forPack(packId) ?? const [];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: () async {
            ref
              ..invalidate(_catalogProvider)
              ..invalidate(_guidesCatalogProvider);
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.gutter,
              AtchaSpace.lg,
              AtchaSpace.gutter,
              AtchaSpace.x3l,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AtchaSpace.readable,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          AtchaIconButton(
                            icon: AtchaIcons.back,
                            semanticLabel: l10n.commonClose,
                            onPressed: () =>
                                Navigator.of(context).maybePop(),
                          ),
                          const Spacer(),
                        ],
                      ),
                      const SizedBox(height: AtchaSpace.lg),
                      ..._body(context, catalog, pack, guides),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _body(
    BuildContext context,
    AsyncValue<PackCatalog> catalog,
    ThemePack? pack,
    List<GuideSummary> guides,
  ) {
    if (pack == null) {
      if (catalog.hasError && !catalog.isLoading) {
        return [
          ErrorState(
            message: mapError(catalog.error!).message(context.l10n),
            onRetry: () {},
          ),
        ];
      }
      return const [_ThemeSkeleton()];
    }

    final colors = context.colors;
    final type = context.type;
    final art = AtchaObject.forPack(pack.id);
    final title = localized(context, pack.title);

    return [
      // Hero header with art.
      Stack(
        clipBehavior: Clip.none,
        children: [
          PaperCard(
            padding: const EdgeInsets.fromLTRB(
              AtchaSpace.xl,
              AtchaSpace.x2l,
              AtchaSpace.xl,
              AtchaSpace.x2l,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow.parts([
                  '${pack.questionCount} ${context.l10n.playThemesQuestions}',
                  if (pack.guideCount > 0)
                    '${pack.guideCount} ${context.l10n.playThemesGuides}',
                ]),
                const SizedBox(height: AtchaSpace.lg),
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    end: AtchaSpace.x5l,
                  ),
                  child: Text(
                    title,
                    style: type.display.copyWith(color: colors.onPaper),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                ),
                const SizedBox(height: AtchaSpace.md),
                Text(
                  localized(context, pack.description),
                  style: type.body.copyWith(
                    color: colors.onPaperSecondary,
                  ),
                ),
                if (pack.tone == Tone.flirty) ...[
                  const SizedBox(height: AtchaSpace.md),
                  Row(
                    children: [
                      Icon(
                        AtchaIcons.warningCircle,
                        size: AtchaIcons.sizeSmall,
                        color: colors.roseDeep,
                      ),
                      const SizedBox(width: AtchaSpace.xs),
                      Text(
                        context.l10n.answerToneFlirty,
                        style: type.caption.copyWith(color: colors.roseDeep),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          PositionedDirectional(
            top: -AtchaSpace.xl,
            end: -AtchaSpace.sm,
            child: ArtObject(
              art,
              size: AtchaSpace.x5l + AtchaSpace.x2l,
              tilt: 10,
              glowColor: colors.champagne,
            ),
          ),
        ],
      ),
      const SizedBox(height: AtchaSpace.x3l),
      // Game families.
      if (pack.games.isNotEmpty) ...[
        SectionHeader(title: context.l10n.playOtherGames),
        const SizedBox(height: AtchaSpace.md),
        for (final (i, game) in pack.games.indexed) ...[
          _GameFamilyRow(
            game: game,
            packId: packId,
            divider: i < pack.games.length - 1,
          ),
        ],
      ],
      // Guides in this theme.
      if (guides.isNotEmpty) ...[
        const SizedBox(height: AtchaSpace.x3l),
        SectionHeader(title: context.l10n.playThemeGuides),
        const SizedBox(height: AtchaSpace.md),
        for (final (i, guide) in guides.indexed)
          _GuideRow(guide: guide, divider: i < guides.length - 1),
      ],
    ];
  }
}

class _GameFamilyRow extends StatelessWidget {
  const _GameFamilyRow({
    required this.game,
    required this.packId,
    required this.divider,
  });

  final ThemeGame game;
  final String packId;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return AtchaListTile(
      title: localized(context, game.title),
      subtitle: playModeLabel(context.l10n, game.mode),
      value: '${game.questionCount} ${context.l10n.playThemesQuestions}',
      onPressed: () => context.push(Routes.game(game.id)),
      divider: divider,
    );
  }
}

class _GuideRow extends StatelessWidget {
  const _GuideRow({required this.guide, required this.divider});

  final GuideSummary guide;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return AtchaListTile(
      title: localized(context, guide.title),
      subtitle: localized(context, guide.subtitle),
      value: guide.locked ? context.l10n.playLockedPremium : null,
      onPressed: guide.locked
          ? () => context.push(Routes.premium(source: 'guide'))
          : () => context.push(Routes.guide(guide.id)),
      divider: divider,
    );
  }
}

class _ThemeSkeleton extends StatelessWidget {
  const _ThemeSkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SkeletonBox(height: 240, radius: AtchaRadius.lgAll),
        const SizedBox(height: AtchaSpace.x3l),
        const SkeletonBox(width: 120, height: 18),
        const SizedBox(height: AtchaSpace.lg),
        for (var i = 0; i < 4; i++) ...[
          SkeletonBox.lines(2),
          const SizedBox(height: AtchaSpace.xl),
        ],
      ],
    ),
  );
}

final _catalogProvider = FutureProvider.autoDispose<PackCatalog>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(packCatalogRepositoryProvider).fetch();
});

final _guidesCatalogProvider = FutureProvider.autoDispose<GuideCatalog>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(guidesRepositoryProvider).fetchCatalog();
});
