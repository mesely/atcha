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
import 'play_visuals.dart' show guideCategoryLabel;

/// Keşfet's "Birlikte" band shows one thing, the suggested one, in full and
/// one tap from its page: the journey you are in the middle of, else a
/// journey or a date idea that rotates with the day. Everything else lives on
/// the page behind the button under it.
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
    if (journey == null && idea == null) return const SizedBox.shrink();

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
      meta = [
        guideCategoryLabel(l10n, g.category),
        l10n.guideMinutes(g.minutes),
        l10n.guideStepCount(g.stepCount),
      ].join(' · ');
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
      meta = i.minutes == null
          ? l10n.ideasTitle
          : '${l10n.ideasTitle} · ${l10n.guideMinutes(i.minutes!)}';
      action = l10n.exploreSuggestIdea;
      open = () => openDateIdea(context, ref, i);
    }

    return AtPaper(
      key: const ValueKey('explore-suggestion'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      tapes: [AtTapeSpec(hue, right: 28, tilt: 4, width: 76)],
      onPressed: open,
      semanticLabel: '$eyebrow. $title. $meta',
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
    );
  }
}
