import 'package:atcha/app/router.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_us_repository.dart';
import 'us_test_harness.dart';

void main() {
  // Since 1.1 Biz draws its own top row: "Biz" and the round settings
  // button, which opens Ayarlar.
  testWidgets('Biz: the round settings button opens Ayarlar', (tester) async {
    final router = GoRouter(
      initialLocation: Routes.us,
      routes: [
        GoRoute(path: Routes.us, builder: (_, _) => const UsScreen()),
        GoRoute(
          path: Routes.settings,
          builder: (_, _) => const Text('Destination'),
        ),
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
    await tester.tap(find.byKey(const ValueKey('top-actions-settings')));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.settings);
  });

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
