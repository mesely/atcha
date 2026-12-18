import 'package:atcha/app/router.dart';
import 'package:atcha/features/board/board_data.dart';
import 'package:atcha/features/board/board_entry.dart';
import 'package:atcha/features/board/board_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';
import 'board_fakes.dart';

/// Atchapoly's quiet row (in Biz), one tap into the board, and the route's
/// door, which opens only for the couple the server lets in.
void main() {
  testWidgets('one tap opens the board', (tester) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: Padding(padding: EdgeInsets.all(16), child: BoardEntry()),
          ),
        ),
        GoRoute(path: Routes.board, builder: (_, _) => const Text('the board')),
      ],
    );
    addTearDown(router.dispose);
    await pumpScreen(tester, Router.withConfig(config: router));
    expect(find.byKey(const ValueKey('board-entry')), findsOneWidget);
    expect(find.text('Atchapoly'), findsOneWidget);
    expect(find.text('Zarlı, kartlı bir masa oyunu'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('board-entry')));
    await tester.pumpAndSettle();
    expect(find.text('the board'), findsOneWidget);
  });

  for (final mayPlay in [true, false]) {
    testWidgets('a link to the board, ${mayPlay ? 'listed' : 'not listed'}', (
      tester,
    ) async {
      final repo = FakeBoard(mayPlay: mayPlay);
      final router = GoRouter(
        initialLocation: Routes.board,
        routes: [
          GoRoute(path: Routes.us, builder: (_, _) => const Text('biz')),
          GoRoute(path: Routes.board, builder: (_, _) => const BoardDoor()),
        ],
      );
      addTearDown(router.dispose);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await PlayKit().overrides(),
            boardRepositoryProvider.overrideWithValue(repo),
            boardSignalProvider.overrideWithValue(const NoBoardSignal()),
            boardContentProvider.overrideWith(
              (ref) async => loadBoardContent(),
            ),
          ],
          child: Router.withConfig(config: router),
        ),
      );
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(BoardScreen), mayPlay ? findsOneWidget : findsNothing);
      expect(find.text('biz'), mayPlay ? findsNothing : findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
