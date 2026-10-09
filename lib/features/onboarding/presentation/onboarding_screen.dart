import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../couple/domain/invite.dart';
import '../../couple/presentation/connected_moment.dart';
import '../../couple/presentation/widgets/enter_code_panel.dart';
import '../../couple/presentation/widgets/invite_panel.dart';
import '../../couple/presentation/widgets/pair_mark.dart';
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
/// Someone who came to join a partner ("Davet kodum var", an invite link)
/// skips the date: it belongs to the couple they are joining, so they go
/// from their name straight to the code.
///
/// Finishing calls `complete_onboarding` and refreshes the session; the
/// router then lands on Today, where the first question is waiting.
class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  static const stepCount = 3;

  /// Steps: 0 name, 1 us (start date), 2 connect.
  static const connectStep = 2;
  static const nameMaxLength = 40;

  /// The art object at the head of a step.
  static const double artSize = AtchaSpace.x5l + AtchaSpace.xl;

  /// The small object on the long-distance tile.
  static const double tileArtSize = AtchaSpace.x3l + AtchaSpace.sm;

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
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _ProgressBar(
                  current: step == 0
                      ? 1
                      : _joining
                      ? 2
                      : step + 1,
                  total: _joining
                      ? OnboardingScreen.stepCount - 1
                      : OnboardingScreen.stepCount,
                  onBack: step > 0 ? _back : null,
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: motion.base,
                    switchInCurve: motion.curve,
                    switchOutCurve: motion.curve,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween(
                          begin: Offset(
                            motion.reduced ? 0 : 0.04 * _direction,
                            0,
                          ),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _nameStep(BuildContext context) {
    final l10n = context.l10n;
    final valid = _name.text.trim().isNotEmpty;
    return FlowLayout(
      actions: [
        AtchaButton.primary(
          label: l10n.commonContinue,
          loading: _savingName,
          onPressed: valid ? _submitName : null,
        ),
      ],
      children: [
        FlowHeader(
          art: _NamePreview(name: _name.text.trim()),
          title: l10n.onboardingNameTitle,
          body: l10n.onboardingNameBody,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        AutofillGroup(
          child: AtchaTextField(
            leading: AtchaIcons.profile,
            controller: _name,
            hint: l10n.onboardingNameHint,
            autofillHints: const [AutofillHints.givenName],
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            maxLength: OnboardingScreen.nameMaxLength,
            autofocus: _draft.name.isEmpty,
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _submitName(),
          ),
        ),
      ],
    );
  }

  Widget _usStep(BuildContext context) {
    final l10n = context.l10n;
    return FlowLayout(
      actions: [
        AtchaButton.primary(
          label: l10n.commonContinue,
          loading: _savingCouple && _draft.relationshipStart != null,
          onPressed: _draft.relationshipStart == null
              ? null
              : () => _leaveDateStep(skip: false),
        ),
        const SizedBox(height: AtchaSpace.sm),
        AtchaButton.tertiary(
          label: l10n.onboardingLater,
          expand: true,
          onPressed: _savingCouple ? null : () => _leaveDateStep(skip: true),
        ),
      ],
      children: [
        FlowHeader(
          art: const ArtObject(
            AtchaObject.spiralCalendar,
            size: OnboardingScreen.artSize,
          ),
          title: l10n.onboardingUsTitle,
          body: l10n.onboardingUsBody,
        ),
        const SizedBox(height: AtchaSpace.x2l),
        StartDateField(
          value: _draft.relationshipStart,
          today: _today,
          onPressed: _pickDate,
        ),
        const SizedBox(height: AtchaSpace.lg),
        GlassSurface(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AtchaSpace.md,
            AtchaSpace.xs,
            AtchaSpace.lg,
            AtchaSpace.xs,
          ),
          child: Row(
            children: [
              ArtObject(
                AtchaObject.airplane,
                size: OnboardingScreen.tileArtSize,
                shadow: false,
                glowColor: context.colors.champagne,
              ),
              const SizedBox(width: AtchaSpace.xs),
              Expanded(
                child: AtchaSwitchTile(
                  title: l10n.onboardingLongDistance,
                  subtitle: l10n.onboardingLongDistanceDetail,
                  value: _draft.longDistance,
                  divider: false,
                  onChanged: (v) => _update(_draft.copyWith(longDistance: v)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _connectStep(BuildContext context) {
    final l10n = context.l10n;
    final session = ref.watch(sessionProvider).value;
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        FlowHeader(
          title: l10n.onboardingConnectTitle,
          body: _mode == ConnectMode.invite
              ? l10n.connectInviteBody
              : l10n.connectEnterBody,
        ),
        const SizedBox(height: AtchaSpace.xl),
        SegmentedControl<ConnectMode>(
          segments: [
            Segment(
              value: ConnectMode.invite,
              label: l10n.connectSegmentInvite,
            ),
            Segment(value: ConnectMode.enter, label: l10n.connectSegmentEnter),
          ],
          selected: _mode,
          onChanged: _setMode,
        ),
      ],
    );
    return switch (_mode) {
      ConnectMode.invite => InvitePanel(
        header: header,
        source: 'onboarding',
        initialInvite: session?.pendingInvite,
        continueBusy: _finishing,
        notice: _finishError,
        onContinue: () => _finish('invited'),
        onSkip: () => _finish('skipped'),
      ),
      ConnectMode.enter => EnterCodePanel(
        header: header,
        yourName: _draft.name,
        initialCode: _pendingCode,
        onJoined: _joined,
        notice: _finishError,
        onSkip: _finishing ? null : () => _finish('skipped'),
        onShowOwnInvite: () => _setMode(ConnectMode.invite),
      ),
    };
  }
}

/// Your circle, set with the initial of the name as it is typed, beside
/// the empty circle your partner will fill: the brand mark, half drawn.
class _NamePreview extends StatelessWidget {
  const _NamePreview({required this.name});

  final String name;

  static const double size = AtchaSpace.x4l + AtchaSpace.sm;

  @override
  Widget build(BuildContext context) => FlowGlow(
    child: Padding(
      padding: const EdgeInsets.all(AtchaSpace.sm),
      child: PairMark(
        size: size,
        yourName: name.isEmpty ? null : name,
        reserveTravel: false,
        semanticLabel: name.isEmpty ? null : context.l10n.onboardingNamePreview,
      ),
    ),
  );
}

/// Back arrow and the progress line (three steps, two for a joiner).
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.current,
    required this.total,
    required this.onBack,
  });

  final int current;
  final int total;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AtchaSpace.md,
      AtchaSpace.sm,
      AtchaSpace.gutter,
      0,
    ),
    child: Row(
      children: [
        SizedBox.square(
          dimension: AtchaSpace.minTarget,
          child: onBack == null ? null : FlowBackButton(onPressed: onBack!),
        ),
        const SizedBox(width: AtchaSpace.sm),
        Expanded(
          child: StepProgress(current: current, total: total),
        ),
      ],
    ),
  );
}
