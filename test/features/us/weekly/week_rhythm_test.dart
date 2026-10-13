import 'package:atcha/features/us/weekly/week_rhythm.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

WeekSummary week(List<int> counts) => WeekSummary({
  'week_start': '2026-10-05',
  'days': [
    for (final n in counts) {'count': n},
  ],
});

Future<void> pump(WidgetTester t, WeekSummary w, Locale locale) => pumpScreen(
  t,
  Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: WeekRhythm(w, today: DateTime(2026, 10, 8)),
    ),
  ),
  locale: locale,
);

void main() {
  test('only days with a shared answer count; quiet days carry nothing', () {
    expect(WeekRhythm.connectedDays(week([3, 0, 2, 0, 0, 1, 0])), 3);
    expect(WeekRhythm.connectedDays(week([0, 0, 0, 0, 0, 0, 0])), 0);
  });

  testWidgets('Turkish: days connected this week, no streak language', (
    t,
  ) async {
    await pump(t, week([3, 0, 2, 0, 0, 0, 0]), const Locale('tr'));
    expect(find.text('Birlikte ritim'), findsOneWidget);
    expect(find.text('Bu hafta 2 gün birlikte cevapladınız'), findsOneWidget);
    final all = t
        .widgetList<Text>(find.byType(Text))
        .map((w) => w.data)
        .join(' ');
    for (final word in ['seri', 'kaybet', 'kaçırdın', 'bozul']) {
      expect(all.toLowerCase(), isNot(contains(word)));
    }
  });

  testWidgets('an empty week starts fresh, not as a failure', (t) async {
    await pump(t, week([0, 0, 0, 0, 0, 0, 0]), const Locale('en'));
    expect(find.text('Your week is just beginning.'), findsOneWidget);
  });

  testWidgets('screen readers hear every day in words (not colour)', (t) async {
    final handle = t.ensureSemantics();
    await pump(t, week([1, 0, 0, 0, 0, 0, 0]), const Locale('en'));
    final label = t.getSemantics(find.byType(WeekRhythm)).label;
    expect(label, contains('You answered together on 1 day this week'));
    expect(label, contains('Monday: answered together'));
    expect(label, contains('Tuesday: quiet'));
    handle.dispose();
  });

  testWidgets('Ukrainian and German render without overflow', (t) async {
    await pump(t, week([1, 1, 1, 0, 0, 0, 0]), const Locale('uk'));
    expect(find.text('Цього тижня ви відповідали разом 3 дні'), findsOneWidget);
    expect(t.takeException(), isNull);
    await pump(t, week([1, 1, 1, 1, 1, 0, 0]), const Locale('de'));
    expect(
      find.text('Diese Woche habt ihr an 5 Tagen gemeinsam geantwortet'),
      findsOneWidget,
    );
    expect(t.takeException(), isNull);
  });
}
