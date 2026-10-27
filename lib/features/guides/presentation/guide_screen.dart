import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../app/router.dart';
import '../../../core/analytics/analytics.dart';
import '../../../core/supabase/failure.dart';
import '../../../design/art/art.dart';
import '../../../design/design.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../../session/presentation/session_controller.dart';
import '../data/guides_repository.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'journey_meta.dart';

/// A guide's intro: its object, title and promise, the intro text, how
/// long it takes, a preview of the steps (read / together / answer) and
/// one way in: start, continue, unlock or invite. The server decides what
/// opens (`premium_required`, `tone_not_enabled`).
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key, required this.guideId});

  final String guideId;

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
  String _clientId = const Uuid().v4();
  bool _starting = false;
  AppFailure? _failure;

  Future<void> _start() async {
    if (_starting) return;
    setState(() {
      _starting = true;
      _failure = null;
    });
    try {
      final id = await ref
          .read(guidesRepositoryProvider)
          .startGuide(guideId: widget.guideId, clientId: _clientId);
      unawaited(
        ref
            .read(analyticsProvider)
            .track(
              AnalyticsEvent.guideStarted,
              props: {AnalyticsProp.guideId: widget.guideId},
            ),
      );
      ref
        ..invalidate(guideCatalogProvider)
        ..invalidate(guideSessionsProvider);
      if (!mounted) return;
      _clientId = const Uuid().v4();
      context.pushReplacement(Routes.guideSession(id));
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _failure = mapError(e);
        _starting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = ref.watch(guideCatalogProvider);
    final progressById = ref.watch(guideProgressProvider);
    final summary = catalog.value?.guide(widget.guideId);
    final locked = summary?.locked ?? false;
    // A locked guide's steps stay on the server: don't even ask.
    final guide = catalog.isLoading && summary == null
        ? null
        : locked
        ? null
        : ref.watch(guideProvider(widget.guideId));

    final error = guide?.error;
    if (error != null && summary == null) {
      return _ErrorPage(failure: mapError(error), guideId: widget.guideId);
    }
    final full = guide?.value;
    if (summary == null && full == null) {
      return const AtchaPage(children: [_IntroSkeleton()]);
    }
    final refusal = error == null ? null : mapError(error);
    if (refusal == const BackendFailure(BackendCode.toneNotEnabled)) {
      return _ErrorPage(failure: refusal!, guideId: widget.guideId);
    }
    final isLocked =
        locked || refusal == const BackendFailure(BackendCode.premiumRequired);

    final colors = context.colors;
    final type = context.type;
    final connected = ref.watch(sessionProvider).value?.isConnected ?? false;
    final title = localized(context, full?.title ?? summary!.title);
    final subtitle = localized(context, full?.subtitle ?? summary!.subtitle);
    final intro = localized(context, full?.intro ?? summary!.intro);
    final category = full?.category ?? summary!.category;
    final art = full?.art ?? summary!.art;
    final minutes = full?.minutes ?? summary!.minutes;
    final stepCount = full?.steps.length ?? summary!.stepCount;
    final active = summary?.activeSessionId;
    final failure = _failure;

    final Widget bottom;
    if (isLocked) {
      bottom = AtchaButton.premium(
        label: l10n.guideUnlock,
        icon: AtchaIcons.sparkle,
        onPressed: () => context.push(Routes.premium(source: 'guide')),
      );
    } else if (active != null) {
      bottom = AtchaButton.primary(
        label: l10n.guideContinue,
        trailingIcon: AtchaIcons.forward,
        onPressed: () => context.push(Routes.guideSession(active)),
      );
    } else if (!connected) {
      bottom = AtchaButton.primary(
        label: l10n.gameInviteAction,
        icon: AtchaIcons.send,
        onPressed: () => context.push(Routes.connect),
      );
    } else {
      bottom = AtchaButton.primary(
        label: l10n.guideStart,
        trailingIcon: AtchaIcons.forward,
        loading: _starting,
        haptic: AtchaHaptic.light,
        onPressed: full == null ? null : _start,
      );
    }

    return AtchaPage(
      backdropTint: colors.rose,
      notice: failure?.message(l10n),
      bottom: bottom,
      children: [
        ClipRRect(
          borderRadius: AtchaRadius.xlAll,
          child: GuideArt(widget.guideId, category, art, maxHeight: 168),
        ).atchaEntrance(),
        const SizedBox(height: AtchaSpace.xl),
        Center(
          child: Eyebrow(
            guideCategoryLabel(l10n, category),
            color: colors.rose,
          ),
        ),
        const SizedBox(height: AtchaSpace.md),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: type.display.copyWith(color: colors.textPrimary),
            // Full column width; at large text it eases back so no word
            // breaks inside itself.
            textScaler: AtchaType.wordSafeDisplayScaler(
              context,
              text: title,
              style: type.display,
              maxWidth:
                  MediaQuery.sizeOf(context).width - AtchaSpace.gutter * 2,
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.sm),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: type.callout.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AtchaSpace.lg),
        // How long, how many steps, where you are: the same slots as on
        // every card.
        JourneyMeta(
          minutes: minutes,
          steps: stepCount,
          progress: active == null
              ? null
              : progressById[widget.guideId] ??
                    const JourneyProgress(done: 0, total: 0),
          done: active == null && (summary?.completedCount ?? 0) > 0,
          locked: isLocked,
          center: true,
          wide: true,
          showBar: true,
        ),
        const SizedBox(height: AtchaSpace.xl),
        PaperCard(
          child: Builder(
            builder: (context) => Text(
              intro,
              style: context.type.quote.copyWith(color: context.ink),
            ),
          ),
        ),
        const SizedBox(height: AtchaSpace.xl),
        GuideHowItWorks(
          answers: full == null
              ? (summary?.answerCount ?? 0)
              : full.steps.whereType<AnswerStep>().length,
          together: full?.steps.whereType<TogetherStep>().length ?? 0,
          minutes: minutes,
        ),
        if (isLocked) ...[
          const SizedBox(height: AtchaSpace.xl),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const LockBadge(size: 32),
              const SizedBox(width: AtchaSpace.md),
              Expanded(
                child: Text(
                  l10n.guideLockedNote,
                  style: type.subhead.copyWith(color: colors.textSecondary),
                ),
              ),
            ],
          ),
        ],
        if (full != null && full.steps.isNotEmpty) ...[
          const SizedBox(height: atchaSectionGap),
          SectionHeader(title: l10n.guideStepsTitle),
          const SizedBox(height: AtchaSpace.md),
          _StepsPreview(steps: full.steps),
        ],
      ],
    );
  }
}

