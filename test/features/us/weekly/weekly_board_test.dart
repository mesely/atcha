import 'package:atcha/design/design.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:atcha/features/us/weekly/weekly_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/board_shot.dart';
import '../../../helpers/golden.dart';
import '../../../helpers/pump.dart';

WeeklyOverview _overview({bool empty = false}) => WeeklyOverview({
  'current': {
    'week_start': '2026-10-05',
    'answered_together': empty ? 0 : 24,
    'games': empty ? 0 : 4,
    'journeys': empty ? 0 : 1,
    'same': empty ? 0 : 14,
    'different': empty ? 0 : 6,
    'days': [
      for (final n in (empty ? [0, 0, 0, 0, 0, 0, 0] : [3, 5, 2, 6, 5, 3, 0]))
        {'count': n},
    ],
    'topics': empty
        ? []
        : [
            {
              'id': 'gunluk',
              'title': {'tr': 'Günlük'},
              'count': 16,
              'same': 10,
              'different': 6,
            },
            {
              'id': 'romantik',
              'title': {'tr': 'Romantik'},
              'count': 8,
              'same': 4,
              'different': 0,
            },
          ],
  },
  'history': [
    {'id': 'w1', 'week_start': '2026-09-28'},
    {'id': 'w2', 'week_start': '2026-09-21'},
  ],
});

/// Bu hafta biz: the week page of the Biz tab (no board frame of its own;
/// the language of Biz and Ayarlar: tape, stitched paper, the pair looking
/// over its edge, hand-cut marks).
void main() {
  installTolerantGoldenComparator();
  for (final variant in AtchaThemeVariant.values) {
    for (final (name, empty) in [('week', false), ('quiet', true)]) {
      testWidgets('weekly board $name, ${variant.name}', (tester) async {
        addTearDown(() => debugDisableShadows = true);
        await pumpScreen(
          tester,
          ProviderScope(
            overrides: [
              weeklyOverviewProvider.overrideWith(
                (ref) async => _overview(empty: empty),
              ),
            ],
            child: const WeeklyScreen(),
          ),
          variant: variant,
          forGolden: true,
        );
        await tester.pump(const Duration(milliseconds: 300));
        await settleImages(tester, finishArtFade: true);
        expect(tester.takeException(), isNull);
        await boardShot(tester, 'weekly-$name-${variant.name}');
        await expectLater(
          find.byType(WidgetsApp).first,
          matchesGoldenFile('goldens/weekly_${name}_${variant.name}.png'),
        );
      }, tags: 'golden');
    }
  }

  testWidgets(
    'weekly topics tab and 2x text on a small phone do not overflow',
    (tester) async {
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            weeklyOverviewProvider.overrideWith((ref) async => _overview()),
          ],
          child: const WeeklyScreen(),
        ),
        device: AtchaDevice.small,
        textScale: 2,
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Konular'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Günlük'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
