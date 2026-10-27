import 'package:atcha/design/art/art.dart';
import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/domain/review_stage.dart';
import 'package:atcha/features/monthly_review/presentation/widgets/postcard.dart';
import 'package:atcha/features/monthly_review/presentation/widgets/review_path.dart';
import 'package:atcha/features/monthly_review/presentation/widgets/review_seal.dart';
import 'package:atcha/features/monthly_review/presentation/widgets/step_composers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  testWidgets('five hearts, said as words: tapping one says its word and '
      'never shows a number', (tester) async {
    int? chosen;
    await pumpScreen(
      tester,
      StatefulBuilder(
        builder: (context, set) => Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: HeartWordScale(
              value: chosen,
              onChanged: (v) => set(() => chosen = v),
            ),
          ),
        ),
      ),
    );
    for (var i = 1; i <= 5; i++) {
      expect(key('monthly-heart-$i'), findsOneWidget);
    }
    for (final w in heartWords) {
      expect(
        find.text(w),
        findsNothing,
        reason: 'nothing said before a choice',
      );
    }
    await tester.tap(key('monthly-heart-1'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hiç'), findsOneWidget);
    await tester.tap(key('monthly-heart-5'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Hemen hep'), findsOneWidget);
    expect(chosen, 5);
    for (var d = 0; d <= 5; d++) {
      expect(find.text('$d'), findsNothing);
    }
    // Each heart is announced by its word.
    expect(find.bySemanticsLabel('Nadiren'), findsOneWidget);
  });

  testWidgets('the path carries a word for where you are, and its chapters', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpScreen(
      tester,
      const Scaffold(
        body: Padding(
          padding: EdgeInsets.all(24),
          child: ReviewPath(stage: ReviewStage.answering, step: 2),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Cevaplar · 3 / 8'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Bu Ay Biz yolu: Cevaplar · 3 / 8'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('reduced motion: the path and the seal show their end state '
      'at once', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Column(
          children: [
            ReviewPath(stage: ReviewStage.summary),
            ReviewSeal(
              level: SealLevel.full,
              month: 'Ekim',
              year: '2026',
              pressIn: true,
            ),
          ],
        ),
      ),
      reduceMotion: true,
    );
    await tester.pump(const Duration(milliseconds: 130));
    expect(tester.takeException(), isNull);
    expect(find.text('Ekim'), findsOneWidget);
  });

  testWidgets('the seal lands with the success haptic, once, and not when '
      'it is empty', (tester) async {
    final haptics = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'HapticFeedback.vibrate') {
          haptics.add('${call.arguments}');
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpScreen(
      tester,
      const Scaffold(
        body: ReviewSeal(level: SealLevel.none, month: 'Ekim', pressIn: true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(haptics, isEmpty);
    await pumpScreen(
      tester,
      const Scaffold(
        body: ReviewSeal(level: SealLevel.full, month: 'Ekim', pressIn: true),
      ),
    );
    await tester.pump(const Duration(milliseconds: 700));
    expect(haptics, contains('HapticFeedbackType.mediumImpact'));
    expect(
      haptics.where((h) => h == 'HapticFeedbackType.mediumImpact'),
      hasLength(1),
    );
  });

  group('the postcard', () {
    MonthlyCard card({
      List<CardWord> words = const [],
      List<CardPromise> promises = const [],
      String scene = 'lying',
      String? topic = 'lod_01',
      SealLevel seal = SealLevel.full,
    }) => MonthlyCard(
      id: 'c',
      month: DateTime.utc(2026, 10),
      scene: scene,
      seal: seal,
      words: words,
      promises: promises,
      topic: topic,
    );

    Future<void> pump(
      WidgetTester tester,
      MonthlyCard c, {
      bool compact = false,
    }) => pumpScreen(
      tester,
      Scaffold(
        body: Center(
          child: Postcard(card: c, width: 300, compact: compact),
        ),
      ),
    );

    testWidgets('only the couple\'s own words: the two words, the topic and '
        'the promises', (tester) async {
      await pump(
        tester,
        card(
          words: const [
            CardWord(mine: true, text: 'Yoğun'),
            CardWord(mine: false, text: 'Tatlı'),
          ],
          promises: const [
            CardPromise(mine: true, key: 'opn_12', text: 'Pazar akşamı plan'),
          ],
        ),
      );
      expect(find.textContaining('Yoğun'), findsOneWidget);
      expect(find.textContaining('Tatlı'), findsOneWidget);
      expect(find.text('Konuştuğunuz: Ortak sorumluluklar'), findsOneWidget);
      expect(find.text('Pazar akşamı plan'), findsOneWidget);
      // No score, no count, no streak, no rarity.
      for (final word in ['puan', '%', 'seri', 'nadir', 'Seviye']) {
        expect(find.textContaining(word), findsNothing, reason: word);
      }
      expect(find.text('Atcha'), findsNothing);
    });

    testWidgets('a card with no shared words simply omits the line', (
      tester,
    ) async {
      await pump(tester, card(topic: 'none'));
      expect(find.textContaining('Konuştuğunuz'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a scene this build does not know falls back to the '
        'month\'s own', (tester) async {
      await pump(tester, card(scene: 'a_future_scene'));
      expect(tester.takeException(), isNull);
      expect(find.byType(LoveFigure), findsOneWidget);
    });

    testWidgets('compact: scene, month and words only', (tester) async {
      await pump(
        tester,
        card(
          words: const [CardWord(mine: true, text: 'Yoğun')],
          promises: const [
            CardPromise(mine: true, key: 'opn_12', text: 'Pazar akşamı plan'),
          ],
        ),
        compact: true,
      );
      expect(find.text('Pazar akşamı plan'), findsNothing);
      expect(find.textContaining('Konuştuğunuz'), findsNothing);
      expect(find.textContaining('Yoğun'), findsOneWidget);
    });

    testWidgets('shared as a picture it carries the Atcha mark', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        Scaffold(
          body: Center(
            child: Postcard(card: card(), width: 300, forShare: true),
          ),
        ),
      );
      expect(find.text('Atcha'), findsOneWidget);
    });
  });

  test('a text composer appends starters and keeps within its limit', () {
    final c = TextEditingController(text: 'Bana çay yaptı');
    TextComposer.insert(c, 'Beni güldürdü', maxChars: 500);
    expect(c.text, 'Bana çay yaptı, beni güldürdü');
    TextComposer.insert(c, 'Uzun bir şey', maxChars: 20);
    expect(c.text.characters.length, lessThanOrEqualTo(20));
    expect(reviewItems['opn_01']!.maxChars, 40);
  });
}
