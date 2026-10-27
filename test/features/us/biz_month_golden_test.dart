@Tags(['golden'])
library;

import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_us_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../monthly_review/fake_review_repository.dart';
import '../monthly_review/review_harness.dart';
import 'us_test_harness.dart';

/// Biz with the monthly postcards: `goldens/us_month_<state>_<device>.png`.
void main() {
  MonthlyCard card(int month, SealLevel seal, String scene, List<String> w) =>
      MonthlyCard(
        id: 'c$month',
        month: DateTime.utc(2026, month),
        scene: scene,
        seal: seal,
        topic: 'lod_01',
        words: [
          for (final (i, t) in w.indexed) CardWord(mine: i == 0, text: t),
        ],
      );

  FakeMonthlyReviewRepository withCards() =>
      FakeMonthlyReviewRepository(windowOpen: false)
        ..cardList = [
          card(10, SealLevel.full, 'lying', ['Yoğun', 'Tatlı']),
          card(9, SealLevel.full, 'picnic', ['Yavaş', 'Sakin']),
          card(8, SealLevel.half, 'walk', ['Deniz', 'Neşe']),
        ];

  Future<void> golden(
    WidgetTester tester,
    String name,
    AtchaDevice device,
  ) async {
    await settleImages(tester, finishArtFade: true);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/us_month_${name}_${device.name}.png'),
    ).whenComplete(() => debugDisableShadows = true);
  }

  for (final (name, device, scale, brightness) in [
    ('cards', AtchaDevice.standard, 1.0, Brightness.light),
    ('cards_dark', AtchaDevice.standard, 1.0, Brightness.dark),
    ('cards_small', AtchaDevice.small, 1.0, Brightness.light),
    ('cards_text2x', AtchaDevice.standard, 2.0, Brightness.light),
  ]) {
    testWidgets('sealed postcards $name', (tester) async {
      await pumpUs(
        tester,
        overrides: usOverrides(
          session: UsFixtures.richSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
          now: DateTime.utc(2026, 10, 24, 9),
          reviews: withCards(),
        ),
        device: device.withHeight(device.size.height * 1.7),
        textScale: scale,
        brightness: brightness,
        forGolden: true,
      );
      await tester.pump(const Duration(milliseconds: 400));
      await golden(tester, name, device.withHeight(device.size.height * 1.7));
    });
  }

  testWidgets('inside the window', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
        now: windowNow,
        reviews: FakeMonthlyReviewRepository(),
      ),
      forGolden: true,
    );
    await tester.pump(const Duration(milliseconds: 400));
    await golden(tester, 'window', AtchaDevice.standard);
  });
}
