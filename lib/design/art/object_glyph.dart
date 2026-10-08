import 'package:flutter/widgets.dart';
import 'package:forui_phosphor/forui_phosphor.dart';

import '../components/feedback.dart';
import '../theme.dart';
import 'atcha_object.dart';

/// The quiet stand-in for an [AtchaObject]: one duotone line glyph in the
/// theme's accent on a soft tinted tile, instead of the colourful 3D object.
///
/// Used where many objects sit together (guides, date ideas, asking, notes,
/// Premium), so lists read as part of the theme rather than an emoji sheet.
/// Decorative unless [semanticLabel] is given.
class ObjectGlyph extends StatelessWidget {
  const ObjectGlyph(
    this.object, {
    super.key,
    this.size = 44,
    this.onPaper = false,
    this.tile = true,
    this.color,
    this.semanticLabel,
  });

  final AtchaObject object;

  /// Side of the tile; the glyph is about half of it.
  final double size;

  /// Ink for the ivory paper card instead of the theme's world.
  final bool onPaper;

  /// Draws the tinted tile behind the glyph.
  final bool tile;

  /// Overrides the theme's accent ink.
  final Color? color;

  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = color ?? (onPaper ? colors.partnerOnPaper : colors.rose);
    final glyph = AtchaIcon(
      glyphOf(object),
      variant: AtchaIconVariant.duotone,
      size: tile ? size * 0.5 : size,
      color: ink,
      duotoneOpacity: 0.22,
    );
    final child = tile
        ? Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ink.withValues(alpha: onPaper ? 0.09 : 0.13),
              borderRadius: BorderRadius.circular(size * 0.32),
            ),
            child: glyph,
          )
        : SizedBox.square(
            dimension: size,
            child: Center(child: glyph),
          );
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: child);
    return Semantics(image: true, label: label, child: child);
  }

  /// One glyph per object, so the same thing always reads the same way.
  static IconData glyphOf(AtchaObject object) => switch (object) {
    AtchaObject.hotBeverage || AtchaObject.teacup => FPhosphorIcons.coffee,
    AtchaObject.croissant => FPhosphorIcons.bread,
    AtchaObject.cooking => FPhosphorIcons.cookingPot,
    AtchaObject.pizza => FPhosphorIcons.pizza,
    AtchaObject.shortcake || AtchaObject.birthdayCake => FPhosphorIcons.cake,
    AtchaObject.wineGlass ||
    AtchaObject.clinkingGlasses ||
    AtchaObject.bottleWithPoppingCork => FPhosphorIcons.wine,
    AtchaObject.basket => FPhosphorIcons.basket,
    AtchaObject.sunrise => FPhosphorIcons.sunHorizon,
    AtchaObject.telescope => FPhosphorIcons.binoculars,
    AtchaObject.crescentMoon => FPhosphorIcons.moonStars,
    AtchaObject.beachUmbrella => FPhosphorIcons.umbrella,
    AtchaObject.mountain => FPhosphorIcons.mountains,
    AtchaObject.evergreenTree => FPhosphorIcons.tree,
    AtchaObject.bicycle => FPhosphorIcons.bicycle,
    AtchaObject.hikingBoot => FPhosphorIcons.boot,
    AtchaObject.locomotive => FPhosphorIcons.train,
    AtchaObject.automobile => FPhosphorIcons.car,
    AtchaObject.worldMap => FPhosphorIcons.mapTrifold,
    AtchaObject.classicalBuilding => FPhosphorIcons.bank,
    AtchaObject.performingArts => FPhosphorIcons.maskHappy,
    AtchaObject.popcorn => FPhosphorIcons.popcorn,
    AtchaObject.headphone => FPhosphorIcons.headphones,
    AtchaObject.mirrorBall => FPhosphorIcons.discoBall,
    AtchaObject.openBook => FPhosphorIcons.bookOpen,
    AtchaObject.loveLetter ||
    AtchaObject.envelope => FPhosphorIcons.envelopeSimple,
    AtchaObject.camera => FPhosphorIcons.camera,
    AtchaObject.pottedPlant || AtchaObject.seedling => FPhosphorIcons.plant,
    AtchaObject.candle || AtchaObject.fire => FPhosphorIcons.flame,
    AtchaObject.gameDie => FPhosphorIcons.diceFive,
    AtchaObject.puzzlePiece => FPhosphorIcons.puzzlePiece,
    AtchaObject.tennis => FPhosphorIcons.tennisBall,
    AtchaObject.bathtub => FPhosphorIcons.bathtub,
    AtchaObject.laptop => FPhosphorIcons.laptop,
    AtchaObject.wrappedGift || AtchaObject.package => FPhosphorIcons.gift,
    AtchaObject.balloon || AtchaObject.partyPopper => FPhosphorIcons.confetti,
    AtchaObject.sparkles || AtchaObject.glowingStar => FPhosphorIcons.sparkle,
    AtchaObject.houseWithGarden ||
    AtchaObject.couchAndLamp => FPhosphorIcons.house,
    AtchaObject.tent => FPhosphorIcons.tent,
    AtchaObject.tulip ||
    AtchaObject.rose ||
    AtchaObject.bouquet => FPhosphorIcons.flowerTulip,
    AtchaObject.artistPalette => FPhosphorIcons.palette,
    AtchaObject.shoppingBags => FPhosphorIcons.shoppingBag,
    AtchaObject.crystalBall => FPhosphorIcons.magicWand,
    AtchaObject.peopleHugging ||
    AtchaObject.huggingFace => FPhosphorIcons.usersThree,
    AtchaObject.balanceScale => FPhosphorIcons.scales,
    AtchaObject.highVoltage => FPhosphorIcons.lightning,
    AtchaObject.compass => FPhosphorIcons.compass,
    AtchaObject.redFlag || AtchaObject.greenFlag => FPhosphorIcons.flag,
    AtchaObject.magnifyingGlass => FPhosphorIcons.magnifyingGlass,
    AtchaObject.sun => FPhosphorIcons.sun,
    AtchaObject.framedPicture => FPhosphorIcons.image,
    AtchaObject.waterWave => FPhosphorIcons.waves,
    AtchaObject.speechBalloon ||
    AtchaObject.thoughtBalloon => FPhosphorIcons.chatCircle,
    AtchaObject.oldKey => FPhosphorIcons.key,
    AtchaObject.airplane => FPhosphorIcons.airplane,
    AtchaObject.coin => FPhosphorIcons.coins,
    AtchaObject.teapot => FPhosphorIcons.coffeeBean,
    AtchaObject.briefcase => FPhosphorIcons.briefcase,
    AtchaObject.ring || AtchaObject.gemStone => FPhosphorIcons.diamond,
    AtchaObject.eyes => FPhosphorIcons.eye,
    AtchaObject.kissMark ||
    AtchaObject.redHeart ||
    AtchaObject.smilingFaceWithHearts => FPhosphorIcons.heart,
    AtchaObject.heartWithRibbon ||
    AtchaObject.heartWithArrow => FPhosphorIcons.handHeart,
    AtchaObject.anchor => FPhosphorIcons.anchor,
    AtchaObject.sewingNeedle => FPhosphorIcons.needle,
    AtchaObject.spiralCalendar => FPhosphorIcons.calendarDots,
    AtchaObject.raisingHands ||
    AtchaObject.clappingHands => FPhosphorIcons.handsClapping,
    AtchaObject.faceWithOpenMouth => FPhosphorIcons.smiley,
    AtchaObject.thinkingFace => FPhosphorIcons.chatTeardropDots,
    AtchaObject.sunBehindCloud => FPhosphorIcons.cloudSun,
    AtchaObject.bullseye => FPhosphorIcons.target,
    AtchaObject.crown => FPhosphorIcons.crown,
    AtchaObject.bookmark => FPhosphorIcons.bookmarkSimple,
    AtchaObject.hourglass => FPhosphorIcons.hourglass,
    AtchaObject.locked => FPhosphorIcons.lock,
    AtchaObject.lockedWithKey => FPhosphorIcons.lockKey,
    AtchaObject.link => FPhosphorIcons.link,
    AtchaObject.lightBulb => FPhosphorIcons.lightbulb,
    AtchaObject.satelliteAntenna => FPhosphorIcons.broadcast,
    AtchaObject.checkMark => FPhosphorIcons.check,
  };
}
