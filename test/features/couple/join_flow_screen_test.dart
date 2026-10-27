import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';

/// `/join/<code>` under the real redirect, for every kind of visitor.
void main() {
  const link = '/join/H3LALX9Q';

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  /// What the session looks like once the joiner is in Hilal's couple.
  SessionSnapshot joined() {
    final base = FlowSessions.justConnected();
    return SessionSnapshot(
      userId: base.userId,
      displayName: base.displayName,
      onboarded: true,
      allowFlirty: false,
      couple: CoupleInfo(
        id: 'c-joined',
        status: CoupleStatus.active,
        timezone: 'Europe/Istanbul',
        relationshipStart: base.couple!.relationshipStart,
        connectedAt: base.couple!.connectedAt,
      ),
      partner: base.partner,
    );
  }

  testWidgets('signed out: keeps the code, then signs in to the invite', (
    tester,
  ) async {
    final fakes = FlowFakes();
    fakes.auth.onVerified = () => fakes.sessions.emit(TestSessions.solo());
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: 'https://atcha.app/i/H3LALX9Q',
      coldStart: true,
    );
    expect(router.state.uri.path, link);
    expect(
      find.text('Bir davetle geldiniz', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('H3LA LX9Q'), findsOneWidget);
    expect(fakes.prefs.getString('invite.pending_code'), 'H3LALX9Q');
    expect(fakes.couple.previewed, isEmpty, reason: 'needs a session');

    await tester.tap(find.text('Giriş yap'));
    await settle(tester);
    expect(router.state.uri.path, Routes.auth);
    await tester.enterText(find.byType(TextField), 'selman@ornek.com');
    await tester.pump();
    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);

    // An onboarded account goes straight to the invite it came for.
    expect(router.state.uri.path, link);
    expect(
      find.text('Hilal size bir soru bıraktı.', findRichText: true),
      findsOneWidget,
    );
    expect(fakes.prefs.getString('invite.pending_code'), isNull);
  });

  testWidgets('onboarded: preview → Katıl → the moment → Today, once', (
    tester,
  ) async {
    final fakes = FlowFakes(session: TestSessions.solo());
    final router = await pumpFlowApp(tester, fakes, initialLocation: link);
    expect(
      find.text('Hilal size bir soru bıraktı.', findRichText: true),
      findsOneWidget,
    );
    expect(fakes.couple.accepted, isEmpty, reason: 'nothing before consent');

    fakes.sessions.snapshot = joined();
    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(fakes.couple.accepted, ['H3LALX9Q']);
    expect(router.state.uri.path, Routes.connected);
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);

    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expect(router.state.uri.path, Routes.today);
    expect(find.text(todayStandIn), findsOneWidget);
    expect(
      fakes.analytics.names.where((e) => e == AnalyticsEvent.partnerConnected),
      hasLength(1),
      reason: "Today's listener must not show the moment a second time",
    );
  });

  testWidgets('the same two people get their old space back', (tester) async {
    final fakes = FlowFakes(session: TestSessions.solo());
    fakes.couple.restored = true;
    final router = await pumpFlowApp(tester, fakes, initialLocation: link);
    fakes.sessions.snapshot = joined();
    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(router.state.uri.queryParameters['restored'], '1');
    expect(
      find.text('Eski alanınız geri geldi', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('Birlikte biriktirdikleriniz kaldığı yerde duruyor.'),
      findsOneWidget,
    );
  });

  testWidgets('not onboarded: the code waits in onboarding', (tester) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    final router = await pumpFlowApp(tester, fakes, initialLocation: link);
    expect(router.state.uri.path, Routes.onboarding);
    expect(fakes.prefs.getString('invite.pending_code'), 'H3LALX9Q');
  });

  testWidgets('already in a couple: blocked, with a way back', (tester) async {
    final fakes = FlowFakes(session: TestSessions.connected());
    final router = await pumpFlowApp(tester, fakes, initialLocation: link);
    expect(find.text('Zaten bağlısınız.'), findsOneWidget);
    expect(fakes.couple.previewed, isEmpty);
    await tester.tap(find.text('Ayarlar'));
    await settle(tester);
    expect(router.state.uri.path, Routes.settings);
  });

  group('each problem has one way forward', () {
    Future<GoRouterProbe> open(
      WidgetTester tester,
      AppFailure? previewFailure, {
      String code = 'H3LALX9Q',
    }) async {
      final fakes = FlowFakes(session: TestSessions.solo());
      fakes.couple.previewFailure = previewFailure;
      final router = await pumpFlowApp(
        tester,
        fakes,
        initialLocation: '/join/$code',
      );
      return GoRouterProbe(router.state.uri.path, () => router, fakes);
    }

    testWidgets('invalid → enter another code', (tester) async {
      final probe = await open(tester, null, code: 'ZZZZ9999');
      expect(find.text('Bu davet artık geçerli değil.'), findsOneWidget);
      expect(find.text('Yeni bir kod isteyebilirsiniz.'), findsOneWidget);
      await tester.tap(find.text('Başka bir kod gir'));
      await settle(tester);
      expect(probe.router().state.uri.path, Routes.connect);
      expect(
        find.text('Eşinizin gönderdiği 8 karakterlik kodu yazın.'),
        findsOneWidget,
      );
    });

    testWidgets('expired', (tester) async {
      await open(tester, const BackendFailure(BackendCode.inviteExpired));
      expect(find.text('Bu davetin süresi dolmuş.'), findsOneWidget);
      expect(find.text('Başka bir kod gir'), findsOneWidget);
    });

    testWidgets('own code → show my invite', (tester) async {
      final probe = await open(
        tester,
        const BackendFailure(BackendCode.inviteOwn),
      );
      expect(find.text('Bu sizin davetiniz.'), findsOneWidget);
      await tester.tap(find.text('Davetimi göster'));
      await settle(tester);
      expect(probe.router().state.uri.path, Routes.connect);
    });

    testWidgets('rate limited → back to Today, no retry offered', (
      tester,
    ) async {
      await open(tester, const BackendFailure(BackendCode.rateLimited));
      expect(find.text('Biraz ara verelim.'), findsOneWidget);
      expect(find.text('Tekrar dene'), findsNothing);
      expect(find.text("Bugün'e dön"), findsOneWidget);
    });

    testWidgets('offline → retry works', (tester) async {
      final probe = await open(tester, const OfflineFailure());
      expect(find.text('Bağlantı yok.'), findsOneWidget);
      probe.fakes.couple.previewFailure = null;
      await tester.tap(find.text('Tekrar dene'));
      await settle(tester);
      expect(
        find.text('Hilal size bir soru bıraktı.', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('unavailable at the last moment', (tester) async {
      final probe = await open(tester, null);
      probe.fakes.couple.acceptFailure = const BackendFailure(
        BackendCode.inviteUnavailable,
      );
      await tester.tap(find.text('Katıl'));
      await settle(tester);
      expect(find.text('Bu kod başka bir çifte ait.'), findsOneWidget);
      expect(find.text('Başka bir kod gir'), findsOneWidget);
    });
  });
}

/// The router and fakes of one test, read lazily.
class GoRouterProbe {
  GoRouterProbe(this.initialPath, this.router, this.fakes);

  final String initialPath;
  final GoRouter Function() router;
  final FlowFakes fakes;
}
