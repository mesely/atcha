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
      'game_type_id': slot == 'quiz' ? 'hizli_tur' : 'this_or_that',
      'category': slot,
      'title': {'tr': slot == 'quiz' ? 'Hızlı Tur' : 'Bu mu, o mu?'},
      'subtitle': {'tr': 'Birlikte'},
      'pack': {
        'id': 'anilar',
        'title': {'tr': 'Anılar'},
      },
      'total': slot == 'quiz' ? 4 : 5,
      'my_answered': slot == 'quiz' ? quizMine : 0,
      'partner_answered': slot == 'game' ? gamePartner : 0,
      'revealed': 0,
      'message_count': 0,
    },
};

/// The day's journey step, as `daily_journey_json` sends it (Neşter IV).
Map<String, Object?> journey({
  int mine = 0,
  int partner = 0,
  int revealed = 0,
}) => {
  'activity_id': 'aaaaaaaa-0000-0000-0000-00000000j001',
  'guide_id': 'gb_an_ilk_bulusma',
  'title': {'tr': 'İlk buluşmanın bir ayrıntısı'},
  'parent_title': null,
  'minutes': 3,
  'total': 1,
  'my_answered': mine,
  'partner_answered': partner,
  'revealed': revealed,
};

/// The day's topic, as `get_today_all` sends it (Neşter IV).
Map<String, Object?> topic() => {
  'id': 'anilar',
  'title': {'tr': 'Anılar'},
  'line': {'tr': 'Birlikte biriktirdiklerimiz'},
  'game': 'hizli_tur',
};

Future<RitualEnv> _env({Map<String, Object?>? withRounds}) async {
  final payload = Fixtures.todayPayload().toJson();
  final today = (payload['today'] as Map).cast<String, Object?>();
  today['rounds'] = withRounds ?? rounds();
  today['journey'] = journey();
  today['topic'] = topic();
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
    testWidgets('the path card and the journey step coexist at '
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
      expect(find.byKey(const ValueKey('today-journey')), findsOne);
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

  testWidgets('the journey foot opens its guide session; the day goes on '
      'without it', (tester) async {
    final env = await _env();
    await pumpRitualApp(tester, env);
    await tester.ensureVisible(find.byKey(const ValueKey('today-journey')));
    await tester.tap(find.byKey(const ValueKey('today-journey')));
    await tester.pumpAndSettle();
    expect(
      find.text('guide session aaaaaaaa-0000-0000-0000-00000000j001'),
      findsOneWidget,
    );
    expect(env.server.calls, isEmpty);
  });
}
