import 'package:flutter/material.dart';

/// Color tokens. The only place raw color values live.
///
/// Field names follow `docs/design-system.md` (`background.primary` →
/// [backgroundPrimary]).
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

  static const AtchaColors light = AtchaColors(
    brightness: Brightness.light,
    backgroundPrimary: Color(0xFFFAFAF8),
    backgroundSecondary: Color(0xFFF2F1EE),
    surfacePrimary: Color(0xFFFFFFFF),
    surfaceSecondary: Color(0xFFF4F3F0),
    surfaceElevated: Color(0xFFFFFFFF),
    surfaceInverse: Color(0xFF121212),
    textPrimary: Color(0xFF121212),
    textSecondary: Color(0xFF4D4D4A),
    textTertiary: Color(0xFF6E6E6A),
    textOnInverse: Color(0xFFFAFAF8),
    textOnInverseSecondary: Color(0xFFA9A9A4),
    borderSubtle: Color(0xFFE7E6E2),
    borderStrong: Color(0xFF121212),
    accentPrimary: Color(0xFF7A1F2E),
    accentSubtle: Color(0xFFF4E9EA),
    success: Color(0xFF2E6A4E),
    warning: Color(0xFF8A6416),
    error: Color(0xFFB3261E),
    // Warm near-black at a lower opacity: the page dims like paper in
    // shade instead of turning flat grey.
    scrim: Color(0x521A1612),
  );

  static const AtchaColors dark = AtchaColors(
    brightness: Brightness.dark,
    backgroundPrimary: Color(0xFF0B0B0A),
    backgroundSecondary: Color(0xFF141413),
    surfacePrimary: Color(0xFF161615),
    surfaceSecondary: Color(0xFF1D1D1C),
    surfaceElevated: Color(0xFF222221),
    surfaceInverse: Color(0xFFF2F1EE),
    textPrimary: Color(0xFFF2F1EE),
    textSecondary: Color(0xFFB4B3AE),
    textTertiary: Color(0xFF8D8C87),
    textOnInverse: Color(0xFF121212),
    textOnInverseSecondary: Color(0xFF4D4D4A),
    borderSubtle: Color(0xFF2A2A28),
    borderStrong: Color(0xFFF2F1EE),
    // Wine, not rose: hue 357°. 4.98:1 on background.primary, 4.58:1 on
    // surface.primary, 4.27:1 on surface.secondary (see the design doc).
    accentPrimary: Color(0xFFCC5D62),
    accentSubtle: Color(0xFF2B1517),
    success: Color(0xFF6FB592),
    warning: Color(0xFFD2A54D),
    error: Color(0xFFF2867E),
    scrim: Color(0x99000000),
  );

  static AtchaColors of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  final Brightness brightness;
  final Color backgroundPrimary;
  final Color backgroundSecondary;
  final Color surfacePrimary;
  final Color surfaceSecondary;
  final Color surfaceElevated;
  final Color surfaceInverse;
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;
  final Color textOnInverse;
  final Color textOnInverseSecondary;
  final Color borderSubtle;
  final Color borderStrong;
  final Color accentPrimary;
  final Color accentSubtle;
  final Color success;
  final Color warning;
  final Color error;
  final Color scrim;

  bool get isDark => brightness == Brightness.dark;

  /// Shadow for floating layers (sheets, dialogs, toasts). Dark mode relies
  /// on a hairline border instead.
  List<BoxShadow> get floatingShadow => isDark
      ? const <BoxShadow>[]
      : const [
          BoxShadow(
            color: Color(0x14000000),
            offset: Offset(0, 12),
            blurRadius: 32,
          ),
        ];

  /// Border for floating layers: none in light (shadow carries it), hairline
  /// in dark.
  Border? get floatingBorder => isDark ? Border.all(color: borderSubtle) : null;

  /// The accent on the inverse surface: the other brightness's accent, so
  /// the oxblood rule stays visible on the black hero card (#CC5D62 on
  /// #121212, 4.7:1) and stays wine, not coral, on the light one in dark
  /// mode (#7A1F2E on #F2F1EE, 9.0:1).
  Color get accentOnInverse =>
      isDark ? light.accentPrimary : dark.accentPrimary;

  /// Written-but-hidden placeholder bars (`LockedAnswer`): ink at a low
  /// alpha, so they read on any surface (card, page) without becoming a
  /// grey block. ≈ #E3E3E2 on white, #353533 on the dark card.
  Color get placeholder => textPrimary.withValues(alpha: isDark ? 0.14 : 0.12);

  /// [placeholder] for the inverse surface.
  Color get placeholderOnInverse =>
      textOnInverse.withValues(alpha: isDark ? 0.16 : 0.2);

  /// Pressed tint for content on regular surfaces.
  Color get pressOverlay => textPrimary.withValues(alpha: 0.06);

  /// Pressed tint for content on the inverse surface.
  Color get pressOverlayOnInverse => textOnInverse.withValues(alpha: 0.12);

  /// Palettes are fixed per brightness; nothing overrides single tokens.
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
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double x2l = 32;
  static const double x3l = 48;
  static const double x4l = 64;

  /// Horizontal screen gutter.
  static const double gutter = xl;

  /// Maximum width of a text block (readable measure).
  static const double readable = 560;

  /// Minimum interactive size.
  static const double minTarget = 48;

  /// Height of a primary button.
  static const double buttonHeight = 56;

  /// Height of the bottom navigation bar, excluding the safe area.
  static const double navBarHeight = 64;

  /// Hairline width.
  static const double hairline = 1;
}

abstract final class AtchaRadius {
  static const double sm = 10;
  static const double md = 16;
  static const double lg = 28;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius lgTop = BorderRadius.vertical(
    top: Radius.circular(lg),
  );
}

/// Motion tokens. Read them through [AtchaMotion.of] so reduced motion is
/// honoured everywhere: crossfades only, ≤ 120 ms, no translation, no scale.
@immutable
class AtchaMotion {
  const AtchaMotion._({required this.reduced});

  static const AtchaMotion standard = AtchaMotion._(reduced: false);
  static const AtchaMotion reducedMotion = AtchaMotion._(reduced: true);

  /// Motion for the current context. Reduced when the platform asks for it
  /// (`MediaQuery.disableAnimations`).
  static AtchaMotion of(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false
      ? reducedMotion
      : standard;

  static const Duration _reducedDuration = Duration(milliseconds: 120);

  /// Emphasized curve `Cubic(0.2, 0, 0, 1)`.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Emphasized decelerate, used by the reveal.
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  final bool reduced;

  Duration get fast =>
      reduced ? Duration.zero : const Duration(milliseconds: 140);
  Duration get base =>
      reduced ? _reducedDuration : const Duration(milliseconds: 240);
  Duration get slow =>
      reduced ? _reducedDuration : const Duration(milliseconds: 420);

  /// Total duration of the signature reveal.
  Duration get reveal =>
      reduced ? _reducedDuration : const Duration(milliseconds: 900);

  /// Delay between your quote and your partner's quote in the reveal.
  Duration get revealStagger =>
      reduced ? Duration.zero : const Duration(milliseconds: 180);

  Curve get fastCurve => reduced ? Curves.linear : Curves.easeOut;
  Curve get curve => reduced ? Curves.linear : emphasized;

  /// Scale applied to a pressed control.
  double get pressScale => reduced ? 1 : 0.98;

  /// Vertical distance content travels when it fades up.
  double get fadeUpDistance => reduced ? 0 : 8;
}
