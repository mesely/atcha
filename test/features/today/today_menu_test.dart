// Bugün 1.2: the day's path is one card whose action is on the first screen
// of every phone; the encore is a quiet row under it.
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
      'total': slot == 'quiz' ? 4 : 5,
      'my_answered': slot == 'quiz' ? quizMine : 0,
      'partner_answered': slot == 'game' ? gamePartner : 0,
      'revealed': 0,
      'message_count': 0,
    },
};

/// Tonight's thing to do together, as `together_json` sends it.
Map<String, Object?> together({bool done = false}) => {
  'id': 'tg_aksam_yuruyusu',
  'title': {'tr': 'Akşam yürüyüşü'},
  'body': {'tr': 'Yemekten sonra kısa bir yürüyüşe çıkmak ister misiniz?'},
  'minutes': 20,
  'setting': 'disarida',
  'photo': true,
  'done': done,
  'done_by_me': done,
  'swaps_left': 2,
};

Future<RitualEnv> _env({Map<String, Object?>? withRounds}) async {
  final payload = Fixtures.todayPayload().toJson();
  final today = (payload['today'] as Map).cast<String, Object?>();
  today['rounds'] = withRounds ?? rounds();
  today['together'] = together();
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
    expect(r.quiz!.total, 4);
    expect(r.game!.total, 5);
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('the path card and tonight\'s together card coexist at '
        '${scale}x', (tester) async {
      final env = await _env();
      await pumpScreen(
        tester,
        env.scope(const TodayScreen()),
        textScale: scale,
      );
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('today-flow')), findsOne);
      expect(find.byKey(const ValueKey('today-flow-step-warmup')), findsOne);
      expect(find.byKey(const ValueKey('today-together')), findsOne);
      // The day's game is not on Today any more (Keşfet has the rounds).
      expect(find.byKey(const ValueKey('today-row-game')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    testWidgets('${device.name}: the day\'s action is on the first screen, '
        'above the tab bar', (tester) async {
      final env = await _env();
      await pumpScreen(
        tester,
        env.scope(const ShellFrame(child: TodayScreen())),
        device: device,
      );
      await tester.pump(const Duration(seconds: 1));
      final cta = tester.getRect(find.byKey(const ValueKey('today-flow-cta')));
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(cta.bottom, lessThan(screen.height - 64), reason: 'above the bar');
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Başla opens the warm-up, which hands over to the question', (
    tester,
  ) async {
    final env = await _env();
    await pumpRitualApp(tester, env);
    await tester.tap(find.byKey(const ValueKey('today-flow-cta')));
    await tester.pumpAndSettle();
    // The warm-up hands over to the day's question when it ends.
    expect(find.text('session activity-quiz then item-1'), findsOneWidget);
    expect(env.server.calls, isEmpty);
  });
}
