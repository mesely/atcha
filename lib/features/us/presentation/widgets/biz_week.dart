import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design/art/art.dart';
import '../../../../design/design.dart';
import '../../weekly/week_rhythm.dart';
import '../../weekly/weekly_data.dart';
import '../../weekly/weekly_screen.dart' show weekRange;
import 'biz_sections.dart' show BizSectionHeader, bizSectionGap;

/// "Bu hafta biz", as a sentence and not as a dashboard: what the two of you
/// actually did this week, said once, with the week's rhythm under it.
///
/// Counts are never shown as zeros. A week with nothing in it is not shown
/// at all; only real activity becomes words.
class BizWeek extends ConsumerWidget {
  const BizWeek({super.key, this.top = bizSectionGap});

  /// Space above the section's title.
  final double top;

  /// The week as words, or null when there is nothing true to say yet.
  static String? sentence(BuildContext context, WeekSummary week) {
    final l10n = context.l10n;
    if (week.answers > 0) {
      // 1.2: differences are where the conversation is (Neşter §1); the
      // week never counts sameness as a success. One sentence in words (no
      // count of questions), and no "bu hafta" under the section's own
      // "Bu hafta biz".
      final same = week.same;
      final apart = week.different;
      if (apart == 0) {
        return same > 1 ? l10n.weeklyWordsAllSame : l10n.weeklyWordsAnswered;
      }
      if (same > apart) {
        return apart == 1
            ? l10n.weeklyWordsMostlySameOneApart
            : l10n.weeklyWordsMostlySameSomeApart;
      }
      return apart == 1 ? l10n.weeklyWordsOneApart : l10n.weeklyWordsOftenApart;
    }
    if (week.games > 0) return l10n.weeklyWordsPlayed;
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
      return Padding(
        padding: EdgeInsets.only(top: top),
        child: const Skeleton(child: SkeletonBox(height: 120)),
      );
    }
    // A week with nothing shared in it yet (a couple's first day, a quiet
    // Monday) leaves the place to the two of you: no card that says nothing.
    if (!week.hasActivity) return const SizedBox.shrink();
    final at = context.at;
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
      scaleOnPress: false,
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BizSectionHeader(
            context.l10n.weeklyOurWeek,
            meta: weekRange(context, week.start, long: true),
            top: top,
          ),
          // What the two of you did, said once, with the couple of this
          // week standing beside it.
          LoveRolled(
            builder: (context) => LoveBand(
              love: pickLove(LoveSpot.week, loveClock()),
              height: 124,
              child: line == null
                  ? null
                  : Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        line,
                        style: AtType.lead.copyWith(
                          height: 26 / 20,
                          color: at.ivory,
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          WeekRhythm(week, compact: true, onPaper: false),
        ],
      ),
    );
  }
}
