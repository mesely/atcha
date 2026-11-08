// 1.1 retouch, the pieces that are not a whole screen: the bar that stays, the
// party.
import 'package:atcha/design/atolye/atolye.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';

void main() {
  group('the bar that stays (AtTabHeader)', () {
    Future<void> pumpPage(WidgetTester tester, {bool large = true}) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: CustomScrollView(
            slivers: [
              AtTabHeader(
                title: 'Keşfet',
                large: large,
                leading: const SizedBox.square(
                  key: ValueKey('lead'),
                  dimension: 44,
                ),
                trailing: const SizedBox.square(
                  key: ValueKey('trail'),
                  dimension: 44,
                ),
              ),
              SliverList(
                delegate: SliverChildListDelegate([
                  for (var i = 0; i < 40; i++)
                    SizedBox(height: 80, child: Text('satır $i')),
                ]),
              ),
            ],
          ),
        ),
      );
    }

    testWidgets('its buttons stay put while the page scrolls', (tester) async {
      await pumpPage(tester);
      final lead = tester.getTopLeft(find.byKey(const ValueKey('lead')));
      final trail = tester.getTopLeft(find.byKey(const ValueKey('trail')));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.getTopLeft(find.byKey(const ValueKey('lead'))), lead);
      expect(tester.getTopLeft(find.byKey(const ValueKey('trail'))), trail);
      expect(find.text('satır 0'), findsNothing, reason: 'the page moved');
    });

    testWidgets('one title at a time: big at the top, small once it scrolls', (
      tester,
    ) async {
      await pumpPage(tester);
      expect(find.text('Keşfet'), findsOneWidget);
      final big = tester.getSize(find.text('Keşfet'));
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Keşfet'), findsOneWidget);
      expect(tester.getSize(find.text('Keşfet')).height, lessThan(big.height));
    });

    testWidgets('a bar without a big title shows its own title always', (
      tester,
    ) async {
      await pumpPage(tester, large: false);
      expect(find.text('Keşfet'), findsOneWidget);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -300));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Keşfet'), findsOneWidget);
    });
  });

  group('the party (showAtCelebration)', () {
    Future<void> open(WidgetTester tester, {bool reduceMotion = false}) async {
      await pumpScreen(
        tester,
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showAtCelebration(
                  context,
                  line: 'Bugün de birlikteydiniz',
                  continueLabel: 'Devam',
                  semanticsLabel: 'Tebrikler. 7 gün üst üste',
                  count: 7,
                  countLabel: 'gün üst üste',
                  bonusTitle: 'Yeni yıldız: Güven',
                  bonusLine: 'Romantik konusunda',
                ),
                child: const Text('aç'),
              ),
            ),
          ),
        ),
        reduceMotion: reduceMotion,
      );
      await tester.tap(find.text('aç'));
      await tester.pump(const Duration(milliseconds: 100));
    }

    testWidgets('the streak counts up to its number and says what it is', (
      tester,
    ) async {
      await open(tester);
      // The numeral starts below the streak and reaches it.
      final early = int.parse(
        tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data ?? '')
            .firstWhere((t) => RegExp(r'^\d+$').hasMatch(t)),
      );
      expect(early, lessThan(7));
      await tester.pump(const Duration(milliseconds: 1500));
      expect(find.text('7'), findsOneWidget);
      expect(find.text('gün üst üste'), findsOneWidget);
      expect(find.text('Bugün de birlikteydiniz'), findsOneWidget);
      expect(find.text('Yeni yıldız: Güven'), findsOneWidget);
      expect(find.text('Romantik konusunda'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // One tap on Devam closes it.
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
      expect(find.text('7'), findsNothing);
    });

    testWidgets('under reduced motion it is the card alone, at its number', (
      tester,
    ) async {
      await open(tester, reduceMotion: true);
      expect(find.text('7'), findsOneWidget);
      await tester.tap(find.text('Devam'));
      await tester.pumpAndSettle();
      expect(find.text('7'), findsNothing);
    });

    testWidgets('it closes by itself', (tester) async {
      await open(tester);
      await tester.pump(const Duration(seconds: 6));
      await tester.pumpAndSettle();
      expect(find.text('7'), findsNothing);
    });
  });
}
