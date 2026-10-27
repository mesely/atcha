@Tags(['golden'])
library;

import 'dart:async';

import 'package:atcha/app/splash_screen.dart';
import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/auth/data/auth_repository.dart';
import 'package:atcha/features/auth/presentation/sign_in_screen.dart';
import 'package:atcha/features/auth/presentation/verify_code_screen.dart';
import 'package:atcha/features/auth/presentation/welcome_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/flow_test_kit.dart';
import '../../helpers/pump.dart';

/// Screen renders of welcome, sign-in and code entry, for the Visual Critic
/// loop. Output: test/features/auth/goldens/*.png.
void main() {
  const devices = [AtchaDevice.small, AtchaDevice.standard, AtchaDevice.large];

  group('welcome', () {
    for (final device in devices) {
      testWidgets('wine ${device.name}', (tester) async {
        await pumpFlow(
          tester,
          const WelcomeScreen(),
          FlowFakes(),
          device: device,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'welcome_wine', device);
      });
    }
    testWidgets('sun', (tester) async {
      await pumpFlow(
        tester,
        const WelcomeScreen(),
        FlowFakes(),
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'welcome_sun', AtchaDevice.standard);
    });
    testWidgets('text 2.0', (tester) async {
      await pumpFlow(
        tester,
        const WelcomeScreen(),
        FlowFakes(),
        textScale: 2,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'welcome_text2x', AtchaDevice.standard);
    });
    testWidgets('mid-sequence', (tester) async {
      await pumpFlow(
        tester,
        const WelcomeScreen(),
        FlowFakes(),
        pumpFor: const Duration(milliseconds: 420),
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'welcome_midway',
        AtchaDevice.standard,
        settle: false,
      );
    });
  });

  group('sign in', () {
    for (final device in devices) {
      testWidgets('idle ${device.name}', (tester) async {
        await pumpFlow(
          tester,
          const SignInScreen(),
          FlowFakes(),
          device: device,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'signin_idle', device);
      });
    }
    testWidgets('idle sun', (tester) async {
      await pumpFlow(
        tester,
        const SignInScreen(),
        FlowFakes(),
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'signin_idle_sun', AtchaDevice.standard);
    });
    testWidgets('text 2.0', (tester) async {
      await pumpFlow(
        tester,
        const SignInScreen(),
        FlowFakes(),
        textScale: 2,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'signin_text2x', AtchaDevice.standard);
    });
    testWidgets('incomplete address after leaving the field', (tester) async {
      await pumpFlow(
        tester,
        const SignInScreen(),
        FlowFakes(),
        forGolden: true,
      );
      await tester.enterText(find.byType(TextField), 'selman@ornek');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(tester, 'signin_invalid', AtchaDevice.standard);
    });
    testWidgets('sending', (tester) async {
      final fakes = FlowFakes();
      fakes.auth.sendGate = Completer<void>();
      await pumpFlow(tester, const SignInScreen(), fakes, forGolden: true);
      await tester.enterText(find.byType(TextField), 'selman@ornek.com');
      await tester.pump();
      await tester.tap(find.text('Kodu gönder'));
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(tester, 'signin_loading', AtchaDevice.standard);
    });
    testWidgets('rate limited', (tester) async {
      final fakes = FlowFakes();
      fakes.auth.sendFailure = const BackendFailure(BackendCode.rateLimited);
      await pumpFlow(tester, const SignInScreen(), fakes, forGolden: true);
      await tester.enterText(find.byType(TextField), 'selman@ornek.com');
      await tester.pump();
      await tester.tap(find.text('Kodu gönder'));
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(tester, 'signin_error', AtchaDevice.standard);
    });
    testWidgets('with Apple and Google', (tester) async {
      await pumpFlow(
        tester,
        const SignInScreen(
          providers: [SocialProvider.apple, SocialProvider.google],
        ),
        FlowFakes(),
        forGolden: true,
      );
      await expectFlowGolden(tester, 'signin_providers', AtchaDevice.standard);
    });
  });

  group('verify code', () {
    const email = 'selman@ornek.com';
    for (final device in [AtchaDevice.small, AtchaDevice.standard]) {
      testWidgets('cooldown ${device.name}', (tester) async {
        await pumpFlow(
          tester,
          const VerifyCodeScreen(email: email),
          FlowFakes(),
          device: device,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'verify_cooldown', device);
      });
    }
    testWidgets('sun, partly typed', (tester) async {
      await pumpFlow(
        tester,
        const VerifyCodeScreen(email: email),
        FlowFakes(),
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await tester.enterText(find.byType(TextField), '482');
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(tester, 'verify_typing_sun', AtchaDevice.standard);
    });
    testWidgets('wrong code', (tester) async {
      await pumpFlow(
        tester,
        const VerifyCodeScreen(email: email),
        FlowFakes(),
        forGolden: true,
      );
      await tester.enterText(find.byType(TextField), '000000');
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(tester, 'verify_error', AtchaDevice.standard);
    });
    testWidgets('resend available', (tester) async {
      final fakes = FlowFakes();
      await pumpFlow(
        tester,
        const VerifyCodeScreen(email: email),
        fakes,
        forGolden: true,
      );
      fakes.now = fakes.now.add(const Duration(seconds: 61));
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(tester, 'verify_resend', AtchaDevice.standard);
    });
    testWidgets('text 2.0', (tester) async {
      await pumpFlow(
        tester,
        const VerifyCodeScreen(email: email),
        FlowFakes(),
        textScale: 2,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'verify_text2x', AtchaDevice.standard);
    });
  });

  group('splash', () {
    for (final (look, variant) in [
      ('wine', AtchaThemeVariant.red),
      ('sun', AtchaThemeVariant.yellow),
    ]) {
      testWidgets('loading · $look', (tester) async {
        final fakes = FlowFakes(session: FlowSessions.fresh());
        fakes.sessions.fetchGate = Completer<void>();
        await pumpFlow(
          tester,
          const SplashScreen(),
          fakes,
          variant: variant,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'splash_$look', AtchaDevice.standard);
      });
    }
    testWidgets('the first load failed', (tester) async {
      // No cached session and a fetch that throws: say so, offer retry.
      final fakes = FlowFakes(session: FlowSessions.fresh());
      fakes.sessions.onFetch = (_) => throw const OfflineFailure();
      await pumpFlow(tester, const SplashScreen(), fakes, forGolden: true);
      await expectFlowGolden(
        tester,
        'splash_failed_wine',
        AtchaDevice.standard,
      );
    });
  });
}
