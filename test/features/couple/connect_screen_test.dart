import 'dart:async';

import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/flow_test_kit.dart';

/// `/connect` for an onboarded user who is still on their own.
void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// The manage rows sit below the fold on a short screen.
  Future<void> tapRow(WidgetTester tester, String label) async {
    await tester.ensureVisible(find.text(label).first);
    await tester.pump();
    await tester.tap(find.text(label).first);
    await settle(tester);
  }

  Future<(FlowFakes, GoRouter)> open(WidgetTester tester) async {
    final fakes = FlowFakes(session: FlowSessions.soloWithInvite());
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.today,
    );
    unawaited(router.push(Routes.connect));
    await settle(tester);
    return (fakes, router);
  }

  testWidgets('shows the pending invite without making a new one', (
    tester,
  ) async {
    final (fakes, _) = await open(tester);
    expect(find.text('atcha.app/i/K7QM2XAB'), findsOneWidget);
    expect(find.text('Son gün: 8 Ekim'), findsOneWidget);
    expect(
      find.text('Bağlantıyı paylaşın; eşiniz katılınca burada göreceksiniz.'),
      findsOneWidget,
    );
    expect(find.text('Eşinizi davet edin', findRichText: true), findsOneWidget);
    expect(fakes.couple.created, 0);
    expect(find.bySemanticsLabel('Bağlantıyı kopyala'), findsOneWidget);
  });

  testWidgets('share sends the link and the code, warmly', (tester) async {
    final (fakes, _) = await open(tester);
    await tester.tap(find.text('Bağlantıyı paylaş'));
    await settle(tester);
    final text = fakes.sharer.shared.single;
    expect(text, contains('https://atcha.app/i/K7QM2XAB'));
    expect(text, contains('K7QM 2XAB'));
    expect(text, isNot(contains('bekliyor')));
    final shared = fakes.analytics.events.singleWhere(
      (e) => e.$1 == AnalyticsEvent.partnerInviteShared,
    );
    expect(shared.$2, {
      AnalyticsProp.source: 'connect',
      AnalyticsProp.format: 'link',
    });
  });

  testWidgets('copy confirms in place, then resets', (tester) async {
    final (fakes, _) = await open(tester);
    await tester.tap(find.text('atcha.app/i/K7QM2XAB'));
    await tester.pump();
    expect(fakes.sharer.copied, ['https://atcha.app/i/K7QM2XAB']);
    expect(find.text('Kopyalandı'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('atcha.app/i/K7QM2XAB'), findsOneWidget);
  });

  testWidgets('a new code replaces the old one, and says so', (tester) async {
    final (fakes, _) = await open(tester);
    fakes.couple.codes[0] = 'R4TW9HNC';
    await tapRow(tester, 'Yeni bağlantı oluştur');
    expect(fakes.couple.created, 1);
    expect(find.text('atcha.app/i/R4TW9HNC'), findsOneWidget);
    expect(
      find.text('Yeni bağlantınız hazır. Öncekiyle artık katılınamaz.'),
      findsOneWidget,
    );
  });

  testWidgets('cancel asks first; "Kalsın" keeps the invite', (tester) async {
    final (fakes, _) = await open(tester);
    await tapRow(tester, 'Daveti iptal et');
    expect(find.text('Davet iptal edilsin mi?'), findsOneWidget);
    await tester.tap(find.text('Kalsın'));
    await settle(tester);
    expect(fakes.couple.cancelled, 0);
    expect(find.text('atcha.app/i/K7QM2XAB'), findsOneWidget);

    await tapRow(tester, 'Daveti iptal et');
    await tester.tap(find.text('Daveti iptal et').last);
    await settle(tester);
    expect(fakes.couple.cancelled, 1);
    expect(find.text('Davet iptal edildi.'), findsOneWidget);
    await tester.tap(find.text('Davet bağlantısı oluştur'));
    await settle(tester);
    expect(fakes.couple.created, 1);
  });

  testWidgets('polls while open; the join shows the moment exactly once', (
    tester,
  ) async {
    final (fakes, router) = await open(tester);
    final before = fakes.sessions.fetchCount;
    await tester.pump(const Duration(seconds: 15));
    await settle(tester);
    expect(fakes.sessions.fetchCount, greaterThan(before));

    fakes.sessions.snapshot = FlowSessions.justConnected();
    await tester.pump(const Duration(seconds: 15));
    await settle(tester);
    expect(router.state.uri.path, Routes.connected);
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);
    expect(
      fakes.analytics.names.where((e) => e == AnalyticsEvent.partnerConnected),
      hasLength(1),
    );
    expect(fakes.prefs.getBool('couple.connected_seen.c-solo'), isTrue);

    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expect(router.state.uri.path, Routes.today);
    expect(find.text('Bağlandınız.', findRichText: true), findsNothing);
  });

  testWidgets('coming back to the app refreshes right away', (tester) async {
    final (fakes, _) = await open(tester);
    final before = fakes.sessions.fetchCount;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await settle(tester);
    expect(fakes.sessions.fetchCount, greaterThan(before));
  });

  // Found by the real-backend E2E run (test_e2e/invite_edges_test.dart):
  // on the "Kodu gir" half nothing refreshed the session, so a partner who
  // joined with this user's code went unnoticed after a resume.
  testWidgets('on the code half, a resume still notices the partner joined', (
    tester,
  ) async {
    final (fakes, router) = await open(tester);
    await tester.tap(find.text('Davet kodum var'));
    await settle(tester);
    fakes.sessions.snapshot = FlowSessions.justConnected();
    final before = fakes.sessions.fetchCount;
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await settle(tester);
    await settle(tester);
    expect(fakes.sessions.fetchCount, greaterThan(before));
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(router.state.uri.path, Routes.connected);
  });

  testWidgets('a 0/O/1/I typo is explained instantly and never sent', (
    tester,
  ) async {
    final (fakes, _) = await open(tester);
    await tester.tap(find.text('Davet kodum var'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'h3l0');
    await settle(tester);
    expect(find.textContaining('Bu bir davet kodu değil.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'h3l0lx9q');
    await settle(tester);
    expect(find.textContaining('Bu bir davet kodu değil.'), findsOneWidget);
    final view = tester.widget<AtButton>(
      find.widgetWithText(AtButton, 'Daveti gör').first,
    );
    expect(view.onPressed, isNull);
    expect(fakes.couple.previewed, isEmpty);
    // Fixing the character clears the message and previews as usual.
    await tester.enterText(find.byType(TextField), 'h3lalx9q');
    await settle(tester);
    expect(find.textContaining('Bu bir davet kodu değil.'), findsNothing);
    expect(fakes.couple.previewed, ['H3LALX9Q']);
  });

  testWidgets('entering a code works from here too', (tester) async {
    final (fakes, router) = await open(tester);
    await tester.tap(find.text('Davet kodum var'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'h3la lx9q');
    await settle(tester);
    expect(
      find.text('Hilal size bir soru bıraktı.', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(fakes.couple.accepted, ['H3LALX9Q']);
    expect(router.state.uri.path, Routes.connected);
  });
}
