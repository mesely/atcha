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
  const _Linked({required this.partnerName, required this.restored});

  final String partnerName;
  final bool restored;
}

class _OnboardingFlowState extends ConsumerState<_OnboardingFlow> {
  late final String _userId;
  late OnboardingDraft _draft;
  late final TextEditingController _name;
  late ConnectMode _mode;
  String? _pendingCode;
  bool _savingName = false;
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
    _draft = draft.copyWith(
      step: draft.step.clamp(0, OnboardingScreen.stepCount - 1),
    );
    _name = TextEditingController(text: _draft.name);
    _pendingCode = ref.read(pendingInviteCodeProvider);
    _mode = _pendingCode != null || _store.connectIntent == ConnectMode.enter
        ? ConnectMode.enter
        : ConnectMode.invite;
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
    _goTo(1);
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

  void _skipDate() {
    _direction = 1;
    _update(
      _draft.copyWith(
        clearRelationshipStart: true,
        step: OnboardingScreen.connectStep,
      ),
    );
  }

  Future<void> _joined(JoinResult result, InvitePreview preview) async {
    claimConnectedMoment(ref, result.coupleId, ConnectedSource.joiner);
    await ref.read(sessionProvider.notifier).refresh();
    if (!mounted) return;
    setState(
      () => _linked = _Linked(
        partnerName: preview.inviterFirstName,
        restored: result.restored,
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
            longDistance: _draft.longDistance,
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
    if (_draft.step > 0) _goTo(_draft.step - 1);
  }

  @override
  Widget build(BuildContext context) {
    final linked = _linked;
    if (linked != null) {
      final session = ref.watch(sessionProvider).value;
      return Scaffold(
        body: PartnerConnectedMoment(
          yourName: _draft.name,
          partnerName: linked.partnerName.isEmpty
              ? context.l10n.partnerFallbackName
              : linked.partnerName,
          relationshipStart:
              session?.couple?.relationshipStart ?? _draft.relationshipStart,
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
                _ProgressBar(step: step, onBack: step > 0 ? _back : null),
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
          onPressed: _draft.relationshipStart == null
              ? null
              : () => _goTo(OnboardingScreen.connectStep),
        ),
        const SizedBox(height: AtchaSpace.sm),
        AtchaButton.tertiary(
          label: l10n.onboardingLater,
          expand: true,
          onPressed: _skipDate,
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
          onChanged: (mode) => setState(() {
            _direction = mode == ConnectMode.enter ? 1 : -1;
            _mode = mode;
          }),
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
        onShowOwnInvite: () => setState(() => _mode = ConnectMode.invite),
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

/// Back arrow and the three-segment progress line.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.step, required this.onBack});

  final int step;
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
          child: StepProgress(
            current: step + 1,
            total: OnboardingScreen.stepCount,
          ),
        ),
      ],
    ),
  );
}
