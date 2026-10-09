import 'package:atcha/app/router.dart';
import 'package:atcha/core/realtime/couple_pulse.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/dates/presentation/date_ideas_screen.dart';
import 'package:atcha/features/dates/presentation/plans/plan_screen.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_play_repository.dart';
import '../play/play_test_harness.dart';

GoRouter _router(String initial) => GoRouter(
  initialLocation: initial,
  routes: [
    GoRoute(path: Routes.dateIdeas, builder: (_, _) => const DateIdeasScreen()),
    GoRoute(
      path: '/play/plans/:planId',
      builder: (_, s) => PlanScreen(planId: s.pathParameters['planId']!),
    ),
  ],
);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('save, then plan: broad window and a place; opens "our plan"', (
    tester,
  ) async {
    final kit = PlayKit();
    final router = _router(Routes.dateIdeas);
    addTearDown(router.dispose);
    await pumpPlay(tester, kit, Router.withConfig(config: router));

    await tester.tap(find.text('Uzun bir kahvaltı').first);
    await _settle(tester);
    await tester.ensureVisible(find.text('Planlayın'));
    await tester.tap(find.text('Planlayın'));
    await _settle(tester);

    expect(find.text('Planınız'), findsWidgets);
    await tester.tap(find.text('Bu hafta sonu'));
    await tester.pump();
    expect(
      find.text('Kesin günü seçtiğinizde bir gün önce hatırlatırız.'),
      findsOneWidget,
      reason: 'a broad window promises no fake "tomorrow" reminder',
    );
    await tester.enterText(find.byType(EditableText), '  Moda sahili ');
    await tester.ensureVisible(find.text('Planı kaydet'));
    await tester.tap(find.text('Planı kaydet'));
    await _settle(tester);

    final (idea, draft) = kit.ideas.planCalls.single;
    expect(idea, 'di_kahvalti');
    expect(draft.when, PlanWhen.thisWeekend);
    expect(draft.date, isNull);
    expect(draft.toParams(idea)['p_venue'], 'Moda sahili');
    expect(router.state.uri.path, '/play/plans/plan_di_kahvalti');
    expect(find.text('Moda sahili'), findsOneWidget);
    expect(find.textContaining('Bu hafta sonu'), findsOneWidget);
  });

  testWidgets('an exact day shows its reminder; the plan reads as a plan', (
    tester,
  ) async {
    final ideas = FakeDateIdeasRepository();
    ideas.plans['di_muze'] = DatePlan(
      planId: 'p1',
      ideaId: 'di_muze',
      venue: 'İstanbul Modern',
      when: PlanWhen.date,
      date: DateTime(2030, 10, 17),
    );
    final router = _router('/play/plans/p1');
    addTearDown(router.dispose);
    await pumpPlay(
      tester,
      PlayKit(ideas: ideas),
      Router.withConfig(config: router),
    );
    await _settle(tester);
    expect(find.text('Bir müze ya da sergi'), findsOneWidget);
    expect(find.text('İstanbul Modern'), findsOneWidget);
    expect(find.text('17 Ekim Perşembe'), findsOneWidget);
    expect(find.text('Bir gün önce hatırlatılacak'), findsOneWidget);
  });

  testWidgets('a plan that is gone falls back to Buluşma fikirleri', (
    tester,
  ) async {
    final router = _router('/play/plans/nope');
    addTearDown(router.dispose);
    await pumpPlay(tester, PlayKit(), Router.withConfig(config: router));
    await _settle(tester);
    expect(router.state.uri.path, Routes.dateIdeas);
    expect(
      find.text('Bu plan artık yok. Buluşma fikirlerine döndünüz.'),
      findsOneWidget,
    );
  });

  testWidgets('the partner\'s plan arrives through the couple pulse', (
    tester,
  ) async {
    final ideas = FakeDateIdeasRepository();
    final kit = PlayKit(ideas: ideas);
    final router = _router(Routes.dateIdeas);
    addTearDown(router.dispose);
    await pumpPlay(tester, kit, Router.withConfig(config: router));
    expect(find.text('Planlarınız'), findsNothing);

    ideas.plans['di_sinema'] = const DatePlan(
      planId: 'p2',
      ideaId: 'di_sinema',
      venue: 'Ev',
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DateIdeasScreen)),
    );
    container.read(pulseVersionsProvider.notifier).bump(PulseTopic.plans);
    await _settle(tester);
    expect(find.text('Planlarınız'), findsOneWidget);
    expect(find.text('Ev'), findsOneWidget);
  });
}
