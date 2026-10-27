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

  group('Biz says what happened between the two of you', () {
    testWidgets('a couple with nothing yet: no zeros, no empty slots, just '
        'when the ritual comes round', (tester) async {
      await pumpBiz(tester);
      expect(key('biz-month'), findsOneWidget);
      expect(
        find.text(
          'Her ayın son günlerinde birlikte dönüp bakabilirsiniz',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('0'), findsNothing);
      expect(find.textContaining('%'), findsNothing);
      expect(find.text('Kartpostallarımız'), findsNothing);
      // The collection is always reachable.
      await tester.scrollUntilVisible(
        key('biz-mementos'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Hatıralarımız'), findsOneWidget);
    });

    testWidgets('a sealed postcard: its seal, its words, and the shelf', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository(windowOpen: false)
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
      await pumpBiz(tester, reviews: repo);
      expect(
        find.text('Ekim kartpostalınız hazır', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Yoğun & Tatlı'), findsWidgets);
      await tester.scrollUntilVisible(
        key('biz-postcards'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Kartpostallarımız'), findsOneWidget);
    });

    testWidgets('half sealed and still open say so without any pressure', (
      tester,
    ) async {
      final half = FakeMonthlyReviewRepository(windowOpen: false)
        ..cardList = [card(10, seal: SealLevel.half)];
      await pumpBiz(tester, reviews: half);
      expect(
        find.text('Mühür, ikiniz de konuştuğunuzda tamamlanır.'),
        findsOneWidget,
      );
      final open = FakeMonthlyReviewRepository(windowOpen: false)
        ..cardList = [card(10, seal: SealLevel.none)];
      await pumpBiz(tester, reviews: open);
      await tester.pump(const Duration(milliseconds: 300));
      expect(
        find.text('Ekim kartpostalınız açıldı', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('an old postcard is in the shelf, not on the month card', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository(windowOpen: false)
        ..cardList = [card(7)];
      await pumpBiz(tester, reviews: repo);
      expect(
        find.text('Temmuz kartpostalınız hazır', findRichText: true),
        findsNothing,
      );
      expect(
        find.text(
          'Her ayın son günlerinde birlikte dönüp bakabilirsiniz',
          findRichText: true,
        ),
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
      expect(
        find.text('Cevaplarınız kapalı zarfta', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text('Hilal de bitirince birlikte açarsınız.'),
        findsOneWidget,
      );
      expect(find.text('Başlayalım'), findsNothing);
    });
  });
}
