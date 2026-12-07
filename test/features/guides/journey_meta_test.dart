import 'package:atcha/design/atolye/atolye.dart';
import 'package:atcha/features/guides/domain/guide.dart';
import 'package:atcha/features/guides/presentation/guide_screen.dart';
import 'package:atcha/features/guides/presentation/guides_screen.dart';
import 'package:atcha/features/guides/presentation/journey_meta.dart';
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

  testWidgets('a journey row says nothing of minutes or steps', (tester) async {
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
    for (final label in ['5 dk', '4 adım', '15 dk', '12 adım']) {
      expect(find.text(label), findsNothing, reason: label);
    }
    expect(find.byType(JourneyStateBadge), findsNothing);
  });

  group('the state, and only the state', () {
    testWidgets('nothing when not begun, a ring and a word while open; '
        'never a count in words', (tester) async {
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
      expect(find.text('Devam ediyor'), findsOneWidget);
      expect(find.textContaining('3/7'), findsNothing);
      expect(find.byType(JourneyStateBadge), findsOneWidget);
    });

    testWidgets('the featured card and the intro show the bar', (tester) async {
      await pumpScreen(
        tester,
        const Column(
          children: [
            JourneyMeta(
              progress: JourneyProgress(done: 2, total: 6),
              wide: true,
              showBar: true,
            ),
            JourneyMeta(done: true, wide: true),
          ],
        ),
      );
      // The bar says "in progress" on its own: no word beside it.
      expect(find.text('Devam ediyor'), findsNothing);
      expect(find.textContaining('2/6'), findsNothing);
      expect(find.text('Tamamladınız'), findsOneWidget);
      expect(find.byType(JourneyBar), findsOneWidget);
    });

    testWidgets('a journey not begun draws nothing', (tester) async {
      await pumpScreen(tester, const JourneyMeta());
      expect(const JourneyMeta().visible, isFalse);
      expect(find.byType(JourneyStateBadge), findsNothing);
    });

    testWidgets('a locked journey wears a quiet key, no progress', (
      tester,
    ) async {
      final locked = _guide('d', title: 'Kilitli', locked: true);
      await pumpScreen(
        tester,
        GuideRow(guide: locked, onPressed: () {}),
        device: AtchaDevice.small,
      );
      // A quiet key in the chevron's place (the Atcha+ tag is the
      // section's), so the title keeps the row's width; a screen reader
      // still hears that it is Atcha+.
      expect(find.text('Atcha+'), findsNothing);
      expect(
        find.byWidgetPredicate((w) => w is AtIcon && w.name == AtIcons.key),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(RegExp('Atcha\\+')), findsOneWidget);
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

  test('an intro that only says the promise again is left out', () {
    expect(
      introRepeats(
        'Önümüzdeki hafta için birbirinize birer küçük söz.',
        'Büyük vaatler yerine yapılabilir küçük şeyler. Bu rehberin sonunda '
            'ikinizin de önümüzdeki hafta için birer küçük sözü olacak.',
      ),
      isTrue,
    );
    expect(
      introRepeats(
        'Akşamları beş dakikalık küçük bir buluşma.',
        'Günün koşturmacasında birbirinize sadece "nasıldı?" diye sorup '
            'geçebiliyorsunuz.',
      ),
      isFalse,
    );
    // A short subtitle never makes the intro a repeat on a word or two.
    expect(
      introRepeats('Önce nasıl bir mola?', 'Önce nasıl bir mola?'),
      isFalse,
    );
  });
}
