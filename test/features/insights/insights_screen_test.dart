import 'dart:async';

import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/insights/domain/insights_overview.dart';
import 'package:atcha/features/insights/presentation/insights_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/biz_fixtures.dart';
import '../../fakes/fake_flow_repositories.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_us_repository.dart';
import '../../helpers/pump.dart';
import '../us/us_test_harness.dart';

Future<void> _pumpInsights(
  WidgetTester tester,
  FakeInsightsRepository repository, {
  Widget child = const InsightsScreen(),
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
}) async => pumpUs(
  tester,
  overrides: [
    ...usOverrides(
      session: UsFixtures.richSession(),
      repository: FakeUsRepository(),
      prefs: await testPrefs(),
      insights: repository,
    ),
    analyticsProvider.overrideWithValue(FakeAnalytics()),
  ],
  child: child,
  device: device,
  textScale: textScale,
);

GoRouter _router() => GoRouter(
  initialLocation: Routes.insights,
  routes: [
    GoRoute(path: Routes.insights, builder: (_, _) => const InsightsScreen()),
    GoRoute(
      path: Routes.today,
      builder: (_, _) => const Text('Today destination'),
    ),
    GoRoute(
      path: '/answer/:id',
      builder: (_, state) => Text('Answer ${state.pathParameters['id']}'),
    ),
  ],
);

void main() {
  testWidgets('large text keeps shared totals readable on a compact phone', (
    tester,
  ) async {
    await _pumpInsights(
      tester,
      FakeInsightsRepository(overview: BizFixtures.richOverview()),
      device: AtchaDevice.small,
      textScale: 2,
    );
    final games = find.text('oyun bitirdiniz');
    final guides = find.text('rehber tamamladınız');
    await tester.ensureVisible(guides);
    await tester.pump();
    // The related counts retain their labels, with enough width for whole
    // words instead of squeezing accessible text into two narrow columns.
    expect(games, findsOneWidget);
    expect(guides, findsOneWidget);
    expect(tester.getSize(guides).width, greaterThan(220));
    expect(
      tester.getTopLeft(guides).dy,
      greaterThan(tester.getBottomLeft(games).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('loading waits for the repository, then shows the shared total', (
    tester,
  ) async {
    final gate = Completer<void>();
    final repo = FakeInsightsRepository()..gate = gate;
    await _pumpInsights(tester, repo);
    expect(find.byType(Skeleton), findsOneWidget);
    expect(find.text('42'), findsNothing);

    gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Skeleton), findsNothing);
    expect(find.text('42'), findsOneWidget);
    expect(repo.calls, 1);
  });

  testWidgets('a failed first load offers a retry which recovers', (
    tester,
  ) async {
    final repo = FakeInsightsRepository()..failure = const OfflineFailure();
    await _pumpInsights(tester, repo);
    expect(find.text('Notlarınız açılamadı'), findsOneWidget);
    expect(find.text('42'), findsNothing);

    repo.failure = null;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Notlarınız açılamadı'), findsNothing);
    expect(find.text('42'), findsOneWidget);
    expect(repo.calls, 2);
  });

  testWidgets('sparse insights show the honest count and go to today', (
    tester,
  ) async {
    final router = _router();
    addTearDown(router.dispose);
    await _pumpInsights(
      tester,
      FakeInsightsRepository(overview: BizFixtures.sparseOverview()),
      child: Router.withConfig(config: router),
    );
    expect(find.text('Notlarınız birikmeye başlıyor'), findsOneWidget);
    expect(find.textContaining('Şimdiye kadar 3 soruyu'), findsOneWidget);
    expect(find.text('Benzer seçtikleriniz'), findsNothing);
    await tester.ensureVisible(find.text('Bugünün sorusuna git'));
    await tester.pump();
    await tester.tap(find.text('Bugünün sorusuna git'));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.today);
    expect(find.text('Today destination'), findsOneWidget);
  });

  testWidgets('rich insights include denominators only after enough choices', (
    tester,
  ) async {
    await _pumpInsights(
      tester,
      FakeInsightsRepository(overview: BizFixtures.richOverview()),
      device: AtchaDevice.standard.withHeight(3000),
    );
    expect(find.text('642'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('31/40 aynı seçim'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    expect(find.text('31/40 aynı seçim'), findsOneWidget);
    expect(find.text('14/28 aynı seçim'), findsOneWidget);
    expect(find.text('9/30 aynı seçim'), findsOneWidget);
    expect(find.text('2/3 aynı seçim'), findsNothing);
    expect(find.text('Çoğunlukla aynı'), findsOneWidget);
    expect(find.text('Yarı yarıya'), findsOneWidget);
    expect(find.text('Çoğu zaman farklı'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('five answers unlock rich insights without inventing matches', (
    tester,
  ) async {
    final overview = InsightsOverview.fromJson(const {
      'totals': {'answered_together': 5},
    });
    await _pumpInsights(tester, FakeInsightsRepository(overview: overview));
    expect(find.text('Notlarınız birikmeye başlıyor'), findsNothing);
    final matches = find.text(
      'Benzer seçimler için birkaç seçmeli soru daha gerekiyor.',
    );
    await tester.scrollUntilVisible(
      matches,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(matches, findsOneWidget);
    expect(find.text('En çok konuştuklarınız'), findsNothing);
  });

  testWidgets('learned and first-answer rows open their own answer', (
    tester,
  ) async {
    final router = _router();
    addTearDown(router.dispose);
    await _pumpInsights(
      tester,
      FakeInsightsRepository(overview: BizFixtures.richOverview()),
      child: Router.withConfig(config: router),
    );
    final learned = find.text(
      'Stresli bir günün sonunda en çok neye ihtiyaç duyarsın?',
    );
    await tester.scrollUntilVisible(
      learned,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(learned);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/answer/l1');
    expect(find.text('Answer l1'), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    final first = find.textContaining(
      'Beni üç kelimeyle anlatsan hangi üç kelimeyi seçerdin?',
    );
    await tester.scrollUntilVisible(
      first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/answer/q0');
    expect(find.text('Answer q0'), findsOneWidget);
  });
}
