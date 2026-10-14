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

Future<void> preview(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final image = await tester
        .renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first)
        .toImage(pixelRatio: 1.5);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('docs/previews/v108-$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Map<String, Object?> _items(WeeklyKind kind) => {
  'id': kind == WeeklyKind.predict ? 'highest_peaks' : 'dream_trip',
  'title': {
    'tr': kind == WeeklyKind.predict
        ? 'Dünyanın en yüksek 10 dağı'
        : 'Hayalinizdeki 5 duraklı gezi',
  },
  'subtitle': {'tr': 'Bir alt başlık.'},
  'source': {'name': 'Wikidata', 'url': 'https://www.wikidata.org', 'license': 'CC0 1.0'},
  'budget': kind == WeeklyKind.auction ? 100 : null,
  'items': [
    for (var i = 1; i <= 10; i++)
      {
        'id': 'i${i.toString().padLeft(2, '0')}',
        'label': {'tr': 'Öğe $i'},
        if (kind == WeeklyKind.auction) 'price': 10 + (i % 5) * 5,
      },
  ],
};

/// One side of a two-phone weekly game; the partner's answer is set from the
/// outside, the result appears once both have answered.
class _FakeWeekly implements WeeklyGameRepository {
  _FakeWeekly(this.kind);

  final WeeklyKind kind;
  List<String>? mine;
  List<String>? partner;
  String? myVote;
  String? partnerVote;

  Map<String, Object?> _json() {
    final both = mine != null && partner != null;
    final ids = [for (var i = 1; i <= 10; i++) 'i${i.toString().padLeft(2, '0')}'];
    return {
      'week': '2026-10-19',
      'kind': kind.name,
      'list': _items(kind),
      'my_answer': mine == null
          ? null
          : {(kind == WeeklyKind.predict ? 'order' : 'pick'): mine},
      'partner_answered': partner != null,
      'revealed': both,
      'my_vote': myVote,
      'partner_voted': partnerVote != null,
      'finished': both && (kind == WeeklyKind.predict || (myVote != null && partnerVote != null)),
      'result': !both
          ? null
          : kind == WeeklyKind.predict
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
                'i01': {'n': 8849, 'u': 'm'},
              },
            }
          : {
              'rosters': {
                'u-selman': {'pick': mine},
                'u-hilal': {'pick': partner},
              },
              'totals': {'u-selman': 95, 'u-hilal': 100},
              'votes_in': (myVote != null ? 1 : 0) + (partnerVote != null ? 1 : 0),
              'all_voted': myVote != null && partnerVote != null,
              'winner': myVote != null && myVote == partnerVote ? myVote : null,
            },
    };
  }

  @override
  Future<WeeklyGame> current() async => WeeklyGame.fromJson(_json());

  @override
  Future<WeeklyGame> submit(WeeklyKind kind, List<String> ids) async {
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

void main() {
  for (final theme in [AtchaThemeVariant.red, AtchaThemeVariant.yellow]) {
    group('1.0.8 weekly games ${theme.name}', () {
      Future<void> pumpGame(WidgetTester tester, _FakeWeekly repo) async {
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
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      testWidgets('Tahmin: order, seal, wait, reveal', (tester) async {
        final repo = _FakeWeekly(WeeklyKind.predict);
        await pumpGame(tester, repo);
        expect(find.byKey(const ValueKey('weekly-title')), findsOneWidget);
        expect(find.text('Dünyanın en yüksek 10 dağı'), findsOneWidget);
        expect(find.byKey(const ValueKey('predict-confirm')), findsOneWidget);
        await preview(tester, 'predict-board-${theme.name}');
        await reveal(tester, find.byKey(const ValueKey('predict-confirm')));
        await tester.tap(find.byKey(const ValueKey('predict-confirm')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(find.byKey(const ValueKey('weekly-waiting')), findsOneWidget);
        await preview(tester, 'predict-waiting-${theme.name}');
        repo.partner = [...repo.mine!].reversed.toList();
        await pumpGame(tester, repo);
        expect(find.byKey(const ValueKey('weekly-predict-result')), findsOneWidget);
        expect(find.text('Gerçek sıra'.toUpperCase()), findsOneWidget);
        expect(find.byKey(const ValueKey('weekly-source')), findsOneWidget);
        await preview(tester, 'predict-result-${theme.name}');
        expect(tester.takeException(), isNull);
      });

      testWidgets('Açık Artırma: budget, five picks, vote', (tester) async {
        final repo = _FakeWeekly(WeeklyKind.auction)
          ..partner = ['i01', 'i02', 'i03', 'i04', 'i05'];
        await pumpGame(tester, repo);
        expect(find.byKey(const ValueKey('auction-budget')), findsOneWidget);
        expect(find.text('Kalan puan: 100 / 100'), findsOneWidget);
        expect(find.byKey(const ValueKey('weekly-partner-answered')), findsOneWidget);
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
        expect(find.byKey(const ValueKey('weekly-auction-verdict')), findsOneWidget);
        await preview(tester, 'auction-verdict-${theme.name}');
        expect(tester.takeException(), isNull);
      });
    });
  }
}
