import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:atcha/core/app_version.dart';
import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/capsule/capsule_data.dart';
import 'package:atcha/features/capsule/capsule_screen.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/weekly_game/weekly_game_data.dart';
import 'package:atcha/features/weekly_game/weekly_game_screen.dart';
import 'package:atcha/features/year/year_data.dart';
import 'package:atcha/features/year/year_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

Future<void> preview(WidgetTester tester, String name) async {
  // Decode the art first so the picture shows what the phone shows.
  final context = tester.element(find.byType(Scaffold).first);
  await tester.runAsync(() async {
    for (final a in [
      AtchaArtwork.gameWeeklyPredict,
      AtchaArtwork.gameAuction,
      AtchaArtwork.capsuleSealed,
      AtchaArtwork.capsuleOpened,
      AtchaArtwork.yearInReview,
    ]) {
      for (final v in AtchaThemeVariant.values) {
        await precacheImage(AssetImage(a.assetFor(v)), context);
      }
    }
  });
  await tester.pump(const Duration(milliseconds: 100));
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
  'source': {
    'name': 'Wikidata',
    'url': 'https://www.wikidata.org',
    'license': 'CC0 1.0',
  },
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
    final ids = [
      for (var i = 1; i <= 10; i++) 'i${i.toString().padLeft(2, '0')}',
    ];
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
      'finished':
          both &&
          (kind == WeeklyKind.predict ||
              (myVote != null && partnerVote != null)),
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
              'votes_in':
                  (myVote != null ? 1 : 0) + (partnerVote != null ? 1 : 0),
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
  test('the version shown in Settings is the pubspec version', () {
    final line = File('pubspec.yaml')
        .readAsLinesSync()
        .firstWhere((l) => l.startsWith('version:'));
    expect(line, contains(appVersionName));
  });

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
        expect(
          find.byKey(const ValueKey('weekly-predict-result')),
          findsOneWidget,
        );
        expect(find.text('Gerçek sıra'.toUpperCase()), findsOneWidget);
        await tester.scrollUntilVisible(
          find.byKey(const ValueKey('weekly-source')),
          300,
          scrollable: find.byType(Scrollable).first,
        );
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

  for (final theme in [AtchaThemeVariant.red, AtchaThemeVariant.yellow]) {
    group('1.0.8 capsule and year ${theme.name}', () {
      testWidgets('capsule: write, seal after a confirmation, delete', (
        tester,
      ) async {
        final repo = _FakeCapsules();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              capsuleRepositoryProvider.overrideWithValue(repo),
            ],
            child: const CapsuleScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        await preview(tester, 'capsule-empty-${theme.name}');
        await tester.tap(find.byKey(const ValueKey('capsule-write')));
        await tester.pump(const Duration(milliseconds: 100));
        // Nothing can be sealed without words and a date.
        AtchaButton sealButton() => tester.widget<AtchaButton>(
          find.byKey(const ValueKey('capsule-seal')),
        );
        await reveal(tester, find.byKey(const ValueKey('capsule-seal')));
        expect(sealButton().onPressed, isNull);
        await tester.enterText(
          find.descendant(
            of: find.byKey(const ValueKey('capsule-body')),
            matching: find.byType(TextField),
          ),
          'Bir yıl sonra bunu birlikte okuyalım.',
        );
        await tester.pump();
        expect(find.text('37 / 1000'), findsOneWidget);
        await reveal(tester, find.byKey(const ValueKey('capsule-photo')));
        await preview(tester, 'capsule-write-${theme.name}');
        final preset = find.textContaining('1 yıl');
        await reveal(tester, preset);
        await tester.tap(preset);
        await tester.pump();
        expect(
          find.byKey(const ValueKey('capsule-chosen-date')),
          findsOneWidget,
        );
        await reveal(tester, find.byKey(const ValueKey('capsule-seal')));
        expect(sealButton().onPressed, isNotNull);
        await tester.tap(find.byKey(const ValueKey('capsule-seal')));
        await tester.pump(const Duration(milliseconds: 200));
        // The confirmation says it cannot be edited.
        expect(find.textContaining('düzenlenemez'), findsOneWidget);
        await tester.tap(find.text('Mühürle').last);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(repo.sealedBody, 'Bir yıl sonra bunu birlikte okuyalım.');
        expect(find.byKey(const ValueKey('capsule-mine')), findsOneWidget);
        expect(find.textContaining('gün kaldı'), findsOneWidget);
        // The body is not on the screen again: sealed means sealed.
        expect(find.textContaining('birlikte okuyalım'), findsNothing);
        await preview(tester, 'capsule-sealed-${theme.name}');
        await reveal(tester, find.byKey(const ValueKey('capsule-delete')));
        await tester.tap(find.byKey(const ValueKey('capsule-delete')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(find.text('Kapsül silinsin mi?'), findsOneWidget);
        await tester.tap(find.text('Kapsülü sil').last);
        await tester.pump(const Duration(milliseconds: 300));
        await tester.pump(const Duration(milliseconds: 300));
        expect(repo.deleted, isTrue);
        expect(find.byKey(const ValueKey('capsule-mine')), findsNothing);
        expect(tester.takeException(), isNull);
      });

      testWidgets('capsule: the day comes, both can be opened', (tester) async {
        final repo = _FakeCapsules()
          ..mine = const CapsuleInfo(
            id: 'm1',
            opensOn: null,
            hasPhoto: false,
            ready: true,
            daysLeft: 0,
          )
          ..partner = const CapsuleInfo(
            id: 'p1',
            opensOn: null,
            hasPhoto: true,
            ready: true,
            daysLeft: 0,
          );
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              capsuleRepositoryProvider.overrideWithValue(repo),
            ],
            child: const CapsuleScreen(),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.byKey(const ValueKey('capsule-open-mine')), findsOneWidget);
        expect(
          find.byKey(const ValueKey('capsule-open-partner')),
          findsOneWidget,
        );
        await preview(tester, 'capsule-ready-${theme.name}');
        await tester.tap(find.byKey(const ValueKey('capsule-open-mine')));
        await tester.pump(const Duration(milliseconds: 200));
        expect(repo.opened, ['m1']);
        expect(repo.openTitle, 'Zaman kapsülü');
        expect(tester.takeException(), isNull);
      });

      testWidgets('year: cards, a share that carries only figures', (
        tester,
      ) async {
        final sharer = _FakeSharer();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await PlayKit().overrides(),
              yearRepositoryProvider.overrideWithValue(_FakeYear()),
              yearSharerProvider.overrideWithValue(sharer),
            ],
            child: const YearScreen(preview: true),
          ),
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        expect(find.text('Bizim 2026'), findsOneWidget);
        expect(find.text('2026'), findsOneWidget);
        expect(find.text('Birlikte 497 gün'), findsOneWidget);
        await preview(tester, 'year-cover-${theme.name}');
        await tester.drag(
          find.byKey(const ValueKey('year-pages')),
          const Offset(-500, 0),
        );
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('1.284'), findsOneWidget);
        await preview(tester, 'year-answers-${theme.name}');
        await reveal(tester, find.byKey(const ValueKey('year-share')));
        await tester.tap(find.byKey(const ValueKey('year-share')));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 400)),
        );
        await tester.pump(const Duration(milliseconds: 100));
        expect(sharer.png, isNotNull);
        expect(sharer.png!.length, greaterThan(1000));
        expect(sharer.text, 'Atcha HS ile bizim yılımız');
        expect(tester.takeException(), isNull);
      });
    });
  }
}

