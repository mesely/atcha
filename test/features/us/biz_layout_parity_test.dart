// Biz in every language is the same interface: at one device, text size and
// data, the weekly card, its art, its three tiles and the calendar sit in
// the same place whatever the words; longer words wrap inside the room kept
// for them; at large text everything grows without running off.
import 'package:atcha/design/design.dart';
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
  'month': ValueKey<String>('biz-month'),
  'count': ValueKey<String>('biz-day-count'),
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
      key: tester.getRect(find.byKey(value)),
  };
}

void _expectSame(Rect a, Rect b, String what) {
  // The count is centred: its block's width follows the label, its centre
  // does not. The month card grows with its sentence, so its height may
  // follow the words; its place and width may not.
  final centred = what.endsWith('count');
  final week = what.endsWith('month');
  for (final (name, x, y) in [
    if (centred)
      ('centre', a.center.dx, b.center.dx)
    else
      ('left', a.left, b.left),
    ('top', a.top, b.top),
    if (!centred) ('width', a.width, b.width),
    if (!week) ('height', a.height, b.height),
  ]) {
    expect(
      (x - y).abs(),
      lessThanOrEqualTo(2),
      reason: '$what $name: $x vs $y',
    );
  }
}

void main() {
  group('Biz layout parity', () {
    testWidgets('reference iPhone: every language matches Turkish', (
      tester,
    ) async {
      final tr = await _measure(tester, locale: const Locale('tr'));
      for (final locale in _locales.skip(1)) {
        final other = await _measure(tester, locale: locale);
        for (final part in _parts.keys) {
          _expectSame(tr[part]!, other[part]!, '$locale $part');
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
        for (final part in _parts.keys) {
          _expectSame(tr[part]!, other[part]!, 'small $locale $part');
        }
      }
    });

    testWidgets('what happened this month is on the first screen of the '
        'reference iPhone', (tester) async {
      final r = await _measure(tester, locale: const Locale('tr'));
      final barTop = _reference.size.height - _reference.padding.bottom;
      expect(r['month']!.top, lessThan(barTop - 120));
    });

    for (final device in [_reference, _small]) {
      testWidgets('${device.name} at 2x text: nothing clips or overflows', (
        tester,
      ) async {
        for (final locale in _locales) {
          await _measure(tester, locale: locale, device: device, textScale: 2);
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

    testWidgets('a week with answers says so in words, never as zeros', (
      tester,
    ) async {
      await _measure(tester, locale: const Locale('tr'));
      expect(
        find.textContaining('soruyu birlikte cevapladınız'),
        findsOneWidget,
      );
      expect(find.text('0'), findsNothing);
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
