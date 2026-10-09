import 'package:flutter/material.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';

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
  });

  final String prompt;
  final String status;
  final VoidCallback onPressed;
  final bool waiting;
  final bool complete;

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
      semanticLabel: '${context.l10n.todayQuestionLabel}. $prompt. $status',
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
                Text(
                  '01',
                  style: context.type.caption.copyWith(
                    color: colors.todayQuestionAccent,
                  ),
                ),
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
                  const SizedBox(
                    width: 64,
                    height: 64,
                    child: AtchaArt(AtchaArtwork.dailyQuestion, maxHeight: 64),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    status,
                    style: context.type.button.copyWith(
                      fontSize: 13,
                      color: colors.todayQuestionAccent,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  AtchaIcons.forward,
                  size: 16,
                  color: colors.todayQuestionAccent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
