@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

/// Screen renders of Oyna for the visual critic. Output:
/// `test/features/play/goldens/<name>_<device>.png`.
void main() {
  Future<void> golden(String name, AtchaDevice device) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/${name}_${device.name}.png'),
  ).whenComplete(() => debugDisableShadows = true);

  PlayKit withRounds() => PlayKit.showcase(
    play: FakePlayRepository(
      summaries: [
        SessionSummary(
          id: 'act-1',
          gameTypeId: 'predict',
          total: 5,
          myAnswered: 2,
          partnerAnswered: 5,
          createdAt: DateTime(2026, 10, 1, 20),
        ),
        SessionSummary(
          id: 'act-2',
          gameTypeId: 'who_more',
          total: 5,
          myAnswered: 5,
          partnerAnswered: 1,
          createdAt: DateTime(2026, 10, 1, 19),
        ),
      ],
    ),
  );

  for (final device in [AtchaDevice.small, AtchaDevice.standard]) {
    testWidgets('play tab ${device.name}', (tester) async {
      await pumpPlay(
        tester,
        withRounds(),
        const PlayScreen(),
        // The page's own length: no empty canvas under its last picture.
        device: device.withHeight(device == AtchaDevice.small ? 1600 : 1690),
        forGolden: true,
      );
      expect(tester.takeException(), isNull);
      await golden('play_tab', device);
    });
  }

  testWidgets('play tab dark', (tester) async {
    await pumpPlay(
      tester,
      withRounds(),
      const PlayScreen(),
      brightness: Brightness.dark,
      device: AtchaDevice.standard.withHeight(1690),
      forGolden: true,
    );
    await golden('play_tab_dark', AtchaDevice.standard);
  });

  testWidgets('play tab, the light theme', (tester) async {
    await pumpPlay(
      tester,
      withRounds(),
      const PlayScreen(),
      variant: AtchaThemeVariant.yellow,
      device: AtchaDevice.standard.withHeight(1690),
      forGolden: true,
    );
    await golden('play_tab_sun', AtchaDevice.standard);
  });

  testWidgets('play tab text 2x', (tester) async {
    await pumpPlay(
      tester,
      withRounds(),
      const PlayScreen(),
      textScale: 2,
      device: AtchaDevice.standard.withHeight(5200),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('play_tab_text2x', AtchaDevice.standard);
  });

  testWidgets('play tab solo', (tester) async {
    await pumpPlay(
      tester,
      PlayKit(session: TestSessions.solo()),
      const PlayScreen(),
      forGolden: true,
    );
    await golden('play_tab_solo', AtchaDevice.standard);
  });

  testWidgets('game screen', (tester) async {
    await pumpPlay(
      tester,
      PlayKit(),
      const GameScreen(gameTypeId: 'predict'),
      device: AtchaDevice.standard.withHeight(1100),
      forGolden: true,
    );
    // The family and topic objects are images: let them decode.
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    expect(tester.takeException(), isNull);
    await golden('game_predict', AtchaDevice.standard);
  });

  testWidgets('round: answering', (tester) async {
    final kit = PlayKit(
      play: FakePlayRepository(
        sessions: {'act-1': PlayFixtures.round(myAnswered: 1)},
      ),
    );
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await golden('round_answer', AtchaDevice.standard);
  });

  testWidgets('round: selected answer', (tester) async {
    final kit = PlayKit(
      play: FakePlayRepository(
        sessions: {'act-1': PlayFixtures.round(myAnswered: 1)},
      ),
    );
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    await tester.tap(find.text('Evde film'));
    await tester.pump();
    // Choices commit after the short selection feedback, without a second
    // prediction screen. Capture the selected state before that commit.
    expect(find.text('Evde film'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await golden('round_guess', AtchaDevice.standard);
  });

  testWidgets('round: who', (tester) async {
    final kit = PlayKit(
      play: FakePlayRepository(
        sessions: {
          'act-1': PlayFixtures.round(gameTypeId: 'who_more', mode: 'who'),
        },
      ),
    );
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    await precacheCastFaces(tester);
    await settleImages(tester, finishArtFade: true);
    await golden('round_who', AtchaDevice.standard);
  });

  testWidgets('round: waiting', (tester) async {
    // Your last answer is sealed, and still on its way (no connection): the
    // round waits on the sealed letter, with your partner two cards in.
    final kit = PlayKit(
      play: FakePlayRepository(
        sessions: {
          'act-1': PlayFixtures.round(myAnswered: 4, partnerAnswered: 2),
        },
      ),
    )..online = false;
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    await tester.tap(find.text('Evde film'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Gönder'));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('Bağlantı gelince gönderilir'), findsOneWidget);
    await settleImages(tester, finishArtFade: true);
    await golden('round_waiting', AtchaDevice.standard);
  });

  testWidgets('round: results', (tester) async {
    final (session, answers) = PlayFixtures.revealedRound();
    final kit = PlayKit(
      play: FakePlayRepository(sessions: {'act-1': session}, answers: answers),
    );
    kit.discussion.details['act-1'] = roundResultDetail(session, answers);
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(tester.takeException(), isNull);
    await settleImages(tester, finishArtFade: true);
    await golden('round_results', AtchaDevice.standard);
  });

  testWidgets('round: results dark', (tester) async {
    final (session, answers) = PlayFixtures.revealedRound();
    final kit = PlayKit(
      play: FakePlayRepository(sessions: {'act-1': session}, answers: answers),
    );
    kit.discussion.details['act-1'] = roundResultDetail(session, answers);
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      brightness: Brightness.dark,
      forGolden: true,
    );
    await settleImages(tester, finishArtFade: true);
    await golden('round_results_dark', AtchaDevice.standard);
  });

  testWidgets('date ideas', (tester) async {
    await pumpPlay(
      tester,
      PlayKit(ideas: FakeDateIdeasRepository(saved: {'di_sinema'})),
      const DateIdeasScreen(),
      device: AtchaDevice.standard.withHeight(1500),
      forGolden: true,
    );
    expect(tester.takeException(), isNull);
    await settleImages(tester, finishArtFade: true);
    await golden('date_ideas', AtchaDevice.standard);
  });
}
