import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/art/art.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/home_widget/widget_faces.dart';
import 'package:atcha/features/home_widget/widget_renderer.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../helpers/fonts.dart';

/// The off-screen renderer waits for the art to decode, so the picture the
/// widget gets carries the art, never the placeholder.
void main() {
  setUpAll(() async {
    await loadAtchaFonts();
    // In the app the localizations load the reader's date symbols.
    await initializeDateFormatting('tr');
  });

  testWidgets('week and today faces render with their art', (tester) async {
    final week = WeekSummary({
      'week_start': '2026-10-12',
      'answered_together': 12,
      'games': 3,
      'journeys': 1,
      'days': [
        for (var i = 0; i < 7; i++) {'count': i < 2 ? 1 : 0},
      ],
    });
    for (final variant in AtchaThemeVariant.values) {
      for (final (name, face, size) in [
        (
          'week',
          WeekWidgetFace(
            WeekFaceData(
              week: week,
              days: 136,
              yourName: 'Selman',
              partnerName: 'Hilal',
            ),
          ) as Widget,
          weekWidgetSize,
        ),
        (
          'today',
          const TodayWidgetFace(
            slot: 'question',
            label: 'Günün Sorusu',
            title: 'Birlikte en çok güldüğümüz an hangisiydi?',
            status: 'Cevapla',
            art: AtchaArtwork.dailyQuestion,
          ) as Widget,
          todayWidgetSize,
        ),
      ]) {
        final png = await tester.runAsync(
          () => renderWidgetFace(
            face,
            size: size,
            variant: variant,
            locale: const Locale('tr'),
          ),
        );
        expect(png, isNotNull, reason: '$name ${variant.name}');
        final image = await tester.runAsync(() async {
          final codec = await ui.instantiateImageCodec(png!);
          return (await codec.getNextFrame()).image;
        });
        expect(image!.width, (size.width * 2.5).round());
        expect(image.height, (size.height * 2.5).round());
        final out = Platform.environment['WIDGET_FACES_OUT'];
        if (out != null) {
          File('$out/${name}_${variant.name}.png').writeAsBytesSync(png!);
        }
      }
    }
  });
}
