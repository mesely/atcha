import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/insights/data/insights_repository.dart';
import 'package:atcha/features/insights/domain/insights_overview.dart';
import 'package:atcha/features/insights/presentation/insights_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_round4_repositories.dart';
import '../../helpers/routed.dart';

void main() {
  final t = trL10n;

  /// Scrolls the page (not a horizontal shelf) until [finder] shows.
  Future<void> scrollTo(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        300,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .first,
      );

  Future<FakeInsightsRepository> pump(
    WidgetTester tester, {
    InsightsOverview? overview,
    AppFailure? failure,
  }) async {
    final repo = FakeInsightsRepository(overview: overview)..failure = failure;
    await pumpRouted(
      tester,
      path: '/insights',
      screen: const InsightsScreen(),
      overrides: [insightsRepositoryProvider.overrideWithValue(repo)],
    );
    return repo;
  }

  testWidgets('enough together: totals, the month, themes, what you learned '
      'and the first answer, each from the overview', (tester) async {
    await pump(tester);
    expect(find.text(t.insightsTitle), findsOneWidget);
    expect(find.text(t.insightsSparseTitle), findsNothing);
    expect(find.text('42'), findsWidgets, reason: 'answered together');

    for (final title in [
      t.insightsMonthTitle,
      t.insightsThemesTitle,
      t.insightsLearnedTitle,
    ]) {
      await scrollTo(tester, find.text(title));
      expect(find.text(title), findsOneWidget);
    }
    expect(find.text('Gelecek'), findsWidgets);
    await scrollTo(tester, find.textContaining('Stresli bir günün sonunda'));
    await scrollTo(tester, find.textContaining('Beni üç kelimeyle anlatsan'));
    expect(tester.takeException(), isNull);
  });

  testWidgets('too few answers yet: one honest note instead of thin '
      'statistics', (tester) async {
    final json = Round4Fixtures.insightsJson();
    final totals = {...json['totals']! as Map, 'answered_together': 3};
    await pump(
      tester,
      overview: InsightsOverview.fromJson({...json, 'totals': totals}),
    );
    expect(find.text(t.insightsSparseTitle), findsOneWidget);
    expect(find.text(t.insightsThemesTitle), findsNothing);
    expect(find.text(t.insightsLearnedTitle), findsNothing);
  });

  testWidgets('a failed load says so and recovers on retry', (tester) async {
    final repo = await pump(tester, failure: const OfflineFailure());
    expect(find.text(t.insightsErrorTitle), findsOneWidget);
    repo.failure = null;
    await tester.tap(find.text(t.commonRetry));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(t.insightsErrorTitle), findsNothing);
    expect(repo.calls, 2);
  });
}
