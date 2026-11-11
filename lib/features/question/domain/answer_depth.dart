/// How much you have written, as stars: a short sentence is one star, a few
/// sentences two, a real paragraph three. It is only a meter under the text
/// (nothing is scored, stored or shown to your partner); a one-word answer
/// stays a perfectly good answer.
abstract final class AnswerDepth {
  /// Characters (trimmed) at which the first, second and third star light.
  // Neşter IV: twice as quick as before (30, 90, 180): the first star comes
  // with a short sentence, the third with a few, so the bar feels like success.
  static const List<int> thresholds = [15, 45, 90];

  /// The stars earned by [text]: 0 to 3.
  static int stars(String text) {
    final n = length(text);
    var s = 0;
    for (final t in thresholds) {
      if (n >= t) s++;
    }
    return s;
  }

  /// How full the bar is, 0 to 1. Each star owns a third of the bar and the
  /// fill runs smoothly through it, so every letter moves the bar.
  static double fill(String text) {
    final n = length(text);
    if (n <= 0) return 0;
    var from = 0;
    for (var i = 0; i < thresholds.length; i++) {
      final to = thresholds[i];
      if (n < to) return (i + (n - from) / (to - from)) / thresholds.length;
      from = to;
    }
    return 1;
  }

  /// The length that counts: letters and punctuation, not the spaces around.
  static int length(String text) => text.trim().runes.length;
}
