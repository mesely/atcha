import 'package:atcha/app/router.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_us_repository.dart';
import '../../helpers/pump.dart';
import 'us_test_harness.dart';

/// Biz inside a minimal router, recording where taps lead.
Widget _routed(List<String> visited) => _RouterHost(visited: visited);

class _RouterHost extends StatefulWidget {
  const _RouterHost({required this.visited});
  final List<String> visited;

  @override
  State<_RouterHost> createState() => _RouterHostState();
}

class _RouterHostState extends State<_RouterHost> {
  late final GoRouter _router = GoRouter(
    initialLocation: Routes.us,
    routes: [
      GoRoute(path: Routes.us, builder: (_, _) => const UsScreen()),
      GoRoute(path: Routes.today, builder: (_, _) => const SizedBox()),
      for (final path in ['/answer/:id', Routes.settings, Routes.connect])
        GoRoute(
          path: path,
          builder: (_, state) {
            widget.visited.add(state.uri.path);
            return const SizedBox();
          },
        ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Router.withConfig(config: _router);
}

void main() {
  testWidgets('day count reads as a sentence; months are headers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: FakeUsRepository(
          rows: UsFixtures.richHistory(),
          insights: UsFixtures.insights(),
        ),
        prefs: await testPrefs(),
      ),
      device: AtchaDeviceTall.device,
    );
    expect(find.bySemanticsLabel('1078 gündür birlikte'), findsOneWidget);
    expect(find.text('3. yılınıza 3 hafta'), findsOneWidget);
    final month = tester.getSemantics(find.bySemanticsLabel('Ekim 2026'));
    expect(month.flagsCollection.isHeader, isTrue);
    expect(
      find.bySemanticsLabel(RegExp(r'^24 Ekim 2026\. Günün sorusu')),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel(RegExp(r'^1 yıl önce bugün, 24 Ekim 2026')),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('an answer entry opens its answers; the mark opens settings', (
    tester,
  ) async {
    final visited = <String>[];
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.earlySession(),
        repository: FakeUsRepository(
          rows: UsFixtures.earlyHistory(),
          insights: UsFixtures.emptyInsights(),
        ),
        prefs: await testPrefs(),
      ),
      child: _routed(visited),
    );
    final answer = find.text('Beni ilk gördüğünde aklından ne geçmişti?');
    await tester.scrollUntilVisible(
      answer,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(answer.first);
    await tester.pumpAndSettle();
    expect(visited, ['/answer/e11']);

    final router = GoRouter.of(tester.element(find.byType(SizedBox).last));
    router.pop();
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 20000));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(PairedAvatars).first);
    await tester.pumpAndSettle();
    expect(visited.last, Routes.settings);
  });

  testWidgets('solo: one invitation, to the connect screen', (tester) async {
    final visited = <String>[];
    final repo = FakeUsRepository();
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.soloSession(),
        repository: repo,
        prefs: await testPrefs(),
      ),
      child: _routed(visited),
    );
    expect(find.text('Burası ikinizin.'), findsOneWidget);
    await tester.tap(find.text('Partnerini davet et'));
    await tester.pumpAndSettle();
    expect(visited, [Routes.connect]);
  });

  // Regression (production): a memory saved before the partner joined was
  // stored, but Biz hardcoded an empty strip for a solo space, so it never
  // appeared. Solo memories are the person's own and move into the shared
  // space when the partner joins; they must show from the start.
  // Regression (production): "Yaklaşan" listed only stored dates, so the
  // couple's anniversary (from the shared relationship_start) never showed.
  testWidgets('the shared start date shows as the anniversary in Yaklaşan', (
    tester,
  ) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
      child: _routed(<String>[]),
    );
    expect(find.text('Yıldönümünüz'), findsOneWidget);
  });

  testWidgets('no start date: no anniversary card', (tester) async {
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.newSession(),
        repository: FakeUsRepository(),
        prefs: await testPrefs(),
      ),
      child: _routed(<String>[]),
    );
    expect(find.text('Yıldönümünüz'), findsNothing);
  });

  testWidgets('solo: a saved memory appears in Biz', (tester) async {
    final repo = FakeUsRepository(
      rows: [
        UsFixtures.memory(
          'm-solo',
          DateTime(2026, 9, 28),
          title: 'İlk buluşma',
          photos: 2,
        ),
      ],
    );
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.soloSession(),
        repository: repo,
        prefs: await testPrefs(),
      ),
      child: _routed(<String>[]),
    );
    expect(repo.timelineTypeCalls, anyElement(equals(['memory'])));
    await tester.scrollUntilVisible(
      find.text('İlk buluşma'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('İlk buluşma'), findsOneWidget);
    expect(find.text('Tümü'), findsWidgets);
  });

  testWidgets('first-load error offers a retry that recovers', (tester) async {
    final repo = FakeUsRepository(
      rows: UsFixtures.earlyHistory(),
      insights: UsFixtures.emptyInsights(),
    )..failure = const OfflineFailure();
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.earlySession(),
        repository: repo,
        prefs: await testPrefs(),
      ),
      device: AtchaDevice.standard.withHeight(3200),
    );
    expect(find.text('Zaman çizginiz açılamadı'), findsOneWidget);
    repo.failure = null;
    await tester.tap(find.text('Tekrar dene'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Zaman çizginiz açılamadı'), findsNothing);
    expect(
      find.text('Beni ilk gördüğünde aklından ne geçmişti?'),
      findsWidgets,
    );
  });

  testWidgets('scrolling to the end loads older pages, then stops', (
    tester,
  ) async {
    final repo = FakeUsRepository(
      rows: UsFixtures.richHistory(),
      insights: UsFixtures.insights(),
    );
    await pumpUs(
      tester,
      overrides: usOverrides(
        session: UsFixtures.richSession(),
        repository: repo,
        prefs: await testPrefs(),
      ),
    );
    final first = repo.timelineCalls.length;
    for (var i = 0; i < 400; i++) {
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -3000));
      await tester.pump(const Duration(milliseconds: 16));
      if (find.text('Hikâyeniz başladı').evaluate().isNotEmpty) break;
      if (find.textContaining('HİKÂYENİZ BAŞLADI').evaluate().isNotEmpty) {
        break;
      }
    }
    expect(repo.timelineCalls.length, greaterThan(first));
    final pages = repo.timelineCalls.where((b) => b != null).toList();
    expect(pages.toSet(), hasLength(pages.length), reason: 'no duplicates');
    expect(find.textContaining('HİKÂYENİZ BAŞLADI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

abstract final class AtchaDeviceTall {
  static final device = AtchaDevice.standard.withHeight(3600);
}
