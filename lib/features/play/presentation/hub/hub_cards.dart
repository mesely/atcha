import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../guides/domain/guide.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../../question/domain/activity_item.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/play_catalog.dart';
import '../play_format.dart';
import 'play_visuals.dart';

/// A theme as an image-led card: the pack's object on its tinted panel,
/// the title and one line of meta underneath (bare type, no box).
class ThemeCard extends StatelessWidget {
  const ThemeCard({
    super.key,
    required this.pack,
    required this.onPressed,
    this.panelHeight = 132,
  });

  final ThemePack pack;
  final VoidCallback onPressed;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, pack.title);
    final meta = playToneLabel(l10n, pack.tone);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        title,
        meta,
        if (pack.locked) l10n.playLockedPremium,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: panelHeight,
            child: ArtPanel(
              object: AtchaObject.forPack(pack.id),
              world: context.colors.family(AtchaFamily.predict),
              objectSize: panelHeight * 0.86,
              dimmed: pack.locked,
              child: pack.locked
                  ? const Positioned(
                      top: AtchaSpace.sm,
                      right: AtchaSpace.sm,
                      child: LockBadge(),
                    )
                  : null,
            ),
          ),
          const SizedBox(height: AtchaSpace.sm + 2),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          const SizedBox(height: AtchaSpace.xxs),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.footnote.copyWith(color: colors.textTertiary),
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
  });

  final GuideSummary guide;
  final VoidCallback onPressed;

  /// Fill the height the parent gives (shelves); otherwise wrap.
  final bool expand;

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
      padding: const EdgeInsets.fromLTRB(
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
                  ExcludeSemantics(
                    child: Transform.translate(
                      offset: const Offset(0, -AtchaSpace.xs),
                      child: ObjectGlyph(
                        guideObject(guide.art, guide.category),
                        size: 40,
                        onPaper: true,
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.title3.copyWith(color: context.ink),
              ),
              const SizedBox(height: AtchaSpace.xs),
              Text(
                localized(context, guide.subtitle),
                maxLines: 2,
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

/// A game family tile: the family's world, its object, the title, the
/// one-line promise and how many questions wait in it.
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
    final meta = game.playable && !locked
        ? playToneLabel(l10n, Tone.light)
        : l10n.playLockedPremium;
    final object = Transform.translate(
      offset: const Offset(-AtchaSpace.sm, 0),
      child: ArtObject(
        AtchaObject.forGameType(game.id),
        size: 72,
        glowColor: world.ink,
        objectScale: 0.7,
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
        fallback: object,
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
    final metaRow = Row(
      children: [
        if (!game.playable && !locked) ...[
          Icon(
            AtchaIcons.lockFill,
            size: AtchaIcons.scaled(context, 13),
            color: colors.champagne,
          ),
          const SizedBox(width: AtchaSpace.xs),
        ],
        if (locked)
          const AtchaPlusPill(dense: true)
        else
          Flexible(
            child: Text(meta, style: type.caption.copyWith(color: world.ink)),
          ),
      ],
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $promise. $meta',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: world.tileGradient,
          border: Border.all(
            color: world.ink.withValues(alpha: state.highlighted ? 0.4 : 0.14),
          ),
        ),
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
                              const SizedBox(height: AtchaSpace.md),
                              metaRow,
                            ],
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.md),
                        SizedBox(width: 112, height: 96, child: art(96)),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // A fixed height: the tile grid measures rows by
                        // their intrinsic height, which the art's layout
                        // cannot report.
                        SizedBox(height: 76, child: art(76)),
                        const SizedBox(height: AtchaSpace.xs),
                        ...texts,
                        const Spacer(),
                        const SizedBox(height: AtchaSpace.md),
                        metaRow,
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
