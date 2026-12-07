import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/flow_test_kit.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  AtButton button(WidgetTester tester, String label) =>
      tester.widget<AtButton>(find.widgetWithText(AtButton, label));

  Future<void> nameStep(WidgetTester tester, [String name = 'Selman']) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.pump();
    await tester.tap(find.text('Devam et'));
    await settle(tester);
  }

  testWidgets('name → us → connect, back works, skip lands on Today', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    final router = await pumpFlowApp(tester, fakes);
    expect(router.state.uri.path, Routes.onboarding);
    expect(fakes.analytics.names, contains(AnalyticsEvent.onboardingStarted));

    // Step 1: nothing to continue with until there is a name.
    expect(button(tester, 'Devam et').onPressed, isNull);
    await nameStep(tester, '  Selman ');
    expect(fakes.onboarding.savedNames, ['Selman'], reason: 'saved at once');
    expect(
      find.text('Ne zamandır birliktesiniz?', findRichText: true),
      findsOneWidget,
    );

    // Back keeps what was typed; continuing again doesn't re-save.
    await tester.tap(find.bySemanticsLabel('Geri'));
    await settle(tester);
    expect(
      find.text('Sana nasıl seslenelim?', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Selman'), findsOneWidget);
    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expect(fakes.onboarding.savedNames, hasLength(1));

    // Step 2: the date is optional; "Devam et" waits for one, "Tarihi sonra eklerim" skips.
    expect(button(tester, 'Devam et').onPressed, isNull);
    await tester.ensureVisible(find.text('Uzak mesafe ilişkisi'));
    await tester.pump();
    await tester.tap(find.text('Uzak mesafe ilişkisi'));
    await tester.pump();
    await tester.tap(find.text('Tarihi sonra eklerim'));
    await settle(tester);

    // Step 3: an invite is ready right away.
    expect(
      find.text('Partnerini davet et', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('atcha.app/i/K7QM2XAB'), findsOneWidget);
    expect(fakes.couple.created, 1);
    expect(
      fakes.analytics.names,
      contains(AnalyticsEvent.partnerInviteCreated),
    );

    await tester.tap(find.text('Önce tek başıma bakayım'));
    await settle(tester);
    final done = fakes.sessions.completedWith!;
    expect(done.displayName, 'Selman');
    expect(done.relationshipStart, isNull);
    expect(done.longDistance, isTrue);
    expect(done.timezone, 'Europe/Istanbul');
    expect(router.state.uri.path, Routes.today);
    expect(find.text(todayStandIn), findsOneWidget);
    final completed = fakes.analytics.events.lastWhere(
      (e) => e.$1 == AnalyticsEvent.onboardingCompleted,
    );
    expect(completed.$2[AnalyticsProp.source], 'skipped');
    expect(fakes.prefs.getString('onboarding.draft.v1'), isNull);
  });

  testWidgets('a chosen start date shows its day count and is sent', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(tester, fakes);
    await nameStep(tester);

    await tester.tap(find.text('Bir tarih seçin'));
    await settle(tester);
    expect(find.text('Ne zaman başladı?'), findsOneWidget);
    // The wheel opens on today; take one year back.
    await tester.drag(
      find.text('2026'),
      const Offset(0, 32),
      warnIfMissed: false,
    );
    await settle(tester);
    await tester.tap(find.text('Tamam'));
    await settle(tester);
    expect(find.text('1 Ekim 2025'), findsOneWidget);
    // Inclusive since 1.0.4: the first day counts as day 1.
    expect(find.text('366 gündür birliktesiniz.'), findsOneWidget);

    await tester.tap(find.text('Devam et'));
    await settle(tester);
    await tester.tap(find.text('Önce tek başıma bakayım'));
    await settle(tester);
    expect(fakes.sessions.completedWith!.relationshipStart, DateTime(2025, 10));
  });

  testWidgets('the draft survives the app being closed mid-way', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(tester, fakes);
    await nameStep(tester, 'Hilal');
    final draft = fakes.prefs.getString('onboarding.draft.v1')!;

    // A fresh process with the same storage.
    final again = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(tester, again, prefs: {'onboarding.draft.v1': draft});
    expect(
      find.text('Ne zamandır birliktesiniz?', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.bySemanticsLabel('Geri'));
    await settle(tester);
    expect(find.text('Hilal'), findsOneWidget);
  });

  testWidgets('an invite link before onboarding: prefilled, previewed, '
      'joined, then the moment', (tester) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    fakes.couple.onAccepted = () =>
        fakes.sessions.snapshot = FlowSessions.joinedHilal(
          fakes.sessions.snapshot!,
          relationshipStart: DateTime(2023, 5, 14),
        );
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: '/join/h3la-lx9q',
    );
    expect(router.state.uri.path, Routes.onboarding);
    expect(fakes.prefs.getString('invite.pending_code'), 'H3LALX9Q');

    // No date step: the couple being joined has its own.
    await nameStep(tester);

    // Straight to whose invite it is: no typing, no extra tap.
    expect(fakes.couple.previewed, ['H3LALX9Q']);
    expect(
      find.text('Hilal sana bir soru bıraktı.', findRichText: true),
      findsOneWidget,
    );
    expect(fakes.couple.created, 0);

    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(fakes.couple.accepted, ['H3LALX9Q']);
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);
    expect(fakes.prefs.getString('invite.pending_code'), isNull);
    final connected = fakes.analytics.events.where(
      (e) => e.$1 == AnalyticsEvent.partnerConnected,
    );
    expect(connected.single.$2[AnalyticsProp.source], 'joiner');

    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expect(fakes.sessions.completedWith?.displayName, 'Selman');
    expect(router.state.uri.path, Routes.today);
  });

  testWidgets('the partner joins while the inviter waits on step 3', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(tester, fakes);
    await nameStep(tester);
    await tester.tap(find.text('Tarihi sonra eklerim'));
    await settle(tester);
    await tester.tap(find.text('Bağlantıyı paylaş'));
    await settle(tester);
    expect(
      fakes.sharer.shared.single,
      contains('https://atcha.app/i/K7QM2XAB'),
    );
    expect(fakes.sharer.shared.single, contains('K7QM 2XAB'));
    expect(find.text('Devam et'), findsOneWidget, reason: 'shared: move on');

    // Hilal joins; the next poll notices.
    final base = FlowSessions.justConnected();
    fakes.sessions.snapshot = SessionSnapshot(
      userId: base.userId,
      displayName: 'Selman',
      onboarded: false,
      allowFlirty: false,
      couple: base.couple,
      partner: base.partner,
    );
    await tester.pump(const Duration(seconds: 15));
    await settle(tester);
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);
    expect(
      fakes.analytics.events
          .where((e) => e.$1 == AnalyticsEvent.partnerConnected)
          .single
          .$2[AnalyticsProp.source],
      'inviter',
    );
  });

  testWidgets('finishing offline explains itself and can be retried', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    final router = await pumpFlowApp(tester, fakes);
    await nameStep(tester);
    await tester.tap(find.text('Tarihi sonra eklerim'));
    await settle(tester);
    fakes.sessions.onboardingError = const OfflineFailure();
    await tester.tap(find.text('Önce tek başıma bakayım'));
    await settle(tester);
    expect(router.state.uri.path, Routes.onboarding);
    expect(
      find.text('Bağlantı yok. İnternete bağlanınca tekrar dene.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Önce tek başıma bakayım'));
    await settle(tester);
    expect(router.state.uri.path, Routes.today);
  });

  testWidgets(
    'finishing asks for adult and terms acceptance once, then completes',
    (tester) async {
      final fakes = FlowFakes(session: FlowSessions.fresh());
      fakes.legal.accepted = false;
      final router = await pumpFlowApp(tester, fakes);
      await nameStep(tester);
      await tester.tap(find.text('Tarihi sonra eklerim'));
      await settle(tester);
      await tester.tap(find.text('Önce tek başıma bakayım'));
      await settle(tester);
      expect(find.text('Başlamadan önce'), findsOneWidget);
      expect(fakes.sessions.completedWith, isNull);
      final confirm = find.widgetWithText(AtButton, 'Onayla ve devam et');
      expect(tester.widget<AtButton>(confirm).onPressed, isNull);
      await tester.tap(find.text('18 yaşındayım veya daha büyüğüm.'));
      await tester.pump();
      expect(tester.widget<AtButton>(confirm).onPressed, isNull);
      await tester.tap(find.text('Kullanım Koşullarını kabul ediyorum.'));
      await tester.pump();
      await tester.tap(confirm);
      await settle(tester);
      expect(fakes.legal.acceptedVersions, hasLength(1));
      expect(fakes.sessions.completedWith?.displayName, 'Selman');
      expect(router.state.uri.path, Routes.today);
    },
  );
}
