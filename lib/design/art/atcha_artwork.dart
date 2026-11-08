import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme.dart';
import '../tokens.dart';
import 'atcha_artwork_data.g.dart';

/// Where a piece of the bespoke Atcha art lives in the product.
enum AtchaArtworkCategory {
  connected,
  today,
  premium,
  memories,
  games,
  onboarding,
  dates,
  saved,
  ideas,
  guides,
  topics,
  us,
}

/// The bespoke Atcha art library (56 images: 28 concepts, each drawn once for
/// BORDO and once for GÜNEŞ). Feature code names the *concept*; the current
/// theme picks the file. Selection and processing: `docs/final-asset-
/// selection.md`, `docs/asset-integration.md`.
enum AtchaArtwork {
  connectedMoment(1, AtchaArtworkCategory.connected, 'connected_moment'),
  waitingSealed(3, AtchaArtworkCategory.today, 'waiting_sealed'),
  reveal(5, AtchaArtworkCategory.today, 'reveal'),
  premiumSupport(7, AtchaArtworkCategory.premium, 'premium_support'),
  memoriesEmpty(9, AtchaArtworkCategory.memories, 'memories_empty'),
  dailyQuestion(11, AtchaArtworkCategory.today, 'daily_question'),
  prediction(13, AtchaArtworkCategory.today, 'prediction'),
  miniQuiz(15, AtchaArtworkCategory.today, 'mini_quiz'),
  checkIn(17, AtchaArtworkCategory.today, 'check_in'),
  tinyChallenge(19, AtchaArtworkCategory.today, 'tiny_challenge'),
  conversation(21, AtchaArtworkCategory.today, 'conversation'),
  gameWouldYouRather(23, AtchaArtworkCategory.games, 'would_you_rather'),
  gameThisOrThat(25, AtchaArtworkCategory.games, 'this_or_that'),
  gameGuess(27, AtchaArtworkCategory.games, 'guess'),
  gameWhoMore(29, AtchaArtworkCategory.games, 'who_more'),
  gameRedGreen(31, AtchaArtworkCategory.games, 'red_green'),
  gameWhatWouldYouDo(33, AtchaArtworkCategory.games, 'what_would_you_do'),
  gamePredict(35, AtchaArtworkCategory.games, 'predict'),
  welcome(37, AtchaArtworkCategory.onboarding, 'welcome'),
  dailyRitual(39, AtchaArtworkCategory.onboarding, 'daily_ritual'),
  answerSeparately(41, AtchaArtworkCategory.onboarding, 'answer_separately'),
  invite(43, AtchaArtworkCategory.onboarding, 'invite'),
  sharedHistory(45, AtchaArtworkCategory.onboarding, 'shared_history'),
  datesEmpty(47, AtchaArtworkCategory.dates, 'dates_empty'),
  savedEmpty(49, AtchaArtworkCategory.saved, 'saved_empty'),
  memoriesHero(51, AtchaArtworkCategory.memories, 'memories_hero'),
  ideasHero(53, AtchaArtworkCategory.ideas, 'ideas_hero'),
  premiumHero(55, AtchaArtworkCategory.premium, 'premium_hero'),
  dateEvde(57, AtchaArtworkCategory.ideas, 'date_evde'),
  dateDisarida(59, AtchaArtworkCategory.ideas, 'date_disarida'),
  dateYemek(61, AtchaArtworkCategory.ideas, 'date_yemek'),
  dateKulturSanat(63, AtchaArtworkCategory.ideas, 'date_kultur_sanat'),
  dateDoga(65, AtchaArtworkCategory.ideas, 'date_doga'),
  dateRomantik(67, AtchaArtworkCategory.ideas, 'date_romantik'),
  dateUcretsizBasit(69, AtchaArtworkCategory.ideas, 'date_ucretsiz_basit'),
  dateUzakMesafe(71, AtchaArtworkCategory.ideas, 'date_uzak_mesafe'),
  guideSohbet(73, AtchaArtworkCategory.guides, 'guide_sohbet'),
  guideAksamRitueli(75, AtchaArtworkCategory.guides, 'guide_aksam_ritueli'),
  guideHayallerGelecek(
    77,
    AtchaArtworkCategory.guides,
    'guide_hayaller_gelecek',
  ),
  guideOnarim(79, AtchaArtworkCategory.guides, 'guide_onarim'),
  topicGunluk(81, AtchaArtworkCategory.topics, 'topic_gunluk'),
  topicPara(83, AtchaArtworkCategory.topics, 'topic_para'),
  topicAile(85, AtchaArtworkCategory.topics, 'topic_aile'),
  dateOyun(87, AtchaArtworkCategory.ideas, 'date_oyun'),
  dateMuzik(89, AtchaArtworkCategory.ideas, 'date_muzik'),
  dateUretmek(91, AtchaArtworkCategory.ideas, 'date_uretmek'),
  dateKitap(93, AtchaArtworkCategory.ideas, 'date_kitap'),
  dateDinlenmek(95, AtchaArtworkCategory.ideas, 'date_dinlenmek'),
  gameBizimQuiz(97, AtchaArtworkCategory.games, 'bizim_quiz'),
  gameKacKalp(99, AtchaArtworkCategory.games, 'kac_kalp'),
  gameSirala(101, AtchaArtworkCategory.games, 'sirala'),
  gameDuel(103, AtchaArtworkCategory.games, 'duel'),
  customQuestion(105, AtchaArtworkCategory.today, 'custom_question'),
  // Today's topic pool: one glass object per mood of content (1.0.5 (23)).
  topicRomance(107, AtchaArtworkCategory.today, 'topic_romance'),
  topicFamily(109, AtchaArtworkCategory.today, 'topic_family'),
  topicMemories(111, AtchaArtworkCategory.today, 'topic_memories'),
  topicFuture(113, AtchaArtworkCategory.today, 'topic_future'),
  topicTrust(115, AtchaArtworkCategory.today, 'topic_trust'),
  topicHome(117, AtchaArtworkCategory.today, 'topic_home'),
  topicFun(119, AtchaArtworkCategory.today, 'topic_fun'),
  topicTalk(121, AtchaArtworkCategory.today, 'topic_talk'),
  topicMoney(123, AtchaArtworkCategory.today, 'topic_money'),
  topicDistance(125, AtchaArtworkCategory.today, 'topic_distance'),
  // 1.0.8: the weekly games, Bizim yılımız and the time capsule.
  gameWeeklyPredict(127, AtchaArtworkCategory.games, 'weekly_predict'),
  gameAuction(129, AtchaArtworkCategory.games, 'auction'),
  yearInReview(131, AtchaArtworkCategory.us, 'year_in_review'),
  capsuleSealed(133, AtchaArtworkCategory.us, 'capsule_sealed'),
  capsuleOpened(135, AtchaArtworkCategory.us, 'capsule_opened'),
  topicIntimacy(137, AtchaArtworkCategory.today, 'topic_intimacy'),
  // The new duel topics, one scene each.
  duelFilm(139, AtchaArtworkCategory.games, 'duel_film_gecesi'),
  duelSeries(141, AtchaArtworkCategory.games, 'duel_dizi_maratonu'),
  duelStreaming(143, AtchaArtworkCategory.games, 'duel_netflix_gecesi'),
  duelAnimation(145, AtchaArtworkCategory.games, 'duel_cizgi_film'),
  duelConcert(147, AtchaArtworkCategory.games, 'duel_konser'),
  duelGetaway(149, AtchaArtworkCategory.games, 'duel_hafta_sonu_sehri'),
  duelHoliday(151, AtchaArtworkCategory.games, 'duel_hayal_tatil'),
  duelActivity(153, AtchaArtworkCategory.games, 'duel_birlikte_etkinlik'),
  duelDinner(155, AtchaArtworkCategory.games, 'duel_dunya_yemegi'),
  // 1.0.9: Bu akşam konuşalım, and Keşfet's deeper-time entry.
  tonight(157, AtchaArtworkCategory.today, 'tonight'),
  timeTogether(159, AtchaArtworkCategory.games, 'time_together'),
  // 1.0.9 polish: the two of you, sitting close (the day's closure, Konuş).
  togetherFigures(161, AtchaArtworkCategory.today, 'together_figures');

