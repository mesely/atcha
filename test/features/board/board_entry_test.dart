import 'package:atcha/features/board/board_entry.dart';
import 'package:atcha/features/settings/data/intimate_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// Atchapoly on Keşfet: there for every couple, no intimate pack needed.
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

  testWidgets('every couple: one tap into the game', (tester) async {
    await pumpEntry(tester, const IntimateState(mine: false, mutual: false));
    expect(find.byKey(const ValueKey('board-entry')), findsOneWidget);
    expect(find.text('Atchapoly'), findsOneWidget);
  });
}
