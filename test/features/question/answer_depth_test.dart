import 'package:atcha/features/question/domain/answer_depth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('answer depth', () {
    test('stars: a sentence, a few, a paragraph', () {
      expect(AnswerDepth.stars(''), 0);
      expect(AnswerDepth.stars('   '), 0);
      expect(AnswerDepth.stars('Evet'), 0);
      expect(AnswerDepth.stars('x' * 29), 0);
      expect(AnswerDepth.stars('x' * 30), 1);
      expect(AnswerDepth.stars('x' * 89), 1);
      expect(AnswerDepth.stars('x' * 90), 2);
      expect(AnswerDepth.stars('x' * 179), 2);
      expect(AnswerDepth.stars('x' * 180), 3);
      expect(AnswerDepth.stars('x' * 900), 3);
    });

    test(
      'the bar rises with every letter and reaches each star at its third',
      () {
        var last = -1.0;
        for (var n = 0; n <= 200; n++) {
          final f = AnswerDepth.fill('x' * n);
          expect(f, greaterThanOrEqualTo(last), reason: 'at $n');
          last = f;
        }
        expect(AnswerDepth.fill(''), 0);
        expect(AnswerDepth.fill('x' * 30), closeTo(1 / 3, 1e-9));
        expect(AnswerDepth.fill('x' * 90), closeTo(2 / 3, 1e-9));
        expect(AnswerDepth.fill('x' * 180), 1);
        expect(AnswerDepth.fill('x' * 500), 1);
      },
    );

    test('spaces around the words do not count, emoji count once', () {
      expect(AnswerDepth.length('  ab  '), 2);
      expect(AnswerDepth.length('💛' * 3), 3);
      expect(AnswerDepth.stars('  ${'x' * 28}  '), 0);
    });
  });
}
