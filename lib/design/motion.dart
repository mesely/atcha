import 'dart:async';
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Motion tokens. Read them through [AtchaMotion.of] (or `context.motion`)
/// so reduced motion is honoured everywhere: crossfades only, ≤ 120 ms, no
/// translation, no scale, no perpetual animation.
///
/// Motion means a change of state: a selection snaps with a spring, a
/// submit seals, waiting breathes, the reveal is a ceremony. Nothing moves
/// just to decorate.
@immutable
class AtchaMotion {
  const AtchaMotion._({required this.reduced});

  static const AtchaMotion standard = AtchaMotion._(reduced: false);
  static const AtchaMotion reducedMotion = AtchaMotion._(reduced: true);

  /// Motion for the current context. Reduced when the platform asks for it
  /// (`MediaQuery.disableAnimations`).
  static AtchaMotion of(BuildContext context) =>
      isReduced(context) ? reducedMotion : standard;

  /// Whether the platform asks for reduced motion.
  static bool isReduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  static const Duration _reducedDuration = Duration(milliseconds: 120);

  // Curves --------------------------------------------------------------

  /// Standard emphasized curve `Cubic(0.2, 0, 0, 1)`.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Emphasized decelerate: entrances and the reveal.
  static const Curve emphasizedDecelerate = Cubic(0.05, 0.7, 0.1, 1);

  /// Emphasized accelerate: exits.
  static const Curve emphasizedAccelerate = Cubic(0.3, 0, 0.8, 0.15);

  /// A spring with a small overshoot, for implicit animations of a
  /// selection (a thumb, a check, an indicator).
  static const Curve snap = AtchaSpringCurve(
    stiffness: 420,
    dampingRatio: 0.72,
  );

  /// A livelier spring for pops (a badge, a reaction landing).
  static const Curve pop = AtchaSpringCurve(stiffness: 300, dampingRatio: 0.55);

  // Springs (for controllers driven by physics) --------------------------

  /// Press release: a quick settle with a hint of bounce.
  static final SpringDescription pressSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 520, ratio: 0.6);

  /// Selection: snappy, barely overshooting.
  static final SpringDescription selectSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 420, ratio: 0.72);

  /// Gentle: sheets, large surfaces.
  static final SpringDescription gentleSpring =
      SpringDescription.withDampingRatio(mass: 1, stiffness: 180, ratio: 0.9);

  // Instance values -----------------------------------------------------

  final bool reduced;

  Duration get fast =>
      reduced ? Duration.zero : const Duration(milliseconds: 140);
  Duration get base =>
      reduced ? _reducedDuration : const Duration(milliseconds: 180);
  Duration get slow =>
      reduced ? _reducedDuration : const Duration(milliseconds: 300);

  /// Large compositions: a seal, a stage change.
  Duration get slower =>
      reduced ? _reducedDuration : const Duration(milliseconds: 220);

  /// Total duration of the signature reveal.
  Duration get reveal =>
      reduced ? _reducedDuration : const Duration(milliseconds: 220);

  /// Delay between your quote and your partner's quote in the reveal.
  Duration get revealStagger =>
      reduced ? Duration.zero : const Duration(milliseconds: 40);

  /// Delay between items of a staggered entrance.
  Duration get stagger =>
      reduced ? Duration.zero : const Duration(milliseconds: 55);

  /// One breath (in and out) of a waiting state.
  Duration get breathe => const Duration(milliseconds: 3200);

  Curve get fastCurve => reduced ? Curves.linear : Curves.easeOut;
  Curve get curve => reduced ? Curves.linear : emphasized;

  /// [snap], or linear under reduced motion.
  Curve get snapCurve => reduced ? Curves.linear : snap;

  // Duration classes (1.1). Prefer these names in new code; the older ones
  // above stay for existing call sites. See docs/design/ATCHA_MOTION.md.

  /// Instant feedback: a press, a toggle, a reaction landing.
  Duration get durationInstant =>
      reduced ? Duration.zero : const Duration(milliseconds: 90);

  /// A small transition: a chip, a progress dot settling, a count.
  Duration get durationSmall =>
      reduced ? _reducedDuration : const Duration(milliseconds: 160);

  /// A standard transition: tab changes, a section opening, a list entering.
  Duration get durationStandard =>
      reduced ? _reducedDuration : const Duration(milliseconds: 260);

  /// A major reveal: both answers opening, the monthly seal, a memento.
  Duration get durationMajor =>
      reduced ? _reducedDuration : const Duration(milliseconds: 520);

  // Easing classes (1.1).

  /// Functional: things that respond (a press, a selection, a progress fill).
  Curve get curveFunctional => reduced ? Curves.linear : emphasized;

  /// Expressive: things that land with a little life (a reaction, a seal).
  Curve get curveExpressive => reduced ? Curves.linear : snap;

  /// Shared / reveal: things that arrive and things that are shared
  /// between two people (the reveal, a card entering).
  Curve get curveShared => reduced ? Curves.linear : emphasizedDecelerate;

  /// Scale applied to a pressed control.
  double get pressScale => reduced ? 1 : 0.97;

  /// Scale applied to a pressed large surface (a card, a tile).
  double get pressScaleSubtle => reduced ? 1 : 0.985;

  /// Vertical distance content travels when it fades up.
  double get fadeUpDistance => reduced ? 0 : 8;

  /// Distance of an entrance (a screen's content arriving).
  double get entranceDistance => reduced ? 0 : 14;
}

