import 'package:flutter/material.dart';

/// The two ATCHA themes: one design language in two lights.
///
/// * [red]: the identity. Night wine: ruby, berry and mulberry depth, blush
///   for the partner, warm ivory paper, champagne for Premium.
/// * [yellow]: golden hour. Honey and amber depth, apricot for the partner,
///   cream paper, saffron gold for Premium.
///
/// Both keep the same structure (light words on a deep, lit world; ivory
/// paper for what you read and answer), so every component reads the same
/// roles in either theme.
enum AtchaThemeVariant {
  red,
  yellow;

  /// Stored value (`SharedPreferences`), stable across releases.
  String get key => name;

  static AtchaThemeVariant fromKey(String? key) =>
      key == yellow.name ? yellow : red;
}

/// The raw tones of one theme. The only place hex values live, together
/// with [AtchaPalette] (the red set as constants, for const contexts);
/// everything else reads roles through [AtchaColors] (`context.colors`).
///
/// Two groups:
///
/// * The **world roles**: the page itself (its gradient and glows, the
///   words on it, the accents that must read on it, the main action, the
///   selected state, glass). Red is a deep, lit world with light words;
///   yellow is a light, sunlit world with deep words.
/// * The **deep ramp** (`w950`…`w500`), the **warm tints** (`rose…`) and
///   **paper** (`ivory…`, `onPaper…`): ink, dark fills, scrims over photos,
///   shadows, pale fills and glows. In red the deep ramp is also the world.
@immutable
class AtchaTones {
  const AtchaTones({
    required this.brightness,
    required this.world,
    required this.worldRaised,
    required this.worldTop,
    required this.worldMid,
    required this.worldBottom,
    required this.glowMain,
    required this.glowSecond,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.line,
    required this.glassBase,
    required this.glassAlpha,
    required this.glassSheen,
    required this.accent,
    required this.champagneOnWorld,
    required this.sageOnWorld,
    required this.terracottaOnWorld,
    required this.actionTop,
    required this.actionBottom,
    required this.onAction,
    required this.selectedFill,
    required this.onSelected,
    required this.youFill,
    required this.onYou,
    required this.w950,
    required this.w900,
    required this.w850,
    required this.w800,
    required this.w700,
    required this.w600,
    required this.w500,
    required this.rose300,
    required this.rose200,
    required this.blush100,
    required this.roseDeep,
    required this.ivory50,
    required this.ivory100,
    required this.ivory200,
    required this.champagne,
    required this.sage,
    required this.terracotta,
    required this.onPaper,
    required this.onPaperSecondary,
    required this.onPaperTertiary,
    required this.shadow,
    required this.inkTop,
    required this.inkBottom,
    required this.worlds,
  });

  // ── World roles ────────────────────────────────────────────────────────

  /// Dark: light words on a deep world (red). Light: deep words on a light
  /// world (yellow). Drives system chrome (status bar icons, keyboards).
  final Brightness brightness;

  /// The page color (behind everything; rings that part a circle from the
  /// page use it).
  final Color world;

  /// A surface raised on the world (cards, tiles, list groups).
  final Color worldRaised;

  /// The backdrop: lit top, middle, settled bottom.
  final Color worldTop;
  final Color worldMid;
  final Color worldBottom;

  /// The backdrop's main light and its second, lower light.
  final Color glowMain;
  final Color glowSecond;

  /// Words on the world.
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  /// Hairlines on the world (used at low opacity).
  final Color line;

  /// Glass on the world: a tint at [glassAlpha] over a blur, with a sheen.
  final Color glassBase;
  final double glassAlpha;
  final Color glassSheen;

  /// Warmth that reads on the world: the partner, a selected reaction, an
  /// eyebrow.
  final Color accent;

  /// Premium, success and error as words and icons on the world.
  final Color champagneOnWorld;
  final Color sageOnWorld;
  final Color terracottaOnWorld;

  /// The main action on the world: a lit fill and its words.
  final Color actionTop;
  final Color actionBottom;
  final Color onAction;

  /// The selected state on the world (a chosen chip, a picked tile).
  final Color selectedFill;
  final Color onSelected;

  /// You: the filled circle, and the initial on it.
  final Color youFill;
  final Color onYou;

  // ── Deep ramp, warm tints, paper ───────────────────────────────────────

  final Color w950;
  final Color w900;
  final Color w850;
  final Color w800;
  final Color w700;
  final Color w600;
  final Color w500;

  /// Pale warmth: fills, veils, glows (light in both themes).
  final Color rose300;
  final Color rose200;
  final Color blush100;

  /// Warmth deep enough to read on paper (≥ 4.5:1 on [ivory100]).
  final Color roseDeep;
  final Color ivory50;
  final Color ivory100;
  final Color ivory200;

  /// Premium gold as a fill (buttons, plan edges, celebration).
  final Color champagne;
  final Color sage;
  final Color terracotta;
  final Color onPaper;
  final Color onPaperSecondary;
  final Color onPaperTertiary;

  /// The darkest warm tone, for shadows (never neutral black).
  final Color shadow;

