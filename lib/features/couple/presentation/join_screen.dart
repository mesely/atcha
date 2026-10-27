import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/design.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/couple_repository.dart';
import '../domain/invite.dart';
import 'connected_moment.dart';
import 'join_flow.dart';
import 'widgets/invite_views.dart';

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

  void _enterAnotherCode() => context.go(Routes.connectEnter);

  void _close() {
    final signedIn = ref.read(sessionProvider).value != null;
    context.go(signedIn ? Routes.today : Routes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    final sessionState = ref.watch(sessionProvider);
    final session = sessionState.value;
    final topBar = FlowTopBar(onClose: _close);
    final Widget body;
    if (!sessionState.hasValue) {
      // Opened from a cold start: the session is still loading.
      body = FlowLayout(topBar: topBar, children: const [_PreviewSkeleton()]);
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
        finishing: _finishing,
        onJoin: _accept,
        onRetry: _flow.retry,
        onEnterAnother: _enterAnotherCode,
        onShowOwnInvite: () => context.go(Routes.connect),
        onToday: () => context.go(Routes.today),
        onSettings: () => context.go(Routes.settings),
      );
    }
    return Scaffold(backgroundColor: Colors.transparent, body: body);
  }
}

/// Signed out: the code that came with the link on the taped paper, and the
/// way in.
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
    final at = context.at;
    return FlowLayout(
      topBar: topBar,
      children: [
        FlowHeader(
          title: l10n.joinSignedOutTitle,
          body: l10n.joinSignedOutBody,
        ),
        SizedBox(height: flowCardGap(context)),
        FlowCard(
          eyebrow: l10n.connectCodeFieldLabel,
          peekAlt: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: l10n.connectCodeSemantics(spellInviteCode(code)),
                excludeSemantics: true,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 44),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: at.ink.withValues(alpha: .06),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      formatInviteCode(code),
                      maxLines: 1,
                      style: AtType.h3.copyWith(
                        color: at.ink,
                        letterSpacing: 1,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              FlowButton(label: l10n.joinSignIn, onPressed: onSignIn),
            ],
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
        return FlowLayout(topBar: topBar, children: const [_PreviewSkeleton()]);
      case JoinReady(:final preview) ||
          JoinAccepting(:final preview) ||
          JoinJoined(:final preview):
        final busy = state is! JoinReady || finishing;
        return FlowLayout(
          topBar: topBar,
          children: [
            InvitePreviewView(
              preview: preview,
              joining: busy,
              onJoin: onJoin,
              otherLabel: l10n.commonCancel,
              onOther: onToday,
            ),
          ],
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
          children: [
            JoinProblemView(
              problem: problem,
              action: FlowButton(label: label, onPressed: action),
              links: [
                if (problem == JoinProblem.alreadyConnected)
                  AtLink(l10n.settingsTitle, onPressed: onSettings),
              ],
            ),
          ],
        );
    }
  }
}

/// While the invite is being looked up: the paper and its button, quiet.
class _PreviewSkeleton extends StatelessWidget {
  const _PreviewSkeleton();

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: at.ivory.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(height / 2),
      ),
    );
    return Semantics(
      label: l10n.joinChecking,
      liveRegion: true,
      child: Skeleton(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(alignment: Alignment.centerLeft, child: bar(220, 26)),
            const SizedBox(height: 14),
            Align(alignment: Alignment.centerLeft, child: bar(280, 12)),
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerLeft, child: bar(200, 12)),
            SizedBox(height: flowCardGap(context)),
            FlowCard(
              eyebrow: l10n.connectInviterEyebrow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: at.ink.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FlowButton(label: l10n.connectJoin, onPressed: null),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
