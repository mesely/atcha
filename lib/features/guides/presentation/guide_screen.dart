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
import '../../play/presentation/hub/atolye_looks.dart';
import '../../play/presentation/hub/explore_header.dart';
import '../../play/presentation/hub/paper_bits.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../../session/presentation/session_controller.dart';
import '../data/guides_repository.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'journey_bits.dart';
import 'journey_meta.dart';

/// A guide's intro: its cover on a taped plate with the pair looking over it,
/// its title and promise, the intro text, how long it takes, how it works, a
/// preview of the steps (read / together / answer) and one way in: start,
/// continue, unlock or invite. The server decides what opens
/// (`premium_required`, `tone_not_enabled`).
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
    final at = context.at;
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
      return const AtPage(children: [_IntroSkeleton()]);
    }
    final refusal = error == null ? null : mapError(error);
    if (refusal == const BackendFailure(BackendCode.toneNotEnabled)) {
      return _ErrorPage(failure: refusal!, guideId: widget.guideId);
    }
    final isLocked =
        locked || refusal == const BackendFailure(BackendCode.premiumRequired);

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
    final (object, hue) = journeyLook(category);
    final tone = at.hue(hue);

    final Widget bottom;
    if (isLocked) {
      bottom = AtButton(
        label: l10n.guideUnlock,
        kind: AtButtonKind.hue,
        icon: AtIcons.key,
        onPressed: () => context.push(Routes.premium(source: 'guide')),
      );
    } else if (active != null) {
      bottom = AtButton(
        label: l10n.guideContinue,
        kind: AtButtonKind.canvas,
        onPressed: () => context.push(Routes.guideSession(active)),
      );
    } else if (!connected) {
      bottom = AtButton(
        label: l10n.gameInviteAction,
        kind: AtButtonKind.canvas,
        icon: AtIcons.send,
        onPressed: () => context.push(Routes.connect),
      );
    } else {
      bottom = AtButton(
        label: l10n.guideStart,
        kind: AtButtonKind.canvas,
        onPressed: full == null || _starting ? null : _start,
      );
    }

    return AtPage(
      notice: failure?.message(l10n),
      bottom: bottom,
      children: [
        // The pair's heads rise over the plate's top edge; the room for
        // them is kept clear of everything else.
        const SizedBox(height: 50),
        AtPaper(
          padding: const EdgeInsets.all(10),
          stitched: false,
          tilt: -1.2,
          tapes: [AtTapeSpec(hue, right: 36, top: -11, tilt: 4, width: 80)],
          under: const [AtPeek(size: 84, left: 28, top: -52)],
          over: [
            Positioned(
              right: -10,
              bottom: -16,
              child: AtSticker(tilt: 6, child: AtObject(object, hue)),
            ),
          ],
          child: JourneyCover(
            guideId: widget.guideId,
            category: category,
            art: art,
            height: 170,
            radius: 14,
          ),
        ).atchaEntrance(),
        const SizedBox(height: 28),
        Center(
          child: AtEyebrow(
            guideCategoryLabel(l10n, category),
            color: tone.deep,
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: AtType.h2.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 10),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Text(
              subtitle,
              textAlign: TextAlign.center,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        const SizedBox(height: 18),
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
          hue: hue,
        ),
        const SizedBox(height: 28),
        AtPaper(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
          tapes: [AtTapeSpec(hue, left: 24, top: -11, tilt: -4, width: 72)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AtIcon(AtIcons.quote, size: 22, color: at.ink3),
              const SizedBox(height: 10),
              Text(
                intro,
                style: AtType.lead.copyWith(color: at.ink),
                textScaler: AtchaType.displayScaler(context),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),
        GuideHowItWorks(
          answers: full == null
              ? (summary?.answerCount ?? 0)
              : full.steps.whereType<AnswerStep>().length,
          together: full?.steps.whereType<TogetherStep>().length ?? 0,
          minutes: minutes,
          hue: hue,
        ),
        if (isLocked) ...[
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AtTile(hue: AtHue.saffron, icon: AtIcons.key, size: 40),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  l10n.guideLockedNote,
                  style: AtType.small.copyWith(color: at.ivory2),
                ),
              ),
            ],
          ),
        ],
        if (full != null && full.steps.isNotEmpty) ...[
          ExploreSectionHeader(l10n.guideStepsTitle, top: 34, bottom: 14),
          _StepsPreview(steps: full.steps, hue: hue),
        ],
      ],
    );
  }
}

/// "Nasıl yapılıyor?": who does what, how long, and what completes the
/// guide — read off the steps themselves, so every guide (old and new)
/// says it the same clear way. A line each, on felt, with a dashed rule
/// between.
class GuideHowItWorks extends StatelessWidget {
  const GuideHowItWorks({
    super.key,
    required this.answers,
    required this.together,
    required this.minutes,
    this.hue = AtHue.cini,
  });

