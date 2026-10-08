import 'package:atcha/app/router.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_us_repository.dart';
import 'us_test_harness.dart';

void main() {
  for (final entry in [
    ('Sizden notlar', Routes.insights),
    ('Ayarlar', Routes.settings),
  ]) {
    testWidgets('Biz opens ${entry.$1}', (tester) async {
      final router = GoRouter(
        initialLocation: Routes.us,
        routes: [
          GoRoute(path: Routes.us, builder: (_, _) => const UsScreen()),
          for (final path in [
            Routes.timeline,
            Routes.insights,
            Routes.settings,
          ])
            GoRoute(path: path, builder: (_, _) => const Text('Destination')),
        ],
      );
      addTearDown(router.dispose);
      await pumpUs(
        tester,
        overrides: usOverrides(
          session: UsFixtures.richSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
        ),
        child: Router.withConfig(config: router),
      );
      final target = find.text(entry.$1);
      await tester.ensureVisible(target);
      await tester.pump();
      await tester.tap(target);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, entry.$2);
    });
  }

  testWidgets('Biz has no separate Anılarınız link; Anılar is its own tab', (
    tester,
  ) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
    );
    expect(
      find.text('Fotoğraflarınız ve anılarınız, zaman tünelinde.'),
      findsNothing,
    );
  });
}
