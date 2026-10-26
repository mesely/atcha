import 'package:flutter/widgets.dart';

/// The type scale. **Inter for everything**, Inter Display (the large
/// optical size) for titles of 20 and up, and one deliberately limited
/// serif style family ([moment]) for a handful of emotional hero moments.
///
/// Sizes follow mature consumer apps (iOS/Material body 15–17): caption 11,
/// meta 12, secondary 13–14, body 15, buttons 15, card titles 16, section
/// headings 18, page titles 22, a rare emotional hero 26–28. Hierarchy comes
/// from weight, spacing, grouping and contrast as much as from size.
///
/// Weights: 400 body, 500 emphasis and labels, 600 titles and buttons. 700
/// is almost never used. Tracking is slightly negative on large sizes,
/// default on body.
///
/// Styles carry no color: components apply [AtchaColors] at the point of
/// use (`style.copyWith(color: colors.textPrimary)`).
@immutable
class AtchaType {
  const AtchaType._();

  static const AtchaType standard = AtchaType._();

  /// Inter at the text optical size (400/500/600/700, italic 400).
  static const String sansFamily = 'Inter';

  /// Cyrillic (Ukrainian) in Inter: the bundled Latin fonts stay as they
  /// are and only the glyphs they lack come from these.
  static const List<String> sansFallback = ['InterCyrillic'];
  static const List<String> displayFallback = ['InterCyrillicDisplay'];

  /// Inter Display: the large optical size (500/600), for 20 pt and up.
  static const String displayFamily = 'InterDisplay';

  /// Fraunces Light (soft, optical size 72): the moment serif.
  static const String momentFamily = 'Fraunces';

  /// Fraunces Light at optical size 144: the moment numeral.
  static const String momentDisplayFamily = 'FrauncesDisplay';

  /// Kept for older call sites: the serif is now [momentFamily].
  static const String serifFamily = momentFamily;

  /// Display styles stop growing past this scale factor so a 2.0× user
  /// setting doesn't turn a title into three words per line.
  static const double displayMaxScale = 1.6;

  /// [heroNumeral] is already the largest thing on any screen: it follows
  /// the user's text size only a little, and never shrinks below its design
  /// size (a smaller setting must not demote the screen's focal point).
  static const double heroNumeralMaxScale = 1.2;

  static const List<FontFeature> _textFeatures = [
    FontFeature.enable('kern'),
    FontFeature.enable('calt'),
    FontFeature.enable('locl'),
  ];

  static const List<FontFeature> _overlineFeatures = [
    FontFeature.enable('kern'),
    FontFeature.enable('locl'),
    // Case-sensitive forms: punctuation and dashes centred on capitals.
    FontFeature.enable('case'),
  ];

  static const List<FontFeature> _tabular = [
    FontFeature.enable('kern'),
    FontFeature.enable('locl'),
    FontFeature.tabularFigures(),
  ];

  static const List<FontFeature> _code = [
    FontFeature.enable('kern'),
    FontFeature.tabularFigures(),
    // Slashed zero: a code never mixes up 0 and O.
    FontFeature.enable('zero'),
  ];

  static const List<FontFeature> _momentFeatures = [
    FontFeature.enable('kern'),
    FontFeature.enable('liga'),
    FontFeature.enable('locl'),
  ];

