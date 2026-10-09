import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../play/presentation/hub/play_visuals.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import '../plans/plan_editor.dart';
import 'date_ideas_controller.dart';

/// One idea, close up: the object large, the whole text, every facet and
/// the save action. The saved state follows the list live.
Future<void> showIdeaSheet(
  BuildContext context, {
  required DateIdea idea,
  required Future<void> Function() onToggle,
}) => showAtchaBottomSheet<void>(
  context,
  builder: (context) => _IdeaSheet(idea: idea, onToggle: onToggle),
);

class _IdeaSheet extends ConsumerWidget {
  const _IdeaSheet({required this.idea, required this.onToggle});

  final DateIdea idea;
  final Future<void> Function() onToggle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    final data = ref.watch(dateIdeasProvider).value;
    final saved = data?.saved.contains(idea.id) ?? false;
    final plan = data?.plans[idea.id];
    final planLine = plan == null ? null : planWhenLine(context, plan);
    final tags = [
      for (final t in ideaFacets)
        if (idea.tags.contains(t)) t,
    ];
    // Scrolls when the words outgrow the sheet (large text, short phones).
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 188,
            child: ArtPanel(
              object: AtchaObject.forArtKey(idea.art),
              glyph: true,
              world: panelWorld(context, idea.art ?? idea.id),
              objectSize: 200,
              tilt: -8,
            ),
          ),
          const SizedBox(height: AtchaSpace.xl),
          Semantics(
            header: true,
            child: Text(
              localized(context, idea.title),
              style: type.title2.copyWith(color: colors.textPrimary),
              textScaler: AtchaType.displayScaler(context),
            ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          MetaRow(
            items: ideaMeta(l10n, idea),
            color: colors.textSecondary,
            style: type.subhead,
          ),
          const SizedBox(height: AtchaSpace.lg),
          Text(
            localized(context, idea.body),
            style: type.body.copyWith(color: colors.textSecondary),
          ),
          if (tags.isNotEmpty) ...[
            const SizedBox(height: AtchaSpace.lg),
            Wrap(
              spacing: AtchaSpace.sm,
              runSpacing: AtchaSpace.sm,
              children: [
                for (final t in tags)
                  _Facet(icon: ideaTagIcon(t), label: ideaTagLabel(l10n, t)),
              ],
            ),
          ],
          const SizedBox(height: AtchaSpace.xl),
          if (plan != null && !plan.isBare) ...[
            PaperCard(
              padding: const EdgeInsets.all(AtchaSpace.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Eyebrow(l10n.planEyebrow),
                  const SizedBox(height: AtchaSpace.sm),
                  Text(
                    [?planLine, ?plan.venue].join(' · '),
                    style: type.callout.copyWith(color: context.ink),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AtchaSpace.lg),
          ],
          // Saving stays one tap; making it a plan is the optional next step.
          AtchaButton(
            variant: saved
                ? AtchaButtonVariant.secondary
                : AtchaButtonVariant.primary,
            label: saved ? l10n.ideasSavedState : l10n.ideasSave,
            icon: saved ? AtchaIcons.saved : AtchaIcons.save,
            haptic: AtchaHaptic.selection,
            onPressed: onToggle,
          ),
          const SizedBox(height: AtchaSpace.sm),
          AtchaButton.tertiary(
            label: plan != null && !plan.isBare ? l10n.planOpen : l10n.planMake,
            icon: AtchaIcons.calendar,
            onPressed: () async {
              final navigator = Navigator.of(context);
              if (plan != null && !plan.isBare) {
                navigator.pop();
                await GoRouter.of(context).push(Routes.plan(plan.planId));
                return;
              }
              final saved = await showPlanEditor(
                context,
                idea: idea,
                plan: plan,
              );
              if (saved != null && navigator.mounted) {
                navigator.pop();
                if (context.mounted) {
                  await GoRouter.of(context).push(Routes.plan(saved.planId));
                }
              }
            },
          ),
        ],
      ),
    );
  }
}

class _Facet extends StatelessWidget {
  const _Facet({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AtchaSpace.md,
        vertical: AtchaSpace.xs + 2,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.pillAll,
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AtchaIcons.scaled(context, 14), color: colors.rose),
          const SizedBox(width: AtchaSpace.xs + 2),
          Text(
            label,
            style: context.type.footnote.copyWith(color: colors.textSecondary),
          ),
        ],
      ),
    );
  }
}
