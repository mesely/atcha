import 'package:atcha/app/router.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_us_repository.dart';
import '../monthly_review/fake_review_repository.dart';
import '../monthly_review/review_harness.dart';
import 'us_test_harness.dart';

MonthlyCard card(
  int month, {
  SealLevel seal = SealLevel.full,
  List<CardWord> words = const [],
}) => MonthlyCard(
  id: 'c$month',
  month: DateTime.utc(2026, month),
  scene: 'lying',
  seal: seal,
  words: words,
);

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  Future<void> pumpBiz(
    WidgetTester tester, {
    FakeMonthlyReviewRepository? reviews,
    DateTime? now,
    Widget child = const UsScreen(),
  }) async => pumpUs(
    tester,
    overrides: usOverrides(
      session: UsFixtures.richSession(),
      repository: FakeUsRepository(),
      prefs: await testPrefs(),
      now: now,
      reviews: reviews ?? FakeMonthlyReviewRepository(windowOpen: false),
    ),
    child: child,
  );

  group('outside the month\'s end there is no month card', () {
    testWidgets('a couple with nothing yet: no card, no promise of one; the '
        'week leads under the two of you', (tester) async {
      await pumpBiz(tester);
      expect(key('biz-month'), findsNothing);
      expect(find.text('Bu ay'), findsNothing);
      expect(
        find.textContaining('dönüp bak', findRichText: true),
        findsNothing,
      );
      expect(find.text('0'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      expect(find.text('Kartpostallarımız'), findsNothing);
      // "Bu hafta biz" takes the place: right under the hero, before
      // Yaklaşan.
      expect(key('biz-week'), findsOneWidget);
      final week = tester.getTopLeft(key('biz-week')).dy;
      expect(week, lessThan(tester.getTopLeft(find.text('Yaklaşan')).dy));
      expect(week, greaterThan(tester.getBottomLeft(key('biz-day-count')).dy));
      // The collection is always reachable.
      await tester.scrollUntilVisible(
        key('biz-mementos'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Hatıralarımız'), findsOneWidget);
    });

    testWidgets('a postcard of this month lives in the shelf, not on a card', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository(windowOpen: false)
        ..cardList = [card(10), card(9)];
      await pumpBiz(tester, reviews: repo);
      expect(key('biz-month'), findsNothing);
      expect(
        find.text('Ekim kartpostalınız hazır', findRichText: true),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        key('biz-postcards'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Kartpostallarımız'), findsOneWidget);
    });

    testWidgets('the middle of the next month: still no card', (tester) async {
      await pumpBiz(tester, now: DateTime.utc(2026, 11, 14, 9));
      expect(key('biz-month'), findsNothing);
      expect(key('biz-week'), findsOneWidget);
    });
  });

  group('at the month\'s end the card leads', () {
    testWidgets('a sealed postcard: its seal, its words, above the week', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..plan = testPlan
        ..meDone = true
        ..cardList = [
          card(
            10,
            words: const [
              CardWord(mine: true, text: 'Yoğun'),
              CardWord(mine: false, text: 'Tatlı'),
            ],
          ),
          card(9),
        ];
      await pumpBiz(tester, reviews: repo, now: windowNow);
      expect(
        find.text('Ekim kartpostalınız hazır', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Yoğun & Tatlı'), findsWidgets);
      expect(
        tester.getTopLeft(key('biz-month')).dy,
        lessThan(tester.getTopLeft(key('biz-week')).dy),
      );
    });

    testWidgets('half sealed and still open say so without any pressure', (
      tester,
    ) async {
      final half = FakeMonthlyReviewRepository()
        ..plan = testPlan
        ..meDone = true
        ..cardList = [card(10, seal: SealLevel.half)];
      await pumpBiz(tester, reviews: half, now: windowNow);
      expect(
        find.text('İkiniz de konuştuğunuzda kartpostal tamamlanır.'),
        findsOneWidget,
      );
      final open = FakeMonthlyReviewRepository()
        ..plan = testPlan
        ..meDone = true
        ..cardList = [card(10, seal: SealLevel.none)];
      await pumpBiz(tester, reviews: open, now: windowNow);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('Ekim kartpostalınız açıldı', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('the two quiet days after the month keep it, quietly', (
      tester,
    ) async {
      await pumpBiz(tester, now: DateTime.utc(2026, 11, 1, 9));
      expect(key('biz-month'), findsOneWidget);
      expect(
        find.textContaining('biraz daha vaktiniz var', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('inside the window', () {
    testWidgets('the month card invites, and begins the review', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: Routes.us,
        routes: [
          GoRoute(path: Routes.us, builder: (_, _) => const UsScreen()),
          GoRoute(
            path: '/monthly/:month',
            builder: (_, s) => Text('review ${s.pathParameters['month']}'),
          ),
        ],
      );
      addTearDown(router.dispose);
      await pumpBiz(
        tester,
        now: windowNow,
        child: Router.withConfig(config: router),
      );
      expect(
        find.text('Ekim nasıl geçti?', findRichText: true),
        findsOneWidget,
      );
      // The paper itself is the way in (one tap, no button to look for).
      await tester.tap(key('biz-month'));
      await tester.pumpAndSettle();
      expect(find.text('review 2026-10'), findsOneWidget);
    });

    testWidgets('while your answers are in the envelope: said with the '
        "partner's name, no action asked", (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true;
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
      }
      await pumpBiz(tester, reviews: repo, now: windowNow);
      expect(find.text('Sen bitirdin', findRichText: true), findsOneWidget);
      expect(
        find.text('Hilal de bitirince birlikte açarsınız.'),
        findsOneWidget,
      );
      expect(find.text('Başlayalım'), findsNothing);
    });
  });
}
