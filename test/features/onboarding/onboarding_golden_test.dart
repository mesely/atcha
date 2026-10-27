@Tags(['golden'])
library;

import 'dart:convert';

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/onboarding/presentation/onboarding_screen.dart';
import 'package:atcha/features/onboarding/presentation/widgets/date_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';
import '../../helpers/pump.dart';

/// Screen renders of the three onboarding steps and the connect segments.
/// Output: test/features/onboarding/goldens/*.png.
void main() {
  Map<String, Object> draft({
    required int step,
    String name = 'Selman',
    DateTime? start,
    bool longDistance = false,
    String? pendingCode,
  }) => {
    'onboarding.draft.v1': jsonEncode({
      'user': TestSessions.me,
      'draft': {
        'step': step,
        'name': name,
        'name_saved': true,
        'start': start?.toIso8601String(),
        'long_distance': longDistance,
      },
    }),
    'invite.pending_code': ?pendingCode,
  };

  Future<FlowFakes> pumpOnboarding(
    WidgetTester tester, {
    Map<String, Object> prefs = const {},
    AtchaDevice device = AtchaDevice.standard,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
  }) async {
    final fakes = FlowFakes(session: FlowSessions.fresh());
    await pumpFlow(
      tester,
      const OnboardingScreen(),
      fakes,
      prefs: prefs,
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    return fakes;
  }

  group('step 1 · name', () {
    for (final device in [
      AtchaDevice.small,
      AtchaDevice.standard,
      AtchaDevice.large,
    ]) {
      testWidgets('empty ${device.name}', (tester) async {
        await pumpOnboarding(tester, device: device);
        await expectFlowGolden(tester, 'onboarding_name', device);
      });
    }
    testWidgets('typed, sun', (tester) async {
      await pumpOnboarding(tester, variant: AtchaThemeVariant.yellow);
      await tester.enterText(find.byType(TextField), 'Selman');
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(
        tester,
        'onboarding_name_typed_sun',
        AtchaDevice.standard,
      );
    });
    testWidgets('text 2.0', (tester) async {
      await pumpOnboarding(tester, textScale: 2);
      await expectFlowGolden(
        tester,
        'onboarding_name_text2x',
        AtchaDevice.standard,
      );
    });
  });

  group('step 2 · us', () {
    testWidgets('no date yet', (tester) async {
      await pumpOnboarding(tester, prefs: draft(step: 1));
      await expectFlowGolden(
        tester,
        'onboarding_us_empty',
        AtchaDevice.standard,
      );
    });
    for (final (look, variant) in [
      ('wine', AtchaThemeVariant.red),
      ('sun', AtchaThemeVariant.yellow),
    ]) {
      testWidgets('date chosen $look', (tester) async {
        await pumpOnboarding(
          tester,
          variant: variant,
          prefs: draft(
            step: 1,
            start: DateTime(2023, 5, 14),
            longDistance: true,
          ),
        );
        await expectFlowGolden(
          tester,
          'onboarding_us_date_$look',
          AtchaDevice.standard,
        );
      });
    }
    testWidgets('date chosen small', (tester) async {
      await pumpOnboarding(
        tester,
        device: AtchaDevice.small,
        prefs: draft(step: 1, start: DateTime(2023, 5, 14)),
      );
      await expectFlowGolden(tester, 'onboarding_us_date', AtchaDevice.small);
    });
    testWidgets('date sheet', (tester) async {
      await pumpOnboarding(
        tester,
        prefs: draft(step: 1, start: DateTime(2023, 5, 14)),
      );
      await tester.tap(find.byType(StartDateField));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(
        tester,
        'onboarding_us_sheet',
        AtchaDevice.standard,
      );
    });
  });

  group('step 3 · connect', () {
    for (final device in [
      AtchaDevice.small,
      AtchaDevice.standard,
      AtchaDevice.large,
    ]) {
      testWidgets('invite ${device.name}', (tester) async {
        await pumpOnboarding(tester, device: device, prefs: draft(step: 2));
        await expectFlowGolden(tester, 'onboarding_connect_invite', device);
      });
    }
    testWidgets('invite sun', (tester) async {
      await pumpOnboarding(
        tester,
        variant: AtchaThemeVariant.yellow,
        prefs: draft(step: 2),
      );
      await expectFlowGolden(
        tester,
        'onboarding_connect_invite_sun',
        AtchaDevice.standard,
      );
    });
    testWidgets('invite text 2.0', (tester) async {
      await pumpOnboarding(tester, textScale: 2, prefs: draft(step: 2));
      await expectFlowGolden(
        tester,
        'onboarding_connect_invite_text2x',
        AtchaDevice.standard,
      );
    });
    testWidgets('invite shared', (tester) async {
      await pumpOnboarding(tester, prefs: draft(step: 2));
      await tester.tap(find.text('Bağlantıyı paylaş'));
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(
        tester,
        'onboarding_connect_shared',
        AtchaDevice.standard,
      );
    });
    testWidgets('enter code, empty', (tester) async {
      await pumpOnboarding(tester, prefs: draft(step: 2));
      await tester.tap(find.text('Davet kodum var'));
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(
        tester,
        'onboarding_connect_enter',
        AtchaDevice.standard,
      );
    });
    testWidgets('enter code, typing', (tester) async {
      await pumpOnboarding(tester, prefs: draft(step: 2));
      await tester.tap(find.text('Davet kodum var'));
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField), 'h3l-a');
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(
        tester,
        'onboarding_connect_enter_typing',
        AtchaDevice.standard,
      );
    });
    testWidgets('enter code, invalid', (tester) async {
      await pumpOnboarding(tester, prefs: draft(step: 2));
      await tester.tap(find.text('Davet kodum var'));
      await tester.pump(const Duration(seconds: 1));
      await tester.enterText(find.byType(TextField), 'ZZZZ9999');
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(
        tester,
        'onboarding_connect_enter_invalid',
        AtchaDevice.standard,
      );
    });
    for (final textScale in [1.0, 2.0]) {
      testWidgets('deep-linked code, preview x$textScale', (tester) async {
        await pumpOnboarding(
          tester,
          textScale: textScale,
          prefs: draft(step: 2, pendingCode: 'H3LALX9Q'),
        );
        await tester.pump(const Duration(seconds: 1));
        await expectFlowGolden(
          tester,
          textScale == 1
              ? 'onboarding_connect_preview'
              : 'onboarding_connect_preview_text2x',
          AtchaDevice.standard,
        );
      });
    }
    testWidgets('joined: the moment inside onboarding', (tester) async {
      await pumpOnboarding(
        tester,
        prefs: draft(step: 2, pendingCode: 'H3LALX9Q'),
      );
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Katıl'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      await expectFlowGolden(
        tester,
        'onboarding_connected',
        AtchaDevice.standard,
      );
    });
  });

  group('before finishing', () {
    testWidgets('adult and terms, asked once (sheet)', (tester) async {
      final fakes = await pumpOnboarding(tester, prefs: draft(step: 2));
      fakes.legal.accepted = false;
      await tester.tap(find.text('Önce tek başıma bakayım'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('18 yaşındayım veya daha büyüğüm.'));
      await tester.pump(const Duration(milliseconds: 300));
      await expectFlowGolden(
        tester,
        'onboarding_legal_sheet',
        AtchaDevice.standard,
      );
    });
    testWidgets('adult and terms, sun', (tester) async {
      final fakes = await pumpOnboarding(
        tester,
        variant: AtchaThemeVariant.yellow,
        prefs: draft(step: 2),
      );
      fakes.legal.accepted = false;
      await tester.tap(find.text('Önce tek başıma bakayım'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(
        tester,
        'onboarding_legal_sheet_sun',
        AtchaDevice.standard,
      );
    });
  });
}
