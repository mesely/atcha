import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/hub/atolye_looks.dart';
import '../../../play/presentation/hub/paper_bits.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import '../plans/plan_editor.dart';
import '../widgets/date_bits.dart';
import 'date_ideas_controller.dart';
import 'idea_cards.dart';

/// One idea, close up, on a paper sheet (the board's `neden`): how long and
/// what it costs, the name in the serif, its object, the whole text, every
/// facet and the save action. The saved state follows the list live.
Future<void> showIdeaSheet(
  BuildContext context, {
  required DateIdea idea,
  required Future<void> Function() onToggle,
}) {
  // The sheet's route sits above wherever the scope was placed.
  final container = ProviderScope.containerOf(context);
  return showPaperSheet<void>(
    context,
    builder: (_) => UncontrolledProviderScope(
      container: container,
      child: _IdeaSheet(idea: idea, onToggle: onToggle),
    ),
  );
}

class _IdeaSheet extends ConsumerWidget {
  const _IdeaSheet({required this.idea, required this.onToggle});

  final DateIdea idea;
  final Future<void> Function() onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final at = context.at;
    final data = ref.watch(dateIdeasProvider).value;
    final saved = data?.saved.contains(idea.id) ?? false;
    final plan = data?.plans[idea.id];
    final planned = plan != null && !plan.isBare;
    final planLine = plan == null ? null : planWhenLine(context, plan);
    final tags = [
      for (final t in ideaFacets)
        if (idea.tags.contains(t)) t,
    ];
    final (object, hue) = ideaLook(idea.id, idea.art);
    // The plate beside the title yields to the words when text is large.
    final plate = MediaQuery.textScalerOf(context).scale(13) <= 19.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AtEyebrow(
                    ideaMetaLine(context, idea, place: true),
                    onPaper: true,
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    header: true,
                    child: Text(
                      localized(context, idea.title),
                      style: AtType.lead.copyWith(
                        fontSize: 28,
                        height: 33 / 28,
                        color: at.ink,
                      ),
                      textScaler: AtchaType.displayScaler(context),
                    ),
                  ),
                ],
              ),
            ),
            if (plate) ...[
              const SizedBox(width: 14),
              ExcludeSemantics(
                child: Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: at.hue(hue).paper,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(color: Color(0x2E14020A), offset: Offset(0, 2)),
                    ],
                  ),
                  child: AtObject(object, hue, size: 60),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 14),
        Text(
          localized(context, idea.body),
          style: AtType.body.copyWith(color: at.ink2),
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in tags)
                AtChip(ideaTagLabel(l10n, t), hue: AtHue.cini, onPaper: true),
            ],
          ),
        ],
        const SizedBox(height: 14),
        if (planned) ...[
          PaperLabel(l10n.planEyebrow),
          DatePaperRow(
            hue: AtHue.cini,
            icon: AtIcons.calendar,
            title: planLine ?? plan.venue!,
            sub: planLine != null ? plan.venue : null,
            last: true,
          ),
          const SizedBox(height: 8),
        ],
        // Saving stays one tap; making it a plan is the optional next step.
        AtButton(
          kind: saved ? AtButtonKind.hue : AtButtonKind.ink,
          hue: AtHue.cini,
          label: saved ? l10n.ideasSavedState : l10n.ideasSave,
          icon: saved ? AtIcons.check : AtIcons.bookmark,
          onPressed: onToggle,
        ),
        const SizedBox(height: 4),
        AtLink(
          planned ? l10n.planOpen : l10n.planMake,
          onPaper: true,
          onPressed: () async {
            final navigator = Navigator.of(context);
            if (planned) {
              navigator.pop();
              await GoRouter.of(context).push(Routes.plan(plan.planId));
              return;
            }
            final made = await showPlanEditor(context, idea: idea, plan: plan);
            if (made != null && navigator.mounted) {
              navigator.pop();
              if (context.mounted) {
                await GoRouter.of(context).push(Routes.plan(made.planId));
              }
            }
          },
        ),
      ],
    );
  }
}
