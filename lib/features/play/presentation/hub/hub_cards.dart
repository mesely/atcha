import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../guides/domain/guide.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/play_catalog.dart';
import '../play_format.dart';
import 'play_visuals.dart';

/// A theme as an image-led card: the pack's object on its tinted panel,
/// the title underneath (bare type, no box). No counts: a topic is a
/// mood to pick, not a quantity.
class ThemeCard extends StatelessWidget {
  const ThemeCard({super.key, required this.pack, required this.onPressed});

  final ThemePack pack;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, pack.title);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        title,
        if (pack.locked) l10n.playLockedPremium,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // The same visual weight as a quiz or game family's art.
          AspectRatio(
            aspectRatio: 1.3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: AtchaRadius.lgAll,
                  child: TopicArt(pack.id),
                ),
                if (pack.locked)
                  const Positioned(
                    top: AtchaSpace.sm,
                    right: AtchaSpace.sm,
                    child: LockBadge(),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: type.subhead.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// A guide as calm, editorial paper: category, title, the promise, and
/// how long it takes. Longer-form than a game tile on purpose.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.guide,
    required this.onPressed,
    this.expand = false,
    this.compact = false,
  });

  final GuideSummary guide;
  final VoidCallback onPressed;

  /// Fill the height the parent gives (shelves); otherwise wrap.
  final bool expand;

  /// Keşfet's shelf: a wider, lower cover and fewer words, so journeys sit
  /// under the main content instead of competing with it.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = localized(context, guide.title);
    final category = guideCategoryLabel(l10n, guide.category);
    final minutes = l10n.guideMinutes(guide.minutes);
    final steps = l10n.guideStepCount(guide.stepCount);
    return PaperCard(
      onPressed: onPressed,
      semanticLabel: [
        category,
        title,
        minutes,
        steps,
        if (guide.locked) l10n.playLockedPremium,
      ].join(', '),
      padding: compact
          ? const EdgeInsets.all(AtchaSpace.md)
          : const EdgeInsets.fromLTRB(
              AtchaSpace.lg + 2,
              AtchaSpace.lg + 2,
              AtchaSpace.lg + 2,
              AtchaSpace.lg,
            ),
      child: Builder(
        builder: (context) {
          final type = context.type;
          final colors = context.colors;
          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: AtchaRadius.smAll,
                child: AspectRatio(
                  aspectRatio: compact ? 2.2 : 1.5,
                  child: GuideArt(guide.id, guide.category, guide.art),
                ),
              ),
              SizedBox(height: compact ? AtchaSpace.sm : AtchaSpace.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AtchaSpace.xs),
                      child: Text(
                        category.toUpperCase(),
                        style: type.overline.copyWith(color: colors.roseDeep),
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: (compact ? type.headline : type.title3).copyWith(
                  color: context.ink,
                ),
              ),
              const SizedBox(height: AtchaSpace.xs),
              Text(
                localized(context, guide.subtitle),
                maxLines: compact ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: type.subhead.copyWith(color: context.inkSecondary),
              ),
              if (expand)
                const Spacer()
              else
                const SizedBox(height: AtchaSpace.md),
              Row(
                children: [
                  Expanded(
                    child: MetaRow(
                      items: [
                        (AtchaIcons.waiting, minutes),
                        (AtchaIcons.steps, steps),
                      ],
                    ),
                  ),
                  if (guide.locked)
                    const AtchaPlusPill(onPaper: true, dense: true)
                  else if (guide.activeSessionId != null)
                    _PaperPill(label: l10n.guideInProgressBadge)
                  else if (guide.completedCount > 0)
                    Icon(
                      AtchaIcons.successFill,
                      size: AtchaIcons.scaled(context, 16),
                      color: colors.onPaperSecondary,
                    ),
                ],
              ),
            ],
          );
          return content;
        },
      ),
    );
  }
}

class _PaperPill extends StatelessWidget {
  const _PaperPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.sm,
        vertical: AtchaSpace.xxs,
      ),
      decoration: BoxDecoration(
        color: colors.roseDeep.withValues(alpha: 0.12),
        borderRadius: AtchaRadius.pillAll,
      ),
      child: Text(
        label,
        style: context.type.caption.copyWith(color: colors.roseDeep),
      ),
    );
  }
}