  /// Ink: the deep action color on paper (the primary button inside a
  /// card), lit at the top. Ivory words on it ≥ 4.5:1.
  final Color inkTop;
  final Color inkBottom;

  /// One world per game family: (ink, tile).
  final Map<AtchaFamily, (Color, Color)> worlds;

  /// Night wine: ruby and berry depth, lit, never near-black. Light words;
  /// the main action is a blush-lit ivory rather than stark white.
  static const red = AtchaTones(
    brightness: Brightness.dark,
    world: AtchaPalette.wine900,
    worldRaised: AtchaPalette.wine800,
    // The Atölye board's canvas: wine-2 at the top, wine-0 at the bottom.
    worldTop: Color(0xFF4A1530),
    worldMid: Color(0xFF3C1024),
    worldBottom: Color(0xFF2A0915),
    glowMain: AtchaPalette.wine500,
    glowSecond: AtchaPalette.wine600,
    textPrimary: AtchaPalette.ivory50,
    textSecondary: AtchaPalette.textSecondaryOnWine,
    textTertiary: AtchaPalette.textTertiaryOnWine,
    line: AtchaPalette.ivory50,
    glassBase: AtchaPalette.wine950,
    glassAlpha: 0.6,
    glassSheen: Color(0x14FFF8F2),
    accent: AtchaPalette.rose300,
    champagneOnWorld: AtchaPalette.champagne,
    sageOnWorld: AtchaPalette.sage,
    terracottaOnWorld: AtchaPalette.terracotta,
    actionTop: Color(0xFFFFF3EF),
    actionBottom: Color(0xFFF6D2D9),
    onAction: AtchaPalette.wine900,
    selectedFill: Color(0xFFFCE6EA),
    onSelected: AtchaPalette.wine900,
    youFill: Color(0xFFFFF1EC),
    onYou: AtchaPalette.wine900,
    w950: AtchaPalette.wine950,
    w900: AtchaPalette.wine900,
    w850: AtchaPalette.wine850,
    w800: AtchaPalette.wine800,
    w700: AtchaPalette.wine700,
    w600: AtchaPalette.wine600,
    w500: AtchaPalette.wine500,
    rose300: AtchaPalette.rose300,
    rose200: AtchaPalette.rose200,
    blush100: AtchaPalette.blush100,
    roseDeep: AtchaPalette.roseDeep,
    ivory50: AtchaPalette.ivory50,
    ivory100: AtchaPalette.ivory100,
    ivory200: AtchaPalette.ivory200,
    champagne: AtchaPalette.champagne,
    sage: AtchaPalette.sage,
    terracotta: AtchaPalette.terracotta,
    onPaper: AtchaPalette.onPaper,
    onPaperSecondary: AtchaPalette.onPaperSecondary,
    onPaperTertiary: AtchaPalette.onPaperTertiary,
    shadow: Color(0xFF14030A),
    inkTop: Color(0xFF7A2042),
    inkBottom: Color(0xFF4A1028),
    worlds: {
      AtchaFamily.predict: (Color(0xFFE1BCC5), Color(0xFF51303D)),
      AtchaFamily.whoMore: (Color(0xFFE5B8C0), Color(0xFF55313E)),
      AtchaFamily.wouldYouRather: (Color(0xFFE4C9A9), Color(0xFF56383B)),
      AtchaFamily.thisOrThat: (Color(0xFFE2B9AC), Color(0xFF57343C)),
      AtchaFamily.whatWouldYouDo: (Color(0xFFDCC0CA), Color(0xFF53343F)),
      AtchaFamily.redGreen: (Color(0xFFDBC6B8), Color(0xFF52343C)),
      AtchaFamily.guess: (Color(0xFFD9C6BF), Color(0xFF503640)),
      AtchaFamily.guides: (Color(0xFFEEDDCF), Color(0xFF563640)),
    },
  );