/// "Nasıl yapılıyor?": who does what, how long, and what completes the
/// guide — read off the steps themselves, so every guide (old and new)
/// says it the same clear way.
class GuideHowItWorks extends StatelessWidget {
  const GuideHowItWorks({
    super.key,
    required this.answers,
    required this.together,
    required this.minutes,
  });

  final int answers;
  final int together;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    Widget line(IconData icon, String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AtchaSpace.xs + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(
              icon,
              size: AtchaIcons.scaled(context, 18),
              color: colors.rose,
            ),
          ),
          const SizedBox(width: AtchaSpace.md),
          Expanded(
            child: Text(
              text,
              style: type.subhead.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AtchaSpace.lg,
        AtchaSpace.md,
        AtchaSpace.lg,
        AtchaSpace.md,
      ),
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        color: colors.surfaceElevated.withValues(alpha: 0.5),
        border: Border.all(color: colors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.guideHowTitle,
              style: type.headline.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(height: AtchaSpace.xs),
          Text(
            l10n.guideHowIntro,
            style: type.subhead.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AtchaSpace.xs),
          if (answers > 0)
            line(AtchaIcons.stepAnswer, l10n.guideHowAnswers(answers)),
          if (together > 0)
            line(AtchaIcons.stepTogether, l10n.guideHowTogether(together)),
          if (minutes > 0) line(AtchaIcons.timer, l10n.guideHowTime(minutes)),
          line(AtchaIcons.success, l10n.guideHowDone),
        ],
      ),
    );
  }
}

