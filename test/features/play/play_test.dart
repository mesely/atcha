import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/round_result.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/item_outcome.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_session_repository.dart';
import 'play_test_harness.dart';

void main() {
  Future<void> openThemes(WidgetTester tester) async {
    await Scrollable.ensureVisible(
      tester.element(find.text('Tema seç')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Tema seç'));
    await tester.pump();
  }

  group('RoundResult', () {
    test('prediction rounds count per direction, close as half, misses as discoveries', () {
      final (session, _) = PlayFixtures.revealedRound();
      final r = RoundResult.of(session);
      expect(r.isPrediction, isTrue);
      // Mine: hit, miss, hit, close, hit = 3.5; theirs: miss, hit, hit, miss, hit = 3.
      expect(r.myHalfPoints, 7);
      expect(r.partnerHalfPoints, 6);
      expect(r.togetherHalfPoints, 13);
      expect(r.togetherOutOf, 10);
      expect(r.surprises, 3);
      expect(formatHalfPoints(r.togetherHalfPoints), '6,5');
      expect(formatHalfPoints(6), '3');
    });

    test('unjudged free-text guesses are pending, not misses', () {
      final session = PlayFixtures.round(
        revealed: true,
        outcomes: {
          for (var i = 0; i < 5; i++)
            'it-$i': {'my_prediction': 'pending', 'partner_prediction': 'hit'},
        },
      );
      final r = RoundResult.of(session);
      expect(r.pendingJudgements, 5);
      expect(r.surprises, 0);
      expect(r.myHalfPoints, 0);
      // Unjudged guesses count in neither score: 5 hits out of 5 judged.
      expect(r.myJudged, 0);
      expect((r.togetherHalfPoints, r.togetherOutOf), (10, 5));
    });

    test('match rounds count where you landed together', () {
      final session = PlayFixtures.round(
        revealed: true,
        mode: 'match',
        outcomes: {
          for (var i = 0; i < 5; i++) 'it-$i': {'same': i < 3},
        },
      );
      final r = RoundResult.of(session);
      expect(r.isPrediction, isFalse);
      expect((r.same, r.compared), (3, 5));
    });
  });

  group('sessionPhase', () {
    test('play while something is unanswered, waiting after, results when all open', () {
      expect(
        sessionPhase(PlayFixtures.round(myAnswered: 2), {}),
        SessionPhase.play,
      );
      expect(
        sessionPhase(PlayFixtures.round(myAnswered: 2), {
          'it-2',
          'it-3',
          'it-4',
        }),
        SessionPhase.waiting,
        reason: 'answers on their way count as given',
      );
      expect(
        sessionPhase(PlayFixtures.round(myAnswered: 5, partnerAnswered: 3), {}),
        SessionPhase.waiting,
      );
      expect(
        sessionPhase(PlayFixtures.round(revealed: true), {}),
        SessionPhase.results,
      );
      expect(nextItem(PlayFixtures.round(myAnswered: 2), {'it-2'})!.id, 'it-3');
    });
  });

  group('SessionScreen', () {
    Future<void> settle(WidgetTester tester, [int frames = 8]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    GameSession binaryRound(String gameTypeId) => GameSession(
      id: 'act-1',
      gameTypeId: gameTypeId,
      createdAt: DateTime(2026, 10, 2),
      outcomes: const {},
      items: [
        for (var i = 0; i < 3; i++)
          PlayFixtures.item(
            'it-$i',
            i,
            prompt: 'Çay mı, kahve mi? $i',
            format: 'binary',
            mode: 'match',
            options: const [('a', 'Çay'), ('b', 'Kahve')],
          ),
      ],
    );

    testWidgets(
      'a prediction item takes your answer, then your guess on a separate '
      'step, and sends both once',
      (tester) async {
        final kit = PlayKit(
          play: FakePlayRepository(sessions: {'act-1': PlayFixtures.round()}),
        );
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        expect(find.text('1/5'), findsOneWidget);
        expect(find.text('SENİN CEVABIN'), findsOneWidget);

        await tester.tap(find.text('Evde film'));
        await tester.pump();
        await tester.tap(find.text('Devam'));
        await settle(tester);
        expect(find.text('Sence Hilal ne dedi?'), findsOneWidget);
        // Your answer stays visible, folded away, above the guess.
        expect(find.text('Evde film'), findsNWidgets(2));
        expect(
          kit.server.calls,
          isEmpty,
          reason: 'nothing leaves before the guess',
        );

        await tester.tap(find.text('Uzun bir yürüyüş'));
        await tester.pump();
        // A double tap on "Gönder" sends one answer.
        await tester.tap(find.text('Gönder'));
        await tester.tap(find.text('Gönder'), warnIfMissed: false);
        await settle(tester);
        final submits = kit.server.calls
            .where((c) => c.$1 == 'submit_answer')
            .toList();
        expect(submits, hasLength(1));
        expect(submits.single.$2['p_item'], 'it-0');
        expect(submits.single.$2['p_value'], {'choice': 'b'});
        expect(submits.single.$2['p_prediction'], {'choice': 'a'});
        expect(
          find.text('2/5'),
          findsOneWidget,
          reason: 'the round moves on at once',
        );
        expect(
          find.text('SENİN CEVABIN'),
          findsOneWidget,
          reason: 'the next card starts on your own answer, nothing picked',
        );
      },
    );

    testWidgets('Guess asks for the guess first, then your own answer', (
      tester,
    ) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': PlayFixtures.round(gameTypeId: 'guess')},
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      expect(find.text('ÖNCE TAHMİN: HİLAL NE DER?'), findsOneWidget);
      await tester.tap(find.text('Evde film'));
      await tester.pump();
      await tester.tap(find.text('Devam'));
      await settle(tester);
      expect(find.text('ŞİMDİ SIRA SENDE'), findsOneWidget);
      await tester.tap(find.text('Uzun bir yürüyüş'));
      await tester.pump();
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      final submit = kit.server.calls.singleWhere(
        (c) => c.$1 == 'submit_answer',
      );
      expect(submit.$2['p_value'], {'choice': 'a'});
      expect(submit.$2['p_prediction'], {'choice': 'b'});
    });

    testWidgets('This or That is quick-fire: a tap sends after a beat, and '
        'a second tap in that beat changes your mind', (tester) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': binaryRound('this_or_that')},
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      expect(find.text('Gönder'), findsNothing);
      await tester.tap(find.text('Çay'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.text('Kahve'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(kit.server.calls, isEmpty);
      await settle(tester);
      final submit = kit.server.calls.singleWhere(
        (c) => c.$1 == 'submit_answer',
      );
      expect(submit.$2['p_value'], {'choice': 'b'});
      expect(find.text('Çay mı, kahve mi? 1'), findsOneWidget);
    });

    testWidgets('with a screen reader, This or That waits for "Gönder"', (
      tester,
    ) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': binaryRound('this_or_that')},
        ),
      );
      await pumpPlay(
        tester,
        kit,
        Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(accessibleNavigation: true),
            child: const SessionScreen(activityId: 'act-1'),
          ),
        ),
      );
      await tester.tap(find.text('Çay'));
      await settle(tester, 12);
      expect(kit.server.calls, isEmpty);
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      expect(
        kit.server.calls.where((c) => c.$1 == 'submit_answer'),
        hasLength(1),
      );
    });

    testWidgets('Would You Rather sends on "Gönder" with the side you took', (
      tester,
    ) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': binaryRound('would_you_rather')},
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      expect(find.text('ya da'), findsOneWidget);
      await tester.tap(find.text('Kahve'));
      await settle(tester);
      expect(kit.server.calls, isEmpty);
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      final submit = kit.server.calls.singleWhere(
        (c) => c.$1 == 'submit_answer',
      );
      expect(submit.$2['p_value'], {'choice': 'b'});
    });

    testWidgets('Who-more is a choice between the two of you, by name', (
      tester,
    ) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {
            'act-1': PlayFixtures.round(gameTypeId: 'who_more', mode: 'who'),
          },
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      await tester.tap(find.text('Hilal').last);
      await tester.pump();
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      final submit = kit.server.calls.singleWhere(
        (c) => c.$1 == 'submit_answer',
      );
      expect(submit.$2['p_value'], {'who': 'partner'});
    });

    testWidgets('answering everything offline shows the honest queued state', (
      tester,
    ) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': PlayFixtures.round(myAnswered: 4)},
        ),
      )..online = false;
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      await tester.tap(find.text('Evde film'));
      await tester.pump();
      await tester.tap(find.text('Devam'));
      await settle(tester);
      await tester.tap(find.text('Evde film').last);
      await tester.pump();
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      expect(find.text('Senin turun tamam.'), findsOneWidget);
      expect(find.text('Bağlantı gelince gönderilecek'), findsOneWidget);
      expect(kit.server.calls, isEmpty);
    });

    testWidgets(
      'waiting names whose turn it is and how far they are, without content',
      (tester) async {
        final kit = PlayKit(
          play: FakePlayRepository(
            sessions: {
              'act-1': PlayFixtures.round(myAnswered: 5, partnerAnswered: 2),
            },
          ),
        );
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        expect(find.text('Senin turun tamam.'), findsOneWidget);
        expect(find.text('Hilal · 2/5'), findsOneWidget);
        expect(find.text('5 cevabın mühürlendi'), findsOneWidget);
      },
    );

    testWidgets(
      'results are a deck: cards open one by one and end in discoveries, '
      'never a winner',
      (tester) async {
        final (session, answers) = PlayFixtures.revealedRound();
        final kit = PlayKit(
          play: FakePlayRepository(
            sessions: {'act-1': session},
            answers: answers,
          ),
        );
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        expect(find.text('Kartı aç'), findsOneWidget);
        // Sealed: no answer is on screen yet.
        expect(find.text('Evde film'), findsNothing);
        for (var i = 0; i < 5; i++) {
          await tester.tap(find.text('Kartı aç'));
          await settle(tester, 12);
          expect(kit.answers.calls, contains(('markOpened', 'it-$i')));
          await tester.tap(
            find.text(i == 4 ? 'Neler keşfettik?' : 'Sonraki kart'),
          );
          await settle(tester);
        }
        expect(find.text('3 yeni şey öğrendiniz.'), findsOneWidget);
        expect(find.text('Birlikte 6,5/10'), findsOneWidget);
        expect(find.text('Öğrendikleriniz'), findsOneWidget);
        for (final word in ['kazandı', 'Kazanan', 'yanlış', 'Yanlış', 'uyum']) {
          expect(find.textContaining(word), findsNothing);
        }
        expect(find.text('Bir tur daha'), findsOneWidget);
      },
    );

    testWidgets('a free-text guess about you waits for your verdict; close '
        'is half a point', (tester) async {
      final (session, answers) = PlayFixtures.revealedRound();
      final pending = GameSession(
        id: session.id,
        gameTypeId: session.gameTypeId,
        items: session.items,
        createdAt: session.createdAt,
        outcomes: {
          ...session.outcomes,
          'it-0': session.outcomes['it-0']!.withPartnerPrediction(
            PredictionResult.pending,
          ),
        },
      );
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': pending},
          answers: answers,
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      await tester.tap(find.text('Kartı aç'));
      await settle(tester, 12);
      expect(find.text('Hilal seni ne kadar bildi?'), findsOneWidget);
      await tester.ensureVisible(find.text('Çok yakın').last);
      await tester.tap(find.text('Çok yakın').last);
      await settle(tester);
      expect(kit.answers.calls, contains(('judge:close', 'it-0')));
      expect(find.text('Hilal seni ne kadar bildi?'), findsNothing);
    });

    testWidgets('an opened card takes a reaction', (tester) async {
      final (session, answers) = PlayFixtures.revealedRound();
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': session},
          answers: answers,
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      expect(find.text('Ben de'), findsNothing);
      await tester.tap(find.text('Kartı aç'));
      await settle(tester, 12);
      await tester.ensureVisible(find.text('Ben de'));
      await tester.tap(find.text('Ben de'));
      await settle(tester);
      expect(kit.answers.calls, contains(('react', 'it-0')));
      expect(kit.answers.reactions.single.kind, ReactionKind.meToo);
    });

    testWidgets(
      'a link to another couple\'s round reads as "can\'t be opened"',
      (tester) async {
        await pumpPlay(
          tester,
          PlayKit(),
          const SessionScreen(activityId: 'nope'),
        );
        expect(find.text('Bu tur açılamıyor.'), findsOneWidget);
      },
    );
  });

  group('GameScreen', () {
    testWidgets(
      'start sends the chosen topic and a client id; a refusal explains itself',
      (tester) async {
        final kit = PlayKit();
        kit.play.startFailure = const BackendFailure(
          BackendCode.freeLimitReached,
        );
        await pumpPlay(tester, kit, const GameScreen(gameTypeId: 'predict'));
        await openThemes(tester);
        // Centered, so the pinned "Başla" bar can't cover the card.
        await Scrollable.ensureVisible(
          tester.element(find.text('Derin')),
          alignment: 0.5,
        );
        await tester.pump();
        await tester.tap(find.text('Derin'));
        await tester.pump();
        await tester.tap(find.text('Başla · Derin'));
        await tester.pump();
        await tester.pump();
        expect(kit.play.started.single.pack, 'derin');
        expect(kit.play.started.single.clientId, isNotEmpty);
        expect(
          find.text('Bugünlük ücretsiz turlar bitti. Yarın yine buradayız.'),
          findsOneWidget,
        );
        expect(find.text("Premium'a bak"), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets('mixed is the default and the main action; the topic is '
        'an optional choice, folded', (tester) async {
      final kit = PlayKit();
      await pumpPlay(tester, kit, const GameScreen(gameTypeId: 'predict'));
      expect(find.text('Tema (isteğe bağlı)'), findsOneWidget);
      expect(find.text('Derin'), findsNothing, reason: 'topics stay folded');
      await tester.tap(find.text('Karışık başla'));
      await tester.pump();
      await tester.pump();
      expect(kit.play.started.single.pack, isNull);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('locked topics stay visible but cannot be chosen', (
      tester,
    ) async {
      await pumpPlay(
        tester,
        PlayKit(),
        const GameScreen(gameTypeId: 'predict'),
      );
      await openThemes(tester);
      expect(find.text('Para'), findsOneWidget);
      expect(find.text('Premium ile açılır'), findsNWidgets(2));
    });

    testWidgets('without a partner the action is the invite', (tester) async {
      await pumpPlay(
        tester,
        PlayKit(session: TestSessions.solo()),
        const GameScreen(gameTypeId: 'predict'),
      );
      expect(find.text('Başla'), findsNothing);
      expect(find.text('Karışık başla'), findsNothing);
      expect(find.text('Partnerini davet et'), findsOneWidget);
    });
  });

  group('PlayScreen', () {
    testWidgets('the featured game starts a mixed round in one tap', (
      tester,
    ) async {
      final kit = PlayKit();
      await pumpPlay(tester, kit, const PlayScreen());
      await Scrollable.ensureVisible(
        tester.element(find.text('Hızlı başla')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('Hızlı başla'));
      await tester.pump();
      await tester.pump();
      final started = kit.play.started.single;
      expect(started.pack, isNull, reason: 'mixed: every open topic');
      expect(started.clientId, isNotEmpty);
      await tester.pump(const Duration(seconds: 4));
    });

    testWidgets('solo: games wait for the partner; ideas stay open', (
      tester,
    ) async {
      await pumpPlay(
        tester,
        PlayKit(session: TestSessions.solo()),
        const PlayScreen(),
      );
      expect(find.text('Oyunlar ikiniz için.'), findsOneWidget);
      expect(find.text('Buluşma fikirleri'), findsOneWidget);
      expect(find.text('Beni Ne Kadar Tanıyorsun?'), findsNothing);
    });

    testWidgets('premium couples see no free-tier note', (tester) async {
      final kit = PlayKit(
        play: FakePlayRepository(catalog: PlayFixtures.catalog(premium: true)),
      );
      await pumpPlay(tester, kit, const PlayScreen());
      expect(find.textContaining('Ücretsiz planda'), findsNothing);
    });
  });

  group('DateIdeasScreen', () {
    testWidgets(
      'filters narrow (and); saving is optimistic and reverts on refusal',
      (tester) async {
        final kit = PlayKit();
        await pumpPlay(tester, kit, const DateIdeasScreen());
        expect(find.text('Uzun bir kahvaltı'), findsOneWidget);
        await tester.tap(find.text('Dışarıda'));
        await tester.pump();
        expect(find.text('Uzun bir kahvaltı'), findsNothing);
        expect(find.text('Gün batımı yürüyüşü'), findsOneWidget);
        await tester.tap(find.text('Romantik'));
        await tester.pump();
        expect(find.text('Bir müze ya da sergi'), findsNothing);

        final save = find.bySemanticsLabel('Kaydet: Gün batımı yürüyüşü');
        await tester.ensureVisible(save.first);
        await tester.tap(save.first);
        await tester.pump();
        expect(kit.ideas.calls.single, ('di_gun_batimi', true));
        final saved = find.bySemanticsLabel(
          'Kaydedildi: Gün batımı yürüyüşü. Kaldırmak için dokun.',
        );
        expect(saved, findsWidgets);

        kit.ideas.saveFailure = const OfflineFailure();
        await tester.tap(saved.first);
        await tester.pump();
        await tester.pump();
        expect(saved, findsWidgets, reason: 'reverted');
      },
    );

    testWidgets('saved-only with nothing saved explains how saving works', (
      tester,
    ) async {
      await pumpPlay(tester, PlayKit(), const DateIdeasScreen());
      await tester.tap(find.text('Kaydedilenler'));
      await tester.pump();
      expect(find.text('Henüz kaydettiğiniz bir fikir yok.'), findsOneWidget);
    });
  });

  test('item helpers used by fixtures parse', () {
    final item = PlayFixtures.item('x', 0, prompt: 'p');
    expect(item.format, AnswerFormat.choice);
    expect(item.mode, CompareMode.predict);
  });
}
