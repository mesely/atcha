import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../../guides/domain/guide.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';

/// The world (tint and ink) of a game family by catalog id.
AtchaFamilyWorld familyWorld(BuildContext context, String gameId) =>
    context.colors.family(AtchaFamily.fromKey(gameId) ?? AtchaFamily.predict);

/// The calm world guides live in.
AtchaFamilyWorld guidesWorld(BuildContext context) =>
    context.colors.family(AtchaFamily.guides);

String guideCategoryLabel(AppLocalizations l10n, GuideCategory c) =>
    switch (c) {
      GuideCategory.conversation => l10n.guideCategoryConversation,
      GuideCategory.appreciation => l10n.guideCategoryAppreciation,
      GuideCategory.communication => l10n.guideCategoryCommunication,
      GuideCategory.trust => l10n.guideCategoryTrust,
      GuideCategory.repair => l10n.guideCategoryRepair,
      GuideCategory.ritual => l10n.guideCategoryRitual,
    };

/// The deep tints image-led cards rotate through: the family worlds' deep
/// wines, so a wall of cards stays one warm family, never a rainbow.
const _panelFamilies = [
  AtchaFamily.predict,
  AtchaFamily.wouldYouRather,
  AtchaFamily.whatWouldYouDo,
  AtchaFamily.thisOrThat,
  AtchaFamily.whoMore,
  AtchaFamily.guess,
  AtchaFamily.redGreen,
];

/// A stable panel world for [key] (an art key, an idea id, a pack id).
AtchaFamilyWorld panelWorld(BuildContext context, String key) {
  final hash = key.codeUnits.fold<int>(7, (a, b) => (a * 31 + b) & 0x7fffffff);
  return context.colors.family(_panelFamilies[hash % _panelFamilies.length]);
}

/// How much taller fixed-height shelves get with the user's text size.
double textGrowth(BuildContext context, {double max = 2}) =>
    MediaQuery.textScalerOf(context).clamp(maxScaleFactor: max).scale(1);

/// Hub side inset: the gutter on phones, centring a [maxWidth] column on
/// wide screens.
double hubSide(BuildContext context, {double maxWidth = AtchaSpace.hub}) => math
    .max(AtchaSpace.gutter, (MediaQuery.sizeOf(context).width - maxWidth) / 2);

/// A small champagne lock in a dark disc: premium, never a blocker.
class LockBadge extends StatelessWidget {
  const LockBadge({super.key, this.size = 28, this.label});

  final double size;

  /// Shown beside the lock ("Premium").
  final String? label;

  @override
  Widget build(BuildContext context) {
    return const AtchaPlusPill(dense: true);
  }
}

/// The lock on a topic medallion: a small champagne lock in a wine disc,
/// sitting on the ring. The word ("Premium") is in the semantics label.
class LockDot extends StatelessWidget {
  const LockDot({super.key, this.size = 24});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.backgroundPrimary,
          border: Border.all(color: colors.champagne, width: 1.25),
        ),
        child: Icon(AtchaIcons.lock, size: size * 0.5, color: colors.champagne),
      ),
    );
  }
}

/// A row of quiet metadata: glyph + text pairs separated by space.
class MetaRow extends StatelessWidget {
  const MetaRow({super.key, required this.items, this.color, this.style});

  final List<(IconData?, String)> items;
  final Color? color;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final fg = color ?? context.inkTertiary;
    final textStyle = (style ?? context.type.footnote).copyWith(color: fg);
    return Wrap(
      spacing: AtchaSpace.md,
      runSpacing: AtchaSpace.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final (icon, text) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AtchaIcons.scaled(context, 14), color: fg),
                const SizedBox(width: AtchaSpace.xs),
              ],
              Flexible(child: Text(text, style: textStyle)),
            ],
          ),
      ],
    );
  }
}
