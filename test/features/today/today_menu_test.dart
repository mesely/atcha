// Bugün 1.0.9: one focus (the thing that matters most now) and the other
// two as quiet rows; the focus's action is on the first screen of every
// phone; the order follows relationship value, not storage order.
import 'package:atcha/features/today/domain/daily_round.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';

Map<String, Object?> rounds({int gamePartner = 0, int quizMine = 0}) => {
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
      'my_answered': slot == 'quiz' ? quizMine : 0,
      'partner_answered': slot == 'game' ? gamePartner : 0,
      'revealed': 0,
      'message_count': 0,
    },
};

Future<RitualEnv> _env({Map<String, Object?>? withRounds}) async {
  final payload = Fixtures.todayPayload().toJson();
  final today = (payload['today'] as Map).cast<String, Object?>();
  today['rounds'] = withRounds ?? rounds();
  final env = RitualEnv(
    today: FakeTodayRepository(
      payload: TodayPayload.fromJson({...payload, 'today': today}),
    ),
  );
  await env.init();
  return env;
}

void main() {
  test('daily quiz and game are assigned independently', () {
    final r = TodayRounds.fromJson(rounds());
    expect(r.quiz!.state, DailyRoundState.yourTurn);
    expect(r.game!.state, DailyRoundState.yourTurn);
    expect(r.quiz!.total, 5);
    expect(r.game!.total, 5);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('focus and two rows coexist at ${scale}x', (tester) async {
      final env = await _env();
      await pumpScreen(
        tester,
        env.scope(const TodayScreen()),
        textScale: scale,
      );
      await tester.pump(const Duration(seconds: 1));
      // Nothing answered yet: the day's question leads.
      expect(find.byKey(const ValueKey('today-focus-question')), findsOne);
      expect(find.byKey(const ValueKey('today-row-quiz')), findsOne);
      expect(find.byKey(const ValueKey('today-row-game')), findsOne);
      expect(tester.takeException(), isNull);
    });
  }

  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    testWidgets('${device.name}: the focus action is on the first screen, '
        'above the tab bar', (tester) async {
      final env = await _env();
      await pumpScreen(
        tester,
        env.scope(const ShellFrame(child: TodayScreen())),
        device: device,
      );
      await tester.pump(const Duration(seconds: 1));
      final cta = tester.getRect(
        find.byKey(const ValueKey('today-focus-cta-question')),
      );
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(cta.bottom, lessThan(screen.height - 64), reason: 'above the bar');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('your partner already answered the game: it becomes the focus', (
    tester,
  ) async {
    final env = await _env(withRounds: rounds(gamePartner: 3));
    await pumpScreen(tester, env.scope(const TodayScreen()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('today-focus-game')), findsOne);
    // The card says where you are, after the topic.
    expect(find.text('Romantik · Hilal cevapladı, sıra sende'), findsOneWidget);
    expect(find.byKey(const ValueKey('today-row-question')), findsOne);
  });

  testWidgets('quiz and game open freely before answering the daily question', (
    tester,
  ) async {
    final env = await _env();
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
