import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/design.dart';
import '../../couple/domain/invite.dart';
import '../../couple/presentation/connected_moment.dart';
import '../../couple/presentation/widgets/enter_code_panel.dart';
import '../../couple/presentation/widgets/invite_panel.dart';
import '../../safety/legal_acceptance.dart';
import '../../session/data/session_repository.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../data/onboarding_draft.dart';
import '../data/onboarding_repository.dart';
import 'widgets/date_field.dart';
import 'widgets/flow_layout.dart';

/// Three short steps, well under 90 seconds: your name, when you two began
/// (optional), and connecting. Nothing else is asked up front.
///
/// Someone who came to join a partner (an invite link, "Davet kodum var")
/// skips the date: it belongs to the couple they are joining, so they go
/// from their name straight to the code.
///
/// Each step is the board's taped paper (the pair looking over its edge)
/// with the one thing asked on it; the last is the board's invite screen.
///
/// Finishing calls `complete_onboarding` and refreshes the session; the
/// router then lands on Today, where the first question is waiting.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const stepCount = 3;

  /// Steps: 0 name, 1 us (start date), 2 connect.
  static const connectStep = 2;
  static const nameMaxLength = 40;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The router only sends signed-in users here; until their snapshot is
    // in, there is nothing to resume from.
    final session = ref.watch(sessionProvider.select((s) => s.value));
    if (session == null) return const Scaffold();
    return _OnboardingFlow(key: ValueKey(session.userId), initial: session);
  }
}

class _OnboardingFlow extends ConsumerStatefulWidget {
  const _OnboardingFlow({super.key, required this.initial});

  /// The session as onboarding opened.
  final SessionSnapshot initial;

  @override
  ConsumerState<_OnboardingFlow> createState() => _OnboardingFlowState();
}

/// The partner link happened inside onboarding.
class _Linked {
  const _Linked({
    required this.partnerName,
    required this.restored,
    this.joined = false,
  });

  final String partnerName;
  final bool restored;

  /// This user joined someone else's couple: only the shared couple's own
  /// date may be shown, never this user's draft.
  final bool joined;
}

class _OnboardingFlowState extends ConsumerState<_OnboardingFlow> {
  late final String _userId;
  late OnboardingDraft _draft;
  late final TextEditingController _name;
  late ConnectMode _mode;
  String? _pendingCode;
  bool _savingName = false;
  bool _savingCouple = false;
  bool _finishing = false;

  /// Why finishing failed (offline, …), shown above the actions.
  String? _finishError;
  _Linked? _linked;
  int _direction = 1;

  OnboardingStore get _store => ref.read(onboardingStoreProvider);

