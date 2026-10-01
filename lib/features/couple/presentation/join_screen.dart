import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';
import '../../onboarding/data/onboarding_draft.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/couple_repository.dart';
import '../domain/invite.dart';
import 'connected_moment.dart';
import 'join_flow.dart';
import 'widgets/invite_views.dart';
import 'widgets/pair_mark.dart';

/// `/join/<code>`, where invite links land.
///
///   signed out     → keep the code, ask to sign in
///   not onboarded  → keep the code, continue onboarding (it opens there)
///   onboarded      → whose invite → "Katıl" → the connected moment
///
/// Every problem gets one sentence and one way forward.
class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends ConsumerState<JoinScreen> {
  late final String _code = normalizeInviteCode(widget.code);
  late final JoinFlow _flow;
  bool _routed = false;
  bool _finishing = false;

  @override
  void initState() {
    super.initState();
    _flow = JoinFlow(() => ref.read(coupleRepositoryProvider))
      ..addListener(_rebuild);
    // Deferred: routing writes providers and navigates, neither of which
    // may happen while the tree is building.
    ref.listenManual<AsyncValue<SessionSnapshot?>>(
      sessionProvider,
      (_, next) => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _route(next);
      }),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _flow
      ..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// Decides once, from the first session snapshot, what this visit is.
  void _route(AsyncValue<SessionSnapshot?> session) {
    if (_routed || !session.hasValue) return;
    _routed = true;
    final snapshot = session.value;
    final pending = ref.read(pendingInviteCodeProvider.notifier);
    if (snapshot == null) {
      unawaited(pending.set(_code));
      return;
    }
    if (!snapshot.onboarded) {
      unawaited(pending.set(_code));
      context.go(Routes.onboarding);
      return;
    }
    // The code is in the URL now; nothing else needs to remember it.
    unawaited(pending.clear());
    if (snapshot.isConnected) {
      _flow.fail(_code, JoinProblem.alreadyConnected);
    } else {
      unawaited(_flow.preview(_code));
    }
  }

  Future<void> _accept() async {
    final result = await _flow.accept();
    if (result == null || !mounted) return;
    setState(() => _finishing = true);
    claimConnectedMoment(ref, result.coupleId, ConnectedSource.joiner);
    await ref.read(sessionProvider.notifier).refresh();
    if (mounted) context.go(Routes.connectedMoment(restored: result.restored));
  }

  Future<void> _enterAnotherCode() async {
    await ref.read(onboardingStoreProvider).setConnectIntent(ConnectMode.enter);
    if (mounted) context.go(Routes.connect);
  }

  void _close() {
    final signedIn = ref.read(sessionProvider).value != null;
    context.go(signedIn ? Routes.today : Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionProvider);
    final session = sessionState.value;
    final topBar = Align(
      alignment: AlignmentDirectional.centerStart,
      child: AtchaIconButton(
        icon: AtchaIcons.close,
        semanticLabel: context.l10n.commonClose,
        onPressed: _close,
      ),
    );
    final Widget body;
    if (!sessionState.hasValue) {
      // Opened from a cold start: the session is still loading.
      body = FlowLayout(
        topBar: topBar,
        children: [_PreviewSkeleton(label: context.l10n.joinChecking)],
      );
    } else if (session == null) {
      body = _SignedOutJoin(
        topBar: topBar,
        code: _code,
        // `go`, not `push`: the code is stashed, and the redirect after
        // sign-in only looks at the bottom of the stack, which must be an
        // entry screen for it to forward to the invite.
        onSignIn: () => context.go(Routes.auth),
      );
    } else if (!session.onboarded) {
      body = const SizedBox.shrink();
    } else {
      body = _OnboardedJoin(
        topBar: topBar,
        state: _flow.value,
        yourName: session.me.firstName,
        finishing: _finishing,
        onJoin: _accept,
        onRetry: _flow.retry,
        onEnterAnother: _enterAnotherCode,
        onShowOwnInvite: () => context.go(Routes.connect),
        onToday: () => context.go(Routes.today),
        onSettings: () => context.go(Routes.settings),
      );
    }
    return Scaffold(body: body);
  }
}

class _SignedOutJoin extends StatelessWidget {
  const _SignedOutJoin({
    required this.topBar,
    required this.code,
    required this.onSignIn,
  });