/// The glass every Keşfet tile wears (quizzes, games, the weekly duel):
/// the family's tinted gradient, a soft light from the top-left corner and
/// a hairline that brightens on press. One level of transparency for all.
BoxDecoration exploreTileDecoration(
  AtchaFamilyWorld world, {
  required bool highlighted,
}) => BoxDecoration(
  borderRadius: AtchaRadius.lgAll,
  gradient: world.tileGradient,
  border: Border.all(
    color: world.ink.withValues(alpha: highlighted ? 0.42 : 0.2),
  ),
);

/// The frosted sheen over a Keşfet tile (see [exploreTileDecoration]).
class ExploreTileSheen extends StatelessWidget {
  const ExploreTileSheen({super.key, required this.world});

  final AtchaFamilyWorld world;

  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            right: -70,
            top: -70,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    world.ink.withValues(alpha: 0.18),
                    world.ink.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.center,
                colors: [
                  Colors.white.withValues(alpha: 0.07),
                  Colors.white.withValues(alpha: 0),
                ],
              ),
            ),
            child: const SizedBox.expand(),
          ),
        ],
      ),
    ),
  );
}

/// A game family tile: the family's world, its object, the title and the
/// one-line promise. Nothing under it when it is open; the Atcha+ pill
/// only when the couple does not have it.
class FamilyTile extends StatelessWidget {
  const FamilyTile({
    super.key,
    required this.game,
    required this.onPressed,
    this.locked = false,
  });

  final GameFamily game;
  final bool locked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final world = context.colors.family(AtchaFamily.thisOrThat);
    final title = localized(context, game.title);
    final promise = localized(context, game.subtitle);
    final object = Transform.translate(
      offset: const Offset(-AtchaSpace.sm, 0),
      child: ObjectGlyph(
        AtchaObject.forGameType(game.id),
        size: 72,
        color: world.ink,
      ),
    );
    // An odd last family spans the row: text beside its art.
    final wide = AtchaGridSpan.of(context);
    // The family's bespoke hero once built; its 3D object until then.
    Widget art(double height) => switch (AtchaArtwork.forGameType(game.id)) {
      final a? => AtchaArt(
        a,
        maxHeight: height,
        alignment: wide ? Alignment.center : Alignment.centerLeft,
      ),
      null => object,
    };
    final texts = [
      Text(title, style: type.headline.copyWith(color: colors.textPrimary)),
      const SizedBox(height: AtchaSpace.xs),
      Text(
        promise,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: type.footnote.copyWith(color: colors.textSecondary),
      ),
    ];
    const metaRow = Row(children: [AtchaPlusPill(dense: true)]);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        title,
        promise,
        if (locked) l10n.playLockedPremium,
      ].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        clipBehavior: Clip.antiAlias,
        decoration: exploreTileDecoration(
          world,
          highlighted: state.highlighted,
        ),
        child: Stack(
          children: [
            ExploreTileSheen(world: world),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.lg,
                AtchaSpace.md,
                AtchaSpace.lg,
                AtchaSpace.lg,
              ),
              child: wide
                  ? Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ...texts,
                              if (locked) ...[
                                const SizedBox(height: AtchaSpace.md),
                                metaRow,
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.md),
                        SizedBox(width: 112, height: 96, child: art(96)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      // Open: art and words sit centred in the tile; locked:
                      // the pill keeps the bottom edge.
                      mainAxisAlignment: locked
                          ? MainAxisAlignment.start
                          : MainAxisAlignment.center,
                      children: [
                        // A fixed height: the tile grid measures rows by
                        // their intrinsic height, which the art's layout
                        // cannot report.
                        SizedBox(height: 76, child: art(76)),
                        const SizedBox(height: AtchaSpace.xs),
                        ...texts,
                        if (locked) ...[
                          const Spacer(),
                          const SizedBox(height: AtchaSpace.md),
                          metaRow,
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
