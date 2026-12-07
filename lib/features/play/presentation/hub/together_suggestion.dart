import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/time/clock.dart';
import '../../../../design/design.dart';
import '../../../dates/domain/date_idea.dart';
import '../../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../../guides/domain/guide.dart';
import '../../../guides/presentation/guide_providers.dart';
import '../play_format.dart';
import '../together_places_screen.dart';
import 'atolye_looks.dart';
import 'paper_bits.dart';
import 'play_visuals.dart' show guideCategoryLabel;

/// Keşfet's "Birlikte" band, one block: the suggested thing in full and one
/// tap from its page (the journey you are in the middle of, else a journey or
/// a date idea that rotates with the day), and under it, on the same paper,
/// the way to every journey and date idea. Two targets, each a whole part of
/// the paper.
class TogetherSuggestion extends ConsumerWidget {
  const TogetherSuggestion({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final guides = ref.watch(guideCatalogProvider).value?.guides ?? const [];
    final ideas = ref.watch(dateIdeasProvider).value?.ideas ?? const [];
    final day = ref
        .watch(clockProvider)()
        .difference(DateTime(2026))
        .inDays
        .abs();

    GuideSummary? resume;
    for (final g in guides) {
      if (g.activeSessionId != null) {
        resume = g;
        break;
      }
    }
    final fresh = [
      for (final g in guides)
        if (!g.locked && g.completedCount == 0 && g.activeSessionId == null) g,
    ];

    GuideSummary? journey;
    DateIdea? idea;
    if (resume != null) {
      journey = resume;
    } else if ((day.isOdd || fresh.isEmpty) && ideas.isNotEmpty) {
      idea = ideas[day % ideas.length];
    } else if (fresh.isNotEmpty) {
      journey = fresh[day % fresh.length];
    }

    // Every journey and every date idea, the last part of the block.
    final places = AtchaPressable(
      key: const ValueKey('explore-places'),
      onPressed: () => context.push(Routes.togetherPlaces),
      semanticLabel: l10n.explorePlacesButton,
      excludeChildSemantics: true,
      scaleOnPress: false,
      borderRadius: BorderRadius.circular(14),
      builder: (context, _) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.explorePlacesButton,
                  style: AtType.rowTitle.copyWith(color: at.ink),
                ),
              ),
              const SizedBox(width: 8),
              AtIcon(AtIcons.chevR, size: 20, color: at.ink2),
            ],
          ),
        ),
      ),
    );

    if (journey == null && idea == null) {
      return AtPaper(
        padding: const EdgeInsets.all(8),
        stitched: false,
        child: places,
      );
    }

    final String eyebrow;
    final String title;
    final String meta;
    final String action;
    final String object;
    final AtHue hue;
    final VoidCallback open;
    if (journey != null) {
      final g = journey;
      final look = journeyLook(g.category);
      object = look.$1;
      hue = look.$2;
      final active = g.activeSessionId;
      eyebrow = active != null
          ? l10n.exploreSuggestResumeEyebrow
          : l10n.exploreSuggestEyebrow;
      title = localized(context, g.title);
      // What it is about, never how long or how many steps.
      meta = guideCategoryLabel(l10n, g.category);
      action = active != null ? l10n.guideContinue : l10n.exploreSuggestStart;
      open = () => context.push(
        active != null ? Routes.guideSession(active) : Routes.guide(g.id),
      );
    } else {
      final i = idea!;
      final look = ideaLook(i.id, i.art);
      object = look.$1;
      hue = look.$2;
      eyebrow = l10n.exploreSuggestEyebrow;
      title = localized(context, i.title);
      meta = l10n.ideasTitle;
      action = l10n.exploreSuggestIdea;
      open = () => openDateIdea(context, ref, i);
    }

    final suggestion = AtchaPressable(
      key: const ValueKey('explore-suggestion'),
      onPressed: open,
      semanticLabel: '$eyebrow. $title. $meta',
      excludeChildSemantics: true,
      scaleOnPress: false,
      borderRadius: BorderRadius.circular(16),
      builder: (context, _) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
        child: Row(
          children: [
            AtObject(object, hue, size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtEyebrow(eyebrow, onPaper: true),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: AtType.h3.copyWith(
                      color: at.ink,
                      fontSize: 22,
                      height: 27 / 22,
                    ),
                    textScaler: AtchaType.displayScaler(context),
                  ),
                  const SizedBox(height: 4),
                  Text(meta, style: AtType.cap.copyWith(color: at.ink2)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        action,
                        style: AtType.link.copyWith(
                          color: at.ink,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AtIcon(AtIcons.chevR, size: 18, color: at.ink),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return AtPaper(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
      tapes: [AtTapeSpec(hue, right: 28, tilt: 4, width: 76)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          suggestion,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: DashedRuleBelow(
              color: at.ink.withValues(alpha: .16),
              child: const SizedBox(height: 2),
            ),
          ),
          places,
        ],
      ),
    );
  }
}
