@Tags(['golden'])
library;

import 'dart:convert';

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/auth/presentation/welcome_screen.dart';
import 'package:atcha/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// The two frames of the Atölye board that belong to the entry flow:
/// `onb-welcome` and `onb-invite`, in the wine and the daylight look.
/// Output: test/features/onboarding/goldens/atolye_*.png; with
/// `ATOLYE_SHOTS` set, the same renders go to that folder for
/// `tool/v111/compare_board.py`.
void main() {
  Map<String, Object> connectDraft() => {
    'onboarding.draft.v1': jsonEncode({
      'user': TestSessions.me,
      'draft': {
        'step': 2,
        'name': 'Defne',
        'name_saved': true,
        'start': null,
        'long_distance': false,
      },
    }),
  };

  for (final (name, variant) in [
    ('wine', AtchaThemeVariant.red),
    ('sun', AtchaThemeVariant.yellow),
  ]) {
    testWidgets('onb-welcome · $name', (tester) async {
      await pumpFlow(
        tester,
        const WelcomeScreen(),
        FlowFakes(),
        variant: variant,
        forGolden: true,
      );
      await tester.pump(const Duration(milliseconds: 1500));
      await settleImages(tester, finishArtFade: true);
      await boardShot(tester, 'e-onb-welcome-$name');
      await expectFlowGolden(
        tester,
        'atolye_welcome_$name',
        AtchaDevice.standard,
      );
    });

    testWidgets('onb-welcome · pages 2-4 · $name', (tester) async {
      await pumpFlow(
        tester,
        const WelcomeScreen(),
        FlowFakes(),
        variant: variant,
        forGolden: true,
      );
      for (var page = 1; page < WelcomeScreen.pageCount; page++) {
        await tester.drag(find.byType(PageView), const Offset(-400, 0));
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 900));
        await settleImages(tester, finishArtFade: true);
        await boardShot(tester, 'e-onb-welcome-p${page + 1}-$name');
        if (name == 'wine') {
          await expectFlowGolden(
            tester,
            'atolye_welcome_p${page + 1}_$name',
            AtchaDevice.standard,
            settle: false,
          );
        }
      }
      debugDisableShadows = true;
    });

    testWidgets('onb-invite · $name', (tester) async {
      final fakes = FlowFakes(session: FlowSessions.fresh());
      await pumpFlow(
        tester,
        const OnboardingScreen(),
        fakes,
        prefs: connectDraft(),
        variant: variant,
        forGolden: true,
      );
      await tester.pump(const Duration(milliseconds: 600));
      await settleImages(tester, finishArtFade: true);
      await boardShot(tester, 'e-onb-invite-$name');
      await expectFlowGolden(
        tester,
        'atolye_invite_$name',
        AtchaDevice.standard,
      );
    });
  }
}
