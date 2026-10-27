@Tags(['golden'])
library;

import 'dart:io';
import 'dart:ui' as ui;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/play/presentation/play_screen.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/play/presentation/theme_screen.dart';
import 'package:atcha/features/play/presentation/themes_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

/// The board's frames of Keşfet and its pages, drawn with the showcase data:
/// `kesfet-top`, `kesfet-konular`, `kesfet-dates`, `konu`, `neden` and the
/// daylight looks `sun-kesfet`, `sun-konu`. Goldens:
/// `test/features/play/goldens/atolye_<name>_standard.png`.
void main() {
  Future<void> golden(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/atolye_${name}_standard.png'),
  ).whenComplete(() => debugDisableShadows = true);

  /// The whole app, overlays (a sheet) included, as `$ATOLYE_SHOTS/<name>.png`.
  Future<void> viewShot(WidgetTester tester, String name) async {
    final dir = Platform.environment['ATOLYE_SHOTS'];
    if (dir == null || dir.isEmpty) return;
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('screen-capture')),
      );
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(dir).createSync(recursive: true);
      File('$dir/$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget screen, {
    String? board,
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double scrollTo = 0,
  }) async {
    final previous = FlutterError.onError;
    FlutterError.onError = (d) {
      debugPrint(d.toString());
      previous?.call(d);
    };
    addTearDown(() => FlutterError.onError = previous);
    await pumpPlay(
      tester,
      PlayKit.showcase(),
      screen,
      variant: variant,
      forGolden: true,
    );
    await settle(tester);
    if (scrollTo > 0) {
      await tester.drag(find.byType(Scrollable).first, Offset(0, -scrollTo));
      await settle(tester);
    }
    final error = tester.takeException();
    if (error is FlutterError) debugPrint(error.toStringDeep());
    expect(error, isNull);
    await boardShot(tester, board ?? name);
    await golden(name);
  }

  testWidgets('kesfet-top', (tester) async {
    await shot(tester, 'kesfet_top', const PlayScreen());
  });

  testWidgets('kesfet-top, the daylight look', (tester) async {
    await shot(
      tester,
      'kesfet_top_sun',
      const PlayScreen(),
      variant: AtchaThemeVariant.yellow,
    );
  });

  testWidgets('kesfet-konular', (tester) async {
    await shot(tester, 'kesfet_konular', const ThemesScreen());
  });

  testWidgets('kesfet-dates', (tester) async {
    await shot(tester, 'kesfet_dates', const PlayScreen(), scrollTo: 900);
  });

  testWidgets('konu', (tester) async {
    await shot(tester, 'konu', const ThemeScreen(packId: 'kayin_aile'));
  });

  testWidgets('konu, the daylight look', (tester) async {
    await shot(
      tester,
      'konu_sun',
      const ThemeScreen(packId: 'kayin_aile'),
      variant: AtchaThemeVariant.yellow,
    );
  });

  testWidgets('neden', (tester) async {
    final kit = PlayKit.showcase();
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: await kit.overrides(),
        child: const PlayScreen(),
      ),
      forGolden: true,
      captureBoundary: true,
    );
    await settle(tester);
    await tester.tap(find.byKey(const ValueKey('bond-why')));
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(tester.takeException(), isNull);
    await viewShot(tester, 'neden');
    await golden('neden');
  });

  Future<void> result(
    WidgetTester tester,
    String name, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
  }) async {
    final (session, answers) = PlayFixtures.revealedRound();
    final kit = PlayKit(
      play: FakePlayRepository(sessions: {'act-1': session}, answers: answers),
    );
    kit.discussion.details['act-1'] = roundResultDetail(session, answers);
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    await settle(tester);
    final error = tester.takeException();
    if (error is FlutterError) debugPrint(error.toStringDeep());
    expect(error, isNull);
    await boardShot(tester, name);
    await golden(name);
  }

  testWidgets('sonuc', (tester) async {
    await result(tester, 'sonuc');
  });

  testWidgets('sonuc, the daylight look', (tester) async {
    await result(tester, 'sonuc_sun', variant: AtchaThemeVariant.yellow);
  });

  testWidgets('sonuc at 2x text', (tester) async {
    await result(tester, 'sonuc_text2x', textScale: 2);
  });
}
