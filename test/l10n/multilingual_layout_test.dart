import 'package:atcha/features/memories/presentation/memories_screen.dart';
import 'package:atcha/features/settings/presentation/settings_screen.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:atcha/l10n/locale_registry.dart';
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

/// The most-used screens in every language but Turkish (whose layouts the
/// goldens already pin), on a 360 pt phone at 1× and 2× text: German and
/// Ukrainian run long, French adds spaces before punctuation. Any overflow
/// or layout error fails the test.
void main() {
  final locales = [
    for (final l in atchaLocales)
      if (l.code != 'tr') l,
  ];
  for (final l in locales) {
    for (final scale in [1.0, 2.0]) {
      final tag = '${l.code} ${scale}x';

      testWidgets('$tag Today', (tester) async {
        final env = RitualEnv(
          today: FakeTodayRepository(
            payload: Fixtures.todayPayload(openCount: 2),
          ),
        );
        await env.init();
        await pumpScreen(
          tester,
          env.scope(const ShellFrame(child: TodayScreen())),
          device: AtchaDevice.small,
          textScale: scale,
          locale: l.locale,
        );
        expect(tester.takeException(), isNull);
        // The screen really is in this language (the tab bar says so).
        expect(
          find.text(lookupAppLocalizations(l.locale).navToday),
          findsWidgets,
        );
      });

      testWidgets('$tag Biz', (tester) async {
        await pumpUs(
          tester,
          overrides: usOverrides(
            session: UsFixtures.richSession(),
            repository: FakeUsRepository(),
            prefs: await testPrefs(),
          ),
          device: AtchaDevice.small,
          textScale: scale,
          locale: l.locale,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('$tag Memories', (tester) async {
        final kit = memories.SpaceKit();
        await pumpScreen(
          tester,
          await kit.wrap(const MemoriesScreen()),
          device: AtchaDevice.small,
          textScale: scale,
          locale: l.locale,
        );
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(tester.takeException(), isNull);
      });

      testWidgets('$tag Settings', (tester) async {
        final kit = account.AccountKit();
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: await kit.overrides(),
            child: const SettingsScreen(),
          ),
          device: AtchaDevice.small,
          textScale: scale,
          locale: l.locale,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }
}
