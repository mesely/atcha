import 'package:atcha/features/question/presentation/question_accent.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the question word of a prompt becomes the accent', () {
    expect(
      accentQuestion('Bizim bir şarkımız olsa hangisi olurdu?'),
      'Bizim bir şarkımız olsa <i>hangisi</i> olurdu?',
    );
    expect(
      accentQuestion('Bir pazar sabahı için Hangisi?'),
      'Bir pazar sabahı için <i>Hangisi</i>?',
    );
    expect(
      accentQuestion('Seni en çok ne zaman özlüyorum?'),
      'Seni en çok <i>ne zaman</i> özlüyorum?',
    );
    expect(
      accentQuestion('Bu hafta kendini ne kadar dinlenmiş hissediyorsun?'),
      'Bu hafta kendini <i>ne kadar</i> dinlenmiş hissediyorsun?',
    );
  });

  test('a word that only contains one is left alone', () {
    expect(accentQuestion('Kimse bilmez, nedense.'), 'Kimse bilmez, nedense.');
    expect(
      accentQuestion('Tatilde deniz mi, dağ mı?'),
      'Tatilde deniz mi, dağ mı?',
    );
    expect(accentQuestion('Önce <i>şunu</i> yaz'), 'Önce <i>şunu</i> yaz');
  });
}
