import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import '../../domain/review_reveal.dart';
import 'stage_env.dart';

String _groupLabel(BuildContext context, RevealGroup g) {
  final l10n = context.l10n;
  return switch (g) {
    RevealGroup.word => l10n.monthlyGroupWord,
    RevealGroup.appreciation => l10n.monthlyGroupAppreciation,
    RevealGroup.moment => l10n.monthlyGroupMoment,
    RevealGroup.positions => l10n.monthlyGroupPositions,
    RevealGroup.stress => l10n.monthlyGroupStress,
    RevealGroup.other => l10n.monthlyGroupOther,
  };
}

/// The answers, opened: warm first (the word, what was noticed, the best
/// moment), then the hearts and choices as two places to stand, then what
/// weighed on you. Two vantage points, never a verdict: no number, no
/// difference score, no colour for better or worse.
class RevealSections extends StatelessWidget {
  const RevealSections({
    super.key,
    required this.sections,
    required this.env,
    this.entrance = false,
  });

  final List<RevealSection> sections;
  final StageEnv env;

  /// Play the staggered entrance (the first time the answers open).
  final bool entrance;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var index = 0;
    for (final s in sections) {
      children
        ..add(const SizedBox(height: AtchaSpace.x2l))
        ..add(
          Eyebrow(
            _groupLabel(context, s.group),
            color: context.colors.textSecondary,
          ),
        )
        ..add(const SizedBox(height: AtchaSpace.md));
      for (final (i, e) in s.entries.indexed) {
        if (i > 0) children.add(const SizedBox(height: AtchaSpace.xl));
        Widget w = switch (s.group) {
          RevealGroup.positions => PositionBlock(entry: e, env: env),
          RevealGroup.word => AnswerPapers(entry: e, env: env, word: true),
          _ => AnswerPapers(entry: e, env: env),
        };
        if (entrance) w = w.atchaEntrance(index: index);
        index++;
        children.add(w);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
  }
}

/// Two answers as two papers, the same size, the same weight, a little
/// off true like papers laid down by hand.
class AnswerPapers extends StatelessWidget {
  const AnswerPapers({
    super.key,
    required this.entry,
    required this.env,
    this.word = false,
  });

