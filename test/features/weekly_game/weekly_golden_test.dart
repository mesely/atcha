@Tags(['golden'])
library;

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

/// The weekly games in the Atölye language (no frame of the board: they are
/// built from the same pieces as `answer`, `reveal`, `bugun-waiting` and
/// `sonuc`). Goldens: `goldens/weekly_<name>_<look>.png`.
void main() {
  Future<void> golden(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/weekly_$name.png'),
  ).whenComplete(() => debugDisableShadows = true);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  Future<void> pumpGame(
    WidgetTester tester,
    FakeWeekly repo, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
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
      variant: variant,
      forGolden: true,
    );
    await settle(tester);
  }

  Future<void> shot(WidgetTester tester, String name, String board) async {
    expect(tester.takeException(), isNull);
    await boardShot(tester, board);
    await golden(name);
  }

  List<String> ids(Iterable<int> n) => [for (final i in n) weeklyItemId(i)];
  final tall = AtchaDevice.standard.withHeight(1500);

  for (final (variant, look) in [
    (AtchaThemeVariant.red, ''),
    (AtchaThemeVariant.yellow, '_sun'),
  ]) {
    testWidgets('Sıralama: the list on a taped paper$look', (tester) async {
      await pumpGame(
        tester,
        FakeWeekly(WeeklyKind.ranking)
          ..partner = ids([for (var i = 10; i >= 1; i--) i]),
        variant: variant,
        device: tall,
      );
      await shot(tester, 'ranking_board$look', 'weekly_ranking_board$look');
    });

    testWidgets('Sıralama: the answer is sealed$look', (tester) async {
      await pumpGame(
        tester,
        FakeWeekly(WeeklyKind.ranking)
          ..mine = ids(List.generate(10, (i) => i + 1)),
        variant: variant,
      );
      await shot(tester, 'ranking_waiting$look', 'weekly_ranking_waiting$look');
    });

    testWidgets('Sıralama: where you met the real order$look', (tester) async {
      await pumpGame(
        tester,
        FakeWeekly(WeeklyKind.ranking)
          ..mine = ids([1, 2, 3, 5, 4, 6, 7, 8, 10, 9])
          ..partner = ids([for (var i = 10; i >= 1; i--) i]),
        variant: variant,
        device: tall,
      );
      await shot(tester, 'ranking_result$look', 'weekly_ranking_result$look');
    });

    testWidgets('Açık Artırma: budget, five picks$look', (tester) async {
      await pumpGame(
        tester,
        FakeWeekly(WeeklyKind.auction)..partner = ids([1, 2, 3, 4, 5]),
        variant: variant,
        device: tall,
      );
      for (final id in ['i05', 'i10', 'i01']) {
        await tester.tap(find.byKey(ValueKey('auction-$id')));
        await tester.pump();
      }
      await settle(tester);
      await shot(tester, 'auction_board$look', 'weekly_auction_board$look');
    });

    testWidgets('Açık Artırma: two rosters and the vote$look', (tester) async {
      await pumpGame(
        tester,
        FakeWeekly(WeeklyKind.auction)
          ..mine = ids([5, 10, 1, 6, 2])
          ..partner = ids([1, 2, 3, 4, 5]),
        variant: variant,
        device: tall,
      );
      await shot(tester, 'auction_result$look', 'weekly_auction_result$look');
    });

    testWidgets('Açık Artırma: the verdict$look', (tester) async {
      await pumpGame(
        tester,
        FakeWeekly(WeeklyKind.auction)
          ..mine = ids([5, 10, 1, 6, 2])
          ..partner = ids([1, 2, 3, 4, 5])
          ..myVote = 'u-hilal'
          ..partnerVote = 'u-hilal',
        variant: variant,
        device: tall,
      );
      await shot(tester, 'auction_verdict$look', 'weekly_auction_verdict$look');
    });

    testWidgets('the card on Keşfet$look', (tester) async {
      final repo = FakeWeekly(WeeklyKind.ranking);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            weeklyGameRepositoryProvider.overrideWithValue(repo),
            weeklyGameProvider.overrideWith((ref) => repo.current()),
          ],
          child: const Scaffold(
            backgroundColor: Colors.transparent,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 40, 24, 0),
                child: WeeklyGameEntry(),
              ),
            ),
          ),
        ),
        variant: variant,
        forGolden: true,
      );
      await settle(tester);
      await shot(tester, 'entry$look', 'weekly_entry$look');
    });
  }

  testWidgets('Sıralama on a compact phone at 2x text', (tester) async {
    await pumpGame(
      tester,
      FakeWeekly(WeeklyKind.ranking),
      device: AtchaDevice.small.withHeight(1700),
      textScale: 2,
    );
    await shot(tester, 'ranking_board_text2x', 'weekly_ranking_board_2x');
  });
}
