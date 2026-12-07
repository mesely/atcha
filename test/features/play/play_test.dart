import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/presentation/game_screen.dart';
import 'package:atcha/features/play/presentation/hub/explore_blocks.dart';
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

void main() {
  Future<void> openThemes(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Karışık'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(find.text('Karışık'));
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

    List<(String, Map<String, Object?>)> submits(PlayKit kit) => [
      for (final c in kit.server.calls)
        if (c.$1 == 'submit_answer') c,
    ];

    for (final family in [
      'predict',
      'guess',
      'bizim_quiz',
      'this_or_that',
      'would_you_rather',
    ]) {
      testWidgets('$family: a pick moves on and stays a draft', (tester) async {
        final kit = PlayKit(
          play: FakePlayRepository(
            sessions: {'act-1': PlayFixtures.round(gameTypeId: family)},
          ),
        );
        await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
        await tester.tap(find.text('Evde film'));
        await settle(tester);
        expect(find.text('2/5'), findsOneWidget);
        expect(submits(kit), isEmpty, reason: 'nothing is final mid-round');
      });
    }
    testWidgets('going back, a picked answer can still be changed — even '
        'when your partner already answered it', (tester) async {
      final kit = PlayKit(
        play: FakePlayRepository(
          sessions: {'act-1': PlayFixtures.round(partnerAnswered: 5)},
        ),
      );
      await pumpPlay(tester, kit, const SessionScreen(activityId: 'act-1'));
      await tester.tap(find.text('Evde film'));
      await settle(tester);
      expect(find.text('2/5'), findsOneWidget);
      await tester.tap(find.text('Önceki'));
      await settle(tester);
      expect(find.text('1/5'), findsOneWidget);
      // Changed, and the round moves forward again with the new pick.
      await tester.tap(find.text('Uzun bir yürüyüş'));
      await settle(tester);
      expect(find.text('2/5'), findsOneWidget);
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Evde film'));
        await settle(tester);
      }
      expect(find.text('5/5'), findsOneWidget);
      // The last card waits for "Gönder", so the round can be looked over.
      await tester.tap(find.text('Evde film'));
      await settle(tester);
      expect(find.text('5/5'), findsOneWidget);
      expect(submits(kit), isEmpty);
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      final sent = submits(kit);
      expect(sent, hasLength(5));
      expect(sent.first.$2['p_item'], 'it-0');
      expect(sent.first.$2['p_value'], {'choice': 'a'});
      expect(
        sent.first.$2.keys,
        isNot(contains('p_prediction')),
        reason: 'nothing about a guess is sent any more',
      );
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
        await tester.tap(find.text('Gönder'));
        await settle(tester);
        expect(find.text('Bağlantı gelince gönderilir'), findsOneWidget);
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
        await tester.tap(find.text('Derin ile başla'));
        await tester.pump();
        await tester.pump();
        expect(kit.play.started.single.pack, 'derin');
        expect(kit.play.started.single.clientId, isNotEmpty);
        expect(find.text('Bugünlük ücretsiz turlar bitti.'), findsOneWidget);
        // No way to a paywall: the server's words are the whole answer.
        expect(find.textContaining('Atcha+'), findsNothing);
        await tester.pump(const Duration(seconds: 1));
      },
    );

    testWidgets('mixed is the default and the main action; the topic is '
        'folded, with the full mixed row tappable', (tester) async {
      final kit = PlayKit();
      await pumpPlay(tester, kit, const GameScreen(gameTypeId: 'predict'));
      await tester.scrollUntilVisible(
        find.text('Konu'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Konu'), findsOneWidget);
      expect(find.text('Derin'), findsNothing, reason: 'topics stay folded');
      await tester.tap(find.text('Başla'));
      await tester.pump();
      await tester.pump();
      expect(kit.play.started.single.pack, isNull);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('the line under the name counts nothing', (tester) async {
      await pumpPlay(
        tester,
        PlayKit(),
        const GameScreen(gameTypeId: 'predict'),
      );
      expect(
        find.text('İkiniz de kendinizi anlatırsınız; farklar sohbeti açar.'),
        findsOneWidget,
      );
      expect(find.textContaining('Beş soru'), findsNothing);
    });

    testWidgets('every topic is offered, with no lock or paywall', (
      tester,
    ) async {
      await pumpPlay(
        tester,
        PlayKit(),
        const GameScreen(gameTypeId: 'predict'),
      );
      await openThemes(tester);
      expect(find.text('Derin'), findsOneWidget);
      expect(find.text('Para'), findsOneWidget);
      expect(find.textContaining('Atcha+'), findsNothing);
    });

    testWidgets('without a partner the action is the invite', (tester) async {
      await pumpPlay(
        tester,
        PlayKit(session: TestSessions.solo()),
        const GameScreen(gameTypeId: 'predict'),
      );
      expect(find.text('Başla'), findsNothing);
      expect(find.text('Partnerini davet et'), findsOneWidget);
    });
  });

  group('PlayScreen', () {
    testWidgets(
      'Explore has no daily queue, statistics or repeated theme picker',
      (tester) async {
        await pumpPlay(tester, PlayKit(), const PlayScreen());
        expect(find.text('Sıra sende'), findsNothing);
        expect(find.text('Karışık'), findsNothing);
        // The layers: the next step first, something quick, then a band for
        // real time together further down (journeys, date ideas, the
        // capsule). 1.2: no "how much time do you have?" question.
        expect(
          find.text('Bugün birbiriniz için ne kadar vaktiniz var?'),
          findsNothing,
        );
        expect(find.text('Oyunlar'), findsOneWidget);
        // Atchapoly lives on Biz now, not here.
        expect(find.byKey(const ValueKey('board-entry')), findsNothing);
        expect(find.text('Atchapoly'), findsNothing);
        await tester.scrollUntilVisible(
          find.text('Birlikte'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Birlikte'), findsOneWidget);
      },
    );

    testWidgets('quick families show three, the rest one tap away', (
      tester,
    ) async {
      await pumpPlay(tester, PlayKit(), const PlayScreen());
      final shown = find.byType(FamilyRow).evaluate().length;
      expect(shown, lessThanOrEqualTo(3));
      final more = find.byKey(const ValueKey('explore-all-families'));
      if (more.evaluate().isNotEmpty) {
        await tester.ensureVisible(more);
        await tester.tap(more);
        await tester.pumpAndSettle();
        expect(find.byType(FamilyRow).evaluate().length, greaterThan(shown));
        // Once open, the list stays open: no "Daha az göster" to aim at.
        expect(more, findsNothing);
        expect(find.text('Daha az göster'), findsNothing);
      }
    });

    testWidgets('no counts, minutes or kinds of round on the page', (
      tester,
    ) async {
      // The full showcase: topics, games, a journey open in the band.
      await pumpPlay(
        tester,
        PlayKit.showcase(),
        const PlayScreen(),
        device: AtchaDevice.standard.withHeight(3600),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      expect(
        find.byKey(const ValueKey('explore-suggestion'), skipOffstage: false),
        findsOneWidget,
      );
      for (final words in [
        RegExp(r'\d+ soru'),
        RegExp(r'\d+ dk'),
        RegExp(r'\d+ adım'),
        RegExp('Eşleşme'),
        RegExp('birkaç dakika'),
        RegExp('canınız isteyince'),
      ]) {
        expect(
          find.textContaining(words, skipOffstage: false),
          findsNothing,
          reason: '$words',
        );
      }
    });

    testWidgets('every game row is one whole target of 48 pt or more', (
      tester,
    ) async {
      await pumpPlay(tester, PlayKit(), const PlayScreen());
      final rows = find.byType(FamilyRow);
      expect(rows, findsWidgets);
      for (var i = 0; i < rows.evaluate().length; i++) {
        expect(tester.getSize(rows.at(i)).height, greaterThanOrEqualTo(48));
      }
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
      // No quick-game rows to start a round with a partner; what is left is
      // the one-phone shelf.
      expect(find.byType(FamilyRow), findsNothing);
    });

    testWidgets('no free-tier note and no Atcha+ badge', (tester) async {
      await pumpPlay(tester, PlayKit(), const PlayScreen());
      expect(find.textContaining('Ücretsiz planda'), findsNothing);
      expect(find.textContaining('Atcha+'), findsNothing);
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
