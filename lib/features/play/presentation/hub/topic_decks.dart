import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import 'paper_bits.dart';

/// The families that are quizzes (how well you know each other), as against
/// games to play: a topic's page groups its families in these two decks.
const quizFamilies = {
  'predict',
  'who_more',
  'kac_kalp',
  'hizli_tur',
  'fark_ettim',
};

/// A deck on a topic's page: a few papers stacked, the top one saying what
/// the deck is, which of its cards comes up this time, and one button that
/// starts it. Nothing to choose unless you want to: "Kendim seçeyim" opens the
/// whole deck.
///
/// The deck is the unit of choice (a topic holds two or three decks, not
/// twelve rows), so starting is one tap and picking is an option.
class TopicDeck extends StatelessWidget {
  const TopicDeck({
    super.key,
    required this.title,
    required this.countLabel,
    required this.hue,
    required this.nextUp,
    required this.nextMeta,
    required this.startLabel,
    required this.onStart,
    this.object,
    this.icon,
    this.chooseLabel,
    this.onChoose,
    this.tilt = 0,
  }) : assert(object != null || icon != null);

  final String title;

  /// "5 seçenek".
  final String countLabel;
  final AtHue hue;
  final String? object;
  final String? icon;

  /// "Bu sefer: Eşleşme" and its facts ("5 soru · 3 dk").
  final String nextUp;
  final String? nextMeta;

  /// "Rastgele başla"; null onStart: the deck cannot be started yet.
  final String startLabel;
  final VoidCallback? onStart;

  /// "Kendim seçeyim": the whole deck to pick from.
  final String? chooseLabel;
  final VoidCallback? onChoose;

  /// Degrees the top paper leans.
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(hue);
    BoxDecoration sheet(Color color) => BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const [
        BoxShadow(color: Color(0x3314020A), offset: Offset(0, 2)),
      ],
    );
    return Padding(
      // The papers behind lean out past the card's sides and foot.
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(-5, 10),
              child: Transform.rotate(
                angle: -2.6 * math.pi / 180,
                child: DecoratedBox(
                  decoration: sheet(tone.paper.withValues(alpha: .55)),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(5, 6),
              child: Transform.rotate(
                angle: 2.2 * math.pi / 180,
                child: DecoratedBox(
                  decoration: sheet(tone.paper.withValues(alpha: .8)),
                ),
              ),
            ),
          ),
          AtPaper(
            tilt: tilt,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            tapes: [AtTapeSpec(hue, left: 26, tilt: -4, width: 72)],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    AtTile(
                      hue: hue,
                      object: object,
                      icon: icon,
                      size: 52,
                      radius: 16,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: AtType.h3.copyWith(
                                color: at.ink,
                                fontSize: 24,
                                height: 28 / 24,
                              ),
                              textScaler: AtchaType.displayScaler(context),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            countLabel,
                            style: AtType.cap.copyWith(color: at.ink2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  nextUp,
                  style: AtType.small.copyWith(
                    color: at.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (nextMeta != null) ...[
                  const SizedBox(height: 2),
                  Text(nextMeta!, style: AtType.cap.copyWith(color: at.ink2)),
                ],
                const SizedBox(height: 16),
                AtButton(
                  label: startLabel,
                  icon: AtIcons.shuffle,
                  onPressed: onStart,
                ),
                if (onChoose != null && chooseLabel != null) ...[
                  const SizedBox(height: 4),
                  Center(
                    child: AtLink(
                      chooseLabel!,
                      onPaper: true,
                      onPressed: onChoose,
                    ),
                  ),
                ] else
                  const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A row of the "Kendim seçeyim" sheet: what it is called and its facts, with
/// a dashed rule under it, on the paper of the sheet.
class DeckPickRow extends StatelessWidget {
  const DeckPickRow({
    super.key,
    required this.title,
    required this.meta,
    required this.hue,
    required this.onPressed,
    this.object,
    this.icon,
    this.last = false,
  }) : assert(object != null || icon != null);

  final String title;
  final String meta;
  final AtHue hue;
  final String? object;
  final String? icon;
  final bool last;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final body = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          AtTile(hue: hue, object: object, icon: icon),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AtType.rowTitle.copyWith(color: at.ink)),
                const SizedBox(height: 2),
                Text(meta, style: AtType.cap.copyWith(color: at.ink2)),
              ],
            ),
          ),
          AtIcon(AtIcons.chevR, size: 20, color: at.ink3),
        ],
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '$title. $meta',
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => last
          ? body
          : DashedRuleBelow(color: at.ink.withValues(alpha: .14), child: body),
    );
  }
}