  const AtchaArtwork(this.redId, this.category, this.key);

  /// The BORDO image's number in the art library (odd); GÜNEŞ is [sunId].
  final int redId;
  final AtchaArtworkCategory category;

  /// File stem shared by both themes.
  final String key;

  int get sunId => redId + 1;

  /// The production file for [variant].
  String assetFor(AtchaThemeVariant variant) =>
      'assets/atcha/${category.name}/${key}_'
      '${variant == AtchaThemeVariant.red ? 'red' : 'sun'}.webp';

  /// Pixel size of the production file (from the build manifest), or null
  /// while the art is not built yet.
  Size? sizeFor(AtchaThemeVariant variant) {
    final s = atchaArtworkSizes[assetFor(variant)];
    return s == null ? null : Size(s.$1.toDouble(), s.$2.toDouble());
  }

  /// Width over height of the art in [variant] (the twin's, or 1.5 when
  /// neither is built), so a layout reserves the right space before decode.
  double aspectFor(AtchaThemeVariant variant) {
    final s =
        sizeFor(variant) ??
        sizeFor(
          variant == AtchaThemeVariant.red
              ? AtchaThemeVariant.yellow
              : AtchaThemeVariant.red,
        );
    return s == null ? 1.5 : s.width / s.height;
  }

  /// Whether this concept's art has been built for [variant].
  bool isBuilt(AtchaThemeVariant variant) =>
      atchaArtworkSizes.containsKey(assetFor(variant));

