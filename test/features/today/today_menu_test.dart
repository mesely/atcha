import 'package:atcha/core/text/tr_case.dart';
import 'package:atcha/features/today/domain/daily_round.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';

Map<String, Object?> rounds() => {
  'partner_required': false,
  for (final slot in ['quiz', 'game'])
    slot: {
      'slot': slot,
      'activity_id': 'activity-$slot',
      'game_type_id': slot == 'quiz' ? 'predict' : 'this_or_that',
      'category': slot,
      'title': {
        'tr': slot == 'quiz' ? 'Birbirimizi tanıyalım' : 'Bu mu, o mu?',
      },
      'subtitle': {'tr': 'Birlikte'},
      'pack': {
        'id': 'romantik',
        'title': {'tr': 'Romantik'},
      },
      'total': 5,
      'my_answered': 0,
      'partner_answered': 0,
      'revealed': 0,
      'message_count': 0,
    },
};
void main() {
  test('daily quiz and game are assigned independently', () {
    final r = TodayRounds.fromJson(rounds());
    expect(r.quiz!.state, DailyRoundState.yourTurn);
    expect(r.game!.state, DailyRoundState.yourTurn);
    expect(r.quiz!.total, 5);
    expect(r.game!.total, 5);
  });
  for (final scale in [1.0, 2.0]) {
    testWidgets('all three daily choices coexist at ${scale}x', (tester) async {
      final payload = Fixtures.todayPayload().toJson();
      final today = (payload['today'] as Map).cast<String, Object?>();
      today['rounds'] = rounds();
      final env = RitualEnv(
        today: FakeTodayRepository(
          payload: TodayPayload.fromJson({...payload, 'today': today}),
        ),
      );
      await env.init();
      await pumpScreen(
        tester,
        env.scope(const TodayScreen()),
        textScale: scale,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.text('GÜNÜN SORUSU'), findsOneWidget);
      expect(find.text(trUpper("Bugünün Quiz'i")), findsOneWidget);
      expect(find.text(trUpper('Bugünün Oyunu')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    testWidgets('the three cards fit on one ${device.name} phone screen, '
        'above the tab bar, without scrolling', (tester) async {
      final payload = Fixtures.todayPayload().toJson();
      final today = (payload['today'] as Map).cast<String, Object?>();
      today['rounds'] = rounds();
      final env = RitualEnv(
        today: FakeTodayRepository(
          payload: TodayPayload.fromJson({...payload, 'today': today}),
        ),
      );
      await env.init();
      await pumpScreen(
        tester,
        env.scope(const ShellFrame(child: TodayScreen())),
        device: device,
      );
      await tester.pump(const Duration(seconds: 1));
      final scroll = tester.state<ScrollableState>(
        find
            .descendant(
              of: find.byType(TodayScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(scroll.position.maxScrollExtent, 0);
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('quiz and game open freely before answering the daily question', (
    tester,
  ) async {
    final raw = Fixtures.todayPayload().toJson();
    final today = (raw['today'] as Map).cast<String, Object?>();
    today['rounds'] = rounds();
    final env = RitualEnv(
      today: FakeTodayRepository(
        payload: TodayPayload.fromJson({...raw, 'today': today}),
      ),
    );
    await env.init();
    final router = await pumpRitualApp(tester, env);
    await tester.tap(find.text('Birbirimizi tanıyalım'));
    await tester.pumpAndSettle();
    expect(find.text('session activity-quiz'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Bu mu, o mu?'));
    await tester.tap(find.text('Bu mu, o mu?'));
    await tester.pumpAndSettle();
    expect(find.text('session activity-game'), findsOneWidget);
    expect(env.server.calls, isEmpty);
  });
}
