import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/storage/preferences.dart';
import '../../../core/time/clock.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../onboarding/presentation/widgets/flow_layout.dart';
import '../../session/domain/session_snapshot.dart';
import '../../session/presentation/session_controller.dart';
import '../domain/connected_moment_rule.dart';
import 'widgets/fade_up.dart';

/// Remembers, per couple, that the "Bağlandınız" moment was shown, so it
/// happens exactly once even when several screens notice the link at the
/// same time.
class ConnectedMomentGate {
  ConnectedMomentGate(this._prefs);

  final SharedPreferences _prefs;
  final _claimed = <String>{};

  static String _key(String coupleId) => 'couple.connected_seen.$coupleId';

  bool seen(String coupleId) =>
      _claimed.contains(coupleId) || (_prefs.getBool(_key(coupleId)) ?? false);

  /// True for the first caller per couple; everyone after gets false.
  bool claim(String coupleId) {
    if (seen(coupleId)) return false;
    _claimed.add(coupleId);
    unawaited(_prefs.setBool(_key(coupleId), true));
    return true;
  }
}

final connectedMomentGateProvider = Provider<ConnectedMomentGate>(
  (ref) => ConnectedMomentGate(ref.watch(sharedPreferencesProvider)),
);

/// Who saw the link happen, for the `partner_connected` event.
enum ConnectedSource { inviter, joiner }

/// Claims the moment for [coupleId] and records `partner_connected`.
/// Returns false when it was already shown.
bool claimConnectedMoment(
  WidgetRef ref,
  String coupleId,
  ConnectedSource source,
) {
  if (!ref.read(connectedMomentGateProvider).claim(coupleId)) return false;
  unawaited(
    ref
        .read(analyticsProvider)
        .track(
          AnalyticsEvent.partnerConnected,
          props: {AnalyticsProp.source: source.name},
        ),
  );
  return true;
}

/// Watches the session and calls [onConnected] once when the couple turns
/// active while [child] is on screen (the inviter's side of the link).
class ConnectedMomentListener extends ConsumerStatefulWidget {
  const ConnectedMomentListener({
    super.key,
    required this.onConnected,
    required this.child,
  });

  final void Function(SessionSnapshot session) onConnected;
  final Widget child;

  @override
  ConsumerState<ConnectedMomentListener> createState() =>
      _ConnectedMomentListenerState();
}

