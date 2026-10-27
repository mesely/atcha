import 'package:atcha/app/router.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/domain/small_gesture.dart';
import 'package:atcha/features/monthly_review/presentation/small_gesture_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump.dart';
import 'fake_review_repository.dart';
import 'review_harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

MonthlyCard cardOf(
  int month, {
  List<CardPromise> promises = const [],
  List<CardWord> words = const [],
}) => MonthlyCard(
  id: 'c$month',
  month: DateTime.utc(2026, month),
  scene: 'lying',
  seal: SealLevel.full,
  promises: promises,
  words: words,
);

const wish = CardPromise(
  mine: false,
  key: 'opn_12',
  text: 'Cumartesi sabahı birlikte kahvaltıya çıkalım.',
);
const offer = CardPromise(
  mine: false,
  key: 'opn_13',
  text: 'Alışveriş listesini ben tutayım.',
);
const mineWish = CardPromise(
  mine: true,
  key: 'opn_12',
  text: 'Benim isteğim, senin değil.',
);

/// 3 November 2026: the month after October's review.
final november = DateTime.utc(2026, 11, 3, 9);

void main() {
  group('what becomes an idea', () {
    test('only what the partner wrote, on last month\'s card', () {
      final today = DateTime.utc(2026, 11, 3);
      final ideas = gestureIdeas([
        cardOf(10, promises: const [mineWish, wish, offer]),
      ], today);
      expect([for (final i in ideas) i.key], ['opn_12', 'opn_13']);
      expect(ideas.first.text, wish.text);
      expect(ideas.first.isWish, isTrue);
      expect(ideas.last.isWish, isFalse);
      expect(ideas.map((i) => i.text), isNot(contains(mineWish.text)));
    });

    test(
      'never from answers or words: a card with only words gives nothing',
      () {
        final today = DateTime.utc(2026, 11, 3);
        expect(
          gestureIdeas([
            cardOf(
              10,
              words: const [
                CardWord(mine: false, text: 'müzik'),
                CardWord(mine: true, text: 'Yoğun'),
              ],
            ),
          ], today),
          isEmpty,
        );
      },
    );

    test('the wish is for the month after: not this month, not older ones', () {
      final card = cardOf(10, promises: const [wish]);
      expect(gestureIdeas([card], DateTime.utc(2026, 10, 30)), isEmpty);
      expect(gestureIdeas([card], DateTime.utc(2026, 11, 30)), hasLength(1));
      expect(gestureIdeas([card], DateTime.utc(2026, 12)), isEmpty);
      expect(gestureIdeas([card], DateTime.utc(2027, 11, 3)), isEmpty);
    });

    test('a blank line is not an idea', () {
      const blank = CardPromise(mine: false, key: 'opn_12', text: '   ');
      expect(
        gestureIdeas([
          cardOf(10, promises: [blank]),
        ], DateTime.utc(2026, 11, 3)),
        isEmpty,
      );
    });
  });

  group('the page and the line on Today', () {
    Future<GoRouter> pump(
      WidgetTester tester,
      FakeMonthlyReviewRepository repo, {
      Map<String, Object> prefs = const {},
    }) async {
      final router = GoRouter(
        initialLocation: '/host',
        routes: [
          GoRoute(
            path: '/host',
            builder: (_, _) => const Scaffold(
              body: SafeArea(
                child: Column(children: [SmallGestureTodayLine()]),
              ),
            ),
          ),
          GoRoute(
            path: Routes.jest,
            builder: (_, _) => const SmallGestureScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: await reviewOverrides(
            repo: repo,
            now: november,
            prefs: prefs,
          ),
          child: Router.withConfig(config: router),
        ),
      );
      await settle(tester);
      return router;
    }

    testWidgets('no request, no line: Today draws nothing', (tester) async {
      await pump(tester, FakeMonthlyReviewRepository());
      expect(key('small-gesture-line'), findsNothing);
      expect(find.text('Küçük bir jest'), findsNothing);
    });

    testWidgets('a card without the partner\'s words draws nothing either', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          cardOf(10, promises: const [mineWish]),
        ];
      await pump(tester, repo);
      expect(key('small-gesture-line'), findsNothing);
    });

    testWidgets('the partner\'s own words, in their own words, and nothing '
        'else', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          cardOf(10, promises: const [wish]),
        ];
      final router = await pump(tester, repo);
      expect(key('small-gesture-line'), findsOneWidget);
      await tester.tap(key('small-gesture-line'));
      await settle(tester);
      expect(router.state.uri.path, Routes.jest);
      expect(find.text('“${wish.text}”'), findsOneWidget);
      expect(find.text('İSTERSENİZ'), findsOneWidget);
      expect(find.text('Yaptım'), findsOneWidget);
      expect(find.text('Bugün olmasın'), findsOneWidget);
      // One idea: there is no "another" to offer.
      expect(key('jest-other'), findsNothing);
      expect(find.textContaining('Hilal'), findsOneWidget);
    });

    testWidgets('"Başka bir fikir" moves to the partner\'s other line', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          cardOf(10, promises: const [wish, offer]),
        ];
      await pump(tester, repo);
      await tester.tap(key('small-gesture-line'));
      await settle(tester);
      expect(find.text('“${wish.text}”'), findsOneWidget);
      await tester.tap(key('jest-other'));
      await settle(tester);
      expect(find.text('“${offer.text}”'), findsOneWidget);
      await tester.tap(key('jest-other'));
      await settle(tester);
      expect(find.text('“${wish.text}”'), findsOneWidget);
    });

    testWidgets('"Yaptım" is quiet, stays on this phone and clears the line', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          cardOf(10, promises: const [wish]),
        ];
      final router = await pump(tester, repo);
      final callsBefore = repo.calls.length;
      await tester.tap(key('small-gesture-line'));
      await settle(tester);
      await tester.tap(key('jest-done-button'));
      await settle(tester);
      expect(find.textContaining('bu kadar'), findsOneWidget);
      // Nothing was sent: only reads of the cards happened.
      expect(
        repo.calls.skip(callsBefore).where((c) => c != 'cards' && c != 'state'),
        isEmpty,
      );
      await tester.tap(key('jest-close'));
      await settle(tester);
      expect(router.state.uri.path, '/host');
      expect(key('small-gesture-line'), findsNothing);
    });

    testWidgets('"Bugün olmasın" puts it away for today only', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          cardOf(10, promises: const [wish]),
        ];
      final router = await pump(tester, repo);
      await tester.tap(key('small-gesture-line'));
      await settle(tester);
      await tester.tap(key('jest-not-today'));
      await settle(tester);
      expect(router.state.uri.path, '/host');
      expect(key('small-gesture-line'), findsNothing);
    });

    testWidgets('a done request stays done after a restart', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          cardOf(10, promises: const [wish]),
        ];
      await pump(
        tester,
        repo,
        prefs: {'small_gesture_done': '{"2026-10:opn_12":"2026-11-02"}'},
      );
      expect(key('small-gesture-line'), findsNothing);
    });

    testWidgets('the page with nothing to ask is calm and has a way out', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: Routes.jest,
        routes: [
          GoRoute(
            path: Routes.jest,
            builder: (_, _) => const SmallGestureScreen(),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: await reviewOverrides(
            repo: FakeMonthlyReviewRepository(),
            now: november,
          ),
          child: Router.withConfig(config: router),
        ),
      );
      await settle(tester);
      expect(key('jest-empty'), findsOneWidget);
      expect(key('jest-close'), findsOneWidget);
      expect(find.text('Yaptım'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });
}
