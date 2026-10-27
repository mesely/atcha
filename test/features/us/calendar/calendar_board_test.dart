import 'package:atcha/design/design.dart';
import 'package:atcha/features/us/calendar/calendar_data.dart';
import 'package:atcha/features/us/calendar/calendar_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/board_shot.dart';
import '../../../helpers/golden.dart';
import '../../../helpers/pump.dart';

CoupleCalendar _fixture(CalendarRequest q) => CoupleCalendar({
  'today': '2026-10-11',
  'month': q.month ?? '2026-10-01',
  'selected': q.day ?? '2026-10-11',
  'streak': 3,
  'today_complete': true,
  'completed': ['2026-10-02', '2026-10-09', '2026-10-10', '2026-10-11'],
  'days': [
    {'day': '2026-10-05', 'count': 1},
    {'day': '2026-10-11', 'count': 2},
  ],
  'entries': [
    {
      'id': 'a',
      'type': 'answer',
      'data': {
        'prompt': {'tr': 'Birlikte hangi yere gitmek istersin?'},
        'activity_id': 'round',
      },
    },
    {
      'id': 'b',
      'type': 'memory',
      'data': {'title': 'Pazar yürüyüşümüz'},
    },
    {
      'id': 'c',
      'type': 'game',
      'data': {
        'title': {'tr': 'Bu mu, o mu?'},
        'activity_id': 'game',
      },
    },
  ],
  'has_more': false,
});

/// Takvimimiz: the month on a taped paper, the day's things as rows.
void main() {
  installTolerantGoldenComparator();
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('calendar board, ${variant.name}', (tester) async {
      addTearDown(() => debugDisableShadows = true);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            coupleCalendarProvider.overrideWith((ref, q) async => _fixture(q)),
          ],
          child: const CoupleCalendarScreen(),
        ),
        variant: variant,
        forGolden: true,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await settleImages(tester, finishArtFade: true);
      expect(tester.takeException(), isNull);
      expect(find.text('Ritminiz: 3 gün'), findsOneWidget);
      await boardShot(tester, 'calendar-${variant.name}');
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/calendar_${variant.name}.png'),
      );
    }, tags: 'golden');
  }

  testWidgets('month arrows move through the months', (tester) async {
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          coupleCalendarProvider.overrideWith((ref, q) async => _fixture(q)),
        ],
        child: const CoupleCalendarScreen(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Ekim 2026'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Önceki ay'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Eylül 2026'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
