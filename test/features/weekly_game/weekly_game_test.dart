import 'package:atcha/design/design.dart';
import 'package:atcha/features/duel/duel_data.dart';
import 'package:atcha/features/weekly_game/weekly_game_data.dart';
import 'package:atcha/features/weekly_game/weekly_game_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'weekly_fakes.dart';

/// Lets the pictures on screen finish decoding, and writes the screen to
/// `$ATOLYE_SHOTS/weekly-<name>.png` when that variable names a folder, so a
/// person can look at it (see `weekly_golden_test.dart` for the goldens).
Future<void> preview(WidgetTester tester, String name) async {
  await settleImages(tester);
  await boardShot(tester, 'weekly-$name');
}

/// Brings [f] on screen: scrolls down, then up, until a lazily built row is
/// in the tree, then to where a finger could reach it.
Future<void> reveal(WidgetTester tester, Finder f) async {
  for (final dy in [-300.0, 300.0]) {
    for (var i = 0; i < 12 && f.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, dy));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
  if (f.evaluate().isNotEmpty && f.hitTestable().evaluate().isEmpty) {
    await tester.ensureVisible(f);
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
      final repo = FakeWeekly(WeeklyKind.ranking)
        ..mine = [for (var i = 1; i <= 10; i++) weeklyItemId(i)]
        ..partner = [for (var i = 10; i >= 1; i--) weeklyItemId(i)];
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
        FakeWeekly repo, {
        AtchaDevice device = AtchaDevice.standard,
        double textScale = 1,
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
          textScale: textScale,
          variant: theme,
          captureBoundary: true,
        );
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
      }

      testWidgets('Sıralama: order, seal, wait, reveal', (tester) async {
        final repo = FakeWeekly(WeeklyKind.ranking);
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

      testWidgets('Sıralama: the arrows move a line; your order is sent', (
        tester,
      ) async {
        final repo = FakeWeekly(WeeklyKind.ranking);
        await pumpGame(
          tester,
          repo,
          device: AtchaDevice.standard.withHeight(1500),
        );
        // The first line goes down one, the last goes up one.
        await tester.tap(find.bySemanticsLabel('Aşağı taşı').first);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.bySemanticsLabel('Yukarı taşı').last);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(find.byKey(const ValueKey('rank-confirm')));
        await tester.pump(const Duration(milliseconds: 100));
        expect(repo.submitted.single.$2, [
          for (final i in [2, 1, 3, 4, 5, 6, 7, 8, 10, 9]) weeklyItemId(i),
        ]);
        expect(find.byKey(const ValueKey('weekly-waiting')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('Sıralama at 2x text on a compact phone: the arrows go '
          'under the name', (tester) async {
        final repo = FakeWeekly(WeeklyKind.ranking);
        await pumpGame(tester, repo, device: AtchaDevice.small, textScale: 2);
        expect(find.byKey(const ValueKey('rank-i01')), findsOneWidget);
        // Kazablanka is on one line (it would break inside the word between
        // the coin and two arrows).
        final name = tester.getSize(find.text('Kazablanka'));
        expect(name.height, lessThan(60));
        expect(tester.takeException(), isNull);
      });

      testWidgets('Sıralama fits a compact phone', (tester) async {
        final repo = FakeWeekly(WeeklyKind.ranking);
        await pumpGame(tester, repo, device: AtchaDevice.small);
        await reveal(tester, find.byKey(const ValueKey('rank-confirm')));
        expect(find.byKey(const ValueKey('rank-confirm')), findsOneWidget);
        await preview(tester, 'ranking-board-compact-${theme.name}');
        repo
          ..mine = [for (var i = 1; i <= 10; i++) weeklyItemId(i)]
          ..partner = [for (var i = 10; i >= 1; i--) weeklyItemId(i)];
        await pumpGame(tester, repo, device: AtchaDevice.small);
        expect(
          find.byKey(const ValueKey('weekly-ranking-result')),
          findsOneWidget,
        );
        await preview(tester, 'ranking-result-compact-${theme.name}');
        expect(tester.takeException(), isNull);
      });

      testWidgets('Açık Artırma: budget, five picks, vote', (tester) async {
        final repo = FakeWeekly(WeeklyKind.auction)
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
        // The vote lands, then the section changes over.
        await tester.pump(const Duration(milliseconds: 100));
        await tester.pump(const Duration(milliseconds: 300));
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
    final repo = FakeWeekly(WeeklyKind.ranking);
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
