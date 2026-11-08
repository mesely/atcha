import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../dates/domain/date_idea.dart';
import '../../dates/presentation/ideas/date_ideas_controller.dart';
import '../../dates/presentation/ideas/idea_sheet.dart';
import '../../guides/domain/guide.dart';
import '../../guides/presentation/guide_providers.dart';
import '../../premium/data/entitlement_repository.dart';
import 'hub/atolye_looks.dart';
import 'hub/play_visuals.dart' show guideCategoryLabel;
import 'play_format.dart';

/// Opens a date idea on its paper sheet from anywhere (a locked one that you
/// have not kept leads to the paywall instead).
void openDateIdea(BuildContext context, WidgetRef ref, DateIdea idea) {
  final saved =
      ref.read(dateIdeasProvider).value?.saved.contains(idea.id) ?? false;
  if (ref.read(exploreLockedProvider) && !saved) {
    context.push(Routes.premium(source: 'date_idea'));
    return;
  }
  showIdeaSheet(
    context,
    idea: idea,
    onToggle: () => ref.read(dateIdeasProvider.notifier).toggle(idea.id),
  );
}

/// "Birlikte": the page the one button on Keşfet leads to. Two equal halves
/// at the top (journeys, date ideas), and under the chosen one its items in
/// classes (a journey's kind; where an idea happens), each row one tap from
/// its journey or its idea. Keşfet itself shows only what is suggested.
class TogetherPlacesScreen extends ConsumerStatefulWidget {
  const TogetherPlacesScreen({super.key, this.ideas = false});

  /// Opens on the date ideas instead of the journeys.
  final bool ideas;

  @override
  ConsumerState<TogetherPlacesScreen> createState() =>
      _TogetherPlacesScreenState();
}

class _TogetherPlacesScreenState extends ConsumerState<TogetherPlacesScreen> {
  late bool _ideas = widget.ideas;

  /// The one you are in the middle of first, finished ones last.
  int _rank(GuideSummary g) => g.activeSessionId != null
      ? 0
      : g.completedCount == 0
      ? 1
      : 2;

  /// Where an idea happens: the class it is listed under.
  IdeaTag? _place(DateIdea idea) {
    for (final t in const [
      IdeaTag.evde,
      IdeaTag.disarida,
      IdeaTag.uzakMesafe,
    ]) {
      if (idea.tags.contains(t)) return t;
    }
    return null;
  }

  List<Widget> _classed(
    BuildContext context, {
    required List<(String, List<Widget> Function(bool last))> groups,
  }) {
    final out = <Widget>[];
    for (final (title, rows) in groups) {
      final list = rows(true);
      if (list.isEmpty) continue;
      out.add(
        AtSectionHeader(
          title,
          meta: '${list.length}',
          top: out.isEmpty ? 18 : 24,
          bottom: 2,
        ),
      );
      out.addAll(list);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final guides = ref.watch(guideCatalogProvider).value?.guides ?? const [];
    final ideas = ref.watch(dateIdeasProvider).value?.ideas ?? const [];

    final List<Widget> content;
    if (!_ideas) {
      content = _classed(
        context,
        groups: [
          for (final c in GuideCategory.values)
            (
              guideCategoryLabel(l10n, c),
              (last) {
                final list = [
                  for (final g in guides)
                    if (g.category == c) g,
                ]..sort((a, b) => _rank(a).compareTo(_rank(b)));
                return [
                  for (final (i, g) in list.indexed)
                    _journeyRow(context, g, divider: i < list.length - 1),
                ];
              },
            ),
        ],
      );
    } else {
      content = _classed(
        context,
        groups: [
          for (final t in const [
            IdeaTag.evde,
            IdeaTag.disarida,
            IdeaTag.uzakMesafe,
            null,
          ])
            (
              t == null ? l10n.explorePlacesOther : ideaTagLabel(l10n, t),
              (last) {
                final list = [
                  for (final i in ideas)
                    if (_place(i) == t) i,
                ];
                return [
                  for (final (i, idea) in list.indexed)
                    _ideaRow(context, idea, divider: i < list.length - 1),
                ];
              },
            ),
        ],
      );
    }

    return AtPage(
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.exploreTogetherTitle,
            maxLines: 1,
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 16),
        _Segments(
          journeys: l10n.playHubGuidesTitle,
          ideas: l10n.ideasTitle,
          showIdeas: _ideas,
          onChanged: (ideas) => setState(() => _ideas = ideas),
        ),
        if (content.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              l10n.explorePlacesEmpty,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          )
        else
          ...content,
        // What they do together, somewhere at the end of the page (a different
        // scene every time).
        const LoveInterlude(LoveSpot.together),
      ],
    );
  }

  Widget _journeyRow(
    BuildContext context,
    GuideSummary g, {
    required bool divider,
  }) {
    final l10n = context.l10n;
    final (object, hue) = journeyLook(g.category);
    final active = g.activeSessionId;
    return AtRow(
      key: ValueKey('places-journey-${g.id}'),
      title: localized(context, g.title),
      meta: [
        l10n.guideMinutes(g.minutes),
        l10n.guideStepCount(g.stepCount),
      ].join(' · '),
      hue: hue,
      object: object,
      done: active == null && g.completedCount > 0,
      divider: divider,
      onPressed: () => context.push(
        g.locked
            ? Routes.premium(source: 'journeys')
            : active != null
            ? Routes.guideSession(active)
            : Routes.guide(g.id),
      ),
    );
  }

  Widget _ideaRow(
    BuildContext context,
    DateIdea idea, {
    required bool divider,
  }) {
    final l10n = context.l10n;
    final (object, hue) = ideaLook(idea.id, idea.art);
    return AtRow(
      key: ValueKey('places-idea-${idea.id}'),
      title: localized(context, idea.title),
      meta: idea.minutes == null ? null : l10n.guideMinutes(idea.minutes!),
      hue: hue,
      object: object,
      divider: divider,
      onPressed: () => openDateIdea(context, ref, idea),
    );
  }
}

/// Two equal halves that fill the row: the chosen one is filled in the
/// section's colour.
class _Segments extends StatelessWidget {
  const _Segments({
    required this.journeys,
    required this.ideas,
    required this.showIdeas,
    required this.onChanged,
  });

  final String journeys;
  final String ideas;
  final bool showIdeas;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final tone = at.hue(AtHue.cini);
    Widget half(
      String label, {
      required bool on,
      required Key key,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: AtchaPressable(
          key: key,
          onPressed: onTap,
          selected: on,
          selectionHaptic: true,
          semanticLabel: label,
          excludeChildSemantics: true,
          borderRadius: BorderRadius.circular(22),
          scaleOnPress: false,
          builder: (context, state) => Container(
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: on ? tone.ink : Colors.transparent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AtType.link.copyWith(
                color: on ? const Color(0xFF2B0B17) : at.ivory,
                fontWeight: FontWeight.w600,
              ),
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: at.ivory.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: at.ivory.withValues(alpha: .12), width: 1.2),
      ),
      child: Row(
        children: [
          half(
            journeys,
            on: !showIdeas,
            key: const ValueKey('places-tab-journeys'),
            onTap: () => onChanged(false),
          ),
          half(
            ideas,
            on: showIdeas,
            key: const ValueKey('places-tab-ideas'),
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}
