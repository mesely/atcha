import 'package:flutter/material.dart';

import '../../design/art/art.dart';
import '../../design/design.dart';
import '../us/weekly/weekly_data.dart';
import '../us/weekly/weekly_screen.dart';

/// Logical sizes the faces are drawn at. The native widget scales the
/// picture to its cell size and keeps the proportions.
const Size weekWidgetSize = Size(360, 340);
const Size todayWidgetSize = Size(340, 164);

/// "Bu hafta biz" on the home screen: the very card Biz shows, with your
/// faces and the days together where the arrow sits in the app.
class WeekWidgetFace extends StatelessWidget {
  const WeekWidgetFace({
    super.key,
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

  @override
  Widget build(BuildContext context) {
    final type = context.type;
    return WeeklyCardFace(
      week: week,
      expandArt: true,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PairedAvatars(
            yourName: yourName,
            partnerName: partnerName,
            yourImage: yourImage,
            partnerImage: partnerImage,
            size: 30,
          ),
          if (days > 0) ...[
            const SizedBox(width: AtchaSpace.sm),
            Builder(
              builder: (c) => Column(
                children: [
                  Text(
                    '$days',
                    style: type.heroNumeral.copyWith(
                      color: c.ink,
                      fontSize: 30,
                    ),
                  ),
                  Text(
                    c.l10n.usDaysTogetherLabel(days),
                    style: type.caption.copyWith(color: c.inkSecondary),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One of Today's open things on the home screen, in the colours and art
/// of its card in the app: the question on paper, the quiz and the game on
/// their own tints, the topic's art large on the right.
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
                  maxLines: subtitle == null ? 3 : 2,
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
                  children: [
                    Flexible(
                      child: Text(
                        status,
                        maxLines: 1,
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
                          margin: const EdgeInsets.only(left: 4),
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
