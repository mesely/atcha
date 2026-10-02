import 'package:flutter/material.dart';

/// The raw wine palette. The only place hex values live; everything else
/// reads roles through [AtchaColors] (`context.colors`).
///
/// ATCHA ships one identity theme: the same wine world in light and dark
/// system modes.
abstract final class AtchaPalette {
  // Wine: the world.
  static const Color wine950 = Color(0xFF170609);
  static const Color wine900 = Color(0xFF22090F);
  static const Color wine850 = Color(0xFF2B0D15);
  static const Color wine800 = Color(0xFF361220);
  static const Color wine700 = Color(0xFF4A1A2B);
  static const Color wine600 = Color(0xFF64253A);
  static const Color wine500 = Color(0xFF84324C);

  // Rose: the partner, warmth, reactions.
  static const Color rose300 = Color(0xFFE7A9B0);
  static const Color rose200 = Color(0xFFF2C9CB);
  static const Color blush100 = Color(0xFFF8E3E0);

  /// Rose deep enough to read on paper (4.7:1 on ivory100).
  static const Color roseDeep = Color(0xFFA44A62);

  // Ivory: text on wine, and paper.
  static const Color ivory50 = Color(0xFFFBF5EE);
  static const Color ivory100 = Color(0xFFF4EADF);
  static const Color ivory200 = Color(0xFFE9DACA);

  // Accents, used deliberately.
  static const Color champagne = Color(0xFFE9C38F);
  static const Color sage = Color(0xFF9DBF9E);
  static const Color terracotta = Color(0xFFE08A6D);

  // Text.
  static const Color textSecondaryOnWine = Color(0xFFD9C4BE);
  static const Color textTertiaryOnWine = Color(0xFFA88E8C);
  static const Color onPaper = Color(0xFF2A0E17);
  static const Color onPaperSecondary = Color(0xFF6B4A50);
  static const Color onPaperTertiary = Color(0xFF7D5C62);

  // Family worlds: one pale ink and one deep tile tint per game family.
  static const Color mauve = Color(0xFFD9A6C6);
  static const Color mauveDeep = Color(0xFF43222E);
  static const Color roseWorldDeep = Color(0xFF45232B);
  static const Color champagneDeep = Color(0xFF462626);
  static const Color apricot = Color(0xFFEDA383);
  static const Color apricotDeep = Color(0xFF462224);
  static const Color lavender = Color(0xFFC2A8D8);
  static const Color lavenderDeep = Color(0xFF402330);
  static const Color sageLight = Color(0xFFA9C8A6);
  static const Color sageDeep = Color(0xFF3D2729);
  static const Color mist = Color(0xFF9FC6C4);
  static const Color mistDeep = Color(0xFF3B272E);
  static const Color ivoryDeep = Color(0xFF462A2E);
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
    'predict' => predict,
    'who_more' => whoMore,
    'would_you_rather' => wouldYouRather,
    'this_or_that' => thisOrThat,
    'what_would_you_do' => whatWouldYouDo,
    'red_green' => redGreen,
    'guess' => guess,
    'guides' || 'guide' => guides,
    _ => null,
  };
}

/// The tint pair of an [AtchaFamily]. Subtle by design: tiles stay wine,
/// only warmed toward the family's hue.
@immutable
class AtchaFamilyWorld {
  const AtchaFamilyWorld({required this.ink, required this.deep});

  /// Pale accent: icons, the duotone fill, a selected outline. ≥ 8.8:1 on
  /// wine900.
  final Color ink;

  /// Tile surface: wine warmed 14 % toward [ink]. Ivory text ≥ 11.8:1.
  final Color deep;

  /// Soft glow for the family's stage backdrop.
  Color get glow => ink.withValues(alpha: 0.22);

  /// Vertical gradient for a family tile: [deep] fading into the wine.
  LinearGradient get tileGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [deep, Color.lerp(deep, AtchaPalette.wine850, 0.65)!],
  );
}

