import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../features/dates/domain/date_idea.dart';
import '../../features/guides/domain/guide.dart';
import '../design.dart';
import 'catalog_scene_data.g.dart';
import 'unique_primary_data.g.dart';

export 'unique_primary_data.g.dart' show uniquePrimaryCells;

// Gemini originals are preserved byte for byte in art_sources/; the app
// ships same-size WebP copies (tool/assets/build_catalog_webp.py). Full scene cells cover their viewport;
// no background keying or separate side-panel colors are applied.
enum CatalogVisual {
  journal,
  play,
  hearts,
  camera,
  future,
  wallet,
  family,
  home,
  distance,
  gratitude,
  repair,
  jealousy,
  boundaries,
  career,
  wedding,
  sport,
  coffee,
  cinema,
  beach,
  museum,
  listening,
  evening,
  planning,
  conversation,
  calendar,
  bicycle,
  picnic,
  hiking,
  food,
  music,
  craft,
  reading,
  rest,
  walk,
  theatre,
}

CatalogVisual topicVisual(String id) => switch (id) {
  'gunluk' => CatalogVisual.journal,
  'eglenceli' || 'bizim_evde' => CatalogVisual.play,
  'romantik' ||
  'flortoz' ||
  'yakinlik' ||
  'arzu' ||
  'cesur_gece' => CatalogVisual.hearts,
  'anilar' => CatalogVisual.camera,
  'gelecek' => CatalogVisual.future,
  'para' => CatalogVisual.wallet,
  'aile' || 'kayin_aile' => CatalogVisual.family,
  'birlikte_yasam' => CatalogVisual.home,
  'uzak_mesafe' => CatalogVisual.distance,
  'takdir_minnet' || 'iyi_haber' => CatalogVisual.gratitude,
  'onarim_baglanma' || 'yanimda' => CatalogVisual.repair,
  'kiskanclik' => CatalogVisual.jealousy,
  'sinirlar' => CatalogVisual.boundaries,
  'kariyer' => CatalogVisual.career,
  'evlilik' => CatalogVisual.wedding,
  _ => CatalogVisual.listening,
};

const _sceneGroups = [
  [
    CatalogVisual.journal,
    CatalogVisual.play,
    CatalogVisual.hearts,
    CatalogVisual.camera,
    CatalogVisual.future,
  ],
  [
    CatalogVisual.wallet,
    CatalogVisual.family,
    CatalogVisual.home,
    CatalogVisual.distance,
    CatalogVisual.gratitude,
  ],
  [
    CatalogVisual.repair,
    CatalogVisual.jealousy,
    CatalogVisual.boundaries,
    CatalogVisual.career,
    CatalogVisual.wedding,
  ],
  [
    CatalogVisual.sport,
    CatalogVisual.coffee,
    CatalogVisual.cinema,
    CatalogVisual.beach,
    CatalogVisual.museum,
  ],
  [
    CatalogVisual.listening,
    CatalogVisual.evening,
    CatalogVisual.planning,
    CatalogVisual.calendar,
    CatalogVisual.bicycle,
  ],
  [
    CatalogVisual.picnic,
    CatalogVisual.hiking,
    CatalogVisual.food,
    CatalogVisual.music,
    CatalogVisual.craft,
  ],
  [CatalogVisual.reading, CatalogVisual.rest, CatalogVisual.walk],
];

