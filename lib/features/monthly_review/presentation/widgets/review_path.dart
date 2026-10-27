import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/review_stage.dart';

/// The progress of the review as one continuous path: a thin line with five
/// markers (answers, envelope, opening, talk, seal) that fills toward the next
/// marker as steps are taken. Not a row of checkmarks: during the private
/// steps the line itself advances a step at a time inside the first stretch.
///
/// Motion follows `docs/design/ATCHA_MOTION.md`: the line fills with the
/// functional curve over a standard duration (a crossfade under reduced
/// motion); the caller plays the selection haptic.
class ReviewPath extends StatelessWidget {
  const ReviewPath({
    super.key,
    required this.stage,
    this.step = 0,
    this.steps = 8,
  });

  final ReviewStage stage;

  /// While answering: the zero-based step being answered, and how many there
  /// are.
  final int step;
  final int steps;

  static String chapterLabel(BuildContext context, ReviewChapter chapter) {
    final l10n = context.l10n;
    return switch (chapter) {
      ReviewChapter.answers => l10n.monthlyChapterAnswers,
      ReviewChapter.envelope => l10n.monthlyChapterEnvelope,
      ReviewChapter.opening => l10n.monthlyChapterOpening,
      ReviewChapter.talk => l10n.monthlyChapterTalk,
      ReviewChapter.seal => l10n.monthlyChapterSeal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final motion = context.motion;
    final colors = context.colors;
    final tone = colors.hue(AtchaHue.shared);
    final chapter = chapterOf(stage);
    final label = chapterLabel(context, chapter);
    final progress = pathProgress(stage, step: step, steps: steps);
    final caption = stage == ReviewStage.answering
        ? l10n.monthlyPathStep((step + 1).clamp(1, steps), steps, label)
        : label;
    return Semantics(
      container: true,
      label: l10n.monthlyPathSemantics(caption),
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 24,
              width: double.infinity,
              child: RepaintBoundary(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: progress),
                  duration: motion.durationStandard,
                  curve: motion.curveFunctional,
                  builder: (context, value, _) => CustomPaint(
                    painter: _PathPainter(
                      progress: value,
                      ink: tone.ink,
                      track: colors.textTertiary.withValues(alpha: 0.32),
                      core: colors.backgroundPrimary,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AtchaSpace.xs),
            Text(
              caption,
              style: context.type.caption.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _PathPainter extends CustomPainter {
  _PathPainter({
    required this.progress,
    required this.ink,
    required this.track,
    required this.core,
  });

  final double progress;
  final Color ink;
  final Color track;
  final Color core;

  static const double _inset = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const left = _inset;
    final right = size.width - _inset;
    final span = right - left;
    final line = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(left, y), Offset(right, y), line..color = track);
    if (progress > 0) {
      canvas.drawLine(
        Offset(left, y),
        Offset(left + span * progress.clamp(0.0, 1.0), y),
        line..color = ink,
      );
    }
    const count = 5;
    for (var i = 0; i < count; i++) {
      final t = ReviewChapter.values[i].position;
      final c = Offset(left + span * t, y);
      final reached = progress >= t - 0.0001;
      final isSeal = i == count - 1;
      final r = isSeal ? 8.0 : 5.5;
      if (isSeal) {
        _stamp(canvas, c, r, reached);
        continue;
      }
      canvas.drawCircle(c, r + 2, Paint()..color = core);
      canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = reached ? ink : track,
      );
      if (reached) canvas.drawCircle(c, r - 2.2, Paint()..color = ink);
    }
  }

  /// The last marker is a small scalloped seal: hollow until the path
  /// reaches it, then inked.
  void _stamp(Canvas canvas, Offset c, double r, bool reached) {
    const teeth = 12;
    final path = Path();
    for (var i = 0; i < teeth * 2; i++) {
      final a = math.pi * i / teeth;
      final rr = i.isEven ? r + 1.6 : r - 0.6;
      final p = Offset(c.dx + rr * math.cos(a), c.dy + rr * math.sin(a));
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = core);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round
        ..color = reached ? ink : track,
    );
    if (reached) {
      canvas.drawCircle(c, r - 3.4, Paint()..color = ink);
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.progress != progress ||
      old.ink != ink ||
      old.track != track ||
      old.core != core;
}
