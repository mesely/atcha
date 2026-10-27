import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../design/design.dart';

/// Something Premium opens, as the paywall previews it and the active
/// state lists it.
@immutable
class PremiumFeature {
  const PremiumFeature({
    required this.object,
    required this.hue,
    required this.title,
    required this.detail,
    this.route,
  });

  /// The paper-cut object ([AtObjects.names]) that stands for it.
  final String object;
  final AtHue hue;
  final String title;
  final String detail;

  /// Where the active state takes you (null: not tappable).
  final String? route;
}

/// The four things Premium opens, in the order a couple meets them. Only
/// what the server actually gates is listed here. [routes] names, per
/// object, where the active state takes you.
List<PremiumFeature> premiumFeatures(
  BuildContext context, {
  Map<String, String> routes = const {},
}) {
  final l10n = context.l10n;
  PremiumFeature f(String o, AtHue hue, String title, String detail) =>
      PremiumFeature(
        object: o,
        hue: hue,
        title: title,
        detail: detail,
        route: routes[o],
      );
  return [
    f(
      'sunset',
      AtHue.saffron,
      l10n.premiumFeatToday,
      l10n.premiumFeatTodayDetail,
    ),
    f(
      'cards',
      AtHue.cini,
      l10n.premiumFeatExplore,
      l10n.premiumFeatExploreDetail,
    ),
    f('mug', AtHue.kraft, l10n.premiumFeatIdeas, l10n.premiumFeatIdeasDetail),
    f('star', AtHue.lav, l10n.premiumFeatNew, l10n.premiumFeatNewDetail),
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
    final at = context.at;
    final ends = endsAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    return AtFelt(
      padding: const EdgeInsets.all(16),
      radius: 18,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AtTile(hue: AtHue.saffron, icon: AtIcons.gift, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.previewTitle,
                  style: AtType.rowTitle.copyWith(color: at.ivory),
                ),
                if (ends != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    l10n.previewPaywallNote(
                      DateFormat.MMMMEEEEd(locale)
                          .add_Hm()
                          .format(ends.toLocal()),
                    ),
                    style: AtType.small.copyWith(color: at.ivory2),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The paywall's opening: a taped paper with Atcha+ and its headline, the
/// pair looking over its top edge. [title] carries its accent word as
/// `<i>…</i>`.
class PaywallHero extends StatelessWidget {
  const PaywallHero({
    super.key,
    required this.eyebrow,
    required this.title,
    this.lead,
    this.overlay,
  });

  final String eyebrow;
  final String title;
  final String? lead;

  /// Laid over the paper's top-right corner (a celebration).
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    // The pair needs air above the paper; at large text they step aside so
    // nothing sits on the words.
    final largeText = MediaQuery.textScalerOf(context).scale(10) > 14;
    return Padding(
      padding: EdgeInsets.only(top: largeText ? 14 : 66),
      child: AtPaper(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        tapes: const [AtTapeSpec.centre(AtHue.saffron, tilt: -3)],
        under: [if (!largeText) const AtPeek(top: -66, left: 36)],
        over: [?overlay],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(eyebrow, onPaper: true),
            const SizedBox(height: 8),
            Semantics(
              header: true,
              child: Text.rich(
                atRich(title, AtType.h2.copyWith(color: at.ink)),
              ),
            ),
            if (lead != null) ...[
              const SizedBox(height: 10),
              Text(lead!, style: AtType.small.copyWith(color: at.ink2)),
            ],
          ],
        ),
      ),
    );
  }
}

/// "One purchase opens it for both of you", with the two of you.
class ForBothNote extends StatelessWidget {
  const ForBothNote({
    super.key,
    required this.title,
    required this.detail,
    this.yourImage,
    this.partnerImage,
  });

  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      radius: 18,
      child: Row(
        children: [
          AtAvPair(
            size: 38,
            first:
                yourImage ??
                const AssetImage('assets/atcha/cast/avatar_hilo.webp'),
            second:
                partnerImage ??
                const AssetImage('assets/atcha/cast/avatar_selo.webp'),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AtType.rowTitle.copyWith(color: at.ivory)),
                const SizedBox(height: 2),
                Text(detail, style: AtType.cap.copyWith(color: at.ivory2)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The active state's list: what is open to the two of you now. A tick in
/// each row's hue; rows with a route open their screen.
class PremiumFeatureList extends StatelessWidget {
  const PremiumFeatureList({super.key, required this.features, this.onOpen});

  final List<PremiumFeature> features;
  final void Function(PremiumFeature feature)? onOpen;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, f) in features.indexed)
        AtRow(
          title: f.title,
          sub: f.detail,
          hue: f.hue,
          object: f.object,
          done: true,
          divider: i < features.length - 1,
          onPressed: onOpen == null || f.route == null
              ? null
              : () => onOpen!(f),
        ).atchaEntrance(index: i),
    ],
  );
}

/// What Atcha+ opens, as rows: the paper-cut object, the name and one honest
/// line each (only what the server actually gates).
class PremiumPlusList extends StatelessWidget {
  const PremiumPlusList({super.key, required this.features});

  final List<PremiumFeature> features;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('premium_plus_list'),
    children: [
      for (final (i, f) in features.indexed)
        MergeSemantics(
          child: AtRow(
            title: f.title,
            sub: f.detail,
            hue: f.hue,
            object: f.object,
            trailing: const SizedBox.shrink(),
            divider: i < features.length - 1,
          ),
        ).atchaEntrance(index: i),
    ],
  );
}

