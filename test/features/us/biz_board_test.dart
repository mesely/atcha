@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_us_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'us_test_harness.dart';

/// The board's Biz frame (names, the day count, the arch stage, "Bu ay",
/// "Yaklaşan"), in the wine look and the daylight look, plus the page below
/// the fold and the solo page.
SessionSnapshot boardSession() => UsFixtures.session(
  status: CoupleStatus.active,
  relationshipStart: DateTime(2025, 11, 20),
  connectedAt: DateTime(2025, 12),
);

void main() {
  installTolerantGoldenComparator();

  Future<void> shot(WidgetTester tester, String name) async {
    await boardShot(tester, name);
    await expectLater(
      find.byType(WidgetsApp).first,
      matchesGoldenFile('goldens/$name.png'),
    ).whenComplete(() => debugDisableShadows = true);
  }

  for (final (variant, name) in [
    (AtchaThemeVariant.red, 'red'),
    (AtchaThemeVariant.yellow, 'yellow'),
  ]) {
    testWidgets('biz board frame, $name', (tester) async {
      await pumpUs(
        tester,
        overrides: usOverrides(
          session: boardSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
        ),
        variant: variant,
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await shot(tester, 'biz-$name');
    });

    testWidgets('biz, the whole page, $name', (tester) async {
      await pumpUs(
        tester,
        overrides: usOverrides(
          session: boardSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
        ),
        device: AtchaDevice.standard.withHeight(1800),
        variant: variant,
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await shot(tester, 'biz-page-$name');
    });
  }

  testWidgets('biz, solo', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.soloSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
      device: AtchaDevice.standard.withHeight(1300),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await shot(tester, 'biz-solo-red');
  });
}
