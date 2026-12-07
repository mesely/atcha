import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/presentation/widgets/session_faces.dart';
import 'round_look.dart';

/// The frame every round screen sits in: a pushed page of the board (a round
/// close button, the game's name as the eyebrow, your progress at the right),
/// your partner's presence under the bar and the item below it, with a
/// thumb-zone action pinned at the bottom.
class RoundStage extends StatelessWidget {
  const RoundStage({
    super.key,
    required this.look,
    required this.child,
    this.title,
    this.presence,
    this.trailing,
    this.bottom,
    this.onExit,
    this.back = false,
    this.maxWidth = 560,
    this.fill = false,
    this.center = false,
    this.lean = 0,
  });

  final RoundLook look;
  final Widget child;

  /// The game's name, the eyebrow in the bar.
  final String? title;

  /// A line under the bar (usually [PartnerPresence]).
  final Widget? presence;

  /// The bar's round end (usually a [RoundOrbit]).
  final Widget? trailing;
  final Widget? bottom;
  final VoidCallback? onExit;

  /// A back arrow (a step inside the item) instead of the close glyph.
  final bool back;
  final double maxWidth;

  /// The child is given the page's whole height (it scrolls only when it is
  /// taller), so it can share out the room itself, a [Spacer] at a time.
  final bool fill;

  /// The presence line and the child sit in the middle of the page's height
  /// (no band of empty canvas under a short card); a taller child scrolls.
  final bool center;

  /// With [center], how far a short child leans from the middle towards the
  /// pinned action (0 the middle, 1 right above it), so a tall control (a
  /// ladder) ends near the button it fills.
  final double lean;

  @override
  Widget build(BuildContext context) {
    if (center && !fill) {
      return AtPage(
        title: title,
        exit: back ? AtchaPageExit.back : AtchaPageExit.close,
        onExit: onExit,
        actions: [?trailing],
        bottom: bottom,
        maxWidth: maxWidth,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        slivers: [
          SliverLayoutBuilder(
            builder: (context, constraints) {
              // The room under the bar; the air above the pinned action is
              // kept inside it.
              final room =
                  constraints.viewportMainAxisExtent -
                  constraints.precedingScrollExtent;
              return SliverToBoxAdapter(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: math.max(0, room)),
                  // Even air above and below: the links under the room
                  // already keep their own distance from it.
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Align(
                      alignment: Alignment(0, lean),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (presence != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 14),
                              child: Center(child: presence),
                            ),
                          child,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      );
    }
    if (fill) {
      return AtPage(
        title: title,
        exit: back ? AtchaPageExit.back : AtchaPageExit.close,
        onExit: onExit,
        actions: [?trailing],
        bottom: bottom,
        maxWidth: maxWidth,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (presence != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Center(child: presence),
                    ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ],
      );
    }
    return AtPage(
      title: title,
      exit: back ? AtchaPageExit.back : AtchaPageExit.close,
      onExit: onExit,
      actions: [?trailing],
      bottom: bottom,
      maxWidth: maxWidth,
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 28),
      children: [
        if (presence != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Center(child: presence),
          ),
        child,
      ],
    );
  }
}

/// Where you are in the round and how far your partner is: your arc outside
/// (as far as the card you are on, so "3/3" is a full ring), your partner's
/// inside (in the family's hue), "2/5" in the middle. The size of a bar
/// button.
class RoundOrbit extends StatelessWidget {
  const RoundOrbit({
    super.key,
    required this.look,
    required this.index,
    required this.total,
    required this.partner,
    this.size = 44,
  });

  final RoundLook look;

  /// The card you are on, 1-based.
  final int index;
  final int total;

  /// Items your partner has answered (status only).
  final int partner;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final safe = total == 0 ? 1 : total;
    return ProgressOrbit(
      size: size,
      progress: index / safe,
      partnerProgress: partner / safe,
      color: at.ivory,
      partnerColor: at.hue(look.hue).ink,
      semanticLabel: l10n.sessionProgressSemantics(index, total),
      center: Text(
        l10n.sessionProgress(index, total),
        textScaler: TextScaler.noScaling,
        style: AtType.cap.copyWith(
          fontSize: 11,
          height: 1,
          fontFeatures: const [FontFeature.tabularFigures()],
          color: at.ivory,
        ),
      ),
    );
  }
}

/// Your partner, present in the round once they have played: their face and
/// where they are ("Emre · 3/5", "Emre bitirdi") on a quiet felt pill.
/// Status only; never content. Not shown before they start.
class PartnerPresence extends StatelessWidget {
  const PartnerPresence({
    super.key,
    required this.partnerName,
    required this.done,
    required this.total,
  });

  final String partnerName;
  final int done;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final finished = total > 0 && done >= total;
    final label = finished
        ? l10n.roundPartnerDone(partnerName)
        : l10n.roundPartnerProgress(done, total, partnerName);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: AtFelt(
        flat: true,
        radius: 20,
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SessionFace(partner: true, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AtType.cap.copyWith(
                  color: finished ? at.hue(AtHue.nar).deep : at.ivory2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Card-to-card motion: the next card slides in from the right and
/// settles, the last one steps back and fades. Keyed by the caller
/// (item and step). Reduced motion: a short crossfade.
class RoundSwitcher extends StatelessWidget {
  const RoundSwitcher({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final reduced = context.reduceMotion;
    return AnimatedSwitcher(
      duration: motion.fast,
      reverseDuration: motion.base,
      switchInCurve: AtchaMotion.emphasizedDecelerate,
      switchOutCurve: AtchaMotion.emphasizedAccelerate,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) {
        final fade = FadeTransition(opacity: animation, child: child);
        if (reduced) return fade;
        final entering = child.key == this.child.key;
        return AnimatedBuilder(
          animation: animation,
          child: fade,
          builder: (context, child) {
            final t = 1 - animation.value;
            final dx = entering ? 48 * t : -24 * t;
            final scale = entering ? 1 - 0.04 * t : 1 - 0.06 * t;
            return Transform.translate(
              offset: Offset(dx, 0),
              child: Transform.scale(scale: scale, child: child),
            );
          },
        );
      },
      child: child,
    );
  }
}