  @override
  void initState() {
    super.initState();
    final session = widget.initial;
    _userId = session.userId;
    final saved = _store.loadDraft(_userId);
    final knownName = session.displayName.trim();
    final draft =
        saved ??
        OnboardingDraft(name: knownName, nameSaved: knownName.isNotEmpty);
    _pendingCode = ref.read(pendingInviteCodeProvider);
    _mode = _pendingCode != null || _store.connectIntent == ConnectMode.enter
        ? ConnectMode.enter
        : ConnectMode.invite;
    final step = draft.step.clamp(0, OnboardingScreen.stepCount - 1);
    _draft = draft.copyWith(
      // A joiner resuming on the date step goes on to the code.
      step: _joining && step == 1 ? OnboardingScreen.connectStep : step,
    );
    _name = TextEditingController(text: _draft.name);
    // Linked already (joined, then the app closed before finishing).
    if (session.isConnected) {
      _linked = _Linked(
        partnerName: session.partner!.firstName,
        restored: false,
      );
    }
    if (saved == null) {
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.onboardingStarted,
              props: {AnalyticsProp.step: 'name'},
            ),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  DateTime get _today => ref.read(clockProvider)();

  /// On the way to a partner's code: the date step is not theirs to answer.
  bool get _joining => _mode == ConnectMode.enter;

  /// The step after the name.
  int get _afterName => _joining ? OnboardingScreen.connectStep : 1;

  void _update(OnboardingDraft draft) {
    setState(() => _draft = draft);
    unawaited(_store.saveDraft(_userId, draft));
  }

  void _goTo(int step) {
    FocusScope.of(context).unfocus();
    _direction = step >= _draft.step ? 1 : -1;
    _update(_draft.copyWith(step: step));
    if (step == OnboardingScreen.connectStep && !_draft.nameSaved) {
      unawaited(_saveName(_draft.name));
    }
  }

  Future<bool> _saveName(String name) async {
    try {
      await ref.read(onboardingRepositoryProvider).saveDisplayName(name);
      if (mounted && _draft.name == name) {
        _update(_draft.copyWith(nameSaved: true));
      }
      return true;
    } on Object {
      // Not fatal: complete_onboarding writes the name again at the end.
      return false;
    }
  }

  Future<void> _submitName() async {
    final name = _name.text.trim();
    if (name.isEmpty || _savingName) return;
    if (_name.text != name) _name.text = name;
    final changed = name != _draft.name || !_draft.nameSaved;
    _update(
      _draft.copyWith(name: name, nameSaved: !changed && _draft.nameSaved),
    );
    if (changed) {
      setState(() => _savingName = true);
      await _saveName(name);
      if (!mounted) return;
      setState(() => _savingName = false);
    }
    _goTo(_afterName);
  }

  Future<void> _pickDate() async {
    final picked = await pickStartDate(
      context,
      initial: _draft.relationshipStart,
      today: _today,
    );
    if (picked != null && mounted) {
      _update(_draft.copyWith(relationshipStart: picked));
    }
  }

  /// Leaves the date step: the answer goes to the couple right away, so a
  /// partner who joins before this user finishes already shares it.
  Future<void> _leaveDateStep({required bool skip}) async {
    if (_savingCouple) return;
    if (skip) _update(_draft.copyWith(clearRelationshipStart: true));
    setState(() => _savingCouple = true);
    try {
      final repo = ref.read(onboardingRepositoryProvider);
      await repo.saveCouple(
        relationshipStart: _draft.relationshipStart,
        longDistance: _draft.longDistance,
        timezone: await repo.deviceTimezone(),
      );
    } on Object {
      // Not fatal: complete_onboarding writes it again at the end.
    }
    if (!mounted) return;
    setState(() => _savingCouple = false);
    _goTo(OnboardingScreen.connectStep);
  }

  Future<void> _joined(JoinResult result, InvitePreview preview) async {
    claimConnectedMoment(ref, result.coupleId, ConnectedSource.joiner);
    // The moment shows the couple as the server has it (the inviter's
    // date), so wait for a snapshot that has the link in it.
    final session = ref.read(sessionProvider.notifier);
    for (var attempt = 0; attempt < 3; attempt++) {
      await session.refresh();
      if (!mounted) return;
      if (ref.read(sessionProvider).value?.isConnected ?? false) break;
    }
    if (!mounted) return;
    setState(
      () => _linked = _Linked(
        partnerName: preview.inviterFirstName,
        restored: result.restored,
        joined: true,
      ),
    );
  }

  void _partnerJoined(SessionSnapshot session) {
    setState(
      () => _linked = _Linked(
        partnerName: session.partner?.firstName ?? '',
        restored: false,
      ),
    );
  }

  /// [source] says how onboarding ended, for `onboarding_completed`.
  Future<void> _finish(String source) async {
    if (_finishing) return;
    setState(() {
      _finishing = true;
      _finishError = null;
    });
    try {
      if (!await ensureLegalAcceptance(context, ref)) return;
      final session = ref.read(sessionProvider).value;
      // Joining someone who already set a start date keeps theirs.
      final sharedStart = session != null && session.isConnected
          ? session.couple?.relationshipStart
          : null;
      final timezone = await ref
          .read(onboardingRepositoryProvider)
          .deviceTimezone();
      await ref
          .read(sessionRepositoryProvider)
          .completeOnboarding(
            displayName: _draft.name,
            relationshipStart: sharedStart == null
                ? _draft.relationshipStart
                : null,
            // A joiner never answered it; the couple keeps its own.
            longDistance: _linked?.joined ?? false ? null : _draft.longDistance,
            timezone: timezone,
          );
      await ref.read(pendingInviteCodeProvider.notifier).clear();
      await _store.clearDraft();
      await _store.setConnectIntent(null);
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.onboardingCompleted,
              props: {AnalyticsProp.source: source},
            ),
      );
      // The router moves on to Today once the session says onboarded.
      await ref.read(sessionProvider.notifier).refresh();
    } on Object catch (e) {
      if (!mounted) return;
      setState(() => _finishError = mapError(e).message(context.l10n));
    } finally {
      if (mounted) setState(() => _finishing = false);
    }
  }

  void _back() {
    final step = _draft.step;
    if (step == 0) return;
    _goTo(step == OnboardingScreen.connectStep && _joining ? 0 : step - 1);
  }

  void _setMode(ConnectMode mode) {
    setState(() {
      _direction = mode == ConnectMode.enter ? 1 : -1;
      _mode = mode;
    });
    // Resuming later opens the same half (and the same steps).
    unawaited(_store.setConnectIntent(mode == ConnectMode.enter ? mode : null));
  }

  @override
  Widget build(BuildContext context) {
    final linked = _linked;
    if (linked != null) {
      final session = ref.watch(sessionProvider).value;
      final shared = session != null && session.isConnected
          ? session.couple?.relationshipStart
          : null;
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: PartnerConnectedMoment(
          yourName: _draft.name,
          partnerName: linked.partnerName.isEmpty
              ? context.l10n.partnerFallbackName
              : linked.partnerName,
          // The couple's own date; an inviter's draft only stands in for a
          // date that has not reached the server yet.
          relationshipStart: linked.joined
              ? shared
              : shared ?? _draft.relationshipStart,
          today: _today,
          restored: linked.restored,
          busy: _finishing,
          notice: _finishError,
          onContinue: () => _finish('joined'),
        ),
      );
    }

    final step = _draft.step;
    final motion = context.motion;
    return PopScope(
      canPop: step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: ConnectedMomentListener(
        onConnected: _partnerJoined,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: AnimatedSwitcher(
            duration: motion.base,
            switchInCurve: motion.curve,
            switchOutCurve: motion.curve,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(
                  begin: Offset(motion.reduced ? 0 : 0.04 * _direction, 0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: KeyedSubtree(
              key: ValueKey(
                step == OnboardingScreen.connectStep
                    ? 'connect-${_mode.name}'
                    : step,
              ),
              child: switch (step) {
                0 => _nameStep(context),
                1 => _usStep(context),
                _ => _connectStep(context),
              },
            ),
          ),
        ),
      ),
    );
  }

  /// The top row of a step: back (not on the first) and its place in the
  /// short list of steps (two for a joiner).
  Widget _topBar() {
    final step = _draft.step;
    return FlowTopBar(
      onBack: step > 0 ? _back : null,
      trailing: step == OnboardingScreen.connectStep
          ? null
          : FlowProgress(
              current: step == 0 ? 1 : step + 1,
              total: _joining
                  ? OnboardingScreen.stepCount - 1
                  : OnboardingScreen.stepCount,
            ),
    );
  }

  Widget _nameStep(BuildContext context) {
    final l10n = context.l10n;
    final valid = _name.text.trim().isNotEmpty;
    return FlowLayout(
      topBar: _topBar(),
      children: [
        FlowHeader(
          title: l10n.onboardingNameTitle,
          body: l10n.onboardingNameBody,
        ),
        SizedBox(height: flowCardGap(context)),
        FlowCard(
          eyebrow: l10n.onboardingNameLabel,
          tape: AtHue.saffron,
          peekAlt: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AutofillGroup(
                child: AtField(
                  controller: _name,
                  icon: AtIcons.user,
                  hint: l10n.onboardingNameHint,
                  semanticLabel: l10n.onboardingNameHint,
                  autofillHints: const [AutofillHints.givenName],
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  maxLength: OnboardingScreen.nameMaxLength,
                  autofocus: _draft.name.isEmpty,
                  onChanged: (_) => setState(() {}),
                  onSubmitted: (_) => _submitName(),
                ),
              ),
              const SizedBox(height: 18),
              FlowButton(
                label: l10n.commonContinue,
                onPressed: valid && !_savingName ? _submitName : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _usStep(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    return FlowLayout(
      topBar: _topBar(),
      children: [
        FlowHeader(title: l10n.onboardingUsTitle, body: l10n.onboardingUsBody),
        SizedBox(height: flowCardGap(context)),
        FlowCard(
          eyebrow: l10n.onboardingDateLabel,
          tape: AtHue.coral,
          tapeLeft: null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StartDateField(
                value: _draft.relationshipStart,
                today: _today,
                onPressed: _pickDate,
              ),
              const SizedBox(height: 18),
              FlowButton(
                label: l10n.commonContinue,
                onPressed: _draft.relationshipStart == null || _savingCouple
                    ? null
                    : () => _leaveDateStep(skip: false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        AtFelt(
          flat: true,
          padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
          child: Row(
            children: [
              const AtTile(hue: AtHue.lav, icon: AtIcons.globe),
              const SizedBox(width: 12),
              Expanded(
                // The words toggle it too; the switch carries the semantics.
                child: ExcludeSemantics(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _update(
                      _draft.copyWith(longDistance: !_draft.longDistance),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.onboardingLongDistance,
                          style: AtType.rowTitle.copyWith(color: at.ivory),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.onboardingLongDistanceDetail,
                          style: AtType.cap.copyWith(color: at.ivory3),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AtSwitch(
                value: _draft.longDistance,
                hue: AtHue.lav,
                semanticLabel: l10n.onboardingLongDistance,
                onChanged: (v) => _update(_draft.copyWith(longDistance: v)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        AtLink(
          l10n.onboardingLater,
          onPressed: _savingCouple ? null : () => _leaveDateStep(skip: true),
        ),
        AtLink(l10n.connectHaveCode, onPressed: _haveCode),
      ],
    );
  }

  /// "Davet kodum var": straight to the code, past the date that belongs to
  /// the couple being joined.
  void _haveCode() {
    _setMode(ConnectMode.enter);
    _goTo(OnboardingScreen.connectStep);
  }

  Widget _connectStep(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final topBar = _topBar();
    return switch (_mode) {
      ConnectMode.invite => InvitePanel(
        topBar: topBar,
        title: l10n.onboardingConnectTitle,
        body: l10n.onboardingInviteBody,
        source: 'onboarding',
        initialInvite: session?.pendingInvite,
        continueBusy: _finishing,
        notice: _finishError,
        onContinue: () => _finish('invited'),
        onSkip: () => _finish('skipped'),
        onHaveCode: () => _setMode(ConnectMode.enter),
      ),
      ConnectMode.enter => EnterCodePanel(
        topBar: topBar,
        title: l10n.connectEnterTitle,
        body: l10n.connectEnterBody,
        initialCode: _pendingCode,
        onJoined: _joined,
        notice: _finishError,
        onSkip: _finishing ? null : () => _finish('skipped'),
        onShowOwnInvite: () => _setMode(ConnectMode.invite),
      ),
    };
  }
}
