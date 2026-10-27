import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/domain/review_stage.dart';
import 'package:atcha/features/monthly_review/presentation/widgets/bab_frame.dart';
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
  testWidgets('five places to stand, ends said in words: tapping one lifts it '
      'and the screen reader hears its word', (tester) async {
    int? chosen;
    final semantics = tester.ensureSemantics();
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
    // The two ends are said in words under the tiles.
    expect(find.text('Hiç'), findsOneWidget);
    expect(find.text('Hemen hep'), findsOneWidget);
    expect(chosen, isNull);
    await tester.tap(key('monthly-heart-1'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(chosen, 1);
    await tester.tap(key('monthly-heart-5'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(chosen, 5);
    // Each tile is announced by its word, never by its number.
    expect(find.bySemanticsLabel('Nadiren'), findsOneWidget);
    expect(find.bySemanticsLabel('Ara sıra'), findsOneWidget);
    expect(find.bySemanticsLabel('Sık sık'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('the bar carries a word for where you are, and its chapters', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpScreen(
      tester,
      Builder(
        builder: (context) => Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: BabSegments(
              fill: barFill(ReviewStage.answering, step: 2) ?? 0,
              label: pathCaption(context, ReviewStage.answering, step: 2),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.bySemanticsLabel('Bu Ay Biz yolu: Cevaplar · 3 / 8'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  test('six segments: the introduction, the private steps a step at a time, '
      'the envelope and the opening; nothing after', () {
    expect(barFill(ReviewStage.intro), 1);
    expect(barFill(ReviewStage.answering), closeTo(1.375, 1e-9));
    expect(barFill(ReviewStage.answering, step: 7), 4);
    expect(barFill(ReviewStage.waiting), 5);
    expect(barFill(ReviewStage.reveal), 6);
    for (final s in [
      ReviewStage.topic,
      ReviewStage.pause,
      ReviewStage.afterTalk,
      ReviewStage.summary,
    ]) {
      expect(barFill(s), isNull, reason: '$s');
    }
    // It only ever moves forward through the steps.
    var last = 0.0;
    for (var i = 0; i < 8; i++) {
      final v = barFill(ReviewStage.answering, step: i)!;
      expect(v, greaterThan(last));
      last = v;
    }
  });

  testWidgets('reduced motion: the bar and the seal show their end state '
      'at once', (tester) async {
    await pumpScreen(
      tester,
      const Scaffold(
        body: Column(
          children: [
            BabSegments(fill: 6),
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
    expect(find.textContaining('EKİM'), findsOneWidget);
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
      bool brief = false,
    }) => pumpScreen(
      tester,
      Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: Postcard(card: c, width: 300, brief: brief),
          ),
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
      expect(find.byType(BabScene), findsOneWidget);
    });

    testWidgets('brief: scene, month and words only', (tester) async {
      await pump(
        tester,
        card(
          words: const [CardWord(mine: true, text: 'Yoğun')],
          promises: const [
            CardPromise(mine: true, key: 'opn_12', text: 'Pazar akşamı plan'),
          ],
        ),
        brief: true,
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
