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

/// Every home-screen widget face as the launcher shows it, in both worlds:
/// "Bu hafta biz" in its five sizes, Today's open and closing cards, and a
/// memory square and wide.
void main() {
  final data = WeekFaceData(
    week: WeekSummary({
      'week_start': '2026-10-12',
      'answered_together': 101,
      'games': 19,
      'journeys': 99,
      'days': [
        for (var i = 0; i < 7; i++) {'count': i < 2 ? 1 : 0},
      ],
    }),
    days: 136,
    yourName: 'Selman',
    partnerName: 'Hilal',
  );
  const photo = AssetImage('assets/art/backdrops/weekly_us_sun.webp');

  Widget at(Size size, Widget face) =>
      SizedBox.fromSize(size: size, child: face);

  for (final variant in AtchaThemeVariant.values) {
    testWidgets('widget faces ${variant.name}', (tester) async {
      await pumpScreen(
        tester,
        Material(
          color: const Color(0xFF6E7A86),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                at(weekWidgetSize, WeekWidgetFace(data)),
                at(weekStripSize, WeekStripFace(data)),
                at(weekSquareSize, WeekSquareFace(data)),
                at(weekMiniSize, WeekMiniFace(data)),
                at(weekTallSize, WeekTallFace(data)),
                at(
                  todayWidgetSize,
                  const TodayWidgetFace(
                    slot: 'question',
                    label: 'Günün Sorusu',
                    title: 'Birlikte en çok güldüğümüz an hangisiydi?',
                    status: 'Cevapla',
                    art: AtchaArtwork.dailyQuestion,
                    count: 3,
                  ),
                ),
                at(
                  todayWidgetSize,
                  const TodayWidgetFace(
                    slot: 'done',
                    label: 'Bugün',
                    title: 'Bugün üçünü de birlikte bitirdiniz.',
                    status: 'Daha fazla oyun için Keşfet’e göz atın',
                    art: AtchaArtwork.connectedMoment,
                  ),
                ),
                at(
                  memorySquareSize,
                  const MemoryWidgetFace(
                    photo: photo,
                    title: 'Kapadokya',
                    day: '12 Ekim 2026',
                  ),
                ),
                at(
                  memoryWideSize,
                  const MemoryWidgetFace(
                    photo: photo,
                    title: 'Kapadokya’da gün doğumu',
                    day: '12 Ekim 2026',
                    place: 'Göreme',
                    wide: true,
                  ),
                ),
              ],
            ),
          ),
        ),
        device: AtchaDevice.standard.withHeight(1760),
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
