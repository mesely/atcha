import 'package:atcha/app/router.dart';
import 'package:atcha/features/board/board_entry.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump.dart';

/// Atchapoly's quiet row (in Biz): there for every couple, one tap into the
/// board.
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
}
