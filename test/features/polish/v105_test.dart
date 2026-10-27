import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/app/top_actions.dart';
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/discuss/presentation/widgets/discussion_result.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/duel/duel_screen.dart';
import 'package:atcha/features/memories/data/history_repository.dart';
import 'package:atcha/features/memories/presentation/widgets/history_widgets.dart';
import 'package:atcha/features/play/presentation/play_format.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/answer_rules.dart';
import 'package:atcha/features/question/presentation/widgets/hearts_rank.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

Future<void> preview(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/previews/v105-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

ActivityItem _item(Map<String, Object?> extra) => ActivityItem.fromJson({
  'id': 'i1',
  'activity_id': 'a1',
  'format': 'choice',
  'mode': 'match',
  'prompt': const {'tr': 'Stresli bir günün sonunda ilk ne yaparsın?'},
  'options': const [
    {
      'id': 'a',
      'label': {'tr': 'Duş almak'},
    },
    {
      'id': 'b',
      'label': {'tr': 'Bir şey atıştırmak'},
    },
    {
      'id': 'c',
      'label': {'tr': 'Telefona gömülmek'},
    },
    {
      'id': 'd',
      'label': {'tr': 'Hemen anlatmak'},
    },
  ],
  ...extra,
});

/// A two-phone duel: the partner's picks come from [partnerSide]; a round
/// moves only when both sides agree, like duel_pick.
class _FakeDuels implements DuelRepository {
  _FakeDuels({this.partnerJoined = true});
  bool partnerJoined;
  String? partnerSide;
  String? myPick;
  bool joined = false;
  var state = DuelProgress.start(64, 'tatli');

  Map<String, Object?> _json() {
    final both = myPick != null && partnerSide != null;
    return {
      'week': '2026-10-12',
      'topic': {
        'id': 'tatli',
        'title': {'tr': 'En iyi tatlı?'},
        'tone': 'light',
        'options': [for (var i = 0; i < 64; i++) 'Tatlı ${i + 1}'],
      },
      'state': state.toJson(),
      'joined_me': joined,
      'joined_partner': partnerJoined,
      'my_pick': myPick,
      'partner_picked': partnerSide != null,
      'partner_pick': both ? partnerSide : null,
      'conflict': both && myPick != partnerSide,
      'finished': state.finished,
    };
  }

  @override
  Future<DuelMatch> match() async => DuelMatch.fromJson(_json());

  @override
  Future<DuelMatch> join() async {
    joined = true;
    return DuelMatch.fromJson(_json());
  }

  @override
  Future<DuelMatch> pick(int next, String side) async {
    myPick = side;
    if (partnerSide == side) {
      state = state.pick(leaderWins: side == 'leader');
      myPick = null;
      partnerSide = null;
    }
    return DuelMatch.fromJson(_json());
  }

  @override
  Future<DateTime> invite() async =>
      DateTime.now().add(const Duration(minutes: 10));
}

void main() {
  group('Haftanın Düellosu', () {
    test('same order for both, 63 picks, champion leads the top five', () {
      final a = DuelProgress.start(64, 'tatli:2026-10-12');
      final b = DuelProgress.start(64, 'tatli:2026-10-12');
      expect(a.order, b.order);
      var p = a;
      var picks = 0;
      while (!p.finished) {
        p = p.pick(leaderWins: picks.isEven);
        picks++;
      }
      expect(picks, 63);
      final top = p.top(5);
      expect(top.first, p.champion);
      expect(top.toSet().length, 5);
      final back = DuelProgress.fromJson(p.toJson(), 64);
      expect(back.champion, p.champion);
      expect(back.finished, isTrue);
    });
  });

  group('balance', () {
    test('a clustered list becomes a checkerboard, rare tone spread', () {
      // Six dark first, then six light: the old lookahead kept them apart.
      final tones = [for (var i = 0; i < 12; i++) i < 6 ? .7 : .2];
      final order = balancedOrder(
        List<int>.generate(12, (i) => i),
        (i) => tones[i],
      );
      for (var r = 0; r < 6; r++) {
        final row = order.sublist(r * 2, r * 2 + 2);
        expect(row.map((i) => tones[i] > .45).toSet(), {
          true,
          false,
        }, reason: 'row $r pairs dark with light');
        if (r > 0) {
          final prev = order.sublist(r * 2 - 2, r * 2);
          expect(
            tones[row.first] > .45,
            isNot(tones[prev.first] > .45),
            reason: 'diagonal',
          );
        }
      }
      // Each tone keeps its catalog order.
      expect(
        [
          for (final i in order)
            if (i < 6) i,
        ],
        [0, 1, 2, 3, 4, 5],
      );
    });

    test('the first screen keeps light art further down', () {
      final tones = [.2, .2, .7, .7, .7, .2, .7, .2];
      final order = balancedOrder(
        List<int>.generate(8, (i) => i),
        (i) => tones[i],
        heavyFirst: 4,
      );
      expect(order.take(4).every((i) => tones[i] > .45), isTrue);
    });

    test('alike tones keep their order', () {
      expect(balancedOrder([1, 2, 3], (_) => .3), [1, 2, 3]);
    });
  });

  group('Turkish names', () {
    test('case endings follow vowel harmony', () {
      expect(turkishCase('Bora', TurkishCase.genitive), "Bora'nın");
      expect(turkishCase('Bora', TurkishCase.dative), "Bora'ya");
      expect(turkishCase('Selman', TurkishCase.genitive), "Selman'ın");
      expect(turkishCase('Selman', TurkishCase.dative), "Selman'a");
      expect(turkishCase('Ümit', TurkishCase.genitive), "Ümit'in");
      expect(turkishCase('Öykü', TurkishCase.genitive), "Öykü'nün");
      expect(turkishCase('Öykü', TurkishCase.accusative), "Öykü'yü");
    });

    test('the wording about the partner names them', () {
      expect(
        personalizePrompt(
          'Partnerin stresli bir günün sonunda ilk ne yapar?',
          'Bora',
          'tr',
        ),
        'Bora stresli bir günün sonunda ilk ne yapar?',
      );
      expect(
        personalizePrompt('Partnerinin kışın en sevdiği keyif?', 'Ada', 'tr'),
        "Ada'nın kışın en sevdiği keyif?",
      );
      expect(personalizePrompt('Partnerin?', 'Ada', 'en'), 'Partnerin?');
    });
  });

  group('items', () {
    test('hearts, ranking, targets and keys parse', () {
      final hearts = _item({
        'format': 'scale',
        'options': null,
        'scale_labels': {
          'kind': 'hearts',
          'min': {'tr': 'Hiç'},
          'max': {'tr': 'Tamamen'},
        },
      });
      expect(hearts.hearts, isTrue);
      // 1.0.6: Kaç Kalp? is 1–5; zero cannot be sent any more.
      expect(AnswerRules.isValid(hearts, const ScaleAnswer(0)), isFalse);
      expect(AnswerRules.isValid(hearts, const ScaleAnswer(1)), isTrue);
      final scale = _item({'format': 'scale', 'options': null});
      expect(AnswerRules.isValid(scale, const ScaleAnswer(0)), isFalse);

      final rank = _item({'format': 'rank'});
      expect(rank.format, AnswerFormat.rank);
      expect(
        AnswerRules.isValid(rank, const RankAnswer(['d', 'c', 'b', 'a'])),
        isTrue,
      );
      expect(
        AnswerRules.isValid(rank, const RankAnswer(['d', 'd', 'b', 'a'])),
        isFalse,
      );
      expect(
        AnswerValue.fromJson({
          'rank': ['b', 'a'],
        }),
        const RankAnswer(['b', 'a']),
      );

      final aboutPartner = _item({
        'target': 'partner',
        'prompt_other': {
          'tr': 'Partnerin stresli bir günün sonunda ilk ne yapar?',
        },
        'key': {'choice': 'b'},
      });
      expect(aboutPartner.target, ItemTarget.partner);
      expect(aboutPartner.promptForMe.resolve('tr'), contains('Partnerin'));
      expect(aboutPartner.key, const ChoiceAnswer('b'));
      expect(
        _item({'target': 'me'}).promptForMe.resolve('tr'),
        contains('yaparsın'),
      );
    });
  });

  for (final theme in AtchaThemeVariant.values) {
    testWidgets('hearts and ranking inputs ${theme.name}', (tester) async {
      int? hearts;
      List<String>? order;
      final rank = _item({'format': 'rank'});
      await pumpScreen(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                HeartsComposer(
                  value: hearts,
                  minLabel: 'Hiç katılmıyorum',
                  maxLabel: 'Tamamen katılıyorum',
                  onChanged: (v) => setState(() => hearts = v),
                ),
                const SizedBox(height: 32),
                RankComposer(
                  item: rank,
                  value: order,
                  onChanged: (o) => setState(() => order = o),
                ),
              ],
            ),
          ),
        ),
        variant: theme,
        captureBoundary: true,
      );
      await tester.pump();
      expect(order, isNull, reason: 'opening Sırala answers nothing');
      await tester.tap(find.byKey(const ValueKey('heart-3')));
      await tester.pump();
      expect(hearts, 3);
      expect(find.text('3 kalp'), findsOneWidget);
      expect(find.byKey(const ValueKey('heart-0')), findsNothing);
      await tester.tap(find.bySemanticsLabel('Aşağı taşı').first);
      await tester.pump();
      expect(order, isNull, reason: 'a move is a draft, not an answer');
      await tester.tap(find.byKey(const ValueKey('rank-confirm')));
      await tester.pump();
      expect(order, ['b', 'a', 'c', 'd']);
      await tester.tap(find.byKey(const ValueKey('heart-4')));
      await tester.pumpAndSettle();
      await preview(tester, 'inputs-${theme.name}');
      expect(tester.takeException(), isNull);
    });

    testWidgets('result insights ${theme.name}', (tester) async {
      late BuildContext ctx;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            ctx = context;
            return const SizedBox();
          },
        ),
        variant: theme,
      );
      final quiz = DiscussionItem(
        item: _item({
          'key': {'choice': 'b'},
        }),
        mine: const ChoiceAnswer('b'),
        partner: const ChoiceAnswer('c'),
      );
      expect(
        resultInsight(ctx, quiz, 'Bora'),
        'Sen bildin · Doğru cevap: Bir şey atıştırmak',
      );
      // A round of the retired partner-guessing family reads as two plain
      // answers: no verdict line, whatever each of you picked.
      for (final partnerPick in ['a', 'b']) {
        final aboutPartner = DiscussionItem(
          item: _item({'target': 'partner'}),
          mine: const ChoiceAnswer('a'),
          partner: ChoiceAnswer(partnerPick),
        );
        expect(resultInsight(ctx, aboutPartner, 'Bora'), isNull);
      }
      final ranks = DiscussionItem(
        item: _item({'format': 'rank'}),
        mine: const RankAnswer(['a', 'b', 'c', 'd']),
        partner: const RankAnswer(['d', 'b', 'c', 'a']),
      );
      expect(resultInsight(ctx, ranks, 'Bora'), contains('Duş almak'));
      final hearts = DiscussionItem(
        item: _item({
          'format': 'scale',
          'options': null,
          'scale_labels': {'kind': 'hearts'},
        }),
        mine: const ScaleAnswer(5),
        partner: const ScaleAnswer(1),
      );
      expect(
        resultInsight(ctx, hearts, 'Bora'),
        '4 kalp fark var: bunu konuşun',
      );
    });

    testWidgets(
      'together duel: waits, agrees, shows a conflict ${theme.name}',
      (tester) async {
        final repo = _FakeDuels(partnerJoined: false);
        Future<void> pump() async {
          await pumpScreen(
            tester,
            ProviderScope(
              key: UniqueKey(),
              overrides: [
                ...await PlayKit().overrides(),
                duelRepositoryProvider.overrideWithValue(repo),
                duelSignalProvider.overrideWithValue(const NoDuelSignal()),
              ],
              child: DuelScreen(key: UniqueKey()),
            ),
            variant: theme,
            captureBoundary: true,
          );
          for (var i = 0; i < 5; i++) {
            await tester.pump(const Duration(milliseconds: 50));
          }
        }

        await pump();
        expect(find.byKey(const ValueKey('duel-lobby')), findsOneWidget);
        repo.partnerJoined = true;
        await pump();
        expect(find.text('1 / 63'), findsOneWidget);
        // My pick alone: nothing moves.
        await tester.tap(find.byKey(const ValueKey('duel-leader')));
        await tester.pump();
        expect(find.text('1 / 63'), findsOneWidget);
        expect(find.textContaining('seçiyor'), findsOneWidget);
        // The partner picked the other side: a visible conflict, still round 1.
        repo.partnerSide = 'challenger';
        await pump();
        expect(find.textContaining('Farklı seçtiniz'), findsOneWidget);
        expect(find.text('1 / 63'), findsOneWidget);
        await preview(tester, 'duel-conflict-${theme.name}');
        // Agreeing moves on.
        await tester.tap(find.byKey(const ValueKey('duel-challenger')));
        await tester.pump();
        // 1.0.6: the agreed round stays a moment with both photos on it.
        expect(find.text('Anlaştınız'), findsOneWidget);
        expect(find.text('1 / 63'), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('2 / 63'), findsOneWidget);
        while (!repo.state.finished) {
          repo.state = repo.state.pick(leaderWins: true);
        }
        await pump();
        // An eyebrow now (set in capitals, Turkish İ).
        expect(find.text('ORTAK ŞAMPİYONUNUZ'), findsOneWidget);
        // 1.0.7 result: the winner carries both photos (a shared pick), how
        // long it held, and the four closest behind it.
        expect(find.byKey(const ValueKey('duel-champion')), findsOneWidget);
        expect(find.byKey(const ValueKey('duel-picker-me')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('duel-picker-partner')),
          findsOneWidget,
        );
        expect(find.textContaining('İkiniz de bunu seçtiniz'), findsOneWidget);
        expect(find.text('HEMEN ARDINDAN'), findsOneWidget);
        await preview(tester, 'duel-result-${theme.name}');
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Geçmiş day card ${theme.name}', (tester) async {
      final day = HistoryDay.fromJson(const {
        'day': '2026-10-11',
        'answered': 7,
        'same': 4,
        'different': 2,
        'open': 1,
        'learned': {
          'prompt': {'tr': 'Seni en çok ne güldürür?'},
          'text': 'Kedinin bize bakışı her seferinde',
          'activity_id': 'a1',
        },
        'activities': [
          {
            'id': 'g1',
            'kind': 'game',
            'title': {'tr': 'Kaç Kalp?'},
            'category': 'quiz',
          },
        ],
        'questions': ['d1'],
        'solo': [],
      });
      await pumpScreen(
        tester,
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: HistoryDayCard(day: day, partnerName: 'Bora'),
          ),
        ),
        variant: theme,
        captureBoundary: true,
      );
      expect(
        find.text('6 sorudan 4 tanesinde aynı, 2 tanesinde farklı düşündünüz.'),
        findsOneWidget,
      );
      expect(find.text('Seni en çok ne güldürür?'), findsOneWidget);
      expect(find.text('CEVAP'), findsOneWidget);
      expect(find.text('Kaç Kalp?'), findsOneWidget);
      await preview(tester, 'history-day-${theme.name}');
      expect(tester.takeException(), isNull);
    });

    testWidgets('tab title in the pinned bar ${theme.name}', (tester) async {
      await pumpScreen(
        tester,
        const PinnedTopActions(
          title: 'Geçmiş',
          actions: SizedBox(height: 48),
          child: Scaffold(body: SizedBox.expand()),
        ),
        variant: theme,
      );
      final title = find.byKey(const ValueKey('top-actions-title'));
      expect(title, findsOneWidget);
      final rect = tester.getRect(title);
      final width = tester.getSize(find.byType(PinnedTopActions)).width;
      expect(rect.center.dx, closeTo(width / 2, 1));
    });
  }
}
