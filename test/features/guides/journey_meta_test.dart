import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/guides/presentation/guides_screen.dart';
import 'package:atcha/features/guides/presentation/journey_meta.dart';
import 'package:atcha/features/play/presentation/hub/hub_cards.dart';
import 'package:atcha/features/play/presentation/hub/hub_sections.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_guides_repository.dart';
import '../../helpers/pump.dart';

GuideSummary _guide(
  String id, {
  required String title,
  int minutes = 5,
  int steps = 4,
  bool locked = false,
  String? active,
  int completed = 0,
}) => GuideSummary.fromJson({
  ...GuideFixtures.summaryJson(
    id: id,
    locked: locked,
    premium: locked,
    activeSession: active,
    completed: completed,
  ),
  'title': {'tr': title},
  'minutes': minutes,
  'step_count': steps,
});

void main() {
  // The slots: how long and how many steps sit in the same places whatever the
  // words around them (a one-word title, a long two-line one).
  final shortGuide = _guide('a', title: 'Teşekkür');
  final longGuide = _guide(
    'b',
    title: 'Günün sonunda, yatmadan önce birlikte beş dakika',
    minutes: 15,
    steps: 12,
  );

  Rect rectOf(WidgetTester t, String text) => t.getRect(find.text(text));

  for (final scale in [1.0, 1.5, 2.0]) {
    testWidgets('shelf cards keep duration and steps in the same slots '
        '(text ${scale}x)', (tester) async {
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: ShelfOrGrid(
            side: 0,
            itemWidth: 230,
            equalHeight: true,
            children: [
              GuideCard(guide: shortGuide, onPressed: () {}),
              GuideCard(guide: longGuide, onPressed: () {}),
            ],
          ),
        ),
        textScale: scale,
        device: AtchaDevice.small,
      );
      expect(tester.takeException(), isNull);
      // A fact is a chip as wide as its widest plausible words: it begins at
      // one offset from its card's left edge and is one width on every card
      // (the words sit centred in it).
      Rect chip(String text) => tester.getRect(
        find
            .ancestor(of: find.text(text), matching: find.byType(Container))
            .first,
      );
      final shortDur = chip('5 dk');
      final longDur = chip('15 dk');
      final shortSteps = chip('4 adım');
      final longSteps = chip('12 adım');
      final card = find.byType(GuideCard);
      final shortLeft = tester.getRect(card.at(0)).left;
      final longLeft = tester.getRect(card.at(1)).left;
      expect(shortDur.left - shortLeft, closeTo(longDur.left - longLeft, 0.01));
      expect(
        shortSteps.left - shortLeft,
        closeTo(longSteps.left - longLeft, 0.01),
      );
      expect(shortDur.width, closeTo(longDur.width, 0.01));
      expect(shortSteps.width, closeTo(longSteps.width, 0.01));
      // Within a card the two share a baseline (until large text puts the
      // second under the first).
      if (scale == 1) {
        expect(shortDur.top, shortSteps.top);
        expect(longDur.top, longSteps.top);
      } else {
        expect(shortSteps.top, greaterThanOrEqualTo(shortDur.top));
      }
      // Cards of one shelf are as tall as the tallest.
      expect(
        tester.getSize(card.at(0)).height,
        tester.getSize(card.at(1)).height,
      );
    });
  }

  testWidgets('a journey row keeps its slots and never wraps its facts', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Column(
        children: [
          GuideRow(guide: shortGuide, onPressed: () {}),
          GuideRow(guide: longGuide, onPressed: () {}),
        ],
      ),
      textScale: 2,
      device: AtchaDevice.small,
    );
    expect(tester.takeException(), isNull);
    // One line each: the labels are not broken across lines.
    for (final label in ['5 dk', '4 adım', '15 dk', '12 adım']) {
      expect(
        tester.getSize(find.text(label)).height,
        lessThan(40),
        reason: label,
      );
    }
    expect(rectOf(tester, '5 dk').left, rectOf(tester, '15 dk').left);
    expect(rectOf(tester, '4 adım').left, rectOf(tester, '12 adım').left);
  });

  group('the state, kept apart from the facts', () {
    testWidgets('nothing when not begun, a ring and 3/7 while open', (
      tester,
    ) async {
      final open = _guide('c', title: 'Açık', active: 'sess');
      await pumpScreen(
        tester,
        Column(
          children: [
            GuideRow(guide: shortGuide, onPressed: () {}),
            GuideRow(
              guide: open,
              progress: const JourneyProgress(done: 3, total: 7),
              onPressed: () {},
            ),
          ],
        ),
        device: AtchaDevice.small,
      );
      expect(find.text('3/7'), findsOneWidget);
      // The facts of the open journey sit where they do on the other row.
      expect(
        tester.getRect(find.text('5 dk').at(0)).left,
        tester.getRect(find.text('5 dk').at(1)).left,
      );
      expect(
        tester.getRect(find.text('4 adım').at(0)).left,
        tester.getRect(find.text('4 adım').at(1)).left,
      );
    });

    testWidgets('the featured card and the intro spell it out', (tester) async {
      await pumpScreen(
        tester,
        const Column(
          children: [
            JourneyMeta(
              minutes: 10,
              steps: 6,
              progress: JourneyProgress(done: 2, total: 6),
              wide: true,
              showBar: true,
            ),
            JourneyMeta(minutes: 10, steps: 6, done: true, wide: true),
          ],
        ),
      );
      expect(find.text('Devam ediyor 2/6'), findsOneWidget);
      expect(find.text('Tamamladınız'), findsOneWidget);
      expect(find.byType(JourneyBar), findsOneWidget);
    });

    testWidgets('at large text the state takes its own line, the facts keep '
        'their size', (tester) async {
      await pumpScreen(
        tester,
        const JourneyMeta(
          minutes: 7,
          steps: 4,
          progress: JourneyProgress(done: 2, total: 4),
          wide: true,
        ),
        textScale: 2,
        device: AtchaDevice.small,
      );
      expect(tester.takeException(), isNull);
      // 12 pt footnote at 2x is a 24 pt line: the facts are not scaled down.
      expect(tester.getSize(find.text('7 dk')).height, greaterThan(24));
      final facts = tester.getRect(find.text('7 dk'));
      final state = tester.getRect(find.text('Devam ediyor 2/4'));
      expect(state.top, greaterThan(facts.bottom - 1));
    });

    testWidgets('a locked journey shows Atcha+ and nothing about progress', (
      tester,
    ) async {
      final locked = _guide('d', title: 'Kilitli', locked: true);
      await pumpScreen(
        tester,
        GuideRow(guide: locked, onPressed: () {}),
        device: AtchaDevice.small,
      );
      expect(find.text('Atcha+'), findsOneWidget);
      expect(find.textContaining('Devam'), findsNothing);
    });
  });

  test(
    'the progress of an open session, and what it needs to mean something',
    () {
      final summary = GuideSessionSummary(
        id: 's',
        guideId: 'g',
        total: 7,
        myAnswered: 3,
        partnerAnswered: 5,
        createdAt: DateTime(2026, 10),
      );
      final p = JourneyProgress.of(summary);
      expect((p.done, p.total, p.partnerDone), (3, 7, 5));
      expect(p.known, isTrue);
      expect(p.value, closeTo(3 / 7, 1e-9));
      expect(const JourneyProgress(done: 0, total: 0).known, isFalse);
      expect(const JourneyProgress(done: 9, total: 7).value, 1);
    },
  );
}
