import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/text/tr_case.dart';
import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../weekly/week_rhythm.dart';
import '../../weekly/weekly_data.dart';
import '../../weekly/weekly_screen.dart' show weekRange;

/// "Bu hafta biz", as a sentence and not as a dashboard: what the two of you
/// actually did this week, said once, with the week's rhythm under it.
///
/// Counts are never shown as zeros. A week with nothing in it says nothing
/// (the rhythm alone, "Haftanız yeni başlıyor"); only real activity becomes
/// words.
class BizWeek extends ConsumerWidget {
  const BizWeek({super.key});

  /// The week as words, or null when there is nothing true to say yet.
  static String? sentence(BuildContext context, WeekSummary week) {
    final l10n = context.l10n;
    if (week.answers > 0) {
      final base = l10n.weeklyInsightAnswers(week.answers);
      return week.same > 0
          ? '$base ${l10n.weeklyInsightSame(week.same)}'
          : base;
    }
    if (week.games > 0) return l10n.weeklyInsightPlay(week.games);
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weeklyOverviewProvider);
    final week = async.value?.current;
    if (week == null) {
      // A week that cannot load says nothing (the couple stays); pulling the
      // page retries.
      if (async.hasError && !async.isLoading) {
        return const LoveInterlude(LoveSpot.week);
      }
      return const Skeleton(child: SkeletonBox(height: 120));
    }
    final colors = context.colors;
    final type = context.type;
    final line = sentence(context, week);
    return AtchaPressable(
      key: const ValueKey('biz-week'),
      onPressed: () => context.push('/us/week'),
      semanticLabel: [
        context.l10n.weeklyOurWeek,
        weekRange(context, week.start),
        ?line,
      ].join('. '),
      excludeChildSemantics: true,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const CanvasRule(),
          const SizedBox(height: AtchaSpace.lg),
          Row(
            children: [
              Expanded(
                child: Text(
                  localUpper(context, context.l10n.weeklyOurWeek),
                  style: type.overline.copyWith(
                    color: colors.hue(AtchaHue.shared).ink,
                  ),
                ),
              ),
              Text(
                weekRange(context, week.start),
                style: type.footnote.copyWith(color: colors.textTertiary),
              ),
              const SizedBox(width: AtchaSpace.xs),
              Icon(AtchaIcons.forward, size: 16, color: colors.textTertiary),
            ],
          ),
          const SizedBox(height: AtchaSpace.sm),
          // What the two of you did, said once, with the couple of this
          // week standing beside it.
          LoveBand(
            love: pickLove(LoveSpot.week, loveClock()),
            height: 124,
            child: line == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(bottom: AtchaSpace.sm),
                    child: Text(
                      line,
                      style: type.question.copyWith(
                        fontSize: 21,
                        height: 1.25,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: AtchaSpace.sm),
          WeekRhythm(week, compact: true),
          const SizedBox(height: AtchaSpace.lg),
        ],
      ),
    );
  }
}
