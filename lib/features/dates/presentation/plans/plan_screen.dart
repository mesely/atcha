import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../memories/presentation/widgets/memory_photos.dart';
import '../../../play/presentation/hub/play_visuals.dart';
import '../../../play/presentation/play_format.dart';
import '../../domain/date_idea.dart';
import '../ideas/date_ideas_controller.dart';
import 'plan_editor.dart';

/// "Our plan": the idea, your photo, where and when, the reminder — read
/// like something you two decided, not a record. Opened from the idea sheet
/// and from the day-before reminder (`/play/plans/<plan id>`). A plan that
/// no longer exists (removed by the partner, another couple's id) falls
/// back to Buluşma fikirleri with a quiet note.
class PlanScreen extends ConsumerStatefulWidget {
  const PlanScreen({super.key, required this.planId});

  final String planId;

  @override
  ConsumerState<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends ConsumerState<PlanScreen> {
  String? _notice;
  bool _leaving = false;

  void _fallBack() {
    if (_leaving) return;
    _leaving = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Toast.show(context, context.l10n.planMissingNotice);
      context.go(Routes.dateIdeas);
    });
  }

  Future<void> _forget(DatePlan plan) async {
    final l10n = context.l10n;
    final ok = await showAtchaConfirm(
      context,
      title: l10n.planForgetConfirmTitle,
      message: l10n.planForgetConfirmBody,
      confirmLabel: l10n.planForget,
      destructive: true,
    );
    if (!ok || !mounted) return;
    try {
      await ref.read(dateIdeasProvider.notifier).toggle(plan.ideaId);
      if (mounted) context.pop();
    } on Object catch (e) {
      if (mounted) setState(() => _notice = mapError(e).message(l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(dateIdeasProvider);
    final data = async.value;
    final plan = data?.planById(widget.planId);
    final idea = plan == null ? null : data!.idea(plan.ideaId);

    if (data == null) {
      return AtchaPage(
        onRefresh: () async => ref.invalidate(dateIdeasProvider),
        children: [
          if (async.hasError && !async.isLoading)
            ErrorState(
              message: mapError(async.error!).message(l10n),
              onRetry: () => ref.invalidate(dateIdeasProvider),
            )
          else
            const Skeleton(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SkeletonBox(height: 220, radius: AtchaRadius.xlAll),
                  SizedBox(height: AtchaSpace.xl),
                  SkeletonBox(width: 220, height: 28),
                  SizedBox(height: AtchaSpace.lg),
                  SkeletonBox(height: 64),
                ],
              ),
            ),
        ],
      );
    }
    if (plan == null || idea == null) {
      _fallBack();
      return const AtchaPage();
    }

    final type = context.type;
    final colors = context.colors;
    final whenLine = planWhenLine(context, plan);
    final now = DateTime.now();
    final past = plan.isPast(now);
    return AtchaPage(
      notice: _notice,
      onRefresh: () async => ref.invalidate(dateIdeasProvider),
      bottom: AtchaButton.primary(
        label: l10n.planEdit,
        icon: AtchaIcons.edit,
        onPressed: () => showPlanEditor(context, idea: idea, plan: plan),
      ),
      children: [
        ClipRRect(
          borderRadius: AtchaRadius.xlAll,
          child: plan.photoPath != null
              ? StoredPhoto(
                  path: plan.photoPath!,
                  semanticLabel: l10n.planPhotoSemantics,
                  aspectRatio: 4 / 3,
                )
              : SizedBox(
                  height: 180,
                  child: ArtPanel(
                    object: AtchaObject.forArtKey(idea.art),
                    glyph: true,
                    world: panelWorld(context, idea.art ?? idea.id),
                    objectSize: 200,
                    borderRadius: AtchaRadius.xlAll,
                  ),
                ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        AtchaPageTitle(
          eyebrow: Eyebrow(l10n.planEyebrow),
          title: localized(context, idea.title),
        ),
        const SizedBox(height: AtchaSpace.lg),
        if (plan.isBare)
          Text(
            l10n.planNoDetails,
            style: type.callout.copyWith(color: colors.textSecondary),
          )
        else
          PaperCard(
            padding: const EdgeInsets.symmetric(
              horizontal: AtchaSpace.lg,
              vertical: AtchaSpace.md,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (whenLine != null)
                  _PlanLine(icon: AtchaIcons.calendar, text: whenLine),
                if (plan.venue != null)
                  _PlanLine(icon: AtchaIcons.location, text: plan.venue!),
                if (plan.when == PlanWhen.date)
                  _PlanLine(
                    icon: plan.remind
                        ? AtchaIcons.notifications
                        : AtchaIcons.notificationsOff,
                    text: plan.remind ? l10n.planRemindOn : l10n.planRemindOff,
                    quiet: true,
                  ),
              ],
            ),
          ),
        if (past) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(
            l10n.planPast,
            style: type.footnote.copyWith(color: colors.textTertiary),
          ),
        ],
        const SizedBox(height: AtchaSpace.xl),
        Text(
          localized(context, idea.body),
          style: type.body.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.xl),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AtchaButton.tertiary(
            label: l10n.planForget,
            icon: AtchaIcons.delete,
            compact: true,
            onPressed: () => _forget(plan),
          ),
        ),
      ],
    );
  }
}

class _PlanLine extends StatelessWidget {
  const _PlanLine({required this.icon, required this.text, this.quiet = false});

  final IconData icon;
  final String text;
  final bool quiet;

  @override
  Widget build(BuildContext context) {
    final ink = context.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.sm),
      child: Row(
        children: [
          Icon(
            icon,
            size: AtchaIcons.scaled(context, 18),
            color: context.inkSecondary,
          ),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: Text(
              text,
              style: (quiet ? context.type.subhead : context.type.callout)
                  .copyWith(color: quiet ? context.inkSecondary : ink),
            ),
          ),
        ],
      ),
    );
  }
}
