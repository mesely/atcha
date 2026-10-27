@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'fake_review_repository.dart';
import 'mementos_test.dart' show card, journey, pumpMementos;
import 'review_harness.dart';

/// Screen renders of "Bu Ay Biz" for the visual critic. Output:
/// `test/features/monthly_review/goldens/review_<state>_<device>.png`.
void main() {
  Future<void> golden(
    WidgetTester tester,
    String name,
    AtchaDevice device,
  ) async {
    // Art that arrived after the first frames must be decoded before capture.
    await settleImages(tester, finishArtFade: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/review_${name}_${device.name}.png'),
    ).whenComplete(() => debugDisableShadows = true);
  }

  final tall = AtchaDevice.standard.withHeight(3100, name: 'tall');
  final cardTall = AtchaDevice.standard.withHeight(2200, name: 'tall');

  /// Both of you have answered; the answers are open.
  FakeMonthlyReviewRepository opened() {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true;
    for (final a in [
      heart('rsp_02', 4),
      heart('tme_01', 5),
      heart('sup_01', 2, starred: true),
      words('apr_03', 'Zor bir haftada bile sabah çayımı hazırlaması.'),
      words('opn_02', 'Pazar günü plansız Bursa’ya gitmemiz.'),
      words('sup_04', 'Sınavlar ve evdeki her şeyi hatırlamak.'),
      heart('lod_01', 1, starred: true),
      words('opn_01', 'Yoğun'),
    ]) {
      repo.mine[a.key] = a;
    }
    repo
      ..meSubmitted = true
      ..partnerAnswer(heart('rsp_02', 4))
      ..partnerAnswer(heart('tme_01', 4))
      ..partnerAnswer(heart('sup_01', 5))
      ..partnerAnswer(
        words('apr_03', 'Bir şey çok yorucu olsa da hâlâ şaka yapabilmesi.'),
      )
      ..partnerAnswer(
        words('opn_02', 'Cumartesi akşamı mutfakta makarna yaparken.'),
      )
      ..partnerAnswer(words('sup_04', 'İş yoğunluğu.', shared: false))
      ..partnerAnswer(heart('lod_01', 5))
      ..partnerAnswer(words('opn_01', 'Tatlı'))
      ..partnerSubmit();
    return repo;
  }

  for (final (name, brightness, device, scale) in [
    ('light', Brightness.light, AtchaDevice.standard, 1.0),
    ('dark', Brightness.dark, AtchaDevice.standard, 1.0),
    ('small', Brightness.light, AtchaDevice.small, 1.0),
    ('text2x', Brightness.light, AtchaDevice.standard, 2.0),
  ]) {
    testWidgets('intro $name', (tester) async {
      await pumpReview(
        tester,
        repo: FakeMonthlyReviewRepository(),
        brightness: brightness,
        device: device,
        textScale: scale,
        forGolden: true,
      );
      await golden(tester, 'intro_$name', device);
    });

    testWidgets('heart step $name', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true;
      await pumpReview(
        tester,
        repo: repo,
        brightness: brightness,
        device: device,
        textScale: scale,
        forGolden: true,
      );
      await tester.tap(find.byKey(const ValueKey('monthly-heart-4')));
      await settle(tester, 4);
      await golden(tester, 'heart_$name', device);
    });
  }

  testWidgets('word step', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true;
    for (final k in testPlan.take(7)) {
      repo.mine[k] = ReviewAnswer.skip(k);
    }
    await pumpReview(tester, repo: repo, forGolden: true);
    await tester.enterText(
      find.byKey(const ValueKey('monthly-input')),
      'Yoğun',
    );
    await settle(tester, 4);
    await golden(tester, 'word', AtchaDevice.standard);
  });

  testWidgets('text step', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true;
    for (final k in testPlan.take(3)) {
      repo.mine[k] = ReviewAnswer.skip(k);
    }
    await pumpReview(tester, repo: repo, forGolden: true);
    await tester.enterText(
      find.byKey(const ValueKey('monthly-input')),
      'Zor bir haftada bile sabah çayımı hazırlaması.',
    );
    await settle(tester, 4);
    await golden(tester, 'text', AtchaDevice.standard);
  });

  testWidgets('waiting', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true
      ..meSubmitted = true;
    for (final k in testPlan) {
      repo.mine[k] = ReviewAnswer.skip(k);
    }
    repo.partnerAnswer(heart('rsp_02', 3));
    repo.partnerAnswer(heart('tme_01', 3));
    repo.partnerAnswer(heart('sup_01', 3));
    await pumpReview(tester, repo: repo, forGolden: true);
    await golden(tester, 'waiting', AtchaDevice.standard);
  });

  testWidgets('reveal', (tester) async {
    await pumpReview(tester, repo: opened(), device: tall, forGolden: true);
    await golden(tester, 'reveal', tall);
  });

  testWidgets('reveal dark', (tester) async {
    await pumpReview(
      tester,
      repo: opened(),
      device: tall,
      brightness: Brightness.dark,
      forGolden: true,
    );
    await golden(tester, 'reveal_dark', tall);
  });

  testWidgets('topic', (tester) async {
    final repo = opened();
    await pumpReview(tester, repo: repo, forGolden: true);
    await tester.tap(find.byKey(const ValueKey('monthly-reveal-next')));
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('monthly-topic-lod_01')));
    await settle(tester, 4);
    await golden(tester, 'topic', AtchaDevice.standard);
  });

  testWidgets('pause', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..topicMine = true;
    await pumpReview(tester, repo: repo, forGolden: true);
    await settle(tester, 8);
    await golden(tester, 'pause', AtchaDevice.standard);
  });

  testWidgets('pause small', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..topicMine = true;
    await pumpReview(
      tester,
      repo: repo,
      device: AtchaDevice.small,
      forGolden: true,
    );
    await settle(tester, 8);
    await golden(tester, 'pause', AtchaDevice.small);
  });

  testWidgets('card half sealed', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..meDone = true;
    repo.mine['opn_12'] = words(
      'opn_12',
      'Eğer pazar akşamı olursa hafta planını 10 dakikada birlikte yapalım.',
    );
    await pumpReview(tester, repo: repo, device: cardTall, forGolden: true);
    await settle(tester, 8);
    await golden(tester, 'card_half', cardTall);
  });

  testWidgets('card sealed', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..meDone = true
      ..partnerDone = true;
    repo.mine['opn_12'] = words(
      'opn_12',
      'Eğer pazar akşamı olursa hafta planını 10 dakikada birlikte yapalım.',
    );
    repo.partnerAnswer(words('opn_13', 'Alışveriş listesini ben tutayım.'));
    await pumpReview(tester, repo: repo, device: cardTall, forGolden: true);
    await settle(tester, 8);
    await golden(tester, 'card_full', cardTall);
  });

  testWidgets('card sealed dark', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..meDone = true
      ..partnerDone = true;
    repo.mine['opn_12'] = words(
      'opn_12',
      'Eğer pazar akşamı olursa hafta planını 10 dakikada birlikte yapalım.',
    );
    repo.partnerAnswer(words('opn_13', 'Alışveriş listesini ben tutayım.'));
    await pumpReview(
      tester,
      repo: repo,
      device: cardTall,
      brightness: Brightness.dark,
      forGolden: true,
    );
    await settle(tester, 8);
    await golden(tester, 'card_full_dark', cardTall);
  });

  // ── The Keşfet entry and Today's line ──────────────────────────────────
  for (final (name, brightness, device, scale) in [
    ('light', Brightness.light, AtchaDevice.standard, 1.0),
    ('dark', Brightness.dark, AtchaDevice.standard, 1.0),
    ('small', Brightness.light, AtchaDevice.small, 1.0),
    ('text2x', Brightness.light, AtchaDevice.small, 2.0),
  ]) {
    testWidgets('entry invite $name', (tester) async {
      await pumpEntry(
        tester,
        repo: FakeMonthlyReviewRepository(),
        brightness: brightness,
        device: device,
        textScale: scale,
        forGolden: true,
      );
      await golden(tester, 'entry_$name', device);
    });
  }

  testWidgets('entry: waiting, then the quiet row', (tester) async {
    final waiting = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true
      ..meSubmitted = true;
    await pumpEntry(tester, repo: waiting, forGolden: true);
    await golden(tester, 'entry_waiting', AtchaDevice.standard);
    await pumpEntry(
      tester,
      repo: FakeMonthlyReviewRepository(),
      now: DateTime.utc(2026, 11, 1, 9),
      forGolden: true,
    );
    await golden(tester, 'entry_quiet', AtchaDevice.standard);
  });

  // ── Hatıralarımız ──────────────────────────────────────────────────────
  testWidgets('mementos', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..cardList = [
        card(
          10,
          words: const [
            CardWord(mine: true, text: 'Yoğun'),
            CardWord(mine: false, text: 'Tatlı'),
          ],
        ),
        card(9, seal: SealLevel.half, scene: 'picnic'),
        card(
          8,
          scene: 'walk',
          words: const [
            CardWord(mine: true, text: 'Deniz'),
            CardWord(mine: false, text: 'Neşe'),
          ],
        ),
      ];
    await pumpMementos(
      tester,
      repo: repo,
      forGolden: true,
      journeys: [
        journey(
          id: 'a',
          title: 'Birbirinizi dinlemek',
          completedAt: DateTime.utc(2026, 10, 12, 18),
        ),
      ],
    );
    await golden(
      tester,
      'mementos',
      AtchaDevice.standard.withHeight(2400, name: 'tall'),
    );
  });

  // ── The second theme (the golden-hour yellow) ──────────────────────────
  const sun = AtchaThemeVariant.yellow;

  testWidgets('yellow: intro', (tester) async {
    await pumpReview(
      tester,
      repo: FakeMonthlyReviewRepository(),
      variant: sun,
      forGolden: true,
    );
    await golden(tester, 'yellow_intro', AtchaDevice.standard);
  });

  testWidgets('yellow: a heart', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true;
    await pumpReview(tester, repo: repo, variant: sun, forGolden: true);
    await tester.tap(find.byKey(const ValueKey('monthly-heart-4')));
    await settle(tester, 4);
    await golden(tester, 'yellow_heart', AtchaDevice.standard);
  });

  testWidgets('yellow: reveal', (tester) async {
    await pumpReview(
      tester,
      repo: opened(),
      device: tall,
      variant: sun,
      forGolden: true,
    );
    await golden(tester, 'yellow_reveal', tall);
  });

  testWidgets('yellow: pause', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..topicMine = true;
    await pumpReview(tester, repo: repo, variant: sun, forGolden: true);
    await settle(tester, 8);
    await golden(tester, 'yellow_pause', AtchaDevice.standard);
  });

  testWidgets('yellow: the sealed card', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..meDone = true
      ..partnerDone = true;
    repo.mine['opn_12'] = words(
      'opn_12',
      'Eğer pazar akşamı olursa hafta planını birlikte yapalım.',
    );
    await pumpReview(
      tester,
      repo: repo,
      device: cardTall,
      variant: sun,
      forGolden: true,
    );
    await settle(tester, 8);
    await golden(tester, 'yellow_card', cardTall);
  });

  testWidgets('yellow: the entry', (tester) async {
    await pumpEntry(
      tester,
      repo: FakeMonthlyReviewRepository(),
      variant: sun,
      forGolden: true,
    );
    await golden(tester, 'yellow_entry', AtchaDevice.standard);
  });

  testWidgets('yellow: mementos', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..cardList = [
        card(
          10,
          words: const [
            CardWord(mine: true, text: 'Yoğun'),
            CardWord(mine: false, text: 'Tatlı'),
          ],
        ),
        card(9, seal: SealLevel.half, scene: 'picnic'),
      ];
    await pumpMementos(tester, repo: repo, variant: sun, forGolden: true);
    await golden(
      tester,
      'yellow_mementos',
      AtchaDevice.standard.withHeight(2400, name: 'tall'),
    );
  });
}