  /// Sunlit: a light world of #F8CD5E and its paler tints, deep honey
  /// words, coral warmth, white-cream paper, deep amber ink for actions.
  static const yellow = AtchaTones(
    brightness: Brightness.light,
    world: Color(0xFFFFF8EB),
    worldRaised: Color(0xFFFFFDF5),
    // The board's daylight canvas: a strong yellow, lighter at the top.
    worldTop: Color(0xFFFFE9A8),
    worldMid: Color(0xFFFBDF94),
    worldBottom: Color(0xFFF7D27C),
    glowMain: Color(0xFFFFE9C1),
    glowSecond: Color(0xFFFFDCCA),
    textPrimary: Color(0xFF3A2405),
    textSecondary: Color(0xFF5E4119),
    textTertiary: Color(0xFF76552A),
    line: Color(0xFF3A2405),
    glassBase: Color(0xFFFFFDF5),
    glassAlpha: 0.62,
    glassSheen: Color(0x80FFFFFF),
    accent: Color(0xFFA0361F),
    champagneOnWorld: Color(0xFF8A5A00),
    sageOnWorld: Color(0xFF4F6B2A),
    terracottaOnWorld: Color(0xFFB03A22),
    actionTop: Color(0xFFFAD9B9),
    actionBottom: Color(0xFFF4C99E),
    onAction: Color(0xFF3A2405),
    selectedFill: Color(0xFFF3D7A8),
    onSelected: Color(0xFF3A2405),
    youFill: Color(0xFFF7DFBA),
    onYou: Color(0xFF3A2405),
    w950: Color(0xFF2C1505),
    w900: Color(0xFF402008),
    w850: Color(0xFF502A0A),
    w800: Color(0xFF62350D),
    w700: Color(0xFF733F0F),
    w600: Color(0xFFA45F16),
    w500: Color(0xFFDE8E22),
    rose300: Color(0xFFF9B98A),
    rose200: Color(0xFFFBD3B5),
    blush100: Color(0xFFFEEBDC),
    roseDeep: Color(0xFFA63C28),
    ivory50: Color(0xFFFFFDF5),
    ivory100: Color(0xFFFFF8EE),
    ivory200: Color(0xFFF8EEDB),
    champagne: Color(0xFFF2B33D),
    sage: Color(0xFFC2D7A0),
    terracotta: Color(0xFFF8AA84),
    onPaper: Color(0xFF3A2405),
    onPaperSecondary: Color(0xFF5E4119),
    onPaperTertiary: Color(0xFF76552A),
    shadow: Color(0xFF6B4510),
    inkTop: Color(0xFFA65A14),
    inkBottom: Color(0xFF7A400B),
    worlds: {
      AtchaFamily.predict: (Color(0xFF8A543E), Color(0xFFFAE8D8)),
      AtchaFamily.whoMore: (Color(0xFF92523C), Color(0xFFFDE0D2)),
      AtchaFamily.wouldYouRather: (Color(0xFF7F5D2C), Color(0xFFFCEAB4)),
      AtchaFamily.thisOrThat: (Color(0xFFA04F12), Color(0xFFFDE3C6)),
      AtchaFamily.whatWouldYouDo: (Color(0xFF875B3C), Color(0xFFF5E6D6)),
      AtchaFamily.redGreen: (Color(0xFF805D37), Color(0xFFF5E9D7)),
      AtchaFamily.guess: (Color(0xFF825E48), Color(0xFFF6E8DB)),
      AtchaFamily.guides: (Color(0xFF7A5A2E), Color(0xFFF6EAD5)),
    },
  );

  static AtchaTones of(AtchaThemeVariant variant) => switch (variant) {
    AtchaThemeVariant.red => red,
    AtchaThemeVariant.yellow => yellow,
  };

  bool get isLight => brightness == Brightness.light;

  /// Blends every tone toward [other] (theme switches animate).
  AtchaTones lerp(AtchaTones other, double t) {
    if (identical(this, other) || t <= 0) return this;
    if (t >= 1) return other;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AtchaTones(
      brightness: t < 0.5 ? brightness : other.brightness,
      world: l(world, other.world),
      worldRaised: l(worldRaised, other.worldRaised),
      worldTop: l(worldTop, other.worldTop),
      worldMid: l(worldMid, other.worldMid),
      worldBottom: l(worldBottom, other.worldBottom),
      glowMain: l(glowMain, other.glowMain),
      glowSecond: l(glowSecond, other.glowSecond),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      line: l(line, other.line),
      glassBase: l(glassBase, other.glassBase),
      glassAlpha: glassAlpha + (other.glassAlpha - glassAlpha) * t,
      glassSheen: l(glassSheen, other.glassSheen),
      accent: l(accent, other.accent),
      champagneOnWorld: l(champagneOnWorld, other.champagneOnWorld),
      sageOnWorld: l(sageOnWorld, other.sageOnWorld),
      terracottaOnWorld: l(terracottaOnWorld, other.terracottaOnWorld),
      actionTop: l(actionTop, other.actionTop),
      actionBottom: l(actionBottom, other.actionBottom),
      onAction: l(onAction, other.onAction),
      selectedFill: l(selectedFill, other.selectedFill),
      onSelected: l(onSelected, other.onSelected),
      youFill: l(youFill, other.youFill),
      onYou: l(onYou, other.onYou),
      w950: l(w950, other.w950),
      w900: l(w900, other.w900),
      w850: l(w850, other.w850),
      w800: l(w800, other.w800),
      w700: l(w700, other.w700),
      w600: l(w600, other.w600),
      w500: l(w500, other.w500),
      rose300: l(rose300, other.rose300),
      rose200: l(rose200, other.rose200),
      blush100: l(blush100, other.blush100),
      roseDeep: l(roseDeep, other.roseDeep),
      ivory50: l(ivory50, other.ivory50),
      ivory100: l(ivory100, other.ivory100),
      ivory200: l(ivory200, other.ivory200),
      champagne: l(champagne, other.champagne),
      sage: l(sage, other.sage),
      terracotta: l(terracotta, other.terracotta),
      onPaper: l(onPaper, other.onPaper),
      onPaperSecondary: l(onPaperSecondary, other.onPaperSecondary),
      onPaperTertiary: l(onPaperTertiary, other.onPaperTertiary),
      shadow: l(shadow, other.shadow),
      inkTop: l(inkTop, other.inkTop),
      inkBottom: l(inkBottom, other.inkBottom),
      worlds: {
        for (final f in AtchaFamily.values)
          f: (
            l(worlds[f]!.$1, other.worlds[f]!.$1),
            l(worlds[f]!.$2, other.worlds[f]!.$2),
          ),
      },
    );
  }
}

