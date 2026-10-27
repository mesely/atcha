import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/presentation/widgets/session_faces.dart';
import 'round_choices.dart';
import 'round_look.dart';
import 'round_stage.dart';

/// Your part of the round is done and your last answers are still on their
/// way (the board's `bugun-waiting`): your answers sealed in a letter on taped
/// paper, your partner looking over it, and where they are in the round on a
/// quiet felt row. Status only.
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
    final at = context.at;
    final bust = !roundLargeText(context);
    final tone = at.hue(look.hue);
    return RoundStage(
      look: look,
      title: gameTitle,
      onExit: onExit,
      bottom: bottom,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.sessionWaitingTitle,
              textScaler: AtchaType.displayScaler(context),
              style: AtType.h2.copyWith(color: at.ivory),
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 310),
            child: Text(
              l10n.sessionWaitingBody(partnerName),
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
          SizedBox(height: bust ? 92 : 28),
          AtPaper(
            padding: const EdgeInsets.fromLTRB(22, 24, 22, 22),
            tapes: [AtTapeSpec(look.hue, right: 30, tilt: 4)],
            under: [
              if (bust)
                const AtPeek(
                  who: AtPeekWho.selo,
                  alt: true,
                  size: 104,
                  tilt: 4,
                  top: -70,
                  left: 34,
                ),
            ],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtEyebrow(gameTitle, onPaper: true),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    color: at.ink.withValues(alpha: .06),
                  ),
                  child: Row(
                    children: [
                      const AtObject('letter', AtHue.rose, size: 54),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.roundSealedCount(total),
                              style: AtType.rowTitle.copyWith(
                                fontSize: 14,
                                height: 19 / 14,
                                color: at.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              l10n.roundSealedNote,
                              style: AtType.cap.copyWith(color: at.ink2),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Semantics(
            label: l10n.sessionPartnerProgress(partnerDone, total, partnerName),
            excludeSemantics: true,
            child: AtFelt(
              flat: true,
              radius: 20,
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              child: Row(
                children: [
                  const SessionFace(
                    partner: true,
                    size: 48,
                    ringWidth: 2.5,
                  ).atchaBreathe(),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.sessionPartnerProgress(
                            partnerDone,
                            total,
                            partnerName,
                          ),
                          style: AtType.rowTitle.copyWith(
                            color: at.ivory,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 8),
                        _Segments(
                          done: partnerDone,
                          total: total,
                          color: tone.ink,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AtIcon(AtIcons.hourglass, size: 22, color: at.ivory3),
                ],
              ),
            ),
          ),
          if (pending) ...[
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AtIcon(
                  offline ? AtIcons.clock : AtIcons.send,
                  size: 18,
                  color: at.ivory2,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    offline ? l10n.sessionQueued : l10n.sessionSending,
                    style: AtType.cap.copyWith(color: at.ivory2),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// One short bar per card of the round, your partner's done ones in the
/// family's hue.
class _Segments extends StatelessWidget {
  const _Segments({
    required this.done,
    required this.total,
    required this.color,
  });

  final int done;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: i < done ? color : at.ivory.withValues(alpha: .14),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
