import 'package:atcha/core/offline/connectivity.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/dates/data/important_dates_repository.dart';
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:atcha/features/insights/data/insights_repository.dart';
import 'package:atcha/features/memories/data/memory_repository.dart';
import 'package:atcha/features/monthly_review/data/monthly_review_repository.dart';
import 'package:atcha/features/play/data/pack_catalog_repository.dart';
import 'package:atcha/features/saved/data/saved_items_repository.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/us/data/us_repository.dart';
import 'package:atcha/features/us/presentation/us_screen.dart';
import 'package:atcha/features/us/weekly/weekly_data.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/biz_fixtures.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/fake_space_repositories.dart';
import '../../fakes/fake_us_repository.dart';
import '../../fakes/play_showcase.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../monthly_review/fake_review_repository.dart';

/// Fresh in-memory preferences, optionally pre-filled.
Future<SharedPreferences> testPrefs([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

/// Provider overrides for Biz: session, repository, clock, connectivity.
List<Override> usOverrides({
  required SessionSnapshot session,
  required UsRepository repository,
  required SharedPreferences prefs,
  bool online = true,
  DateTime? now,
  List<ImportantDate> dates = const [],
  FakeInsightsRepository? insights,
  FakeSavedItemsRepository? saved,
  FakeWeeklyRepository? weekly,
  MonthlyReviewRepository? reviews,
  PackCatalogRepository? packs,
}) => [
  sharedPreferencesProvider.overrideWithValue(prefs),
  sessionRepositoryProvider.overrideWithValue(FakeSessionRepository(session)),
  usRepositoryProvider.overrideWithValue(repository),
  clockProvider.overrideWithValue(() => now ?? UsFixtures.today),
  isOnlineProvider.overrideWithValue(online),
  importantDatesRepositoryProvider.overrideWithValue(
    FakeImportantDatesRepository(List.of(dates)),
  ),
  memoryRepositoryProvider.overrideWithValue(FakeMemoryRepository()),
  insightsRepositoryProvider.overrideWithValue(
    insights ?? FakeInsightsRepository(overview: BizFixtures.richOverview()),
  ),
  savedItemsRepositoryProvider.overrideWithValue(
    saved ?? FakeSavedItemsRepository(items: BizFixtures.savedItems()),
  ),
  weeklyRepositoryProvider.overrideWithValue(weekly ?? FakeWeeklyRepository()),
  monthlyReviewRepositoryProvider.overrideWithValue(
    reviews ?? FakeMonthlyReviewRepository(windowOpen: false),
  ),
  // The topics, with no bond yet (no badges) unless a test gives one.
  packCatalogRepositoryProvider.overrideWithValue(
    packs ?? FakePackCatalogRepository(catalog: PlayShowcase.packCatalog()),
  ),
];

/// A calm, ordinary week for the Biz weekly card.
class FakeWeeklyRepository implements WeeklyRepository {
  FakeWeeklyRepository({this.week = const {}});

  final Map<String, Object?> week;

  @override
  Future<WeeklyOverview> overview() async => WeeklyOverview({
    'current': {
      'week_start': '2026-09-28',
      'answered_together': 5,
      'same': 3,
      'different': 1,
      'games': 2,
      'journeys': 0,
      'days': const [],
      'formats': const [],
      'topics': const [],
      ...week,
    },
    'history': const [],
  });

  @override
  Future<WeekSummary> report(String id) async => (await overview()).current;

  @override
  Future<void> consent(bool enabled) async {}
}

/// Pumps [UsScreen] (or [child]) with the given overrides.
Future<void> pumpUs(
  WidgetTester tester, {
  required List<Override> overrides,
  Widget child = const UsScreen(),
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('tr'),
  AtchaThemeVariant variant = AtchaThemeVariant.red,
  bool forGolden = false,
}) async {
  await pumpScreen(
    tester,
    ProviderScope(overrides: overrides, child: child),
    device: device,
    textScale: textScale,
    brightness: brightness,
    locale: locale,
    variant: variant,
    forGolden: forGolden,
  );
  // Session → timeline → insights resolve one after another; give each a
  // frame (a fixed count, not pumpAndSettle: skeletons never settle).
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (forGolden) await settleImages(tester, finishArtFade: true);
}
