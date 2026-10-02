import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../play/presentation/play_format.dart';
import '../data/guides_repository.dart';
import '../domain/guide.dart';
import 'guides_providers.dart';

/// A guide's intro and start.
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key, required this.guideId});

  final String guideId;

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  bool _starting = false;

  Future<void> _startOrContinue(
    Guide guide,
    String? activeSessionId,
    bool isPremiumUser,
  ) async {
    // If premium is required but user is not premium
    if (guide.isPremium && !isPremiumUser) {
      context.push(Routes.premium(source: 'guide_${guide.id}'));
      return;
    }

    if (activeSessionId != null) {
      context.pushReplacement(Routes.guideSession(activeSessionId));
      return;
    }

    setState(() => _starting = true);
    try {
      final repo = ref.read(guidesRepositoryProvider);
      // Generate a client ID for deduplication
      final clientId = const Uuid().v4();
      final activityId = await repo.startGuide(
        guideId: guide.id,
        clientId: clientId,
      );
      if (mounted) {
        context.pushReplacement(Routes.guideSession(activityId));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _starting = false);
        // Show error toast
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final guideAsync = ref.watch(guideProvider(widget.guideId));
    final sessionsAsync = ref.watch(guideSessionsProvider);
    final catalogAsync = ref.watch(guideCatalogProvider);

    return AtchaPage(
      children: [
        guideAsync.when(
          data: (guide) {
            final activeSessionId = catalogAsync.valueOrNull?.guides
                .where((g) => g.id == guide.id)
                .firstOrNull
                ?.activeSessionId;

            // Determine if the guide is locked from catalog
            final summary = catalogAsync.valueOrNull?.guides
                .where((g) => g.id == guide.id)
                .firstOrNull;
            final locked = summary?.locked ?? false;

            return _buildContent(context, guide, activeSessionId, locked);
          },
          loading: () => const _Skeleton(),
          error: (e, s) => ErrorState(
            title: 'Rehber yüklenemedi',
            message: 'Lütfen tekrar deneyin.',
            onRetry: () => ref.invalidate(guideProvider(widget.guideId)),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    Guide guide,
    String? activeSessionId,
    bool locked,
  ) {
    int readSteps = 0;
    int togetherSteps = 0;
    int answerSteps = 0;
    for (final step in guide.steps) {
      if (step is ReadStep) readSteps++;
      if (step is TogetherStep) togetherSteps++;
      if (step is AnswerStep) answerSteps++;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: ArtObject(
            AtchaObject.forGuideCategory(guide.category.name),
            size: 160,
            tilt: 0.1,
            glow: true,
          ),
        ),
        const SizedBox(height: AtchaSpace.x3l),
        AtchaPageTitle(
          eyebrow: Eyebrow.parts([guide.category.name.toUpperCase()], accentDot: true),
          title: localized(context, guide.title),
          lead: localized(context, guide.subtitle),
        ),
        const SizedBox(height: AtchaSpace.x2l),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _Stat(icon: AtchaIcons.clock, text: '${guide.minutes} dk'),
            _Stat(icon: AtchaIcons.play, text: '${guide.steps.length} adım'),
            if (guide.isPremium)
              _Stat(icon: AtchaIcons.star, text: 'Premium', highlighted: true),
          ],
        ),
        const SizedBox(height: AtchaSpace.x2l),
        PaperCard(
          padding: const EdgeInsets.all(AtchaSpace.x2l),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localized(context, guide.intro),
                style: context.type.body.copyWith(
                  color: context.colors.textPrimary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: AtchaSpace.xl),
              const Divider(),
              const SizedBox(height: AtchaSpace.md),
              Text(
                'Neler var?',
                style: context.type.headline.copyWith(color: context.colors.textPrimary),
              ),
              const SizedBox(height: AtchaSpace.md),
              if (readSteps > 0) _StepTypeRow(icon: AtchaIcons.book, text: '$readSteps okuma adımı'),
              if (togetherSteps > 0) _StepTypeRow(icon: AtchaIcons.us, text: '$togetherSteps birlikte etkinlik'),
              if (answerSteps > 0) _StepTypeRow(icon: AtchaIcons.pencil, text: '$answerSteps soru adımı'),
            ],
          ),
        ),
        const SizedBox(height: AtchaSpace.x3l),
        AtchaButton.primary(
          label: activeSessionId != null
              ? 'Devam Et'
              : locked
                  ? 'Premium ile Kilidi Aç'
                  : 'Rehbere Başla',
          icon: locked ? AtchaIcons.lock : null,
          loading: _starting,
          onPressed: () => _startOrContinue(guide, activeSessionId, !locked),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text, this.highlighted = false});

  final IconData icon;
  final String text;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final color = highlighted ? context.colors.accentPrimary : context.colors.textSecondary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: AtchaSpace.sm),
        Text(text, style: context.type.subhead.copyWith(color: color, fontWeight: highlighted ? FontWeight.w600 : null)),
      ],
    );
  }
}

class _StepTypeRow extends StatelessWidget {
  const _StepTypeRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xs),
      child: Row(
        children: [
          Icon(icon, size: 20, color: context.colors.textSecondary),
          const SizedBox(width: AtchaSpace.md),
          Text(text, style: context.type.body.copyWith(color: context.colors.textSecondary)),
        ],
      ),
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
          Center(child: SkeletonBox(height: 160, width: 160, radius: AtchaRadius.pillAll)),
          SizedBox(height: AtchaSpace.x3l),
          SkeletonBox(height: 40, width: 250),
          SizedBox(height: AtchaSpace.sm),
          SkeletonBox(height: 20, width: 200),
          SizedBox(height: AtchaSpace.x2l),
          SkeletonBox(height: 200, radius: AtchaRadius.lgAll),
          SizedBox(height: AtchaSpace.x3l),
          SkeletonBox(height: 56, radius: AtchaRadius.mdAll),
        ],
      ),
    );
  }
}
