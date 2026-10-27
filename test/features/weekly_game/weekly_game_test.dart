import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/weekly_game/weekly_game_data.dart';
import 'package:atcha/features/weekly_game/weekly_game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Writes the screen as a picture when `ATCHA_PREVIEW_DIR` names a folder,
/// so a person can look at it; otherwise it only makes sure the art is
/// decoded and the frame is stable.
Future<void> preview(WidgetTester tester, String name) async {
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final a in [
      AtchaArtwork.gameWeeklyPredict,
      AtchaArtwork.gameAuction,
    ]) {
      for (final v in AtchaThemeVariant.values) {
        await precacheImage(AssetImage(a.assetFor(v)), context);
      }
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
  final dir = Platform.environment['ATCHA_PREVIEW_DIR'];
  if (dir == null || dir.isEmpty) return;
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/weekly-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

const _films = [
  'Kazablanka',
  'Roma Tatili',
  'İlk Aşk, İlk Dans',
  'Pretty Woman',
  'Titanik',
  'Aşk Engel Tanımaz',
  'Kırmızı Değirmen',
  'Not Defteri',
  'Aşk ve Gurur',
  'Aşıklar Şehri',
];

String _id(int i) => 'i${i.toString().padLeft(2, '0')}';

Map<String, Object?> _list(WeeklyKind kind) => {
  'id': kind == WeeklyKind.ranking ? 'romantic_films' : 'dream_trip',
  'title': {
    'tr': kind == WeeklyKind.ranking
        ? 'Aşk filmleri: hangisi ne zaman çıktı?'
        : 'Hayalinizdeki 5 duraklı gezi',
  },
  'subtitle': {
    'tr': kind == WeeklyKind.ranking
        ? 'Çıkış yılına göre, en eskiden en yeniye sıralayın.'
        : 'Beş durağı ve bütçeyi seçin.',
  },
  'source': {
    'name': 'Wikidata',
    'url': 'https://www.wikidata.org',
    'license': 'CC0 1.0',
  },
  'budget': kind == WeeklyKind.auction ? 100 : null,
  'items': [
    for (var i = 1; i <= 10; i++)
      {
        'id': _id(i),
        'label': {
          'tr': kind == WeeklyKind.ranking ? _films[i - 1] : 'Durak $i',
        },
        if (kind == WeeklyKind.auction) 'price': 10 + (i % 5) * 5,
      },
  ],
};

/// One side of a two-phone weekly game; the partner's answer is set from the
/// outside, the result appears once both have answered. The ranking week is
/// sent as the server sends it (`predict`).
class _FakeWeekly implements WeeklyGameRepository {
  _FakeWeekly(this.kind);

  final WeeklyKind kind;
  List<String>? mine;
  List<String>? partner;
  String? myVote;
  String? partnerVote;
  final submitted = <(WeeklyKind, List<String>)>[];

  Map<String, Object?> json() {
    final both = mine != null && partner != null;
    final ids = [for (var i = 1; i <= 10; i++) _id(i)];
    final ranking = kind == WeeklyKind.ranking;
    return {
      'week': '2026-10-19',
      'kind': ranking ? 'predict' : kind.name,
      'list': _list(kind),
      'my_answer': mine == null ? null : {(ranking ? 'order' : 'pick'): mine},
      'partner_answered': partner != null,
      'revealed': both,
      'my_vote': myVote,
      'partner_voted': partnerVote != null,
      'finished': both && (ranking || (myVote != null && partnerVote != null)),
      'result': !both
          ? null
          : ranking
          ? {
              'truth': ids,
              'scores': {
                'u-selman': {'score': 84, 'exact': 3},
                'u-hilal': {'score': 62, 'exact': 1},
              },
              'answers': {
                'u-selman': {'order': mine},
                'u-hilal': {'order': partner},
              },
              'facts': {
                'i01': {'n': 1942, 'u': 'year'},
                'i02': {'n': 1953, 'u': 'year'},
              },
            }
          : {
              'rosters': {
                'u-selman': {'pick': mine},
                'u-hilal': {'pick': partner},
              },
              'totals': {'u-selman': 95, 'u-hilal': 100},
              'votes_in':
                  (myVote != null ? 1 : 0) + (partnerVote != null ? 1 : 0),
              'all_voted': myVote != null && partnerVote != null,
              'winner': myVote != null && myVote == partnerVote ? myVote : null,
            },
    };
  }

  @override
  Future<WeeklyGame> current() async => WeeklyGame.fromJson(json());

  @override
  Future<WeeklyGame> submit(WeeklyKind kind, List<String> ids) async {
    submitted.add((kind, ids));
    mine = ids;
    return current();
  }

  @override
  Future<WeeklyGame> vote(String userId) async {
    myVote = userId;
    return current();
  }
}

Future<void> reveal(WidgetTester tester, Finder f) async {
  for (var i = 0; i < 12 && f.hitTestable().evaluate().isEmpty; i++) {
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// No visible text on the screen speaks of guessing.
void expectNoGuessWording(WidgetTester tester) {
  final guess = RegExp('tahmin|guess|predict', caseSensitive: false);
  final offenders = [
    for (final t in tester.widgetList<Text>(find.byType(Text)))
      if (guess.hasMatch(t.data ?? t.textSpan?.toPlainText() ?? '')) t.data,
  ];
  expect(offenders, isEmpty);
}

void main() {
  group('the ranking game on the wire', () {
    test('the server stores that week as predict; it plays as ranking', () {
      expect(WeeklyKind.parse('predict'), WeeklyKind.ranking);
      expect(WeeklyKind.parse('ranking'), WeeklyKind.ranking);
      expect(WeeklyKind.parse('auction'), WeeklyKind.auction);
      expect(WeeklyKind.parse('duel'), WeeklyKind.duel);
      expect(WeeklyKind.parse(null), WeeklyKind.duel);
      expect(WeeklyKind.parse('something-newer'), WeeklyKind.duel);
    });

    test('a finished week from before the rename still reads', () {
      final repo = _FakeWeekly(WeeklyKind.ranking)
        ..mine = [for (var i = 1; i <= 10; i++) _id(i)]
        ..partner = [for (var i = 10; i >= 1; i--) _id(i)];
      final game = WeeklyGame.fromJson(repo.json());
      expect(game.kind, WeeklyKind.ranking);
      expect(game.revealed, isTrue);
      expect(game.result!.truth, hasLength(10));
      expect(game.result!.scores['u-selman'], 84);
      expect(game.result!.exact['u-hilal'], 1);
      expect(game.result!.answers['u-hilal']!.first, 'i10');
      expect(game.result!.facts['i01'], (1942, 'year'));
    });
  });

  for (final theme in [AtchaThemeVariant.red, AtchaThemeVariant.yellow]) {
    group('weekly games ${theme.name}', () {
      Future<void> pumpGame(
        WidgetTester tester,
        _FakeWeekly repo, {
        AtchaDevice device = AtchaDevice.standard,
      }) async {
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              weeklyGameRepositoryProvider.overrideWithValue(repo),
              duelSignalProvider.overrideWithValue(const NoDuelSignal()),
            ],
            child: WeeklyGameScreen(key: UniqueKey()),
          ),
          device: device,
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      testWidgets('Sıralama: order, seal, wait, reveal', (tester) async {
        final repo = _FakeWeekly(WeeklyKind.ranking);
        await pumpGame(tester, repo);
        expect(find.byKey(const ValueKey('weekly-title')), findsOneWidget);
        expect(
          find.text('Aşk filmleri: hangisi ne zaman çıktı?'),
          findsOneWidget,
        );
        expect(find.text('HAFTANIN SIRALAMA OYUNU'), findsOneWidget);
        expect(find.byKey(const ValueKey('rank-confirm')), findsOneWidget);
        expectNoGuessWording(tester);
        await preview(tester, 'ranking-board-${theme.name}');
        await reveal(tester, find.byKey(const ValueKey('rank-confirm')));
        await tester.tap(find.byKey(const ValueKey('rank-confirm')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(repo.submitted.single.$1, WeeklyKind.ranking);
        expect(repo.submitted.single.$2, hasLength(10));
        expect(find.byKey(const ValueKey('weekly-waiting')), findsOneWidget);
        expectNoGuessWording(tester);
        await preview(tester, 'ranking-waiting-${theme.name}');
        repo.partner = [...repo.mine!].reversed.toList();
        await pumpGame(tester, repo);
        expect(
          find.byKey(const ValueKey('weekly-ranking-result')),
          findsOneWidget,
        );
        expect(find.text('Gerçek sıra'.toUpperCase()), findsOneWidget);
        expect(find.text('3 tanesi tam yerinde'), findsOneWidget);
        expectNoGuessWording(tester);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('weekly-source')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.byKey(const ValueKey('weekly-source')), findsOneWidget);
        await preview(tester, 'ranking-result-${theme.name}');
        expect(tester.takeException(), isNull);
      });

      testWidgets('Sıralama fits a compact phone', (tester) async {
        final repo = _FakeWeekly(WeeklyKind.ranking);
        await pumpGame(tester, repo, device: AtchaDevice.small);
        await reveal(tester, find.byKey(const ValueKey('rank-confirm')));
        expect(find.byKey(const ValueKey('rank-confirm')), findsOneWidget);
        await preview(tester, 'ranking-board-compact-${theme.name}');
        repo
          ..mine = [for (var i = 1; i <= 10; i++) _id(i)]
          ..partner = [for (var i = 10; i >= 1; i--) _id(i)];
        await pumpGame(tester, repo, device: AtchaDevice.small);
        expect(
          find.byKey(const ValueKey('weekly-ranking-result')),
          findsOneWidget,
        );
        await preview(tester, 'ranking-result-compact-${theme.name}');
        expect(tester.takeException(), isNull);
      });

      testWidgets('Açık Artırma: budget, five picks, vote', (tester) async {
        final repo = _FakeWeekly(WeeklyKind.auction)
          ..partner = ['i01', 'i02', 'i03', 'i04', 'i05'];
        await pumpGame(tester, repo);
        expect(find.byKey(const ValueKey('auction-budget')), findsOneWidget);
        expect(find.text('Kalan puan: 100 / 100'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('weekly-partner-answered')),
          findsOneWidget,
        );
        final confirm = find.byKey(const ValueKey('auction-confirm'));
        await reveal(tester, confirm);
        // Five picks needed.
        for (final id in ['i05', 'i10', 'i01', 'i06', 'i02']) {
          final tile = find.byKey(ValueKey('auction-$id'));
          await reveal(tester, tile);
          await tester.tap(tile);
          await tester.pump();
        }
        expect(find.text('5 / 5 seçildi'), findsOneWidget);
        await preview(tester, 'auction-board-${theme.name}');
        await reveal(tester, confirm);
        await tester.tap(confirm);
        await tester.pump(const Duration(milliseconds: 100));
        await pumpGame(tester, repo);
        expect(find.byKey(const ValueKey('roster-u-selman')), findsOneWidget);
        expect(find.byKey(const ValueKey('vote-mine')), findsOneWidget);
        await preview(tester, 'auction-reveal-${theme.name}');
        await reveal(tester, find.byKey(const ValueKey('vote-theirs')));
        await tester.tap(find.byKey(const ValueKey('vote-theirs')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const ValueKey('weekly-voted')), findsOneWidget);
        repo.partnerVote = 'u-hilal';
        await pumpGame(tester, repo);
        expect(
          find.byKey(const ValueKey('weekly-auction-verdict')),
          findsOneWidget,
        );
        await preview(tester, 'auction-verdict-${theme.name}');
        expect(tester.takeException(), isNull);
      });
    });
  }

  testWidgets('the Keşfet card of the ranking week names it plainly', (
    tester,
  ) async {
    final repo = _FakeWeekly(WeeklyKind.ranking);
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          ...await PlayKit().overrides(),
          weeklyGameRepositoryProvider.overrideWithValue(repo),
          weeklyGameProvider.overrideWith((ref) => repo.current()),
        ],
        child: const Scaffold(body: WeeklyGameEntry()),
      ),
      captureBoundary: true,
    );
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Haftanın Sıralama Oyunu'), findsOneWidget);
    expect(find.byKey(const ValueKey('weekly-entry-line')), findsOneWidget);
    expectNoGuessWording(tester);
    await preview(tester, 'entry');
    expect(tester.takeException(), isNull);
  });
}
