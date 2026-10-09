import 'package:atcha/design/design.dart';
import 'package:atcha/features/safety/legal_acceptance.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

void main() {
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('legal sheet has readable choices and needs both in $variant', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const ColoredBox(
          color: Color(0xFF361A20),
          child: LegalAcceptanceSheet(),
        ),
        variant: variant,
      );
      // Reproduces the colored bottom-sheet background that hid Material ink.
      expect(tester.takeException(), isNull);
      expect(find.text('Kullanım Koşulları'), findsOneWidget);
      expect(find.text('Gizlilik Politikası'), findsOneWidget);
      final checkboxes = find.byType(CheckboxListTile);
      expect(checkboxes, findsNWidgets(2));
      expect(tester.widget<CheckboxListTile>(checkboxes.at(0)).value, false);
      expect(tester.widget<CheckboxListTile>(checkboxes.at(1)).value, false);
      final confirm = find.widgetWithText(AtchaButton, 'Onayla ve devam et');
      expect(tester.widget<AtchaButton>(confirm).onPressed, isNull);
      await tester.tap(checkboxes.at(0));
      await tester.pump();
      expect(tester.widget<AtchaButton>(confirm).onPressed, isNull);
      await tester.tap(checkboxes.at(1));
      await tester.pump();
      expect(tester.widget<AtchaButton>(confirm).onPressed, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }
}
