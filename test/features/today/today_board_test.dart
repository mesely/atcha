@Tags(['golden'])
library;

import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'today_frame.dart';

/// The Atölye board's Bugün frames (`bugun-invite`, `bugun-waiting`,
/// `bugun-partner`, `bugun-done`, `sun-bugun`), with the board's own names
/// and words, rendered for `tool/v111/compare_board.py`.
void main() {
  const s = Fixtures.status;
  const prompt = 'Bizim bir şarkımız olsa hangisi olurdu?';
  final saturday = DateTime(2026, 10, 24, 20, 41);

  final session = SessionSnapshot(
    userId: TestSessions.me,
    displayName: 'Defne',
    onboarded: true,
    allowFlirty: false,
    couple: TestSessions.connected().couple,
    partner: const Person(id: TestSessions.partnerId, displayName: 'Kerem'),
  );

  Map<String, Object?> round(String slot, {int mine = 0, int partner = 0}) => {
    'slot': slot,
    'activity_id': 'activity-$slot',
    'game_type_id': slot == 'quiz' ? 'predict' : 'this_or_that',
    'category': slot,
    'title': {'tr': slot == 'quiz' ? 'Mini quiz' : 'Bu mu, o mu?'},
    'subtitle': {'tr': ''},
    'pack': {
      'id': 'romantik',
      'title': {'tr': 'Romantik'},
    },
    'total': 5,
    'my_answered': mine,
    'partner_answered': partner,
    'revealed': mine == 5 && partner == 5 ? 5 : 0,
    'message_count': 0,
  };

  TodayPayload day({
    Map<String, Object?>? status,
    List<Map<String, Object?>> answers = const [],
    Map<String, Object?>? rounds,
  }) {
    final raw = Fixtures.todayPayload(
      item: Fixtures.itemJson(prompt: prompt, status: status ?? s()),
      answers: answers,
    ).toJson();
    final today = (raw['today']! as Map).cast<String, Object?>();
    final couple = (today['couple']! as Map).cast<String, Object?>();
    return TodayPayload.fromJson({
      ...raw,
      'today': {
        ...today,
        'couple': {...couple, 'day': '2026-10-24'},
        'rounds': ?rounds,
      },
    });
  }

  RitualEnv env(TodayPayload payload) => RitualEnv(
    session: session,
    today: FakeTodayRepository(payload: payload),
  );

  Future<void> frame(
    WidgetTester tester,
    RitualEnv e,
    String name, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    await e.init();
    await pumpScreen(
      tester,
      e.scope(
        ProviderScope(
          overrides: [clockProvider.overrideWithValue(() => saturday)],
          child: const TabFrame(child: TodayScreen()),
        ),
      ),
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    await tester.pump(const Duration(seconds: 1));
    await settleImages(tester);
    await boardShot(tester, name);
    expect(tester.takeException(), isNull);
    debugDisableShadows = true;
  }

  final twoRows = {'quiz': round('quiz'), 'game': round('game')};
  final answered = [Fixtures.myTextAnswerJson()];

  testWidgets('board: bugun-invite', (tester) async {
    await frame(tester, env(day(rounds: twoRows)), 'bugun-invite');
  });

  testWidgets('board: sun-bugun', (tester) async {
    await frame(
      tester,
      env(day(rounds: twoRows)),
      'sun-bugun',
      variant: AtchaThemeVariant.yellow,
    );
  });

  testWidgets('board: bugun-waiting', (tester) async {
    await frame(
      tester,
      env(day(status: s(my: true), answers: answered)),
      'bugun-waiting',
    );
  });

  testWidgets('board: bugun-partner', (tester) async {
    await frame(tester, env(day(status: s(partner: true))), 'bugun-partner');
  });

  testWidgets('board: bugun-done', (tester) async {
    await frame(
      tester,
      env(
        day(
          status: s(
            my: true,
            partner: true,
            revealed: true,
            myOpened: true,
            partnerOpened: true,
          ),
          answers: [
            Fixtures.myTextAnswerJson(),
            Fixtures.partnerTextAnswerJson(),
          ],
          rounds: {
            'quiz': round('quiz', mine: 5, partner: 5),
            'game': round('game', mine: 5, partner: 5),
          },
        ),
      ),
      'bugun-done',
    );
  });
}
