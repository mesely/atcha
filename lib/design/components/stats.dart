import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../icons.dart';
import '../theme.dart';
import '../tokens.dart';
import '../typography.dart';
import 'surfaces.dart';

/// How large a [StatNumber] is.
enum StatSize {
  /// 32 pt: a row of stats.
  medium,

  /// 48 pt: one stat leading a section.
  large,

  /// The moment numeral (Fraunces, 112 pt): the days-together count only.
  hero,
}

/// A big numeral over a small label: `812 · gün birlikte`. Tabular figures,
/// so changing numbers don't jitter. Paper-aware.
class StatNumber extends StatelessWidget {
  const StatNumber({
    super.key,
    required this.value,
    required this.label,
    this.size = StatSize.medium,
    this.icon,
    this.color,
    this.align = CrossAxisAlignment.start,
  });

  /// The one hero count on a screen (Biz: days together).
  const StatNumber.hero({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.color,
    this.align = CrossAxisAlignment.start,
  }) : size = StatSize.hero;

  /// Pre-formatted number (`1.236`, `8/10`).
  final String value;
  final String label;
  final StatSize size;

  /// A small glyph before the label.
  final IconData? icon;

  /// The numeral's color (defaults to the surface ink; champagne for a
  /// celebration, a family world's ink in a game).
  final Color? color;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final style = switch (size) {
      StatSize.medium => type.number,
      StatSize.large => type.numeral,
      StatSize.hero => type.heroNumeral,
    };
    final scaler = size == StatSize.hero
        ? AtchaType.heroNumeralScaler(context)
        : AtchaType.displayScaler(context);
    final labelStyle = (size == StatSize.medium ? type.footnote : type.subhead)
        .copyWith(color: context.inkSecondary);
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: align,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            textScaler: scaler,
            style: type
                .tabular(style)
                .copyWith(
                  color: color ?? context.ink,
                  fontFamily: style.fontFamily,
                ),
          ),
          SizedBox(height: size == StatSize.hero ? 0 : AtchaSpace.xxs),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: AtchaIcons.scaled(context, 14),
                  color: context.inkTertiary,
                ),
                const SizedBox(width: AtchaSpace.xs + 2),
              ],
              Flexible(child: Text(label, style: labelStyle)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Round progress as two orbits: your arc (ivory, outer) and your
/// partner's (rose, inner), each filling as you go through a game round.
/// [center] sits in the middle (a count, an icon). Animates to new values.
class ProgressOrbit extends StatelessWidget {
  const ProgressOrbit({
    super.key,
    required this.progress,
    this.partnerProgress,
    this.size = 64,
    this.center,
    this.color,
    this.partnerColor,
    this.semanticLabel,
  });

  /// Your progress, 0–1.
  final double progress;

  /// Your partner's progress, 0–1; null draws a single orbit.
  final double? partnerProgress;
  final double size;
  final Widget? center;
  final Color? color;
  final Color? partnerColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final motion = context.motion;
    final you = color ?? context.ink;
    final partner =
        partnerColor ?? (context.onPaper ? colors.roseDeep : colors.rose);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: Offset(progress, partnerProgress ?? 0)),
        duration: motion.slower,
        curve: motion.curve,
        builder: (context, v, child) => CustomPaint(
          size: Size.square(size),
          painter: _OrbitPainter(
            you: v.dx.clamp(0, 1),
            partner: partnerProgress == null ? null : v.dy.clamp(0, 1),
            youColor: you,
            partnerColor: partner,
            track: context.ink.withValues(alpha: 0.12),
            stroke: math.max(3, size * 0.06),
          ),
          child: child,
        ),
        child: SizedBox.square(
          dimension: size,
          child: center == null ? null : Center(child: center),
        ),
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  const _OrbitPainter({
    required this.you,
    required this.partner,
    required this.youColor,
    required this.partnerColor,
    required this.track,
    required this.stroke,
  });

  final double you;
  final double? partner;
  final Color youColor;
  final Color partnerColor;
  final Color track;
  final double stroke;

  void _ring(Canvas canvas, Offset c, double r, double value, Color color) {
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..color = track,
    );
    if (value <= 0) return;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * value,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final outer = (size.shortestSide - stroke) / 2;
    _ring(canvas, c, outer, you, youColor);
    if (partner != null) {
      _ring(canvas, c, outer - stroke * 1.9, partner!, partnerColor);
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) =>
      old.you != you ||
      old.partner != partner ||
      old.youColor != youColor ||
      old.partnerColor != partnerColor ||
      old.track != track;
}

/// A slim, rounded progress bar. Animates to new values.
class AtchaProgressBar extends StatelessWidget {
  const AtchaProgressBar({
    super.key,
    required this.value,
    this.color,
    this.height = 4,
    this.semanticLabel,
  });

  /// 0–1.
  final double value;
  final Color? color;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final ink = color ?? context.ink;
    return Semantics(
      label: semanticLabel,
      value: '${(value.clamp(0, 1) * 100).round()}%',
      child: ClipRRect(
        borderRadius: AtchaRadius.pillAll,
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: context.ink.withValues(alpha: 0.12)),
              TweenAnimationBuilder<double>(
                tween: Tween(end: value.clamp(0, 1)),
                duration: context.motion.slower,
                curve: context.motion.curve,
                builder: (context, v, _) => FractionallySizedBox(
                  alignment: AlignmentDirectional.centerStart,
                  widthFactor: v,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: AtchaRadius.pillAll,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
