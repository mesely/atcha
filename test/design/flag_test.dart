import 'package:atcha/design/design.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/board_shot.dart';
import '../helpers/pump.dart';

/// The Red/Green flags: solid cloth on a pole, on the felt and on paper, in
/// both looks.
void main() {
  for (final variant in AtchaThemeVariant.values) {
    testWidgets('the red and the green flag, ${variant.name}', (tester) async {
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            final at = context.at;
            return Material(
              color: Colors.transparent,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 80, 24, 0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AtFelt(
                            radius: 22,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const AtFlag(green: false, height: 92),
                                const SizedBox(height: 14),
                                Text(
                                  'Kırmızı bayrak',
                                  style: AtType.rowTitle.copyWith(
                                    color: at.ivory,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AtPaper(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                const AtFlag(green: true, height: 92),
                                const SizedBox(height: 14),
                                Text(
                                  'Yeşil bayrak',
                                  style: AtType.rowTitle.copyWith(
                                    color: at.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        AtFlag(green: false, height: 44),
                        AtFlag(green: true, height: 44),
                        AtFlag(green: false, height: 24, planted: false),
                        AtFlag(green: true, height: 24, planted: false),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        variant: variant,
      );
      await tester.pump(const Duration(milliseconds: 300));
      await boardShot(tester, 'flags-${variant.name}');
      expect(find.byType(AtFlag), findsNWidgets(6));
      expect(tester.takeException(), isNull);
    });
  }
}
