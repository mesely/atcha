import 'dart:typed_data';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/core/text/tr_case.dart';
import 'package:atcha/design/design.dart' show AtIconButton, AtchaPressable;
import 'package:atcha/features/monthly_review/domain/review_items.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/year/year_screen.dart' show YearSharer;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_review_repository.dart';
import 'review_harness.dart';

Finder key(String k) => find.byKey(ValueKey(k));

/// Answers the step on screen the way a person would and moves on.
Future<void> answerStep(WidgetTester tester, ReviewItem item) async {
  switch (item.modality) {
    case ReviewModality.heart:
      await tester.tap(key('monthly-heart-4'));
    case ReviewModality.choice:
      await tester.tap(key('monthly-choice-0'));
    case ReviewModality.open || ReviewModality.word || ReviewModality.request:
      await tester.enterText(key('monthly-input'), 'Bir şeyler yazdım');
  }
  await settle(tester, 3);
  await tester.tap(key('monthly-next'));
  await settle(tester, 8);
}

Future<void> answerAll(WidgetTester tester) async {
  for (final k in testPlan) {
    await answerStep(tester, reviewItemOf(k)!);
  }
}

void main() {
  testWidgets('intro, then the first private step', (tester) async {
    final repo = FakeMonthlyReviewRepository();
    await pumpReview(tester, repo: repo);
    expect(find.text('Ekim nasıl geçti?', findRichText: true), findsOneWidget);
    expect(key('monthly-start'), findsOneWidget);
    await tester.tap(key('monthly-start'));
    await settle(tester);
    expect(repo.calls, contains('start'));
    expect(
      find.text('Bu ay anlaşıldığımı hissettim.', findRichText: true),
      findsOneWidget,
    );
    // The tile you pick is said as a word (on the paper below it and to a
    // screen reader), never as a number.
    await tester.tap(key('monthly-heart-4'));
    await settle(tester, 3);
    expect(find.text('SIK SIK'), findsOneWidget);
    expect(
      tester.widget<AtchaPressable>(key('monthly-heart-4')).semanticLabel,
      'Sık sık',
    );
  });

  testWidgets('answers are sent as you go, sealed on the last step, and the '
      'envelope waits for the partner', (tester) async {
    final repo = FakeMonthlyReviewRepository()..partnerStart(testPlan);
    await pumpReview(tester, repo: repo);
    await tester.tap(key('monthly-start'));
    await settle(tester);
    // The plan is the one the partner fixed first.
    expect(repo.plan, testPlan);
    await answerAll(tester);
    expect(repo.meSubmitted, isTrue);
    expect(repo.mine.keys.toSet(), testPlan.toSet());
    expect(
      find.text('Sen bitirdin', findRichText: true),
      findsOneWidget,
    );
    // No nudge, no "waiting for you" language, no countdown.
    expect(find.textContaining('bekliyor'), findsNothing);
    expect(find.textContaining('kaldı'), findsNothing);
  });

  testWidgets('the partner finishes: the answers open as two vantage points, '
      'then a topic, the talk, the wish and the card', (tester) async {
    final repo = FakeMonthlyReviewRepository()..partnerStart(testPlan);
    await pumpReview(tester, repo: repo);
    await tester.tap(key('monthly-start'));
    await settle(tester);
    await answerAll(tester);
    // The partner: close on one heart, far apart on another, one private.
    repo
      ..partnerAnswer(heart('rsp_02', 4))
      ..partnerAnswer(heart('tme_01', 1))
      ..partnerAnswer(heart('sup_01', 5))
      ..partnerAnswer(words('apr_03', 'Sabah çayı'))
      ..partnerAnswer(words('opn_02', 'Bursa', shared: false))
      ..partnerAnswer(heart('lod_01', 1, starred: true))
      ..partnerAnswer(words('opn_01', 'Tatlı'))
      ..partnerSubmit();
    await tester.pump(const Duration(seconds: 21)); // the quiet re-read
    await settle(tester);
    expect(find.text('CEVAPLAR AÇILDI'), findsOneWidget);
    expect(
      find.text('Aynı ayı iki bakıştan gördünüz', findRichText: true),
      findsOneWidget,
    );
    // Words, then the hearts as places to stand.
    expect(find.text('Tatlı'), findsOneWidget);
    expect(find.text('Burada yakın duruyorsunuz.'), findsWidgets);
    expect(find.text('Burada farklı yerlerde duruyorsunuz.'), findsWidgets);
    // The private one never appears, and nothing says anyone skipped.
    expect(find.text('Bursa'), findsNothing);
    expect(find.textContaining('atla'), findsNothing);
    // No score, no number, no difference.
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('uyum'), findsNothing);

    await tester.ensureVisible(key('monthly-reveal-next'));
    await tester.tap(key('monthly-reveal-next'));
    await settle(tester);
    // Suggestions by a visible rule; the starred one is among them.
    expect(
      find.text('Bu ay üzerine konuşmak ister misiniz?', findRichText: true),
      findsOneWidget,
    );
    expect(key('monthly-topic-lod_01'), findsOneWidget);
    await tester.tap(key('monthly-topic-lod_01'));
    await settle(tester, 3);
    await tester.tap(key('monthly-topic-confirm'));
    await settle(tester);
    expect(repo.topic, 'lod_01');

    // The app steps back.
    expect(
      find.text('Bir yere oturup konuşmak ister misiniz?', findRichText: true),
      findsOneWidget,
    );
    expect(find.textContaining('Telefon'), findsNothing);
    await tester.tap(key('monthly-talked'));
    await settle(tester);
    expect(repo.meDone, isTrue);

    // A wish and an intention, both optional.
    expect(find.text('Konuştuktan sonra', findRichText: true), findsOneWidget);
    await tester.enterText(key('monthly-wish'), 'Pazar akşamı plan yapalım.');
    await tester.tap(key('monthly-after-continue'));
    await settle(tester, 12);
    expect(repo.mine['opn_12']?.body, 'Pazar akşamı plan yapalım.');
    expect(repo.mine['opn_13'], isNull);

    // The card, half sealed: the partner has not tapped yet.
    expect(find.text('Ekim sizinle geçti', findRichText: true), findsOneWidget);
    expect(key('monthly-seal-caption'), findsOneWidget);
    final caption = tester.widget<Text>(key('monthly-seal-caption')).data;
    expect(caption, startsWith('İkiniz de “Konuştuk” deyince'));
    expect(find.text('Ayın özeti'), findsNothing);
    // The month in a few descriptive lines, further down.
    for (final label in [
      'Sorular ve cevaplarınız',
      'Burada farklı yerlerde durmuş olabilirsiniz',
      'Yeniden dönmek istediğiniz',
    ]) {
      await tester.scrollUntilVisible(
        find.text(trUpper(label)),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(trUpper(label)), findsOneWidget);
    }
  });

  testWidgets('choosing no topic is a fine answer', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true
      ..meSubmitted = true
      ..partnerSubmitted = true
      ..revealed = true;
    for (final k in testPlan) {
      repo.mine[k] = ReviewAnswer.skip(k);
      repo.theirs[k] = ReviewAnswer.skip(k);
    }
    await pumpReview(tester, repo: repo);
    // Nothing opened side by side: said without blame, topic can still be none.
    expect(
      find.text(
        'Bu ay ikinizin de cevapladığı bir soru yok. İsterseniz yine de birlikte bir şey '
        'konuşabilirsiniz.',
      ),
      findsOneWidget,
    );
    await tester.tap(key('monthly-reveal-next'));
    await settle(tester);
    await tester.tap(key('monthly-topic-continue'));
    await settle(tester);
    expect(repo.topic, 'none');
    expect(
      find.text(
        'Bu ay bir konu seçmediniz. İsterseniz serbestçe sohbet edebilirsiniz.',
      ),
      findsOneWidget,
    );
  });

  group('each state', () {
    testWidgets('offline on opening: a calm error and a way to try again', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..failure = const OfflineFailure();
      await pumpReview(tester, repo: repo);
      expect(
        find.text('Bu Ay Biz açılamadı', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('Bağlantı yok'), findsOneWidget);
      repo.failure = null;
      await tester.tap(find.text('Tekrar dene'));
      await settle(tester);
      expect(
        find.text('Ekim nasıl geçti?', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('sending fails: the step stays, the answer stays, it can be '
        'sent again', (tester) async {
      final repo = FakeMonthlyReviewRepository()..partnerStart(testPlan);
      await pumpReview(tester, repo: repo);
      await tester.tap(key('monthly-start'));
      await settle(tester);
      for (final k in testPlan.take(7)) {
        await answerStep(tester, reviewItemOf(k)!);
      }
      await tester.enterText(key('monthly-input'), 'Yoğun');
      await settle(tester, 3);
      repo.failure = const OfflineFailure();
      await tester.tap(key('monthly-next'));
      await settle(tester);
      expect(repo.meSubmitted, isFalse);
      expect(find.textContaining('Bağlantı yok'), findsOneWidget);
      expect(find.text('Gönder'), findsOneWidget);
      repo.failure = null;
      await tester.tap(key('monthly-next'));
      await settle(tester);
      expect(repo.meSubmitted, isTrue);
      expect(
        find.text('Sen bitirdin', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('the window is closed and nothing was begun: a quiet note, '
        'no "you missed it"', (tester) async {
      await pumpReview(
        tester,
        repo: FakeMonthlyReviewRepository(),
        now: DateTime.utc(2026, 11, 10, 9),
      );
      expect(
        find.text('Bu Ay Biz, her ayın son günlerinde açılır.'),
        findsOneWidget,
      );
      expect(find.textContaining('kaçır'), findsNothing);
      expect(key('monthly-start'), findsNothing);
    });

    testWidgets('the server closes it mid-way: said as what it is', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository(windowOpen: false);
      await pumpReview(tester, repo: repo);
      await tester.tap(key('monthly-start'));
      await settle(tester);
      expect(
        find.text('Bu Ay Biz, her ayın son günlerinde açılır.'),
        findsOneWidget,
      );
    });

    testWidgets('no partner yet: it is for the two of you', (tester) async {
      await pumpReview(
        tester,
        repo: FakeMonthlyReviewRepository(),
        session: UsSolo.session,
      );
      expect(
        find.text('Bu Ay Biz ikiniz için', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('the grace days: an unfinished month can still be finished', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true;
      repo.mine['rsp_02'] = heart('rsp_02', 3);
      await pumpReview(tester, repo: repo, now: DateTime.utc(2026, 11, 2, 9));
      // It resumes at the first step without an answer.
      expect(
        find.bySemanticsLabel('Bu Ay Biz yolu: Cevaplar · 2 / 8'),
        findsOneWidget,
      );
      expect(find.text('2 Kasım’a kadar açık.'), findsNothing);
    });

    testWidgets('after the window, a revealed month can still be talked '
        'about and sealed', (tester) async {
      final repo = FakeMonthlyReviewRepository(windowOpen: false)
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..topic = 'none';
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
        repo.theirs[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo, now: DateTime.utc(2026, 12, 20, 9));
      expect(
        find.text(
          'Bir yere oturup konuşmak ister misiniz?',
          findRichText: true,
        ),
        findsOneWidget,
      );
      await tester.tap(key('monthly-talked'));
      await settle(tester);
      expect(repo.meDone, isTrue);
    });

    testWidgets('already completed: straight to the sealed card', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..meDone = true
        ..partnerDone = true;
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
        repo.theirs[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo);
      expect(
        find.text('Ekim sizinle geçti', findRichText: true),
        findsOneWidget,
      );
      expect(
        tester.widget<Text>(key('monthly-seal-caption')).data,
        'İkiniz de konuştunuz, kartpostalınız tamam.',
      );
      expect(find.text('Saklayın'), findsOneWidget);
    });

    testWidgets('your tap is yours: the partner not having talked is only '
        'a half seal, never a reminder', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..meDone = true;
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
        repo.theirs[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo);
      expect(
        tester.widget<Text>(key('monthly-seal-caption')).data,
        startsWith('İkiniz de “Konuştuk” deyince'),
      );
      expect(find.textContaining('henüz'), findsNothing);
      expect(find.textContaining('bekl'), findsNothing);
    });
  });

  group('the private steps', () {
    testWidgets('a skip is a row with no value; a private answer is sent '
        'unshared; going back keeps what you chose', (tester) async {
      final repo = FakeMonthlyReviewRepository()..partnerStart(testPlan);
      await pumpReview(tester, repo: repo);
      await tester.tap(key('monthly-start'));
      await settle(tester);
      // Step 1: a heart, starred, kept private.
      await tester.tap(key('monthly-heart-2'));
      await tester.tap(key('monthly-star'));
      await tester.tap(key('monthly-private'));
      await settle(tester, 3);
      await tester.tap(key('monthly-next'));
      await settle(tester);
      // Step 2: skipped.
      await tester.tap(key('monthly-skip'));
      await settle(tester);
      await tester.pump(const Duration(milliseconds: 50));
      expect(repo.mine['tme_01']!.skipped, isTrue);
      expect(repo.mine['tme_01']!.heart, isNull);
      expect(repo.mine['rsp_02']!.heart, 2);
      expect(repo.mine['rsp_02']!.starred, isTrue);
      expect(repo.mine['rsp_02']!.shared, isFalse);
      // Back to step 1: the heart, the star and the privacy are still there.
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.byType(AtIconButton).first);
        await settle(tester);
      }
      expect(
        tester.widget<AtchaPressable>(key('monthly-heart-2')).selected,
        isTrue,
      );
      expect(find.text('NADİREN'), findsOneWidget);
      expect(
        tester.widget<AtchaPressable>(key('monthly-heart-1')).selected,
        isFalse,
      );
    });

    testWidgets('a step the server does not know is skipped, never shown', (
      tester,
    ) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(['zzz_99', 'rsp_02', 'tme_01'])
        ..meStarted = true;
      await pumpReview(tester, repo: repo);
      expect(
        find.bySemanticsLabel('Bu Ay Biz yolu: Cevaplar · 1 / 2'),
        findsOneWidget,
      );
      expect(
        find.text('Bu ay anlaşıldığımı hissettim.', findRichText: true),
        findsOneWidget,
      );
    });
  });

  group('the conversation', () {
    testWidgets('"Sonra" leaves without a word', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..topic = 'lod_01';
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
        repo.theirs[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo);
      expect(find.text('Konu: Ortak sorumluluklar'), findsOneWidget);
      await tester.tap(key('monthly-pause-later'));
      await settle(tester);
      expect(find.text('Keşfet'), findsOneWidget);
      expect(repo.meDone, isFalse);
    });

    testWidgets('the screen speaks only in invitations', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..topic = 'lod_01';
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
        repo.theirs[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo);
      final texts = [
        for (final t in tester.widgetList<Text>(find.byType(Text)))
          t.data ?? t.textSpan?.toPlainText() ?? '',
      ];
      for (final t in texts) {
        for (final command in ['Telefon', 'zamanlayıcı', 'dakika', 'bırakın']) {
          expect(t, isNot(contains(command)), reason: t);
        }
      }
      expect(
        find.text(
          'Bir yere oturup konuşmak ister misiniz?',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(
        find.text('Çözmek gerekmiyor. Birbirinizi duymak yeter.'),
        findsNothing,
      );
    });
  });

  group('the postcard', () {
    testWidgets('"Paylaşın" hands the picture to the share sheet, "Saklayın" '
        'goes to Biz', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true
        ..partnerSubmitted = true
        ..revealed = true
        ..meDone = true
        ..partnerDone = true;
      for (final k in testPlan) {
        repo.mine[k] = words(k, 'x');
        repo.theirs[k] = words(k, 'y');
      }
      final sharer = _RecordingSharer();
      await pumpReview(tester, repo: repo, sharer: sharer);
      await tester.tap(key('monthly-card-share'));
      // One frame with the Atcha mark on the card, then the picture is taken
      // on the real clock.
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 600)),
      );
      await tester.pump();
      expect(sharer.shared, hasLength(1));
      expect(sharer.shared.single.$1, 'atcha-kartpostal-2026-10.png');
      expect(sharer.shared.single.$2, greaterThan(1000));
      await tester.tap(key('monthly-card-keep'));
      await settle(tester);
      expect(find.text('Biz'), findsOneWidget);
    });
  });
}

class _RecordingSharer implements YearSharer {
  final shared = <(String, int, String)>[];

  @override
  Future<void> sharePng(
    String fileName,
    Uint8List png,
    String text, {
    Rect? origin,
  }) async => shared.add((fileName, png.length, text));
}
