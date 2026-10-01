import 'package:atcha/core/text/tr_case.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('trUpper', () {
    test('dotted i becomes İ, dotless ı becomes I', () {
      expect(trUpper('i'), 'İ');
      expect(trUpper('ı'), 'I');
      expect(trUpper('bugün · derin'), 'BUGÜN · DERİN');
      expect(trUpper('hafif'), 'HAFİF');
      expect(trUpper('ılık'), 'ILIK');
    });

    test('other Turkish letters and Latin text', () {
      expect(trUpper('çğöşü'), 'ÇĞÖŞÜ');
      expect(trUpper('flörtöz'), 'FLÖRTÖZ');
      expect(trUpper('Selman & Hilal 2024'), 'SELMAN & HİLAL 2024');
    });

    test('empty and already uppercase', () {
      expect(trUpper(''), '');
      expect(trUpper('İSTANBUL'), 'İSTANBUL');
    });
  });

  group('trLower', () {
    test('I becomes ı, İ becomes i', () {
      expect(trLower('I'), 'ı');
      expect(trLower('İ'), 'i');
      expect(trLower('ISPARTA'), 'ısparta');
      expect(trLower('İSTANBUL'), 'istanbul');
    });

    test('never produces a combining dot', () {
      expect(trLower('İ').length, 1);
      expect(trLower('AYRIL'), 'ayrıl');
    });

    test('round-trips Turkish words', () {
      for (final word in ['ilişki', 'ışık', 'güven', 'Iğdır']) {
        expect(trLower(trUpper(word)), trLower(word));
      }
    });
  });
}
