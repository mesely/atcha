import 'package:atcha/core/supabase/failure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump.dart';
import 'fake_review_repository.dart';
import 'review_harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

void main() {
  group('Keşfet entry', () {
    testWidgets('ordinary days: nothing, and nothing is read from the server', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository();
      await pumpEntry(tester, repo: repo, now: quietNow);
      expect(key('monthly-entry'), findsNothing);
      expect(key('monthly-today-line'), findsNothing);
      expect(repo.calls, isEmpty);
    });

    testWidgets('the last five days: a calm invitation, no countdown, no '
        'urgency', (tester) async {
      await pumpEntry(tester, repo: FakeMonthlyReviewRepository());
      expect(
        find.text('Ekim nasıl geçti?', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Yaklaşık 6 dakika'), findsNothing);
      expect(find.text('Başlayalım'), findsOneWidget);
      for (final shout in ['SON', 'KAÇIRMA', 'gün kaldı', 'Son ', '!']) {
        expect(find.textContaining(shout), findsNothing, reason: shout);
      }
      // The thin line under Today's closure says the same, quietly.
      expect(key('monthly-today-line'), findsOneWidget);
    });

    testWidgets('tapping opens the review of the window\'s month', (
      tester,
    ) async {
      await pumpEntry(tester, repo: FakeMonthlyReviewRepository());
      await tester.tap(key('monthly-entry-cta'));
      await tester.pumpAndSettle();
      expect(find.text('review 2026-10'), findsOneWidget);
    });

    testWidgets('"Bu ay değil" hides it for the month and tells no one', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository();
      await pumpEntry(tester, repo: repo);
      await tester.tap(key('monthly-entry-hide'));
      await settle(tester);
      expect(key('monthly-entry'), findsNothing);
      expect(key('monthly-today-line'), findsNothing);
      // Only a local note; the server heard nothing new (reads only).
      expect(
        repo.calls.where((c) => c != 'state' && c != 'cards'),
        isEmpty,
      );
    });

    testWidgets('a hidden month stays hidden after a restart', (tester) async {
      await pumpEntry(
        tester,
        repo: FakeMonthlyReviewRepository(),
        prefs: {'monthly_review_hidden_2026-10': true},
      );
      expect(key('monthly-entry'), findsNothing);
    });

    testWidgets('begun, waiting, open, ready to talk: each says where you '
        'are', (tester) async {
      final begun = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true;
      await pumpEntry(tester, repo: begun);
      expect(
        find.text('Kaldığınız yerden devam edebilirsiniz', findRichText: true),
        findsOneWidget,
      );

      final waiting = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true;
      await pumpEntry(tester, repo: waiting);
      expect(key('monthly-entry-waiting'), findsOneWidget);
      expect(
        find.text('Sen bitirdin', findRichText: true),
        findsOneWidget,
      );
      // Nothing is asked of you while you wait: not on Today either.
      expect(key('monthly-today-line'), findsNothing);

      final opened = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true;
      await pumpEntry(tester, repo: opened);
      expect(
        find.descendant(
          of: key('monthly-entry'),
          matching: find.text('Cevaplar açıldı', findRichText: true),
        ),
        findsOneWidget,
      );
      expect(key('monthly-today-line'), findsOneWidget);

      final talk = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..topic = 'none';
      await pumpEntry(tester, repo: talk);
      expect(
        find.text('Birlikte konuşmak ister misiniz?', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('a month that is finished for you is not promoted again', (
      tester,
    ) async {
      final done = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..meDone = true;
      await pumpEntry(tester, repo: done);
      expect(key('monthly-entry'), findsNothing);
      expect(key('monthly-entry-quiet'), findsNothing);
      expect(key('monthly-today-line'), findsNothing);
    });

    testWidgets('the two days after: a quiet row, not a card, not on Today', (
      tester,
    ) async {
      await pumpEntry(
        tester,
        repo: FakeMonthlyReviewRepository(),
        now: DateTime.utc(2026, 11, 1, 9),
      );
      expect(key('monthly-entry'), findsNothing);
      expect(key('monthly-entry-quiet'), findsOneWidget);
      expect(
        find.text('Ekim’e dönüp bakmak için biraz daha vaktiniz var'),
        findsOneWidget,
      );
      expect(key('monthly-today-line'), findsNothing);
    });

    testWidgets('after the grace days it is gone again', (tester) async {
      await pumpEntry(
        tester,
        repo: FakeMonthlyReviewRepository(),
        now: DateTime.utc(2026, 11, 3, 9),
      );
      expect(key('monthly-entry-quiet'), findsNothing);
      expect(key('monthly-entry'), findsNothing);
    });

    testWidgets('a failed read shows nothing rather than an error', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..failure = const OfflineFailure();
      await pumpEntry(tester, repo: repo);
      expect(key('monthly-entry'), findsNothing);
      expect(tester.takeException(), isNull);
    });

    for (final (name, device, scale) in [
      ('compact', AtchaDevice.small, 1.0),
      ('compact at 2x text', AtchaDevice.small, 2.0),
    ]) {
      testWidgets('$name: the card does not overflow', (tester) async {
        await pumpEntry(
          tester,
          repo: FakeMonthlyReviewRepository(),
          device: device,
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(key('monthly-entry-cta'), findsOneWidget);
      });
    }
  });
}
