import 'package:atcha/core/time/clock.dart';
import 'package:atcha/core/time/relative_activity_time.dart';
import 'package:atcha/features/today/domain/daily_insight.dart';
import 'package:atcha/features/today/presentation/widgets/today_progress.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

void main() {
  test('one natural summary for every remaining combination', () {
    expect(
      todaySummary([TodayStep.both, TodayStep.open, TodayStep.open]),
      'Quiz ve oyunu cevaplayın.',
    );
    expect(
      todaySummary([TodayStep.mine, TodayStep.both, TodayStep.open]),
      'Oyun sizi bekliyor.',
    );
    expect(
      todaySummary([TodayStep.both, TodayStep.both, TodayStep.both]),
      'Bugünün etkinliklerini tamamladınız.',
    );
    // All three open: the cards say it; no redundant "hazır" sentence.
    expect(todaySummary([TodayStep.open, TodayStep.open, TodayStep.open]), isNull);
    for (var bits = 1; bits < 8; bits++) {
      final text = todaySummary([
        for (var i = 0; i < 3; i++)
          bits & (1 << i) == 0 ? TodayStep.open : TodayStep.both,
      ]);
      expect(text, isNotNull);
      expect(text, isNot(contains('/')));
      expect(RegExp(r'\d|%').hasMatch(text!), false);
    }
  });
  test('insight is stable for both partners and rotates on adjacent days', () {
    final day = DateTime(2026, 10, 9);
    final a = dailyInsight(
      coupleId: 'couple',
      day: day,
      topic: 'takdir_minnet',
    );
    expect(
      dailyInsight(coupleId: 'couple', day: day, topic: 'takdir_minnet'),
      a,
    );
    expect(
      dailyInsight(
        coupleId: 'couple',
        day: day.add(const Duration(days: 1)),
        topic: 'takdir_minnet',
      ),
      isNot(a),
    );
    expect(dailyInsightPool['gratitude'], contains(a));
  });
  test('relative partner time thresholds', () {
    final now = DateTime(2026, 10, 9, 16);
    expect(
      relativeActivityTime(now.subtract(const Duration(seconds: 15)), now),
      'Az önce',
    );
    expect(
      relativeActivityTime(now.subtract(const Duration(minutes: 3)), now),
      '3 dk önce',
    );
    expect(
      relativeActivityTime(now.subtract(const Duration(hours: 2)), now),
      '2 saat önce',
    );
    expect(
      relativeActivityTime(now.subtract(const Duration(days: 1)), now),
      'Dün',
    );
    expect(
      relativeActivityTime(now.subtract(const Duration(days: 3)), now),
      '3 gün önce',
    );
  });
  testWidgets('visible relative label ticks by minute and disposes cleanly', (
    tester,
  ) async {
    var now = DateTime(2026, 10, 9, 16);
    final at = now.subtract(const Duration(minutes: 3));
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [clockProvider.overrideWithValue(() => now)],
        child: RelativeActivityLabel(at: at),
      ),
    );
    expect(find.text('3 dk önce'), findsOneWidget);
    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    await tester.pump();
    expect(find.text('4 dk önce'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  });
}
