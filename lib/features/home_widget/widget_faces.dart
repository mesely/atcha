import 'package:flutter/material.dart';

import '../../design/art/art.dart';
import '../../design/design.dart';
import '../us/weekly/weekly_data.dart';
import '../us/weekly/weekly_screen.dart';

/// Logical sizes the faces are drawn at. The native widget picks the face
/// that matches its cells and scales the picture, keeping proportions.
const Size weekWidgetSize = Size(360, 340); // 4x2
const Size weekSquareSize = Size(180, 180); // 2x2
const Size weekStripSize = Size(360, 100); // 4x1
const Size weekMiniSize = Size(180, 90); // 2x1
const Size weekTallSize = Size(96, 196); // 1x2
const Size todayWidgetSize = Size(340, 164); // 4x2
const Size memorySquareSize = Size(170, 170); // 1x1, 2x2
const Size memoryWideSize = Size(360, 176); // 4x2

/// What the week faces share: the week, the days together and your faces.
@immutable
class WeekFaceData {
  const WeekFaceData({
    required this.week,
    required this.days,
    required this.yourName,
    required this.partnerName,
    this.yourImage,
    this.partnerImage,
  });

  final WeekSummary week;

  /// Days together; 0 hides the count.
  final int days;
  final String yourName;
  final String partnerName;
  final ImageProvider? yourImage;
  final ImageProvider? partnerImage;
}

/// The surface every small week face sits on: the world's own tone (deep
/// wine, or cream in the sun), so the art flows into it.
class _WorldCard extends StatelessWidget {
  const _WorldCard({required this.child, this.padding = 12});

  final Widget child;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AtchaRadius.lgAll,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [colors.tones.worldTop, colors.tones.worldBottom],
        ),
        border: Border.all(color: colors.glassBorder),
      ),
      child: Padding(padding: EdgeInsets.all(padding), child: child),
    );
  }
}

Widget _faces(WeekFaceData d, double size) => PairedAvatars(
  yourName: d.yourName,
  partnerName: d.partnerName,
  yourImage: d.yourImage,
  partnerImage: d.partnerImage,
  size: size,
);

Widget _art() => const ClipRRect(
  borderRadius: AtchaRadius.mdAll,
  child: SizedBox.expand(child: WeeklyArt()),
);

/// The day count in the serif numeral with its label below.
class _Days extends StatelessWidget {
  const _Days(
    this.days, {
    this.size = 30,
    this.align = CrossAxisAlignment.center,
  });

  final int days;
  final double size;
  final CrossAxisAlignment align;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align,
      children: [
        Text(
          '$days',
          maxLines: 1,
          style: type.heroNumeral.copyWith(color: context.ink, fontSize: size),
        ),
        Text(
          context.l10n.usDaysTogetherLabel(days),
          maxLines: 2,
          textAlign: align == CrossAxisAlignment.center
              ? TextAlign.center
              : TextAlign.start,
          style: type.caption.copyWith(color: context.inkSecondary),
        ),
      ],
    );
  }
}

/// What the week held, in one quiet line of icons and numbers: only what
/// happened. A week that has not started says so in words, never as three
/// zeros.
class _Counts extends StatelessWidget {
  const _Counts(this.week);

  final WeekSummary week;

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    final items = [
      for (final item in [
        (week.answers, AtchaIcons.quote),
        (week.games, AtchaIcons.play),
        (week.journeys, AtchaIcons.forward),
      ])
        if (item.$1 > 0) item,
    ];
    if (items.isEmpty) {
      return Text(
        context.l10n.rhythmFresh,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: type.caption.copyWith(color: context.inkSecondary),
      );
    }
    return Row(
      mainAxisAlignment: items.length > 1
          ? MainAxisAlignment.spaceBetween
          : MainAxisAlignment.start,
      children: [
        for (final (n, icon) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 13, color: context.inkSecondary),
              const SizedBox(width: 4),
              Text(
                '$n',
                style: type.tabular(type.headline).copyWith(color: context.ink),
              ),
            ],
          ),
      ],
    );
  }
}

/// "Bu hafta biz" on the home screen (4x2): the card Biz shows, on the
/// art's own tone, with your faces and the days together where the arrow
/// sits in the app.
class WeekWidgetFace extends StatelessWidget {
  const WeekWidgetFace(this.data, {super.key});

  final WeekFaceData data;

  @override
  Widget build(BuildContext context) => WeeklyCardFace(
    week: data.week,
    expandArt: true,
    world: true,
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _faces(data, 30),
        if (data.days > 0) ...[
          const SizedBox(width: AtchaSpace.sm),
          _Days(data.days),
        ],
      ],
    ),
  );
}

/// 2x2: your faces and the days on top, the art, the three counts.
class WeekSquareFace extends StatelessWidget {
  const WeekSquareFace(this.data, {super.key});

  final WeekFaceData data;

  @override
  Widget build(BuildContext context) => _WorldCard(
    child: HeroScope(
      inverse: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _faces(data, 24),
              const Spacer(),
              if (data.days > 0)
                _Days(data.days, size: 24, align: CrossAxisAlignment.end),
            ],
          ),
          const SizedBox(height: 8),
          Expanded(child: _art()),
          const SizedBox(height: 8),
          _Counts(data.week),
        ],
      ),
    ),
  );
}

/// 4x1: the art, "Bu hafta biz" and its dates, the counts, the days.
class WeekStripFace extends StatelessWidget {
  const WeekStripFace(this.data, {super.key});

