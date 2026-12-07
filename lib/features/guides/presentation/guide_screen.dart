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
import '../../play/presentation/hub/explore_header.dart';
import '../../play/presentation/hub/play_visuals.dart';
import '../../play/presentation/play_format.dart';
import '../../question/domain/activity_item.dart' show AnswerFormat;
import '../../session/presentation/session_controller.dart';
import '../data/guides_repository.dart';
import '../domain/guide.dart';
import 'guide_providers.dart';
import 'journey_bits.dart';

/// A journey's intro: its cover on a taped plate with the pair looking over
/// it, its title and promise, the intro text, the way it goes (a setup, a
/// part you say out loud together, your thoughts on what the other said) and
/// one way in: start, continue or invite. The server decides what opens
/// (`tone_not_enabled`).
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
    final summary = catalog.value?.guide(widget.guideId);
    final guide = catalog.isLoading && summary == null
        ? null
        : ref.watch(guideProvider(widget.guideId));

    final error = guide?.error;
    if (error != null) {
      return _ErrorPage(failure: mapError(error), guideId: widget.guideId);
    }
    final full = guide?.value;
    if (summary == null && full == null) {
      return const AtPage(children: [_IntroSkeleton()]);
    }

    final connected = ref.watch(sessionProvider).value?.isConnected ?? false;
    final title = localized(context, full?.title ?? summary!.title);
    final subtitle = curlyQuotes(
      localized(context, full?.subtitle ?? summary!.subtitle),
    );
    final intro = curlyQuotes(
      localized(context, full?.intro ?? summary!.intro),
    );
    final category = full?.category ?? summary!.category;
    final art = full?.art ?? summary!.art;
    final active = summary?.activeSessionId;
    final failure = _failure;
    final (object, hue) = journeyObject(category, art);
    final tone = at.hue(hue);

    final Widget bottom;
    if (active != null) {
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
      // The steps scroll under a short fade of the canvas, never flush
      // against the button.
      bottom: _Scrimmed(child: bottom),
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
            // Balanced lines: never one word left alone on the last.
            child: BalancedText(
              subtitle,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        // The intro on its taped paper, unless it only says the promise
        // again in more words.
        if (!introRepeats(subtitle, intro)) ...[
          const SizedBox(height: 24),
          AtPaper(
            tapes: [AtTapeSpec(hue, left: 24, top: -11, tilt: -4, width: 72)],
            child: Text(
              intro,
              style: AtType.lead.copyWith(
                color: at.ink,
                fontSize: 18,
                height: 25 / 18,
              ),
              textScaler: AtchaType.displayScaler(context),
            ),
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

/// Whether a journey's [intro] mostly says its [subtitle] again: at least
/// four of the subtitle's words, and three in four of them, are in it (by
/// their first letters, so "söz" finds "sözü"; little words don't count).
/// Then the intro's paper would only repeat the promise above it.
bool introRepeats(String subtitle, String intro) {
  Set<String> stems(String text) => {
    for (final w
        in text
            .replaceAll('İ', 'i')
            .replaceAll('I', 'ı')
            .toLowerCase()
            .split(RegExp('[^a-zçğıöşü]+')))
      if (w.length >= 3 && !_littleWords.contains(w))
        w.length > 4 ? w.substring(0, 4) : w,
  };
  final said = stems(subtitle);
  if (said.isEmpty) return false;
  final told = stems(intro);
  final shared = said
      .where((s) => told.any((t) => t.startsWith(s) || s.startsWith(t)))
      .length;
  return shared >= 4 && shared / said.length >= .75;
}

const _littleWords = {
  'bir', 'için', 'ile', 'gibi', 'daha', 'çok', 'olan', 'kadar', 'her', //
  'şey', 'sonra', 'önce', 'biraz', 'ama', 'yerine', 'olarak', 'değil',
  'neler', 'nasıl',
};

/// The pinned action with a short fade of the canvas above it: what scrolls
/// under it dissolves before it meets the button.
class _Scrimmed extends StatelessWidget {
  const _Scrimmed({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // The canvas near the foot of the page (its gradient is almost at its
    // deep end there), so the fade has no edge of its own.
    final at = context.at;
    final canvas = Color.lerp(at.wine2, at.wine0, .9)!;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -24,
          right: -24,
          top: -44,
          height: 44,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    canvas.withValues(alpha: 0),
                    canvas.withValues(alpha: .9),
                  ],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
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
    // The way it goes, never counted: the setup, the part said out loud (by
    // its own title), then your thoughts on what the other said, each named
    // by how it is given; the last one says they open side by side. Every
    // step carries a line under its name, so the rows keep one rhythm.
    final last = steps.lastIndexWhere((s) => s is AnswerStep);
    String? titleOf(GuideStep step) =>
        step.title == null ? null : localized(context, step.title!);
    final labels = <(String, String)>[
      for (final (i, step) in steps.indexed)
        switch (step) {
          ReadStep() => (
            l10n.guideStepRead,
            titleOf(step) ?? l10n.guideStepReadHint,
          ),
          TogetherStep() => (
            titleOf(step) ?? l10n.guideStepTogether,
            l10n.guideStepTogetherHint,
          ),
          AnswerStep() => (
            titleOf(step) ?? answerStepLabel(l10n, step),
            i == last ? l10n.guideStepAnswerMore : l10n.guideStepAnswerHint,
          ),
        },
    ];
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
                        // One colour for every step: the icon tells them
                        // apart.
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: tone.felt,
                        ),
                        child: AtIcon(
                          stepIcon(step),
                          size: 20,
                          color: tone.deep,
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
                            labels[i].$1,
                            style: AtType.rowTitle.copyWith(color: at.ivory),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            labels[i].$2,
                            style: AtType.cap.copyWith(color: at.ivory3),
                          ),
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

/// The board's icon of a step: by its kind, an answer by how it is given.
String stepIcon(GuideStep step) => switch (step) {
  ReadStep() => AtIcons.book,
  TogetherStep() => AtIcons.talk,
  AnswerStep(hearts: true) => AtIcons.heart,
  AnswerStep(format: AnswerFormat.text) => AtIcons.edit,
  AnswerStep(format: AnswerFormat.scale) => AtIcons.star,
  AnswerStep() => AtIcons.check,
};

/// An answer step's name in the intro: how it is given.
String answerStepLabel(AppLocalizations l10n, AnswerStep step) =>
    switch (step) {
      AnswerStep(hearts: true) => l10n.guideStepAnswerHearts,
      AnswerStep(format: AnswerFormat.text) => l10n.guideStepAnswerText,
      AnswerStep(format: AnswerFormat.scale) => l10n.guideStepAnswerScale,
      AnswerStep() => l10n.guideStepAnswerPick,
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
            actionLabel: l10n.guideLeave,
            onAction: () => leaveJourney(context),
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