  final int answers;
  final int together;
  final int minutes;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final tone = at.hue(hue);
    final lines = <(String, String)>[
      if (answers > 0) (AtIcons.edit, l10n.guideHowAnswers(answers)),
      if (together > 0) (AtIcons.us, l10n.guideHowTogether(together)),
      if (minutes > 0) (AtIcons.hourglass, l10n.guideHowTime(minutes)),
      (AtIcons.check, l10n.guideHowDone),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.guideHowTitle,
            style: AtType.section.copyWith(color: at.ivory),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.guideHowIntro,
          style: AtType.small.copyWith(color: at.ivory2),
        ),
        const SizedBox(height: 14),
        AtFelt(
          radius: 22,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            children: [
              for (final (i, line) in lines.indexed)
                _HowLine(
                  icon: line.$1,
                  text: line.$2,
                  color: tone.deep,
                  last: i == lines.length - 1,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HowLine extends StatelessWidget {
  const _HowLine({
    required this.icon,
    required this.text,
    required this.color,
    required this.last,
  });

  final String icon;
  final String text;
  final Color color;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: AtIcon(icon, size: 22, color: color),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(text, style: AtType.small.copyWith(color: at.ivory)),
          ),
        ],
      ),
    );
    return last
        ? row
        : DashedRuleBelow(color: at.ivory.withValues(alpha: .12), child: row);
  }
}

/// The steps as a quiet timeline: one round tile per kind, its label and
/// title, a dashed thread between. Answer prompts are not shown before you
/// start.
class _StepsPreview extends StatelessWidget {
  const _StepsPreview({required this.steps, required this.hue});

  final List<GuideStep> steps;
  final AtHue hue;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final tone = at.hue(hue);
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
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: step is AnswerStep ? tone.ink : tone.felt,
                        ),
                        child: AtIcon(
                          stepIcon(step),
                          size: 20,
                          color: step is AnswerStep
                              ? const Color(0xFF2B0B17)
                              : tone.deep,
                        ),
                      ),
                      if (i < steps.length - 1)
                        Expanded(
                          child: CustomPaint(
                            size: const Size(2, double.infinity),
                            painter: _ThreadPainter(
                              at.ivory.withValues(alpha: .22),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2, bottom: 22),
                    // A step with a single line still leaves room for the
                    // thread to the next one.
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: i < steps.length - 1 ? 40 : 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            stepKindLabel(l10n, step),
                            style: AtType.rowTitle.copyWith(color: at.ivory),
                          ),
                          if (step.title case final t?) ...[
                            const SizedBox(height: 2),
                            Text(
                              localized(context, t),
                              style: AtType.cap.copyWith(color: at.ivory3),
                            ),
                          ] else if (step is AnswerStep) ...[
                            const SizedBox(height: 2),
                            Text(
                              l10n.guideStepAnswerHint,
                              style: AtType.cap.copyWith(color: at.ivory3),
                            ),
                          ],
                        ],
                      ),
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

/// A dashed vertical thread between two steps.
class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6;
    final x = size.width / 2;
    for (var y = 6.0; y < size.height - 6; y += 8) {
      canvas.drawLine(
        Offset(x, y),
        Offset(x, (y + 5).clamp(0, size.height)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => old.color != color;
}

/// The board's icon of a step by its kind.
String stepIcon(GuideStep step) => switch (step) {
  ReadStep() => AtIcons.book,
  TogetherStep() => AtIcons.us,
  AnswerStep() => AtIcons.edit,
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
    return AtPage(
      children: [
        switch (failure) {
          BackendFailure(code: BackendCode.toneNotEnabled) => JourneyNote(
            title: l10n.guideToneTitle,
            message: l10n.guideToneMessage,
            actionLabel: l10n.guideToneAction,
            love: AtchaLove.earwhisper,
            onAction: () => context.push(Routes.settings),
          ),
          BackendFailure(code: BackendCode.notFound) => JourneyNote(
            title: l10n.guideNotFoundTitle,
            message: l10n.sessionNotFoundBody,
            actionLabel: l10n.guideBackToGuides,
            onAction: () => context.go(Routes.guides),
          ),
          _ => Padding(
            padding: const EdgeInsets.only(top: 32),
            child: ErrorState(
              title: l10n.guideLoadErrorTitle,
              message: failure.message(l10n),
              onRetry: () => ref
                ..invalidate(guideCatalogProvider)
                ..invalidate(guideProvider(guideId)),
            ),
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
    return const Skeleton(
      child: Column(
        children: [
          SizedBox(height: 40),
          SkeletonBox(
            height: 190,
            radius: BorderRadius.all(Radius.circular(22)),
          ),
          SizedBox(height: 28),
          SkeletonBox(width: 220, height: 34),
          SizedBox(height: 32),
          SkeletonBox(
            height: 160,
            radius: BorderRadius.all(Radius.circular(22)),
          ),
          SizedBox(height: 32),
          SkeletonBox(height: 12),
          SizedBox(height: 10),
          SkeletonBox(height: 12),
          SizedBox(height: 10),
          SkeletonBox(width: 180, height: 12),
        ],
      ),
    );
  }
}