  final Widget topBar;
  final String code;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    return FlowLayout(
      topBar: topBar,
      actions: [
        AtchaButton.primary(label: l10n.joinSignIn, onPressed: onSignIn),
      ],
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: PairMark(
            size: AtchaSpace.x3l + AtchaSpace.sm,
            reserveTravel: false,
          ),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        FlowHeader(
          title: l10n.joinSignedOutTitle,
          body: l10n.joinSignedOutBody,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        Container(height: AtchaSpace.hairline, color: colors.borderSubtle),
        const SizedBox(height: AtchaSpace.lg),
        Eyebrow(l10n.connectCodeFieldLabel),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          label: l10n.connectCodeSemantics(spellInviteCode(code)),
          excludeSemantics: true,
          child: Text(
            formatInviteCode(code),
            style: type
                .tabular(type.quote)
                .copyWith(color: colors.textPrimary, letterSpacing: 1),
          ),
        ),
      ],
    );
  }
}

class _OnboardedJoin extends StatelessWidget {
  const _OnboardedJoin({
    required this.topBar,
    required this.state,
    required this.yourName,
    required this.finishing,
    required this.onJoin,
    required this.onRetry,
    required this.onEnterAnother,
    required this.onShowOwnInvite,
    required this.onToday,
    required this.onSettings,
  });

  final Widget topBar;
  final JoinState state;
  final String yourName;
  final bool finishing;
  final VoidCallback onJoin;
  final VoidCallback onRetry;
  final VoidCallback onEnterAnother;
  final VoidCallback onShowOwnInvite;
  final VoidCallback onToday;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    switch (state) {
      case JoinIdle() || JoinPreviewing():
        return FlowLayout(
          topBar: topBar,
          actions: [
            AtchaButton.primary(
              label: l10n.connectJoin,
              loading: true,
              onPressed: null,
            ),
          ],
          children: [_PreviewSkeleton(label: l10n.joinChecking)],
        );
      case JoinReady(:final preview) ||
          JoinAccepting(:final preview) ||
          JoinJoined(:final preview):
        final busy = state is! JoinReady || finishing;
        return FlowLayout(
          topBar: topBar,
          actions: [
            AtchaButton.primary(
              label: l10n.connectJoin,
              loading: busy,
              onPressed: onJoin,
            ),
            const SizedBox(height: AtchaSpace.sm),
            AtchaButton.tertiary(
              label: l10n.commonCancel,
              expand: true,
              onPressed: busy ? null : onToday,
            ),
          ],
          children: [InvitePreviewView(yourName: yourName, preview: preview)],
        );
      case JoinFailed(:final problem):
        final (String label, VoidCallback action) = switch (problem) {
          JoinProblem.invalid ||
          JoinProblem.malformed ||
          JoinProblem.expired ||
          JoinProblem.unavailable => (l10n.connectOtherCode, onEnterAnother),
          JoinProblem.own => (l10n.joinProblemOwnAction, onShowOwnInvite),
          JoinProblem.alreadyConnected ||
          JoinProblem.rateLimited => (l10n.joinBackToToday, onToday),
          JoinProblem.offline ||
          JoinProblem.unknown => (l10n.commonRetry, onRetry),
        };
        return FlowLayout(
          topBar: topBar,
          actions: [
            AtchaButton.primary(label: label, onPressed: action),
            if (problem == JoinProblem.alreadyConnected) ...[
              const SizedBox(height: AtchaSpace.sm),
              AtchaButton.tertiary(
                label: l10n.settingsTitle,
                expand: true,
                onPressed: onSettings,
              ),
            ],
          ],
          children: [JoinProblemView(problem: problem)],
        );
    }
  }
}

class _PreviewSkeleton extends StatelessWidget {
  const _PreviewSkeleton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    liveRegion: true,
    child: Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SkeletonBox(
            width: (AtchaSpace.x3l + AtchaSpace.sm) * 2,
            height: AtchaSpace.x3l + AtchaSpace.sm,
            radius: AtchaRadius.pillAll,
          ),
          const SizedBox(height: AtchaSpace.x2l),
          const SkeletonBox(width: AtchaSpace.x4l * 4, height: AtchaSpace.xl),
          const SizedBox(height: AtchaSpace.lg),
          SkeletonBox.lines(2),
        ],
      ),
    ),
  );
}