/// The red theme's tones as constants (night wine). Prefer `context.colors`
/// everywhere: these exist for const contexts that cannot reach a theme.
abstract final class AtchaPalette {
  // World: ruby and berry depth, lit, never near-black.
  static const Color wine950 = Color(0xFF270914);
  static const Color wine900 = Color(0xFF360B1A);
  static const Color wine850 = Color(0xFF420F21);
  static const Color wine800 = Color(0xFF4F1329);
  static const Color wine700 = Color(0xFF661B37);
  static const Color wine600 = Color(0xFF88254A);
  static const Color wine500 = Color(0xFFB4345A);

  // Rose: the partner, warmth, reactions.
  static const Color rose300 = Color(0xFFE5B8C0);
  static const Color rose200 = Color(0xFFF9CBD5);
  static const Color blush100 = Color(0xFFFDE7EA);

  /// Rose deep enough to read on paper (≥ 4.5:1 on ivory100).
  static const Color roseDeep = Color(0xFFA3325A);

  // Ivory: text on wine, and paper.
  static const Color ivory50 = Color(0xFFFFF8F2);
  static const Color ivory100 = Color(0xFFF8EDE3);
  static const Color ivory200 = Color(0xFFEEDDCF);

  // Accents, used deliberately.
  static const Color champagne = Color(0xFFE4C9A9);
  static const Color sage = Color(0xFFA9CEA7);
  static const Color terracotta = Color(0xFFF39478);

  // Text.
  static const Color textSecondaryOnWine = Color(0xFFEED6DB);
  static const Color textTertiaryOnWine = Color(0xFFC9A6B1);
  static const Color onPaper = Color(0xFF2E0A19);
  static const Color onPaperSecondary = Color(0xFF6B4150);
  static const Color onPaperTertiary = Color(0xFF7D5363);
}

/// A game family. Each has a restrained "world": a pale ink for icons and
/// highlights, a deep tint for its tiles, and a glow for its stage.
enum AtchaFamily {
  predict,
  whoMore,
  wouldYouRather,
  thisOrThat,
  whatWouldYouDo,
  redGreen,
  guess,
  guides;

  /// Maps a catalog key (`who_more`, `red_green`, …) to its family; null
  /// for unknown keys.
  static AtchaFamily? fromKey(String? key) => switch (key) {
    // 1.0.5 families borrow the world of their nearest relative.
    'predict' || 'kac_kalp' => predict,
    'who_more' => whoMore,
    'would_you_rather' => wouldYouRather,
    'this_or_that' || 'hizli_tur' => thisOrThat,
    'what_would_you_do' || 'sirala' => whatWouldYouDo,
    'red_green' => redGreen,
    // 1.2 families: Bize Göre sets a norm (the scenario world), Fark Ettim is
    // warm (the hearts world), Merdiven is a guided climb (the journey world).
    'bize_gore' => whatWouldYouDo,
    'fark_ettim' => predict,
    'merdiven' => guides,
    'guess' || 'bizim_quiz' => guess,
    'guides' || 'guide' => guides,
    _ => null,
  };
}

/// The tint pair of an [AtchaFamily]: tiles stay in the theme's world,
/// warmed toward the family's hue.
@immutable
class AtchaFamilyWorld {
  const AtchaFamilyWorld({
    required this.ink,
    required this.deep,
    this.base = AtchaPalette.wine850,
  });

  /// Pale accent: icons, the duotone fill, a selected outline. ≥ 4.5:1 on
  /// the world and on its own tile.
  final Color ink;

  /// Tile surface: the world warmed 20 % toward [ink]. Ivory text ≥ 4.5:1.
  final Color deep;

  /// The world the tile fades into.
  final Color base;

  /// Soft glow for the family's stage backdrop.
  Color get glow => ink.withValues(alpha: 0.24);

  /// Diagonal gradient for a family tile: [deep] fading into the world,
  /// with a breath of [ink] at the lit corner.
  LinearGradient get tileGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color.lerp(deep, ink, 0.08)!, deep, Color.lerp(deep, base, 0.7)!],
    stops: const [0, 0.4, 1],
  );
}

/// What a thing is *for*, as a colour: the secondary palette of Atcha. The
/// wine canvas stays dominant; a hue only tells you where you are (a
/// category, a section, a state), never decorates. Always paired with a word
/// or a shape, never colour alone.
enum AtchaHue {
  /// Today, the daily question: warm ivory and blush.
  daily,

  /// Games and quick play: coral.
  play,

  /// Deep and reflective: muted plum.
  deep,

  /// Memories: cream, neutral beside photographs.
  memories,

  /// Journeys and growth: mineral sage.
  journey,

