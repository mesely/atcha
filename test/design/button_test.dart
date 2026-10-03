import 'package:atcha/design/art/art.dart';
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

/// The scale the press is heading to (the widget's target).
double _scaleOf(WidgetTester tester, String label) => tester
    .widget<AtchaPressScale>(
      find.ancestor(
        of: find.text(label),
        matching: find.byType(AtchaPressScale),
      ),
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
                  matching: find.byType(AtchaPressScale),
                )
                .first,
            matching: find.byType(ScaleTransition),
          )
          .first,
    )
    .scale
    .value;

void main() {
  final pressScale = AtchaMotion.standard.pressScale;

  testWidgets('tap fires once, press sinks, release springs back', (
    tester,
  ) async {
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
    expect(_renderedScale(tester, 'Cevapla'), pressScale);
    await gesture.up();
    await tester.pump(const Duration(milliseconds: 200));
    expect(_scaleOf(tester, 'Cevapla'), 1);
    // The spring has settled back to rest.
    await tester.pump(const Duration(milliseconds: 600));
    expect(_renderedScale(tester, 'Cevapla'), closeTo(1, 0.002));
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
    expect(_renderedScale(tester, 'Cevapla'), 1);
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

  testWidgets('disabled: no tap action, muted label and veil', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      _page(const AtchaButton.primary(label: 'Gönder', onPressed: null)),
    );
    expect(
      tester.getSemantics(_buttonNode),
      matchesSemantics(label: 'Gönder', isButton: true, hasEnabledState: true),
    );
    // The label recedes to 42 % of the ink; the pill becomes a faint veil.
    final label = tester.widget<Text>(find.text('Gönder'));
    expect(label.style!.color!.a, closeTo(0.42, 0.01));
    final pill = tester.widget<AnimatedContainer>(
      find.descendant(
        of: find.byType(AtchaButton),
        matching: find.byType(AnimatedContainer),
      ),
    );
    final decoration = pill.decoration! as BoxDecoration;
    expect(decoration.gradient, isNull);
    expect(decoration.color!.a, lessThan(0.15));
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
    expect(find.byType(AtchaPairLoader), findsOneWidget);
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
