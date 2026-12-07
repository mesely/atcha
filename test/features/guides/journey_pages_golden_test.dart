@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/guides/presentation/guide_screen.dart';
import 'package:atcha/features/play/presentation/together_places_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/spoken_guides.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// The spoken journeys before you start one: Birlikte's journeys and a
/// journey's intro, in both looks. Output:
/// `test/features/guides/goldens/journey_<name>_<red|sun>.png`.
void main() {
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  PlayKit kit() {
    final kit = PlayKit.showcase()..extra = castFaces();
    kit.guides!
      ..catalog = SpokenGuides.catalog(
        active: const {SpokenGuides.friends: 'guide-open'},
      )
      ..guides = SpokenGuides.guides();
    return kit;
  }

  void shot(String name, Widget screen, {double height = 932}) {
    for (final variant in [AtchaThemeVariant.red, AtchaThemeVariant.yellow]) {
      final file =
          'journey_${name}_${variant == AtchaThemeVariant.red ? 'red' : 'sun'}';
      testWidgets(file, (tester) async {
        await pumpPlay(
          tester,
          kit(),
          screen,
          device: AtchaDevice.standard.withHeight(height),
          variant: variant,
          forGolden: true,
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        await boardShot(tester, file);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$file.png'),
        ).whenComplete(() => debugDisableShadows = true);
      });
    }
  }

  shot('list', const TogetherPlacesScreen());
  shot('intro', const GuideScreen(guideId: SpokenGuides.mirror), height: 1180);
}
