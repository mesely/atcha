import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../guides/domain/guide.dart';
import '../../../question/domain/activity_item.dart';
import '../../domain/play_catalog.dart';

/// The world (tint and ink) of a game family by catalog id.
AtchaFamilyWorld familyWorld(BuildContext context, String gameId) =>
    context.colors.family(AtchaFamily.fromKey(gameId) ?? AtchaFamily.predict);

/// The calm world guides live in.
AtchaFamilyWorld guidesWorld(BuildContext context) =>
    context.colors.family(AtchaFamily.guides);

/// Questions a family can serve this couple (its open packs).
int familyQuestionCount(GameFamily game) =>
    [for (final p in game.openPacks) p.questionCount].fold(0, (a, b) => a + b);

String guideCategoryLabel(AppLocalizations l10n, GuideCategory c) =>
    switch (c) {
      GuideCategory.conversation => l10n.guideCategoryConversation,
      GuideCategory.appreciation => l10n.guideCategoryAppreciation,
      GuideCategory.communication => l10n.guideCategoryCommunication,
      GuideCategory.trust => l10n.guideCategoryTrust,
      GuideCategory.repair => l10n.guideCategoryRepair,
      GuideCategory.ritual => l10n.guideCategoryRitual,
    };

/// The object of a guide: its own art key, else its category's.
AtchaObject guideObject(String art, GuideCategory category) => art.isEmpty
    ? AtchaObject.forGuideCategory(category.name)
    : AtchaObject.forArtKey(art);

String playToneLabel(AppLocalizations l10n, Tone tone) => switch (tone) {
  Tone.light => l10n.answerToneLight,
  Tone.deep => l10n.answerToneDeep,
  Tone.flirty => l10n.answerToneFlirty,
};

/// The stage tint of a theme page, by tone: rose for light, mauve for
/// deep, apricot for flirty.
AtchaFamilyWorld themeWorld(BuildContext context, Tone tone) =>
    context.colors.family(switch (tone) {
      Tone.light => AtchaFamily.whoMore,
      Tone.deep => AtchaFamily.predict,
      Tone.flirty => AtchaFamily.thisOrThat,
    });

/// The deep tints image-led cards rotate through: the family worlds' deep
/// wines, so a wall of cards stays one warm family, never a rainbow.
const _panelFamilies = [
  AtchaFamily.predict,
  AtchaFamily.wouldYouRather,
  AtchaFamily.whatWouldYouDo,
  AtchaFamily.thisOrThat,
  AtchaFamily.whoMore,
  AtchaFamily.guess,
  AtchaFamily.redGreen,
];

/// A stable panel world for [key] (an art key, an idea id, a pack id).
AtchaFamilyWorld panelWorld(BuildContext context, String key) {
  final hash = key.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  return context.colors.family(_panelFamilies[hash % _panelFamilies.length]);
}

/// How much taller fixed-height shelves get with the user's text size.
double textGrowth(BuildContext context, {double max = 2}) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: max).scale(1);

/// Hub side inset: the gutter on phones, centring a [maxWidth] column on
/// wide screens.
double hubSide(BuildContext context, {double maxWidth = AtchaSpace.hub}) => math
    .max(AtchaSpace.gutter, (MediaQuery.sizeOf(context).width - maxWidth) / 2);

/// An image-led panel: a world's deep tint, a soft glow of its ink, and a
/// 3D object on its disc. The art half of themes, ideas and guides.
class ArtPanel extends StatelessWidget {
  const ArtPanel({
    super.key,
    required this.object,
    required this.world,
    this.objectSize = 96,
    this.alignment = Alignment.center,
    this.borderRadius = AtchaRadius.lgAll,
    this.tilt = -6,
    this.dimmed = false,
    this.glyph = false,
    this.child,
  });

  final AtchaObject object;
  final AtchaFamilyWorld world;
  final double objectSize;
  final Alignment alignment;
  final BorderRadius borderRadius;
  final double tilt;

  /// A locked item: the object sits back a little.
  final bool dimmed;

  /// A quiet line glyph in the world's ink instead of the 3D object.
  final bool glyph;

  /// Drawn over the panel (badges).
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: borderRadius,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(world.deep, world.ink, 0.10)!,
              Color.lerp(world.deep, colors.backgroundPrimary, 0.45)!,
            ],
          ),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(alignment.x * 0.6, alignment.y * 0.6),
                    radius: 0.9,
                    colors: [
                      world.ink.withValues(alpha: 0.26),
                      world.ink.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: alignment,
              child: Opacity(
                opacity: dimmed ? 0.55 : 1,
                child: glyph
                    ? ObjectGlyph(
                        object,
                        size: objectSize * 0.4,
                        tile: false,
                        color: world.ink,
                      )
                    : ArtObject(
                        object,
                        size: objectSize,
                        tilt: tilt,
                        glow: false,
                        objectScale: 0.62,
                      ),
              ),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}

/// A small champagne lock in a dark disc: premium, never a blocker.
class LockBadge extends StatelessWidget {
  const LockBadge({super.key, this.size = 28, this.label});

  final double size;

  /// Shown beside the lock ("Premium").
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final icon = Icon(
      AtchaIcons.lockFill,
      size: size * 0.5,
      color: colors.champagne,
    );
    return Container(
      height: size,
      constraints: BoxConstraints(minWidth: size),
      padding: label == null
          ? EdgeInsets.zero
          : const EdgeInsets.symmetric(horizontal: AtchaSpace.sm),
      decoration: BoxDecoration(
        color: colors.isLight
            ? colors.paperHighlight.withValues(alpha: 0.9)
            : colors.wine950.withValues(alpha: 0.72),
        borderRadius: AtchaRadius.pillAll,
        border: Border.all(color: colors.champagne.withValues(alpha: 0.35)),
      ),
      child: label == null
          ? Center(child: icon)
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(width: AtchaSpace.xs),
                Text(
                  label!,
                  style: context.type.caption.copyWith(color: colors.champagne),
                ),
              ],
            ),
    );
  }
}

/// A row of quiet metadata: glyph + text pairs separated by space.
class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.items, this.color, this.style});

  final List<(IconData?, String)> items;
  final Color? color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.inkTertiary;
    final textStyle = (style ?? context.type.footnote).copyWith(color: fg);
    return Wrap(
      spacing: AtchaSpace.md,
      runSpacing: AtchaSpace.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (icon, text) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AtchaIcons.scaled(context, 14), color: fg),
                const SizedBox(width: AtchaSpace.xs),
              ],
              Flexible(child: Text(text, style: textStyle)),
            ],
          ),
      ],
    );
  }
}