/// The steps as a quiet timeline: one glyph per kind, its label and title.
/// Answer prompts are not shown before you start.
class _StepsPreview extends StatelessWidget {
  const _StepsPreview({required this.steps});

  final List<GuideStep> steps;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final type = context.type;
    final colors = context.colors;
    return Column(
      children: [
        for (final (i, step) in steps.indexed)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 40,
                  child: Column(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: step is AnswerStep
                              ? colors.rose.withValues(alpha: 0.16)
                              : colors.glassHighlight,
                          border: Border.all(
                            color: step is AnswerStep
                                ? colors.rose.withValues(alpha: 0.5)
                                : colors.glassBorder,
                          ),
                        ),
                        child: Icon(
                          stepIcon(step),
                          size: 18,
                          color: step is AnswerStep
                              ? colors.rose
                              : colors.textSecondary,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: Container(
                            width: 1,
                            color: colors.borderSubtle,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: AtchaSpace.md),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AtchaSpace.sm,
                      bottom: AtchaSpace.lg,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stepKindLabel(l10n, step),
                          style: type.subhead.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (step.title case final t?) ...[
                          const SizedBox(height: AtchaSpace.xxs),
                          Text(
                            localized(context, t),
                            style: type.footnote.copyWith(
                              color: colors.textTertiary,
                            ),
                          ),
                        ] else if (step is AnswerStep) ...[
                          const SizedBox(height: AtchaSpace.xxs),
                          Text(
                            l10n.guideStepAnswerHint,
                            style: type.footnote.copyWith(
                              color: colors.textTertiary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

IconData stepIcon(GuideStep step) => switch (step) {
  ReadStep() => AtchaIcons.stepRead,
  TogetherStep() => AtchaIcons.stepTogether,
  AnswerStep() => AtchaIcons.stepAnswer,
};

String stepKindLabel(AppLocalizations l10n, GuideStep step) => switch (step) {
  ReadStep() => l10n.guideStepRead,
  TogetherStep() => l10n.guideStepTogether,
  AnswerStep() => l10n.guideStepAnswer,
};

/// Not openable: flirty without both opting in, gone, or a load failure.
class _ErrorPage extends ConsumerWidget {
  const _ErrorPage({required this.failure, required this.guideId});

  final AppFailure failure;
  final String guideId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return AtchaPage(
      children: [
        const SizedBox(height: AtchaSpace.x2l),
        switch (failure) {
          BackendFailure(code: BackendCode.toneNotEnabled) => EmptyState(
            art: const AtchaArt(AtchaArtwork.conversation, width: 120),
            title: l10n.guideToneTitle,
            message: l10n.guideToneMessage,
            actionLabel: l10n.guideToneAction,
            onAction: () => context.push(Routes.settings),
          ),
          BackendFailure(code: BackendCode.notFound) => EmptyState(
            title: l10n.guideNotFoundTitle,
            motif: AtchaStateKind.missing,
            message: l10n.sessionNotFoundBody,
            actionLabel: l10n.guideBackToGuides,
            onAction: () => context.go(Routes.guides),
          ),
          _ => ErrorState(
            title: l10n.guideLoadErrorTitle,
            message: failure.message(l10n),
            onRetry: () => ref
              ..invalidate(guideCatalogProvider)
              ..invalidate(guideProvider(guideId)),
          ),
        },
      ],
    );
  }
}

class _IntroSkeleton extends StatelessWidget {
  const _IntroSkeleton();

  @override
  Widget build(BuildContext context) {
    return Skeleton(
      child: Column(
        children: [
          const SkeletonBox(
            width: 150,
            height: 150,
            radius: AtchaRadius.pillAll,
          ),
          const SizedBox(height: AtchaSpace.xl),
          const SkeletonBox(width: 220, height: 34),
          const SizedBox(height: AtchaSpace.x2l),
          const SkeletonBox(height: 160, radius: AtchaRadius.lgAll),
          const SizedBox(height: AtchaSpace.x2l),
          SkeletonBox.lines(4),
        ],
      ),
    );
  }
}
