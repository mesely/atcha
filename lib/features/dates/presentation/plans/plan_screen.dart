import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/supabase/failure.dart';
import '../../../../design/design.dart';
import '../../../memories/presentation/widgets/memory_photos.dart';
import '../../../play/presentation/hub/atolye_looks.dart';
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
    final at = context.at;
    final async = ref.watch(dateIdeasProvider);
    final data = async.value;
    final plan = data?.planById(widget.planId);
    final idea = plan == null ? null : data!.idea(plan.ideaId);

    if (data == null) {
      return AtPage(
        title: l10n.planEyebrow,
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
                  SkeletonBox(
                    height: 240,
                    radius: BorderRadius.all(Radius.circular(22)),
                  ),
                  SizedBox(height: 24),
                  SkeletonBox(width: 220, height: 28),
                  SizedBox(height: 16),
                  SkeletonBox(
                    height: 64,
                    radius: BorderRadius.all(Radius.circular(18)),
                  ),
                ],
              ),
            ),
        ],
      );
    }
    if (plan == null || idea == null) {
      _fallBack();
      return const AtPage();
    }

    final whenLine = planWhenLine(context, plan);
    final past = plan.isPast(DateTime.now());
    final (object, hue) = ideaLook(idea.id, idea.art);
    return AtPage(
      title: l10n.planEyebrow,
      notice: _notice,
      onRefresh: () async => ref.invalidate(dateIdeasProvider),
      bottom: AtButton(
        label: l10n.planEdit,
        icon: AtIcons.edit,
        onPressed: () => showPlanEditor(context, idea: idea, plan: plan),
      ),
      children: [
        // Room for the tape that holds the print.
        const SizedBox(height: 14),
        AtPaper(
          padding: const EdgeInsets.all(12),
          stitched: false,
          tilt: -1,
          tapes: const [
            AtTapeSpec.centre(AtHue.cini, top: -11, width: 78, height: 22),
          ],
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: plan.photoPath != null
                ? StoredPhoto(
                    path: plan.photoPath!,
                    semanticLabel: l10n.planPhotoSemantics,
                    aspectRatio: 4 / 3,
                  )
                : ColoredBox(
                    color: at.hue(hue).paper,
                    child: SizedBox(
                      height: 190,
                      child: Center(
                        child: ExcludeSemantics(
                          child: AtObject(object, hue, size: 120),
                        ),
                      ),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 26),
        Semantics(
          header: true,
          child: Text(
            localized(context, idea.title),
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 14),
        if (plan.isBare)
          Text(
            l10n.planNoDetails,
            style: AtType.small.copyWith(color: at.ivory2),
          )
        else
          AtFelt(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            child: Column(
              children: [
                if (whenLine != null)
                  AtRow(
                    title: whenLine,
                    hue: AtHue.cini,
                    icon: AtIcons.calendar,
                    trailing: const SizedBox.shrink(),
                    divider: plan.venue != null || plan.when == PlanWhen.date,
                  ),
                if (plan.venue != null)
                  AtRow(
                    title: plan.venue!,
                    hue: AtHue.kraft,
                    icon: AtIcons.map,
                    trailing: const SizedBox.shrink(),
                    divider: plan.when == PlanWhen.date,
                  ),
                if (plan.when == PlanWhen.date)
                  AtRow(
                    title: plan.remind ? l10n.planRemindOn : l10n.planRemindOff,
                    hue: AtHue.lav,
                    icon: AtIcons.bell,
                    trailing: const SizedBox.shrink(),
                    divider: false,
                  ),
              ],
            ),
          ),
        if (past) ...[
          const SizedBox(height: 12),
          Text(l10n.planPast, style: AtType.cap.copyWith(color: at.ivory3)),
        ],
        const SizedBox(height: 24),
        Text(
          localized(context, idea.body),
          style: AtType.body.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 14),
        AtLink(l10n.planForget, onPressed: () => _forget(plan)),
      ],
    );
  }
}
