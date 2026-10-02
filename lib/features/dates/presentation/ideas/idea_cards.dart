import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/hub/play_visuals.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import 'date_ideas_controller.dart';

/// The bookmark on an idea: a glass disc whose glyph fills and pops when
/// the idea is kept. 48 dp target.
class IdeaSaveButton extends StatelessWidget {
  const IdeaSaveButton({
    super.key,
    required this.saved,
    required this.title,
    required this.onPressed,
  });

  final bool saved;
  final String title;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: saved
          ? l10n.ideasUnsaveSemantics(title)
          : l10n.ideasSaveSemantics(title),
      toggled: saved,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.pillAll,
      haptic: AtchaHaptic.selection,
      builder: (context, state) => SizedBox.square(
        dimension: AtchaSpace.minTarget,
        child: Center(
          child: AnimatedContainer(
            duration: context.motion.fast,
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: saved
                  ? colors.paperHighlight
                  : colors.wine950.withValues(alpha: 0.55),
              border: Border.all(
                color: saved ? colors.paperHighlight : colors.glassBorder,
              ),
            ),
            child: AnimatedSwitcher(
              duration: context.motion.base,
              transitionBuilder: (child, animation) => ScaleTransition(
                scale: CurvedAnimation(
                  parent: animation,
                  curve: context.reduceMotion
                      ? Curves.linear
                      : Curves.elasticOut,
                ),
                child: child,
              ),
              child: Icon(
                saved ? AtchaIcons.saved : AtchaIcons.save,
                key: ValueKey(saved),
                size: 18,
                color: saved ? colors.wine900 : colors.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// An idea as an image-led tile: its object on a tinted panel, the title
/// and compact metadata underneath, the bookmark on the panel.
class IdeaTile extends StatelessWidget {
  const IdeaTile({
    super.key,
    required this.idea,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
    this.panelHeight = 148,
  });

  final DateIdea idea;
  final bool saved;
  final VoidCallback onToggle;
  final VoidCallback onOpen;
  final double panelHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, idea.title);
    final meta = ideaMeta(l10n, idea, place: false);
    return Stack(
      children: [
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: [title, for (final m in meta) m.$2].join(', '),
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
                  objectSize: panelHeight * 0.92,
                  alignment: const Alignment(0, 0.15),
                ),
              ),
              const SizedBox(height: AtchaSpace.sm + 2),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.headline.copyWith(color: colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.xxs),
              MetaRow(items: meta),
            ],
          ),
        ),
        Positioned(
          top: AtchaSpace.xxs,
          right: AtchaSpace.xxs,
          child: IdeaSaveButton(
            saved: saved,
            title: title,
            onPressed: onToggle,
          ),
        ),
      ],
    );
  }
}

/// The featured idea: a wide panel with the object large on the right and
/// the idea set in type on the left.
class IdeaFeatureCard extends StatelessWidget {
  const IdeaFeatureCard({
    super.key,
    required this.idea,
    required this.saved,
    required this.onToggle,
    required this.onOpen,
  });

  final DateIdea idea;
  final bool saved;
  final VoidCallback onToggle;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = localized(context, idea.title);
    final world = panelWorld(context, idea.art ?? idea.id);
    return Stack(
      children: [
        AtchaPressable(
          onPressed: onOpen,
          semanticLabel: '${l10n.ideasFeaturedEyebrow}. $title',
          excludeChildSemantics: true,
          borderRadius: AtchaRadius.xlAll,
          pressScale: context.motion.pressScaleSubtle,
          builder: (context, state) => ClipRRect(
            borderRadius: AtchaRadius.xlAll,
            child: Stack(
              children: [
                Positioned.fill(
                  child: ArtPanel(
                    object: AtchaObject.forArtKey(idea.art),
                    world: world,
                    objectSize: 200,
                    alignment: const Alignment(1.15, -1.2),
                    borderRadius: AtchaRadius.xlAll,
                    tilt: -10,
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          colors.wine950.withValues(alpha: 0),
                          colors.wine950.withValues(alpha: 0.55),
                        ],
                        stops: const [0.35, 1],
                      ),
                    ),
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
                      Eyebrow(l10n.ideasFeaturedEyebrow, color: world.ink),
                      const SizedBox(height: AtchaSpace.x5l + AtchaSpace.x2l),
                      Text(
                        title,
                        style: type.title1.copyWith(color: colors.textPrimary),
                        textScaler: AtchaType.displayScaler(context),
                      ),
                      const SizedBox(height: AtchaSpace.sm),
                      Text(
                        localized(context, idea.body),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: type.callout.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AtchaSpace.md),
                      MetaRow(
                        items: ideaMeta(l10n, idea),
                        color: colors.textSecondary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: AtchaSpace.md,
          right: AtchaSpace.md,
          child: IdeaSaveButton(
            saved: saved,
            title: title,
            onPressed: onToggle,
          ),
        ),
      ],
    );
  }
}

/// Premium ideas a free couple can't read: shown as one quiet champagne
/// invitation, never as a wall of locked cards.
class LockedIdeasCard extends StatelessWidget {
  const LockedIdeasCard({
    super.key,
    required this.count,
    required this.onPressed,
  });

  final int count;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final title = l10n.ideasLockedTitle(count);
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: title,
      excludeChildSemantics: true,
      borderRadius: AtchaRadius.lgAll,
      pressScale: context.motion.pressScaleSubtle,
      builder: (context, state) => AnimatedContainer(
        duration: context.motion.fast,
        padding: const EdgeInsets.fromLTRB(
          AtchaSpace.md,
          AtchaSpace.md,
          AtchaSpace.lg,
          AtchaSpace.md,
        ),
        decoration: BoxDecoration(
          borderRadius: AtchaRadius.lgAll,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colors.champagne.withValues(
                alpha: state.highlighted ? 0.2 : 0.13,
              ),
              colors.wine850.withValues(alpha: 0.6),
            ],
          ),
          border: Border.all(color: colors.champagne.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            ArtObject(
              AtchaObject.forArtKey('gift'),
              size: 64,
              glowColor: colors.champagne,
            ),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: type.headline.copyWith(color: colors.textPrimary),
                  ),
                  const SizedBox(height: AtchaSpace.xxs),
                  Text(
                    l10n.ideasLockedBody,
                    style: type.footnote.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AtchaSpace.sm),
            Icon(
              AtchaIcons.crownFill,
              size: AtchaIcons.scaled(context, 18),
              color: colors.champagne,
            ),
          ],
        ),
      ),
    );
  }
}
