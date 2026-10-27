import 'package:flutter/material.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/design.dart';
import '../../domain/review_accent.dart';
import '../../domain/review_items.dart';
import '../../domain/review_models.dart';
import '../../domain/review_reveal.dart';
import '../../domain/tr_month.dart';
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
    required this.month,
    this.entrance = false,
  });

  final List<RevealSection> sections;
  final StageEnv env;

  /// The month that was looked back on (the word's question names it).
  final DateTime month;

  /// Play the staggered entrance (the first time the answers open).
  final bool entrance;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    var index = 0;
    for (final (s, section) in sections.indexed) {
      if (s > 0) children.add(const SizedBox(height: 32));
      children
        ..add(AtEyebrow(_groupLabel(context, section.group)))
        ..add(const SizedBox(height: 6));
      for (final (i, e) in section.entries.indexed) {
        if (i > 0) children.add(const SizedBox(height: 28));
        Widget w = switch (section.group) {
          RevealGroup.positions => PositionBlock(entry: e, env: env),
          RevealGroup.word => WordPapers(entry: e, env: env, month: month),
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

/// One answer on a taped, slightly turned paper: a face and a name, then
/// the words. Hand-placed, like a note laid on a table.
class _Slip extends StatelessWidget {
  const _Slip({
    super.key,
    required this.env,
    required this.mine,
    required this.text,
    required this.tilt,
    required this.tape,
    required this.style,
  });

  final StageEnv env;
  final bool mine;
  final String text;
  final double tilt;
  final AtHue tape;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final l10n = context.l10n;
    final name = mine
        ? (env.myName.trim().isEmpty ? l10n.monthlyYou : env.myName)
        : env.partnerOr(l10n.partnerFallbackName);
    return AtPaper(
      tilt: tilt,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      tapes: [AtTapeSpec(tape, left: 20, top: -11, width: 64)],
      semanticLabel: '$name: $text',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              env.disc(mine: mine, size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AtType.rowTitle.copyWith(fontSize: 13, color: at.ink),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(text, style: style.copyWith(color: at.ink)),
        ],
      ),
    );
  }
}

/// The two single words: the board's opened envelope. Two taped papers, the
/// first to the left, the second to the right, and a line under them.
class WordPapers extends StatelessWidget {
  const WordPapers({
    super.key,
    required this.entry,
    required this.env,
    required this.month,
  });

  final RevealEntry entry;
  final StageEnv env;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final mine = entry.mine.body?.trim() ?? '';
    final theirs = entry.theirs.body?.trim() ?? '';
    final same = mine.isNotEmpty && trLowerEq(mine, theirs);
    final word = AtType.h3.copyWith(
      fontStyle: FontStyle.italic,
      fontSize: 34,
      height: 38 / 34,
    );
    return Column(
      key: ValueKey('reveal-${entry.item.key}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            atRich(
              l10n.monthlyWordTitle(TrMonth.of1(month.month).acc),
              AtType.h3.copyWith(
                color: at.ivory,
                fontSize: 22,
                height: 28 / 22,
              ),
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 26),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: .766,
          child: _Slip(
            key: ValueKey('reveal-${entry.item.key}-me'),
            env: env,
            mine: true,
            text: mine,
            tilt: -2,
            tape: AtHue.rose,
            style: word,
          ),
        ),
        const SizedBox(height: 18),
        FractionallySizedBox(
          alignment: Alignment.centerRight,
          widthFactor: .766,
          child: _Slip(
            key: ValueKey('reveal-${entry.item.key}-they'),
            env: env,
            mine: false,
            text: theirs,
            tilt: 1.6,
            tape: AtHue.cini,
            style: word,
          ),
        ),
        const SizedBox(height: 24),
        AtPaper(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              const AtObject('star', AtHue.saffron, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Text.rich(
                  atRich(
                    same ? l10n.monthlyRevealSame : l10n.monthlyRevealStar,
                    AtType.h3.copyWith(
                      color: at.ink,
                      fontSize: 18,
                      height: 22 / 18,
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

  /// Two words the same, the Turkish way (İ and I are not the same letter
  /// as i and ı).
  static bool trLowerEq(String a, String b) =>
      trLower(a.trim()) == trLower(b.trim());
}

/// Two answers as two papers, the same weight, a little off true like papers
/// laid down by hand.
class AnswerPapers extends StatelessWidget {
  const AnswerPapers({super.key, required this.entry, required this.env});

  final RevealEntry entry;
  final StageEnv env;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final style = AtType.lead.copyWith(fontSize: 18, height: 25 / 18);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text.rich(
            atRich(
              markedShortPrompt(entry.item),
              AtType.h3.copyWith(
                color: at.ivory,
                fontSize: 22,
                height: 28 / 22,
              ),
            ),
            textScaler: AtchaType.displayScaler(context),
          ),
        ),
        const SizedBox(height: 26),
        FractionallySizedBox(
          alignment: Alignment.centerLeft,
          widthFactor: .9,
          child: _Slip(
            key: ValueKey('reveal-${entry.item.key}-me'),
            env: env,
            mine: true,
            text: entry.mine.body ?? '',
            tilt: -1.2,
            tape: AtHue.rose,
            style: style,
          ),
        ),
        const SizedBox(height: 18),
        FractionallySizedBox(
          alignment: Alignment.centerRight,
          widthFactor: .9,
          child: _Slip(
            key: ValueKey('reveal-${entry.item.key}-they'),
            env: env,
            mine: false,
            text: entry.theirs.body ?? '',
            tilt: 1.2,
            tape: AtHue.cini,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// A heart or a choice, with both of you on it, on one paper.
class PositionBlock extends StatelessWidget {
  const PositionBlock({super.key, required this.entry, required this.env});

  final RevealEntry entry;
  final StageEnv env;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final item = entry.item;
    final myName = env.myName.trim().isEmpty ? l10n.monthlyYou : env.myName;
    final theirName = env.partnerOr(l10n.partnerFallbackName);
    final caption = switch (entry.vantage) {
      Vantage.near => l10n.monthlyVantageNear,
      Vantage.apart => l10n.monthlyVantageApart,
      null => entry.sameChoice ? l10n.monthlySameChoice : null,
    };
    return AtPaper(
      key: ValueKey('reveal-${item.key}'),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text.rich(
            atRich(
              markedShortPrompt(item),
              AtType.h3.copyWith(color: at.ink, fontSize: 19, height: 25 / 19),
            ),
          ),
          const SizedBox(height: 14),
          if (item.isHeart) ...[
            HeartTrack(
              mine: entry.mine.heart!,
              theirs: entry.theirs.heart!,
              env: env,
            ),
            const SizedBox(height: 8),
          ],
          _Standing(
            mine: true,
            name: myName,
            starred: entry.starredByMe,
            env: env,
            text: _standingText(entry.mine, item),
          ),
          const SizedBox(height: 8),
          _Standing(
            mine: false,
            name: theirName,
            starred: entry.starredByThem,
            env: env,
            text: _standingText(entry.theirs, item),
          ),
          if (caption != null) ...[
            const SizedBox(height: 14),
            Text(
              caption,
              style: AtType.rowTitle.copyWith(fontSize: 14, color: at.ink),
            ),
            if (entry.vantage == Vantage.apart) ...[
              const SizedBox(height: 2),
              Text(
                l10n.monthlyVantageHint,
                style: AtType.cap.copyWith(color: at.ink2),
              ),
            ],
          ],
        ],
      ),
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
    final at = context.at;
    return Semantics(
      container: true,
      label: [
        '$name: $text',
        if (starred) context.l10n.monthlyStarredBy(name),
      ].join('. '),
      child: ExcludeSemantics(
        child: Row(
          children: [
            env.disc(mine: mine, size: 28, onPaper: true),
            const SizedBox(width: 12),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$name  ',
                      style: AtType.cap.copyWith(color: at.ink2),
                    ),
                    TextSpan(
                      text: text,
                      style: AtType.rowTitle.copyWith(
                        fontSize: 14,
                        color: at.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (starred) ...[
              const SizedBox(width: 8),
              AtIcon(AtIcons.star, size: 16, color: at.hue(AtHue.saffron).deep),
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
    final at = context.at;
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
                    line: at.ink3.withValues(alpha: 0.6),
                    bridge: at.ink2,
                    from: xOf(mine),
                    to: xOf(theirs),
                    apart: (mine - theirs).abs() >= 2,
                  ),
                ),
              ),
              Positioned(
                left: mineX - _marker / 2,
                top: y - _marker / 2,
                child: env.disc(mine: true, onPaper: true),
              ),
              Positioned(
                left: theirX - _marker / 2,
                top: y - _marker / 2,
                child: env.disc(mine: false, onPaper: true),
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
