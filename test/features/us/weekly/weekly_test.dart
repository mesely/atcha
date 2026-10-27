import 'dart:convert';

import 'package:atcha/design/design.dart';
import 'package:atcha/features/home_widget/widget_snapshot.dart';
import 'package:atcha/features/home_widget/widget_sync.dart';
import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:atcha/features/us/weekly/weekly_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/golden.dart';
import '../../../helpers/pump.dart';

WeeklyOverview overview({bool empty = false}) => WeeklyOverview({
  'current': {
    'week_start': '2026-10-05',
    'week_end_at': '2026-10-11T21:00:00Z',
    'answered_together': empty ? 0 : 24,
    'games': empty ? 0 : 4,
    'journeys': empty ? 0 : 1,
    'same': empty ? 0 : 14,
    'different': empty ? 0 : 6,
    'text_similar': empty ? 0 : 2,
    'text_different': empty ? 0 : 1,
    'text_uncertain': empty ? 0 : 1,
    'days': [
      for (final n in (empty ? [0, 0, 0, 0, 0, 0, 0] : [3, 5, 2, 6, 5, 3, 0]))
        {'count': n},
    ],
    'formats': empty
        ? []
        : [
            {
              'id': 'this_or_that',
              'title': {'tr': 'O mu, bu mu?', 'en': 'This or that?'},
              'count': 3,
              'answers': 15,
              'same': 10,
              'different': 5,
              'open_text': 0,
            },
            {
              'id': 'who_more',
              'title': {'tr': 'Kim daha?', 'en': 'Who more?'},
              'count': 1,
              'answers': 5,
              'same': 4,
              'different': 1,
              'open_text': 0,
            },
          ],
    'topics': empty
        ? [
            {
              'id': 'unused',
              'title': {'tr': 'Henüz keşfetmedik'},
              'count': 0,
              'same': 0,
              'different': 0,
              'open_text': 0,
            },
          ]
        : [
            {
              'id': 'gunluk',
              'title': {'tr': 'Günlük', 'en': 'Daily'},
              'count': 16,
              'same': 10,
              'different': 6,
            },
            {
              'id': 'romantik',
              'title': {'tr': 'Romantik', 'en': 'Romantic'},
              'count': 8,
              'same': 4,
              'different': 0,
              'text_similar': 2,
              'text_different': 1,
              'text_uncertain': 1,
            },
          ],
  },
  'history': [],
  'ai_mine': false,
  'ai_both': false,
});

void main() {
  test('native weekly data is closed metadata; malformed push is ignored', () {
    final week = {
      'start': '2026-10-05',
      'end_at': '2026-10-11T21:00:00Z',
      'answers': 24,
      'games': 4,
      'same': 14,
      'different': 6,
      'answer_text': 'PRIVATE ANSWER',
      'prompt': 'PRIVATE QUESTION',
    };
    final s = AtchaWidgetSnapshot.fromJson({'week': week});
    expect(jsonEncode(s.toJson()), isNot(contains('PRIVATE')));
    expect(s.week['answers'], 24);
    expect(parsePushWeek('{bad'), isNull);
    expect(parsePushWeek('[1]'), isNull);
    expect(parsePushWeek(jsonEncode(week))!['games'], 4);
  });
  test('weekly notifications open the exact archived report', () {
    const id = 'a0000000-0000-4000-8000-000000000001';
    expect(
      pushRoute(
        PushTap.fromData({
          'kind': 'weekly_report',
          'target_type': 'weekly_report',
          'target_id': id,
        }),
      ),
      '/us/weeks/$id',
    );
    expect(pushRoute(const PushTap(kind: 'weekly_report')), '/us/week');
  });
  testWidgets('unlinked week and failed request never remain a loading page', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [weeklyOverviewProvider.overrideWith((ref) async => null)],
        child: const WeeklyScreen(),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Eşleştiğinizde haftanız'), findsOneWidget);
    await pumpScreen(
      tester,
      ProviderScope(
        key: const ValueKey('offline'),
        overrides: [
          weeklyOverviewProvider.overrideWith(
            (ref) async => throw Exception('offline'),
          ),
        ],
        child: const WeeklyScreen(),
      ),
    );
    await tester.pump();
    expect(find.textContaining('Eşleştiğinizde haftanız'), findsNothing);
    expect(find.byType(ErrorState), findsOneWidget);
    expect(find.byType(SkeletonBox), findsNothing);
    expect(tester.takeException(), isNull);
  });
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('weekly dashboard ${variant.name}', (tester) async {
      addTearDown(() => debugDisableShadows = true);
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            weeklyOverviewProvider.overrideWith((ref) async => overview()),
          ],
          child: const WeeklyScreen(),
        ),
        device: AtchaDevice.standard.withHeight(1500),
        variant: variant,
        forGolden: true,
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      await settleImages(tester, finishArtFade: true);
      expect(find.text('24'), findsOneWidget);
      expect(find.text('Ortak cevap'), findsOneWidget);
      // Counts, never shares: more equal answers is not "healthier".
      expect(find.text('14 Aynı'), findsOneWidget);
      expect(find.text('4 Açık uçlu'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);
      expect(find.textContaining('benzerlik'), findsNothing);
      expect(find.byType(SwitchListTile), findsNothing);
      expect(find.byType(LinearProgressIndicator), findsNothing);
      expect(find.byType(WeeklyAlignment), findsOneWidget);
      for (final segment
          in find
              .descendant(
                of: find.byType(WeeklyAlignment),
                matching: find.byType(ColoredBox),
              )
              .evaluate()) {
        final size = tester.getSize(find.byWidget(segment.widget));
        expect(size.height, 16);
        expect(size.width, greaterThan(0));
      }
      expect(find.text('Günlük'), findsNothing);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/weekly_${variant.name}.png'),
      );
      // 1.0.7: the two compatibility breakdowns are gone, the tabs stay.
      expect(find.byType(ExpansionTile), findsNothing);
      expect(find.text('Konu bazlı uyum'), findsNothing);
      expect(find.text('Etkinlik bazlı uyum'), findsNothing);
      expect(find.text('Konular'), findsOneWidget);
      expect(find.text('Öğrendiklerimiz'), findsOneWidget);
      expect(tester.takeException(), isNull);
      debugDisableShadows = true;
    });
  }
  testWidgets('empty week, compact width, 2x text remains usable', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          weeklyOverviewProvider.overrideWith(
            (ref) async => overview(empty: true),
          ),
        ],
        child: const WeeklyScreen(),
      ),
      device: const AtchaDevice(
        name: 'compact',
        size: Size(320, 2200),
        padding: EdgeInsets.zero,
      ),
      textScale: 2,
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    // A week that has not started says so in words: no zeros, no empty bar.
    expect(find.byKey(const ValueKey('week-quiet')), findsOneWidget);
    expect(
      find.text('Bu haftanın ilk ortak anı burada görünecek.'),
      findsOneWidget,
    );
    expect(find.text('0'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
    expect(find.byType(WeeklyAlignment), findsNothing);
    // The two compatibility breakdowns are gone; the tabs stay.
    expect(find.text('Etkinlik bazlı uyum'), findsNothing);
    expect(find.text('Konu bazlı uyum'), findsNothing);
    expect(find.text('Konular'), findsOneWidget);
    expect(find.text('Öğrendiklerimiz'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
