import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../session/presentation/session_controller.dart';
import '../data/pack_catalog_repository.dart';
import '../domain/pack_catalog.dart';
import 'play_format.dart';

/// Every theme (content pack) to browse. Themes are grouped into open
/// (playable) and locked (premium). Each card shows its art object, title,
/// description, question count and game count, creating visual variety
/// through the art rather than identical burgundy rectangles.
///
/// The first open theme gets a featured treatment; the rest tile below it.
class ThemesScreen extends ConsumerWidget {
  const ThemesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(_catalogProvider);
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AtchaRefresh(
          onRefresh: () async => ref.invalidate(_catalogProvider),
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
                      _BackHeader(title: l10n.playThemesTitle),
                      const SizedBox(height: AtchaSpace.md),
                      Text(
                        l10n.playThemesLead,
                        style: context.type.body.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.x2l),
                      ..._body(context, catalog),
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

  List<Widget> _body(BuildContext context, AsyncValue<PackCatalog> catalog) {
    final data = catalog.value;
    if (data == null) {
      if (catalog.hasError && !catalog.isLoading) {
        return [
          ErrorState(
            message: mapError(catalog.error!).message(context.l10n),
            onRetry: () {},
          ),
        ];
      }
      return const [_ThemesSkeleton()];
    }
    if (data.packs.isEmpty) {
      return [
        const SizedBox(height: AtchaSpace.x3l),
        EmptyState(
          title: context.l10n.playThemesEmptyTitle,
          message: context.l10n.playThemesEmptyBody,
          art: const ArtObject(AtchaObject.sparkles, size: 96),
        ),
      ];
    }

    final open = data.open;
    final locked = [
      for (final p in data.packs)
        if (p.locked) p,
    ];
    return [
      if (open.isNotEmpty) ...[
        // Featured first theme.
        _FeaturedTheme(pack: open.first),
        const SizedBox(height: AtchaSpace.lg),
        // Rest as a visual grid.
        for (final (i, pack) in open.skip(1).indexed) ...[
          if (i > 0) const SizedBox(height: AtchaSpace.md),
          _ThemeCard(pack: pack),
        ],
      ],
      if (locked.isNotEmpty) ...[
        const SizedBox(height: AtchaSpace.x3l),
        SectionHeader(title: context.l10n.playThemesPremium),
        const SizedBox(height: AtchaSpace.md),
        for (final (i, pack) in locked.indexed) ...[
          if (i > 0) const SizedBox(height: AtchaSpace.md),
          _ThemeCard(pack: pack, locked: true),
        ],
      ],
    ];
  }
}

/// Back button + title.
class _BackHeader extends StatelessWidget {
  const _BackHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      AtchaIconButton(
        icon: AtchaIcons.back,
        semanticLabel: context.l10n.commonClose,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      const SizedBox(width: AtchaSpace.sm),
      Expanded(
        child: Semantics(
          header: true,
          child: Text(
            title,
            style: context.type.title2.copyWith(
              color: context.colors.textPrimary,
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
      ),
    ],
  );
}

/// The first open theme, elevated.
class _FeaturedTheme extends StatelessWidget {
  const _FeaturedTheme({required this.pack});

  final ThemePack pack;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final art = AtchaObject.forPack(pack.id);
    final title = localized(context, pack.title);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        HeroCard(
          onPressed: () => context.push(Routes.theme(pack.id)),
          semanticLabel: title,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Eyebrow.parts([
                context.l10n.playThemesFeatured,
                '${pack.questionCount} ${context.l10n.playThemesQuestions}',
              ]),
              const SizedBox(height: AtchaSpace.lg),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: AtchaSpace.x5l,
                ),
                child: Text(
                  title,
                  style: type.display.copyWith(color: colors.textOnInverse),
                  textScaler: AtchaType.displayScaler(context),
                ),
              ),
              const SizedBox(height: AtchaSpace.md),
              Text(
                localized(context, pack.description),
                style: type.body.copyWith(
                  color: colors.textOnInverseSecondary,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AtchaSpace.lg),
              Wrap(
                spacing: AtchaSpace.sm,
                runSpacing: AtchaSpace.sm,
                children: [
                  _Chip('${pack.games.length} ${context.l10n.playThemesGames}'),
                  if (pack.guideCount > 0)
                    _Chip(
                      '${pack.guideCount} ${context.l10n.playThemesGuides}',
                    ),
                ],
              ),
            ],
          ),
        ),
        PositionedDirectional(
          top: -AtchaSpace.lg,
          end: -AtchaSpace.sm,
          child: ArtObject(
            art,
            size: AtchaSpace.x5l + AtchaSpace.lg,
            tilt: 10,
            glowColor: colors.champagne,
          ),
        ),
      ],
    );
  }
}

/// A standard pack card: art object, title, stats.
class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.pack, this.locked = false});

  final ThemePack pack;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final art = AtchaObject.forPack(pack.id);
    final title = localized(context, pack.title);
    return AtchaPressable(
      onPressed: locked
          ? () => context.push(Routes.premium(source: 'theme'))
          : () => context.push(Routes.theme(pack.id)),
      semanticLabel: title,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.base,
        padding: const EdgeInsets.all(AtchaSpace.xl),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          color: state.highlighted
              ? colors.wine600
              : colors.wine700,
          border: Border.all(
            color: locked
                ? colors.rose.withValues(alpha: 0.2)
                : colors.wine500.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            ArtObject(
              locked ? AtchaObject.locked : art,
              size: 56,
              tilt: locked ? 0 : 6,
              glowColor: colors.rose,
            ),
            const SizedBox(width: AtchaSpace.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.headline.copyWith(
                      color: locked
                          ? colors.textSecondary
                          : colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    localized(context, pack.description),
                    style: type.caption.copyWith(
                      color: colors.textTertiary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    '${pack.questionCount} ${context.l10n.playThemesQuestions}'
                    '${pack.games.isNotEmpty ? ' · ${pack.games.length} ${context.l10n.playThemesGames}' : ''}',
                    style: type.eyebrow.copyWith(
                      color: colors.textTertiary,
                    ),
                  ),
                ],
              ),
            ),
            if (locked)
              Icon(
                AtchaIcons.locked,
                size: AtchaIcons.size,
                color: colors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AtchaSpace.md,
      vertical: AtchaSpace.xs,
    ),
    decoration: BoxDecoration(
      borderRadius: AtchaRadius.pillAll,
      color: context.colors.textOnInverse.withValues(alpha: 0.12),
    ),
    child: Text(
      label,
      style: context.type.eyebrow.copyWith(
        color: context.colors.textOnInverseSecondary,
      ),
    ),
  );
}

class _ThemesSkeleton extends StatelessWidget {
  const _ThemesSkeleton();

  @override
  Widget build(BuildContext context) => Skeleton(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SkeletonBox(height: 220, radius: AtchaRadius.lgAll),
        const SizedBox(height: AtchaSpace.lg),
        for (var i = 0; i < 4; i++) ...[
          const SkeletonBox(height: 100, radius: AtchaRadius.lgAll),
          const SizedBox(height: AtchaSpace.md),
        ],
      ],
    ),
  );
}

final _catalogProvider = FutureProvider.autoDispose<PackCatalog>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  return ref.watch(packCatalogRepositoryProvider).fetch();
});
