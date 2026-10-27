import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';
import '../../onboarding/data/onboarding_draft.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/invite.dart';
import 'connected_moment.dart';
import 'widgets/enter_code_panel.dart';
import 'widgets/invite_panel.dart';

/// `/connect`: for an onboarded user who is still on their own. Manage the
/// pending invite (share, copy, replace, cancel) or enter a partner's code,
/// each on the taped paper of the board's invite screen.
class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key, this.initialMode});

  /// Which half opens first. Null: "Kodu gir" if a code is waiting from a
  /// link or the connect step's "Davet kodum var", else "Davet et".
  final ConnectMode? initialMode;

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  late ConnectMode _mode;
  String? _pendingCode;

  @override
  void initState() {
    super.initState();
    final store = ref.read(onboardingStoreProvider);
    _pendingCode = ref.read(pendingInviteCodeProvider);
    _mode =
        widget.initialMode ??
        (_pendingCode != null || store.connectIntent == ConnectMode.enter
            ? ConnectMode.enter
            : ConnectMode.invite);
    unawaited(store.setConnectIntent(null));
    // Whichever half is open, coming back to the app re-reads the session:
    // the partner may have joined with this user's code meanwhile, and the
    // listener below then shows "Bağlandınız". (The invite half also polls;
    // the code half would otherwise never notice.)
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(ref.read(sessionProvider.notifier).refresh()),
    );
  }

  late final AppLifecycleListener _lifecycle;

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.today);
    }
  }

  Future<void> _joined(JoinResult result, InvitePreview preview) async {
    claimConnectedMoment(ref, result.coupleId, ConnectedSource.joiner);
    await ref.read(sessionProvider.notifier).refresh();
    if (mounted) {
      context.pushReplacement(
        Routes.connectedMoment(restored: result.restored),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final topBar = FlowTopBar(onBack: _back);

    return ConnectedMomentListener(
      onConnected: (_) => context.pushReplacement(Routes.connected),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: switch (_mode) {
          ConnectMode.invite => InvitePanel(
            key: const ValueKey(ConnectMode.invite),
            topBar: topBar,
            title: l10n.connectTitle,
            body: l10n.connectInviteBody,
            source: 'connect',
            manage: true,
            initialInvite: session?.pendingInvite,
            onHaveCode: () => setState(() => _mode = ConnectMode.enter),
          ),
          ConnectMode.enter => EnterCodePanel(
            key: const ValueKey(ConnectMode.enter),
            topBar: topBar,
            title: l10n.connectEnterTitle,
            body: l10n.connectEnterBody,
            initialCode: _pendingCode,
            onJoined: _joined,
            onShowOwnInvite: () => setState(() => _mode = ConnectMode.invite),
          ),
        },
      ),
    );
  }
}