  final WeekFaceData data;

  @override
  Widget build(BuildContext context) => _WorldCard(
    padding: 10,
    child: HeroScope(
      inverse: false,
      child: Builder(
        builder: (c) => Row(
          children: [
            SizedBox(width: 96, child: _art()),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    c.l10n.weeklyOurWeek,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: c.type.headline.copyWith(color: c.ink),
                  ),
                  const SizedBox(height: 6),
                  _Counts(data.week),
                ],
              ),
            ),
            if (data.days > 0) ...[
              const SizedBox(width: 14),
              _Days(data.days, size: 26),
            ],
          ],
        ),
      ),
    ),
  );
}

/// 2x1: the art beside the days together.
class WeekMiniFace extends StatelessWidget {
  const WeekMiniFace(this.data, {super.key});

  final WeekFaceData data;

  @override
  Widget build(BuildContext context) => _WorldCard(
    padding: 8,
    child: HeroScope(
      inverse: false,
      child: Row(
        children: [
          SizedBox(width: 70, child: _art()),
          const SizedBox(width: 10),
          Expanded(
            child: data.days > 0
                ? _Days(data.days, size: 26, align: CrossAxisAlignment.start)
                : _faces(data, 26),
          ),
        ],
      ),
    ),
  );
}

/// 1x2: your faces, the days, and the art below.
class WeekTallFace extends StatelessWidget {
  const WeekTallFace(this.data, {super.key});

  final WeekFaceData data;

  @override
  Widget build(BuildContext context) => _WorldCard(
    padding: 8,
    child: HeroScope(
      inverse: false,
      child: Column(
        children: [
          _faces(data, 20),
          const SizedBox(height: 6),
          if (data.days > 0) _Days(data.days, size: 24),
          const SizedBox(height: 6),
          Expanded(child: _art()),
        ],
      ),
    ),
  );
}

/// One of Today's open things on the home screen, in the colours and art
/// of its card in the app: the question on paper, the quiz and the game on
/// their own tints, the topic's art large on the right. `done` closes the
/// day with the two of you and where to go next, in full.
class TodayWidgetFace extends StatelessWidget {
  const TodayWidgetFace({
    super.key,
    required this.slot,
    required this.label,
    required this.title,
    required this.status,
    required this.art,
    this.subtitle,
    this.index = 0,
    this.count = 1,
  });

  /// `question`, `quiz`, `game`, or `done`.
  final String slot;
  final String label;
  final String title;
  final String? subtitle;
  final String status;
  final AtchaArtwork art;

  /// Which of [count] open things this is (the widget turns through them).
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final done = slot == 'done';
    final (background, ink, accent) = switch (slot) {
      'question' => (
        colors.todayQuestion,
        colors.onPaper,
        colors.todayQuestionAccent,
      ),
      'quiz' => (colors.todayQuiz, colors.textPrimary, colors.textPrimary),
      'game' => (colors.todayGame, colors.textPrimary, colors.textPrimary),
      _ => (colors.backgroundPrimary, colors.textPrimary, colors.rose),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 14),
      decoration: BoxDecoration(
        color: background,
        borderRadius: const BorderRadius.all(Radius.circular(24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Eyebrow(label, color: accent),
                const SizedBox(height: AtchaSpace.sm),
                Text(
                  title,
                  maxLines: subtitle == null && !done ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.title3.copyWith(color: ink),
                ),
                if (subtitle case final s?) ...[
                  const SizedBox(height: AtchaSpace.xs),
                  Text(
                    s,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type.subhead.copyWith(
                      color: ink.withValues(alpha: 0.8),
                    ),
                  ),
                ],
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Flexible(
                      child: Text(
                        status,
                        // The way on to Keşfet is a whole sentence.
                        maxLines: done ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.button.copyWith(
                          fontSize: 13,
                          color: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: AtchaSpace.xs),
                    Icon(AtchaIcons.forward, size: 16, color: accent),
                    if (count > 1) ...[
                      const Spacer(),
                      for (var i = 0; i < count; i++)
                        Container(
                          width: 6,
                          height: 6,
                          margin: const EdgeInsets.only(left: 4, bottom: 5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: accent.withValues(
                              alpha: i == index ? 1 : 0.3,
                            ),
                          ),
                        ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AtchaSpace.md),
          SizedBox(
            width: 112,
            child: Center(child: AtchaArt(art, maxHeight: 112)),
          ),
        ],
      ),
    );
  }
}

/// A memory on the home screen: its cover photo; on a wide widget, with
/// its title, place and day set on a soft shade, as Anılar shows it.
class MemoryWidgetFace extends StatelessWidget {
  const MemoryWidgetFace({
    super.key,
    required this.photo,
    required this.title,
    required this.day,
    this.place,
    this.wide = false,
  });

  final ImageProvider photo;
  final String title;
  final String day;
  final String? place;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    return ClipRRect(
      borderRadius: AtchaRadius.lgAll,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image(image: photo, fit: BoxFit.cover),
          if (wide) ...[
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.35, 1],
                  colors: [colors.photoScrim(0), colors.photoScrim(0.82)],
                ),
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: PhotoScope(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.title3.copyWith(color: colors.onPhoto),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [?place, day].join('  ·  '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.footnote.copyWith(
                        color: colors.onPhoto.withValues(alpha: 0.88),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: AtchaRadius.lgAll,
              border: Border.all(color: colors.glassBorder),
            ),
          ),
        ],
      ),
    );
  }
}
