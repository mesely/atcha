import 'package:atcha/app/router.dart';
import 'package:atcha/core/offline/connectivity.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/monthly_review/data/monthly_review_repository.dart';
import 'package:atcha/features/monthly_review/domain/review_models.dart';
import 'package:atcha/features/monthly_review/presentation/review_entry.dart';
import 'package:atcha/features/monthly_review/presentation/review_screen.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/year/year_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_us_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'fake_review_repository.dart';

/// 28 October 2026, noon in Turkey: inside October's review window.
final DateTime windowNow = DateTime.utc(2026, 10, 28, 9);

/// 15 October 2026: no window.
final DateTime quietNow = DateTime.utc(2026, 10, 15, 9);

/// Provider overrides for the monthly review: a connected couple (Selman and
/// Hilal), a clock, the fake server.
Future<List<Override>> reviewOverrides({
  required MonthlyReviewRepository repo,
  DateTime? now,
  SessionSnapshot? session,
  bool online = true,
  Map<String, Object> prefs = const {},
  YearSharer? sharer,
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final store = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(store),
    sessionRepositoryProvider.overrideWithValue(
      FakeSessionRepository(session ?? UsFixtures.richSession()),
    ),
    clockProvider.overrideWithValue(() => now ?? windowNow),
    monthlyReviewRepositoryProvider.overrideWithValue(repo),
    isOnlineProvider.overrideWithValue(online),
    if (sharer != null) yearSharerProvider.overrideWithValue(sharer),
  ];
}

/// Pumps the review route inside a tiny router (so close and back work).
Future<GoRouter> pumpReview(
  WidgetTester tester, {
  required FakeMonthlyReviewRepository repo,
  String? month = '2026-10',
  DateTime? now,
  SessionSnapshot? session,
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool forGolden = false,
  YearSharer? sharer,
  AtchaThemeVariant variant = AtchaThemeVariant.red,
  List<Override> extra = const [],
}) async {
  final router = GoRouter(
    initialLocation: month == null
        ? Routes.monthlyReview
        : Routes.monthlyReviewOf(month),
    routes: [
      GoRoute(
        path: Routes.monthlyReview,
        builder: (_, _) => const MonthlyReviewScreen(),
      ),
      GoRoute(
        path: '/monthly/:month',
        builder: (_, s) =>
            MonthlyReviewScreen(monthKey: s.pathParameters['month']),
      ),
      GoRoute(path: Routes.explore, builder: (_, _) => const Text('Keşfet')),
      GoRoute(path: Routes.us, builder: (_, _) => const Text('Biz')),
    ],
  );
  addTearDown(router.dispose);
  await pumpScreen(
    tester,
    ProviderScope(
      overrides: [
        ...await reviewOverrides(
          repo: repo,
          now: now,
          session: session,
          sharer: sharer,
        ),
        ...extra,
      ],
      child: Router.withConfig(config: router),
    ),
    device: device,
    textScale: textScale,
    brightness: brightness,
    forGolden: forGolden,
    variant: variant,
    pumpFor: const Duration(milliseconds: 600),
  );
  await settle(tester);
  if (forGolden) await settleImages(tester, finishArtFade: true);
  return router;
}

/// Lets providers resolve and transitions finish. A fixed count of frames,
/// not pumpAndSettle (skeletons and breathing rings never settle).
Future<void> settle(WidgetTester tester, [int frames = 10]) async {
  for (var i = 0; i < frames; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// A heart answer.
ReviewAnswer heart(String key, int v, {bool starred = false}) =>
    ReviewAnswer(key: key, heart: v, starred: starred);

/// A text answer.
ReviewAnswer words(String key, String text, {bool shared = true}) =>
    ReviewAnswer(key: key, body: text, shared: shared);

/// The plan used in tests.
const testPlan = [
  'rsp_02',
  'tme_01',
  'sup_01',
  'apr_03',
  'opn_02',
  'sup_04',
  'lod_01',
  'opn_01',
];

/// The Keşfet entry and Today's thin line, in one scrolling page.
Future<GoRouter> pumpEntry(
  WidgetTester tester, {
  required FakeMonthlyReviewRepository repo,
  DateTime? now,
  Map<String, Object> prefs = const {},
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  bool forGolden = false,
  AtchaThemeVariant variant = AtchaThemeVariant.red,
}) async {
  final router = GoRouter(
    initialLocation: '/host',
    routes: [
      GoRoute(
        path: '/host',
        builder: (_, _) => const Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(24),
              child: Column(
                children: [MonthlyReviewEntryCard(), MonthlyReviewTodayLine()],
              ),
            ),
          ),
        ),
      ),
      GoRoute(
        path: '/monthly/:month',
        builder: (_, s) => Text('review ${s.pathParameters['month']}'),
      ),
    ],
  );
  addTearDown(router.dispose);
  await pumpScreen(
    tester,
    ProviderScope(
      overrides: await reviewOverrides(repo: repo, now: now, prefs: prefs),
      child: Router.withConfig(config: router),
    ),
    device: device,
    textScale: textScale,
    brightness: brightness,
    forGolden: forGolden,
    variant: variant,
  );
  await settle(tester);
  if (forGolden) await settleImages(tester, finishArtFade: true);
  return router;
}

/// A person with no partner yet.
abstract final class UsSolo {
  static final session = UsFixtures.soloSession();
}
