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
/// starts it. Nothing to choose unless you want to: "Başka oyun" opens the
/// whole deck. Only the page's first deck has the filled button; the others
/// are drawn in outline, so the page has one main action.
///
/// The deck is the unit of choice (a topic holds two or three decks, not
/// twelve rows), so starting is one tap and picking is an option.
class TopicDeck extends StatelessWidget {
  const TopicDeck({
    super.key,
    required this.title,
    required this.hue,
    required this.nextUp,
    required this.startLabel,
    this.startIcon,
    this.primary = true,
    this.countLabel,
    this.nextMeta,
    required this.onStart,
    this.object,
    this.icon,
    this.chooseLabel,
    this.onChoose,
    this.tilt = 0,
  }) : assert(object != null || icon != null);

  final String title;

  /// "5 seçenek" (null: not said).
  final String? countLabel;
  final AtHue hue;
  final String? object;
  final String? icon;

  /// "Bu sefer: Eşleşme" and, when given, a quiet line under it.
  final String nextUp;
  final String? nextMeta;

  /// "Oyna"; null onStart: the deck cannot be started yet.
  final String startLabel;
  final VoidCallback? onStart;

  /// The button's mark (an arrow to carry on), or none.
  final String? startIcon;

  /// The filled button (the page's main action) or an outlined one.
  final bool primary;

  /// "Başka oyun": the whole deck to pick from.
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
                          if (countLabel != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              countLabel!,
                              style: AtType.cap.copyWith(color: at.ink2),
                            ),
                          ],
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
                if (primary)
                  AtButton(
                    label: startLabel,
                    icon: startIcon,
                    onPressed: onStart,
                  )
                else
                  _OutlineButton(
                    label: startLabel,
                    icon: startIcon,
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

/// A deck's start when another deck holds the page's main action: the same
/// pill as [AtButton], in ink outline on the paper.
class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final String? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtchaPressable(
      onPressed: onPressed,
      borderRadius: BorderRadius.circular(27),
      semanticLabel: label,
      excludeChildSemantics: true,
      pressScale: 1,
      minSize: const Size(54, 48),
      builder: (context, state) => Opacity(
        opacity: onPressed == null ? .5 : 1,
        child: Container(
          height: 54,
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: state.pressed ? at.ink.withValues(alpha: .06) : null,
            borderRadius: BorderRadius.circular(27),
            border: Border.all(color: at.ink.withValues(alpha: .7), width: 1.6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                AtIcon(icon!, size: 22, color: at.ink),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.button.copyWith(
                    color: at.ink,
                    fontSize: 16,
                    letterSpacing: .16,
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

/// A row of the "Başka oyun" sheet: what it is called (and a quiet line,
/// when given), with a dashed rule under it, on the paper of the sheet.
class DeckPickRow extends StatelessWidget {
  const DeckPickRow({
    super.key,
    required this.title,
    required this.hue,
    required this.onPressed,
    this.meta,
    this.object,
    this.icon,
    this.last = false,
  }) : assert(object != null || icon != null);

  final String title;
  final String? meta;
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
                if (meta != null) ...[
                  const SizedBox(height: 2),
                  Text(meta!, style: AtType.cap.copyWith(color: at.ink2)),
                ],
              ],
            ),
          ),
          AtIcon(AtIcons.chevR, size: 20, color: at.ink3),
        ],
      ),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [title, ?meta].join('. '),
      excludeChildSemantics: true,
      scaleOnPress: false,
      builder: (context, state) => last
          ? body
          : DashedRuleBelow(color: at.ink.withValues(alpha: .14), child: body),
    );
  }
}
