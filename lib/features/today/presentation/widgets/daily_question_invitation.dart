import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../premium/presentation/widgets/atcha_plus_pill.dart';

/// Editorial anchor from the Today Figma reference (2:54–2:61).
/// Content determines the height; the entire invitation opens the question.
class DailyQuestionInvitation extends StatelessWidget {
  const DailyQuestionInvitation({
    super.key,
    required this.prompt,
    required this.status,
    required this.onPressed,
    this.waiting = false,
    this.complete = false,
    this.locked = false,
    this.ordinal = 1,
    this.unreadCount = 0,
    this.art,
  });

  final String prompt;
  final String status;
  final VoidCallback onPressed;

  /// Your answer is kept and you wait for your partner (no arrow).
  final bool waiting;
  final bool complete;

  /// Closed on the free plan today: the question stays readable (what you
  /// would answer), marked Atcha+, and a tap opens Atcha+.
  final bool locked;
  final int ordinal;
  final int unreadCount;

  /// The question's art: its topic's look for today
  /// ([AtchaArtwork.forToday]); the daily question's own art without one.
  final AtchaArtwork? art;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    // Same family and weight as the round titles below, one step larger:
    // the question leads without a thin display face.
    final title = Text(
      prompt,
      style: context.type.title3.copyWith(color: colors.onPaper),
    );
    return AtchaPressable(
      onPressed: onPressed,
      semanticLabel: locked
          ? context.l10n.todayLockedSemantics(
              '${context.l10n.todayQuestionLabel}. $prompt',
            )
          : [
              context.l10n.todayQuestionLabel,
              prompt,
              status,
              if (unreadCount > 0)
                context.l10n.todayUnreadMessages(unreadCount),
            ].join('. '),
      excludeChildSemantics: true,
      borderRadius: const BorderRadius.all(Radius.circular(24)),
      builder: (context, pressed) => Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        decoration: BoxDecoration(
          color: pressed.highlighted
              ? Color.lerp(colors.todayQuestion, colors.onPaper, 0.04)
              : colors.todayQuestion,
          borderRadius: const BorderRadius.all(Radius.circular(24)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Eyebrow(
                    context.l10n.todayQuestionLabel,
                    color: colors.todayQuestionAccent,
                  ),
                ),
                if (locked) const AtchaPlusPill(onPaper: true, dense: true),
              ],
            ),
            const SizedBox(height: 10),
            if (largeText)
              title
            else
              Row(
                children: [
                  Expanded(child: title),
                  const SizedBox(width: 14),
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: AtchaArt(
                      art ?? AtchaArtwork.dailyQuestion,
                      maxHeight: 64,
                    ),
                  ),
                ],
              ),
            if (unreadCount > 0) ...[
              const SizedBox(height: 6),
              Text(
                context.l10n.todayUnreadMessages(unreadCount),
                style: context.type.footnote.copyWith(
                  color: colors.todayQuestionAccent,
                ),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    locked ? context.l10n.todayLockedStatus : status,
                    style: context.type.button.copyWith(
                      fontSize: 13,
                      color: colors.todayQuestionAccent,
                    ),
                  ),
                ),
                // An answer that is kept is a state, not an invitation: no
                // arrow once there is nothing left to do.
                if (locked || !(waiting || complete)) ...[
                  const SizedBox(width: 12),
                  Icon(
                    locked ? AtchaIcons.lock : AtchaIcons.forward,
                    size: 16,
                    color: colors.todayQuestionAccent,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
