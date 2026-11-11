import 'dart:async';

import 'package:atcha/core/time/clock.dart';
import 'package:atcha/features/capsule/capsule_data.dart';
import 'package:atcha/features/capsule/capsule_topics.dart';
import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:atcha/features/quiz/quiz_data.dart';
import 'package:atcha/features/quiz/quiz_entry.dart';
import 'package:atcha/features/quiz/quiz_screen.dart';
import 'package:atcha/features/together/data/presence.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'quiz_fakes.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  FakeQuiz repo, {
  FakeQuizSignal? signal,
  Stream<PartnerHere>? presence,
  DateTime? now,
  CapsuleState? capsule,
}) async {
  final kit = PlayKit();
  final base = await kit.overrides();
  // PlayKit's clock is its last override (Friday 2 October 2026).
  if (now != null) base.removeLast();
  await pumpScreen(
    tester,
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        ...base,
        if (now != null) clockProvider.overrideWithValue(() => now),
        if (capsule != null)
          capsuleStateProvider.overrideWith((ref) async => capsule),
        quizRepositoryProvider.overrideWithValue(repo),
        quizSignalProvider.overrideWithValue(signal ?? FakeQuizSignal()),
        partnerPresenceProvider.overrideWith(
          (ref) => presence ?? Stream.value(PartnerHere.away),
        ),
      ],
      child: Scaffold(body: child),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _reveal(WidgetTester tester, Finder f) async {
  if (f.hitTestable().evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      f,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  group('Haftanın Quizi', () {
    testWidgets('the lobby: two faces, who is here, ready and invite', (
      tester,
    ) async {
      final repo = FakeQuiz(quizRun());
      final signal = FakeQuizSignal();
      await _pump(tester, const QuizScreen(), repo, signal: signal);
      expect(find.byKey(const ValueKey('quiz-lobby')), findsOneWidget);
      expect(find.text('İlişkide olmazsa olmaz'), findsOneWidget);
      expect(find.text('Henüz gelmedi'), findsOneWidget);
      await _reveal(tester, find.byKey(const ValueKey('quiz-ready')));
      await tester.tap(find.byKey(const ValueKey('quiz-ready')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.readies, 1);
      expect(find.byKey(const ValueKey('quiz-waiting')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('your partner arriving is said once', (tester) async {
      final presence = StreamController<PartnerHere>();
      final repo = FakeQuiz(quizRun());
      await _pump(tester, const QuizScreen(), repo, presence: presence.stream);
      presence.add(PartnerHere.away);
      await tester.pump(const Duration(milliseconds: 50));
      presence.add(const PartnerHere(inApp: true, surface: quizSurface));
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.textContaining('geldi'), findsOneWidget);
      expect(find.text('Burada'), findsNWidgets(2));
      await presence.close();
    });

    testWidgets('the match: my face on my pick, the line waits for them', (
      tester,
    ) async {
      final repo = FakeQuiz(
        quizRun(started: true, readyMe: true, readyPartner: true),
      );
      await _pump(tester, const QuizScreen(), repo);
      expect(find.byKey(const ValueKey('quiz-a')), findsOneWidget);
      expect(find.byKey(const ValueKey('quiz-b')), findsOneWidget);
      expect(find.text('Çeyrek final'), findsOneWidget);
      await _reveal(tester, find.byKey(const ValueKey('quiz-a')));
      await tester.tap(find.byKey(const ValueKey('quiz-a')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(repo.picks, ['o1']);
      final line = tester.widget<Text>(find.byKey(const ValueKey('quiz-line')));
      expect(line.data, contains('henüz seçmedi'));
      final a = tester.getSemantics(find.byKey(const ValueKey('quiz-a')));
      expect(a.label, contains('Sen'));
    });

    testWidgets('apart: both faces stay and the two of you talk', (
      tester,
    ) async {
      final repo = FakeQuiz(
        quizRun(started: true, myPick: 'o1', partnerPick: 'o2'),
      );
      await _pump(tester, const QuizScreen(), repo);
      final line = tester.widget<Text>(find.byKey(const ValueKey('quiz-line')));
      expect(line.data, startsWith('Ayrı düştünüz'));
    });

    testWidgets('apart: a coin, when you would rather not argue', (
      tester,
    ) async {
      final repo = FakeQuiz(
        quizRun(started: true, myPick: 'o1', partnerPick: 'o2'),
      );
      final signal = FakeQuizSignal();
      await _pump(tester, const QuizScreen(), repo, signal: signal);
      // a quick word to the other phone
      await _reveal(tester, find.byKey(const ValueKey('quiz-react-1')));
      await tester.tap(find.byKey(const ValueKey('quiz-react-1')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(signal.reacted, [1]);
      signal.incoming.add(0);
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('Ciddi misin'), findsWidgets);
      await _reveal(tester, find.byKey(const ValueKey('quiz-coin')));
      await tester.tap(find.byKey(const ValueKey('quiz-coin')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.coins, 1);
      expect(find.byKey(const ValueKey('quiz-coin')), findsNothing);
    });

    testWidgets('Bugün: the quiz waits on the weekend only, until played', (
      tester,
    ) async {
      final repo = FakeQuiz(quizRun());
      await _pump(tester, const QuizTodayLine(), repo);
      expect(find.byKey(const ValueKey('quiz-today-line')), findsNothing);
      await _pump(
        tester,
        const QuizTodayLine(),
        repo,
        now: DateTime(2026, 10, 3, 20),
      );
      expect(find.byKey(const ValueKey('quiz-today-line')), findsOneWidget);
      repo.run = quizRun(started: true, finished: true);
      await _pump(
        tester,
        const QuizTodayLine(),
        repo,
        now: DateTime(2026, 10, 3, 20),
      );
      expect(find.byKey(const ValueKey('quiz-today-line')), findsNothing);
    });

    testWidgets('the capsule suggestion rests while yours is sealed', (
      tester,
    ) async {
      final repo = FakeQuiz(quizRun(started: true, finished: true));
      await _pump(
        tester,
        const QuizScreen(),
        repo,
        capsule: CapsuleState(
          today: DateTime(2026, 10, 2),
          mine: const CapsuleInfo(
            id: 'm1',
            opensOn: null,
            hasPhoto: false,
            ready: false,
            daysLeft: 200,
          ),
        ),
      );
      expect(find.byKey(const ValueKey('quiz-champion')), findsOneWidget);
      expect(find.byKey(const ValueKey('capsule-nudge')), findsNothing);
    });

    testWidgets('the champion, one more and the capsule', (tester) async {
      final repo = FakeQuiz(quizRun(started: true, finished: true));
      await _pump(tester, const QuizScreen(), repo);
      expect(find.byKey(const ValueKey('quiz-champion')), findsOneWidget);
      expect(find.text('Birbirine güvenmek'), findsOneWidget);
      await _reveal(tester, find.byKey(const ValueKey('capsule-nudge')));
      expect(find.byKey(const ValueKey('capsule-nudge')), findsOneWidget);
      expect(
        find.textContaining('“Birbirine güvenmek” seçtik'),
        findsOneWidget,
      );
      await _reveal(tester, find.byKey(const ValueKey('quiz-another')));
      await tester.tap(find.byKey(const ValueKey('quiz-another')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(repo.lastNew, isTrue);
    });

    testWidgets('Keşfet: at the top until played, then with the weekly game', (
      tester,
    ) async {
      final repo = FakeQuiz(quizRun());
      const both = Column(children: [QuizEntry.top(), QuizEntry.after()]);
      await _pump(tester, both, repo);
      expect(find.byKey(const ValueKey('quiz-entry-top')), findsOneWidget);
      expect(find.byKey(const ValueKey('quiz-entry-after')), findsNothing);
      repo.run = quizRun(started: true, finished: true);
      await _pump(tester, both, repo);
      expect(find.byKey(const ValueKey('quiz-entry-top')), findsNothing);
      expect(find.byKey(const ValueKey('quiz-entry-after')), findsOneWidget);
      expect(find.textContaining('Birbirine güvenmek'), findsOneWidget);
    });
  });

  test('a quiz invitation opens the quiz', () {
    expect(pushRoute(const PushTap(kind: 'quiz_invite')), '/play/quiz');
    expect(
      pushRoute(const PushTap(kind: 'quiz_invite', targetType: 'quiz')),
      '/play/quiz',
    );
  });

  test('capsule topics: one a day, enough to choose from', () {
    expect(capsuleTopicsTr.length, greaterThanOrEqualTo(8));
    final a = capsuleTopicFor(DateTime(2026, 11, 10));
    final b = capsuleTopicFor(DateTime(2026, 11, 11));
    // a stage topic only for that stage
    for (final i in capsuleTopicsFor(const [])) {
      expect(capsuleTopicStage[i], isNull);
    }
    expect(a, isNot(b));
    expect(capsuleTopicFor(DateTime(2026, 11, 10, 22)), a);
  });
}