  /// The scene of a duel topic; null for the older topics (the duel's own art).
  static AtchaArtwork? forDuelTopic(String? id) => switch (id) {
    'film_gecesi' => duelFilm,
    'dizi_maratonu' => duelSeries,
    'netflix_gecesi' => duelStreaming,
    'cizgi_film' => duelAnimation,
    'konser' => duelConcert,
    'hafta_sonu_sehri' => duelGetaway,
    'hayal_tatil' => duelHoliday,
    'birlikte_etkinlik' => duelActivity,
    'dunya_yemegi' => duelDinner,
    _ => null,
  };

  /// A guide's art, by its catalog art key (`coffee`, `moon`, …): one of the
  /// bespoke concepts, never the emoji-like 3D objects.
  static AtchaArtwork forGuideArt(String? art) => switch (art) {
    'moon' || 'candle' || 'music' || 'wine' => dailyRitual,
    'camera' || 'letter' || 'flower' || 'gift' => sharedHistory,
    'map' || 'mountain' || 'train' || 'palette' => ideasHero,
    'home' || 'puzzle' || 'market' || 'videocall' || 'sparkles' => checkIn,
    _ => conversation,
  };

  /// The art for a content topic (pack id): its mood's own object. Null for
  /// a topic outside the pool (the card keeps its own art).
  static AtchaArtwork? forTopic(String? packId) => topicVariants(packId)?.first;

  /// A topic's three looks, its mood's own glass object first: a small pool
  /// of moods, so a question about family, jealousy or the future looks
  /// like what it is while every card stays in one family. Null for a topic
  /// outside the pool.
  static List<AtchaArtwork>? topicVariants(String? packId) => switch (packId) {
    'yakinlik' ||
    'arzu' ||
    'cesur_gece' => const [topicIntimacy, topicRomance, connectedMoment],
    'romantik' ||
    'dokunus' ||
    'flortoz' ||
    'evlilik' ||
    'dugun_nisan' => const [topicRomance, connectedMoment, premiumHero],
    'aile' ||
    'kayin_aile' ||
    'gelenek_degerler' => const [topicFamily, sharedHistory, welcome],
    'anilar' => const [topicMemories, memoriesHero, memoriesEmpty],
    'gelecek' || 'kariyer' => const [topicFuture, invite, ideasHero],
    'sinirlar' ||
    'kiskanclik' ||
    'onarim_baglanma' ||
    'yanimda' => const [topicTrust, answerSeparately, premiumSupport],
    'gunluk' ||
    'bizim_evde' ||
    'birlikte_yasam' => const [topicHome, savedEmpty, dailyRitual],
    'eglenceli' ||
    'sosyal_hayat' ||
    'iyi_haber' ||
    'takdir_minnet' => const [topicFun, miniQuiz, gameThisOrThat],
    'iletisim' || 'derin' => const [topicTalk, conversation, prediction],
    'para' || 'para_hayat' => const [topicMoney, datesEmpty, premiumSupport],
    'uzak_mesafe' => const [topicDistance, invite, welcome],
    _ => null,
  };

