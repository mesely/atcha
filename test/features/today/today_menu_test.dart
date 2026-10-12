import 'package:atcha/core/text/tr_case.dart';
import 'package:atcha/features/today/domain/daily_round.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/daily_question_invitation.dart';
import 'package:atcha/features/today/presentation/widgets/daily_round_card.dart';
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
  for (final device in [AtchaDevice.standard, AtchaDevice.large]) {
    testWidgets('${device.name}: spare height goes between the sections, '
        'not into one blank block', (tester) async {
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
      final cards = find.byType(DailyRoundCard);
      final quiz = tester.getRect(cards.at(0));
      final game = tester.getRect(cards.at(1));
      final question = tester.getRect(find.byType(DailyQuestionInvitation));
      // Bugün's order: quiz, game, then the question.
      final gapAbove = game.top - quiz.bottom;
      final gapBetween = question.top - game.bottom;
      expect(gapBetween, gapAbove, reason: 'one rhythm between the cards');
      expect(gapBetween, greaterThanOrEqualTo(10));
      expect(gapBetween, lessThanOrEqualTo(26));
      // What the caps leave under the last card (the question) stays modest.
      final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
      final below = screen.height - question.bottom;
      expect(below, lessThan(screen.height * 0.28), reason: 'no dead zone');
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