/// What stays free for ever, with a small sprout beside the title: said
/// plainly, nothing in it is a teaser.
class PremiumFreeCard extends StatelessWidget {
  const PremiumFreeCard({super.key, required this.title, required this.items});

  final String title;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AtFelt(
      key: const ValueKey('premium_always_free'),
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
      radius: 20,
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
                    style: AtType.lead.copyWith(
                      fontSize: 19,
                      height: 24 / 19,
                      color: at.ivory,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const AtObject('sprout', AtHue.sage, size: 40),
            ],
          ),
          const SizedBox(height: 8),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: AtIcon(
                      AtIcons.check,
                      size: 18,
                      color: at.hue(AtHue.sage).deep,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: AtType.small.copyWith(color: at.ivory2),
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

/// One subscription plan: a plate you choose. The chosen one is paper with
/// stitching; the other rests on the felt. The price is the store's own
/// localized string.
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
    final at = context.at;
    final stacked = MediaQuery.textScalerOf(context).scale(15) > 22.5;
    final ink = selected ? at.ink : at.ivory;
    final inkSoft = selected ? at.ink2 : at.ivory2;
    final priceLabel = Text(
      price,
      style: AtType.rowTitle.copyWith(
        fontSize: 16,
        color: ink,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
    final content = Row(
      children: [
        _PlanRadio(selected: selected),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: AtType.lead.copyWith(
                  fontSize: 19,
                  height: 24 / 19,
                  color: ink,
                ),
              ),
              Text(detail, style: AtType.cap.copyWith(color: inkSoft)),
              if (stacked) ...[const SizedBox(height: 8), priceLabel],
            ],
          ),
        ),
        if (!stacked) ...[const SizedBox(width: 12), priceLabel],
      ],
    );
    return AtchaPressable(
      onPressed: onPressed,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      selectionHaptic: true,
      semanticLabel: '$title, $price. $detail',
      excludeChildSemantics: true,
      borderRadius: BorderRadius.circular(22),
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Opacity(
        opacity: state.enabled || selected ? 1 : .55,
        child: selected
            ? AtPaper(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: content,
              )
            : AtFelt(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                radius: 22,
                child: content,
              ),
      ),
    );
  }
}

class _PlanRadio extends StatelessWidget {
  const _PlanRadio({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return AnimatedContainer(
      duration: context.motion.fast,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? at.ink : Colors.transparent,
        border: Border.all(
          color: selected ? at.ink : at.ivory.withValues(alpha: .4),
          width: 1.5,
        ),
      ),
      child: selected
          ? const Center(
              child: AtIcon(AtIcons.check, size: 16, color: Color(0xFFFFEFE4)),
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
    this.hue = AtHue.saffron,
    this.title,
    this.action,
  });

  /// A paper-cut object ([AtObjects.names]).
  final String object;
  final AtHue hue;
  final String? title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return Semantics(
      liveRegion: true,
      child: AtFelt(
        padding: const EdgeInsets.fromLTRB(14, 12, 16, 14),
        radius: 18,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AtObject(object, hue, size: 38),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (title != null) ...[
                          Text(
                            title!,
                            style: AtType.rowTitle.copyWith(color: at.ivory),
                          ),
                          const SizedBox(height: 2),
                        ],
                        Text(
                          message,
                          style: AtType.cap.copyWith(color: at.ivory2),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (action != null) ...[const SizedBox(height: 12), action!],
          ],
        ),
      ),
    ).atchaEntrance();
  }
}
