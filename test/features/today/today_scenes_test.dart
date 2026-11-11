import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/overlap_audit.dart';
import '../../helpers/pump.dart';
import 'today_frame.dart';
import 'today_menu_test.dart' show rounds;

/// A finished day: the question revealed and the quiz and the game done.
TodayPayload finishedDay() {
  final r = rounds();
  for (final slot in ['quiz', 'game']) {
    (r[slot]! as Map<String, Object?>)
      ..['my_answered'] = 5
      ..['partner_answered'] = 5
      ..['revealed'] = 5;
  }
  final json = Fixtures.todayPayload(
    item: Fixtures.itemJson(
      status: Fixtures.status(
        my: true,
        partner: true,
        revealed: true,
        myOpened: true,
        partnerOpened: true,
      ),
    ),
    answers: [Fixtures.myTextAnswerJson(), Fixtures.partnerTextAnswerJson()],
  ).toJson();
  final today = (json['today'] as Map).cast<String, Object?>();
  today['rounds'] = r;
  return TodayPayload.fromJson({...json, 'today': today});
}

/// Bugün's scenes are rolled from the whole library, so every scene of it has
/// to sit well over every card, on every phone: it shows above the card, stays
/// inside the screen, leaves the words alone and clear of the sticker. The
/// slim ones also have to stand beside the rows of a finished day.
void main() {
  const s = Fixtures.status;
  final cards = <String, RitualEnv Function()>{
    // The invitation: a sticker stands on the card's corner.
    'invite': () => RitualEnv(
      today: FakeTodayRepository(payload: Fixtures.todayPayload(openCount: 2)),
    ),
    // Your answer is sealed.
    'waiting': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(status: s(my: true)),
          answers: [Fixtures.myTextAnswerJson()],
        ),
      ),
    ),
    // Your partner has answered: your turn.
    'partner': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(status: s(partner: true)),
        ),
      ),
    ),
    // Both have: ready to open.
    'ready': () => RitualEnv(
      today: FakeTodayRepository(
        payload: Fixtures.todayPayload(
          item: Fixtures.itemJson(
            status: s(my: true, partner: true, revealed: true),
          ),
          answers: [
            Fixtures.myTextAnswerJson(),
            Fixtures.partnerTextAnswerJson(),
          ],
        ),
      ),
    ),
  };

  Future<void> pumpCard(
    WidgetTester tester,
    String card,
    AtchaDevice device,
  ) async {
    final env = cards[card]!();
    await env.init();
    await pumpScreen(
      tester,
      env.scope(const TabFrame(child: TodayScreen())),
      device: device,
      forGolden: true,
    );
    await tester.pump(const Duration(milliseconds: 600));
  }

  final everyScene = decorScenes();

  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    for (final card in cards.keys) {
      // The tightest phone only needs the cards with and without the sticker.
      if (device == AtchaDevice.small &&
          card != 'invite' &&
          card != 'waiting') {
        continue;
      }
      // Neşter IV: while you wait the scene steps aside (what to do meanwhile
      // stays above the fold), so there is no scene over the waiting card.
      if (card == 'waiting') continue;
      testWidgets(
        'every scene sits well over the $card card on a ${device.name} phone',
        (tester) async {
          // (forGolden turns the real shadows on; they go back off at the end.)
          for (final scene in everyScene) {
            loveRollOverride = (spot, pool) =>
                spot == LoveSpot.today ? scene : null;
            loveResetRolls();
            await pumpCard(tester, card, device);
            final reason = '${scene.name} / $card / ${device.name}';
            expect(tester.takeException(), isNull, reason: reason);

            final figure = find.byWidgetPredicate(
              (w) =>
                  w is Image &&
                  w.image is AssetImage &&
                  (w.image as AssetImage).assetName == scene.asset,
            );
            // Neşter III: a short phone keeps the action on the first screen;
            // the card stands without the scene over it.
            if (device == AtchaDevice.small) {
              expect(figure, findsNothing, reason: reason);
              final action = find.byKey(const ValueKey('today-flow-cta'));
              final sealed = find.byKey(const ValueKey('today-flow-sealed'));
              final first = action.evaluate().isNotEmpty ? action : sealed;
              expect(
                tester.getBottomLeft(first).dy,
                lessThan(
                  tester.view.physicalSize.height /
                          tester.view.devicePixelRatio -
                      90,
                ),
                reason: '$reason: the action is above the tab bar',
              );
              break;
            }
            expect(figure, findsOneWidget, reason: reason);
            final rect = tester.getRect(figure);
            final screen =
                tester.view.physicalSize / tester.view.devicePixelRatio;
            // Inside the screen, on both sides.
            expect(rect.left, greaterThanOrEqualTo(0), reason: reason);
            expect(rect.right, lessThanOrEqualTo(screen.width), reason: reason);
            // Over the edge: a standing couple half, a resting one on it.
            final cardTop = tester.getTopLeft(find.byType(AtPaper).first).dy;
            if (scene.rests) {
              expect(rect.bottom, closeTo(cardTop + 6, 1), reason: reason);
            } else {
              expect(rect.top, lessThan(cardTop - 60), reason: reason);
            }

            final findings = await tester.runAsync(auditArtOverText);
            expect(findings, isEmpty, reason: '$reason: $findings');
          }
          loveRollOverride = null;
          debugDisableShadows = true;
        },
        timeout: const Timeout(Duration(minutes: 8)),
      );
    }
  }

  testWidgets('every slim scene stands beside the rows of a finished day', (
    tester,
  ) async {
    for (final scene in decorScenes(LoveFit.slim)) {
      loveRollOverride = (spot, pool) =>
          spot == LoveSpot.dayDone ? scene : null;
      loveResetRolls();
      final env = RitualEnv(today: FakeTodayRepository(payload: finishedDay()));
      await env.init();
      await pumpScreen(
        tester,
        env.scope(const TabFrame(child: TodayScreen())),
        forGolden: true,
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(tester.takeException(), isNull, reason: scene.name);
      final findings = await tester.runAsync(auditArtOverText);
      expect(findings, isEmpty, reason: '${scene.name}: $findings');
    }
    loveRollOverride = null;
    debugDisableShadows = true;
  });
}
