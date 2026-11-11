import 'package:atcha/features/question/domain/answer_depth.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('answer depth', () {
    test('stars: twice as quick (15, 45, 90 letters)', () {
      expect(AnswerDepth.stars(''), 0);
      expect(AnswerDepth.stars('   '), 0);
      expect(AnswerDepth.stars('Evet'), 0);
      expect(AnswerDepth.stars('x' * 14), 0);
      expect(AnswerDepth.stars('x' * 15), 1);
      expect(AnswerDepth.stars('x' * 44), 1);
      expect(AnswerDepth.stars('x' * 45), 2);
      expect(AnswerDepth.stars('x' * 89), 2);
      expect(AnswerDepth.stars('x' * 90), 3);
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
        expect(AnswerDepth.fill('x' * 15), closeTo(1 / 3, 1e-9));
        expect(AnswerDepth.fill('x' * 45), closeTo(2 / 3, 1e-9));
        expect(AnswerDepth.fill('x' * 90), 1);
        expect(AnswerDepth.fill('x' * 500), 1);
      },
    );

    test('spaces around the words do not count, emoji count once', () {
      expect(AnswerDepth.length('  ab  '), 2);
      expect(AnswerDepth.length('💛' * 3), 3);
      expect(AnswerDepth.stars('  ${'x' * 13}  '), 0);
    });
  });
}
