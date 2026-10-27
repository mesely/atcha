import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The date as an eyebrow and the day's headline in the serif with its accent
/// word in the italic ("İyi akşamlar, *Defne*"), then an optional quiet
/// line. The board's `.eyebrow` + `.h2` + `.small.muted`.
class TodayHead extends StatelessWidget {
  const TodayHead({
    super.key,
    required this.date,
    required this.headline,
    this.sub,
    this.subMaxWidth = 300,
  });

  /// "24 Ekim · Cumartesi", as the clock says it.
  final String date;

  /// The headline with its accent word marked `<i>…</i>`.
  final String headline;
  final String? sub;
  final double subMaxWidth;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final style = AtType.h2.copyWith(color: at.ivory);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(label: date, excludeSemantics: true, child: AtEyebrow(date)),
        const SizedBox(height: 6),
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
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: subMaxWidth),
            child: Semantics(
              liveRegion: true,
              child: Text(sub!, style: AtType.small.copyWith(color: at.ivory2)),
            ),
          ),
        ],
      ],
    );
  }
}
