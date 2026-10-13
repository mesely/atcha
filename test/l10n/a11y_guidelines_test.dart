import 'package:atcha/features/memories/presentation/memories_screen.dart';
import 'package:atcha/features/settings/presentation/settings_screen.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/activity_fixtures.dart';
import '../fakes/daily_ritual_harness.dart';
import '../fakes/fake_today_repository.dart';
import '../fakes/fake_us_repository.dart';
import '../features/memories/memories_test.dart' as memories;
import '../features/settings/account_test.dart' as account;
import '../features/us/us_test_harness.dart';
import '../helpers/pump.dart';

Future<void> guidelines(WidgetTester tester, String screen) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  handle.dispose();
}

void main() {
  testWidgets('Today', (tester) async {
    final env = RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload(openCount: 2)),
    );
    await env.init();
    await pumpScreen(tester, env.scope(const ShellFrame(child: TodayScreen())));
    await guidelines(tester, 'Today');
  });

  testWidgets('Biz', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
    );
    await guidelines(tester, 'Biz');
  });

  testWidgets('Memories', (tester) async {
    final kit = memories.SpaceKit();
    await pumpScreen(tester, await kit.wrap(const MemoriesScreen()));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    await guidelines(tester, 'Memories');
  });

  testWidgets('Settings', (tester) async {
    final kit = account.AccountKit();
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: await kit.overrides(),
        child: const SettingsScreen(),
      ),
    );
    await guidelines(tester, 'Settings');
  });
}
