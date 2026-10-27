import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../guides/domain/guide.dart';
import '../../../guides/presentation/journey_meta.dart';
import '../../domain/pack_catalog.dart';
import '../../domain/topic_bond.dart';
import '../play_format.dart';
import 'bond_blocks.dart';
import 'play_visuals.dart';

/// A topic as the pair does it: its round medallion in the topic's hue and
/// the title underneath (bare type, no box), and, once there is a [bond], the
/// five stars of the couple's stage in it.
class ThemeCard extends StatelessWidget {
  const ThemeCard({
    super.key,
    required this.pack,
    required this.onPressed,
    this.medalSize = 88,
    this.bond,
  });

  final ThemePack pack;
  final VoidCallback onPressed;
  final double medalSize;

  /// The couple's bond in this topic: its stars and stage show under the name.
  final TopicBond? bond;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, pack.title);
    final nameStyle = type.footnote.copyWith(
      color: colors.textPrimary,
      fontWeight: FontWeight.w600,
    );
    final nameHeight = MediaQuery.textScalerOf(context)
        .scale(nameStyle.fontSize! * nameStyle.height! * 2);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        if (bond != null && !pack.locked)
          l10n.bondCoverSemantics(title, bondStageName(l10n, bond!.stage))
        else
          title,
        if (pack.locked) l10n.playLockedPremium,
      ].join(', '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              TopicMedal(pack.id, size: medalSize),
              if (pack.locked)
                const Positioned(right: 0, top: 0, child: LockDot()),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          // Two lines are reserved, so the stars of a row sit on one line
          // whatever the names.
          SizedBox(
            height: nameHeight,
            child: Center(
              child: Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: nameStyle,
              ),
            ),
          ),
          if (bond != null && !pack.locked) ...[
            const SizedBox(height: AtchaSpace.xs),
            BondStars(
              bond: bond!,
              color: colors.hue(AtchaHue.talk).ink,
              size: 13,
            ),
            const SizedBox(height: 2),
            Text(
              bondStageName(l10n, bond!.stage),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.caption.copyWith(
                color: colors.textTertiary,
                fontSize: 11,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A journey as calm, editorial paper. The hierarchy is fixed: what it is
/// about (the cover, the title), why you might do it (the line under it), how
/// long, how many steps, where you are: the last three are [JourneyMeta], in
/// the same slots on every card whatever the words.
class GuideCard extends StatelessWidget {
  const GuideCard({
    super.key,
    required this.guide,
    required this.onPressed,
    this.expand = false,
    this.compact = false,
    this.progress,
  });

  final GuideSummary guide;
  final VoidCallback onPressed;

  /// Fill the height the parent gives (shelves); otherwise wrap.
  final bool expand;

  /// Keşfet's shelf: a wider, lower cover and fewer words, so journeys sit
  /// under the main content instead of competing with it.
  final bool compact;

  /// Where the couple is while a session of this journey is open.
  final JourneyProgress? progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = localized(context, guide.title);
    final category = guideCategoryLabel(l10n, guide.category);
    final active = guide.activeSessionId != null;
    final open = progress ?? const JourneyProgress(done: 0, total: 0);
    final done = !active && guide.completedCount > 0;
    final locked = guide.locked && !active;
    final state = JourneyMeta.stateLabel(
      l10n,
      progress: active ? open : null,
      done: done,
      locked: locked,
    );
    return PaperCard(
      hue: AtchaHue.journey,
      onPressed: onPressed,
      semanticLabel: [
        category,
        title,
        l10n.guideMinutes(guide.minutes),
        l10n.guideStepCount(guide.stepCount),
        ?state,
      ].join(', '),
      padding: compact
          ? const EdgeInsets.all(AtchaSpace.md)
          : const EdgeInsets.fromLTRB(
              AtchaSpace.lg + 2,
              AtchaSpace.lg + 2,
              AtchaSpace.lg + 2,
              AtchaSpace.lg,
            ),
      child: Builder(
        builder: (context) {
          final type = context.type;
          final colors = context.colors;
          final titleStyle = (compact ? type.headline : type.title3).copyWith(
            color: context.ink,
          );
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: AtchaRadius.smAll,
                child: AspectRatio(
                  aspectRatio: compact ? 2.2 : 1.5,
                  child: GuideArt(guide.id, guide.category, guide.art),
                ),
              ),
              SizedBox(height: compact ? AtchaSpace.sm : AtchaSpace.md),
              // What it is (left) and where you are (right) share the first
              // line; the facts sit at the foot, at the same height on every
              // card.
              Padding(
                padding: const EdgeInsets.only(top: AtchaSpace.xs),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.overline.copyWith(color: colors.roseDeep),
                      ),
                    ),
                    JourneyStateBadge(
                      progress: active ? open : null,
                      done: done,
                      locked: locked,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AtchaSpace.xxs),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: titleStyle,
              ),
              const SizedBox(height: AtchaSpace.xs),
              Text(
                localized(context, guide.subtitle),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.subhead.copyWith(color: context.inkSecondary),
              ),
              if (expand)
                const Spacer()
              else
                const SizedBox(height: AtchaSpace.md),
              if (expand) const SizedBox(height: AtchaSpace.md),
              JourneyFacts(minutes: guide.minutes, steps: guide.stepCount),
            ],
          );
        },
      ),
    );
  }
}

/// What every Keşfet tile wears: a flat tonal block (a functional surface),
/// no gradient, no hairline.
BoxDecoration exploreTileDecoration(
  AtchaFamilyWorld world, {
  required bool highlighted,
}) => BoxDecoration(
  borderRadius: AtchaRadius.mdAll,
  color: Color.lerp(world.deep, world.ink, highlighted ? 0.14 : 0.04),
);

/// Kept so call sites stay valid: tiles carry no sheen any more.
class ExploreTileSheen extends StatelessWidget {
  const ExploreTileSheen({super.key, required this.world});

  final AtchaFamilyWorld world;

  @override
  Widget build(BuildContext context) => const Positioned(
    left: 0,
    top: 0,
    width: 0,
    height: 0,
    child: SizedBox.shrink(),
  );
}
