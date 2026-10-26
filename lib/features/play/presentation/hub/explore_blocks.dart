import 'package:flutter/material.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/play_catalog.dart';
import '../play_format.dart';
import 'play_visuals.dart';

/// The hero of Keşfet: one recommendation on warm paper, with a cast member
/// stepping out of its corner. Everything else on the screen is quieter.
class ExploreHero extends StatelessWidget {
  const ExploreHero({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.line,
    required this.action,
    required this.onPressed,
    this.hue = AtchaHue.play,
  });

  final String eyebrow;
  final String title;
  final String line;
  final String action;
  final VoidCallback onPressed;
  final AtchaHue hue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final tone = colors.hue(hue);
    final textScaled = MediaQuery.textScalerOf(context).scale(13) > 19.5;
    return Padding(
      // Room for the figure to rise above the paper.
      padding: const EdgeInsets.only(top: AtchaSpace.x2l),
      child: Semantics(
        container: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            PaperCard(
              hue: hue,
              padding: EdgeInsets.fromLTRB(
                AtchaSpace.xl,
                AtchaSpace.xl,
                textScaled ? AtchaSpace.xl : 158,
                AtchaSpace.xl,
              ),
              borderRadius: AtchaRadius.xlAll,
              child: Builder(
                builder: (context) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localUpper(context, eyebrow),
                      style: type.overline.copyWith(color: tone.deepInk),
                    ),
                    const SizedBox(height: AtchaSpace.sm),
                    Text(
                      title,
                      style: type.moment.copyWith(
                        fontSize: 24,
                        height: 1.15,
                        color: colors.onPaper,
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.sm),
                    Text(
                      line,
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                      style: type.footnote.copyWith(
                        color: colors.onPaperSecondary,
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.lg),
                    AtchaButton.primary(
                      label: action,
                      trailingIcon: AtchaIcons.forward,
                      expand: false,
                      onPressed: onPressed,
                    ),
                  ],
                ),
              ),
            ),
            if (!textScaled)
              const PositionedDirectional(
                end: AtchaSpace.sm,
                bottom: AtchaSpace.sm,
                child: PairArt(AtchaPairArt.stand, height: 214),
              ),
          ],
        ),
      ),
    );
  }
}

/// One quick activity as a row on the canvas: its art, its name, a line, and
/// a hairline under it. No box.
class FamilyRow extends StatelessWidget {
  const FamilyRow({
    super.key,
    required this.game,
    required this.onPressed,
    this.locked = false,
    this.last = false,
  });

  final GameFamily game;
  final bool locked;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, game.title);
    // One short line, never the family's promise (the game page carries
    // that): what kind of round it is and how long.
    final meta = [
      playModeLabel(l10n, game.mode),
      l10n.playRoundSize(game.roundSize),
    ].join('  ·  ');
    final world = colors.family(AtchaFamily.thisOrThat);
    final art = switch (AtchaArtwork.forGameType(game.id)) {
      final a? => AtchaArt(a, maxHeight: 56),
      null => ObjectGlyph(
        AtchaObject.forGameType(game.id),
        size: 56,
        color: world.ink,
      ),
    };
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        title,
        meta,
        if (locked) l10n.playLockedPremium,
      ].join('. '),
      excludeChildSemantics: true,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
            child: Row(
              children: [
                SizedBox(width: 72, height: 56, child: art),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        meta,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.footnote.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AtchaSpace.sm),
                if (locked)
                  const AtchaPlusPill(dense: true)
                else
                  Icon(
                    AtchaIcons.chevron,
                    size: AtchaIcons.scaled(context, 18),
                    color: colors.textTertiary,
                  ),
              ],
            ),
          ),
          if (!last) const CanvasRule(),
        ],
      ),
    );
  }
}

/// Topics as a row of round medallions: the pair, a prop, a colour, a name.
class CategoryRail extends StatelessWidget {
  const CategoryRail({
    super.key,
    required this.packs,
    required this.onSelected,
    required this.side,
  });

  final List<ThemePack> packs;
  final ValueChanged<ThemePack> onSelected;
  final double side;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    final growth = MediaQuery.textScalerOf(context).scale(13) / 13;
    return SizedBox(
      height: 76 + AtchaSpace.sm + 36 * growth.clamp(1.0, 2.0),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: side),
        itemCount: packs.length,
        separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.lg),
        itemBuilder: (context, i) {
          final pack = packs[i];
          final title = localized(context, pack.title);
          return AtchaPressable(
            onPressed: () => onSelected(pack),
            semanticLabel: [
              title,
              if (pack.locked) context.l10n.playLockedPremium,
            ].join(', '),
            excludeChildSemantics: true,
            builder: (context, state) => SizedBox(
              width: 84,
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      TopicMedal(pack.id),
                      if (pack.locked)
                        const Positioned(
                          right: 0,
                          top: 0,
                          child: LockDot(),
                        ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.footnote.copyWith(
                      color: colors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
