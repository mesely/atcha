import 'package:atcha/features/capsule/capsule_data.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('both people\'s sealed capsules are read, yours marked; never the '
      'words', () {
    final s = CapsuleState.fromJson(const {
      'today': '2026-10-14',
      'mine': {
        'id': 'm1',
        'sealed': true,
        'opens_on': '2027-02-14',
        'has_photo': false,
        'ready': false,
        'days_left': 123,
      },
      'partner': null,
      'sealed': [
        {
          'id': 'p1',
          'mine': false,
          'author_id': 'u2',
          'opens_on': '2026-12-24',
          'ready': false,
          'days_left': 71,
        },
        {
          'id': 'm1',
          'mine': true,
          'author_id': 'u1',
          'opens_on': '2027-02-14',
          'ready': false,
          'days_left': 123,
        },
      ],
      'opened': <Object?>[],
    });
    expect(s.sealed.map((c) => (c.id, c.mine)), [('p1', false), ('m1', true)]);
    expect(s.anyReady, isFalse);
    expect(s.canWrite, isFalse);
  });

  test('the opening day reads as Turkish, the year only when it is not '
      'this one', () {
    final today = DateTime(2026, 10, 14);
    expect(capsuleOpensDay(DateTime(2026, 12, 24), today), '24 Aralık’ta');
    expect(capsuleOpensDay(DateTime(2026, 11, 2), today), '2 Kasım’da');
    expect(capsuleOpensDay(DateTime(2027, 2, 14), today), '14 Şubat 2027’de');
    expect(capsuleOpensDay(DateTime(2028, 9, 2), today), '2 Eylül 2028’de');
    expect(capsuleOpensDay(DateTime(2029, 4, 3), today), '3 Nisan 2029’da');
    expect(capsuleOpensDay(DateTime(2030, 6, 5), today), '5 Haziran 2030’da');
    expect(
      capsuleOpensDay(DateTime(2026, 4, 3), DateTime(2025, 6)),
      '3 Nisan 2026’da',
    );
  });
}
