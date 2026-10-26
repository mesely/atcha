import 'package:atcha/features/memories/presentation/memory_suggestions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('one line per eight hours: still while you use the app, new later', () {
    final start = DateTime.utc(2026, 11, 3);
    for (final lang in ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk']) {
      final first = memorySuggestion(lang, start);
      expect(
        memorySuggestion(
          lang,
          start.add(const Duration(hours: 7, minutes: 59)),
        ),
        first,
        reason: '$lang changed inside its block',
      );
      expect(
        memorySuggestion(lang, start.add(const Duration(hours: 8))),
        isNot(first),
        reason: '$lang did not move on after eight hours',
      );
    }
  });

  test('Turkish has enough lines that a week does not repeat', () {
    final seen = <String>{};
    final start = DateTime.utc(2026, 11, 3);
    for (var block = 0; block < 21; block++) {
      seen.add(memorySuggestion('tr', start.add(Duration(hours: 8 * block))));
    }
    expect(seen, hasLength(21), reason: 'a week is 21 blocks');
  });
}
