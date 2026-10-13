// Biz in every language is the same interface: at one device, text size and
// data, the weekly card, its art, its three tiles and the calendar sit in
// the same place whatever the words; longer words wrap inside the room kept
// for them; at large text everything grows without running off.
import 'package:atcha/design/design.dart';
import 'package:atcha/features/us/weekly/weekly_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_us_repository.dart';
import '../../helpers/pump.dart';
import 'us_test_harness.dart';

/// The app's insets: the shell extends the body under the 64-pt glass bar,
/// so the bottom padding Biz sees is the bar plus the home indicator.
const _reference = AtchaDevice(
  name: 'reference',
  size: Size(393, 852),
  padding: EdgeInsets.only(top: 59, bottom: 34 + AtchaSpace.navBarHeight),
);
const _small = AtchaDevice(
  name: 'small',
  size: Size(360, 690),
  padding: EdgeInsets.only(top: 24, bottom: 16 + AtchaSpace.navBarHeight),
);

const _locales = [
  Locale('tr'),
  Locale('en'),
  Locale('de'),
  Locale('uk'),
  Locale('pt', 'BR'),
  Locale('fr'),
  Locale('es'),
];

/// A week with shared days, so the rhythm row and its sentence show.
final _week = FakeWeeklyRepository(
  week: {
    'days': [
      for (var i = 0; i < 7; i++) {'count': i.isEven ? 1 : 0},
    ],
  },
);

/// The parts whose place must not depend on the language.
const _parts = {
  'card': ValueKey<String>('weekly-card'),
  'art': ValueKey('weekly-card-art'),
  'tile0': ValueKey('week-stat-0'),
  'tile1': ValueKey('week-stat-1'),
  'tile2': ValueKey('week-stat-2'),
  'calendar': ValueKey('biz-calendar'),
  'count': ValueKey('biz-day-count'),
};

Future<Map<String, Rect>> _measure(
  WidgetTester tester, {
  required Locale locale,
  AtchaDevice device = _reference,
  double textScale = 1,
}) async {
  await pumpUs(
    tester,
    overrides: usOverrides(
      session: UsFixtures.richSession(),
      repository: FakeUsRepository(
        rows: UsFixtures.richHistory(),
        insights: UsFixtures.insights(),
      ),
      prefs: await testPrefs(),
      weekly: _week,
    ),
    locale: locale,
    device: device,
    textScale: textScale,
  );
  expect(tester.takeException(), isNull, reason: '$locale ${textScale}x');
  return {
    for (final MapEntry(:key, :value) in _parts.entries)
      key: key == 'card'
          ? tester.getRect(find.byType(WeeklyCard))
          : tester.getRect(find.byKey(value)),
  };
}

void _expectSame(Rect a, Rect b, String what) {
  // The count is set flush right: its block's width follows the label, its
  // trailing edge does not.
  final trailing = what.endsWith('count');
  for (final (name, x, y) in [
    if (trailing) ('right', a.right, b.right) else ('left', a.left, b.left),
    ('top', a.top, b.top),
    if (!trailing) ('width', a.width, b.width),
    ('height', a.height, b.height),
  ]) {
    expect(
      (x - y).abs(),
      lessThanOrEqualTo(2),
      reason: '$what $name: $x vs $y',
    );
  }
}

/// Every label sits inside the block kept for it (nothing spills under the
/// tile's edge), and the three tiles are one size.
void _expectTilesHold(WidgetTester tester, String what) {
  final tiles = [
    for (var i = 0; i < 3; i++)
      tester.getRect(find.byKey(ValueKey('week-stat-$i'))),
  ];
  for (final t in tiles.skip(1)) {
    expect(
      t.height,
      closeTo(tiles.first.height, 0.01),
      reason: '$what tile heights',
    );
  }
  for (var i = 0; i < 3; i++) {
    final block = find.byKey(ValueKey('week-stat-label-$i'));
    final words = tester.getRect(
      find.descendant(of: block, matching: find.byType(RichText)),
    );
    expect(
      words.bottom,
      lessThanOrEqualTo(tester.getRect(block).bottom + 0.5),
      reason: '$what label $i fits its block',
    );
  }
}

void main() {
  group('Biz layout parity', () {
    testWidgets('reference iPhone: every language matches Turkish', (
      tester,
    ) async {
      final tr = await _measure(tester, locale: const Locale('tr'));
      _expectTilesHold(tester, 'tr');
      for (final locale in _locales.skip(1)) {
        final other = await _measure(tester, locale: locale);
        _expectTilesHold(tester, '$locale');
        for (final part in _parts.keys) {
          _expectSame(tr[part]!, other[part]!, '$locale $part');
        }
      }
    });

    testWidgets('three tiles: one width, icons and numbers on one line', (
      tester,
    ) async {
      for (final locale in const [Locale('tr'), Locale('en')]) {
        await _measure(tester, locale: locale);
        final tiles = [
          for (var i = 0; i < 3; i++) find.byKey(ValueKey('week-stat-$i')),
        ];
        final widths = {for (final t in tiles) tester.getSize(t).width};
        expect(widths, hasLength(1), reason: '$locale widths');
        for (final type in [Icon, Text]) {
          final tops = {
            for (final t in tiles)
              tester
                  .getRect(
                    find.descendant(of: t, matching: find.byType(type)).first,
                  )
                  .top,
          };
          expect(tops, hasLength(1), reason: '$locale $type top');
        }
      }
    });

    testWidgets('small phone: every language matches Turkish too', (
      tester,
    ) async {
      final tr = await _measure(
        tester,
        locale: const Locale('tr'),
        device: _small,
      );
      for (final locale in _locales.skip(1)) {
        final other = await _measure(tester, locale: locale, device: _small);
        _expectTilesHold(tester, 'small $locale');
        for (final part in _parts.keys) {
          _expectSame(tr[part]!, other[part]!, 'small $locale $part');
        }
      }
    });

    testWidgets('the calendar ends well above the tab bar on the reference '
        'iPhone', (tester) async {
      final r = await _measure(tester, locale: const Locale('tr'));
      final barTop = _reference.size.height - _reference.padding.bottom;
      expect(barTop - r['calendar']!.bottom, greaterThanOrEqualTo(24));
    });

    for (final device in [_reference, _small]) {
      testWidgets('${device.name} at 2x text: nothing clips or overflows', (
        tester,
      ) async {
        for (final locale in _locales) {
          await _measure(tester, locale: locale, device: device, textScale: 2);
          _expectTilesHold(tester, '$locale 2x');
        }
      });
    }

    testWidgets('the name is not repeated under the title', (tester) async {
      await _measure(tester, locale: const Locale('tr'));
      expect(find.text('Selman & Hilal'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp('1078')),
        findsOneWidget,
        reason: 'the count still reads out',
      );
    });
  });

  group('ReservedText', () {
    testWidgets('a label that needs three lines grows every sibling to three, '
        'one that needs one still keeps two', (tester) async {
      late double one, two, three;
      const style = TextStyle(fontSize: 11, height: 14 / 11);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              one = ReservedText.linesHeight(context, style, lines: 1);
              two = ReservedText.sharedHeight(
                context,
                const ['Oyun', 'Yolculuk'],
                style,
                width: 80,
                minLines: 2,
              );
              three = ReservedText.sharedHeight(
                context,
                const ['Oyun', 'Ein ziemlich langer Name für eine Sache'],
                style,
                width: 80,
                minLines: 2,
              );
              return const SizedBox();
            },
          ),
        ),
      );
      expect(two, closeTo(one * 2, 0.5));
      expect(three, greaterThanOrEqualTo(one * 3 - 0.5));
    });
  });
}