/// Color roles. Field names follow `docs/design-system.md`
/// (`background.primary` → [backgroundPrimary]).
///
/// The historic "inverse" roles now mean **paper**: the ivory card that
/// carries the thing you read or answer. `surfaceInverse` is the paper,
/// `textOnInverse` the dark wine ink on it.
@immutable
class AtchaColors extends ThemeExtension<AtchaColors> {
  const AtchaColors({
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

  /// The one ATCHA palette.
  static const AtchaColors wine = AtchaColors(
    // Dark: system chrome (status bar icons, keyboards) reads light-on-dark.
    brightness: Brightness.dark,
    backgroundPrimary: AtchaPalette.wine900,
    backgroundSecondary: AtchaPalette.wine850,
    surfacePrimary: AtchaPalette.wine800,
    surfaceSecondary: Color(0xFF3E1525),
    surfaceElevated: AtchaPalette.wine700,
    surfaceInverse: AtchaPalette.ivory100,
    textPrimary: AtchaPalette.ivory50,
    textSecondary: AtchaPalette.textSecondaryOnWine,
    textTertiary: AtchaPalette.textTertiaryOnWine,
    textOnInverse: AtchaPalette.onPaper,
    textOnInverseSecondary: AtchaPalette.onPaperSecondary,
    // Ivory at 12 %: a hairline that warms with the wine beneath it.
    borderSubtle: Color(0x1FFBF5EE),
    borderStrong: AtchaPalette.ivory50,
    accentPrimary: AtchaPalette.rose300,
    accentSubtle: Color(0x24E7A9B0),
    success: AtchaPalette.sage,
    warning: AtchaPalette.champagne,
    error: AtchaPalette.terracotta,
    scrim: Color(0x99170609),
  );

  /// Kept for call sites written for two modes: both are [wine].
  static const AtchaColors light = wine;
  static const AtchaColors dark = wine;

  /// Every brightness gets the same identity palette.
  static AtchaColors of(Brightness brightness) => wine;

  final Brightness brightness;
  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color surfacePrimary;
  final Color surfaceSecondary;
  final Color surfaceElevated;

  /// The paper card (ivory100).
  final Color surfaceInverse;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  /// Ink on paper.
  final Color textOnInverse;
  final Color textOnInverseSecondary;
  final Color borderSubtle;
  final Color borderStrong;

  /// Dusty rose: the partner, warmth, the selected reaction.
  final Color accentPrimary;
  final Color accentSubtle;
  final Color success;
  final Color warning;
  final Color error;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  // ---------------------------------------------------------------------
  // Paper.

  /// The ivory card surface.
  Color get paper => AtchaPalette.ivory100;

  /// The lit top edge of paper; also the primary button fill.
  Color get paperHighlight => AtchaPalette.ivory50;

  /// Paper in shade: stacked sheets, borders on paper, pressed paper.
  Color get paperShade => AtchaPalette.ivory200;
  Color get onPaper => AtchaPalette.onPaper;
  Color get onPaperSecondary => AtchaPalette.onPaperSecondary;

  /// Meta on paper (4.9:1 on ivory100).
  Color get onPaperTertiary => AtchaPalette.onPaperTertiary;

  /// Hairline on paper.
  Color get paperBorder => AtchaPalette.onPaper.withValues(alpha: 0.08);

  // ---------------------------------------------------------------------
  // Glass.

  /// Translucent wine for the nav bar, sheets and sticky headers (drawn
  /// over a blur).
  Color get glass => AtchaPalette.wine950.withValues(alpha: 0.62);

  /// Denser glass for sheets and dialogs that carry long text.
  Color get glassStrong => AtchaPalette.wine900.withValues(alpha: 0.86);

  /// Hairline edge of glass.
  Color get glassBorder => AtchaPalette.ivory50.withValues(alpha: 0.10);

  /// The sheen on the top of a glass surface.
  Color get glassHighlight => AtchaPalette.ivory50.withValues(alpha: 0.06);

  // ---------------------------------------------------------------------
  // Glow and accents.

  /// The deep rose behind a stage.
  Color get glow => AtchaPalette.wine500;
  Color get glowRose => AtchaPalette.rose300;
  Color get glowChampagne => AtchaPalette.champagne;

  Color get rose => AtchaPalette.rose300;
  Color get roseLight => AtchaPalette.rose200;
  Color get roseDeep => AtchaPalette.roseDeep;
  Color get blush => AtchaPalette.blush100;
  Color get champagne => AtchaPalette.champagne;
  Color get sage => AtchaPalette.sage;
  Color get terracotta => AtchaPalette.terracotta;

  /// The wine ramp, for the rare composition that needs a specific step.
  Color get wine950 => AtchaPalette.wine950;
  Color get wine900 => AtchaPalette.wine900;
  Color get wine850 => AtchaPalette.wine850;
  Color get wine800 => AtchaPalette.wine800;
  Color get wine700 => AtchaPalette.wine700;
  Color get wine600 => AtchaPalette.wine600;
  Color get wine500 => AtchaPalette.wine500;

  /// You: filled ivory. Your partner: a rose ring.
  Color get you => AtchaPalette.ivory50;
  Color get partner => AtchaPalette.rose300;

  /// The partner's ring on paper.
  Color get partnerOnPaper => AtchaPalette.roseDeep;

  /// The world of a game family.
  AtchaFamilyWorld family(AtchaFamily family) => switch (family) {
    AtchaFamily.predict => const AtchaFamilyWorld(
      ink: AtchaPalette.mauve,
      deep: AtchaPalette.mauveDeep,
    ),
    AtchaFamily.whoMore => const AtchaFamilyWorld(
      ink: AtchaPalette.rose300,
      deep: AtchaPalette.roseWorldDeep,
    ),
    AtchaFamily.wouldYouRather => const AtchaFamilyWorld(
      ink: AtchaPalette.champagne,
      deep: AtchaPalette.champagneDeep,
    ),
    AtchaFamily.thisOrThat => const AtchaFamilyWorld(
      ink: AtchaPalette.apricot,
      deep: AtchaPalette.apricotDeep,
    ),
    AtchaFamily.whatWouldYouDo => const AtchaFamilyWorld(
      ink: AtchaPalette.lavender,
      deep: AtchaPalette.lavenderDeep,
    ),
    AtchaFamily.redGreen => const AtchaFamilyWorld(
      ink: AtchaPalette.sageLight,
      deep: AtchaPalette.sageDeep,
    ),
    AtchaFamily.guess => const AtchaFamilyWorld(
      ink: AtchaPalette.mist,
      deep: AtchaPalette.mistDeep,
    ),
    AtchaFamily.guides => const AtchaFamilyWorld(
      ink: AtchaPalette.ivory200,
      deep: AtchaPalette.ivoryDeep,
    ),
  };

  // ---------------------------------------------------------------------
  // Depth.

  /// Paper resting on the wine table: a wide, warm, low shadow plus a tight
  /// contact shadow.
  List<BoxShadow> get paperShadow => const [
    BoxShadow(
      color: Color(0x73100306),
      offset: Offset(0, 22),
      blurRadius: 48,
      spreadRadius: -12,
    ),
    BoxShadow(
      color: Color(0x40100306),
      offset: Offset(0, 3),
      blurRadius: 8,
    ),
  ];

  /// Floating layers (toasts, popovers, the wide-screen nav pill).
  List<BoxShadow> get floatingShadow => const [
    BoxShadow(
      color: Color(0x66100306),
      offset: Offset(0, 16),
      blurRadius: 40,
      spreadRadius: -8,
    ),
  ];

  /// Hairline border for floating layers.
  Border? get floatingBorder => Border.all(color: glassBorder);

  /// A soft colored halo behind an accent element (the primary button, a
  /// selected tile).
  List<BoxShadow> glowShadow(Color color, {double strength = 1}) => [
    BoxShadow(
      color: color.withValues(alpha: 0.28 * strength),
      blurRadius: 28,
      spreadRadius: -6,
      offset: const Offset(0, 10),
    ),
  ];

  /// The accent on paper: deep rose, so it reads on ivory (4.7:1).
  Color get accentOnInverse => AtchaPalette.roseDeep;

  /// Written-but-hidden placeholder bars on wine.
  Color get placeholder => textPrimary.withValues(alpha: 0.14);

  /// [placeholder] on paper.
  Color get placeholderOnInverse => textOnInverse.withValues(alpha: 0.12);

  /// Pressed tint for content on wine.
  Color get pressOverlay => textPrimary.withValues(alpha: 0.08);

  /// Pressed tint for content on paper.
  Color get pressOverlayOnInverse => textOnInverse.withValues(alpha: 0.07);

  /// One fixed palette: nothing overrides single tokens.
  @override
  AtchaColors copyWith() => this;

  @override
  AtchaColors lerp(AtchaColors? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return AtchaColors(
      brightness: t < 0.5 ? brightness : other.brightness,
      backgroundPrimary: l(backgroundPrimary, other.backgroundPrimary),
      backgroundSecondary: l(backgroundSecondary, other.backgroundSecondary),
      surfacePrimary: l(surfacePrimary, other.surfacePrimary),
      surfaceSecondary: l(surfaceSecondary, other.surfaceSecondary),
      surfaceElevated: l(surfaceElevated, other.surfaceElevated),
      surfaceInverse: l(surfaceInverse, other.surfaceInverse),
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      textTertiary: l(textTertiary, other.textTertiary),
      textOnInverse: l(textOnInverse, other.textOnInverse),
      textOnInverseSecondary: l(
        textOnInverseSecondary,
        other.textOnInverseSecondary,
      ),
      borderSubtle: l(borderSubtle, other.borderSubtle),
      borderStrong: l(borderStrong, other.borderStrong),
      accentPrimary: l(accentPrimary, other.accentPrimary),
      accentSubtle: l(accentSubtle, other.accentSubtle),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      scrim: l(scrim, other.scrim),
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
  static const double navBarHeight = 64;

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
