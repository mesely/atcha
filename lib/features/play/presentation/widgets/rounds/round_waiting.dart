import 'package:flutter/material.dart';

import '../../../../../design/art/art.dart';
import '../../../../../design/design.dart';
import 'round_look.dart';
import 'round_stage.dart';

/// Your part of the round is done: your answers sealed on a small deck,
/// your partner's orbit breathing while they play. Status only.
class RoundWaiting extends StatelessWidget {
  const RoundWaiting({
    super.key,
    required this.look,
    required this.gameTitle,
    required this.partnerName,
    required this.total,
    required this.partnerDone,
    required this.pending,
    required this.offline,
    required this.onExit,
    required this.bottom,
  });

  final RoundLook look;
  final String gameTitle;
  final String partnerName;
  final int total;
  final int partnerDone;

  /// Some answers are still on their way.
  final bool pending;
  final bool offline;
  final VoidCallback onExit;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = look.world(context);
    return RoundStage(
      look: look,
      title: gameTitle,
      onExit: onExit,
      bottom: bottom,
      alignment: const Alignment(0, -0.2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Your sealed deck.
          Center(
            child: SizedBox(
              width: 260,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  PaperCard(
                    tilt: -0.03,
                    stack: 2,
                    padding: const EdgeInsets.fromLTRB(
                      AtchaSpace.xl,
                      AtchaSpace.x2l,
                      AtchaSpace.xl,
                      AtchaSpace.xl,
                    ),
                    child: Column(
                      children: [
                        const SizedBox(height: AtchaSpace.lg),
                        Text(
                          l10n.roundSealedCount(total),
                          textAlign: TextAlign.center,
                          style: type.headline.copyWith(color: colors.onPaper),
                        ),
                        const SizedBox(height: AtchaSpace.xs),
                        Text(
                          l10n.roundSealedNote,
                          textAlign: TextAlign.center,
                          style: type.footnote.copyWith(
                            color: colors.onPaperSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    right: -AtchaSpace.x2l,
                    bottom: -AtchaSpace.xl,
                    child: ArtObject(
                      look.object,
                      size: 84,
                      tilt: 14,
                      glowColor: world.ink,
                    ),
                  ),
                  Positioned(
                    top: -28,
                    child: Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            Color.lerp(world.ink, colors.wine500, 0.25)!,
                            colors.wine600,
                          ],
                        ),
                        boxShadow: colors.floatingShadow,
                        border: Border.all(
                          color: colors.paperHighlight.withValues(alpha: 0.6),
                          width: 2,
                        ),
                      ),
                      child: Icon(
                        AtchaIcons.lockFill,
                        color: colors.paperHighlight,
                        size: AtchaIcons.sizeLarge,
                      ),
                    ).atchaPop(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AtchaSpace.x3l + AtchaSpace.sm),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                ProgressOrbit(
                  size: 132,
                  progress: 1,
                  partnerProgress: total == 0 ? 0 : partnerDone / total,
                  semanticLabel: l10n.sessionPartnerProgress(
                    partnerDone,
                    total,
                    partnerName,
                  ),
                ),
                Avatar(
                  initial: partnerName,
                  role: AvatarRole.partner,
                  size: 76,
                ).atchaBreathe(),
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.lg),
          Text(
            l10n.sessionPartnerProgress(partnerDone, total, partnerName),
            textAlign: TextAlign.center,
            style: type.tabular(type.caption).copyWith(color: colors.rose),
          ),
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              l10n.sessionWaitingTitle,
              textAlign: TextAlign.center,
              style: type.title2.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AtchaSpace.lg),
            child: Text(
              l10n.sessionWaitingBody(partnerName),
              textAlign: TextAlign.center,
              style: type.callout.copyWith(color: colors.textSecondary),
            ),
          ),
          if (pending) ...[
            const SizedBox(height: AtchaSpace.xl),
            Center(
              child: StatusLine(
                kind: offline ? StatusKind.offline : StatusKind.sending,
                label: offline ? l10n.sessionQueued : l10n.sessionSending,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