/// A damped spring as a [Curve], normalised so it starts at 0 and ends
/// exactly at 1 (any overshoot happens in between). Use with implicit
/// animations; pair with a duration of 400–600 ms.
class AtchaSpringCurve extends Curve {
  const AtchaSpringCurve({required this.stiffness, required this.dampingRatio});

  final double stiffness;
  final double dampingRatio;

  /// Seconds of spring time mapped onto the curve's 0..1.
  double get _span {
    final omega = math.sqrt(stiffness);
    // Time for the envelope to fall to 0.1 %.
    return 6.9 / (dampingRatio * omega);
  }

  @override
  double transformInternal(double t) {
    final sim = SpringSimulation(
      SpringDescription.withDampingRatio(
        mass: 1,
        stiffness: stiffness,
        ratio: dampingRatio,
      ),
      0,
      1,
      0,
    );
    return sim.x(t * _span);
  }
}

/// Haptic vocabulary. Selection click when choosing, light impact on
/// submit, a success pattern on the reveal.
///
/// No-ops on the web. In tests the calls still reach the (mocked) platform
/// channel, so a test can count them; only the delayed second tap of
/// [success] is skipped there, so no timer is left pending.
abstract final class AtchaHaptics {
  /// App-level switch (e.g. a future setting).
  static bool enabled = true;

  static bool get _on => enabled && !kIsWeb;

  static bool get _underTest =>
      !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

  /// Choosing among options: a selection tick.
  static Future<void> selection() async {
    if (_on) await HapticFeedback.selectionClick();
  }

  /// Submitting, sealing: a light impact.
  static Future<void> light() async {
    if (_on) await HapticFeedback.lightImpact();
  }

  /// A meeting point (two circles meet): a medium impact.
  static Future<void> medium() async {
    if (_on) await HapticFeedback.mediumImpact();
  }

  /// The reveal landed: medium, then a soft echo.
  static Future<void> success() async {
    if (!_on) return;
    await HapticFeedback.mediumImpact();
    if (_underTest) return;
    unawaited(
      Future<void>.delayed(
        const Duration(milliseconds: 110),
        HapticFeedback.lightImpact,
      ),
    );
  }

  /// Something needs attention (never used for errors the user caused).
  static Future<void> warning() async {
    if (_on) await HapticFeedback.heavyImpact();
  }
}

/// Which haptic a control plays when activated.
enum AtchaHaptic {
  none,
  selection,
  light,
  medium;

  Future<void> play() => switch (this) {
    none => Future<void>.value(),
    selection => AtchaHaptics.selection(),
    light => AtchaHaptics.light(),
    medium => AtchaHaptics.medium(),
  };
}

/// Builds [child] with full motion, or (under reduced motion) the static
/// end state the builder receives as `reduced: true`.
class ReducedMotionBuilder extends StatelessWidget {
  const ReducedMotionBuilder({super.key, required this.builder});