  /// The art for Today's cards, asked in a fixed order (question, quiz,
  /// game): each card takes its topic's first look that no earlier card
  /// took, so three cards from one topic still show three different images.
  /// Pure: the same day gives the same art on every rebuild. A card whose
  /// topic is not in the pool gets its fallback (also never a repeat), else
  /// null.
  static List<AtchaArtwork?> forToday(List<TodayArtRequest> cards) {
    final used = <AtchaArtwork>{};
    final picks = <AtchaArtwork?>[];
    for (final c in cards) {
      final pick = [
        ...?topicVariants(c.packId),
        ?c.fallback,
      ].where((a) => !used.contains(a)).firstOrNull;
      if (pick != null) used.add(pick);
      picks.add(pick);
    }
    return picks;
  }

  /// The game family's hero, by catalog key (`who_more`, `red_green`, …).
  static AtchaArtwork? forGameType(String? key) => switch (key) {
    'predict' => gamePredict,
    'kac_kalp' => gameKacKalp,
    'who_more' => gameWhoMore,
    'would_you_rather' => gameWouldYouRather,
    'this_or_that' || 'hizli_tur' => gameThisOrThat,
    'what_would_you_do' => gameWhatWouldYouDo,
    'sirala' => gameSirala,
    'red_green' => gameRedGreen,
    'bize_gore' => gameWouldYouRather,
    'fark_ettim' => gameKacKalp,
    'merdiven' => gameWhatWouldYouDo,
    'guess' => gameGuess,
    'bizim_quiz' => gameBizimQuiz,
    'duel' => gameDuel,
    'weekly_predict' => gameWeeklyPredict,
    'auction' => gameAuction,
    _ => null,
  };
}

/// One of Today's cards asking for art: its topic (pack id) and what it
/// shows when the topic is not in the pool.
typedef TodayArtRequest = ({String? packId, AtchaArtwork? fallback});

/// Decode buckets (physical pixels): a few fixed widths so the same art at
/// nearby sizes shares one decoded image instead of many.
const _decodeBuckets = [240, 360, 540, 720, 1080, 1440];

int _bucketFor(double physicalWidth, int max) {
  for (final b in _decodeBuckets) {
    if (b >= physicalWidth) return math.min(b, max);
  }
  return max;
}

/// The image provider for [artwork] in [variant], decoded at most
/// [physicalWidth] wide (rounded up to a shared bucket).
ImageProvider atchaArtworkImage(
  AtchaArtwork artwork,
  AtchaThemeVariant variant, {
  required double physicalWidth,
}) {
  final path = artwork.assetFor(variant);
  final max = artwork.sizeFor(variant)?.width.round() ?? 1440;
  return ResizeImage(
    AssetImage(path),
    width: _bucketFor(physicalWidth, max),
    policy: ResizeImagePolicy.fit,
  );
}

/// Warms the decoded art for the next likely state (call after the first
/// frame, for one or two images, never for the whole library).
Future<void> precacheAtchaArtwork(
  BuildContext context,
  Iterable<AtchaArtwork> artworks, {
  required double logicalWidth,
}) async {
  final variant = context.colors.variant;
  final dpr = MediaQuery.devicePixelRatioOf(context);
  for (final a in artworks) {
    if (!a.isBuilt(variant)) continue;
    // The screen may be gone by the time the previous image decoded.
    if (!context.mounted) return;
    await precacheImage(
      atchaArtworkImage(a, variant, physicalWidth: logicalWidth * dpr),
      context,
      onError: (_, _) {},
    );
  }
}