  static TextStyle _inter(
    double size,
    double line,
    FontWeight weight, {
    double tracking = 0,
    bool display = false,
    List<FontFeature> features = _textFeatures,
  }) => TextStyle(
    fontFamily: display ? displayFamily : sansFamily,
    fontFamilyFallback: display ? displayFallback : sansFallback,
    fontSize: size,
    height: line / size,
    letterSpacing: tracking,
    fontWeight: weight,
    fontFeatures: features,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static TextStyle _moment(
    double size,
    double line,
    double tracking, {
    bool numeral = false,
  }) => TextStyle(
    fontFamily: numeral ? momentDisplayFamily : momentFamily,
    // Fraunces has no Cyrillic: Ukrainian headlines in Inter Display.
    fontFamilyFallback: displayFallback,
    fontSize: size,
    height: line / size,
    letterSpacing: tracking,
    fontWeight: FontWeight.w300,
    fontFeatures: _momentFeatures,
    leadingDistribution: TextLeadingDistribution.even,
  );

  // -----------------------------------------------------------------------
  // The scale.

  /// 26/32 Inter Display 600. The one big title on a screen, used rarely:
  /// an onboarding step, a paywall headline.
  TextStyle get display =>
      _inter(26, 32, FontWeight.w600, tracking: -0.5, display: true);

  /// 31/36 Fraunces Regular. The title of a tab root (Keşfet, Konuşmalar,
  /// the two of you): the same serif as Today's greeting, so every tab opens
  /// in one voice.
  TextStyle get pageTitle =>
      _moment(31, 36, -0.5).copyWith(fontWeight: FontWeight.w400);

  /// 22/28 Inter Display 600. Page titles inside a flow.
  TextStyle get title1 =>
      _inter(22, 28, FontWeight.w600, tracking: -0.35, display: true);

  /// 20/26 Inter Display 600. Sheet titles, the question on a paper card.
  TextStyle get title2 =>
      _inter(20, 26, FontWeight.w600, tracking: -0.3, display: true);

  /// 18/24 Inter 600. Section headings.
  TextStyle get title3 => _inter(18, 24, FontWeight.w600, tracking: -0.2);

  /// 16/22 Inter 600. Card titles, list headings, emphasized rows.
  TextStyle get headline => _inter(16, 22, FontWeight.w600, tracking: -0.1);

  /// 15/22 Inter 400. Body text, inputs. ≤ 34 em per line.
  TextStyle get body => _inter(15, 22, FontWeight.w400);

  /// 15/22 Inter 500. Emphasis inside body, selected option labels.
  TextStyle get bodyStrong => _inter(15, 22, FontWeight.w500);

  /// 14/20 Inter 400. Supporting copy one step below body.
  TextStyle get callout => _inter(14, 20, FontWeight.w400, tracking: -0.05);

  /// 13/18 Inter 400. Secondary copy, row subtitles.
  TextStyle get subhead => _inter(13, 18, FontWeight.w400);

  /// 12/16 Inter 400. Footnotes, legal, helper text, metadata.
  TextStyle get footnote => _inter(12, 16, FontWeight.w400);

  /// 11/14 Inter 500. Captions, timestamps, tab labels.
  TextStyle get caption => _inter(11, 14, FontWeight.w500, tracking: 0.1);

  /// 11/14 Inter 500, tracked. Rare uppercase labels; always through
  /// `trUpper` (the `Eyebrow` widget does it).
  TextStyle get overline => _inter(
    11,
    14,
    FontWeight.w500,
    tracking: 0.9,
    features: _overlineFeatures,
  );

  /// 15/20 Inter 600. Button labels.
  TextStyle get button => _inter(15, 20, FontWeight.w600, tracking: -0.05);

  /// 13/18 Inter 600. Compact buttons, pills, segmented controls.
  TextStyle get buttonSmall => _inter(13, 18, FontWeight.w600);

  /// 16/23 Inter 400. A revealed answer or a saved line, set as text the
  /// partner wrote (not a title).
  TextStyle get quote => _inter(16, 23, FontWeight.w400, tracking: -0.1);

  // -----------------------------------------------------------------------
  // Numbers.

  /// 34/38 Inter Display 600, tabular. Stats, scores, milestones.
  TextStyle get numeral => _inter(
    34,
    38,
    FontWeight.w600,
    tracking: -0.8,
    display: true,
    features: _tabular,
  );

  /// 24/28 Inter Display 600, tabular. `StatNumber` in a row of stats.
  TextStyle get number => _inter(
    24,
    28,
    FontWeight.w600,
    tracking: -0.4,
    display: true,
    features: _tabular,
  );

  /// 24/30 Inter Display 600, tabular, slashed zero. Invite and sign-in
  /// codes.
  TextStyle get code => _inter(
    24,
    30,
    FontWeight.w600,
    tracking: 1.5,
    display: true,
    features: _code,
  );

  // -----------------------------------------------------------------------
  // Moments: the expressive serif, for a handful of hero moments only.

  /// 28/34 Fraunces Light. **Only** for the reveal headline, onboarding
  /// hero lines and a results headline. Never for buttons, lists, forms or
  /// navigation.
  TextStyle get moment => _moment(28, 34, -0.4);

  /// 25/31 Fraunces Regular. The day's question, wherever it is set: a line
  /// of something to be read slowly (the one place Atcha sets a sentence in
  /// the serif at body length).
  TextStyle get question =>
      _moment(25, 31, -0.35).copyWith(fontWeight: FontWeight.w400);

  /// 21/27 Fraunces Regular: [question] on a header that shares its width
  /// with a picture.
  TextStyle get questionCompact =>
      _moment(21, 27, -0.25).copyWith(fontWeight: FontWeight.w400);

  /// 22/28 Fraunces Light. A smaller moment line (a connect moment's
  /// subtitle, a pull-quote in the editorial history).
  TextStyle get momentSmall => _moment(22, 28, -0.2);

  /// 22/28 Fraunces Regular. The heading of a shelf or band on a tab root
  /// (Konular, Yolculuklar, Birlikte vaktiniz varsa): the page title's serif,
  /// one step down, so a section reads as part of the page and not as a box.
  TextStyle get sectionTitle =>
      _moment(22, 28, -0.25).copyWith(fontWeight: FontWeight.w400);

  /// 64/66 Fraunces Display Light. The days-together number: the one hero
  /// count on a screen. Pair with [heroNumeralScaler].
  TextStyle get heroNumeral => _moment(64, 66, -1.6, numeral: true);

  // -----------------------------------------------------------------------
  // Legacy names (kept so feature code compiles; prefer the scale above).

  /// Legacy: card titles. Now [headline].
  TextStyle get title => headline;

  /// Legacy: secondary copy. Now [subhead].
  TextStyle get bodySmall => subhead;

  /// Legacy: button label. Now [button] at 14.
  TextStyle get label => _inter(14, 20, FontWeight.w600, tracking: -0.05);

  /// Legacy: the uppercase register label. Now [overline].
  TextStyle get eyebrow => overline;

  /// [style] with tabular figures, for counters and changing numbers.
  TextStyle tabular(TextStyle style) => style.copyWith(fontFeatures: _tabular);

  /// Text scaler for [heroNumeral]: between 1.0× and [heroNumeralMaxScale].
  static TextScaler heroNumeralScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context)
          .clamp(minScaleFactor: 1, maxScaleFactor: heroNumeralMaxScale);

