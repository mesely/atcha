import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/hub/play_visuals.dart';
import '../../../play/presentation/play_format.dart';
import '../../../session/presentation/session_controller.dart';
import '../../../us/presentation/widgets/biz_sections.dart'
    show scaledShelfHeight;
import '../../data/today_menu_repository.dart';
import '../../domain/today_menu.dart';

const double _pickWidth = 232;
const double _pickHeight = 268;
const double _pickArtHeight = 92;

/// "Bugün sizin için" and "Bugünün rehberi": the day's menu under the daily
/// question. The server chose it (the same for both of you, until
/// tomorrow); this only lays it out. Nothing shows until it has loaded, and
/// a failed read leaves Today as it was.
class TodayMenuSection extends ConsumerWidget {
  const TodayMenuSection({super.key, this.top = 0});

  /// Space above the section, only when there is one: without a menu Today
  /// reads exactly as it did.
  final double top;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final menu = ref.watch(todayMenuProvider).value;
    if (menu == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final partner = ref.watch(
      sessionProvider.select((s) => s.value?.partner?.firstName),
    );
    final partnerName = partner == null || partner.isEmpty
        ? l10n.partnerFallbackName
        : partner;

    Future<void> open(String path) async {
      await context.push(path);
      if (context.mounted) ref.invalidate(todayMenuProvider);
    }

    // Unfinished first, in a fixed order: what waits on you, then what
    // you started, then what is already open.
    final picks = [...menu.picks]
      ..sort((a, b) => a.state.index.compareTo(b.state.index));
    final guide = menu.guide;

    if (picks.isEmpty && guide == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: top),
        if (picks.isNotEmpty) ...[
          _SectionHeader(
            title: l10n.todayMenuTitle,
            detail: menu.partnerRequired
                ? l10n.todayMenuSoloSubtitle
                : l10n.todayMenuSubtitle,
          ),
          const SizedBox(height: AtchaSpace.md),
          _BleedShelf(
            height: scaledShelfHeight(context, _pickHeight),
            children: [
              for (final (i, p) in picks.indexed)
                DailyPickCard(
                  pick: p,
                  partnerName: partnerName,
                  onPressed: () => open(
                    p.activityId == null
                        ? Routes.connect
                        : Routes.session(p.activityId!),
                  ),
                ).atchaEntrance(index: i.clamp(0, 3)),
            ],
          ),
        ],
        if (guide != null) ...[
          if (picks.isNotEmpty) const SizedBox(height: AtchaSpace.x2l),
          _SectionHeader(title: l10n.todayGuideTitle),
          const SizedBox(height: AtchaSpace.md),
          DailyGuideCard(
            guide: guide,
            onPressed: () => open(Routes.guide(guide.id)),
          ),
        ],
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.detail});

  final String title;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: type.title3.copyWith(color: colors.textPrimary),
          ),
        ),
        if (detail != null) ...[
          const SizedBox(height: AtchaSpace.xs),
          Text(
            detail!,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
      ],
    );
  }
}

/// A shelf that runs edge to edge although Today's column is inset: the
/// first card lines up with the column, the rest slide in from the screen
/// edge.
class _BleedShelf extends StatelessWidget {
  const _BleedShelf({required this.height, required this.children});

  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context).width;
    return LayoutBuilder(
      builder: (context, constraints) {
        final column = constraints.maxWidth;
        final side = ((screen - column) / 2).clamp(0.0, double.infinity);
        return SizedBox(
          height: height,
          child: OverflowBox(
            minWidth: column + side * 2,
            maxWidth: column + side * 2,
            child: AtchaShelf.children(
              itemWidth: _pickWidth,
              height: height,
              padding: EdgeInsets.symmetric(horizontal: side),
              children: children,
            ),
          ),
        );
      },
    );
  }
}

/// One family's question for today: the family's art on its own world,
/// the theme it came from, the question itself and where the two of you
/// are with it.
class DailyPickCard extends StatelessWidget {
  const DailyPickCard({
    super.key,
    required this.pick,
    required this.partnerName,
    required this.onPressed,
  });

