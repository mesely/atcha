// Regression tests for the joining partner's way in (MVP P0s):
//
//  1. "Davet kodum var" (on the date step, on the connect step) always lands
//     on code entry (EnterCodePanel), never on the share-my-code half, whether
//     the user is new, resuming, or already onboarded.
//  2. A joiner is not asked when the couple began: that date belongs to the
//     couple they join.
//  3. The connected moment shows the shared couple's date as the server has
//     it after the join, and no made-up day count when there is none.
import 'package:atcha/app/router.dart';
import 'package:atcha/features/couple/presentation/widgets/enter_code_panel.dart';
import 'package:atcha/features/couple/presentation/widgets/invite_panel.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> signInFromWelcome(WidgetTester tester) async {
    await tester.tap(find.text('Zaten hesabım var'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'hilal@ornek.com');
    await tester.pump();
    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
  }

  Future<void> nameStep(WidgetTester tester, [String name = 'Selman']) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.pump();
    await tester.tap(find.text('Devam et'));
    await settle(tester);
  }

  void expectCodeEntryFirst() {
    expect(find.byType(EnterCodePanel), findsOneWidget);
    expect(find.byType(InvitePanel), findsNothing);
    expect(
      find.text('Eşinizin gönderdiği 8 karakterlik kodu yazın.'),
      findsOneWidget,
    );
  }

  testWidgets('welcome → auth → name → "Davet kodum var" → code entry, '
      'no date asked, join keeps the inviter\'s date', (tester) async {
    final fakes = FlowFakes();
    fakes.auth.onVerified = () => fakes.sessions.emit(FlowSessions.fresh());
    // The server links Selman into Hilal's couple, which began 14 May 2023.
    fakes.couple.onAccepted = () =>
        fakes.sessions.snapshot = FlowSessions.joinedHilal(
          fakes.sessions.snapshot!,
          relationshipStart: DateTime(2023, 5, 14),
        );
    final router = await pumpFlowApp(tester, fakes);

    await signInFromWelcome(tester);
    expect(router.state.uri.path, Routes.onboarding);
    await nameStep(tester);

    // The date step offers the way past itself: the date is the couple's.
    await tester.ensureVisible(find.text('Davet kodum var'));
    await tester.tap(find.text('Davet kodum var'));
    await settle(tester);
    expectCodeEntryFirst();
    expect(fakes.couple.created, 0, reason: 'no invite made for a joiner');
    expect(fakes.onboarding.savedCouples, isEmpty);

    // Back goes to the name, forward comes back to the code.
    await tester.tap(find.bySemanticsLabel('Geri'));
    await settle(tester);
    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expectCodeEntryFirst();

    await tester.enterText(find.byType(TextField), 'h3lalx9q');
    await settle(tester);
    expect(
      find.text('Hilal size bir soru bıraktı.', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(fakes.couple.accepted, ['H3LALX9Q']);
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);

    await tester.tap(find.text('Devam et'));
    await settle(tester);
    final done = fakes.sessions.completedWith!;
    expect(done.relationshipStart, isNull, reason: 'never overwrite theirs');
    expect(done.longDistance, isNull, reason: 'the couple keeps its own');
    expect(router.state.uri.path, Routes.today);
    expect(fakes.prefs.getString('onboarding.connect_intent'), isNull);
  });

  testWidgets('a couple with no date yet: no made-up day count', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    fakes.couple.onAccepted = () => fakes.sessions.snapshot =
        FlowSessions.joinedHilal(fakes.sessions.snapshot!);
    await pumpFlowApp(
      tester,
      fakes,
      prefs: {'onboarding.connect_intent': 'enter'},
    );
    await nameStep(tester);
    expectCodeEntryFirst();
    await tester.enterText(find.byType(TextField), 'h3lalx9q');
    await settle(tester);
    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(find.text('Bağlandınız.', findRichText: true), findsOneWidget);
    expect(find.text('Artık aynı alandasınız.'), findsOneWidget);
    expect(find.textContaining('gündür'), findsNothing);
    expect(find.text('Hikâyeniz bugün başlıyor.'), findsNothing);
  });

  testWidgets('the moment waits for the linked snapshot (a stale first '
      'refresh never shows a wrong count)', (tester) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(
      tester,
      fakes,
      prefs: {'onboarding.connect_intent': 'enter'},
    );
    await nameStep(tester);
    await tester.enterText(find.byType(TextField), 'h3lalx9q');
    await settle(tester);
    // The link shows up only on the second read after the join.
    final before = fakes.sessions.snapshot!;
    fakes.couple.onAccepted = () {
      final accepted = fakes.sessions.fetchCount;
      fakes.sessions.onFetch = (count) {
        if (count - accepted >= 2) {
          fakes.sessions.snapshot = FlowSessions.joinedHilal(
            before,
            relationshipStart: DateTime(2023, 5, 14),
          );
        }
      };
    };
    await tester.tap(find.text('Katıl'));
    await settle(tester);
    expect(find.text('1.237 gündür birliktesiniz.'), findsOneWidget);
  });

  testWidgets('resuming a joiner\'s onboarding opens on code entry', (
    tester,
  ) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(
      tester,
      fakes,
      prefs: {
        'onboarding.connect_intent': 'enter',
        // Saved by an older build on the date step.
        'onboarding.draft.v1':
            '{"user":"${TestSessions.me}","draft":{"step":1,"name":"Selman",'
            '"name_saved":true}}',
      },
    );
    expect(
      find.text('Ne zamandır birliktesiniz?', findRichText: true),
      findsNothing,
    );
    expectCodeEntryFirst();
  });

  testWidgets('switching halves is remembered for the resume', (tester) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(
      tester,
      fakes,
      prefs: {'onboarding.connect_intent': 'enter'},
    );
    await nameStep(tester);
    await tester.tap(find.text('Eşimi ben davet edeyim'));
    await settle(tester);
    expect(find.byType(InvitePanel), findsOneWidget);
    expect(fakes.prefs.getString('onboarding.connect_intent'), isNull);
    await tester.tap(find.text('Davet kodum var'));
    await settle(tester);
    expectCodeEntryFirst();
    expect(fakes.prefs.getString('onboarding.connect_intent'), 'enter');
  });

  testWidgets('already onboarded and on their own, with the code intent '
      'saved: /connect opens on code entry, not the share screen', (
    tester,
  ) async {
    final fakes = FlowFakes(session: TestSessions.solo());
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.connect,
      prefs: {'onboarding.connect_intent': 'enter'},
    );
    expect(router.state.uri.path, Routes.connect);
    expectCodeEntryFirst();
    expect(fakes.couple.created, 0);
    // Used up: a later "Eşinizi davet edin" opens the invite half.
    expect(fakes.prefs.getString('onboarding.connect_intent'), isNull);
  });

  testWidgets('signed in: /connect?mode=enter opens code entry', (
    tester,
  ) async {
    final fakes = FlowFakes(session: TestSessions.solo());
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.connectEnter,
    );
    expect(router.state.uri.path, Routes.connect);
    expectCodeEntryFirst();
  });

  testWidgets('the inviter\'s date reaches the couple when they leave the '
      'date step, before any invite exists', (tester) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(tester, fakes);
    await nameStep(tester);
    expect(
      find.text('Ne zamandır birliktesiniz?', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text('Tarihi sonra eklerim'));
    await settle(tester);
    expect(fakes.onboarding.savedCouples, [(null, false)]);
    expect(find.byType(InvitePanel), findsOneWidget);
  });

  testWidgets('a pending link joiner also skips the date step', (tester) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlowApp(tester, fakes, initialLocation: '/join/h3la-lx9q');
    await nameStep(tester);
    expect(
      find.text('Ne zamandır birliktesiniz?', findRichText: true),
      findsNothing,
    );
    expect(
      find.text('Hilal size bir soru bıraktı.', findRichText: true),
      findsOneWidget,
    );
  });

  test('joinedHilal keeps the couple\'s own date', () {
    final s = FlowSessions.joinedHilal(
      FlowSessions.fresh(),
      relationshipStart: DateTime(2023, 5, 14),
    );
    expect(s.isConnected, isTrue);
    expect(s.couple!.status, CoupleStatus.active);
    expect(s.couple!.relationshipStart, DateTime(2023, 5, 14));
  });
}
