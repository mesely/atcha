@Tags(['golden'])
library;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/home_widget/widget_faces.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// The home-screen widget faces as the launcher shows them: the Biz week
/// card with your faces and days, and Today's open things with their art,
/// in both worlds.
void main() {
  final week = WeekSummary({
    'week_start': '2026-10-12',
    'answered_together': 101,
    'games': 19,
    'journeys': 99,
    'days': [
      for (var i = 0; i < 7; i++) {'count': i < 2 ? 1 : 0},
    ],
  });

  Widget wallpaper(List<Widget> faces) => Material(
    color: const Color(0xFF6E7A86),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (f, s) in [
            for (final f in faces)
              (f, f is WeekWidgetFace ? weekWidgetSize : todayWidgetSize),
          ]) ...[
            SizedBox.fromSize(size: s, child: f),
            const SizedBox(height: 16),
          ],
        ],
      ),
    ),
  );

  for (final variant in AtchaThemeVariant.values) {
    testWidgets('widget faces ${variant.name}', (tester) async {
      await pumpScreen(
        tester,
        wallpaper([
          WeekWidgetFace(
            week: week,
            days: 136,
            yourName: 'Selman',
            partnerName: 'Hilal',
          ),
          const TodayWidgetFace(
            slot: 'question',
            label: 'Günün Sorusu',
            title: 'Birlikte en çok güldüğümüz an hangisiydi?',
            status: 'Cevapla',
            art: AtchaArtwork.dailyQuestion,
            count: 3,
          ),
          TodayWidgetFace(
            slot: 'quiz',
            label: "Bugünün Quiz'i",
            title: 'Ne kadar tanıyorsun?',
            subtitle: 'Romantik · Küçük keşifler',
            status: 'Oyna',
            art: AtchaArtwork.forGameType('sirala') ??
                AtchaArtwork.dailyQuestion,
            index: 1,
            count: 3,
          ),
        ]),
        device: AtchaDevice.standard.withHeight(1000),
        variant: variant,
        forGolden: true,
      );
      await settleImages(tester, finishArtFade: true);
      expect(tester.takeException(), isNull);
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/widget_faces_${variant.name}.png'),
      );
      debugDisableShadows = true;
    });
  }
}