  /// Conversation: soft rose.
  talk,

  /// Shared and special: wine with a restrained metal.
  shared,
}

/// One [AtchaHue] in the current theme.
@immutable
class AtchaHueTone {
  const AtchaHueTone({
    required this.ink,
    required this.tint,
    required this.paper,
    required this.deepInk,
  });

  /// The hue as words, icons and rules on the canvas (≥ 4.5:1 on it).
  final Color ink;

  /// A quiet fill on the canvas (a medallion's ground, a section wash).
  final Color tint;

  /// The pale editorial surface of this hue (ink [deepInk] on it).
  final Color paper;

  /// The hue deep enough to read on its own [paper].
  final Color deepInk;
}

/// Color roles. Field names follow `docs/design-system.md`
/// (`background.primary` → [backgroundPrimary]).
///
/// The historic "inverse" roles now mean **paper**: the ivory card that
/// carries the thing you read or answer. `surfaceInverse` is the paper,
/// `textOnInverse` the dark ink on it. Everything below the role fields is
/// derived from [tones], so a theme is one [AtchaTones] set.
@immutable
class AtchaColors extends ThemeExtension<AtchaColors> {
  const AtchaColors({
    required this.variant,
    required this.tones,
    required this.brightness,
    required this.backgroundPrimary,
    required this.backgroundSecondary,
    required this.surfacePrimary,
    required this.surfaceSecondary,
    required this.surfaceElevated,
    required this.surfaceInverse,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.textOnInverse,
    required this.textOnInverseSecondary,
    required this.borderSubtle,
    required this.borderStrong,
    required this.accentPrimary,
    required this.accentSubtle,
    required this.success,
    required this.warning,
    required this.error,
    required this.scrim,
  });

  /// Builds the roles of one theme from its tones.
  AtchaColors.fromTones(this.variant, AtchaTones t)
    : tones = t,
      brightness = t.brightness,
      backgroundPrimary = t.world,
      backgroundSecondary = t.worldMid,
      surfacePrimary = t.worldRaised,
      surfaceSecondary = t.isLight
          ? Color.lerp(t.worldRaised, t.ivory50, 0.5)!
          : Color.lerp(t.w800, t.w700, 0.4)!,
      surfaceElevated = t.isLight ? t.ivory50 : t.w700,
      surfaceInverse = t.ivory100,
      textPrimary = t.textPrimary,
      textSecondary = t.textSecondary,
      textTertiary = t.textTertiary,
      textOnInverse = t.onPaper,
      textOnInverseSecondary = t.onPaperSecondary,
      // A hairline that warms with the world beneath it.
      borderSubtle = t.line.withValues(alpha: t.isLight ? 0.12 : 0.13),
      borderStrong = t.textPrimary,
      accentPrimary = t.accent,
      accentSubtle = t.accent.withValues(alpha: t.isLight ? 0.12 : 0.16),
      success = t.sageOnWorld,
      warning = t.champagneOnWorld,
      error = t.terracottaOnWorld,
      scrim = t.shadow.withValues(alpha: t.isLight ? 0.24 : 0.62);

  /// The red theme: night wine. The identity, and the default.
  static final AtchaColors red = AtchaColors.fromTones(
    AtchaThemeVariant.red,
    AtchaTones.red,
  );

  /// The yellow theme: golden hour.
  static final AtchaColors yellow = AtchaColors.fromTones(
    AtchaThemeVariant.yellow,
    AtchaTones.yellow,
  );

  /// The default theme (red), for code without a [BuildContext].
  static AtchaColors get wine => red;

  static AtchaColors forVariant(AtchaThemeVariant variant) => switch (variant) {
    AtchaThemeVariant.red => red,
    AtchaThemeVariant.yellow => yellow,
  };

  /// Kept for call sites written for two modes: the default theme.
  static AtchaColors get light => red;
  static AtchaColors get dark => red;
  static AtchaColors of(Brightness brightness) => red;

  final AtchaThemeVariant variant;
  final AtchaTones tones;
  final Brightness brightness;
  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color surfacePrimary;
  final Color surfaceSecondary;
  final Color surfaceElevated;

  /// The paper card.
  final Color surfaceInverse;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  /// Ink on paper.
  final Color textOnInverse;
  final Color textOnInverseSecondary;
  final Color borderSubtle;
  final Color borderStrong;

  /// Warmth: the partner, the selected reaction.
  final Color accentPrimary;
  final Color accentSubtle;
  final Color success;
  final Color warning;
  final Color error;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  /// The semantic colour of [hue] in this theme.
  AtchaHueTone hue(AtchaHue hue) =>
      (tones.isLight ? _lightHues : _darkHues)[hue]!;

