@Tags(['golden'])
library;

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/couple/presentation/connect_screen.dart';
import 'package:atcha/features/couple/presentation/connected_moment.dart';
import 'package:atcha/features/couple/presentation/join_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/flow_test_kit.dart';
import '../../helpers/pump.dart';

/// Screen renders of joining, managing an invite, and the connected moment.
/// Output: test/features/couple/goldens/*.png.
void main() {
  const devices = [AtchaDevice.small, AtchaDevice.standard, AtchaDevice.large];
  const hilalsCode = 'H3LALX9Q';

  group('join', () {
    testWidgets('signed out, wine', (tester) async {
      await pumpFlow(
        tester,
        const JoinScreen(code: hilalsCode),
        FlowFakes(),
        forGolden: true,
      );
      await expectFlowGolden(tester, 'join_signed_out', AtchaDevice.standard);
    });
    testWidgets('signed out, sun small', (tester) async {
      await pumpFlow(
        tester,
        const JoinScreen(code: hilalsCode),
        FlowFakes(),
        device: AtchaDevice.small,
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'join_signed_out_sun', AtchaDevice.small);
    });

    for (final device in devices) {
      testWidgets('preview ${device.name}', (tester) async {
        await pumpFlow(
          tester,
          const JoinScreen(code: hilalsCode),
          FlowFakes(session: TestSessions.solo()),
          device: device,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'join_preview', device);
      });
    }
    testWidgets('preview sun', (tester) async {
      await pumpFlow(
        tester,
        const JoinScreen(code: hilalsCode),
        FlowFakes(session: TestSessions.solo()),
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'join_preview_sun', AtchaDevice.standard);
    });
    testWidgets('preview text 2.0', (tester) async {
      await pumpFlow(
        tester,
        const JoinScreen(code: hilalsCode),
        FlowFakes(session: TestSessions.solo()),
        textScale: 2,
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'join_preview_text2x',
        AtchaDevice.standard,
      );
    });

    final previewProblems = <String, AppFailure?>{
      'invalid': null, // unknown code
      'expired': const BackendFailure(BackendCode.inviteExpired),
      'own': const BackendFailure(BackendCode.inviteOwn),
      'rate_limited': const BackendFailure(BackendCode.rateLimited),
      'offline': const OfflineFailure(),
    };
    for (final MapEntry(key: name, value: failure) in previewProblems.entries) {
      testWidgets('problem: $name', (tester) async {
        final fakes = FlowFakes(session: TestSessions.solo());
        fakes.couple.previewFailure = failure;
        await pumpFlow(
          tester,
          JoinScreen(code: failure == null ? 'ZZZZ9999' : hilalsCode),
          fakes,
          forGolden: true,
        );
        await expectFlowGolden(
          tester,
          'join_problem_$name',
          AtchaDevice.standard,
        );
      });
    }
    testWidgets('problem: already connected', (tester) async {
      await pumpFlow(
        tester,
        const JoinScreen(code: hilalsCode),
        FlowFakes(session: TestSessions.connected()),
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'join_problem_already_connected',
        AtchaDevice.standard,
      );
    });
    testWidgets('problem: unavailable (at join)', (tester) async {
      final fakes = FlowFakes(session: TestSessions.solo());
      fakes.couple.acceptFailure = const BackendFailure(
        BackendCode.inviteUnavailable,
      );
      await pumpFlow(
        tester,
        const JoinScreen(code: hilalsCode),
        fakes,
        forGolden: true,
      );
      await tester.tap(find.text('Katıl'));
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(
        tester,
        'join_problem_unavailable',
        AtchaDevice.standard,
      );
    });
  });

  group('connect', () {
    for (final device in devices) {
      testWidgets('pending ${device.name}', (tester) async {
        await pumpFlow(
          tester,
          const ConnectScreen(),
          FlowFakes(session: FlowSessions.soloWithInvite()),
          device: device,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'connect_pending', device);
      });
    }
    testWidgets('pending sun', (tester) async {
      await pumpFlow(
        tester,
        const ConnectScreen(),
        FlowFakes(session: FlowSessions.soloWithInvite()),
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'connect_pending_sun',
        AtchaDevice.standard,
      );
    });
    testWidgets('pending text 2.0', (tester) async {
      await pumpFlow(
        tester,
        const ConnectScreen(),
        FlowFakes(session: FlowSessions.soloWithInvite()),
        textScale: 2,
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'connect_pending_text2x',
        AtchaDevice.standard,
      );
    });
    testWidgets('cancel confirmation', (tester) async {
      await pumpFlow(
        tester,
        const ConnectScreen(),
        FlowFakes(session: FlowSessions.soloWithInvite()),
        forGolden: true,
      );
      await tester.tap(find.text('Daveti iptal et'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(
        tester,
        'connect_cancel_confirm',
        AtchaDevice.standard,
      );
    });
    testWidgets('cancelled', (tester) async {
      await pumpFlow(
        tester,
        const ConnectScreen(),
        FlowFakes(session: FlowSessions.soloWithInvite()),
        forGolden: true,
      );
      await tester.tap(find.text('Daveti iptal et'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('Daveti iptal et').last);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(tester, 'connect_cancelled', AtchaDevice.standard);
      // Let the toast leave.
      await tester.pump(const Duration(seconds: 4));
    });
    testWidgets('enter a code', (tester) async {
      await pumpFlow(
        tester,
        const ConnectScreen(),
        FlowFakes(session: FlowSessions.soloWithInvite()),
        forGolden: true,
      );
      await tester.tap(find.text('Davet kodum var'));
      await tester.pump(const Duration(seconds: 1));
      await expectFlowGolden(tester, 'connect_enter', AtchaDevice.standard);
    });
  });

  group('connected moment', () {
    for (final device in devices) {
      testWidgets('final frame ${device.name}', (tester) async {
        await pumpFlow(
          tester,
          const PartnerConnectedScreen(),
          FlowFakes(session: FlowSessions.justConnected()),
          device: device,
          forGolden: true,
        );
        await expectFlowGolden(tester, 'connected_days', device);
      });
    }
    testWidgets('final frame sun', (tester) async {
      await pumpFlow(
        tester,
        const PartnerConnectedScreen(),
        FlowFakes(session: FlowSessions.justConnected()),
        variant: AtchaThemeVariant.yellow,
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'connected_days_sun',
        AtchaDevice.standard,
      );
    });
    testWidgets('text 2.0', (tester) async {
      await pumpFlow(
        tester,
        const PartnerConnectedScreen(),
        FlowFakes(session: FlowSessions.justConnected()),
        textScale: 2,
        forGolden: true,
      );
      await expectFlowGolden(tester, 'connected_text2x', AtchaDevice.standard);
    });
    testWidgets('restored space', (tester) async {
      await pumpFlow(
        tester,
        const PartnerConnectedScreen(restored: true),
        FlowFakes(session: FlowSessions.justConnected()),
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'connected_restored',
        AtchaDevice.standard,
      );
    });
    testWidgets('the pair arriving (mid-sequence)', (tester) async {
      await pumpFlow(
        tester,
        const PartnerConnectedScreen(),
        FlowFakes(session: FlowSessions.justConnected()),
        pumpFor: const Duration(milliseconds: 1000),
        forGolden: true,
      );
      await expectFlowGolden(
        tester,
        'connected_midway',
        AtchaDevice.standard,
        settle: false,
      );
    });
  });
}
