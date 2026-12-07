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
    final (object, hue) = journeyLook(category);
    final tone = at.hue(hue);

    // Where you are (open, done, Atcha+): nothing when there is nothing.
    final meta = JourneyMeta(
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
    );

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
            // Balanced lines: never one word left alone on the last.
            child: _BalancedText(
              subtitle,
              style: AtType.small.copyWith(color: at.ivory2),
            ),
          ),
        ),
        if (meta.visible) ...[const SizedBox(height: 18), meta],
        // The intro on its taped paper, unless it only says the promise
        // again in more words.
        if (!introRepeats(subtitle, intro)) ...[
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
    // Each question has its own name, by its order among the questions; the
    // first says how they are answered, the next ones how they are opened.
    // Every step carries a line under its name, so the rows keep one rhythm.
    var asked = 0;
    final labels = <(String, String?)>[
      for (final step in steps)
        switch (step) {
          AnswerStep() => (
            l10n.guideStepQuestion('${++asked}'),
            step.title == null
                ? (asked == 1 ? l10n.guideStepAnswer : l10n.guideStepAnswerMore)
                : localized(context, step.title!),
          ),
          ReadStep() => (
            stepKindLabel(l10n, step),
            step.title == null
                ? l10n.guideStepReadHint
                : localized(context, step.title!),
          ),
          _ => (
            stepKindLabel(l10n, step),
            step.title == null ? null : localized(context, step.title!),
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
                          if (labels[i].$2 case final t?) ...[
                            const SizedBox(height: 2),
                            Text(
                              t,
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

/// Centred text whose lines are as even as they can be at the same line
/// count (CSS `text-wrap: balance`): the narrowest width that still takes as
/// few lines as the full width, so the last line never holds a lone word.
class _BalancedText extends StatelessWidget {
  const _BalancedText(this.text, {required this.style});

  final String text;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, c) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          textAlign: TextAlign.center,
          textDirection: direction,
          textScaler: scaler,
        );
        int lines(double w) {
          painter.layout(maxWidth: w);
          return painter.computeLineMetrics().length;
        }

        var width = c.maxWidth;
        if (width.isFinite) {
          final target = lines(width);
          if (target > 1) {
            var lo = width / 2;
            var hi = width;
            while (hi - lo > 1) {
              final mid = (lo + hi) / 2;
              if (lines(mid) <= target) {
                hi = mid;
              } else {
                lo = mid;
              }
            }
            width = hi.ceilToDouble();
          }
        }
        painter.dispose();
        return Center(
          child: SizedBox(
            width: width.isFinite ? width : null,
            child: Text(text, textAlign: TextAlign.center, style: style),
          ),
        );
      },
    );
  }
}
