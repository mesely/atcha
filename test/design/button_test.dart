import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

Widget _page(Widget child) => Scaffold(
  body: Padding(
    padding: const EdgeInsets.all(AtchaSpace.gutter),
    child: Center(child: child),
  ),
);

double _scaleOf(WidgetTester tester, String label) => tester
    .widget<AnimatedScale>(
      find.ancestor(of: find.text(label), matching: find.byType(AnimatedScale)),
    )
    .scale;

/// The button's own semantics node (the widget's root has none).
final _buttonNode = find.bySemanticsLabel(RegExp(r'^(Cevapla|Gönder)$'));

/// The scale actually painted (the animation's current value).
double _renderedScale(WidgetTester tester, String label) => tester
    .widget<ScaleTransition>(
      find
          .descendant(
            of: find
                .ancestor(
                  of: find.text(label),
                  matching: find.byType(AnimatedScale),
                )
                .first,
            matching: find.byType(ScaleTransition),
          )
          .first,
    )
    .scale
    .value;

void main() {
  testWidgets('tap fires once and press scales to 0.98', (tester) async {
    var taps = 0;
    await pumpScreen(
      tester,
      _page(AtchaButton.primary(label: 'Cevapla', onPressed: () => taps++)),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Cevapla')),
    );
    // Feedback within 100 ms of touch-down.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(_renderedScale(tester, 'Cevapla'), lessThan(1));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_renderedScale(tester, 'Cevapla'), 0.98);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_scaleOf(tester, 'Cevapla'), 1);
    expect(taps, 1);
  });

  testWidgets('reduced motion: no press scale', (tester) async {
    await pumpScreen(
      tester,
      _page(AtchaButton.primary(label: 'Cevapla', onPressed: () {})),
      reduceMotion: true,
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Cevapla')),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(_scaleOf(tester, 'Cevapla'), 1);
    await gesture.up();
  });

  testWidgets('semantics: enabled button exposes label and tap', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      _page(AtchaButton.primary(label: 'Cevapla', onPressed: () {})),
    );
    expect(tester.getSize(find.byType(AtchaButton)).height, 56);
    expect(
      tester.getSemantics(_buttonNode),
      matchesSemantics(
        label: 'Cevapla',
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        isFocusable: true,
        hasTapAction: true,
        hasFocusAction: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('disabled: no tap action, 38% opacity', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      _page(const AtchaButton.primary(label: 'Gönder', onPressed: null)),
    );
    expect(
      tester.getSemantics(_buttonNode),
      matchesSemantics(label: 'Gönder', isButton: true, hasEnabledState: true),
    );
    final opacity = tester.widget<AnimatedOpacity>(
      find.descendant(
        of: find.byType(AtchaButton),
        matching: find.byType(AnimatedOpacity),
      ),
    );
    expect(opacity.opacity, 0.38);
    handle.dispose();
  });

  testWidgets('loading: keeps width, ignores taps, announces loading', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    Widget build({required bool loading}) => _page(
      AtchaButton.primary(
        label: 'Gönder',
        expand: false,
        loading: loading,
        onPressed: () => taps++,
      ),
    );
    await pumpScreen(tester, build(loading: false));
    final idleSize = tester.getSize(find.byType(AtchaButton));
    await pumpScreen(tester, build(loading: true));
    expect(tester.getSize(find.byType(AtchaButton)), idleSize);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.byType(AtchaButton), warnIfMissed: false);
    expect(taps, 0);
    expect(
      tester.getSemantics(_buttonNode),
      matchesSemantics(
        label: 'Gönder',
        value: 'Yükleniyor',
        isButton: true,
        hasEnabledState: true,
      ),
    );
    handle.dispose();
  });

  testWidgets('hit target is at least 48x48 for a tertiary button', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _page(AtchaButton.tertiary(label: 'Geç', onPressed: () {})),
    );
    final size = tester.getSize(find.byType(AtchaButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
