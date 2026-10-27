// 1.1 retouch, the pieces that are not a whole screen: the bar that stays, the
// party, and the faces that look over the day's card.
import 'dart:convert';

import 'package:atcha/design/atolye/atolye.dart';
import 'package:atcha/features/session/presentation/avatar_providers.dart';
import 'package:atcha/features/today/presentation/widgets/today_peek.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump.dart';
import 'play/play_test_harness.dart';

/// A 1 x 1 transparent PNG.
final _photo = MemoryImage(
  base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
    '60e6kgAAAABJRU5ErkJggg==',
  ),
);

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

  group('the faces over the day\'s card (TodayPeek)', () {
    Future<void> pump(
      WidgetTester tester, {
      required bool photos,
      AtPeekWho who = AtPeekWho.both,
    }) async {
      final kit = PlayKit();
      await pumpScreen(
        tester,
        ProviderScope(
          overrides: [
            ...await kit.overrides(),
            if (photos) ...[
              myAvatarImageProvider.overrideWith((ref) => _photo),
              partnerAvatarImageProvider.overrideWith((ref) => _photo),
            ],
          ],
          child: Scaffold(
            body: Padding(
              padding: const EdgeInsets.fromLTRB(24, 160, 24, 0),
              child: AtPaper(
                under: [TodayPeek(who: who)],
                child: const SizedBox(height: 120),
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets(
      'with photos in the database, it is their photos that look over',
      (tester) async {
        await pump(tester, photos: true);
        expect(find.byType(AtFace), findsNWidgets(2));
        // Whole faces clear of the card: the photo's top is above the card's.
        final card = tester.getTopLeft(find.byType(AtPaper)).dy;
        for (final e in find.byType(AtFace).evaluate()) {
          final rect = tester.getRect(find.byWidget(e.widget));
          expect(rect.top, lessThan(card));
          expect(rect.top + rect.height * .8, lessThan(card + 8));
        }
      },
    );

    testWidgets('without photos the cast busts look over, chin and all', (
      tester,
    ) async {
      await pump(tester, photos: false);
      expect(find.byType(AtFace), findsNothing);
      final busts = find.byWidgetPredicate(
        (w) =>
            w is Image &&
            w.image is AssetImage &&
            (w.image as AssetImage).assetName.contains('bust_'),
      );
      expect(busts, findsNWidgets(2));
      final card = tester.getTopLeft(find.byType(AtPaper)).dy;
      for (final e in busts.evaluate()) {
        final rect = tester.getRect(find.byWidget(e.widget));
        // More than half of a bust is over the edge: the chin is above it.
        expect(card - rect.top, greaterThan(rect.height * .5));
      }
    });

    testWidgets('a photo needs less room above the card than a bust', (
      tester,
    ) async {
      var reserved = 0.0;
      Future<double> reserveWith(bool photos) async {
        final kit = PlayKit();
        await pumpScreen(
          tester,
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              ...await kit.overrides(),
              if (photos) ...[
                myAvatarImageProvider.overrideWith((ref) => _photo),
                partnerAvatarImageProvider.overrideWith((ref) => _photo),
              ],
            ],
            child: Consumer(
              builder: (context, ref, _) {
                reserved = TodayPeek.reserve(ref, AtPeekWho.both);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        await tester.pump();
        return reserved;
      }

      final withPhotos = await reserveWith(true);
      final withBusts = await reserveWith(false);
      expect(withPhotos, lessThan(withBusts));
    });
  });
}
