import 'package:atcha/features/board/board_entry.dart';
import 'package:atcha/features/settings/data/intimate_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Atchapoly on Keşfet: always there; it opens the game when both partners
/// opened the intimate pack, else it says what is missing and leads there.
void main() {
  Future<void> pumpEntry(WidgetTester tester, IntimateState st) async {
    await pumpScreen(
      tester,
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          ...await PlayKit().overrides(),
          intimateStateProvider.overrideWith((ref) async => st),
        ],
        child: const Scaffold(
          body: SingleChildScrollView(
            child: Padding(padding: EdgeInsets.all(16), child: BoardEntry()),
          ),
        ),
      ),
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('both opened: the game', (tester) async {
    await pumpEntry(tester, const IntimateState(mine: true, mutual: true));
    expect(find.byKey(const ValueKey('board-entry')), findsOneWidget);
    expect(find.text('Atchapoly'), findsOneWidget);
    expect(find.byKey(const ValueKey('board-entry-locked')), findsNothing);
  });

  for (final mine in [false, true]) {
    testWidgets('not both (mine: $mine): a card that explains', (tester) async {
      await pumpEntry(tester, IntimateState(mine: mine, mutual: false));
      expect(find.byKey(const ValueKey('board-entry-locked')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('board-entry-locked')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Ayarlara git'), findsOneWidget);
      expect(find.textContaining('Yakınlık paketi'), findsWidgets);
    });
  }
}
