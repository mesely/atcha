import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/us/calendar/calendar_data.dart';
import 'package:atcha/features/us/calendar/calendar_screen.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../fakes/fake_us_repository.dart';
import '../../../helpers/golden.dart';
import '../../../helpers/pump.dart';
import '../us_test_harness.dart';

CoupleCalendar fixture(CalendarRequest q) => CoupleCalendar({
  'today': '2026-10-11',
  'month': q.month ?? '2026-10-01',
  'selected': q.day ?? '2026-10-11',
  'streak': 3,
  'today_complete': true,
  'completed': ['2026-10-09', '2026-10-10', '2026-10-11'],
  'days': [
    {'day': '2026-10-11', 'count': 2},
  ],
  'entries': q.day == null || q.day == '2026-10-11'
      ? [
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
        ]
      : [],
  'has_more': false,
});
Future<void> preview(WidgetTester t, String path) async {
  await settleImages(t);
  await t.runAsync(() async {
    final boundary = t.renderObject<RenderRepaintBoundary>(
      find.byType(RepaintBoundary).first,
    );
    final image = await boundary.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

void main() {
  for (final theme in AtchaThemeVariant.values) {
    testWidgets(
      'calendar ${theme.name}: real prompts, marked day, month navigation and empty day',
      (t) async {
        final key = GlobalKey();
        await pumpScreen(
          t,
          ProviderScope(
            overrides: [
              coupleCalendarProvider.overrideWith((ref, q) async => fixture(q)),
            ],
            child: RepaintBoundary(
              key: key,
              child: const CoupleCalendarScreen(),
            ),
          ),
          variant: theme,
        );
        await t.pump(const Duration(milliseconds: 200));
        expect(
          find.text('Birlikte hangi yere gitmek istersin?'),
          findsOneWidget,
        );
        expect(find.text('Pazar yürüyüşümüz'), findsOneWidget);
        expect(find.text('Ritminiz: 3 gün'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('completed-2026-10-11')),
          findsOneWidget,
        );
        expect(find.byIcon(AtchaIcons.checkFill), findsNothing);
        await preview(
          t,
          'docs/previews/v104-build18-calendar-${theme.name}.png',
        );
        await t.tap(find.text('10'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 200));
        expect(find.text('Bu gün henüz bir etkinlik yok.'), findsOneWidget);
        await t.tap(find.byTooltip('Önceki ay'));
        await t.pump();
        await t.pump(const Duration(milliseconds: 200));
        expect(find.text('Eylül 2026'), findsOneWidget);
        expect(t.takeException(), isNull);
      },
    );
    testWidgets(
      'compact Biz ${theme.name}: weekly card and calendar fit above nav',
      (t) async {
        final overrides = usOverrides(
          session: UsFixtures.richSession(),
          repository: FakeUsRepository(),
          prefs: await testPrefs(),
        );
        await pumpScreen(
          t,
          ProviderScope(
            overrides: [
              ...overrides,
              weeklyOverviewProvider.overrideWith(
                (ref) async => WeeklyOverview({
                  'current': {
                    'week_start': '2026-10-05',
                    'answered_together': 131,
                    'games': 29,
                    'journeys': 2,
                  },
                  'history': [],
                }),
              ),
            ],
            child: const RepaintBoundary(
              child: Column(
                children: [
                  SizedBox(height: 72),
                  Expanded(child: UsScreen()),
                  SizedBox(height: 96),
                ],
              ),
            ),
          ),
          device: const AtchaDevice(
            name: 'iphone12',
            size: Size(390, 844),
            padding: EdgeInsets.only(top: 47, bottom: 34),
          ),
          variant: theme,
        );
        for (var i = 0; i < 6; i++) {
          await t.pump(const Duration(milliseconds: 50));
        }
        expect(find.text('Bu hafta biz'), findsOneWidget);
        expect(find.text('Takvimimiz'), findsOneWidget);
        expect(
          t.getBottomRight(find.byKey(const ValueKey('biz-calendar'))).dy,
          lessThanOrEqualTo(748),
        );
        // 1.0.9: Biz flows (no pinned first-screen geometry); what follows
        // the calendar is built lazily and may peek in, never pushes it off.
        await preview(t, 'docs/previews/v104-build18-biz-${theme.name}.png');
        expect(t.takeException(), isNull);
      },
    );
  }
  testWidgets('calendar scales to large text without overflow', (t) async {
    await pumpScreen(
      t,
      ProviderScope(
        overrides: [
          coupleCalendarProvider.overrideWith((ref, q) async => fixture(q)),
        ],
        child: const CoupleCalendarScreen(),
      ),
      device: AtchaDevice.small,
      textScale: 2,
    );
    await t.pump(const Duration(milliseconds: 200));
    expect(t.takeException(), isNull);
  });
  testWidgets('all atlas cells have constrained image panels', (t) async {
    await pumpScreen(
      t,
      Scaffold(
        body: SingleChildScrollView(
          child: Wrap(
            children: [
              for (final v in CatalogVisual.values)
                CatalogArt(v, width: 160, maxHeight: 104),
            ],
          ),
        ),
      ),
    );
    await settleImages(t);
    expect(t.takeException(), isNull);
    await preview(t, 'docs/previews/v104-build18-art-grid.png');
  });
}