/// A piece of the Atcha art for the current theme.
///
/// * Sized by its layout: give it a width (or let it fill), and it keeps the
///   art's aspect ratio; [maxHeight] caps it on short screens.
/// * Decoded at the size it is drawn ([atchaArtworkImage]), never at the
///   source size.
/// * Cross-fades when the theme switches. The other theme's twin is not
///   pre-decoded: a switch is rare, and decoding both doubled the art's
///   memory and decode work.
/// * Decorative unless [semanticLabel] is given.
/// * [fadeBottom] dissolves the lower part into the page (for heroes that
///   sit above text); the art's own edges are already feathered at build.
/// * [fallback] stands in while a concept's art is not built yet.
class AtchaArt extends StatefulWidget {
  const AtchaArt(
    this.artwork, {
    super.key,
    this.width,
    this.maxHeight,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.semanticLabel,
    this.fadeBottom = 0,
    this.fadeTop = 0,
    this.fallback,
  });

  final AtchaArtwork artwork;
  final double? width;
  final double? maxHeight;
  final BoxFit fit;
  final Alignment alignment;
  final String? semanticLabel;

  /// Share of the height (0–1) faded out at the bottom / top.
  final double fadeBottom;
  final double fadeTop;
  final Widget? fallback;

  @override
  State<AtchaArt> createState() => _AtchaArtState();
}

class _AtchaArtState extends State<AtchaArt> {
  @override
  Widget build(BuildContext context) {
    final variant = context.colors.variant;
    final built = widget.artwork.isBuilt(variant);
    if (!built && widget.fallback != null) return widget.fallback!;
    final aspect = widget.artwork.aspectFor(variant);
    final dpr = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        var w =
            widget.width ??
            (constraints.hasBoundedWidth ? constraints.maxWidth : 320.0);
        if (constraints.hasBoundedWidth) w = math.min(w, constraints.maxWidth);
        var h = w / aspect;
        final cap = math.min(
          widget.maxHeight ?? double.infinity,
          constraints.hasBoundedHeight
              ? constraints.maxHeight
              : double.infinity,
        );
        if (h > cap) {
          h = cap;
          if (widget.fit == BoxFit.contain) w = h * aspect;
        }

        Widget image = built
            ? Image(
                key: ValueKey(widget.artwork.assetFor(variant)),
                image: atchaArtworkImage(
                  widget.artwork,
                  variant,
                  physicalWidth: w * dpr,
                ),
                width: w,
                height: h,
                fit: widget.fit,
                alignment: widget.alignment,
                gaplessPlayback: true,
                excludeFromSemantics: true,
                // Until the bitmap decodes: a quiet tinted shape of the final
                // size (never an empty gap that pops, never a stand-in glyph),
                // then a short fade.
                frameBuilder: (context, child, frame, sync) {
                  if (sync) return child;
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      AnimatedOpacity(
                        opacity: frame == null ? 1 : 0,
                        duration: context.reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 120),
                        child: _ArtPlaceholder(width: w, height: h),
                      ),
                      AnimatedOpacity(
                        opacity: frame == null ? 0 : 1,
                        duration: context.reduceMotion
                            ? Duration.zero
                            : const Duration(milliseconds: 120),
                        child: child,
                      ),
                    ],
                  );
                },
                errorBuilder: (context, error, stack) =>
                    widget.fallback ?? _ArtPlaceholder(width: w, height: h),
              )
            : _ArtPlaceholder(width: w, height: h);

        if (widget.fadeBottom > 0 || widget.fadeTop > 0) {
          image = ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: const [
                Color(0x00FFFFFF),
                Color(0xFFFFFFFF),
                Color(0xFFFFFFFF),
                Color(0x00FFFFFF),
              ],
              stops: [0, widget.fadeTop, 1 - widget.fadeBottom, 1],
            ).createShader(rect),
            child: image,
          );
        }

        image = AnimatedSwitcher(
          duration: context.motion.base,
          switchInCurve: context.motion.curve,
          switchOutCurve: context.motion.curve,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.center,
            children: [...previous, ?current],
          ),
          child: image,
        );

        final label = widget.semanticLabel;
        return SizedBox(
          width: w,
          height: h,
          child: label == null
              ? ExcludeSemantics(child: image)
              : Semantics(image: true, label: label, child: image),
        );
      },
    );
  }
}

