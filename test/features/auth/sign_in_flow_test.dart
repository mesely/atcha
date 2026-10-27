import 'package:atcha/app/router.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/flow_test_kit.dart';

/// The way in, under the real redirect: welcome → email → code → onboarding.
void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  AtButton button(WidgetTester tester, String label) =>
      tester.widget<AtButton>(find.widgetWithText(AtButton, label));

  testWidgets('welcome → email → code → onboarding', (tester) async {
    final fakes = FlowFakes();
    fakes.auth.onVerified = () => fakes.sessions.emit(FlowSessions.fresh());
    final router = await pumpFlowApp(tester, fakes);
    expect(router.state.uri.path, Routes.welcome);

    await tester.tap(find.text('Başlayalım'));
    await settle(tester);
    expect(router.state.uri.path, Routes.auth);

    // Error prevention: nothing to send until the address could work.
    expect(button(tester, 'Kodu gönder').onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'selman@ornek');
    await tester.pump();
    expect(button(tester, 'Kodu gönder').onPressed, isNull);
    await tester.enterText(find.byType(TextField), ' selman@ornek.com ');
    await tester.pump();
    expect(button(tester, 'Kodu gönder').onPressed, isNotNull);

    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    expect(fakes.auth.sentTo, ['selman@ornek.com']);
    expect(router.state.uri.path, Routes.authCode);
    expect(router.state.uri.queryParameters['email'], 'selman@ornek.com');
    // Recognition over recall: the address the code went to.
    expect(find.text('selman@ornek.com'), findsOneWidget);
    expect(find.text('Yeni kod 60 sn sonra'), findsOneWidget);

    // A wrong code: one clear sentence, the field ready again.
    await tester.enterText(find.byType(TextField), '000000');
    await settle(tester);
    expect(
      find.text(
        'Bu kod tutmadı ya da süresi doldu. Yeni bir kod isteyebilirsiniz.',
      ),
      findsOneWidget,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );

    // The right code submits itself at the sixth digit.
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
    expect(fakes.auth.verifyAttempts, ['000000', '123456']);
    expect(router.state.uri.path, Routes.onboarding);
    expect(
      find.text('Size nasıl seslenelim?', findRichText: true),
      findsOneWidget,
    );
  });

  testWidgets('store review sign-in: a passphrase, never an email code', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(800, 1600);
    addTearDown(tester.view.reset);
    final fakes = FlowFakes();
    fakes.auth.onVerified = () => fakes.sessions.emit(FlowSessions.fresh());
    final router = await pumpFlowApp(tester, fakes);
    await tester.tap(find.text('Başlayalım'));
    await settle(tester);
    expect(router.state.uri.path, Routes.auth);
    await tester.enterText(find.byType(TextField), 'inceleme@ornek.com');
    await tester.pump();
    final link = find.byKey(const ValueKey('review-signin'));
    await tester.ensureVisible(link);
    await tester.tap(link);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(
      find.byKey(const ValueKey('review-passphrase')),
      'wrong',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('review-continue')));
    await tester.tap(find.byKey(const ValueKey('review-continue')));
    await settle(tester);
    expect(fakes.auth.reviewAttempts, [('inceleme@ornek.com', 'wrong')]);
    expect(fakes.auth.sentTo, isEmpty);
    expect(router.state.uri.path, Routes.auth);
    // The right one signs in (the server decides who may).
    await tester.enterText(
      find.byKey(const ValueKey('review-passphrase')),
      'right',
    );
    await tester.ensureVisible(find.byKey(const ValueKey('review-continue')));
    await tester.tap(find.byKey(const ValueKey('review-continue')));
    await settle(tester);
    expect(router.state.uri.path, Routes.onboarding);
  });

  testWidgets('resend waits out the cooldown, then sends again', (
    tester,
  ) async {
    final fakes = FlowFakes();
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.verifyCode('selman@ornek.com'),
    );
    expect(router.state.uri.path, Routes.authCode);
    expect(find.text('Yeni kod gönder'), findsNothing);

    fakes.now = fakes.now.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Yeni kod 30 sn sonra'), findsOneWidget);

    fakes.now = fakes.now.add(const Duration(seconds: 30));
    await tester.pump(const Duration(seconds: 1));
    await tester.ensureVisible(find.text('Yeni kod gönder'));
    await tester.pump();
    await tester.tap(find.text('Yeni kod gönder'));
    await settle(tester);
    expect(fakes.auth.sentTo, ['selman@ornek.com']);
    expect(find.text('Yeni kodu gönderdik.'), findsOneWidget);
    expect(find.text('Yeni kod 60 sn sonra'), findsOneWidget);

    await tester.tap(find.text('E-postayı değiştir'));
    await settle(tester);
    expect(router.state.uri.path, Routes.auth);
  });

  testWidgets('"Davet kodum var" on the date step goes straight to the code', (
    tester,
  ) async {
    final fakes = FlowFakes();
    fakes.auth.onVerified = () => fakes.sessions.emit(FlowSessions.fresh());
    final router = await pumpFlowApp(tester, fakes);

    // Both ways in of the welcome lead to the email.
    await tester.tap(find.text('Zaten hesabım var'));
    await settle(tester);
    expect(router.state.uri.path, Routes.auth);

    await tester.enterText(find.byType(TextField), 'selman@ornek.com');
    await tester.pump();
    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '123456');
    await settle(tester);
    expect(router.state.uri.path, Routes.onboarding);

    await tester.enterText(find.byType(TextField), 'Selman');
    await tester.pump();
    await tester.tap(find.text('Devam et'));
    await settle(tester);
    expect(
      find.text('Ne zamandır birliktesiniz?', findRichText: true),
      findsOneWidget,
    );

    // A joiner is not asked when the couple began: straight to the code.
    await tester.ensureVisible(find.text('Davet kodum var'));
    await tester.tap(find.text('Davet kodum var'));
    await settle(tester);
    expect(fakes.prefs.getString('onboarding.connect_intent'), 'enter');
    expect(
      find.text('Davet kodunuzu girin', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.text('Eşinizin gönderdiği 8 karakterlik kodu yazın.'),
      findsOneWidget,
    );
    expect(fakes.couple.created, 0, reason: 'no invite made for a joiner');
  });

  testWidgets('a throttled send explains itself and keeps the address', (
    tester,
  ) async {
    final fakes = FlowFakes();
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.auth,
    );
    fakes.auth.sendFailure = const BackendFailure(BackendCode.rateLimited);
    await tester.enterText(find.byType(TextField), 'selman@ornek.com');
    await tester.pump();
    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    expect(router.state.uri.path, Routes.auth);
    expect(
      find.text(
        'Kısa sürede birkaç kez kod istendi. Bir dakika sonra yeniden deneyebilirsiniz.',
      ),
      findsOneWidget,
    );
    expect(find.text('selman@ornek.com'), findsOneWidget);
  });
}