  /// Text scaler for display styles, clamped to [displayMaxScale].
  static TextScaler displayScaler(BuildContext context) =>
      MediaQuery.textScalerOf(context).clamp(maxScaleFactor: displayMaxScale);

  /// [displayScaler], eased back (never below 1.0×) just enough that the
  /// longest word of [text] in [style] fits [maxWidth]: large text grows a
  /// display title, but never so far that a word breaks in the middle.
  static TextScaler wordSafeDisplayScaler(
    BuildContext context, {
    required String text,
    required TextStyle style,
    required double maxWidth,
  }) {
    final scaler = displayScaler(context);
    final factor = scaler.scale(1);
    if (factor <= 1 || !maxWidth.isFinite) return scaler;
    final direction = Directionality.of(context);
    final words = [
      for (final w in text.split(RegExp(r'\s+')))
        if (w.isNotEmpty) w,
    ];
    if (words.isEmpty) return scaler;
    // Measured, not extrapolated: letter spacing doesn't grow with the
    // font size, so a word's width isn't linear in the scale.
    bool fits(double k) {
      for (final word in words) {
        final painter = TextPainter(
          text: TextSpan(text: word, style: style),
          textDirection: direction,
          textScaler: TextScaler.linear(k),
          maxLines: 1,
        )..layout();
        final width = painter.width;
        painter.dispose();
        // A pixel of slack: a word exactly as wide as the line can wrap.
        if (width > maxWidth - 1) return false;
      }
      return true;
    }

    if (fits(factor)) return scaler;
    if (!fits(1)) return const TextScaler.linear(1);
    var lo = 1.0;
    var hi = factor;
    for (var i = 0; i < 8; i++) {
      final mid = (lo + hi) / 2;
      if (fits(mid)) {
        lo = mid;
      } else {
        hi = mid;
      }
    }
    return TextScaler.linear(lo);
  }
}
