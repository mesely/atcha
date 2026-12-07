import 'dart:async';

import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/offline/connectivity.dart';
import 'package:atcha/core/offline/outbox.dart';
import 'package:atcha/core/offline/outbox_provider.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/discuss/data/discussion_repository.dart';
import 'package:atcha/features/question/data/answer_repository.dart';
import 'package:atcha/features/question/data/question_trust_repository.dart';
import 'package:atcha/features/question/presentation/answer_screen.dart';
import 'package:atcha/features/question/presentation/open_items_screen.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/features/settings/presentation/safety_screen.dart';
import 'package:atcha/features/today/data/today_repository.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/golden.dart' show settleImages;
import '../helpers/pump.dart';
import 'activity_fixtures.dart';
import 'fake_answer_repository.dart';
import 'fake_discussion_repository.dart';
import 'fake_outbox.dart';
import 'fake_question_trust_repository.dart';
import 'fake_session_repository.dart';
import 'fake_today_repository.dart';
import 'recording_analytics.dart';

/// A session that is already known (no loading frame beyond the first).
class FixedSession extends SessionController {
  FixedSession(this.snapshot);

  final SessionSnapshot snapshot;

  @override
  Future<SessionSnapshot?> build() async => snapshot;

  @override
  Future<void> refresh() async {}
}

/// Everything the daily ritual screens talk to, faked in memory.
class RitualEnv {
  RitualEnv({
    SessionSnapshot? session,
    FakeTodayRepository? today,
    FakeAnswerRepository? answers,
    MemoryOutboxStore? store,
    this.online = true,
    this.extra = const [],
  }) : session = session ?? TestSessions.connected(),
       today = today ?? FakeTodayRepository(),
       answers = answers ?? FakeAnswerRepository(),
       store = store ?? MemoryOutboxStore();

  final SessionSnapshot session;
  final FakeTodayRepository today;

  /// Today's menu; none by default, so Today reads as it did before it.
  final FakeAnswerRepository answers;
  final MemoryOutboxStore store;
  final discussion = FakeDiscussionRepository();
  final trust = FakeQuestionTrustRepository();
  final FakeRpcServer server = FakeRpcServer();
  final RecordingAnalytics analytics = RecordingAnalytics();
  bool online;

  /// More provider overrides a scenario needs (the week, say).
  final List<Override> extra;
  late final Outbox outbox = testOutbox(
    server: server,
    store: store,
    isOnline: () => online,
    clock: () => Fixtures.now,
  );
  late SharedPreferences prefs;

  Future<void> init([Map<String, Object> prefsValues = const {}]) async {
    SharedPreferences.setMockInitialValues(prefsValues);
    prefs = await SharedPreferences.getInstance();
    // The app's outbox provider flushes on creation; so does this one, so
    // restored entries reach their real status (sending / waiting).
    unawaited(outbox.flush());
  }

  List<Override> get overrides => [
    sharedPreferencesProvider.overrideWithValue(prefs),
    sessionRepositoryProvider.overrideWithValue(FakeSessionRepository(session)),
    sessionProvider.overrideWith(() => FixedSession(session)),
    todayRepositoryProvider.overrideWithValue(today),
    deviceTimezoneProvider.overrideWith((ref) async => 'Europe/Istanbul'),
    answerRepositoryProvider.overrideWithValue(answers),
    discussionRepositoryProvider.overrideWithValue(discussion),
    questionTrustRepositoryProvider.overrideWithValue(trust),
    outboxProvider.overrideWithValue(outbox),
    analyticsProvider.overrideWithValue(analytics),
    isOnlineProvider.overrideWith((ref) => online),
    clockProvider.overrideWithValue(() => Fixtures.now),
    ...extra,
  ];

  /// [child] in a provider scope, for `pumpScreen` renders; [more] adds
  /// overrides for this render only (the couple's faces, say).
  Widget scope(Widget child, {List<Override> more = const []}) => ProviderScope(
    overrides: [...overrides, ...more],
    retry: (_, _) => null,
    child: child,
  );
}

