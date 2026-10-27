import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/play_catalog.dart';
import '../../domain/topic_bond.dart';
import '../play_format.dart';
import 'hub_cards.dart';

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
    // The picture sits in one rounded rectangle for every game, so a strip of
    // hearts and a pair of pebbles carry the same weight on the left.
    final art = EditorialTile(
      paper: true,
      child: switch (AtchaArtwork.forGameType(game.id)) {
        final a? => AtchaArt(a, maxHeight: 48),
        null => ObjectGlyph(
          AtchaObject.forGameType(game.id),
          color: colors.roseDeep,
        ),
      },
    );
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
                art,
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

/// Topics as a grid of round medallions: the pair, a prop, a colour, a name,
/// the stars of the couple's stage. Three across (four on a wide window); a
/// short last row keeps the column width and sits in the middle, so the grid
/// never ends in a hole. [glance] cuts it to whole rows holding at least that
/// many (Keşfet shows six, or eight across four columns; "Tümü" opens the
/// rest).
class TopicMedalGrid extends StatelessWidget {
  const TopicMedalGrid({
    super.key,
    required this.packs,
    required this.onSelected,
    required this.bondOf,
    this.glance,
  });

  final List<ThemePack> packs;
  final ValueChanged<ThemePack> onSelected;

  /// The couple's bond in a topic, for its stars and stage.
  final TopicBond Function(ThemePack) bondOf;
  final int? glance;

  /// How many medallions sit across a row of [width]: three (four on a wide
  /// window), two when large text would break a name inside itself.
  static int columnsFor(BuildContext context, double width) {
    if (MediaQuery.textScalerOf(context).scale(12) / 12 >= 1.4) return 2;
    return width >= 520 ? 4 : 3;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final columns = columnsFor(context, c.maxWidth);
        const gap = AtchaSpace.md;
        final cell = (c.maxWidth - gap * (columns - 1)) / columns;
        final shown = glance == null
            ? packs
            : packs.take((glance! / columns).ceil() * columns).toList();
        return BalancedGrid(
          columns: columns,
          minTileWidth: 72,
          runSpacing: AtchaSpace.xl,
          evenRows: true,
          partialRow: PartialRow.center,
          children: [
            for (final p in shown)
              ThemeCard(
                key: ValueKey('topic-${p.id}'),
                pack: p,
                bond: bondOf(p),
                medalSize: (cell - AtchaSpace.lg).clamp(72.0, 104.0),
                onPressed: () => onSelected(p),
              ),
          ],
        );
      },
    );
  }
}
