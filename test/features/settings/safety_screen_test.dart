import 'package:atcha/features/settings/presentation/safety_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';

void main() {
  testWidgets(
    'support and safety: lines to call, what Atcha is not, a quick exit',
    (tester) async {
      // A Turkish phone in Turkey (the test device itself reports en-US).
      final region = SafetyScreen.region;
      SafetyScreen.region = () => 'TR';
      addTearDown(() => SafetyScreen.region = region);
      final env = RitualEnv(
        today: FakeTodayRepository(payload: Fixtures.todayPayload()),
      );
      await env.init();
      await pumpRitualApp(tester, env, initialLocation: '/settings/safety');

      expect(find.text('Destek ve güvenlik'), findsOneWidget);
      expect(
        find.textContaining('terapi ya da danışmanlık hizmeti değildir'),
        findsOneWidget,
      );
      expect(find.text('112 Acil Çağrı'), findsOneWidget);
      expect(find.text('ALO 183'), findsOneWidget);
      expect(find.text('KADES'), findsOneWidget);
      expect(find.textContaining('partnerin görmez'), findsOneWidget);
      // Nothing about opening this screen is recorded.
      expect(env.analytics.events, isEmpty);

      await tester.tap(find.text('Hızlı çık'));
      await tester.pumpAndSettle();
      expect(find.text('Destek ve güvenlik'), findsNothing);
      expect(find.text('Cevapla'), findsOneWidget);
    },
  );
}
