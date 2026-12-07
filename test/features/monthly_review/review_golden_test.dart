@Tags(['golden'])
library;

import 'package:atcha/app/router.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/presentation/deck_screen.dart';
import 'package:atcha/features/monthly_review/presentation/review_entry.dart';
import 'package:atcha/features/monthly_review/presentation/small_gesture_screen.dart';
import 'package:atcha/features/year/year_data.dart';
import 'package:atcha/features/year/year_screen.dart';
import 'package:atcha/features/year/yearbook_preview_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../fakes/cast_faces.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'fake_review_repository.dart';
import 'mementos_test.dart' show card, journey, october, pumpMementos;
import 'review_harness.dart';

class _FakeYear implements YearRepository {
  @override
  Future<YearInReview> load({bool preview = false}) async =>
      const YearInReview(visible: false);
}

/// Both of you have answered; the answers are open.
FakeMonthlyReviewRepository opened() {
  final repo = FakeMonthlyReviewRepository()
    ..partnerStart(testPlan)
    ..meStarted = true;
  for (final a in [
    heart('rsp_02', 4),
    heart('tme_01', 5),
    heart('sup_01', 2, starred: true),
    words('apr_03', 'Pazar sabahı kimse istemeden kahvaltıyı hazırlamıştı.'),
    words('opn_02', 'Pazar günü plansız Bursa’ya gitmemiz.'),
    words('sup_04', 'Sınavlar ve evdeki her şeyi hatırlamak.'),
    heart('lod_01', 1, starred: true),
    words('opn_01', 'Yoğun'),
  ]) {
    repo.mine[a.key] = a;
  }
  repo
    ..meSubmitted = true
    ..partnerAnswer(heart('rsp_02', 4))
    ..partnerAnswer(heart('tme_01', 4))
    ..partnerAnswer(heart('sup_01', 5))
    ..partnerAnswer(words('apr_03', 'Bir şey çok yorucu olsa da şaka yapması.'))
    ..partnerAnswer(words('opn_02', 'Cumartesi akşamı mutfakta makarna.'))
    ..partnerAnswer(words('sup_04', 'İş yoğunluğu.', shared: false))
    ..partnerAnswer(heart('lod_01', 5))
    ..partnerAnswer(words('opn_01', 'Sıcak'))
    ..partnerSubmit();
  return repo;
}

MonthlyCard gestureCard() => MonthlyCard(
  id: 'c10',
  month: DateTime.utc(2026, 10),
  scene: 'lying',
  seal: SealLevel.full,
  promises: const [
    CardPromise(
      mine: false,
      key: 'opn_12',
      text: 'Cumartesi sabahı birlikte kahvaltıya çıkalım.',
    ),
  ],
);

