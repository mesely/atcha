@Tags(['golden'])
library;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/quiz/quiz_data.dart';
import 'package:atcha/features/quiz/quiz_entry.dart';
import 'package:atcha/features/quiz/quiz_screen.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:atcha/features/together/data/presence.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'quiz_fakes.dart';

/// Haftanın Quizi: the lobby, a live match with both faces, the champion.
/// Goldens: `goldens/quiz_<name><look>.png`.
void main() {
  final tall = AtchaDevice.standard.withHeight(1400);

  Future<void> pumpQuiz(
    WidgetTester tester,
    QuizRun run, {
    required AtchaThemeVariant variant,
    PartnerHere presence = PartnerHere.away,
    AtchaDevice? device,
    Widget child = const QuizScreen(),
  }) async {
    await pumpScreen(
      tester,
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...await PlayKit().overrides(),
          quizRepositoryProvider.overrideWithValue(FakeQuiz(run)),
          quizSignalProvider.overrideWithValue(FakeQuizSignal()),
          partnerPresenceProvider.overrideWith((ref) => Stream.value(presence)),
          // A couple with profile photos (here Hilo & Selo), as most have.
          myAvatarImageProvider.overrideWith(
            (ref) => const AssetImage('assets/atcha/cast/avatar_selo.webp'),
          ),
          partnerAvatarImageProvider.overrideWith(
            (ref) => const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
          ),
        ],
        child: child,
      ),
      device: device ?? AtchaDevice.standard,
      variant: variant,
      forGolden: true,
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'quiz-$name');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/quiz_$name.png'),
    ).whenComplete(() => debugDisableShadows = true);
  }

  for (final (variant, look) in [
    (AtchaThemeVariant.red, ''),
    (AtchaThemeVariant.yellow, '_sun'),
  ]) {
    testWidgets('Keşfet: the card at the top, then after play$look', (
      tester,
    ) async {
      const page = Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [QuizEntry.top(), QuizEntry.after()],
            ),
          ),
        ),
      );
      await pumpQuiz(tester, quizRun(), variant: variant, child: page);
      await shot(tester, 'entry_top$look');
      await pumpQuiz(
        tester,
        quizRun(started: true, finished: true),
        variant: variant,
        child: page,
      );
      await shot(tester, 'entry_after$look');
    });

    testWidgets('the lobby: you are ready, the invitation went$look', (
      tester,
    ) async {
      await pumpQuiz(
        tester,
        quizRun(readyMe: true, invitedByMe: true),
        variant: variant,
      );
      await shot(tester, 'lobby$look');
    });

    testWidgets('a match: both faces, apart$look', (tester) async {
      await pumpQuiz(
        tester,
        quizRun(
          started: true,
          readyMe: true,
          readyPartner: true,
          myPick: 'o1',
          partnerPick: 'o2',
        ),
        variant: variant,
        presence: const PartnerHere(inApp: true, surface: quizSurface),
      );
      await shot(tester, 'match$look');
    });

    testWidgets('the champion and the capsule$look', (tester) async {
      await pumpQuiz(
        tester,
        quizRun(started: true, finished: true),
        variant: variant,
        device: tall,
      );
      await shot(tester, 'champion$look');
    });
  }
}