class _ConnectedMomentListenerState
    extends ConsumerState<ConnectedMomentListener> {
  @override
  void initState() {
    super.initState();
    ref.listenManual<AsyncValue<SessionSnapshot?>>(
      sessionProvider,
      (previous, next) => _check(previous?.value, next.value),
      fireImmediately: true,
    );
  }

  void _check(SessionSnapshot? previous, SessionSnapshot? next) {
    final coupleId = next?.couple?.id;
    if (next == null || coupleId == null) return;
    final show = shouldShowConnectedMoment(
      previous: previous,
      next: next,
      seen: ref.read(connectedMomentGateProvider).seen(coupleId),
      now: ref.read(clockProvider)(),
    );
    if (!show) return;
    if (!claimConnectedMoment(ref, coupleId, ConnectedSource.inviter)) return;
    // Navigation from a provider callback must wait for the frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onConnected(next);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// The signature peak (synthesis §8), on the board's arch: the pair arrives
/// in its own place on the felt wall, two paper-cut keepsakes pop out of the
/// meeting, one haptic tap, then "Bağlandınız." and the day count. Reduced
/// motion: a crossfade.
class PartnerConnectedMoment extends StatefulWidget {
  const PartnerConnectedMoment({
    super.key,
    required this.yourName,
    required this.partnerName,
    required this.today,
    required this.onContinue,
    this.relationshipStart,
    this.restored = false,
    this.busy = false,
    this.notice,
  });

  final String yourName;
  final String partnerName;
  final DateTime today;
  final DateTime? relationshipStart;

  /// The same two people re-linked and got their old space back.
  final bool restored;
  final VoidCallback onContinue;

  /// Shows progress on "Devam et" (onboarding finishing in the background).
  final bool busy;

  /// A problem finishing up, shown just above "Devam et".
  final String? notice;

  /// Full length of the sequence.
  static const sequence = Duration(milliseconds: 1500);

  /// Share of [sequence] at which the pair arrives (and the haptic lands).
  static const meetAt = 0.5;

  @override
  State<PartnerConnectedMoment> createState() => _PartnerConnectedMomentState();
}

class _PartnerConnectedMomentState extends State<PartnerConnectedMoment>
    with SingleTickerProviderStateMixin {
  /// The arch on the board's welcome is 330 high; this one shares the page
  /// with the words.
  static const _stageHeight = 292.0;

  late final AnimationController _c = AnimationController(vsync: this)
    ..addListener(_maybeHaptic);
  bool _tapped = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final motion = context.motion;
    _c.duration = motion.reduced
        ? motion.slow
        : PartnerConnectedMoment.sequence;
    _c.forward();
  }

  void _maybeHaptic() {
    final at = context.motion.reduced ? 1.0 : PartnerConnectedMoment.meetAt;
    if (!_tapped && _c.value >= at) {
      _tapped = true;
      HapticFeedback.mediumImpact();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Animation<double> _interval(double begin, double end) => CurvedAnimation(
    parent: _c,
    curve: Interval(begin, end, curve: AtchaMotion.emphasized),
  );

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final motion = context.motion;
    final reduced = motion.reduced;

    final arrive = _interval(PartnerConnectedMoment.meetAt - 0.05, 0.7);
    final title = reduced ? _c : _interval(0.55, 0.85);
    final line = reduced ? _c : _interval(0.68, 1);

    final start = widget.relationshipStart;
    final headline = widget.restored
        ? l10n.connectedRestoredTitle
        : l10n.connectedTitle;
    // No shared date yet: say what happened, never a made-up day count.
    final detail = widget.restored
        ? l10n.connectedRestoredBody
        : start == null
        ? l10n.connectedSharedSpace
        : l10n.connectedDaysTogether(daysTogether(start, widget.today));
    final names = l10n.connectedPairLabel(widget.yourName, widget.partnerName);
    final stageWidth = math.min(MediaQuery.sizeOf(context).width - 96, 300.0);

    return FlowLayout(
      centered: true,
      actions: [
        if (widget.notice != null) ...[
          FieldMessage(widget.notice!),
          const SizedBox(height: 16),
        ],
        FlowButton(
          kind: AtButtonKind.canvas,
          label: l10n.commonContinue,
          onPressed: widget.busy ? null : widget.onContinue,
        ),
      ],
      children: [
        Center(
          child: Semantics(
            label: names,
            image: true,
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) {
                final v = (reduced ? _c.value : arrive.value).clamp(0.0, 1.0);
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Opacity(
                      opacity: v,
                      child: Transform.scale(
                        scale: 0.94 + 0.06 * v,
                        child: child,
                      ),
                    ),
                    // Two keepsakes pop out of the meeting.
                    for (final (object, hue, dx, dy, tilt) in [
                      ('balloons', AtHue.nar, -14.0, 22.0, -10.0),
                      ('star', AtHue.saffron, stageWidth - 52, 6.0, 12.0),
                    ])
                      Positioned(
                        left: dx,
                        top: dy,
                        child: Opacity(
                          opacity: v,
                          child: Transform.scale(
                            scale: 0.4 + 0.6 * v,
                            child: AtSticker(
                              tilt: tilt,
                              child: AtObject(object, hue, size: 48),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
              child: SizedBox(
                width: stageWidth,
                height: _stageHeight,
                child: AtStage(
                  arch: true,
                  wall: at.felt,
                  floor: at.sun
                      ? const Color(0x1F3A0F22)
                      : const Color(0x38000000),
                  sceneHeightFactor: 0.918,
                  sceneBottomFactor: 0.035,
                  scene: LayoutBuilder(
                    builder: (context, c) => LoveFigure(
                      AtchaLove.kiss,
                      height: c.maxHeight,
                      settle: false,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        FadeUp(
          animation: title,
          distance: 0,
          child: Center(
            child: Text(
              atEyebrow(l10n.connectedOn(widget.today)),
              style: AtType.eyebrow.copyWith(color: at.ivory2),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeUp(
          animation: title,
          distance: motion.fadeUpDistance,
          child: Semantics(
            header: true,
            liveRegion: true,
            label: atPlain(headline),
            excludeSemantics: true,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final style = AtType.display.copyWith(color: at.ivory);
                return Text.rich(
                  atRich(headline, style),
                  textAlign: TextAlign.center,
                  textScaler: AtchaType.wordSafeDisplayScaler(
                    context,
                    text: atPlain(headline),
                    style: style,
                    maxWidth: constraints.maxWidth,
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeUp(
          animation: line,
          distance: motion.fadeUpDistance,
          child: Text(
            detail,
            textAlign: TextAlign.center,
            style: AtType.body.copyWith(color: at.ivory2),
          ),
        ),
        // Supplementary: at large text the moment keeps its words and its
        // one action on screen instead.
        if (!widget.restored &&
            MediaQuery.textScalerOf(context).scale(10) <= 15) ...[
          const SizedBox(height: 28),
          FadeUp(
            animation: line,
            distance: motion.fadeUpDistance,
            child: _WhatsNext(
              entries: [
                ('letter', AtHue.saffron, l10n.connectedNextDaily),
                ('cards', AtHue.coral, l10n.connectedNextPlay),
                ('camera', AtHue.kraft, l10n.connectedNextUs),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// What the link just opened, under the headline: three short lines, each
/// with its paper-cut object, on the board's dashed rows. Not buttons;
/// "Devam et" is the one way on.
class _WhatsNext extends StatelessWidget {
  const _WhatsNext({required this.entries});

  final List<(String, AtHue, String)> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        AtEyebrow(context.l10n.connectedNextEyebrow),
        const SizedBox(height: 2),
        for (final (i, (object, hue, text)) in entries.indexed)
          AtRow(
            title: text,
            object: object,
            hue: hue,
            trailing: const SizedBox.shrink(),
            divider: i < entries.length - 1,
          ),
      ],
    );
  }
}

/// `/connected`: the moment as its own page, for the inviter (pushed by the
/// shell's listener) and for joiners who were already onboarded.
class PartnerConnectedScreen extends ConsumerWidget {
  const PartnerConnectedScreen({super.key, this.restored = false});

  final bool restored;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionProvider).value;
    final l10n = context.l10n;
    return Scaffold(
      body: PartnerConnectedMoment(
        yourName: session?.me.firstName ?? '',
        partnerName: session?.partner?.firstName ?? l10n.partnerFallbackName,
        relationshipStart: session?.couple?.relationshipStart,
        today: ref.watch(clockProvider)(),
        restored: restored,
        onContinue: () => context.go(Routes.today),
      ),
    );
  }
}
