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
      final adult = find.text('18 yaşındayım veya daha büyüğüm.');
      final terms = find.text('Kullanım Koşullarını kabul ediyorum.');
      expect(adult, findsOneWidget);
      expect(terms, findsOneWidget);
      final confirm = find.widgetWithText(AtButton, 'Onayla ve devam et');
      expect(tester.widget<AtButton>(confirm).onPressed, isNull);
      await tester.tap(adult);
      await tester.pump();
      expect(tester.widget<AtButton>(confirm).onPressed, isNull);
      await tester.tap(terms);
      await tester.pump();
      expect(tester.widget<AtButton>(confirm).onPressed, isNotNull);
      // Each is a toggle again: taking one back disables the button.
      await tester.tap(adult);
      await tester.pump();
      expect(tester.widget<AtButton>(confirm).onPressed, isNull);
      expect(tester.takeException(), isNull);
    });
  }
}
