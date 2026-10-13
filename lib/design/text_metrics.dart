import 'package:flutter/widgets.dart';

/// Space for words that change with the language, measured instead of
/// guessed: a row of siblings reserves the same number of lines for each,
/// so "Ortak cevap" (one line) and "Shared answers" (two) leave the same
/// geometry, and only a label that truly needs more lines grows them all.
///
/// Every line is set on a forced strut ([strut]), so a line is equally tall
/// in every script (Latin, Cyrillic, Turkish dotted capitals) and the
/// reserved height is exact.
abstract final class ReservedText {
  /// The strut a reserved block is set on.
  static StrutStyle strut(TextStyle style) =>
      StrutStyle.fromTextStyle(style, forceStrutHeight: true);

  /// Height of [lines] lines of [style] on its strut, as [context] scales
  /// text.
  static double linesHeight(
    BuildContext context,
    TextStyle style, {
    required int lines,
  }) => _height(
    context,
    List.filled(lines, 'Hg').join('\n'),
    style,
    double.infinity,
  );

  /// Height that fits every text of [texts] at [width] and never less than
  /// [minLines] lines: the block a row of siblings shares.
  static double sharedHeight(
    BuildContext context,
    Iterable<String> texts,
    TextStyle style, {
    required double width,
    int minLines = 1,
    TextAlign textAlign = TextAlign.start,
  }) {
    // The same row measures the same words on every rebuild: remember it.
    final key = Object.hash(
      Object.hashAll(texts),
      style,
      width,
      MediaQuery.textScalerOf(context).scale(100),
      minLines,
      textAlign,
      Localizations.maybeLocaleOf(context),
    );
    final known = _shared[key];
    if (known != null) return known;
    var height = linesHeight(context, style, lines: minLines);
    for (final t in texts) {
      final h = _height(context, t, style, width, textAlign);
      if (h > height) height = h;
    }
    if (_shared.length > 64) _shared.clear();
    return _shared[key] = height;
  }

  static final Map<int, double> _shared = {};

  static double _height(
    BuildContext context,
    String text,
    TextStyle style,
    double width, [
    TextAlign textAlign = TextAlign.start,
  ]) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textAlign: textAlign,
      textDirection: Directionality.maybeOf(context) ?? TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      strutStyle: strut(style),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }
}