  static const Map<AtchaHue, AtchaHueTone> _darkHues = {
    AtchaHue.daily: AtchaHueTone(
      ink: Color(0xFFFFEFE4),
      tint: Color(0xFF55303A),
      paper: Color(0xFFF5DDE3),
      deepInk: Color(0xFF7A2042),
    ),
    AtchaHue.play: AtchaHueTone(
      ink: Color(0xFFFF9C80),
      tint: Color(0xFF5E2D2D),
      paper: Color(0xFFF8DCD2),
      deepInk: Color(0xFFA9392A),
    ),
    AtchaHue.deep: AtchaHueTone(
      ink: Color(0xFFCDB4EA),
      tint: Color(0xFF442A58),
      paper: Color(0xFFE9DFF4),
      deepInk: Color(0xFF5B3A83),
    ),
    AtchaHue.memories: AtchaHueTone(
      ink: Color(0xFFEEDFC9),
      tint: Color(0xFF4D3B39),
      paper: Color(0xFFF3EADC),
      deepInk: Color(0xFF6B4A33),
    ),
    AtchaHue.journey: AtchaHueTone(
      ink: Color(0xFFAFD3BD),
      tint: Color(0xFF2F4A41),
      paper: Color(0xFFDFEDE1),
      deepInk: Color(0xFF2F6A4E),
    ),
    AtchaHue.talk: AtchaHueTone(
      ink: Color(0xFFF4B8CB),
      tint: Color(0xFF6A2C45),
      paper: Color(0xFFF8DAE5),
      deepInk: Color(0xFFA3325A),
    ),
    AtchaHue.shared: AtchaHueTone(
      ink: Color(0xFFE4C9A9),
      tint: Color(0xFF55192F),
      paper: Color(0xFFF2E5CE),
      deepInk: Color(0xFF7A5A2A),
    ),
  };

  static const Map<AtchaHue, AtchaHueTone> _lightHues = {
    AtchaHue.daily: AtchaHueTone(
      ink: Color(0xFF7A4A12),
      tint: Color(0xFFF7E5C9),
      paper: Color(0xFFFFF8EE),
      deepInk: Color(0xFF8A4B10),
    ),
    AtchaHue.play: AtchaHueTone(
      ink: Color(0xFFB03A22),
      tint: Color(0xFFFBD9CB),
      paper: Color(0xFFFCE6DD),
      deepInk: Color(0xFFA03520),
    ),
    AtchaHue.deep: AtchaHueTone(
      ink: Color(0xFF5F3E8C),
      tint: Color(0xFFE6DCF2),
      paper: Color(0xFFF0E9F8),
      deepInk: Color(0xFF51327E),
    ),
    AtchaHue.memories: AtchaHueTone(
      ink: Color(0xFF6B5030),
      tint: Color(0xFFEFE3CC),
      paper: Color(0xFFF7EFE0),
      deepInk: Color(0xFF5C4426),
    ),
    AtchaHue.journey: AtchaHueTone(
      ink: Color(0xFF3E6B4F),
      tint: Color(0xFFDCE9D6),
      paper: Color(0xFFEBF3E5),
      deepInk: Color(0xFF2F5A40),
    ),
    AtchaHue.talk: AtchaHueTone(
      ink: Color(0xFFA23A5E),
      tint: Color(0xFFF6D6DF),
      paper: Color(0xFFFBE6EC),
      deepInk: Color(0xFF8E2C4F),
    ),
    AtchaHue.shared: AtchaHueTone(
      ink: Color(0xFF8A5A00),
      tint: Color(0xFFF3DFB0),
      paper: Color(0xFFFAF0D4),
      deepInk: Color(0xFF744A00),
    ),
  };

  // ---------------------------------------------------------------------
  // Chat. Two people, two tones, both inside the palette (never a gender
  // code): you speak in deep rose, your partner on warm paper.

  /// Your bubble.
  Color get bubbleMine =>
      tones.isLight ? tones.inkTop : const Color(0xFF8B2F55);
  Color get onBubbleMine => const Color(0xFFFFF6F1);

  /// Your partner's bubble.
  Color get bubblePartner =>
      tones.isLight ? const Color(0xFFEFDFC5) : const Color(0xFFF2E3DA);
  Color get onBubblePartner => tones.onPaper;

  // ---------------------------------------------------------------------
  // Paper.

  /// The card surface. Tinted toward the theme so it never glares:
  /// GÜNEŞ cream-honey, BORDO blush (CIE L* 90–94, test/design/contrast_test).
  Color get paper =>
      tones.isLight ? const Color(0xFFF7EAD5) : const Color(0xFFF5DDE3);

  /// The lit top edge of paper; also the primary button fill.
  Color get paperHighlight =>
      tones.isLight ? const Color(0xFFFAF1E1) : const Color(0xFFFFE9ED);

  /// Paper in shade: stacked sheets, borders on paper, pressed paper.
  Color get paperShade =>
      tones.isLight ? const Color(0xFFEFDFC5) : tones.ivory200;
  Color get onPaper => tones.onPaper;
  Color get onPaperSecondary => tones.onPaperSecondary;

  /// Meta on paper (≥ 4.5:1 on paper).
  Color get onPaperTertiary => tones.onPaperTertiary;

  /// Hairline on paper.
  Color get paperBorder => tones.onPaper.withValues(alpha: 0.09);