  final DailyPick pick;
  final String partnerName;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = familyWorld(context, pick.gameTypeId);
    final family = localized(context, pick.title);
    final theme = pick.packTitle == null
        ? null
        : localized(context, pick.packTitle!);
    final item = pick.item;
    final preview = item == null
        ? localized(context, pick.subtitle)
        : localized(context, item.prompt);
    final state = pick.state;
    final status = switch (state) {
      DailyPickState.yourTurn => l10n.todayPickYourTurn,
      DailyPickState.partnerWaiting => l10n.todayPickPartnerAnswered(
        partnerName,
      ),
      DailyPickState.waitingForPartner => l10n.todayPickWaiting(partnerName),
      DailyPickState.revealed => l10n.todayPickRevealed,
      DailyPickState.needsPartner => l10n.todayPickNeedsPartner,
    };
    final statusIcon = switch (state) {
      DailyPickState.revealed => AtchaIcons.check,
      DailyPickState.needsPartner => AtchaIcons.lockFill,
      _ => AtchaIcons.forward,
    };
    final emphasised =
        state == DailyPickState.yourTurn ||
        state == DailyPickState.partnerWaiting;
    final fallback = ArtObject(
      AtchaObject.forGameType(pick.gameTypeId),
      size: _pickArtHeight,
      glowColor: world.ink,
      objectScale: 0.72,
    );

    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [family, ?theme, preview, status].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, pressed) => AnimatedContainer(
        duration: context.motion.fast,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: world.tileGradient,
          border: Border.all(
            color: world.ink.withValues(
              alpha: pressed.highlighted ? 0.42 : (emphasised ? 0.26 : 0.14),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _pickArtHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0.6, -0.4),
                        radius: 1.1,
                        colors: [world.glow, world.glow.withValues(alpha: 0)],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AtchaSpace.md,
                      AtchaSpace.sm,
                      AtchaSpace.md,
                      0,
                    ),
                    child: switch (AtchaArtwork.forGameType(pick.gameTypeId)) {
                      final art? => AtchaArt(
                        art,
                        maxHeight: _pickArtHeight - AtchaSpace.sm,
                        alignment: Alignment.centerLeft,
                        fallback: fallback,
                      ),
                      null => Align(
                        alignment: Alignment.centerLeft,
                        child: fallback,
                      ),
                    },
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AtchaSpace.lg,
                  AtchaSpace.sm,
                  AtchaSpace.lg,
                  AtchaSpace.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      theme == null ? family : '$family · $theme',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.caption.copyWith(color: world.ink),
                    ),
                    const SizedBox(height: AtchaSpace.xs),
                    Expanded(
                      child: Text(
                        preview,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: type.headline.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: AtchaSpace.sm),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            status,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: (emphasised ? type.subhead : type.footnote)
                                .copyWith(
                                  color: emphasised
                                      ? world.ink
                                      : colors.textSecondary,
                                ),
                          ),
                        ),
                        const SizedBox(width: AtchaSpace.xs),
                        Icon(
                          statusIcon,
                          size: AtchaIcons.scaled(
                            context,
                            AtchaIcons.sizeSmall,
                          ),
                          color: emphasised ? world.ink : colors.textSecondary,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Today's guide, offered and never assigned: the guide's world as an
/// image beside its title, how long it takes, and no progress or count.
class DailyGuideCard extends StatelessWidget {
  const DailyGuideCard({
    super.key,
    required this.guide,
    required this.onPressed,
  });

  final DailyGuide guide;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final world = guidesWorld(context);
    final title = localized(context, guide.title);
    final subtitle = localized(context, guide.subtitle);
    final meta = guide.activeSessionId != null
        ? l10n.todayModuleGuideContinue
        : l10n.todayGuideOptional(guide.minutes);
    final category = guideCategoryLabel(l10n, guide.category);
    const artSide = AtchaSpace.x5l + AtchaSpace.lg;
    final stacked = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final art = SizedBox.square(
      dimension: artSide,
      child: ClipRRect(
        borderRadius: AtchaRadius.mdAll,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colors.paperHighlight, colors.paperShade],
            ),
          ),
          child: Center(
            child: ArtObject(
              guideObject(guide.art, guide.category),
              glowColor: colors.champagne,
              shadowColor: colors.onPaperSecondary,
              tilt: -8,
              objectScale: 0.7,
            ),
          ),
        ),
      ),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(category, style: type.caption.copyWith(color: world.ink)),
        const SizedBox(height: AtchaSpace.xs),
        Text(title, style: type.headline.copyWith(color: colors.textPrimary)),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: AtchaSpace.xs),
          Text(
            subtitle,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
        const SizedBox(height: AtchaSpace.sm),
        Text(meta, style: type.caption.copyWith(color: colors.textSecondary)),
      ],
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [category, title, subtitle, meta].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, pressed) => Container(
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: world.tileGradient,
          border: Border.all(color: world.ink.withValues(alpha: 0.16)),
        ),
        padding: const EdgeInsets.all(AtchaSpace.md),
        // Large text: the image above the words, so a title never breaks
        // inside a word beside it.
        child: stacked
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  art,
                  const SizedBox(height: AtchaSpace.md),
                  words,
                ],
              )
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  art,
                  const SizedBox(width: AtchaSpace.lg),
                  Expanded(child: words),
                ],
              ),
      ),
    );
  }
}
