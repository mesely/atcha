/// Small Turkish numbers as words, for the lines that count ("Beş sorunun
/// dördünde aynı yerdeydiniz"). Past ten they are figures: the grammar of a
/// long number would not be worth getting wrong.
abstract final class TrNumbers {
  static const _words = [
    'sıfır',
    'bir',
    'iki',
    'üç',
    'dört',
    'beş',
    'altı',
    'yedi',
    'sekiz',
    'dokuz',
    'on',
  ];

  /// "Beş" for 5 (the word, capitalised when it opens a sentence).
  static String word(int n, {bool capital = false}) {
    if (n < 0 || n >= _words.length) return '$n';
    final w = _words[n];
    return capital ? '${w[0].toUpperCase()}${w.substring(1)}' : w;
  }

  /// "dördünde" for 4: "in the fourth of them", as a share of a whole
  /// ("beş sorunun dördünde"). Past ten: "12 tanesinde".
  static String shareIn(int n) {
    const forms = [
      'hiçbirinde',
      'birinde',
      'ikisinde',
      'üçünde',
      'dördünde',
      'beşinde',
      'altısında',
      'yedisinde',
      'sekizinde',
      'dokuzunda',
      'onunda',
    ];
    if (n < 0 || n >= forms.length) return '$n tanesinde';
    return forms[n];
  }
}
