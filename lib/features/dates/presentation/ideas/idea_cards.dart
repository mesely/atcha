import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/realtime/couple_pulse.dart';
import '../../../../core/supabase/supabase_providers.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/hub/play_visuals.dart';
import '../../../play/presentation/play_format.dart';
import '../../../session/presentation/session_controller.dart';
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
              color: saved ? colors.selectedFill : colors.photoScrim(0.55),
              border: Border.all(
                color: saved ? colors.selectedFill : colors.glassBorder,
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
                color: saved ? colors.onSelected : colors.onPhoto,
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
                child: ClipRRect(
                  borderRadius: AtchaRadius.lgAll,
                  child: DateIdeaArt(idea, maxHeight: panelHeight),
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

/// The featured idea as one glass card: eyebrow and title beside the art,
/// then the idea and its meta, all on the card's own inset.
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
          builder: (context, state) => GlassSurface(
            borderRadius: AtchaRadius.xlAll,
            padding: const EdgeInsets.all(AtchaSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Eyebrow(l10n.ideasFeaturedEyebrow, color: world.ink),
                          const SizedBox(height: AtchaSpace.sm),
                          Text(
                            title,
                            style: type.title2.copyWith(
                              color: colors.textPrimary,
                            ),
                            textScaler: AtchaType.displayScaler(context),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.md),
                    ClipRRect(
                      borderRadius: AtchaRadius.lgAll,
                      child: DateIdeaArt(idea, width: 112, maxHeight: 96),
                    ),
                  ],
                ),
                const SizedBox(height: AtchaSpace.md),
                Text(
                  localized(context, idea.body),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: type.callout.copyWith(color: colors.textSecondary),
                ),
                const SizedBox(height: AtchaSpace.md),
                MetaRow(
                  items: ideaMeta(l10n, idea),
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: AtchaSpace.xs,
          right: AtchaSpace.xs,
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
              colors.surfacePrimary.withValues(alpha: 0.6),
            ],
          ),
          border: Border.all(color: colors.champagne.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            ObjectGlyph(
              AtchaObject.forArtKey('gift'),
              size: 48,
              color: colors.champagne,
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
              AtchaIcons.sparkleFill,
              size: AtchaIcons.scaled(context, 18),
              color: colors.champagne,
            ),
          ],
        ),
      ),
    );
  }
}

/// Premium ideas a free couple can't open yet: their covers, blurred, with
/// the title readable, so it is clear what Atcha+ adds. Never the body.
final lockedIdeasProvider = FutureProvider<List<DateIdea>>((ref) async {
  ref.watch(sessionProvider.select((s) => s.value?.couple?.id));
  ref.watch(pulseProvider(PulseTopic.access));
  final rows = await ref
      .read(supabaseClientProvider)
      .rpc<Object?>('locked_date_ideas')
      .timeout(const Duration(seconds: 20));
  return [
    for (final r in (rows as List?) ?? const [])
      if (r is Map)
        DateIdea.fromJson({
          ...r.cast<String, Object?>(),
          'body': const {'tr': ''},
        }),
  ];
}, retry: (_, _) => null);

class LockedIdeasShelf extends ConsumerWidget {
  const LockedIdeasShelf({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ideas = ref.watch(lockedIdeasProvider).value ?? const [];
    if (ideas.isEmpty) return const SizedBox.shrink();
    final colors = context.colors;
    final type = context.type;
    return SizedBox(
      height: 150 + 40 * textGrowth(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(top: AtchaSpace.md),
        itemCount: ideas.length,
        separatorBuilder: (_, _) => const SizedBox(width: AtchaSpace.md),
        itemBuilder: (context, i) {
          final idea = ideas[i];
          final title = localized(context, idea.title);
          return AtchaPressable(
            key: ValueKey('locked-idea-${idea.id}'),
            semanticLabel: '$title · ${context.l10n.playLockedPremium}',
            excludeChildSemantics: true,
            borderRadius: AtchaRadius.lgAll,
            onPressed: onPressed,
            builder: (context, state) => SizedBox(
              width: 132,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: AtchaRadius.lgAll,
                    child: Stack(
                      children: [
                        ImageFiltered(
                          imageFilter: ui.ImageFilter.blur(
                            sigmaX: 5,
                            sigmaY: 5,
                          ),
                          child: DateIdeaArt(idea, width: 132, maxHeight: 92),
                        ),
                        Positioned.fill(
                          child: ColoredBox(
                            color: colors.backgroundPrimary.withValues(
                              alpha: 0.18,
                            ),
                          ),
                        ),
                        Positioned(
                          top: AtchaSpace.xs,
                          right: AtchaSpace.xs,
                          child: Icon(
                            AtchaIcons.lockFill,
                            size: 16,
                            color: colors.champagne,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.footnote.copyWith(color: colors.textSecondary),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
