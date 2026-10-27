import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_us_repository.dart';
import 'us_test_harness.dart';

void main() {
  testWidgets(
    'Biz keeps the shared day count and upcoming dates, removes distant countdown',
    (tester) async {
      await pumpUs(
        tester,
        overrides: usOverrides(
          session: UsFixtures.richSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
        ),
      );
      expect(find.bySemanticsLabel('1078 gündür birlikte'), findsOneWidget);
      expect(find.text('Yaklaşan'), findsOneWidget);
      expect(find.text('3. yılınıza 3 hafta'), findsNothing);
      // Geçmiş is a tab of its own: Biz carries no link to it.
      expect(find.byKey(const ValueKey('biz-history')), findsNothing);
      expect(find.byKey(const ValueKey('biz-capsule')), findsOneWidget);
      expect(find.byKey(const ValueKey('biz-premium')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('top-actions-settings')),
        findsOneWidget,
      );
      // The cog says what it is, and the bell is on this tab too.
      expect(find.text('Ayarlar'), findsOneWidget);
      expect(find.byKey(const ValueKey('top-actions-bell-us')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets('solo Biz retains the invitation', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.soloSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
    );
    expect(find.text('Partnerini davet et'), findsOneWidget);
    expect(find.text('Yaklaşan'), findsOneWidget);
  });
}
