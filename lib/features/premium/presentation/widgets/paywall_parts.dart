import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';

/// Something Premium opens, as the paywall previews it and the active
/// state lists it.
@immutable
class PremiumFeature {
  const PremiumFeature({
    required this.object,
    required this.title,
    required this.detail,
    this.route,
  });

  final AtchaObject object;
  final String title;
  final String detail;

  /// Where the active state takes you (null: not tappable).
  final String? route;
}

/// The six things Premium opens, in the order a couple meets them. Only
/// what the server actually gates is listed here.
List<PremiumFeature> premiumFeatures(
  BuildContext context, {
  Map<AtchaObject, String> routes = const {},
}) {
  final l10n = context.l10n;
  PremiumFeature f(AtchaObject o, String title, String detail) =>
      PremiumFeature(object: o, title: title, detail: detail, route: routes[o]);
  return [
    f(
      AtchaObject.speechBalloon,
      l10n.premiumFeatToday,
      l10n.premiumFeatTodayDetail,
    ),
    f(
      AtchaObject.gameDie,
      l10n.premiumFeatExplore,
      l10n.premiumFeatExploreDetail,
    ),
    f(
      AtchaObject.hotBeverage,
      l10n.premiumFeatIdeas,
      l10n.premiumFeatIdeasDetail,
    ),
    f(AtchaObject.sparkles, l10n.premiumFeatNew, l10n.premiumFeatNewDetail),
  ];
}

/// The three-day welcome access, said once and calmly: when it ends and
/// what stays open after. No countdown clock, no pressure.
class PreviewNote extends StatelessWidget {
  const PreviewNote({super.key, this.endsAt});

