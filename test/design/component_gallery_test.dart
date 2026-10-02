@Tags(['golden'])
library;

import 'package:atcha/app/placeholder_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/golden.dart';
import '../helpers/pump.dart';
import 'gallery_pages.dart';

/// Renders every component, page by page, on the standard device and again
/// at 2.0× text. ATCHA has one identity theme (the wine world in both
/// system modes), so each page renders once. Output:
/// test/goldens/gallery_*.png.
void main() {
  final pages = <String, Widget Function()>{
    'type': TypePage.new,
    'buttons': ButtonsPage.new,
    'choices': ChoicesPage.new,
    'inputs': InputsPage.new,
    'surfaces': SurfacesPage.new,
    'avatars': AvatarsPage.new,
    'shelves': ShelvesPage.new,
    'icons': IconsPage.new,
    'question': QuestionPage.new,
    'reveal_ready': RevealReadyPage.new,
    'reveal': RevealPage.new,
    'navigation': NavigationPage.new,
    'sheet': SheetPage.new,
    'dialog': DialogPage.new,
    'feedback': FeedbackPage.new,
    'timeline': TimelinePage.new,
    'today': TodayCompositionPage.new,
    'welcome': () => WelcomePlaceholder(onStart: () {}, onHaveCode: () {}),
  };

  // Long pages render on a taller canvas so nothing is cut off.
  const heights = {
    'type': 1160.0,
    'buttons': 1000.0,
    'choices': 1080.0,
    'inputs': 1000.0,
    'surfaces': 1440.0,
    'shelves': 1000.0,
    'feedback': 1240.0,
    'navigation': 900.0,
    'today': 1000.0,
  };

  for (final MapEntry(key: name, value: build) in pages.entries) {
    testWidgets('gallery $name', (tester) async {
      final device = heights.containsKey(name)
          ? AtchaDevice.standard.withHeight(heights[name]!)
          : AtchaDevice.standard;
      await pumpScreen(tester, forGolden: true, build(), device: device);
      expect(tester.takeException(), isNull);
      await expectScreenGolden('gallery_$name', AtchaDevice.standard);
    });
  }

  testWidgets('light and dark system modes render the same wine world', (
    tester,
  ) async {
    await pumpScreen(tester, const QuestionPage());
    final light = Theme.of(tester.element(find.byType(QuestionPage)));
    await pumpScreen(tester, const QuestionPage(), brightness: Brightness.dark);
    final dark = Theme.of(tester.element(find.byType(QuestionPage)));
    expect(light.colorScheme, dark.colorScheme);
    expect(light.brightness, Brightness.dark);
  });

  // Dynamic type: 2.0× on a tall canvas so nothing is cut off.
  const tall = {
    'buttons': 1700.0,
    'choices': 1800.0,
    'question': 1500.0,
    'reveal_ready': 1300.0,
    'reveal': 1500.0,
    'inputs': 1700.0,
    'navigation': 1400.0,
    'feedback': 1900.0,
    'timeline': 1500.0,
    'today': 1700.0,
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
    await tester.pump(const Duration(seconds: 1));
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

  testWidgets('navigation on a wide screen: the floating pill', (tester) async {
    const wide = AtchaDevice(
      name: 'wide',
      size: Size(900, 640),
      padding: EdgeInsets.only(top: 24, bottom: 20),
    );
    await pumpScreen(
      tester,
      forGolden: true,
      const WideNavigationPage(),
      device: wide,
    );
    expect(tester.takeException(), isNull);
    await expectScreenGolden('gallery_navigation', wide);
  });

  for (final device in [AtchaDevice.small, AtchaDevice.large]) {
    for (final name in ['reveal', 'today']) {
      testWidgets('$name on ${device.name}', (tester) async {
        await pumpScreen(
          tester,
          forGolden: true,
          pages[name]!(),
          device: device.withHeight(
            name == 'today' ? 1000 : device.size.height,
          ),
        );
        expect(tester.takeException(), isNull);
        await expectScreenGolden('gallery_$name', device);
      });
    }
  }
}
