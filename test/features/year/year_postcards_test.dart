import 'package:atcha/app/router.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/year/year_data.dart';
import 'package:atcha/features/year/year_screen.dart';
import 'package:atcha/features/year/yearbook_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump.dart';
import '../monthly_review/fake_review_repository.dart';
import '../monthly_review/review_harness.dart';

class _FakeYear implements YearRepository {
  _FakeYear({this.visible = true});

  final bool visible;

  @override
  Future<YearInReview> load({bool preview = false}) async => visible
      ? const YearInReview(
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
        )
      : const YearInReview(visible: false);
}

MonthlyCard card(int year, int month) => MonthlyCard(
  id: 'c$year$month',
  month: DateTime.utc(year, month),
  scene: 'lying',
  seal: SealLevel.full,
  words: const [CardWord(mine: true, text: 'Yoğun')],
);

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  Future<GoRouter> pump(
    WidgetTester tester,
    List<MonthlyCard> cards, {
    bool season = true,
    String start = Routes.year,
  }) async {
    final router = GoRouter(
      initialLocation: start,
      routes: [
        GoRoute(path: Routes.year, builder: (_, _) => const YearScreen()),
        GoRoute(
          path: '/us/year/book/:year',
          builder: (_, s) => YearbookPreviewScreen(
            year: int.tryParse(s.pathParameters['year'] ?? ''),
          ),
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
        overrides: [
          ...await reviewOverrides(
            repo: FakeMonthlyReviewRepository()..cardList = cards,
          ),
          yearRepositoryProvider.overrideWithValue(_FakeYear(visible: season)),
        ],
        child: Router.withConfig(config: router),
      ),
      device: AtchaDevice.standard.withHeight(2000, name: 'tall'),
    );
    await settle(tester);
    return router;
  }

  testWidgets('the book: one tile for each month of this year you looked '
      'back on, in order, none for the rest', (tester) async {
    await pump(tester, [card(2026, 10), card(2026, 9), card(2025, 12)]);
    expect(key('year-book'), findsOneWidget);
    expect(find.text('2026'), findsWidgets);
    expect(find.text('2 kartpostal'), findsOneWidget);
    expect(find.text('Aralık’ta tamamlanır'), findsOneWidget);
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(find.bySemanticsLabel('Eylül kartpostalı'), findsOneWidget);
    expect(find.bySemanticsLabel('Ekim kartpostalı'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Aralık kartpostalı'),
      findsNothing,
      reason: 'last year\'s postcard is not a page of this year\'s book',
    );
    semantics.dispose();
    expect(tester.takeException(), isNull);
  });

  testWidgets('the figures stay under the book, in their season', (
    tester,
  ) async {
    await pump(tester, [card(2026, 10)]);
    expect(key('year-pages'), findsOneWidget);
    expect(key('year-share'), findsOneWidget);
    expect(find.text('YILIN RAKAMLARI'), findsOneWidget);
  });

  testWidgets('out of season only the book is there, and no empty slot', (
    tester,
  ) async {
    await pump(tester, [card(2026, 10)], season: false);
    expect(key('year-book'), findsOneWidget);
    expect(key('year-pages'), findsNothing);
  });

  testWidgets('no postcards: a line, no preview button, no empty tiles', (
    tester,
  ) async {
    await pump(tester, const []);
    expect(
      find.textContaining('Kartpostallarınız burada toplanacak'),
      findsOneWidget,
    );
    expect(key('year-book-preview'), findsNothing);
    expect(
      find.textContaining('0 kartpostal'),
      findsNothing,
      reason: 'no zero',
    );
  });

  testWidgets('"Önizleyin" opens the book page by page, in the app and '
      'promising nothing more', (tester) async {
    await pump(tester, [card(2026, 10), card(2026, 9), card(2026, 2)]);
    await tester.tap(key('year-book-preview'));
    await settle(tester);
    expect(key('year-book-pages'), findsOneWidget);
    expect(find.text('KİTAP ÖNİZLEMESİ'), findsOneWidget);
    // The cover first, then the postcards in the order of the months.
    expect(find.text('Bizim yılımız', findRichText: true), findsOneWidget);
    await tester.drag(key('year-book-pages'), const Offset(-400, 0));
    await settle(tester);
    expect(find.textContaining('ŞUBAT KARTPOSTALI'), findsOneWidget);
    await tester.drag(key('year-book-pages'), const Offset(-400, 0));
    await settle(tester);
    expect(find.textContaining('EYLÜL KARTPOSTALI'), findsOneWidget);
    // Nothing prints, exports, orders or sends.
    for (final promise in [
      'bas',
      'sipariş',
      'PDF',
      'indir',
      'gönder',
      'kargo',
    ]) {
      expect(find.textContaining(promise), findsNothing, reason: promise);
    }
    expect(find.textContaining('uygulamada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
