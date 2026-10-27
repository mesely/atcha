import 'package:atcha/features/monthly_review/domain/review_accent.dart';
import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/tr_month.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every accent is a part of its own prompt, and every question has one '
      'accent', () {
    for (final item in reviewItems.values) {
      final accent = reviewAccents[item.key];
      if (accent != null) {
        expect(item.prompt, contains(accent), reason: item.key);
      }
      final marked = markedPrompt(item);
      expect('<i>'.allMatches(marked), hasLength(1), reason: item.key);
      expect('</i>'.allMatches(marked), hasLength(1), reason: item.key);
      expect(
        marked.replaceAll('<i>', '').replaceAll('</i>', ''),
        item.prompt,
        reason: '${item.key}: the words are the data, untouched',
      );
    }
    for (final key in reviewAccents.keys) {
      expect(reviewItems, contains(key), reason: 'a key this build knows');
    }
  });

  test('the fallback stresses the last word', () {
    expect(
      markAccent('Bu ayı tek kelimeyle anlat.'),
      'Bu ayı tek kelimeyle <i>anlat.</i>',
    );
    expect(
      markAccent('Bir iki üç', 'yok'),
      'Bir iki <i>üç</i>',
      reason: 'an accent that is not there falls back',
    );
    expect(markAccent('Bir iki üç', 'iki'), 'Bir <i>iki</i> üç');
  });

  test('the short prompts are marked too, wherever the accent falls', () {
    for (final item in reviewItems.values) {
      final marked = markedShortPrompt(item);
      expect('<i>'.allMatches(marked), hasLength(1), reason: item.key);
      expect(
        marked.replaceAll('<i>', '').replaceAll('</i>', ''),
        item.shortPrompt,
        reason: item.key,
      );
    }
  });

  test('a month is named in the accusative without code adding a suffix', () {
    expect(TrMonth.of1(10).acc, 'Ekim’i');
    expect(TrMonth.of1(7).acc, 'Temmuz’u');
    expect(TrMonth.of1(9).acc, 'Eylül’ü');
    for (final m in TrMonth.all) {
      expect(m.acc, startsWith(m.name));
    }
  });
}