  final Widget Function(BuildContext context, bool reduced) builder;

  @override
  Widget build(BuildContext context) =>
      builder(context, AtchaMotion.isReduced(context));
}

/// `flutter_animate` presets in the ATCHA voice. Each honours reduced
/// motion by rendering its static end state (or nothing animated at all).
///
/// ```dart
/// title.atchaEntrance(index: 0),
/// card.atchaEntrance(index: 1),
/// badge.atchaPop(),
/// ```
///
/// Delays and durations stay short (≤ 700 ms in total) so widget tests that
/// pump a second see the settled state. Perpetual presets ([atchaBreathe],
/// [atchaShimmer]) never settle: tests pump fixed durations around them.
extension AtchaAnimate on Widget {
  /// Fades up into place ([AtchaMotion.entranceDistance]), staggered by
  /// [index] × [AtchaMotion.stagger] plus [delay].
  Widget atchaEntrance({int index = 0, Duration delay = Duration.zero}) =>
      ReducedMotionBuilder(
        builder: (context, reduced) {
          if (reduced) return this;
          const motion = AtchaMotion.standard;
          return animate(delay: delay + motion.stagger * index)
              .fadeIn(
                duration: const Duration(milliseconds: 260),
                curve: AtchaMotion.emphasizedDecelerate,
              )
              .moveY(
                begin: motion.entranceDistance,
                end: 0,
                duration: const Duration(milliseconds: 320),
                curve: AtchaMotion.emphasizedDecelerate,
              );
        },
      );

  /// Pops in with a spring: a badge, a reaction landing, a check.
  Widget atchaPop({Duration delay = Duration.zero}) => ReducedMotionBuilder(
    builder: (context, reduced) {
      if (reduced) return this;
      return animate(delay: delay)
          .fadeIn(duration: const Duration(milliseconds: 160))
          .scaleXY(
            begin: 0.6,
            end: 1,
            duration: const Duration(milliseconds: 520),
            curve: AtchaMotion.pop,
          );
    },
  );

  /// Seals the content (a submitted answer): it softens, blurs a little and
  /// settles back, as if folded into an envelope. Driven by [sealed]; the
  /// static end state under reduced motion.
  Widget atchaSeal({required bool sealed}) => ReducedMotionBuilder(
    builder: (context, reduced) {
      final d = reduced ? Duration.zero : const Duration(milliseconds: 360);
      return animate(target: sealed ? 1 : 0)
          .blurXY(end: 5, duration: d, curve: AtchaMotion.emphasized)
          .scaleXY(end: 0.96, duration: d, curve: AtchaMotion.emphasized)
          .fade(end: 0.55, duration: d, curve: AtchaMotion.emphasized);
    },
  );

  /// A slow breath for waiting states (a partner yet to answer). Static
  /// under reduced motion.
  Widget atchaBreathe({double depth = 0.04}) => ReducedMotionBuilder(
    builder: (context, reduced) {
      if (reduced) return this;
      final half = AtchaMotion.standard.breathe ~/ 2;
      return animate(onPlay: (c) => c.repeat(reverse: true))
          .scaleXY(
            begin: 1,
            end: 1 + depth,
            duration: half,
            curve: Curves.easeInOut,
          )
          .fade(begin: 0.82, end: 1, duration: half, curve: Curves.easeInOut);
    },
  );

  /// A soft light sweep (loading, a premium highlight). Static under
  /// reduced motion.
  Widget atchaShimmer({Color? color, Duration? period}) => ReducedMotionBuilder(
    builder: (context, reduced) {
      if (reduced) return this;
      return animate(onPlay: (c) => c.repeat()).shimmer(
        duration: period ?? const Duration(milliseconds: 1800),
        color: color ?? const Color(0x33FBF5EE),
        angle: 0.35,
        size: 1.4,
      );
    },
  );
}

/// Staggered entrance for a list of children.
extension AtchaAnimateList on List<Widget> {
  /// Each child fades up after the previous one.
  List<Widget> atchaStaggered({Duration delay = Duration.zero}) => [
    for (var i = 0; i < length; i++)
      this[i].atchaEntrance(index: i, delay: delay),
  ];
}
