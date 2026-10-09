import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_session_repository.dart';
import 'play_test_harness.dart';

void main() {
  Future<void> openThemes(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Konu seç'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Konu seç'));
    await tester.pump();
  }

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
    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    for (final family in [
      'predict',
      'guess',
      'this_or_that',
      'would_you_rather',
    ]) {
      testWidgets('$family selects once and auto advances without prediction', (
        tester,
      ) async {
        final kit = PlayKit(
          play: FakePlayRepository(
            sessions: {'act-1': PlayFixtures.round(gameTypeId: family)},
          ),
        );
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        await tester.tap(find.text('Evde film'));
        await tester.pump(const Duration(milliseconds: 100));
        expect(kit.server.calls, isEmpty);
        await settle(tester);
        final submits = kit.server.calls
            .where((c) => c.$1 == 'submit_answer')
            .toList();
        expect(submits, hasLength(1));
        expect(submits.single.$2['p_prediction'], isNull);
        expect(find.text('2/5'), findsOneWidget);
      });
    }
    testWidgets('previous restores the selected answer and supports editing', (
      tester,
    ) async {
      final kit = PlayKit(
        play: FakePlayRepository(sessions: {'act-1': PlayFixtures.round()}),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      await tester.tap(find.text('Evde film'));
      await settle(tester);
      await tester.tap(find.text('Önceki'));
      await settle(tester);
      expect(find.text('1/5'), findsOneWidget);
      await tester.tap(find.text('Uzun bir yürüyüş'));
      await settle(tester);
      final submits = kit.server.calls
          .where((c) => c.$1 == 'submit_answer')
          .toList();
      expect(submits, hasLength(2));
      expect(submits.last.$2['p_item'], 'it-0');
      expect(submits.last.$2['p_value'], {'choice': 'a'});
    });
    testWidgets(
      'skip moves on without submitting and finish asks once for skipped items',
      (tester) async {
        final kit = PlayKit(
          play: FakePlayRepository(sessions: {'act-1': PlayFixtures.round()}),
        );
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        for (var i = 0; i < 4; i++) {
          await tester.tap(find.text('Atla'));
          await settle(tester);
        }
        expect(find.text('5/5'), findsOneWidget);
        expect(kit.server.calls, isEmpty);
        await tester.tap(find.text('Bitir'));
        await settle(tester);
        expect(find.text('Geri dön'), findsOneWidget);
        await tester.tap(find.text('Geri dön'));
        await settle(tester);
        expect(find.text('1/5'), findsOneWidget);
      },
    );
    testWidgets(
      'final structured answer completes offline with no finish confirmation',
      (tester) async {
        final kit = PlayKit(
          play: FakePlayRepository(
            sessions: {'act-1': PlayFixtures.round(myAnswered: 4)},
          ),
        )..online = false;
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        await tester.tap(find.text('Evde film'));
        await settle(tester);
        expect(find.text('Bağlantı gelince gönderilecek'), findsOneWidget);
        expect(find.text('Geri dön'), findsNothing);
        expect(kit.server.calls, isEmpty);
      },
    );
    testWidgets('another couple round cannot open', (tester) async {
      await pumpPlay(
        tester,
        PlayKit(),
        const SessionScreen(activityId: 'nope'),
      );
      expect(find.text('Bu tur açılamıyor.'), findsOneWidget);
    });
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
        expect(find.text("Atcha+'a bakın"), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets('mixed is the default and the main action; the topic is '
        'an optional choice, folded', (tester) async {
      final kit = PlayKit();
      await pumpPlay(tester, kit, const GameScreen(gameTypeId: 'predict'));
      await tester.scrollUntilVisible(
        find.text('Konu (isteğe bağlı)'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Konu (isteğe bağlı)'), findsOneWidget);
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
      expect(find.text('Atcha+ ile açılır'), findsNWidgets(2));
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
    testWidgets(
      'Explore has no daily queue, statistics or repeated theme picker',
      (tester) async {
        await pumpPlay(tester, PlayKit(), const PlayScreen());
        expect(find.text('Sıra sende'), findsNothing);
        expect(find.text('Konu seç'), findsNothing);
        expect(find.text("Quiz'ler"), findsOneWidget);
        expect(find.text('Oyunlar'), findsOneWidget);
      },
    );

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
    expect(item.mode, CompareMode.match);
  });
}
