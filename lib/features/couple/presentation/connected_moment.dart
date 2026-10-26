import 'dart:async';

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
import 'widgets/pair_mark.dart';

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

/// The signature peak (synthesis §8): the two initials slide together until
/// they overlap, the overlap takes the one burgundy accent, one haptic tap,
/// then "Bağlandınız." and the day count. Reduced motion: a crossfade.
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

  /// Share of [sequence] at which the circles meet (and the haptic lands).
  static const meetAt = 0.5;

  @override
  State<PartnerConnectedMoment> createState() => _PartnerConnectedMomentState();
}

class _PartnerConnectedMomentState extends State<PartnerConnectedMoment>
    with SingleTickerProviderStateMixin {
  static const _markSize = AtchaSpace.x5l + AtchaSpace.md;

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
    final colors = context.colors;
    final type = context.type;
    final l10n = context.l10n;
    final motion = context.motion;
    final reduced = motion.reduced;

    final meet = _interval(0, PartnerConnectedMoment.meetAt);
    final lens = _interval(PartnerConnectedMoment.meetAt - 0.05, 0.7);
    final title = reduced ? _c : _interval(0.55, 0.85);
    final line = reduced ? _c : _interval(0.68, 1);

    final start = widget.relationshipStart;
    final bespoke = AtchaArtwork.connectedMoment.isBuilt(colors.variant);
    final headline = widget.restored
        ? l10n.connectedRestoredTitle
        : l10n.connectedTitle;
    // No shared date yet: say what happened, never a made-up day count.
    final detail = widget.restored
        ? l10n.connectedRestoredBody
        : start == null
        ? l10n.connectedSharedSpace
        : l10n.connectedDaysTogether(daysTogether(start, widget.today));

    return FlowLayout(
      centered: true,
      actions: [
        if (widget.notice != null) ...[
          FieldMessage(widget.notice!),
          const SizedBox(height: AtchaSpace.lg),
        ],
        AtchaButton.primary(
          label: l10n.commonContinue,
          loading: widget.busy,
          onPressed: widget.onContinue,
        ),
      ],
      children: [
        if (bespoke)
          // The arrival (#1/2): the two forms meeting, scaling in as the
          // circles used to; your initials stay underneath.
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, child) {
                final v = (reduced ? _c.value : lens.value).clamp(0.0, 1.0);
                return Opacity(
                  opacity: v,
                  child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
                );
              },
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const LoveFigure(
                    AtchaLove.kiss,
                    height: _markSize * 1.7,
                    settle: false,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  PairMark(
                    size: _markSize * 0.42,
                    yourName: widget.yourName,
                    partnerName: widget.partnerName,
                    lens: 1,
                    semanticLabel: l10n.connectedPairLabel(
                      widget.yourName,
                      widget.partnerName,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (context, _) {
                final bloom = reduced ? _c.value : lens.value;
                return SizedBox(
                  height: _markSize * 1.9,
                  child: Stack(
                    alignment: Alignment.center,
                    clipBehavior: Clip.none,
                    children: [
                      // The warm light the meeting circles give off.
                      IgnorePointer(
                        child: Opacity(
                          opacity: bloom,
                          child: Container(
                            width: _markSize * 3.4,
                            height: _markSize * 1.9,
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  colors.rose.withValues(alpha: 0.4),
                                  colors.rose.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Opacity(
                        opacity: reduced ? _c.value : 1,
                        child: PairMark(
                          size: _markSize,
                          yourName: widget.yourName,
                          partnerName: widget.partnerName,
                          together: reduced ? 1 : meet.value,
                          lens: reduced ? 1 : lens.value,
                          semanticLabel: l10n.connectedPairLabel(
                            widget.yourName,
                            widget.partnerName,
                          ),
                        ),
                      ),
                      // Two small objects pop out of the meeting point.
                      for (final (object, dx, dy, tilt) in [
                        (AtchaObject.partyPopper, -1.08, -0.5, -14.0),
                        (AtchaObject.sparkles, 1.08, -0.58, 12.0),
                      ])
                        Transform.translate(
                          offset: Offset(
                            dx * _markSize * bloom,
                            dy * _markSize * bloom,
                          ),
                          child: Opacity(
                            opacity: bloom,
                            child: Transform.scale(
                              scale: 0.4 + 0.6 * bloom,
                              child: ArtObject(
                                object,
                                size: AtchaSpace.x3l,
                                tilt: tilt,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        const SizedBox(height: AtchaSpace.xl),
        FadeUp(
          animation: title,
          distance: 0,
          child: Center(child: Eyebrow(l10n.connectedOn(widget.today))),
        ),
        const SizedBox(height: AtchaSpace.lg),
        FadeUp(
          animation: title,
          distance: motion.fadeUpDistance,
          child: Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              headline,
              textAlign: TextAlign.center,
              textScaler: AtchaType.displayScaler(context),
              style: type.display.copyWith(color: colors.textPrimary),
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        FadeUp(
          animation: line,
          distance: motion.fadeUpDistance,
          child: Text(
            detail,
            textAlign: TextAlign.center,
            style: type.body.copyWith(color: colors.textSecondary),
          ),
        ),
        // Supplementary: at large text the moment keeps its words and its
        // one action on screen instead.
        if (!widget.restored &&
            MediaQuery.textScalerOf(context).scale(10) <= 15) ...[
          const SizedBox(height: AtchaSpace.x2l),
          FadeUp(
            animation: line,
            distance: motion.fadeUpDistance,
            child: _WhatsNext(
              entries: [
                (AtchaObject.loveLetter, l10n.connectedNextDaily),
                (AtchaObject.gameDie, l10n.connectedNextPlay),
                (AtchaObject.camera, l10n.connectedNextUs),
              ],
            ),
          ),
        ],
        // Lifts the group to the optical centre, above the true middle.
        const SizedBox(height: AtchaSpace.x3l),
      ],
    );
  }
}

/// What the link just opened, on a quiet veil under the headline: three
/// short lines, each with its object. Not buttons; "Devam et" is the one
/// way on.
class _WhatsNext extends StatelessWidget {
  const _WhatsNext({required this.entries});

  final List<(AtchaObject, String)> entries;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return GlassSurface(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Eyebrow(context.l10n.connectedNextEyebrow),
          for (final (object, text) in entries)
            Padding(
              padding: const EdgeInsets.only(top: AtchaSpace.md),
              child: Row(
                children: [
                  ArtObject(object, size: AtchaSpace.x2l + AtchaSpace.xs),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: Text(
                      text,
                      style: type.subhead.copyWith(color: colors.textPrimary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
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
