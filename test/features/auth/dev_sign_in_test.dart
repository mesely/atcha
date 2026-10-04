// DEV-only instant sign-in for the seeded local couple: the locks, and
// both ways in (type the email, or tap the account).
import 'package:atcha/app/router.dart';
import 'package:atcha/features/auth/data/dev_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';

void main() {
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  group('locks', () {
    test('only a backend on this machine (or the emulator host) counts', () {
      for (final url in [
        'http://127.0.0.1:55321',
        'http://localhost:54321',
        'http://10.0.2.2:55321',
        'http://api.localhost:8000',
      ]) {
        expect(DevSignIn.isLocalBackend(url), isTrue, reason: url);
      }
      for (final url in [
        'https://abcdefghijklmnopqrst.supabase.co',
        'https://127.0.0.1.example.com',
        '',
        'not a url',
      ]) {
        expect(DevSignIn.isLocalBackend(url), isFalse, reason: url);
      }
    });

    test('this test build (no SUPABASE_URL) never offers it', () {
      expect(DevSignIn.enabled, isFalse);
    });

    test('exactly the two seeded accounts', () {
      expect(DevSignIn.accountFor(' SLMNYLMZ2002@gmail.com ')?.name, 'Selman');
      expect(DevSignIn.accountFor('hilalsayarr5@gmail.com')?.name, 'Hilal');
      expect(DevSignIn.accountFor('someone@gmail.com'), isNull);
    });
  });

  testWidgets('typing a seeded email goes straight in: no code is sent', (
    tester,
  ) async {
    final fakes = FlowFakes()..devSignIn = true;
    fakes.auth.onVerified = () => fakes.sessions.emit(TestSessions.connected());
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.auth,
    );
    await tester.enterText(find.byType(TextField), 'hilalsayarr5@gmail.com');
    await tester.pump();
    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    expect(fakes.auth.devSignIns, ['hilalsayarr5@gmail.com']);
    expect(fakes.auth.sentTo, isEmpty);
    expect(router.state.uri.path, Routes.today);
  });

  testWidgets('one tap per seeded account', (tester) async {
    final fakes = FlowFakes()..devSignIn = true;
    fakes.auth.onVerified = () => fakes.sessions.emit(TestSessions.connected());
    final router = await pumpFlowApp(
      tester,
      fakes,
      initialLocation: Routes.auth,
    );
    expect(find.text('Hilal olarak gir'), findsOneWidget);
    await tester.ensureVisible(find.text('Selman olarak gir'));
    await tester.tap(find.text('Selman olarak gir'));
    await settle(tester);
    expect(fakes.auth.devSignIns, ['slmnylmz2002@gmail.com']);
    expect(router.state.uri.path, Routes.today);
  });

  testWidgets('off (every non-debug or hosted build): no shortcut, the '
      'same emails get a code like anyone', (tester) async {
    final fakes = FlowFakes();
    await pumpFlowApp(tester, fakes, initialLocation: Routes.auth);
    expect(find.text('Selman olarak gir'), findsNothing);
    await tester.enterText(find.byType(TextField), 'slmnylmz2002@gmail.com');
    await tester.pump();
    await tester.tap(find.text('Kodu gönder'));
    await settle(tester);
    expect(fakes.auth.devSignIns, isEmpty);
    expect(fakes.auth.sentTo, ['slmnylmz2002@gmail.com']);
  });
}