/// Screen renders of "Bu Ay Biz" and its outputs, one per frame of the
/// Atölye board, in the wine look and the daylight look:
/// `goldens/board_<frame>[-sun].png`. With `ATOLYE_SHOTS=<dir>` each is also
/// written there under the board's own frame name for
/// `tool/v111/compare_board.py`.
void main() {
  Future<void> golden(
    WidgetTester tester,
    String frame,
    AtchaThemeVariant variant, {
    String? suffix,
  }) async {
    await settleImages(tester, finishArtFade: true);
    await tester.pump(const Duration(milliseconds: 300));
    await settleImages(tester, finishArtFade: true);
    final look = variant == AtchaThemeVariant.yellow ? '-sun' : '';
    await boardShot(tester, '$frame${suffix ?? ''}$look');
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/board_$frame${suffix ?? ''}$look.png'),
    ).whenComplete(() => debugDisableShadows = true);
  }

  /// Pumps a single route under [path] with the fake server.
  Future<void> pumpRoute(
    WidgetTester tester, {
    required String path,
    required Widget screen,
    required FakeMonthlyReviewRepository repo,
    required AtchaThemeVariant variant,
    DateTime? now,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
    bool season = false,
  }) async {
    final router = GoRouter(
      initialLocation: path,
      routes: [GoRoute(path: path, builder: (_, _) => screen)],
    );
    addTearDown(router.dispose);
    await pumpScreen(
      tester,
      ProviderScope(
        overrides: [
          ...await reviewOverrides(repo: repo, now: now),
          yearRepositoryProvider.overrideWithValue(_FakeYear()),
        ],
        child: Router.withConfig(config: router),
      ),
      device: device,
      textScale: textScale,
      variant: variant,
      forGolden: true,
    );
    await settle(tester);
  }

  for (final variant in AtchaThemeVariant.values) {
    final sun = variant == AtchaThemeVariant.yellow;
    final look = sun ? ' (daylight)' : '';

    testWidgets('bab-hero$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          card(9, scene: 'picnic'),
          card(8, scene: 'walk'),
          card(7),
        ];
      await pumpRoute(
        tester,
        path: '/host',
        repo: repo,
        variant: variant,
        screen: const Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Keşfet', style: TextStyle(fontSize: 38)),
                  SizedBox(height: 20),
                  MonthlyReviewEntryCard(),
                ],
              ),
            ),
          ),
        ),
      );
      await golden(tester, 'bab-hero', variant);
    });

    testWidgets('bab-intro$look', (tester) async {
      await pumpReview(
        tester,
        repo: FakeMonthlyReviewRepository(),
        variant: variant,
        forGolden: true,
      );
      await golden(tester, 'bab-intro', variant);
    });

    testWidgets('bab-scale$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true;
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await tester.tap(find.byKey(const ValueKey('monthly-heart-4')));
      await settle(tester, 4);
      await golden(tester, 'bab-scale', variant);
    });

    testWidgets('bab-thanks$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true;
      for (final k in testPlan.take(3)) {
        repo.mine[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await tester.enterText(
        find.byKey(const ValueKey('monthly-input')),
        'Pazar sabahı kimse istemeden kahvaltıyı hazırlamıştı',
      );
      await settle(tester, 4);
      await golden(tester, 'bab-thanks', variant);
    });

    testWidgets('bab-word$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true;
      for (final k in testPlan.take(7)) {
        repo.mine[k] = ReviewAnswer.skip(k);
      }
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await tester.enterText(
        find.byKey(const ValueKey('monthly-input')),
        'Yoğun',
      );
      await settle(tester, 4);
      await golden(tester, 'bab-word', variant);
    });

    testWidgets('a choice step$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(const ['sup_03', 'rsp_02'])
        ..meStarted = true;
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await tester.tap(find.byKey(const ValueKey('monthly-choice-1')));
      await settle(tester, 4);
      await golden(tester, 'choice', variant);
    });

    testWidgets('bab-wait$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..partnerStart(testPlan)
        ..meStarted = true
        ..meSubmitted = true;
      for (final k in testPlan) {
        repo.mine[k] = ReviewAnswer.skip(k);
      }
      repo
        ..partnerAnswer(heart('rsp_02', 3))
        ..partnerAnswer(heart('tme_01', 3))
        ..partnerAnswer(heart('sup_01', 3));
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await golden(tester, 'bab-wait', variant);
    });

    testWidgets('bab-reveal$look', (tester) async {
      await pumpReview(
        tester,
        repo: opened(),
        variant: variant,
        forGolden: true,
      );
      await golden(tester, 'bab-reveal', variant);
    });

    testWidgets('the rest of the reveal$look', (tester) async {
      await pumpReview(
        tester,
        repo: opened(),
        variant: variant,
        device: AtchaDevice.standard.withHeight(2600, name: 'tall'),
        forGolden: true,
      );
      await golden(tester, 'reveal-all', variant);
    });

    testWidgets('bab-topic$look', (tester) async {
      final repo = opened();
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await tester.tap(find.byKey(const ValueKey('monthly-reveal-next')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('monthly-topic-lod_01')));
      await settle(tester, 4);
      await golden(tester, 'bab-topic', variant);
    });

    testWidgets('bab-talk$look', (tester) async {
      final repo = opened()
        ..topic = 'lod_01'
        ..topicMine = true;
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await settle(tester, 8);
      await golden(tester, 'bab-talk', variant);
    });

    testWidgets('the half-sealed card$look', (tester) async {
      final repo = opened()
        ..topic = 'lod_01'
        ..meDone = true
        ..partnerDone = false;
      await pumpReview(tester, repo: repo, variant: variant, forGolden: true);
      await settle(tester, 8);
      await golden(tester, 'card-half', variant);
    });

    testWidgets('kartpostal$look', (tester) async {
      final repo = opened()
        ..topic = 'lod_01'
        ..meDone = true
        ..partnerDone = true;
      repo.mine['opn_12'] = words(
        'opn_12',
        'Eğer pazar akşamı olursa hafta planını birlikte yapalım.',
      );
      repo.partnerAnswer(words('opn_13', 'Alışveriş listesini ben tutayım.'));
      await pumpReview(
        tester,
        repo: repo,
        device: AtchaDevice.standard.withHeight(2200, name: 'tall'),
        variant: variant,
        forGolden: true,
        // The fixture couple with the pictures they chose.
        extra: castFaces(),
      );
      await precacheCastFaces(tester);
      await settle(tester, 8);
      await golden(tester, 'kartpostal', variant);
    });

    testWidgets('deck$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          card(
            10,
            words: const [
              CardWord(mine: true, text: 'Yoğun'),
              CardWord(mine: false, text: 'Sıcak'),
            ],
          ),
          card(
            9,
            scene: 'picnic',
            words: const [
              CardWord(mine: true, text: 'Yavaş'),
              CardWord(mine: false, text: 'Sakin'),
            ],
          ),
          card(
            8,
            scene: 'walk',
            words: const [
              CardWord(mine: true, text: 'Deniz'),
              CardWord(mine: false, text: 'Neşe'),
            ],
          ),
        ];
      await pumpRoute(
        tester,
        path: Routes.postcards,
        screen: const PostcardDeckScreen(),
        repo: repo,
        variant: variant,
      );
      await golden(tester, 'deck', variant);
    });

    testWidgets('yearbook$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          for (final m in [1, 2, 3, 4, 5, 7, 8, 10]) card(m),
        ];
      await pumpRoute(
        tester,
        path: Routes.year,
        screen: const YearScreen(),
        repo: repo,
        variant: variant,
      );
      await golden(tester, 'yearbook', variant);
    });

    testWidgets('the book, page by page$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          card(
            10,
            words: const [
              CardWord(mine: true, text: 'Yoğun'),
              CardWord(mine: false, text: 'Sıcak'),
            ],
          ),
          card(9, scene: 'picnic'),
        ];
      await pumpRoute(
        tester,
        path: '/book',
        screen: const YearbookPreviewScreen(year: 2026),
        repo: repo,
        variant: variant,
      );
      await tester.drag(
        find.byKey(const ValueKey('year-book-pages')),
        const Offset(-300, 0),
      );
      await settle(tester, 6);
      await golden(tester, 'yearbook-preview', variant);
    });

    testWidgets('jest$look', (tester) async {
      await pumpRoute(
        tester,
        path: Routes.jest,
        screen: const SmallGestureScreen(),
        repo: FakeMonthlyReviewRepository()..cardList = [gestureCard()],
        variant: variant,
        now: DateTime.utc(2026, 11, 3, 9),
      );
      await golden(tester, 'jest', variant);
    });

    testWidgets('Hatıralarımız$look', (tester) async {
      final repo = FakeMonthlyReviewRepository()
        ..cardList = [
          october(),
          card(9, seal: SealLevel.half, scene: 'picnic', topic: 'tme_02'),
        ];
      await pumpMementos(
        tester,
        repo: repo,
        forGolden: true,
        variant: variant,
        journeys: [
          journey(
            id: 'a',
            title: 'Birbirinizi dinlemek',
            completedAt: DateTime.utc(2026, 10, 12, 18),
          ),
        ],
      );
      await golden(tester, 'mementos', variant);
    });
  }

  // ── Thin phones and large text: nothing breaks, nothing is covered ─────
  testWidgets('bab-hero on a small phone at 2x text', (tester) async {
    await pumpRoute(
      tester,
      path: '/host',
      repo: FakeMonthlyReviewRepository(),
      variant: AtchaThemeVariant.red,
      device: AtchaDevice.small,
      textScale: 2,
      screen: const Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 24),
            child: MonthlyReviewEntryCard(),
          ),
        ),
      ),
    );
    await golden(
      tester,
      'bab-hero',
      AtchaThemeVariant.red,
      suffix: '-small-2x',
    );
  });

  testWidgets('a heart step on a small phone at 2x text', (tester) async {
    final repo = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true;
    await pumpReview(
      tester,
      repo: repo,
      device: AtchaDevice.small,
      textScale: 2,
      forGolden: true,
    );
    await tester.tap(find.byKey(const ValueKey('monthly-heart-4')));
    await settle(tester, 4);
    await golden(
      tester,
      'bab-scale',
      AtchaThemeVariant.red,
      suffix: '-small-2x',
    );
  });

  testWidgets('the talk on a small phone at 2x text', (tester) async {
    final repo = opened()
      ..topic = 'lod_01'
      ..topicMine = true;
    await pumpReview(
      tester,
      repo: repo,
      device: AtchaDevice.small,
      textScale: 2,
      forGolden: true,
    );
    await settle(tester, 8);
    await golden(
      tester,
      'bab-talk',
      AtchaThemeVariant.red,
      suffix: '-small-2x',
    );
  });

  testWidgets('the intro on a small phone', (tester) async {
    await pumpReview(
      tester,
      repo: FakeMonthlyReviewRepository(),
      device: AtchaDevice.small,
      forGolden: true,
    );
    await golden(tester, 'bab-intro', AtchaThemeVariant.red, suffix: '-small');
  });

  testWidgets('the quiet entries: waiting, then the quiet row', (tester) async {
    final waiting = FakeMonthlyReviewRepository()
      ..partnerStart(testPlan)
      ..meStarted = true
      ..meSubmitted = true;
    Widget host() => const Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [MonthlyReviewEntryCard(), MonthlyReviewTodayLine()],
          ),
        ),
      ),
    );
    await pumpRoute(
      tester,
      path: '/host',
      repo: waiting,
      variant: AtchaThemeVariant.red,
      screen: host(),
    );
    await golden(tester, 'bab-hero', AtchaThemeVariant.red, suffix: '-waiting');
    await pumpRoute(
      tester,
      path: '/host',
      repo: FakeMonthlyReviewRepository(),
      variant: AtchaThemeVariant.red,
      now: DateTime.utc(2026, 11, 1, 9),
      screen: host(),
    );
    await golden(tester, 'bab-hero', AtchaThemeVariant.red, suffix: '-quiet');
  });
}
