import 'package:atcha/features/home_widget/widget_faces.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump.dart';

WeekSummary week({int answers = 0, int games = 0, int journeys = 0}) =>
    WeekSummary({
      'week_start': '2026-10-19',
      'answered_together': answers,
      'games': games,
      'journeys': journeys,
      'days': const [],
    });

WeekFaceData data(WeekSummary w) =>
    WeekFaceData(week: w, days: 40, yourName: 'Selman', partnerName: 'Hilal');

void main() {
  for (final (name, builder, size)
      in <(String, Widget Function(WeekFaceData), Size)>[
        ('2x2', WeekSquareFace.new, weekSquareSize),
        ('4x1', WeekStripFace.new, weekStripSize),
      ]) {
    testWidgets('home-screen $name face: a week that has not started says '
        'so in words, not as three zeros', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: SizedBox.fromSize(size: size, child: builder(data(week()))),
          ),
        ),
      );
      expect(find.text('0'), findsNothing);
      expect(find.text('Haftanız yeni başlıyor.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('home-screen $name face: only what happened is counted', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: SizedBox.fromSize(
              size: size,
              child: builder(data(week(answers: 12, games: 2))),
            ),
          ),
        ),
      );
      expect(find.text('12'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('0'), findsNothing);
      expect(find.text('Haftanız yeni başlıyor.'), findsNothing);
    });
  }

  test('a week has activity when anything was shared', () {
    expect(week().hasActivity, isFalse);
    expect(week(games: 1).hasActivity, isTrue);
    expect(week(journeys: 1).hasActivity, isTrue);
  });
}