/// Today inside a stand-in for the app shell's bottom navigation, so the
/// render shows the real composition.
class ShellFrame extends StatelessWidget {
  const ShellFrame({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: child,
      bottomNavigationBar: AtchaNavBar(
        currentIndex: 0,
        onSelected: (_) {},
        destinations: [
          AtchaNavDestination(icon: AtchaIcons.today, label: l10n.navToday),
          AtchaNavDestination(icon: AtchaIcons.play, label: l10n.navPlay),
          AtchaNavDestination(icon: AtchaIcons.talk, label: l10n.navDiscuss),
          AtchaNavDestination(
            icon: AtchaIcons.timeline,
            label: l10n.navTimeline,
          ),
          AtchaNavDestination(icon: AtchaIcons.us, label: l10n.navUs),
        ],
      ),
    );
  }
}

/// Pumps the ritual routes with a real [GoRouter], for flows that navigate.
Future<GoRouter> pumpRitualApp(
  WidgetTester tester,
  RitualEnv env, {
  String initialLocation = Routes.today,
  AtchaDevice device = AtchaDevice.standard,
}) async {
  final view = tester.view;
  view.physicalSize = device.size * device.pixelRatio;
  view.devicePixelRatio = device.pixelRatio;
  addTearDown(view.reset);

  Widget stub(String name) => Scaffold(body: Center(child: Text(name)));
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: Routes.today,
        builder: (_, _) => const ShellFrame(child: TodayScreen()),
      ),
      GoRoute(
        path: '/answer/:itemId',
        builder: (_, state) =>
            AnswerScreen(itemId: state.pathParameters['itemId']!),
      ),
      GoRoute(path: Routes.open, builder: (_, _) => const OpenItemsScreen()),
      GoRoute(path: Routes.connect, builder: (_, _) => stub('connect')),
      GoRoute(path: Routes.settings, builder: (_, _) => stub('settings')),
      GoRoute(path: Routes.safety, builder: (_, _) => const SafetyScreen()),
      GoRoute(path: Routes.play, builder: (_, _) => stub('play')),
      GoRoute(
        path: '/play/session/:id',
        builder: (_, state) => stub(
          [
            'session ${state.pathParameters['id']}',
            if (state.uri.queryParameters['then'] case final then?)
              'then $then',
          ].join(' '),
        ),
      ),
      GoRoute(
        path: '/guides/session/:id',
        builder: (_, state) =>
            stub('guide session ${state.pathParameters['id']}'),
      ),
      GoRoute(
        path: '/guides/:id',
        builder: (_, state) => stub('guide ${state.pathParameters['id']}'),
      ),
      GoRoute(path: Routes.newMemory, builder: (_, _) => stub('new memory')),
      GoRoute(
        path: '/discussion/:id',
        builder: (_, state) => stub('discussion ${state.pathParameters['id']}'),
      ),
      GoRoute(path: Routes.capsule, builder: (_, _) => stub('capsule')),
      GoRoute(path: Routes.year, builder: (_, _) => stub('year')),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    env.scope(
      MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildAtchaTheme(),
        locale: const Locale('tr'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: router,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return router;
}

/// Compares the whole screen with `goldens/<name>_<device>.png` next to the
/// calling test file.
/// With [tester], the bespoke art (asset images) is decoded first, so the
/// reference shows it instead of the space it reserves.
Future<void> expectRitualGolden(
  String name,
  AtchaDevice device, {
  WidgetTester? tester,
}) async {
  if (tester != null) await settleImages(tester, finishArtFade: true);
  try {
    await expectLater(
      find.byType(WidgetsApp).first,
      matchesGoldenFile('goldens/${name}_${device.name}.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

/// A `submit_answer` entry as the outbox stores it.
OutboxItem queuedAnswer({
  String itemId = 'item-1',
  Map<String, Object?> value = const {'text': Fixtures.myText},
  Map<String, Object?>? prediction,
  OutboxStatus status = OutboxStatus.queued,
  String? failure,
}) {
  final item = OutboxItem(
    id: 'ob-$itemId',
    rpc: 'submit_answer',
    params: {
      'p_item': itemId,
      'p_value': value,
      'p_prediction': prediction,
      'p_client_id': 'ob-$itemId',
    },
    createdAt: Fixtures.now,
    status: status,
  );
  if (failure == null) return item;
  // Round-trip so the stored failure code is restored as the outbox would.
  return OutboxItem.fromJson({...item.toJson(), 'failure': failure});
}
