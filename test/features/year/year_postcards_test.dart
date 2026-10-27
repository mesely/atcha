import 'package:atcha/app/router.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/year/year_data.dart';
import 'package:atcha/features/year/year_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump.dart';
import '../monthly_review/fake_review_repository.dart';
import '../monthly_review/review_harness.dart';

class _FakeYear implements YearRepository {
  @override
  Future<YearInReview> load({bool preview = false}) async => const YearInReview(
    visible: true,
    year: 2026,
    daysTogether: 400,
    daysThisYear: 300,
    answers: 120,
    answersMine: 60,
    rounds: 12,
    memories: 4,
    photos: 6,
    activeDays: 80,
    bestStreak: 9,
  );
}

MonthlyCard card(int year, int month) => MonthlyCard(
  id: 'c$year$month',
  month: DateTime.utc(year, month),
  scene: 'lying',
  seal: SealLevel.full,
  words: const [CardWord(mine: true, text: 'Yoğun')],
);

void main() {
  Future<void> pump(WidgetTester tester, List<MonthlyCard> cards) async {
    final router = GoRouter(
      initialLocation: Routes.year,
      routes: [
        GoRoute(path: Routes.year, builder: (_, _) => const YearScreen()),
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
        overrides: [
          ...await reviewOverrides(
            repo: FakeMonthlyReviewRepository()..cardList = cards,
          ),
          yearRepositoryProvider.overrideWithValue(_FakeYear()),
        ],
        child: Router.withConfig(config: router),
      ),
      device: AtchaDevice.standard.withHeight(2000, name: 'tall'),
    );
    await settle(tester);
  }

  testWidgets('the year of cards: only this year\'s postcards, in order, '
      'under the figures', (tester) async {
    await pump(tester, [card(2026, 10), card(2026, 9), card(2025, 12)]);
    expect(find.byKey(const ValueKey('year-postcards')), findsOneWidget);
    expect(find.text('Yılın kartpostalları'), findsOneWidget);
    expect(find.textContaining('EYLÜL KARTPOSTALI'), findsOneWidget);
    expect(find.textContaining('EKİM KARTPOSTALI'), findsOneWidget);
    expect(find.textContaining('ARALIK KARTPOSTALI'), findsNothing);
    expect(
      tester.getTopLeft(find.textContaining('EYLÜL')).dy,
      lessThan(tester.getTopLeft(find.textContaining('EKİM')).dy + 1),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('no postcards: nothing is drawn, no empty slot', (tester) async {
    await pump(tester, const []);
    expect(find.byKey(const ValueKey('year-postcards')), findsNothing);
    expect(find.text('Yılın kartpostalları'), findsNothing);
  });
}
