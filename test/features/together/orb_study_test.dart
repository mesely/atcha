@Tags(['golden'])
library;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/together/domain/together.dart';
import 'package:atcha/features/together/presentation/mood_orb.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// The five pearls of Günün hâli at study size and at the size they are
/// used, in both worlds, the way a painter keeps a palette sheet.
void main() {
  installTolerantGoldenComparator();
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('mood pearls ${variant.name}', (tester) async {
      await pumpScreen(
        tester,
        Scaffold(
          backgroundColor: Colors.transparent,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final selected in [false, true]) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final m in Mood.values)
                        MoodOrb(m, size: 64, selected: selected),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final m in Mood.values)
                        MoodOrb(m, size: 34, selected: selected),
                    ],
                  ),
                  const SizedBox(height: 32),
                ],
              ],
            ),
          ),
        ),
        variant: variant,
        forGolden: true,
      );
      await expectLater(
        find.byType(WidgetsApp).first,
        matchesGoldenFile('goldens/orb_study_${variant.name}.png'),
      );
      debugDisableShadows = true;
    });
  }
}
