@Tags(['golden'])
library;

import 'package:atcha/app/placeholder_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/golden.dart';
import '../helpers/pump.dart';
import 'gallery_pages.dart';

/// Renders every component, page by page, in light and dark on the standard
/// device and again at 2.0× text. Output: test/goldens/gallery_*.png.
void main() {
  final pages = <String, Widget Function()>{
    'buttons': ButtonsPage.new,
    'question': QuestionPage.new,
    'reveal_ready': RevealReadyPage.new,
    'reveal': RevealPage.new,
    'inputs': InputsPage.new,
    'navigation': NavigationPage.new,
    'sheet': SheetPage.new,
    'dialog': DialogPage.new,
    'feedback': FeedbackPage.new,
    'timeline': TimelinePage.new,
    'today': TodayCompositionPage.new,
    'welcome': () => WelcomePlaceholder(onStart: () {}, onHaveCode: () {}),
  };

  for (final brightness in Brightness.values) {
    for (final MapEntry(key: name, value: build) in pages.entries) {
      testWidgets('gallery $name ${brightness.name}', (tester) async {
        await pumpScreen(
          tester,
          forGolden: true,
          build(),
          brightness: brightness,
        );
        expect(tester.takeException(), isNull);
        await expectScreenGolden(
          'gallery_${name}_${brightness.name}',
          AtchaDevice.standard,
        );
      });
    }
  }

  // Dynamic type: 2.0× on a tall canvas so nothing is cut off, light only.
  const tall = {
    'buttons': 1500.0,
    'question': 1500.0,
    'reveal_ready': 1200.0,
    'reveal': 1500.0,
    'inputs': 1500.0,
    'navigation': 1200.0,
    'feedback': 1300.0,
    'timeline': 1500.0,
    'today': 1500.0,
  };
  for (final MapEntry(key: name, value: height) in tall.entries) {
    testWidgets('gallery $name text 2.0', (tester) async {
      final device = AtchaDevice.standard.withHeight(
        height,
        name: 'standard_text2x',
      );
      await pumpScreen(
        tester,
        forGolden: true,
        pages[name]!(),
        device: device,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      await expectScreenGolden('gallery_$name', device);
    });
  }

  testWidgets('button states: pressed and keyboard focus', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpScreen(tester, forGolden: true, ButtonsPage(focusNode: focus));
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Cevapla')),
    );
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    focus.requestFocus();
    // First frame starts the press animation; the second lands it.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await expectScreenGolden('button_states', AtchaDevice.standard);
    await gesture.up();
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic;
  });

  testWidgets('reveal mid-animation', (tester) async {
    await pumpScreen(
      tester,
      forGolden: true,
      const RevealPage(animate: true),
      pumpFor: const Duration(milliseconds: 420),
    );
    await expectScreenGolden('reveal_midway', AtchaDevice.standard);
    await tester.pump(const Duration(seconds: 1));
  });

  for (final device in [AtchaDevice.small, AtchaDevice.large]) {
    for (final name in ['reveal', 'today']) {
      testWidgets('$name on ${device.name}', (tester) async {
        await pumpScreen(
          tester,
          forGolden: true,
          pages[name]!(),
          device: device,
        );
        expect(tester.takeException(), isNull);
        await expectScreenGolden('gallery_$name', device);
      });
    }
  }
}
