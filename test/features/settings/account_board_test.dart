import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/premium/presentation/paywall_screen.dart';
import 'package:atcha/features/settings/presentation/notification_settings_screen.dart';
import 'package:atcha/features/settings/presentation/profile_screen.dart';
import 'package:atcha/features/settings/presentation/safety_screen.dart';
import 'package:atcha/features/settings/presentation/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'account_test.dart' show AccountKit;

/// Pumps [child] with the account fakes in one of the two looks (red = wine,
/// yellow = daylight) and lets art and photos decode.
Future<void> pumpBoard(
  WidgetTester tester,
  AccountKit kit,
  Widget child, {
  AtchaThemeVariant variant = AtchaThemeVariant.red,
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  bool golden = true,
}) async {
  await pumpScreen(
    tester,
    ProviderScope(overrides: await kit.overrides(), child: child),
    device: device,
    variant: variant,
    textScale: textScale,
    forGolden: golden,
  );
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  // The round photos are decoration images: decode them by hand.
  await tester.runAsync(() async {
    final context = tester.element(find.byType(MaterialApp));
    for (final who in ['hilo', 'selo']) {
      await precacheImage(
        AssetImage('assets/atcha/cast/avatar_$who.webp'),
        context,
      );
    }
  });
  await settleImages(tester, finishArtFade: true);
  await tester.pump(const Duration(seconds: 2));
}

Future<void> board(String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
).whenComplete(() => debugDisableShadows = true);

void main() {
  installTolerantGoldenComparator();

  for (final (variant, look) in [
    (AtchaThemeVariant.red, 'red'),
    (AtchaThemeVariant.yellow, 'yellow'),
  ]) {
    testWidgets('settings (the board frame), $look', (tester) async {
      await pumpBoard(
        tester,
        AccountKit(),
        const SettingsScreen(),
        variant: variant,
      );
      expect(tester.takeException(), isNull);
      await boardShot(tester, 'ayarlar-$look');
      await board('settings_$look');
    }, tags: 'golden');

    testWidgets('settings, the whole page, $look', (tester) async {
      await pumpBoard(
        tester,
        AccountKit(),
        const SettingsScreen(),
        variant: variant,
        device: AtchaDevice.standard.withHeight(2300),
      );
      expect(tester.takeException(), isNull);
      await boardShot(tester, 'ayarlar-page-$look');
      await board('settings_page_$look');
    }, tags: 'golden');

    testWidgets('notification settings, $look', (tester) async {
      final kit = AccountKit()..push.state = PushPermission.granted;
      await pumpBoard(
        tester,
        kit,
        const NotificationSettingsScreen(),
        variant: variant,
        device: AtchaDevice.standard.withHeight(1000),
      );
      expect(tester.takeException(), isNull);
      await board('notifications_$look');
    }, tags: 'golden');

    testWidgets('profile, $look', (tester) async {
      await pumpBoard(
        tester,
        AccountKit(),
        const ProfileScreen(),
        variant: variant,
      );
      expect(tester.takeException(), isNull);
      await board('profile_$look');
    }, tags: 'golden');

    testWidgets('safety, $look', (tester) async {
      await pumpBoard(
        tester,
        AccountKit(),
        const SafetyScreen(),
        variant: variant,
      );
      expect(tester.takeException(), isNull);
      await board('safety_$look');
    }, tags: 'golden');

    testWidgets('paywall, $look', (tester) async {
      await pumpBoard(
        tester,
        AccountKit(),
        const PaywallScreen(),
        variant: variant,
        device: AtchaDevice.standard.withHeight(2100),
      );
      expect(tester.takeException(), isNull);
      await board('paywall_$look');
    }, tags: 'golden');

    testWidgets('paywall, premium by partner, $look', (tester) async {
      final kit = AccountKit(
        entitlement: Entitlement(
          isPremium: true,
          purchasedByPartner: true,
          willRenew: true,
          expiresAt: DateTime(2026, 11, 2),
        ),
      );
      await pumpBoard(
        tester,
        kit,
        const PaywallScreen(),
        variant: variant,
        device: AtchaDevice.standard.withHeight(1000),
      );
      expect(tester.takeException(), isNull);
      await board('paywall_active_$look');
    }, tags: 'golden');
  }

  testWidgets('notification settings, denied, red', (tester) async {
    final kit = AccountKit()..push.state = PushPermission.denied;
    await pumpBoard(
      tester,
      kit,
      const NotificationSettingsScreen(),
      device: AtchaDevice.standard.withHeight(1000),
    );
    expect(tester.takeException(), isNull);
    await board('notifications_denied_red');
  }, tags: 'golden');

  testWidgets('paywall, no store, red', (tester) async {
    await pumpBoard(
      tester,
      AccountKit()..store.available = false,
      const PaywallScreen(),
    );
    expect(tester.takeException(), isNull);
    await board('paywall_no_store_red');
  }, tags: 'golden');

  testWidgets('paywall holds at 360 pt and 2x text', (tester) async {
    await pumpBoard(
      tester,
      AccountKit(),
      const PaywallScreen(),
      device: AtchaDevice.small,
      textScale: 2,
      golden: false,
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('premium_selected_plan')), findsOneWidget);
  });
}
