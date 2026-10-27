import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The quiet mark of something that opens with Atcha+: a small key and the
/// name, in the section's saffron (or the ink of the paper it sits on).
/// Never a padlock poster, never grey: a locked thing still looks like
/// itself.
class AtchaPlusPill extends StatelessWidget {
  const AtchaPlusPill({super.key, this.onPaper = false, this.dense = false});

  /// On a paper card (the question card, a light surface).
  final bool onPaper;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final ink = onPaper ? at.ink2 : at.hue(AtHue.saffron).deep;
    final line = onPaper ? at.ink : at.hue(AtHue.saffron).deep;
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 7 : 9,
          vertical: dense ? 2 : 3,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: line.withValues(alpha: onPaper ? .06 : .12),
          border: Border.all(color: line.withValues(alpha: onPaper ? .2 : .38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AtIcon(AtIcons.key, size: dense ? 11 : 12, color: ink),
            const SizedBox(width: 4),
            Text(
              context.l10n.atchaPlus,
              style: AtType.cap.copyWith(
                color: ink,
                fontSize: dense ? 11 : 12,
                height: 14 / 12,
                fontWeight: FontWeight.w700,
                letterSpacing: .2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