  final DateTime? endsAt;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final ends = endsAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Container(
      padding: const EdgeInsets.all(AtchaSpace.lg),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: colors.champagne.withValues(alpha: 0.10),
        border: Border.all(color: colors.champagne.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.previewTitle,
            style: type.headline.copyWith(color: colors.textPrimary),
          ),
          if (ends != null) ...[
            const SizedBox(height: AtchaSpace.xs),
            Text(
              l10n.previewPaywallNote(
                DateFormat.MMMMEEEEd(locale).add_Hm().format(ends.toLocal()),
              ),
              style: type.subhead.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}

/// The paywall's opening: the champagne two-circle scene, an eyebrow, the
/// headline and one line of lead.
class PaywallHero extends StatelessWidget {
  const PaywallHero({
    super.key,
    required this.eyebrow,
    required this.title,
    this.lead,
    this.overlay,
    this.sceneHeight = 156,
  });

  final String eyebrow;
  final String title;
  final String? lead;

  /// Drawn over the scene's top-right (a celebration).
  final Widget? overlay;
  final double sceneHeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    // The bespoke Atcha Plus hero (#55/56) stands a little taller than the
    // drawn scene it replaces.
    final bespoke = AtchaArtwork.premiumHero.isBuilt(colors.variant);
    final height = bespoke ? sceneHeight + AtchaSpace.x2l : sceneHeight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              AtchaArt(
                AtchaArtwork.premiumHero,
                maxHeight: height,
                fallback: AtchaScene(
                  AtchaIllustration.paywallHero,
                  height: sceneHeight,
                ),
              ).atchaEntrance(),
              ?overlay,
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Center(child: Eyebrow(eyebrow, color: colors.champagne)),
        const SizedBox(height: AtchaSpace.sm),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: type.title1.copyWith(color: colors.textPrimary),
          ),
        ),
        if (lead != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Text(
                lead!,
                textAlign: TextAlign.center,
                style: type.callout.copyWith(color: colors.textSecondary),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// "One purchase opens it for both of you", with the two of you.
class ForBothNote extends StatelessWidget {
  const ForBothNote({
    super.key,
    required this.yourName,
    required this.partnerName,
    required this.title,
    required this.detail,
    this.yourImage,
    this.partnerImage,
  });

  final String yourName;
  final String? partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return GlassSurface(
      tint: colors.champagne.withValues(alpha: 0.07),
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.lg,
        vertical: AtchaSpace.md + 2,
      ),
      child: Row(
        children: [
          PairedAvatars(
            yourName: yourName,
            partnerName: partnerName,
            yourImage: yourImage,
            partnerImage: partnerImage,
            size: 38,
            partnerWaiting: partnerName == null,
          ),
          const SizedBox(width: AtchaSpace.md + 2),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: type.subhead.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AtchaSpace.xxs),
                Text(
                  detail,
                  style: type.footnote.copyWith(color: colors.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Feature tiles in two columns (three on wide screens): a 3D object on
/// a champagne glow, a title and one line.
class PremiumFeatureGrid extends StatelessWidget {
  const PremiumFeatureGrid({
    super.key,
    required this.features,
    this.unlocked = false,
    this.onOpen,
  });

  final List<PremiumFeature> features;

  /// The active state: a check on each tile, and tiles open their screen.
  final bool unlocked;
  final void Function(PremiumFeature feature)? onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 520 ? 3 : 2;
        const gap = AtchaSpace.md;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (var i = 0; i < features.length; i++)
              SizedBox(
                width: width,
                child: _FeatureTile(
                  feature: features[i],
                  unlocked: unlocked,
                  tilt: i.isEven ? -8 : 6,
                  onPressed: onOpen == null || features[i].route == null
                      ? null
                      : () => onOpen!(features[i]),
                ).atchaEntrance(index: i),
              ),
          ],
        );
      },
    );
  }
}

/// The paywall's preview: the same tiles as a snapping shelf, so the
/// plans stay close to the top.
class PremiumFeatureShelf extends StatelessWidget {
  const PremiumFeatureShelf({super.key, required this.features});

  final List<PremiumFeature> features;

  /// Tile height for the current text size (two lines of title and two of
  /// detail at most).
  static double heightFor(BuildContext context) =>
      100 + MediaQuery.textScalerOf(context).scale(78);

  @override
  Widget build(BuildContext context) => AtchaShelf.children(
    itemWidth: 152,
    height: heightFor(context),
    padding: EdgeInsets.zero,
    children: [
      for (var i = 0; i < features.length; i++)
        _FeatureTile(
          feature: features[i],
          unlocked: false,
          compact: true,
          tilt: i.isEven ? -8 : 6,
        ).atchaEntrance(index: i),
    ],
  );
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.feature,
    required this.unlocked,
    required this.tilt,
    this.onPressed,
    this.compact = false,
  });

  final PremiumFeature feature;
  final bool unlocked;
  final double tilt;

  /// Fills a fixed-height shelf slot; text keeps to two lines each.
  final bool compact;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    Widget tile(AtchaPressState? state) => GlassSurface(
      tint: state?.highlighted ?? false
          ? colors.champagne.withValues(alpha: 0.10)
          : null,
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.md,
        AtchaSpace.md,
        AtchaSpace.md,
        AtchaSpace.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ObjectGlyph(feature.object, color: colors.champagne),
              const Spacer(),
              if (unlocked)
                Icon(
                  AtchaIcons.successFill,
                  size: AtchaIcons.scaled(context, 20),
                  color: colors.champagne,
                )
              else if (onPressed != null)
                Icon(
                  AtchaIcons.chevron,
                  size: AtchaIcons.scaled(context, 16),
                  color: colors.textTertiary,
                ),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            feature.title,
            maxLines: compact ? 2 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
            style: type.subhead.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AtchaSpace.xxs),
          Text(
            feature.detail,
            maxLines: compact ? 2 : null,
            overflow: compact ? TextOverflow.ellipsis : null,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
      ),
    );
    if (onPressed == null) return MergeSemantics(child: tile(null));
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: feature.title,
      semanticHint: feature.detail,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => tile(state),
    );
  }
}

/// What Atcha+ opens, as rows on one champagne card: the object, the name and
/// one honest line each (only what the server actually gates).
class PremiumPlusList extends StatelessWidget {
  const PremiumPlusList({super.key, required this.features});

  final List<PremiumFeature> features;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return GlassSurface(
      key: const ValueKey('premium_plus_list'),
      tint: colors.champagne.withValues(alpha: 0.07),
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.lg,
        vertical: AtchaSpace.sm,
      ),
      child: Column(
        children: [
          for (final (i, f) in features.indexed) ...[
            if (i > 0) Divider(height: 1, color: colors.glassBorder),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ObjectGlyph(f.object, color: colors.champagne),
                  const SizedBox(width: AtchaSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.title,
                          style: type.subhead.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AtchaSpace.xxs),
                        Text(
                          f.detail,
                          style: type.footnote.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ).atchaEntrance(index: i),
          ],
        ],
      ),
    );
  }
}

