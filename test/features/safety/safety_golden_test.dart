@Tags(['golden'])
library;

import 'dart:ui' show Tristate;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/safety/report_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden.dart' show settleImages;
import '../../helpers/pump.dart';

/// The report screen in the board's language, in both looks.
/// Output: test/features/safety/goldens/*.png.
void main() {
  Future<void> pumpReport(
    WidgetTester tester, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    bool forGolden = true,
  }) => pumpScreen(
    tester,
    const ProviderScope(child: ReportScreen()),
    variant: variant,
    textScale: textScale,
    forGolden: forGolden,
  );

  Future<void> expectGolden(WidgetTester tester, String name) async {
    await tester.pump(const Duration(milliseconds: 400));
    await settleImages(tester);
    try {
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/${name}_standard.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  }

  for (final (look, variant) in [
    ('wine', AtchaThemeVariant.red),
    ('sun', AtchaThemeVariant.yellow),
  ]) {
    testWidgets('report, nothing chosen · $look', (tester) async {
      await pumpReport(tester, variant: variant);
      await expectGolden(tester, 'report_empty_$look');
    });
  }

  testWidgets('report, a reason chosen, a few words', (tester) async {
    await pumpReport(tester);
    await tester.tap(find.text('Baskı veya tehdit'));
    await tester.enterText(find.byType(TextField), 'Kısa bir not.');
    await expectGolden(tester, 'report_chosen_wine');
  });

  testWidgets('report, text 2.0', (tester) async {
    await pumpReport(tester, textScale: 2);
    await expectGolden(tester, 'report_text2x_wine');
  });

  testWidgets('choosing a reason is one at a time and can be undone', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpReport(tester, forGolden: false);
    bool selected(String label) =>
        tester
            .getSemantics(find.bySemanticsLabel(label))
            .getSemanticsData()
            .flagsCollection
            .isSelected ==
        Tristate.isTrue;
    await tester.tap(find.text('Spam'));
    await tester.pump();
    expect(selected('Spam'), isTrue);
    await tester.tap(find.text('Başka bir neden'));
    await tester.pump();
    expect(selected('Spam'), isFalse);
    expect(selected('Başka bir neden'), isTrue);
    await tester.tap(find.text('Başka bir neden'));
    await tester.pump();
    expect(selected('Başka bir neden'), isFalse);
    handle.dispose();
  });
}
