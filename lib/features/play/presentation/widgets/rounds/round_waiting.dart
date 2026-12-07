import 'package:flutter/material.dart';

import '../../../../../design/design.dart';
import '../../../../question/presentation/widgets/envelope.dart';
import '../../../../question/presentation/widgets/queued_pill.dart';
import 'round_choices.dart';
import 'round_look.dart';
import 'round_stage.dart';

/// Your part of the round is done and your last answers are still on their
/// way (the board's `bugun-waiting`): your answers as small sealed letters
/// fanned on a taped paper, the two of you looking over it, and where your
/// partner is in the round as one quiet badge, held in the middle of the
/// page. Status only.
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
    final progress = l10n.sessionPartnerProgress(
      partnerDone,
      total,
      partnerName,
    );
    return RoundStage(
      look: look,
      title: gameTitle,
      onExit: onExit,
      bottom: bottom,
      // The title, the letters and the quiet line under them are one block
      // in the middle of the room: no band of empty canvas between them.
      fill: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Spacer(),
          Semantics(
            header: true,
            child: Text(
              l10n.sessionWaitingTitle,
              textScaler: AtchaType.displayScaler(context),
              style: AtType.h2.copyWith(color: at.ivory),
            ),
          ),
          // Room for the two of you over the paper, clear of the title.
          SizedBox(height: bust ? 96 : 20),
          Semantics(
            label: progress,
            child: AtPaper(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
              tapes: [AtTapeSpec(look.hue, right: 30, tilt: 4)],
              // Both of you look over the letters: the round is still the
              // two of yours.
              under: [if (bust) const AtPeek(alt: true, size: 92, top: -60)],
              // The bar already names the game: the paper holds your
              // answers, one small sealed letter each, fanned like a hand of
              // cards; the ones your partner has not reached yet step back.
              child: Center(
                child: _LetterFan(count: total, matched: partnerDone),
              ),
            ),
          ),
          const SizedBox(height: 18),
          // Where your partner is, as one quiet badge; and, while some of
          // your answers are still on this phone, the same pill as a
          // question's.
          ExcludeSemantics(
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _Badge(progress),
                if (pending)
                  QueuedPill(
                    label: offline
                        ? l10n.answerQueuedOffline
                        : l10n.sessionSending,
                    offline: offline,
                  ),
              ],
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

/// A quiet felt badge: your partner's place in the round ("Hilal · 2/5").
class _Badge extends StatelessWidget {
  const _Badge(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      flat: true,
      radius: 18,
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      child: Text(
        label,
        style: AtType.cap.copyWith(
          color: at.ivory2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

/// Where the [i]-th of [n] letters sits from the middle, -1 to 1.
double _arc(int i, int n) => n < 2 ? 0 : (i - (n - 1) / 2) / ((n - 1) / 2);

/// Your answers of the round as small sealed letters, fanned: one per card
/// (at most seven), each turned a little more than the one before.
class _LetterFan extends StatelessWidget {
  const _LetterFan({required this.count, required this.matched});

  final int count;

  /// How many of the cards your partner has answered too: the letters after
  /// them are dimmed.
  final int matched;

  @override
  Widget build(BuildContext context) {
    final n = count.clamp(1, 7);
    final paper = context.at.paper.withValues(alpha: .5);
    const width = 60.0;
    const step = 42.0;
    final span = width + step * (n - 1);
    return ExcludeSemantics(
      child: SizedBox(
        width: span,
        height: width * SealedEnvelope.aspect + 26,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (var i = 0; i < n; i++)
              Positioned(
                left: step * i,
                // An arc: the middle letters stand a little higher.
                top: 4 + 10 * _arc(i, n) * _arc(i, n),
                // Faded into the paper rather than see-through, so the
                // letters under it never show.
                child: ColorFiltered(
                  colorFilter: ColorFilter.mode(
                    i < matched ? const Color(0x00000000) : paper,
                    BlendMode.srcATop,
                  ),
                  child: SealedEnvelope(
                    owner: EnvelopeOwner.you,
                    width: width,
                    tilt: n == 1 ? 0 : (i - (n - 1) / 2) * 0.12,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