  final RevealEntry entry;
  final StageEnv env;
  final bool word;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget paper({required bool mine, required double tilt}) {
      final a = mine ? entry.mine : entry.theirs;
      final name = mine
          ? l10n.monthlyYou
          : env.partnerOr(l10n.partnerFallbackName);
      return Padding(
        padding: EdgeInsets.only(
          left: mine ? 0 : AtchaSpace.x2l,
          right: mine ? AtchaSpace.x2l : 0,
        ),
        child: PaperCard(
          key: ValueKey('reveal-${entry.item.key}-${mine ? 'me' : 'they'}'),
          tilt: tilt,
          padding: const EdgeInsets.all(AtchaSpace.lg),
          child: Builder(
            builder: (context) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    env.avatar(mine: mine, size: 26),
                    const SizedBox(width: AtchaSpace.sm),
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.type.subhead.copyWith(
                          color: context.inkSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  a.body ?? '',
                  style: word
                      ? context.type.moment.copyWith(
                          color: context.ink,
                          fontStyle: FontStyle.italic,
                        )
                      : context.type.questionCompact.copyWith(
                          color: context.ink,
                        ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!word)
          Padding(
            padding: const EdgeInsets.only(bottom: AtchaSpace.md),
            child: Text(
              entry.item.shortPrompt,
              style: context.type.callout.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
        paper(mine: true, tilt: -0.008),
        const SizedBox(height: AtchaSpace.md),
        paper(mine: false, tilt: 0.008),
      ],
    );
  }
}

/// A heart or a choice, with both of you on it.
class PositionBlock extends StatelessWidget {
  const PositionBlock({super.key, required this.entry, required this.env});

  final RevealEntry entry;
  final StageEnv env;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final type = context.type;
    final item = entry.item;
    final myName = l10n.monthlyYou;
    final theirName = env.partnerOr(l10n.partnerFallbackName);
    final caption = switch (entry.vantage) {
      Vantage.near => l10n.monthlyVantageNear,
      Vantage.apart => l10n.monthlyVantageApart,
      null => entry.sameChoice ? l10n.monthlySameChoice : null,
    };
    return Column(
      key: ValueKey('reveal-${item.key}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          item.shortPrompt,
          style: type.callout.copyWith(color: colors.textPrimary),
        ),
        const SizedBox(height: AtchaSpace.md),
        if (item.isHeart)
          HeartTrack(
            mine: entry.mine.heart!,
            theirs: entry.theirs.heart!,
            env: env,
          ),
        if (item.isHeart) const SizedBox(height: AtchaSpace.sm),
        _Standing(
          mine: true,
          name: myName,
          starred: entry.starredByMe,
          env: env,
          text: _standingText(entry.mine, item),
        ),
        const SizedBox(height: AtchaSpace.sm),
        _Standing(
          mine: false,
          name: theirName,
          starred: entry.starredByThem,
          env: env,
          text: _standingText(entry.theirs, item),
        ),
        if (caption != null) ...[
          const SizedBox(height: AtchaSpace.md),
          Text(
            caption,
            style: type.subhead.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (entry.vantage == Vantage.apart) ...[
            const SizedBox(height: AtchaSpace.xxs),
            Text(
              l10n.monthlyVantageHint,
              style: type.footnote.copyWith(color: colors.textSecondary),
            ),
          ],
        ],
      ],
    );
  }

  static String _standingText(ReviewAnswer a, ReviewItem item) {
    if (item.isHeart) return heartWords[(a.heart ?? 1) - 1];
    final i = a.choice ?? 0;
    return i >= 0 && i < item.options.length ? item.options[i] : '';
  }
}

class _Standing extends StatelessWidget {
  const _Standing({
    required this.mine,
    required this.name,
    required this.text,
    required this.env,
    required this.starred,
  });

  final bool mine;
  final String name;
  final String text;
  final StageEnv env;
  final bool starred;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return Semantics(
      container: true,
      label: [
        '$name: $text',
        if (starred) context.l10n.monthlyStarredBy(name),
      ].join('. '),
      child: ExcludeSemantics(
        child: Row(
          children: [
            env.avatar(mine: mine, gap: colors.backgroundPrimary),
            const SizedBox(width: AtchaSpace.md),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$name  ',
                      style: type.footnote.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    TextSpan(
                      text: text,
                      style: type.bodyStrong.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (starred) ...[
              const SizedBox(width: AtchaSpace.sm),
              Icon(
                AtchaIcons.starFill,
                size: AtchaIcons.scaled(context, 16),
                color: colors.rose,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Five stops on a line and the two of you standing on it: a dotted bridge
/// when you are two or more stops apart, nothing drawn when close. No
/// numbers, no colour for better or worse.
class HeartTrack extends StatelessWidget {
  const HeartTrack({
    super.key,
    required this.mine,
    required this.theirs,
    required this.env,
  });

  final int mine;
  final int theirs;
  final StageEnv env;

  static const double _marker = 30;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox(
      height: _marker + 6,
      child: LayoutBuilder(
        builder: (context, box) {
          const pad = _marker / 2 + 4;
          final w = box.maxWidth - 2 * pad;
          double xOf(int heart) => pad + w * (heart - 1) / 4;
          final same = mine == theirs;
          final mineX = xOf(mine) - (same ? _marker * 0.5 : 0);
          final theirX = xOf(theirs) + (same ? _marker * 0.5 : 0);
          const y = (_marker + 6) / 2;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _TrackPainter(
                    pad: pad,
                    y: y,
                    line: colors.textTertiary.withValues(alpha: 0.4),
                    bridge: colors.textSecondary,
                    from: xOf(mine),
                    to: xOf(theirs),
                    apart: (mine - theirs).abs() >= 2,
                  ),
                ),
              ),
              Positioned(
                left: mineX - _marker / 2,
                top: y - _marker / 2,
                child: env.avatar(
                  mine: true,
                  size: _marker,
                  gap: colors.backgroundPrimary,
                ),
              ),
              Positioned(
                left: theirX - _marker / 2,
                top: y - _marker / 2,
                child: env.avatar(
                  mine: false,
                  size: _marker,
                  gap: colors.backgroundPrimary,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TrackPainter extends CustomPainter {
  _TrackPainter({
    required this.pad,
    required this.y,
    required this.line,
    required this.bridge,
    required this.from,
    required this.to,
    required this.apart,
  });

  final double pad;
  final double y;
  final Color line;
  final Color bridge;
  final double from;
  final double to;
  final bool apart;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width - 2 * pad;
    final p = Paint()
      ..color = line
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(pad, y), Offset(pad + w, y), p);
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(Offset(pad + w * i / 4, y), 2.6, Paint()..color = line);
    }
    if (apart) {
      final b = Paint()
        ..color = bridge
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;
      final a = from < to ? from : to;
      final z = from < to ? to : from;
      for (var x = a + 20; x < z - 20; x += 9) {
        canvas.drawLine(Offset(x, y), Offset(x + 3.5, y), b);
      }
    }
  }

  @override
  bool shouldRepaint(_TrackPainter old) =>
      old.from != from ||
      old.to != to ||
      old.apart != apart ||
      old.line != line ||
      old.bridge != bridge;
}
