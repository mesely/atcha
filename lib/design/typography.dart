import 'package:flutter/widgets.dart';

/// Type scale. Serif for the ritual (questions, titles, numerals, revealed
/// answers); sans for everything functional.
///
/// Styles carry no color: components apply [AtchaColors] at the point of use.
@immutable
class AtchaType {
  const AtchaType._();

  static const AtchaType standard = AtchaType._();

  static const String serifFamily = 'InstrumentSerif';
  static const String sansFamily = 'InstrumentSans';

  /// Display styles stop growing past this scale factor so a 2.0× user
  /// setting doesn't turn a question into four words per line.
  static const double displayMaxScale = 1.6;

  /// [heroNumeral] is already the largest thing on any screen: it follows
  /// the user's text size only a little, and never shrinks below its design
  /// size (a smaller setting must not demote the screen's focal point).
  static const double heroNumeralMaxScale = 1.2;

  static const List<FontFeature> _serifFeatures = [
    FontFeature.enable('kern'),
    FontFeature.enable('liga'),
    FontFeature.enable('locl'),
  ];

  static const List<FontFeature> _sansFeatures = [
    FontFeature.enable('kern'),
    FontFeature.enable('locl'),
  ];

  static const List<FontFeature> _tabular = [
    FontFeature.enable('kern'),
    FontFeature.tabularFigures(),
  ];

  static TextStyle _serif(double size, double height, double tracking) =>
      TextStyle(
        fontFamily: serifFamily,
        fontSize: size,
        height: height / size,
        letterSpacing: tracking,
        fontWeight: FontWeight.w400,
        fontFeatures: _serifFeatures,
        leadingDistribution: TextLeadingDistribution.even,
      );

  static TextStyle _sans(
    double size,
    double height,
    FontWeight weight,
    double tracking,
  ) => TextStyle(
    fontFamily: sansFamily,
    fontSize: size,
    height: height / size,
    letterSpacing: tracking,
    fontWeight: weight,
    fontFeatures: _sansFeatures,
    leadingDistribution: TextLeadingDistribution.even,
  );

  /// 40/44 serif. Hero question, reveal headline.
  TextStyle get display => _serif(40, 44, -0.6);

  /// 56/56 serif. Day counts, scores.
  TextStyle get numeral => _serif(56, 56, -1);

  /// 112/112 serif. The one hero count on a screen (Biz: days together).
  /// Exactly twice [numeral], so the milestone numerals further down read as
  /// its echoes, not its rivals. Pair with [heroNumeralScaler].
  TextStyle get heroNumeral => _serif(112, 112, -2);

  /// 30/34 serif. Screen titles.
  TextStyle get headline => _serif(30, 34, -0.3);

  /// 24/30 serif. Revealed answers, memory titles.
  TextStyle get quote => _serif(24, 30, -0.2);

  /// 18/24 sans 600. Card titles, section heads.
  TextStyle get title => _sans(18, 24, FontWeight.w600, -0.1);

  /// 16/24 sans. Body text, inputs.
  TextStyle get body => _sans(16, 24, FontWeight.w400, 0);

  /// 16/24 sans 600.
  TextStyle get bodyStrong => _sans(16, 24, FontWeight.w600, 0);

  /// 14/20 sans. Secondary copy.
  TextStyle get bodySmall => _sans(14, 20, FontWeight.w400, 0);

  /// 15/20 sans 600. Buttons.
  TextStyle get label => _sans(15, 20, FontWeight.w600, 0.1);

  /// 11/14 sans 600, tracked. Always rendered through `trUpper`.
  TextStyle get eyebrow => _sans(11, 14, FontWeight.w600, 1.4);

  /// 12/16 sans 500. Meta.
  TextStyle get caption => _sans(12, 16, FontWeight.w500, 0.2);

  /// [style] with tabular figures, for counters and changing numbers.
  TextStyle tabular(TextStyle style) => style.copyWith(fontFeatures: _tabular);

  /// Text scaler for [heroNumeral]: between 1.0× and [heroNumeralMaxScale].
  static TextScaler heroNumeralScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context)
          .clamp(minScaleFactor: 1, maxScaleFactor: heroNumeralMaxScale);

  /// Text scaler for display styles, clamped to [displayMaxScale].
  static TextScaler displayScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: displayMaxScale);
}
