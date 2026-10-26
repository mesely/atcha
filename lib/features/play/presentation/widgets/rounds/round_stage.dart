import 'package:flutter/material.dart';

import '../../../../../core/text/tr_case.dart';
import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import '../../../../session/presentation/avatar_providers.dart';
import 'round_look.dart';

/// The frame every round screen sits in: the family world's stage (a
/// tinted spotlight), a top row with the way out, the game's name, your
/// partner's presence and the progress orbit, a centred play area and a
/// thumb-zone action.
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
    this.focus = const Alignment(0, -0.25),
    this.maxWidth = 560,
    this.alignment = const Alignment(0, -0.2),
    this.scroll = true,
    this.artHeight = 112,
  });

  final RoundLook look;
  final Widget child;

  /// The game's name, set as a family-ink eyebrow.
  final String? title;

  /// A line under the title (usually [PartnerPresence]).
  final Widget? presence;

  /// The top row's end (usually a [RoundOrbit]).
  final Widget? trailing;
  final Widget? bottom;
  final VoidCallback? onExit;

  /// A back arrow (a step inside the item) instead of the close glyph.
  final bool back;

  /// Where the stage's spotlight sits.
  final Alignment focus;
  final double maxWidth;

  /// Where the play area rests when it is shorter than the screen.
  final Alignment alignment;
  final bool scroll;

  /// The couple under the top bar; a dense card (a ranking) takes a smaller one.
  final double artHeight;

  @override
  Widget build(BuildContext context) {
    final world = look.world(context);
    final title = this.title;
    return AtchaBackdrop.stage(
      tint: world.ink,
      focus: focus,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.md,
                  AtchaSpace.xs,
                  AtchaSpace.md,
                  0,
                ),
                child: Center(
                  child: ConstrainedBox(
                    // On wide windows the top row stays with the play area.
                    constraints: BoxConstraints(maxWidth: maxWidth + 96),
                    child: Row(
                      children: [
                        AtchaBackButton(close: !back, onPressed: onExit),
                        const SizedBox(width: AtchaSpace.sm),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (title != null)
                                Semantics(
                                  header: true,
                                  child: Text(
                                    localUpper(context, title),
                                    // Long names (German, large text) take
                                    // a second line rather than an ellipsis.
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: context.type.overline.copyWith(
                                      color: world.ink,
                                    ),
                                  ),
                                ),
                              if (presence != null) ...[
                                const SizedBox(height: AtchaSpace.xs),
                                presence!,
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.sm),
                        SizedBox(
                          width: 52,
                          child: Center(child: trailing ?? const SizedBox()),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // The two of you, as this game plays them (hugging, pointing,
              // toasting, holding flags): your partner is in the room.
              Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.xs),
                child: SizedBox(
                  height: artHeight,
                  child: Center(
                    child: LoveFigure(
                      loveForGame(look.gameTypeId),
                      height: loveForGame(look.gameTypeId).rests
                          ? artHeight * 0.75
                          : artHeight,
                      settle: false,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final area = Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AtchaSpace.gutter,
                        AtchaSpace.lg,
                        AtchaSpace.gutter,
                        AtchaSpace.lg,
                      ),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: maxWidth),
                          child: child,
                        ),
                      ),
                    );
                    if (!scroll) return area;
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Align(alignment: alignment, child: area),
                      ),
                    );
                  },
                ),
              ),
              if (bottom != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AtchaSpace.gutter,
                    AtchaSpace.sm,
                    AtchaSpace.gutter,
                    AtchaSpace.lg,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: bottom,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Your progress (ivory, outer) and your partner's (rose, inner) through
/// the round, with "2/5" in the middle.
class RoundOrbit extends StatelessWidget {
  const RoundOrbit({
    super.key,
    required this.index,
    required this.total,
    required this.mine,
    required this.partner,
    this.size = 48,
  });

  /// The card you are on, 1-based.
  final int index;
  final int total;

  /// Items you have answered, and your partner (status only).
  final int mine;
  final int partner;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final safe = total == 0 ? 1 : total;
    return ProgressOrbit(
      size: size,
      progress: mine / safe,
      partnerProgress: partner / safe,
      semanticLabel: l10n.sessionProgressSemantics(index, total),
      center: Text(
        l10n.sessionProgress(index, total),
        style: context.type
            .tabular(context.type.caption)
            .copyWith(color: context.colors.textPrimary),
      ),
    );
  }
}

/// Your partner, present in the round: their mark and where they are
/// ("Emre · 3/5", "Emre henüz başlamadı", "Emre bitirdi, seni bekliyor").
/// Status only; never content.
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
    final colors = context.colors;
    final finished = total > 0 && done >= total;
    final label = finished
        ? l10n.roundPartnerDone(partnerName)
        : done == 0
        ? l10n.roundPartnerNotStarted(partnerName)
        : l10n.roundPartnerProgress(done, total, partnerName);
    return Semantics(
      label: label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SessionAvatar(
            initial: partnerName,
            role: AvatarRole.partner,
            size: 20,
            waiting: done == 0,
            breathe: done == 0,
          ),
          const SizedBox(width: AtchaSpace.sm),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: context.type.caption.copyWith(
                color: finished ? colors.rose : colors.textSecondary,
              ),
            ),
          ),
        ],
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

/// A short label in the family ink above a step ("SENİN CEVABIN").
class RoundStepLabel extends StatelessWidget {
  const RoundStepLabel({
    super.key,
    required this.label,
    this.color,
    this.leading,
    this.center = false,
  });

  final String label;
  final Color? color;
  final Widget? leading;
  final bool center;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: center ? MainAxisSize.min : MainAxisSize.max,
      mainAxisAlignment: center
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: AtchaSpace.sm),
        ],
        Flexible(
          child: Text(
            localUpper(context, label),
            style: context.type.overline.copyWith(
              color: color ?? context.inkSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
