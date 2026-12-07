import 'package:atcha/core/time/clock.dart';
import 'package:atcha/core/time/relative_activity_time.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

void main() {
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
