/// Turkish-aware casing.
///
/// Dart's [String.toUpperCase] / [String.toLowerCase] are locale-agnostic:
/// they turn `i` into `I` and `I` into `i`, which is wrong in Turkish
/// (`i` ↔ `İ`, `ı` ↔ `I`). Every uppercase label in the UI (eyebrows, month
/// abbreviations) goes through [trUpper].
library;

/// Uppercases [input] using Turkish rules: `i` → `İ`, `ı` → `I`.
String trUpper(String input) {
  if (input.isEmpty) return input;
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    switch (rune) {
      case 0x69: // i
        buffer.writeCharCode(0x130); // İ
      case 0x131: // ı
        buffer.writeCharCode(0x49); // I
      default:
        buffer.write(String.fromCharCode(rune).toUpperCase());
    }
  }
  return buffer.toString();
}

/// Lowercases [input] using Turkish rules: `I` → `ı`, `İ` → `i`.
String trLower(String input) {
  if (input.isEmpty) return input;
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    switch (rune) {
      case 0x49: // I
        buffer.writeCharCode(0x131); // ı
      case 0x130: // İ
        buffer.writeCharCode(0x69); // i
      default:
        buffer.write(String.fromCharCode(rune).toLowerCase());
    }
  }
  return buffer.toString();
}
