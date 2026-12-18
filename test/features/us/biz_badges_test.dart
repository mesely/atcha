import 'package:atcha/app/router.dart';
import 'package:atcha/features/board/board_data.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_us_repository.dart';
import '../../fakes/play_showcase.dart';
import 'us_test_harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

/// Biz's badges: one per topic the two of you began, a quiet look at how far
/// you came, never a way into a game. And Atchapoly, as one quiet row.
void main() {
  late GoRouter router;
  late List<String> visited;

  Future<void> pumpBiz(
    WidgetTester tester, {
    Map<String, int> together = const {},
    bool board = false,
  }) async {
    visited = [];
    router = GoRouter(
      initialLocation: Routes.us,
      routes: [
        GoRoute(path: Routes.us, builder: (_, _) => const UsScreen()),
        GoRoute(
          path: '/:rest(.*)',
          builder: (_, s) {
            visited.add(s.uri.toString());
            return Text('away ${s.uri}');
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpUs(
      tester,
      overrides: [
        boardAllowedProvider.overrideWith((ref) async => board),
        ...usOverrides(
          session: UsFixtures.richSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
          packs: FakePackCatalogRepository(catalog: PlayShowcase.packCatalog())
            ..together = together,
        ),
      ],
      child: Router.withConfig(config: router),
    );
  }

  Future<void> scrollTo(WidgetTester tester, String k) async {
    await tester.scrollUntilVisible(
      key(k),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Clear of the bar and the bottom edge, so a tap lands.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -160));
    await tester.pumpAndSettle();
  }

  testWidgets('a badge for every topic you began, none for the rest', (
    tester,
  ) async {
    await pumpBiz(tester, together: const {'romantik': 22, 'derin': 9});
    await scrollTo(tester, 'biz-badges');
    expect(find.text('Rozetlerimiz'), findsOneWidget);
    expect(find.text('2 rozet'), findsOneWidget);
    expect(key('biz-badge-romantik'), findsOneWidget);
    expect(key('biz-badge-derin'), findsOneWidget);
    expect(key('biz-badge-eglenceli'), findsNothing);
    expect(key('biz-badge-gunluk'), findsNothing);
    // The deeper bond comes first.
    expect(
      tester.getTopLeft(key('biz-badge-romantik')).dx,
      lessThan(tester.getTopLeft(key('biz-badge-derin')).dx),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tap tells the topic and its stage, and opens no game', (
    tester,
  ) async {
    await pumpBiz(tester, together: const {'romantik': 22});
    await scrollTo(tester, 'biz-badge-romantik');
    await tester.tap(key('biz-badge-romantik'));
    await tester.pumpAndSettle();
    expect(key('biz-badge-sheet'), findsOneWidget);
    expect(
      find.descendant(
        of: key('biz-badge-sheet'),
        matching: find.text('Romantik'),
      ),
      findsOneWidget,
    );
    expect(
      find.text('Bu konuda 22 soruyu birlikte cevapladınız.'),
      findsOneWidget,
    );
    expect(find.textContaining('aşaması'), findsWidgets);
    // Nothing to play from here.
    expect(find.text('Hemen oyna'), findsNothing);
    await tester.tap(key('biz-badge-close'));
    await tester.pumpAndSettle();
    expect(key('biz-badge-sheet'), findsNothing);
    expect(visited, isEmpty);
    expect(
      router.routerDelegate.currentConfiguration.uri.toString(),
      Routes.us,
    );
  });

  testWidgets('no topic begun yet: no shelf at all', (tester) async {
    await pumpBiz(tester);
    await scrollTo(tester, 'biz-calendar');
    expect(key('biz-badges'), findsNothing);
    expect(find.text('Rozetlerimiz'), findsNothing);
  });

  testWidgets('Atchapoly is a quiet row in Biz that opens the board', (
    tester,
  ) async {
    await pumpBiz(tester, board: true);
    await scrollTo(tester, 'board-entry');
    expect(find.text('Atchapoly'), findsOneWidget);
    await tester.tap(key('board-entry'));
    await tester.pumpAndSettle();
    expect(visited, [Routes.board]);
  });

  testWidgets('Atchapoly is nowhere for a couple off the list', (tester) async {
    await pumpBiz(tester);
    await scrollTo(tester, 'biz-calendar');
    expect(key('board-entry'), findsNothing);
    expect(find.text('Atchapoly'), findsNothing);
  });
}
