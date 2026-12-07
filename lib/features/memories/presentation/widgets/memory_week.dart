import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../../celebration/celebration.dart';
import '../../domain/memory_streak.dart';
import '../memory_providers.dart';

/// The top of Geçmiş, one card in every state: the weekly streak (a line and
/// its dots) over the day's memory idea, and one full-width way to add.
///
/// While this week has no memory yet the headline invites this week's (the
/// streak is still alive until Sunday); once it has, the headline is the
/// streak itself, said once and quietly. Before the streak is read, the idea
/// alone.
class MemoryWeekCard extends StatelessWidget {
  const MemoryWeekCard({
    super.key,
    required this.streak,
    required this.suggestion,
    required this.onAdd,
  });

  final MemoryStreak? streak;

  /// The day's memory idea ("Belki…").
  final String suggestion;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final at = context.at;
    final s = streak;
    final open = s != null && !s.thisWeek;
    final alive = s != null && s.weeks > 0;
    final headline = s == null
        ? suggestion
        : s.thisWeek
        ? l10n.memoryWeekStreak(s.weeks)
        : alive
        ? l10n.memoryWeekAlive(s.weeks)
        : l10n.memoryWeekStartTitle;
    final body = s == null
        ? null
        : open && alive
        ? l10n.memoryWeekAliveBody
        : suggestion;
    return AtPaper(
      key: ValueKey(open ? 'memory-week-invite' : 'memories-prompt'),
      tapes: const [AtTapeSpec(AtHue.saffron, right: 28, tilt: 4)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AtEyebrow(
                      s == null
                          ? l10n.memoriesPromptEyebrow
                          : l10n.memoryWeekEyebrow,
                      onPaper: true,
                    ),
                    const SizedBox(height: 6),
                    Semantics(
                      header: true,
                      child: Text.rich(
                        atRich(
                          headline,
                          AtType.h3.copyWith(
                            color: at.ink,
                            fontSize: 20,
                            height: 25 / 20,
                          ),
                        ),
                      ),
                    ),
                    if (body != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        body,
                        style: AtType.small.copyWith(color: at.ink2),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              // The pair reading their album: beside the words, never on them.
              Image.asset(
                AtchaLove.album.asset,
                height: 74,
                excludeFromSemantics: true,
              ),
            ],
          ),
          if (alive) ...[
            const SizedBox(height: 16),
            WeekDots(
              run: s.weeks,
              open: open,
              onPaper: true,
            ),
          ],
          const SizedBox(height: 18),
          AtButton(
            key: ValueKey(open ? 'memory-week-add' : 'memories-prompt-add'),
            label: open ? l10n.memoryWeekAdd : l10n.memoriesAdd,
            icon: AtIcons.plus,
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

/// The streak as dots, oldest first: [run] filled dots on one thread (the
/// weeks in a row, the last six at most), and, while this week still waits
/// ([open]), an open ring after them. Nothing else: no dots for weeks
/// before the streak, so it reads one way only.
class WeekDots extends StatelessWidget {
  const WeekDots({
    super.key,
    required this.run,
    required this.open,
    this.onPaper = false,
    this.dot = 14,
    this.gap = 12,
  });

  final int run;
  final bool open;
  final bool onPaper;
  final double dot;
  final double gap;

  /// At most this many dots, the ring included.
  static const int most = 6;

  @override
  Widget build(BuildContext context) {
    final at = context.at;
    final hue = at.hue(AtHue.saffron);
    final filled = run.clamp(0, open ? most - 1 : most);
    final count = filled + (open ? 1 : 0);
    return ExcludeSemantics(
      child: SizedBox(
        height: dot + 4,
        width: count == 0 ? 0 : count * dot + (count - 1) * gap,
        child: CustomPaint(
          painter: _WeekDotsPainter(
            filled: filled,
            open: open,
            dot: dot,
            gap: gap,
            fill: onPaper ? hue.deep : hue.ink,
          ),
        ),
      ),
    );
  }
}

class _WeekDotsPainter extends CustomPainter {
  _WeekDotsPainter({
    required this.filled,
    required this.open,
    required this.dot,
    required this.gap,
    required this.fill,
  });

  final int filled;
  final bool open;
  final double dot;
  final double gap;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final r = dot / 2;
    double x(int i) => r + i * (dot + gap);
    if (filled > 1) {
      canvas.drawLine(
        Offset(x(0), y),
        Offset(x(filled - 1), y),
        Paint()
          ..color = fill.withValues(alpha: .55)
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    for (var i = 0; i < filled; i++) {
      canvas.drawCircle(Offset(x(i), y), r, Paint()..color = fill);
    }
    if (open) {
      canvas.drawCircle(
        Offset(x(filled), y),
        r - 1.25,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..color = fill,
      );
    }
  }

  @override
  bool shouldRepaint(_WeekDotsPainter old) =>
      old.filled != filled ||
      old.open != open ||
      old.fill != fill ||
      old.dot != dot ||
      old.gap != gap;
}

/// The streak before a new memory is saved, if it can be read in a moment.
Future<MemoryStreak?> memoryStreakNow(WidgetRef ref) async {
  try {
    return await ref
        .read(memoryStreakProvider.future)
        .timeout(const Duration(seconds: 2));
  } on Object {
    return null;
  }
}

/// The small party for the first memory of a week: [before] is the streak
/// as it stood before the save. Once per week on this phone.
Future<void> celebrateMemoryWeek(
  BuildContext context,
  WidgetRef ref,
  MemoryStreak? before,
) async {
  if (!Celebrations.enabled || before == null || before.thisWeek) return;
  try {
    final after = await ref
        .read(memoryStreakProvider.future)
        .timeout(const Duration(seconds: 3));
    if (after == null || !after.thisWeek || !context.mounted) return;
    if (!await ref.read(celebratedProvider).take(after.weekKey)) return;
    if (!context.mounted) return;
    final l10n = context.l10n;
    final line = after.weeks > 1
        ? l10n.memoryWeekCelebrate
        : l10n.memoryWeekCelebrateFirst;
    await showAtCelebration(
      context,
      line: line,
      continueLabel: l10n.celebrateContinue,
      semanticsLabel: l10n.celebrateSemantics(
        '${l10n.memoryWeekStreak(after.weeks)}. $line',
      ),
      count: after.weeks,
      countLabel: l10n.memoryWeekUnit,
    );
  } on Object {
    // The screen went away, or the streak could not be read: no party.
  }
}
