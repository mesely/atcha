import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';

void main() {
  testWidgets(
    'support and safety: what Atcha is not and how to report; no helplines, '
    'no KADES, no quick exit (1.1)',
    (tester) async {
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
      // The way to report something stays (stores and law require it).
      expect(find.textContaining('Bildir'), findsWidgets);
      // The removed surfaces are gone.
      for (final word in ['112', 'ALO 183', 'KADES', 'Hızlı çık']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      // Nothing about opening this screen is recorded.
      expect(env.analytics.events, isEmpty);
    },
  );
}
