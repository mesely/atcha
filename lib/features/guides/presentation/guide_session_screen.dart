import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';

import '../../../app/router.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/play_format.dart';
import '../domain/guide.dart';
import 'guides_providers.dart';

class GuideSessionScreen extends ConsumerStatefulWidget {
  const GuideSessionScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<GuideSessionScreen> createState() => _GuideSessionScreenState();
}

class _GuideSessionScreenState extends ConsumerState<GuideSessionScreen> {
  int? _currentStep;

  int _calculateInitialStep(GuideSession guideSession) {
    if (guideSession.completed) return guideSession.steps.length;

    int maxAnsweredIndex = -1;
    for (int i = 0; i < guideSession.steps.length; i++) {
      final step = guideSession.steps[i];
      if (step is AnswerStep) {
        final item = guideSession.itemFor(step);
        if (item != null && item.status.myAnswered) {
          maxAnsweredIndex = i;
        }
      }
    }
    return maxAnsweredIndex + 1;
  }

  void _nextStep(int totalSteps) {
    setState(() {
      if (_currentStep != null && _currentStep! < totalSteps) {
        _currentStep = _currentStep! + 1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionAsync = ref.watch(guideSessionProvider(widget.activityId));

    return AtchaPage(
      exit: AtchaPageExit.close,
      children: [
        sessionAsync.when(
          data: (guideSession) {
            final steps = guideSession.steps;
            _currentStep ??= _calculateInitialStep(guideSession);
            final stepIndex = (_currentStep ?? 0).clamp(0, steps.length);
            final isCompleted = stepIndex >= steps.length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildProgress(stepIndex, steps.length),
                const SizedBox(height: AtchaSpace.x3l),
                if (isCompleted)
                  _buildCompletion(context, guideSession)
                else
                  _buildStep(context, steps[stepIndex], guideSession, steps.length),
              ],
            );
          },
          loading: () => const _Skeleton(),
          error: (e, s) => ErrorState(
            title: 'Oturum yüklenemedi',
            message: 'Lütfen tekrar deneyin.',
            onRetry: () => ref.invalidate(guideSessionProvider(widget.activityId)),
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(int current, int total) {
    return Row(
      children: [
        for (int i = 0; i < total; i++) ...[
          Expanded(
            child: Container(
              height: 4,
              decoration: BoxDecoration(
                color: i < current
                    ? context.colors.accentPrimary
                    : context.colors.glassBorder,
                borderRadius: AtchaRadius.pillAll,
              ),
            ),
          ),
          if (i < total - 1) const SizedBox(width: 4),
        ],
      ],
    );
  }

  Widget _buildStep(
    BuildContext context,
    GuideStep step,
    GuideSession guideSession,
    int totalSteps,
  ) {
    final type = context.type;
    final colors = context.colors;

    final String title = step.title != null
        ? localized(context, step.title!)
        : 'Adım ${step.position + 1}';

    Widget content = const SizedBox.shrink();

    if (step is ReadStep) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow('OKUMA', accentDot: true),
          const SizedBox(height: AtchaSpace.md),
          Text(title, style: type.title1.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.xl),
          PaperCard(
            padding: const EdgeInsets.all(AtchaSpace.x2l),
            child: Text(
              localized(context, step.body),
              style: type.body.copyWith(color: colors.textPrimary, height: 1.5),
            ),
          ),
          const SizedBox(height: AtchaSpace.x3l),
          AtchaButton.primary(
            label: 'Devam Et',
            onPressed: () => _nextStep(totalSteps),
          ),
        ],
      );
    } else if (step is TogetherStep) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow('BİRLİKTE ETKİNLİK', accentDot: true),
          const SizedBox(height: AtchaSpace.md),
          Text(title, style: type.title1.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.xl),
          PaperCard(
            padding: const EdgeInsets.all(AtchaSpace.x2l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (step.timer != null) ...[
                  Row(
                    children: [
                      Icon(AtchaIcons.clock, size: 20, color: colors.accentPrimary),
                      const SizedBox(width: AtchaSpace.sm),
                      Text(
                        '${step.timer!.inMinutes} dakika',
                        style: type.subhead.copyWith(color: colors.accentPrimary, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: AtchaSpace.lg),
                ],
                Text(
                  localized(context, step.body),
                  style: type.body.copyWith(color: colors.textPrimary, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: AtchaSpace.x3l),
          AtchaButton.primary(
            label: 'Tamamlandı',
            onPressed: () => _nextStep(totalSteps),
          ),
        ],
      );
    } else if (step is AnswerStep) {
      final item = guideSession.itemFor(step);
      final isAnswered = item?.status.myAnswered ?? false;
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow('SORU', accentDot: true),
          const SizedBox(height: AtchaSpace.md),
          Text(title, style: type.title1.copyWith(color: colors.textPrimary)),
          const SizedBox(height: AtchaSpace.xl),
          PaperCard(
            padding: const EdgeInsets.all(AtchaSpace.x2l),
            child: Text(
              localized(context, step.prompt),
              style: type.body.copyWith(color: colors.textPrimary, height: 1.5),
            ),
          ),
          const SizedBox(height: AtchaSpace.x3l),
          if (isAnswered)
            AtchaButton.primary(
              label: 'Devam Et',
              onPressed: () => _nextStep(totalSteps),
            )
          else
            AtchaButton.primary(
              label: 'Cevapla',
              onPressed: () async {
                if (item != null) {
                  await context.push(Routes.answer(item.id));
                  ref.invalidate(guideSessionProvider(widget.activityId));
                }
              },
            ),
        ],
      );
    }

    return AnimatedSwitcher(
      duration: context.motion.base,
      child: KeyedSubtree(
        key: ValueKey(step.position),
        child: content,
      ),
    );
  }

  Widget _buildCompletion(BuildContext context, GuideSession session) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: AtchaSpace.x3l),
        ArtObject(AtchaObject.sparkles, size: 160, tilt: 0.1, glow: true),
        const SizedBox(height: AtchaSpace.x3l),
        Text(
          'Rehber Tamamlandı',
          textAlign: TextAlign.center,
          style: context.type.display.copyWith(color: context.colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.md),
        Text(
          'Tebrikler, bu rehberin sonuna geldiniz.',
          textAlign: TextAlign.center,
          style: context.type.body.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.x3l),
        AtchaButton.primary(
          label: 'Bitir',
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) {
    return const Skeleton(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonBox(height: 4, radius: AtchaRadius.pillAll),
          SizedBox(height: AtchaSpace.x3l),
          SkeletonBox(height: 20, width: 100),
          SizedBox(height: AtchaSpace.md),
          SkeletonBox(height: 40, width: 250),
          SizedBox(height: AtchaSpace.xl),
          SkeletonBox(height: 200, radius: AtchaRadius.lgAll),
          SizedBox(height: AtchaSpace.x3l),
          SkeletonBox(height: 56, radius: AtchaRadius.mdAll),
        ],
      ),
    );
  }
}
