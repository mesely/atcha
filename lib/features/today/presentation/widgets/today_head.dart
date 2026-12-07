import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The day's headline in the serif with its accent word in the italic
/// ("İyi akşamlar, *Defne*"), then an optional quiet line. The board's
/// `.h2` + `.small.muted` (the date sits in the top row beside the bell).
class TodayHead extends StatelessWidget {
  const TodayHead({
    super.key,
    required this.headline,
    this.sub,
    this.subMaxWidth = 300,
    this.compact = false,
  });

  /// The headline with its accent word marked `<i>…</i>`.
  final String headline;

  /// The quiet line under it: a sentence, or the day's topic ([TodayTopicLine]).
  final Widget? sub;
  final double subMaxWidth;

  /// A short phone: the headline a size down and the line under it closer,
  /// so the day's card keeps its air above the tab bar.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final style = compact
        ? AtType.h2.copyWith(color: at.ivory, fontSize: 27, height: 32 / 27)
        : AtType.h2.copyWith(color: at.ivory);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          label: atPlain(headline),
          excludeSemantics: true,
          child: Text.rich(
            atRich(headline, style),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        if (sub != null) ...[
          SizedBox(height: compact ? 6 : 8),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: subMaxWidth),
            child: Semantics(liveRegion: true, child: sub),
          ),
        ],
      ],
    );
  }
}

/// A quiet sentence under the headline.
class TodaySubLine extends StatelessWidget {
  const TodaySubLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AtType.small.copyWith(color: context.at.ivory2));
}

/// What the day is about, on one line beside the topic's object (the one on
/// the card's corner): "Zor günde yan yana olmak". Read aloud as the day's
/// topic.
class TodayTopicLine extends StatelessWidget {
  const TodayTopicLine({
    super.key,
    required this.line,
    required this.object,
    required this.hue,
    required this.semanticLabel,
  });

  final String line;
  final String object;
  final AtHue hue;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      key: const ValueKey('today-topic'),
      label: semanticLabel,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AtObject(object, hue, size: 22),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              line,
              style: AtType.small.copyWith(
                color: at.ivory,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