/// Cover the entire panel with a single scene. The slight cell inset keeps
/// generated grid separators out of the viewport without masking the glass.
class CatalogArt extends StatelessWidget {
  const CatalogArt(this.visual, {super.key, this.width, this.maxHeight = 150});
  final CatalogVisual visual;
  final double? width;
  final double maxHeight;
  @override
  Widget build(BuildContext context) {
    final red = context.colors.variant == AtchaThemeVariant.red;
    // Theatre has only its own unique cell, never a scene-sheet row.
    if (visual == CatalogVisual.theatre) {
      return UniquePrimaryArt(
        'date:theatre',
        width: width,
        maxHeight: maxHeight,
      );
    }
    return SizedBox(
      width: width,
      height: maxHeight,
      child: ClipRRect(
        borderRadius: AtchaRadius.mdAll,
        child: visual == CatalogVisual.conversation
            ? Image.asset(
                'assets/atcha/catalog/conversation_${red ? 'red' : 'sun'}.webp',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                cacheWidth: 1080,
                excludeFromSemantics: true,
              )
            : LayoutBuilder(
                builder: (context, bounds) {
                  final group = _sceneGroups.indexWhere(
                    (g) => g.contains(visual),
                  );
                  final row = _sceneGroups[group].indexOf(visual);
                  final (sourceWidth, sourceHeight) =
                      catalogSceneSizes[group + 1]!;
                  final cellWidth = sourceWidth / 2;
                  final cellHeight = sourceHeight / _sceneGroups[group].length;
                  final w = bounds.hasBoundedWidth
                      ? bounds.maxWidth
                      : maxHeight * 1.5;
                  final h = bounds.maxHeight;
                  // Craft's measured top separator ends at source y=2137,
                  // beyond a 2% inset of its last 531px cell. 3% excludes it.
                  final usableCell = visual == CatalogVisual.craft ? .94 : .96;
                  final scale = math.max(
                    w / (cellWidth * usableCell),
                    h / (cellHeight * usableCell),
                  );
                  return SizedBox(
                    width: w,
                    height: h,
                    child: Stack(
                      children: [
                        Positioned(
                          left: w / 2 - (red ? .5 : 1.5) * cellWidth * scale,
                          top: h / 2 - (row + .5) * cellHeight * scale,
                          width: sourceWidth * scale,
                          height: sourceHeight * scale,
                          child: Image.asset(
                            'assets/atcha/catalog/scenes_${group + 1}.webp',
                            fit: BoxFit.fill,
                            cacheWidth: 1280,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class TopicArt extends StatelessWidget {
  const TopicArt(this.id, {super.key, this.width, this.maxHeight = 104});
  final String id;
  final double? width;
  final double maxHeight;
  @override
  Widget build(BuildContext c) => uniquePrimaryCells.containsKey('topic:$id')
      ? UniquePrimaryArt('topic:$id', width: width, maxHeight: maxHeight)
      : CatalogArt(topicVisual(id), width: width, maxHeight: maxHeight);
}

class GuideArt extends StatelessWidget {
  const GuideArt(
    this.id,
    this.category,
    this.art, {
    super.key,
    this.width,
    this.maxHeight = 216,
  });
  final String id;
  final GuideCategory category;
  final String? art;
  final double? width;
  final double maxHeight;
  @override
  Widget build(BuildContext c) {
    return UniquePrimaryArt('guide:$id', width: width, maxHeight: maxHeight);
  }
}

class DateIdeaArt extends StatelessWidget {
  const DateIdeaArt(this.idea, {super.key, this.width, this.maxHeight = 150});
  final DateIdea idea;
  final double? width;
  final double maxHeight;
  @override
  Widget build(BuildContext c) {
    final visual = dateVisual(idea);
    final identity = datePrimaryIdentity(visual);
    return identity == null
        ? CatalogArt(visual, width: width, maxHeight: maxHeight)
        : UniquePrimaryArt(identity, width: width, maxHeight: maxHeight);
  }
}

/// Ideas whose own subject reads better than their shared art key.
const _dateVisualOverrides = <String, CatalogVisual>{
  'di_eski_mesajlar': CatalogVisual.distance,
  'di_ucretsiz_etkinlik': CatalogVisual.calendar,
  'di_iki_masalci': CatalogVisual.journal,
  'di_salonda_kamp': CatalogVisual.evening,
  'di_gun_batimi_yuruyusu': CatalogVisual.walk,
  'di_feribot_molasi': CatalogVisual.beach,
  'di_esya_silueti': CatalogVisual.play,
  // Retired from browsing (no fitting art); only shown if already saved.
  'di_tek_cicek': CatalogVisual.gratitude,
  'di_bitki_buyutun': CatalogVisual.home,
  'di_kucuk_tohum_takas': CatalogVisual.home,
};

CatalogVisual dateVisual(DateIdea idea) =>
    _dateVisualOverrides[idea.id] ??
    switch (idea.art) {
      'tennis' || 'sport' => CatalogVisual.sport,
      'bicycle' || 'bike' => CatalogVisual.bicycle,
      'picnic' => CatalogVisual.picnic,
      'mountain' || 'tent' => CatalogVisual.hiking,
      'coffee' || 'tea' => CatalogVisual.coffee,
      'film' || 'cinema' || 'movie' || 'ticket' => CatalogVisual.cinema,
      'beach' || 'sunset' => CatalogVisual.beach,
      'museum' => CatalogVisual.museum,
      'theatre' => CatalogVisual.theatre,
      'dice' ||
      'puzzle' ||
      'game' ||
      'cards' ||
      'boardgame' => CatalogVisual.play,
      'camera' => CatalogVisual.camera,
      'music' || 'headphones' || 'headphone' || 'dance' => CatalogVisual.music,
      'palette' || 'craft' || 'cooking_art' => CatalogVisual.craft,
      'book' || 'library' => CatalogVisual.reading,
      'letter' => CatalogVisual.journal,
      'gift' => CatalogVisual.gratitude,
      'spa' || 'bath' || 'bathtub' => CatalogVisual.rest,
      'food' ||
      'cooking' ||
      'restaurant' ||
      'market' ||
      'breakfast' ||
      'pizza' ||
      'dessert' => CatalogVisual.food,
      'home' => CatalogVisual.home,
      'videocall' || 'phone' => CatalogVisual.distance,
      'flower' || 'heart' || 'wine' || 'sparkles' => CatalogVisual.hearts,
      'moon' || 'candle' || 'stars' => CatalogVisual.evening,
      'map' => CatalogVisual.planning,
      'train' || 'car' => CatalogVisual.future,
      'plant' || 'walk' => CatalogVisual.walk,
      _ =>
        idea.tags.contains(IdeaTag.uzakMesafe)
            ? CatalogVisual.distance
            : idea.tags.contains(IdeaTag.yemek)
            ? CatalogVisual.food
            : idea.tags.contains(IdeaTag.kultur)
            ? CatalogVisual.museum
            : idea.tags.contains(IdeaTag.romantik)
            ? CatalogVisual.hearts
            : idea.tags.contains(IdeaTag.evde)
            ? CatalogVisual.home
            : CatalogVisual.walk,
    };

String? datePrimaryIdentity(CatalogVisual visual) => switch (visual) {
  CatalogVisual.hearts => 'date:romance',
  CatalogVisual.home => 'date:home',
  CatalogVisual.distance => 'date:remote',
  CatalogVisual.play => 'date:game',
  CatalogVisual.camera => 'date:photo',
  CatalogVisual.theatre => 'date:theatre',
  _ => null,
};

/// A semantic cell, never a generic fallback shared by unrelated journeys.
class UniquePrimaryArt extends StatelessWidget {
  const UniquePrimaryArt(
    this.identity, {
    super.key,
    this.width,
    this.maxHeight = 150,
  });
  final String identity;
  final double? width;
  final double maxHeight;
  @override
  Widget build(BuildContext c) {
    final cell = uniquePrimaryCells[identity];
    if (cell == null) return SizedBox(width: width, height: maxHeight);
    final theme = c.colors.variant == AtchaThemeVariant.red ? 'red' : 'sun';
    return SizedBox(
      width: width,
      height: maxHeight,
      child: ClipRRect(
        borderRadius: AtchaRadius.mdAll,
        child: LayoutBuilder(
          builder: (c, bounds) {
            // Original source dimensions are generated after visual acceptance.
            final source = uniquePrimarySizes['${cell.$1}_$theme']!;
            final cw = source.$1 / 2;
            final ch = source.$2 / 3;
            final w = bounds.hasBoundedWidth
                ? bounds.maxWidth
                : maxHeight * 1.5;
            final h = bounds.maxHeight;
            final cover = math.max(w / (cw * .96), h / (ch * .96));
            final fit = h / (ch * .96);
            // A tall cell in a wide box (Keşfet's journey shelf): covering
            // would cut the object's top and bottom. Show the whole cell
            // height instead, centred, its sides fading into the sheets'
            // own backdrop (measured, near-uniform per theme).
            if (cover > fit * 1.2) {
              final cellWidth = cw * .96 * fit;
              return ColoredBox(
                color: theme == 'red'
                    ? const Color(0xFFE8DCCF)
                    : const Color(0xFFEBDBC7),
                child: Center(
                  child: ShaderMask(
                    blendMode: BlendMode.dstIn,
                    shaderCallback: (r) => const LinearGradient(
                      colors: [
                        Color(0x00000000),
                        Color(0xFF000000),
                        Color(0xFF000000),
                        Color(0x00000000),
                      ],
                      stops: [0, .14, .86, 1],
                    ).createShader(r),
                    child: ClipRect(
                      child: SizedBox(
                        width: cellWidth,
                        height: h,
                        child: _SheetCell(
                          cell: cell,
                          theme: theme,
                          source: source,
                          scale: fit,
                          width: cellWidth,
                          height: h,
                          raise: identity == 'topic:derin',
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
            return _SheetCell(
              cell: cell,
              theme: theme,
              source: source,
              scale: cover,
              width: w,
              height: h,
              raise: identity == 'topic:derin',
            );
          },
        ),
      ),
    );
  }
}

/// One cell of a 2 × 3 art sheet, centred in a [width] × [height] window at
/// [scale].
class _SheetCell extends StatelessWidget {
  const _SheetCell({
    required this.cell,
    required this.theme,
    required this.source,
    required this.scale,
    required this.width,
    required this.height,
    this.raise = false,
  });

  final (int, int) cell;
  final String theme;
  final (double, double) source;
  final double scale;
  final double width;
  final double height;

  /// Sits a little higher in its cell (topic:derin's accepted framing).
  final bool raise;

  @override
  Widget build(BuildContext context) {
    final cw = source.$1 / 2;
    final ch = source.$2 / 3;
    final w = width;
    final h = height;
    return Stack(
      children: [
        Positioned(
          left: w / 2 - (cell.$2 % 2 + .5) * cw * scale,
          top: h / 2 - (cell.$2 ~/ 2 + (raise ? .48 : .5)) * ch * scale,
          width: source.$1 * scale,
          height: source.$2 * scale,
          child: Image.asset(
            'assets/atcha/catalog/unique/primary_${cell.$1.toString().padLeft(2, '0')}_$theme.webp',
            fit: BoxFit.fill,
            cacheWidth: 1280,
            excludeFromSemantics: true,
          ),
        ),
      ],
    );
  }
}