class _FakeCapsules implements CapsuleRepository {
  CapsuleInfo? mine;
  CapsuleInfo? partner;
  String? sealedBody;
  bool deleted = false;
  final opened = <String>[];
  String? openTitle;

  CapsuleState _state({String? openedId}) => CapsuleState(
    today: DateTime(2026, 10, 14),
    mine: mine,
    partner: partner,
    openedId: openedId,
  );

  @override
  Future<CapsuleState> state() async => _state();

  @override
  Future<CapsuleState> seal({
    required String coupleId,
    required String body,
    required DateTime opensOn,
    ProcessedPhoto? photo,
  }) async {
    sealedBody = body;
    mine = CapsuleInfo(
      id: 'm1',
      opensOn: opensOn,
      hasPhoto: photo != null,
      ready: false,
      daysLeft: 365,
    );
    return _state();
  }

  @override
  Future<CapsuleState> delete(String id) async {
    deleted = true;
    mine = null;
    return _state();
  }

  @override
  Future<CapsuleState> open(String id, String memoryTitle) async {
    opened.add(id);
    openTitle = memoryTitle;
    return _state();
  }
}

class _FakeYear implements YearRepository {
  @override
  Future<YearInReview> load({bool preview = false}) async =>
      YearInReview.fromJson(const {
        'visible': true,
        'preview': true,
        'year': 2026,
        'days_together': 497,
        'days_this_year': 287,
        'answers': 1284,
        'answers_mine': 640,
        'rounds': 211,
        'top_games': [
          {
            'game': 'who_more',
            'n': 18,
            'title': {'tr': 'Hangimiz?'},
          },
        ],
        'weekly_games': 3,
        'memories': 14,
        'photos': 31,
        'active_days': 190,
        'best_streak': 23,
        'busiest_weekday': 6,
        'busiest_month': 9,
      });
}

class _FakeSharer implements YearSharer {
  Uint8List? png;
  String? text;

  @override
  Future<void> sharePng(
    String fileName,
    Uint8List png,
    String text, {
    Rect? origin,
  }) async {
    this.png = png;
    this.text = text;
  }
}