/// The reserved space of art that is still decoding.
class _ArtPlaceholder extends StatelessWidget {
  const _ArtPlaceholder({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    key: const ValueKey('art-placeholder'),
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: context.colors.textPrimary.withValues(alpha: 0.05),
      borderRadius: BorderRadius.circular(math.min(width, height) * 0.28),
    ),
  );
}

/// Decodes [artworks] for [variant] at the bucket a [logicalWidth] tile uses,
/// so lists of tiles appear with their art instead of filling in.
Future<void> precacheAtchaArt(
  BuildContext context,
  Iterable<AtchaArtwork> artworks, {
  required double logicalWidth,
}) {
  final variant = context.colors.variant;
  final physical = logicalWidth * MediaQuery.devicePixelRatioOf(context);
  return Future.wait([
    for (final a in artworks)
      if (a.isBuilt(variant))
        precacheImage(
          atchaArtworkImage(a, variant, physicalWidth: physical),
          context,
          onError: (error, stack) {},
        ),
  ]);
}

/// A hero: the dominant art of a screen or state, with a soft dissolve into
/// the page beneath it, sized to yield on short screens (at most
/// [heightFraction] of the viewport, never above [maxHeight]).
class AtchaHeroArt extends StatelessWidget {
  const AtchaHeroArt(
    this.artwork, {
    super.key,
    this.heightFraction = 0.36,
    this.maxHeight = 340,
    this.fadeBottom = 0.18,
    this.semanticLabel,
    this.fallback,
  });

  final AtchaArtwork artwork;
  final double heightFraction;
  final double maxHeight;
  final double fadeBottom;
  final String? semanticLabel;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).height;
    return Center(
      child: AtchaArt(
        artwork,
        maxHeight: math.min(maxHeight, viewport * heightFraction),
        fadeBottom: fadeBottom,
        semanticLabel: semanticLabel,
        fallback: fallback,
      ),
    );
  }
}

/// The quiet art of an empty state: smaller than a hero, never louder than
/// the words that explain the state.
class AtchaEmptyStateArt extends StatelessWidget {
  const AtchaEmptyStateArt(
    this.artwork, {
    super.key,
    this.maxHeight = 200,
    this.fallback,
  });

  final AtchaArtwork artwork;
  final double maxHeight;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context).height;
    return AtchaArt(
      artwork,
      maxHeight: math.min(maxHeight, viewport * 0.26),
      fallback: fallback,
    );
  }
}

/// Spacing helper for compositions that let a hero overlap the content
/// below it by a little (the art's dissolved lower edge sits under the
/// title): a negative space that never exceeds [AtchaSpace.x2l].
double atchaHeroOverlap(double heroHeight) =>
    -math.min(AtchaSpace.x2l, heroHeight * 0.12);

/// Art on a light paper card: a rounded window whose backing is the art's
/// own painted backdrop, so a feathered edge has nothing to show against
/// and the art reads as a deliberate picture, not a dark blob on cream.
class AtchaArtWindow extends StatelessWidget {
  const AtchaArtWindow(
    this.artwork, {
    super.key,
    this.height = 150,
    this.fallback,
  });

  final AtchaArtwork artwork;
  final double height;
  final Widget? fallback;

  /// The backdrops the art was painted on (build manifest edge colors).
  static const _redBacking = Color(0xFF340916);
  static const _sunBacking = Color(0xFFFBF3E2);

  @override
  Widget build(BuildContext context) {
    final variant = context.colors.variant;
    if (!artwork.isBuilt(variant) && fallback != null) return fallback!;
    final backing = variant == AtchaThemeVariant.red
        ? _redBacking
        : _sunBacking;
    return ClipRRect(
      borderRadius: AtchaRadius.mdAll,
      child: DecoratedBox(
        decoration: BoxDecoration(color: backing),
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: Center(child: AtchaArt(artwork, maxHeight: height)),
        ),
      ),
    );
  }
}
