import 'package:flutter/material.dart';

import '../../../../design/design.dart';
import '../../../question/presentation/widgets/answer_frame.dart';

/// All three done: the day closes on a conversation (`bugun-done`). A paper
/// with the day's question and three ways to begin talking about it; a tap
/// on a chip puts that line into the question's conversation and opens it,
/// a tap on the paper opens the conversation as it is.
class TodayClosurePaper extends StatelessWidget {
  const TodayClosurePaper({
    super.key,
    required this.prompt,
    required this.onOpen,
    required this.onStarter,
  });

  final String prompt;
  final VoidCallback onOpen;
  final ValueChanged<String> onStarter;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final starters = [
      l10n.revealStarterWhy,
      l10n.microDidntKnow,
      l10n.todayStarterRemind,
    ];
    return LayoutBuilder(
      builder: (context, c) => AtPaper(
        key: const ValueKey('today-closure'),
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
        tapes: const [AtTapeSpec(AtHue.saffron, left: 26)],
        onPressed: onOpen,
        semanticLabel: l10n.todayOpenConversation,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AtEyebrow(l10n.todayStartersEyebrow, onPaper: true),
            const SizedBox(height: 10),
            QuestionText(
              prompt,
              size: 23,
              line: 29,
              color: at.ink,
              maxWidth: c.maxWidth - 44,
            ),
            const SizedBox(height: 14),
            // 30 pt chips in 36 pt targets: the board's two rows, a hand's
            // breadth apart.
            Wrap(
              spacing: 6,
              runSpacing: 2,
              children: [
                for (final s in starters)
                  TodayStarterChip(
                    s,
                    maxWidth: c.maxWidth - 44,
                    onPressed: () => onStarter(s),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// One way to begin: the board's chip on paper. At large text it grows into a
/// rounded line pair instead of running off the paper; its touch target is
/// 36 pt high (the chip itself 30).
class TodayStarterChip extends StatelessWidget {
  const TodayStarterChip(
    this.label, {
    super.key,
    required this.maxWidth,
    required this.onPressed,
  });

  final String label;
  final double maxWidth;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, minHeight: 36),
      child: AtchaPressable(
        onPressed: onPressed,
        borderRadius: BorderRadius.circular(15),
        semanticLabel: label,
        excludeChildSemantics: true,
        minSize: const Size(36, 36),
        builder: (context, state) => Center(
          widthFactor: 1,
          child: Container(
            constraints: const BoxConstraints(minHeight: 30),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: ShapeDecoration(
              color: at.ink.withValues(alpha: state.pressed ? .12 : .06),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
                side: BorderSide(
                  color: at.ink.withValues(alpha: .2),
                  width: 1.2,
                ),
              ),
            ),
            child: Text(label, style: AtType.cap.copyWith(color: at.ink)),
          ),
        ),
      ),
    );
  }
}
