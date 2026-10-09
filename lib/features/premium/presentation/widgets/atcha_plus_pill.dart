import 'package:flutter/material.dart';

import '../../../../design/design.dart';

/// The quiet mark of something that opens with Atcha+: a small lock and the
/// name, in the theme's warm champagne/honey. Never a padlock poster, never
/// grey: a locked thing still looks like itself.
class AtchaPlusPill extends StatelessWidget {
  const AtchaPlusPill({super.key, this.onPaper = false, this.dense = false});

  /// On a paper/ivory card (BORDO's question card, GÜNEŞ surfaces).
  final bool onPaper;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final ink = onPaper ? colors.roseDeep : colors.champagne;
    return ExcludeSemantics(
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: dense ? 7 : 9,
          vertical: dense ? 2 : 3,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.pillAll,
          color: ink.withValues(alpha: 0.12),
          border: Border.all(color: ink.withValues(alpha: 0.38)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              AtchaIcons.lockFill,
              size: AtchaIcons.scaled(context, dense ? 10 : 11),
              color: ink,
            ),
            const SizedBox(width: 4),
            Text(
              context.l10n.atchaPlus,
              style: context.type.caption.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
