import 'package:atcha/app/router.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/presentation/deck_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump.dart';
import 'fake_review_repository.dart';
import 'mementos_test.dart' show card;
import 'review_harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  Future<GoRouter> pump(
    WidgetTester tester,
    List<MonthlyCard> cards, {
    AtchaDevice? device,
    double textScale = 1,
  }) async {
    final router = GoRouter(
      initialLocation: Routes.postcards,
      routes: [
        GoRoute(
          path: Routes.postcards,
          builder: (_, _) => const PostcardDeckScreen(),
        ),
        GoRoute(
          path: Routes.mementos,
          builder: (_, _) => const Text('Hatıralarımız'),
        ),
        GoRoute(
          path: '/us/cards/:month',
          builder: (_, s) => Text('card ${s.pathParameters['month']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: await reviewOverrides(
          repo: FakeMonthlyReviewRepository()..cardList = cards,
        ),
        child: Router.withConfig(config: router),
      ),
      device: device ?? AtchaDevice.standard,
      textScale: textScale,
    );
    await settle(tester);
    return router;
  }

  testWidgets('a stack, the newest on top, the earlier ones peeking from '
      'under it', (tester) async {
    await pump(tester, [card(10), card(9), card(8)]);
    final newest = tester.getTopLeft(key('deck-2026-10')).dy;
    final older = tester.getTopLeft(key('deck-2026-09')).dy;
    final oldest = tester.getTopLeft(key('deck-2026-08')).dy;
    expect(older - newest, closeTo(110, 1));
    expect(oldest - older, closeTo(110, 1));
    expect(find.textContaining('Her ayın bir sahnesi'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('tapping a card opens that month\'s postcard', (tester) async {
    final router = await pump(tester, [card(10), card(9)]);
    await tester.tapAt(
      tester.getTopLeft(key('deck-2026-10')) + const Offset(60, 60),
    );
    await settle(tester);
    expect(router.state.uri.path, '/us/cards/2026-10');
  });

  testWidgets('no postcards: a calm line, no empty stack', (tester) async {
    await pump(tester, const []);
    expect(find.textContaining('burada üst üste birikecek'), findsOneWidget);
    expect(key('deck-2026-10'), findsNothing);
  });

  testWidgets('the corner button leads to Hatıralarımız', (tester) async {
    final router = await pump(tester, [card(10)]);
    await tester.tap(key('deck-mementos'));
    await settle(tester);
    expect(router.state.uri.path, Routes.mementos);
  });

  testWidgets('small phone, large text: nothing overflows', (tester) async {
    await pump(
      tester,
      [card(10), card(9), card(8), card(7)],
      device: AtchaDevice.small,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });
}