/// What stays free for ever, with the support art beside the title: said
/// plainly, nothing in it is a teaser.
class PremiumFreeCard extends StatelessWidget {
  const PremiumFreeCard({super.key, required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return GlassSurface(
      key: const ValueKey('premium_always_free'),
      padding: const EdgeInsets.all(AtchaSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                ),
              ),
              SizedBox(
                width: 96,
                height: 80,
                child: AtchaArt(
                  AtchaArtwork.premiumSupport,
                  maxHeight: 80,
                  fallback: ObjectGlyph(
                    AtchaObject.sparkles,
                    size: 48,
                    color: colors.champagne,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      AtchaIcons.successFill,
                      size: AtchaIcons.scaled(context, 16),
                      color: colors.champagne,
                    ),
                  ),
                  const SizedBox(width: AtchaSpace.sm),
                  Expanded(
                    child: Text(
                      item,
                      style: type.subhead.copyWith(color: colors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One subscription plan. The price is the store's own localized string.
class PlanCard extends StatelessWidget {
  const PlanCard({
    super.key,
    required this.title,
    required this.detail,
    required this.price,
    required this.selected,
    required this.onPressed,
  });

  final String title;
  final String detail;
  final String price;
  final bool selected;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final stacked = MediaQuery.textScalerOf(context).scale(15) > 22.5;
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: '$title, $price. $detail',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) {
        final ink = selected ? colors.onPaper : colors.textPrimary;
        final inkSoft = selected
            ? colors.onPaperSecondary
            : colors.textTertiary;
        final priceLabel = Text(
          price,
          style: type.headline.copyWith(
            color: ink,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        );
        return AnimatedContainer(
          duration: context.motion.base,
          curve: context.motion.curve,
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(
            horizontal: AtchaSpace.lg,
            vertical: AtchaSpace.md + 2,
          ),
          decoration: BoxDecoration(
            borderRadius: AtchaRadius.lgAll,
            color: selected
                ? colors.paper
                : colors.textPrimary.withValues(alpha: 0.05),
            border: Border.all(
              color: selected ? colors.champagne : colors.glassBorder,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: colors.champagne.withValues(alpha: 0.22),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: Opacity(
            opacity: state.enabled || selected ? 1 : 0.55,
            child: Row(
              children: [
                _PlanRadio(selected: selected),
                const SizedBox(width: AtchaSpace.md + 2),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: type.headline.copyWith(color: ink)),
                      const SizedBox(height: AtchaSpace.xxs),
                      Text(
                        detail,
                        style: type.footnote.copyWith(color: inkSoft),
                      ),
                      if (stacked) ...[
                        const SizedBox(height: AtchaSpace.sm),
                        priceLabel,
                      ],
                    ],
                  ),
                ),
                if (!stacked) ...[
                  const SizedBox(width: AtchaSpace.md),
                  priceLabel,
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlanRadio extends StatelessWidget {
  const _PlanRadio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: context.motion.fast,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? colors.paperSelection : Colors.transparent,
        border: Border.all(
          color: selected
              ? colors.ink
              : colors.textPrimary.withValues(alpha: 0.4),
          width: 1.5,
        ),
      ),
      child: selected
          ? Icon(
              AtchaIcons.check,
              size: 14,
              color: colors.onPaperSelection,
            ).atchaPop()
          : null,
    );
  }
}

/// How a purchase or restore went, when it needs words: pending, refused,
/// nothing to restore, or the store being away.
class PurchaseStatusPanel extends StatelessWidget {
  const PurchaseStatusPanel({
    super.key,
    required this.object,
    required this.message,
    this.title,
    this.action,
  });

  final AtchaObject object;
  final String? title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Semantics(
      liveRegion: true,
      child: GlassSurface(
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ObjectGlyph(object, size: 40, color: colors.champagne),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: AtchaSpace.xs),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null) ...[
                          Text(
                            title!,
                            style: type.subhead.copyWith(
                              color: colors.textPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: AtchaSpace.xxs),
                        ],
                        Text(
                          message,
                          style: type.footnote.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (action != null) ...[
              const SizedBox(height: AtchaSpace.md),
              action!,
            ],
          ],
        ),
      ),
    ).atchaEntrance();
  }
}
