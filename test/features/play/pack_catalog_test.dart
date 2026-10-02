import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';

void main() {
  test('PackCatalog.fromJson: themes with games and guide counts', () {
    final c = Round4Fixtures.packCatalog();
    expect(c.isPremium, isFalse);
    final fun = c.pack('eglenceli')!;
    expect(fun.art, 'balloon');
    expect(fun.questionCount, 41);
    expect(fun.guideCount, 0);
    final wyr = fun.game('would_you_rather')!;
    expect(wyr.mode, CompareMode.match);
    expect(wyr.fullRound, isTrue);
    expect(wyr.questionCount, 6);
    final money = c.pack('para')!;
    expect(money.locked, isTrue);
    expect(money.tone, Tone.deep);
    expect(c.open.map((p) => p.id), ['eglenceli']);
    expect(Round4Fixtures.packCatalog(premium: true).open, hasLength(2));
  });

  test('tolerates partial rows', () {
    final p = ThemePack.fromJson(const {'id': 'x'});
    expect(p.games, isEmpty);
    expect(p.art, isNull);
    expect(PackCatalog.fromJson(const {}).packs, isEmpty);
    expect(PackCatalog.empty.pack('x'), isNull);
  });
}
