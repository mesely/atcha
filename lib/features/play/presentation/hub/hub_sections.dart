import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../dates/domain/date_idea.dart';
import '../../domain/play_catalog.dart';
import '../play_format.dart';
import 'play_visuals.dart';

/// Something waiting on the Play tab: a round or a guide.
@immutable
class TurnEntry {
  const TurnEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.object,
    required this.ink,
    required this.status,
    required this.progress,
    required this.route,
    required this.yourTurn,
  });

  final String id;
  final String kind;
  final String title;
  final AtchaObject object;
  final Color ink;
  final String status;

  /// Your share done, 0..1.
  final double progress;
  final String route;

  /// Yours to play (vs. results to open).
  final bool yourTurn;
}

/// One waiting round or guide: glass, its object, what it is and whose
/// move it is. The rose dot marks "your move".
class TurnCard extends StatelessWidget {
  const TurnCard({super.key, required this.entry, required this.onPressed});

  final TurnEntry entry;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: '${entry.kind}, ${entry.title}. ${entry.status}',
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => GlassSurface(
        tint: entry.ink.withValues(alpha: state.highlighted ? 0.16 : 0.08),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.sm,
          AtchaSpace.sm,
          AtchaSpace.lg,
          AtchaSpace.sm,
        ),
        child: Row(
          children: [
            ArtObject(entry.object, size: 72, glowColor: entry.ink),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    entry.kind.toUpperCase(),
                    style: type.overline.copyWith(color: entry.ink),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Row(
                    children: [
                      Container(
                        width: AtchaSpace.sm,
                        height: AtchaSpace.sm,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: entry.yourTurn ? colors.rose : colors.sage,
                        ),
                      ),
                      const SizedBox(width: AtchaSpace.sm),
                      Flexible(
                        child: Text(
                          entry.status,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: type.footnote.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  AtchaProgressBar(
                    value: entry.progress,
                    color: entry.ink,
                    height: 3,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The featured game: the family's world as a stage, its object large and
/// bleeding off the corner, a big title and one way in.
class FeaturedGameHero extends StatelessWidget {
  const FeaturedGameHero({
    super.key,
    required this.game,
    required this.onPressed,
    this.onQuickStart,
  });

  final GameFamily game;

  /// Opens the family (how it works, an optional topic).
  final VoidCallback onPressed;

  /// Starts a mixed round at once: the hero's main action when given.
  final Future<void> Function()? onQuickStart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final world = familyWorld(context, game.id);
    final title = localized(context, game.title);
    final wide = context.breakpoint.isWide;
    // The family's bespoke hero (the flagship "Beni Ne Kadar Tanıyorsun?"
    // first), in place of the 3D object, when it is built.
    final art = AtchaArtwork.forGameType(game.id);
    final bespoke = art != null && art.isBuilt(colors.variant);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: title,
      borderRadius: AtchaRadius.xlAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.xlAll,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [
              Color.lerp(world.deep, world.ink, 0.22)!,
              world.deep,
              Color.lerp(world.deep, colors.tones.worldBottom, 0.5)!,
            ],
            stops: const [0, 0.5, 1],
          ),
          border: Border.all(color: world.ink.withValues(alpha: 0.18)),
          boxShadow: colors.glowShadow(world.ink, strength: 0.6),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -60,
              top: -70,
              child: Container(
                width: 320,
                height: 320,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      world.ink.withValues(alpha: 0.32),
                      world.ink.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            if (bespoke && wide)
              Positioned(
                right: AtchaSpace.x2l,
                top: AtchaSpace.lg,
                child: AtchaArt(art, width: 400, maxHeight: 200),
              )
            else if (bespoke)
              Positioned(
                left: 0,
                right: 0,
                top: AtchaSpace.x2l,
                child: AtchaArt(art, maxHeight: 180, fadeBottom: 0.22),
              )
            else
              Positioned(
                right: wide ? AtchaSpace.x2l : -AtchaSpace.x2l,
                top: wide ? AtchaSpace.lg : -AtchaSpace.lg,
                child: ArtObject(
                  AtchaObject.forGameType(game.id),
                  size: wide ? 240 : 210,
                  tilt: -10,
                  glowColor: world.ink,
                  objectScale: 0.72,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AtchaSpace.xl,
                AtchaSpace.xl,
                AtchaSpace.xl,
                AtchaSpace.xl,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow.parts([
                    l10n.playFeaturedEyebrow,
                    l10n.playRoundSize(game.roundSize),
                  ], color: world.ink),
                  SizedBox(
                    height: wide
                        ? AtchaSpace.x4l
                        : bespoke
                        ? 172
                        : 128,
                  ),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: LayoutBuilder(
                      builder: (context, constraints) => Text(
                        title,
                        style: type.display.copyWith(color: colors.textPrimary),
                        textScaler: AtchaType.wordSafeDisplayScaler(
                          context,
                          text: title,
                          style: type.display,
                          maxWidth: constraints.maxWidth,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      localized(context, game.subtitle),
                      style: type.callout.copyWith(color: colors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xl),
                  Row(
                    children: [
                      if (onQuickStart case final quick?)
                        _QuickStartButton(
                          label: l10n.playQuickStart,
                          onPressed: quick,
                        )
                      else
                        AtchaButton.primary(
                          label: l10n.playStart,
                          trailingIcon: AtchaIcons.forward,
                          expand: false,
                          onPressed: onPressed,
                        ),
                      const SizedBox(width: AtchaSpace.lg),
                      Flexible(
                        child: Text(
                          l10n.gameMeta(
                            familyQuestionCount(game),
                            game.openPacks.length,
                          ),
                          style: type.footnote.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The hero's one-tap start: busy while the round is created, so a double
/// tap never starts two.
class _QuickStartButton extends StatefulWidget {
  const _QuickStartButton({required this.label, required this.onPressed});

  final String label;
  final Future<void> Function() onPressed;

  @override
  State<_QuickStartButton> createState() => _QuickStartButtonState();
}

class _QuickStartButtonState extends State<_QuickStartButton> {
  bool _busy = false;

  Future<void> _run() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.onPressed();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AtchaButton.primary(
    label: widget.label,
    trailingIcon: AtchaIcons.forward,
    expand: false,
    loading: _busy,
    onPressed: _run,
  );
}

/// "Kendi sorunu sor": glass, a speech balloon, and a quiet premium badge
/// for free couples (the server decides on submit).
class AskEntry extends StatelessWidget {
  const AskEntry({super.key, required this.locked, required this.onPressed});

  final bool locked;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: [
        l10n.playHubAskTitle,
        l10n.playHubAskBody,
        if (locked) l10n.playLockedPremium,
      ].join('. '),
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => GlassSurface(
        tint: (locked ? colors.champagne : colors.rose).withValues(
          alpha: state.highlighted ? 0.12 : 0.05,
        ),
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.sm,
          AtchaSpace.sm,
          AtchaSpace.lg,
          AtchaSpace.sm,
        ),
        child: Row(
          children: [
            ArtObject(
              AtchaObject.speechBalloon,
              size: 76,
              glowColor: locked ? colors.champagne : colors.rose,
            ),
            const SizedBox(width: AtchaSpace.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.playHubAskTitle,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    l10n.playHubAskBody,
                    style: type.footnote.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.md),
            if (locked)
              LockBadge(label: l10n.playLockedPremium)
            else
              Icon(
                AtchaIcons.chevron,
                size: AtchaIcons.scaled(context, 18),
                color: colors.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}

/// A small image-led idea for the Play tab's teaser shelf.
class IdeaTeaserCard extends StatelessWidget {
  const IdeaTeaserCard({
    super.key,
    required this.idea,
    required this.onPressed,
    this.panelHeight = 116,
  });

  final DateIdea idea;
  final VoidCallback onPressed;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final title = localized(context, idea.title);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: title,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: panelHeight,
            child: ArtPanel(
              object: AtchaObject.forArtKey(idea.art),
              world: panelWorld(context, idea.art ?? idea.id),
              objectSize: panelHeight * 0.95,
              alignment: const Alignment(0, 0.15),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: context.type.subhead.copyWith(
              color: context.colors.textPrimary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// The last tile of the ideas teaser: how many more wait.
class MoreIdeasCard extends StatelessWidget {
  const MoreIdeasCard({
    super.key,
    required this.label,
    required this.onPressed,
    this.panelHeight = 116,
  });

  final String label;
  final VoidCallback onPressed;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: label,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: panelHeight,
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.lgAll,
              border: Border.all(color: colors.borderSubtle),
              color: state.highlighted ? colors.pressOverlay : null,
            ),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    AtchaIcons.forward,
                    color: colors.textSecondary,
                    size: AtchaIcons.sizeLarge,
                  ),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    label,
                    style: context.type.subhead.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A shelf on phones, a grid on wide screens (at most [maxGridItems]).
class ShelfOrGrid extends StatelessWidget {
  const ShelfOrGrid({
    super.key,
    required this.children,
    required this.itemWidth,
    this.height,
    required this.side,
    this.minTileWidth,
    this.maxGridItems = 12,
    this.spacing = AtchaSpace.md,
    this.runSpacing = AtchaSpace.xl,
  });

  final List<Widget> children;
  final double itemWidth;

  /// Shelf height on phones; null sizes the shelf to its tallest card.
  final double? height;
  final double side;
  final double? minTileWidth;
  final int maxGridItems;
  final double spacing;
  final double runSpacing;

  @override
  Widget build(BuildContext context) {
    if (context.breakpoint.isWide) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: AtchaGrid(
          minTileWidth: minTileWidth ?? itemWidth,
          spacing: spacing,
          runSpacing: runSpacing,
          children: children.take(maxGridItems).toList(),
        ),
      );
    }
    return AtchaShelf.children(
      itemWidth: itemWidth,
      height: height,
      spacing: spacing,
      padding: EdgeInsets.symmetric(horizontal: side),
      children: children,
    );
  }
}