  /// The warm wash across paper: lit top-left, a blush of warmth at the
  /// far corner.
  LinearGradient get paperGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [paperHighlight, paper, Color.lerp(paper, tones.blush100, 0.55)!],
    stops: const [0, 0.55, 1],
  );

  // ---------------------------------------------------------------------
  // Glass.

  /// Translucent world for the nav bar, sheets and sticky headers (drawn
  /// over a blur).
  Color get glass => tones.glassBase.withValues(alpha: tones.glassAlpha);

  /// Denser glass for sheets and dialogs that carry long text.
  Color get glassStrong => (tones.isLight ? tones.glassBase : tones.w900)
      .withValues(alpha: tones.isLight ? 0.94 : 0.88);

  /// Hairline edge of glass.
  Color get glassBorder =>
      tones.line.withValues(alpha: tones.isLight ? 0.1 : 0.11);

  /// The sheen on the top of a glass surface.
  Color get glassHighlight => tones.glassSheen;

  // ---------------------------------------------------------------------
  // Glow and accents.

  /// The deep glow behind a stage.
  Color get glow => tones.glowMain;
  Color get glowRose => tones.rose300;
  Color get glowChampagne => tones.champagne;

  /// Warmth on the world: words, icons, rings (the partner).
  Color get rose => tones.accent;

  /// Pale warmth: fills and veils (dark words on it).
  Color get roseLight => tones.rose200;

  /// Warmth as a fill under dark words (the partner's card, a warm pill).
  Color get roseFill => tones.rose300;
  Color get roseDeep => tones.roseDeep;
  Color get blush => tones.blush100;

  /// Premium as words and icons on the world.
  Color get champagne => tones.champagneOnWorld;

  /// Premium gold as a fill (its words: [onChampagne]).
  Color get champagneFill => tones.champagne;

  /// Words and glyphs on a family world's ink used as a fill (pale inks
  /// in red, deep inks in yellow).
  Color get onFamilyInk => tones.isLight ? tones.ivory50 : tones.w900;

  /// Words and glyphs on a [rose] fill.
  Color get onRose => tones.isLight ? tones.ivory50 : tones.w900;
  Color get onChampagne => tones.isLight ? tones.onPaper : tones.w900;
  Color get sage => tones.sageOnWorld;
  Color get terracotta => tones.terracottaOnWorld;

  /// Is this a light world (deep words)?
  bool get isLight => tones.isLight;

  /// The main action on the world: a lit fill and its words.
  LinearGradient get actionGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [tones.actionTop, tones.actionBottom],
  );
  Color get action => tones.actionBottom;
  Color get onAction => tones.onAction;

  /// The selected state on the world.
  /// A selected answer on paper uses a pale honey fill in GÜNEŞ.
  /// Keep dark ink for words/outlines, rather than flooding the card with brown.
  Color get paperSelection => isLight ? tones.selectedFill : ink;
  Color get onPaperSelection => isLight ? onPaper : paperHighlight;
  Color get paperSelectionSecondary =>
      isLight ? onPaperSecondary : paperHighlight.withValues(alpha: 0.82);
  Color get selectionOutline => isLight ? ink : paperSelection;

  /// Small waiting/reveal medallions share the action palette.
  LinearGradient get stageActionGradient =>
      isLight ? actionGradient : inkGradient;
  Color get onStageAction => isLight ? onAction : paperHighlight;

  Color get selectedFill => tones.selectedFill;
  Color get onSelected => tones.onSelected;

  /// The world ramp, for the rare composition that needs a specific step.
  /// (Named after the red theme's wine; in yellow it is the honey ramp.)
  Color get wine950 => tones.w950;
  Color get wine900 => tones.w900;
  Color get wine850 => tones.w850;
  Color get wine800 => tones.w800;
  Color get wine700 => tones.w700;
  Color get wine600 => tones.w600;
  Color get wine500 => tones.w500;

  /// A hero wash on the world: the glow step blooming out of the deep
  /// world (premium headers, a highlighted module).
  LinearGradient get heroGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: tones.isLight
        ? [const Color(0xFFFFE9CE), tones.worldRaised, tones.worldMid]
        : [Color.lerp(tones.w600, tones.w500, 0.35)!, tones.w700, tones.w850],
    stops: const [0, 0.45, 1],
  );

  /// A raised surface on the world: lit at the top, settling into the
  /// world (cards, tiles, list groups).
  LinearGradient get raisedGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: tones.isLight
        ? [tones.worldRaised, const Color(0xFFF7E9D4)]
        : [Color.lerp(tones.w800, tones.w700, 0.55)!, tones.w800],
  );

  /// Ink: the action color on paper (solid).
  Color get ink => tones.inkBottom;

  /// Ink as a lit fill for buttons on paper.
  LinearGradient get inkGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [tones.inkTop, tones.inkBottom],
  );

  /// You: a filled circle ([onYou] for your initial). Your partner: a warm
  /// ring.
  Color get you => tones.youFill;
  Color get onYou => tones.onYou;
  Color get partner => tones.accent;

  /// The partner's ring on paper.
  Color get partnerOnPaper => tones.roseDeep;

  /// Today invitation surfaces, shared with the Figma implementation reference.
  Color get todayQuestion =>
      isLight ? const Color(0xFFFFFDF5) : const Color(0xFFEDD3D5);
  Color get todayQuestionAccent =>
      isLight ? const Color(0xFF963D25) : const Color(0xFFA82956);
  Color get todayQuiz =>
      isLight ? const Color(0xFFF7E9D4) : const Color(0xFF56323F);
  Color get todayGame =>
      isLight ? const Color(0xFFFADEC9) : const Color(0xFF59343E);

  /// The world of a game family.
  AtchaFamilyWorld family(AtchaFamily family) {
    final (ink, deep) = tones.worlds[family]!;
    return AtchaFamilyWorld(ink: ink, deep: deep, base: tones.worldMid);
  }

  // ---------------------------------------------------------------------
  // Depth.

  /// Paper resting on the world: a wide, warm, low shadow plus a tight
  /// contact shadow.
  List<BoxShadow> get paperShadow => [
    BoxShadow(
      color: tones.shadow.withValues(alpha: isLight ? 0.16 : 0.5),
      offset: const Offset(0, 22),
      blurRadius: 48,
      spreadRadius: -12,
    ),
    BoxShadow(
      color: tones.shadow.withValues(alpha: isLight ? 0.10 : 0.28),
      offset: const Offset(0, 3),
      blurRadius: 8,
    ),
  ];

  /// Floating layers (toasts, popovers, the wide-screen nav pill).
  List<BoxShadow> get floatingShadow => [
    BoxShadow(
      color: tones.shadow.withValues(alpha: isLight ? 0.16 : 0.42),
      offset: const Offset(0, 16),
      blurRadius: 40,
      spreadRadius: -8,
    ),
  ];

  /// A warm shadow tone at [alpha] (softer on a light world).
  Color shade(double alpha) =>
      tones.shadow.withValues(alpha: tones.isLight ? alpha * 0.5 : alpha);

  /// Hairline border for floating layers.
  Border? get floatingBorder => Border.all(color: glassBorder);

  /// A soft colored halo behind an accent element (the primary button, a
  /// selected tile).
  List<BoxShadow> glowShadow(Color color, {double strength = 1}) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3 * strength),
      blurRadius: 28,
      spreadRadius: -6,
      offset: const Offset(0, 10),
    ),
  ];

  /// The accent on paper: deep warmth, so it reads on ivory.
  Color get accentOnInverse => tones.roseDeep;

  /// Words over a photo (on [photoScrim]): light in both themes.
  Color get onPhoto => tones.ivory50;

  /// The darkening laid over a photo so words read on it (deep in both
  /// themes).
  Color photoScrim(double alpha) => tones.w950.withValues(alpha: alpha);

  /// Settles art (not photos) toward the world so words read over it:
  /// the deep world in red, the light world in yellow.
  Color settle(double alpha) => tones.isLight
      ? tones.worldTop.withValues(alpha: alpha * 0.9)
      : tones.w950.withValues(alpha: alpha);

  /// Written-but-hidden placeholder bars on the world.
  Color get placeholder => textPrimary.withValues(alpha: 0.14);

  /// [placeholder] on paper.
  Color get placeholderOnInverse => textOnInverse.withValues(alpha: 0.12);

  /// Pressed tint for content on the world.
  Color get pressOverlay => textPrimary.withValues(alpha: 0.08);

  /// Pressed tint for content on paper.
  Color get pressOverlayOnInverse => textOnInverse.withValues(alpha: 0.07);

  /// A theme is one tone set: nothing overrides single tokens.
  @override
  AtchaColors copyWith() => this;

  @override
  AtchaColors lerp(AtchaColors? other, double t) {
    if (other == null || identical(this, other)) return this;
    if (t <= 0) return this;
    if (t >= 1) return other;
    return AtchaColors.fromTones(
      t < 0.5 ? variant : other.variant,
      tones.lerp(other.tones, t),
    );
  }
}

/// 4-pt spacing scale. Nothing outside this scale.
abstract final class AtchaSpace {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double x2l = 32;
  static const double x3l = 48;
  static const double x4l = 64;
  static const double x5l = 80;

  /// Horizontal screen gutter.
  static const double gutter = xl;

  /// Maximum width of a reading column (forms, answers, settings).
  static const double readable = 600;

  /// Maximum width of a hub (galleries, shelves, grids).
  static const double hub = 1100;

  /// Minimum interactive size.
  static const double minTarget = 48;

  /// Height of a primary button.
  static const double buttonHeight = 56;

  /// Height of a compact button.
  static const double buttonHeightCompact = 44;

  /// Height of the bottom navigation bar, excluding the safe area.
  static const double navBarHeight = 60;

  /// Height of a top bar.
  static const double topBarHeight = 56;

  /// Hairline width.
  static const double hairline = 1;
}

/// Corner radii. Paper and sheets are generous; controls are pills.
abstract final class AtchaRadius {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 18;
  static const double lg = 28;
  static const double xl = 36;
  static const double pill = 999;

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius lgTop = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
  static const BorderRadius xlTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}
