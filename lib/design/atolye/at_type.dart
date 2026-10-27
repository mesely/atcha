import 'package:flutter/painting.dart';

import '../../core/text/tr_case.dart';

/// The board's type scale (`atolye.css`): Fraunces Light for the words that
/// are felt (with an italic accent word), Inter for reading.
abstract final class AtType {
  static const _serif = 'Fraunces';
  static const _sans = 'Inter';

  static TextStyle _serifStyle(double size, double line, {double ls = 0}) =>
      TextStyle(
        fontFamily: _serif,
        fontWeight: FontWeight.w300,
        fontSize: size,
        height: line / size,
        letterSpacing: ls,
      );

  static TextStyle _sansStyle(
    double size,
    double line,
    FontWeight weight, {
    double ls = 0,
  }) => TextStyle(
    fontFamily: _sans,
    fontWeight: weight,
    fontSize: size,
    height: line / size,
    letterSpacing: ls,
  );

  /// 49 / 52, the page's one big number or word.
  static final TextStyle display = _serifStyle(49, 52, ls: -0.49);

  /// 39 / 44, a tab's title.
  static final TextStyle h1 = _serifStyle(39, 44, ls: -0.2);

  /// 31 / 36, a page's headline.
  static final TextStyle h2 = _serifStyle(31, 36);

  /// 25 / 31, a card's question or a section.
  static final TextStyle h3 = _serifStyle(25, 31);

  /// 20 / 28, a line of reading in the serif.
  static final TextStyle lead = _serifStyle(20, 28);

  /// 76 / 72, the days-together numeral.
  static final TextStyle numXl = _serifStyle(76, 72, ls: -1.5);

  /// 16 / 24 Inter.
  static final TextStyle body = _sansStyle(16, 24, FontWeight.w400);

  /// 14 / 20 Inter.
  static final TextStyle small = _sansStyle(14, 20, FontWeight.w400);

  /// 12 / 16 Inter Medium.
  static final TextStyle cap = _sansStyle(12, 16, FontWeight.w500);

  /// 11 / 16 Inter SemiBold, upper case, 0.14 em apart. Pass the text through
  /// [atEyebrow] so Turkish capitals (İ, I) are right.
  static final TextStyle eyebrow = _sansStyle(
    11,
    16,
    FontWeight.w600,
    ls: 1.54,
  );

  /// A section header's title (`sec-h .t`): 24 / 28 serif.
  static final TextStyle section = _serifStyle(24, 28);

  /// 16 / 20 Inter SemiBold: a row's title.
  static final TextStyle rowTitle = _sansStyle(15, 20, FontWeight.w600);

  /// 14 Inter Medium: a link or a small button.
  static final TextStyle link = _sansStyle(14, 20, FontWeight.w500);

  /// A button's label: 16 Inter SemiBold, 0.16 apart.
  static final TextStyle button = _sansStyle(16, 20, FontWeight.w600, ls: 0.16);
}

/// An eyebrow's text, upper-cased the Turkish way.
String atEyebrow(String text) => trUpper(text);

/// Text with its accent words in the serif italic. The accent is marked in
/// the (Turkish) string itself: `İyi akşamlar, <i>{name}</i>`. Anything else
/// between angle brackets is shown as written.
TextSpan atRich(String marked, TextStyle base, {TextStyle? accent}) {
  final italic = accent ?? base.copyWith(fontStyle: FontStyle.italic);
  final spans = <InlineSpan>[];
  var i = 0;
  while (i < marked.length) {
    final open = marked.indexOf('<i>', i);
    if (open < 0) {
      spans.add(TextSpan(text: marked.substring(i)));
      break;
    }
    final close = marked.indexOf('</i>', open + 3);
    if (close < 0) {
      spans.add(TextSpan(text: marked.substring(i)));
      break;
    }
    if (open > i) spans.add(TextSpan(text: marked.substring(i, open)));
    spans.add(TextSpan(text: marked.substring(open + 3, close), style: italic));
    i = close + 4;
  }
  return TextSpan(style: base, children: spans);
}

/// The same text without its markers: for semantics labels and tests.
String atPlain(String marked) =>
    marked.replaceAll('<i>', '').replaceAll('</i>', '');
