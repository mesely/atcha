import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/insights/presentation/insights_screen.dart';
import 'package:atcha/features/saved/presentation/saved_screen.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:atcha/features/us/presentation/widgets/biz_sections.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/biz_fixtures.dart';
import '../../fakes/fake_flow_repositories.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_us_repository.dart';
import 'us_test_harness.dart';

GoRouter _router() => GoRouter(
  initialLocation: Routes.us,
  routes: [
    GoRoute(path: Routes.us, builder: (_, _) => const UsScreen()),
    GoRoute(path: Routes.saved, builder: (_, _) => const SavedScreen()),
    GoRoute(path: Routes.insights, builder: (_, _) => const InsightsScreen()),
  ],
);

Finder _headerAction(String title) => find.descendant(
  of: find.byWidgetPredicate(
    (widget) => widget is SectionHeader && widget.title == title,
  ),
  matching: find.byType(AtchaPressable),
);

Future<void> _pumpBiz(
  WidgetTester tester,
  GoRouter router, {
  bool solo = false,
  FakeSavedItemsRepository? saved,
}) async => pumpUs(
  tester,
  overrides: [
    ...usOverrides(
      session: solo ? UsFixtures.soloSession() : UsFixtures.richSession(),
      repository: FakeUsRepository(),
      prefs: await testPrefs(),
      saved: saved,
    ),
    analyticsProvider.overrideWithValue(FakeAnalytics()),
  ],
  child: Router.withConfig(config: router),
);

void main() {
  for (final header in [false, true]) {
    testWidgets(
      'Biz ${header ? 'header' : 'teaser'} opens insights and returns',
      (tester) async {
        final router = _router();
        addTearDown(router.dispose);
        await _pumpBiz(tester, router);
        final entry = header
            ? _headerAction('Sizden notlar')
            : find.byType(InsightsTeaser);
        await tester.ensureVisible(entry);
        await tester.pump();
        await tester.tap(entry);
        await tester.pumpAndSettle();
        expect(router.state.uri.path, Routes.insights);
        expect(find.byType(InsightsScreen), findsOneWidget);
        expect(find.text('642'), findsOneWidget);

        await tester.tap(find.byType(AtchaBackButton));
        await tester.pumpAndSettle();
        expect(router.state.uri.path, Routes.us);
        expect(find.byType(UsScreen), findsOneWidget);
      },
    );

    testWidgets('Biz ${header ? 'header' : 'teaser'} opens the saved shelf', (
      tester,
    ) async {
      final router = _router();
      addTearDown(router.dispose);
      await _pumpBiz(tester, router);
      final entry = header
          ? _headerAction('Kaydedilenler')
          : find.byType(SavedTeaser);
      await tester.ensureVisible(entry);
      await tester.pump();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.saved);
      expect(find.byType(SavedScreen), findsOneWidget);
      expect(find.text('3 cevap'), findsOneWidget);
      expect(find.byKey(const ValueKey('s1')), findsOneWidget);
    });
  }

  testWidgets(
    'the empty saved section still opens its shelf through the header',
    (tester) async {
      final router = _router();
      addTearDown(router.dispose);
      await _pumpBiz(
        tester,
        router,
        saved: FakeSavedItemsRepository(items: []),
      );
      expect(find.byType(SavedTeaser), findsNothing);
      final entry = _headerAction('Kaydedilenler');
      await tester.ensureVisible(entry);
      await tester.pump();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(router.state.uri.path, Routes.saved);
      expect(find.text('Burada yerini bulacak.'), findsOneWidget);
    },
  );

  testWidgets('removing a saved answer updates the Biz teaser on return', (
    tester,
  ) async {
    final router = _router();
    addTearDown(router.dispose);
    final repo = FakeSavedItemsRepository(items: BizFixtures.savedItems());
    await _pumpBiz(tester, router, saved: repo);
    final teaser = find.byType(SavedTeaser);
    expect(tester.widget<SavedTeaser>(teaser).saved.itemId, 'q-kept-1');
    await tester.ensureVisible(teaser);
    await tester.pump();
    await tester.tap(teaser);
    await tester.pumpAndSettle();
    final remove = find.descendant(
      of: find.byKey(const ValueKey('s1')),
      matching: find.byType(AtchaIconButton),
    );
    await tester.tap(remove);
    await tester.pumpAndSettle();
    expect(repo.calls, [('q-kept-1', false)]);
    await tester.tap(find.byType(AtchaBackButton));
    await tester.pumpAndSettle();
    expect(router.state.uri.path, Routes.us);
    expect(tester.widget<SavedTeaser>(teaser).saved.itemId, 'g-kept-2');
    expect(tester.widget<SavedTeaser>(teaser).count, 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('solo Biz has no couple-only insights or saved navigation', (
    tester,
  ) async {
    final router = _router();
    addTearDown(router.dispose);
    await _pumpBiz(tester, router, solo: true);
    expect(find.byType(InsightsTeaser), findsNothing);
    expect(find.byType(SavedTeaser), findsNothing);
    expect(_headerAction('Sizden notlar'), findsNothing);
    expect(_headerAction('Kaydedilenler'), findsNothing);
    expect(find.text('Partnerini davet et'), findsOneWidget);
  });
}
