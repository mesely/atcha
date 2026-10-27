import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/auth/data/auth_repository.dart';
import 'package:atcha/features/auth/data/dev_sign_in.dart';
import 'package:atcha/features/auth/presentation/sign_in_screen.dart';
import 'package:atcha/features/auth/presentation/verify_code_screen.dart';
import 'package:atcha/features/auth/presentation/welcome_screen.dart';
import 'package:atcha/features/couple/data/couple_repository.dart';
import 'package:atcha/features/couple/data/invite_sharer.dart';
import 'package:atcha/features/couple/presentation/connect_screen.dart';
import 'package:atcha/features/couple/presentation/connected_moment.dart';
import 'package:atcha/features/couple/presentation/join_screen.dart';
import 'package:atcha/features/onboarding/data/onboarding_draft.dart';
import 'package:atcha/features/onboarding/data/onboarding_repository.dart';
import 'package:atcha/features/onboarding/presentation/onboarding_screen.dart';
import 'package:atcha/features/safety/legal_acceptance.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/golden.dart' show settleImages;
import '../helpers/pump.dart';
import 'fake_flow_repositories.dart';
import 'fake_session_repository.dart';

/// Every seam the entry flows (auth, onboarding, couple) talk through,
/// faked, plus a fixed clock: 1 Ekim 2026, 10:00.
class FlowFakes {
  FlowFakes({SessionSnapshot? session, DateTime? now})
    : now = now ?? DateTime(2026, 10, 1, 10),
      sessions = FakeSessionRepository(session) {
    couple = FakeCoupleRepository(now: this.now);
  }

  final FakeSessionRepository sessions;
  final auth = FakeAuthRepository();
  late final FakeCoupleRepository couple;
  final onboarding = FakeOnboardingRepository();
  final legal = FakeLegalAcceptanceRepository();
  final sharer = FakeInviteSharer();
  final analytics = FakeAnalytics();
  DateTime now;
  late SharedPreferences prefs;

  /// Offer the DEV-only seeded-couple sign-in (off, like any test build).
  bool devSignIn = false;

  Future<List<Override>> overrides({
    Map<String, Object> prefs = const {},
  }) async {
    SharedPreferences.setMockInitialValues(prefs);
    this.prefs = await SharedPreferences.getInstance();
    return [
      sharedPreferencesProvider.overrideWithValue(this.prefs),
      sessionRepositoryProvider.overrideWithValue(sessions),
      authRepositoryProvider.overrideWithValue(auth),
      coupleRepositoryProvider.overrideWithValue(couple),
      onboardingRepositoryProvider.overrideWithValue(onboarding),
      legalAcceptanceRepositoryProvider.overrideWithValue(legal),
      inviteSharerProvider.overrideWithValue(sharer),
      analyticsProvider.overrideWithValue(analytics),
      clockProvider.overrideWithValue(() => now),
      devSignInEnabledProvider.overrideWithValue(devSignIn),
    ];
  }
}

/// [pumpScreen] with the flow fakes in scope.
Future<void> pumpFlow(
  WidgetTester tester,
  Widget screen,
  FlowFakes fakes, {
  AtchaDevice device = AtchaDevice.standard,
  double textScale = 1,
  Brightness brightness = Brightness.light,
  Locale locale = const Locale('tr'),
  bool reduceMotion = false,
  Duration pumpFor = const Duration(seconds: 2),
  bool forGolden = false,
  Map<String, Object> prefs = const {},
  AtchaThemeVariant variant = AtchaThemeVariant.red,
}) async {
  final overrides = await fakes.overrides(prefs: prefs);
  await pumpScreen(
    tester,
    ProviderScope(overrides: overrides, child: screen),
    device: device,
    textScale: textScale,
    brightness: brightness,
    locale: locale,
    reduceMotion: reduceMotion,
    pumpFor: Duration.zero,
    forGolden: forGolden,
    variant: variant,
  );
  // Screens that wait for the session build their content a frame later,
  // and that content may start its own requests: let those land too.
  for (var i = 0; i < 3; i++) {
    await tester.pump();
  }
  await tester.pump(pumpFor);
}

/// The whole entry flow under a real [GoRouter] with the app's redirect.
/// Today and Settings are stand-ins; Today carries the shell's
/// connected-moment listener like the real shell.
///
/// The app starts at splash and, once the session is in, goes to
/// [initialLocation] (a link opened while the app runs). [coldStart] opens
/// [initialLocation] as the very first route instead (a link that launched
/// the app).
Future<GoRouter> pumpFlowApp(
  WidgetTester tester,
  FlowFakes fakes, {
  String initialLocation = Routes.splash,
  bool coldStart = false,
  Map<String, Object> prefs = const {},
}) async {
  final overrides = await fakes.overrides(prefs: prefs);
  late GoRouter router;
  await tester.pumpWidget(
    ProviderScope(
      // A new app each time, even when a test pumps twice ("restart").
      key: UniqueKey(),
      overrides: overrides,
      child: _FlowHarness(
        initialLocation: coldStart ? initialLocation : Routes.splash,
        onRouter: (r) => router = r,
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(seconds: 2));
  if (!coldStart && initialLocation != Routes.splash) {
    router.go(initialLocation);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
  }
  return router;
}

/// Compares the screen with `goldens/<name>_<device>.png` next to the
/// calling test file. First lets implicit animations that started on the
/// last frame finish ([settle] false keeps a mid-sequence frame as is).
Future<void> expectFlowGolden(
  WidgetTester tester,
  String name,
  AtchaDevice device, {
  bool settle = true,
}) async {
  if (settle) {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }
  // Decode the art before capturing (image loads are async).
  await settleImages(tester, finishArtFade: settle);
  try {
    await expectLater(
      find.byType(WidgetsApp).first,
      matchesGoldenFile('goldens/${name}_${device.name}.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

/// Stand-in text for routes outside the entry flows.
const todayStandIn = 'TODAY';
const settingsStandIn = 'SETTINGS';

class _FlowHarness extends ConsumerStatefulWidget {
  const _FlowHarness({required this.initialLocation, required this.onRouter});

  final String initialLocation;
  final ValueChanged<GoRouter> onRouter;

  @override
  ConsumerState<_FlowHarness> createState() => _FlowHarnessState();
}

class _FlowHarnessState extends ConsumerState<_FlowHarness> {
  final _refresh = ValueNotifier<int>(0);
  late final GoRouter _router = GoRouter(
    initialLocation: widget.initialLocation,
    refreshListenable: _refresh,
    redirect: (context, state) => sessionRedirect(
      ref.read(sessionProvider),
      state.uri,
      pendingInviteCode: ref.read(pendingInviteCodeProvider),
      connectIntent: ref.read(onboardingStoreProvider).connectIntent,
    ),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SizedBox()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: Routes.auth, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: Routes.authCode,
        builder: (_, state) =>
            VerifyCodeScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.connect,
        builder: (_, state) => ConnectScreen(
          initialMode: connectModeFromQuery(state.uri.queryParameters['mode']),
        ),
      ),
      GoRoute(
        path: Routes.connected,
        builder: (_, state) => PartnerConnectedScreen(
          restored: state.uri.queryParameters['restored'] == '1',
        ),
      ),
      GoRoute(
        path: '/join/:code',
        builder: (_, state) => JoinScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(
        path: Routes.today,
        builder: (context, _) => ConnectedMomentListener(
          onConnected: (_) => context.push(Routes.connected),
          child: const Scaffold(body: Center(child: Text(todayStandIn))),
        ),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (_, _) =>
            const Scaffold(body: Center(child: Text(settingsStandIn))),
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    ref.listenManual(sessionProvider, (_, _) => _refresh.value++);
    widget.onRouter(_router);
  }

  @override
  void dispose() {
    _router.dispose();
    _refresh.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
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
    routerConfig: _router,
  );
}

/// Snapshots used across the flow tests.
abstract final class FlowSessions {
  /// Signed in, not onboarded, no couple yet.
  static SessionSnapshot fresh() => const SessionSnapshot(
    userId: TestSessions.me,
    displayName: '',
    onboarded: false,
    allowFlirty: false,
  );

  /// Onboarded and solo, with a pending invite.
  static SessionSnapshot soloWithInvite() => SessionSnapshot(
    userId: TestSessions.me,
    displayName: 'Selman',
    onboarded: true,
    allowFlirty: false,
    couple: const CoupleInfo(
      id: 'c-solo',
      status: CoupleStatus.solo,
      timezone: 'Europe/Istanbul',
    ),
    pendingInvite: PendingInvite(
      code: 'K7QM2XAB',
      expiresAt: DateTime(2026, 10, 8, 10),
    ),
  );

  /// [me] after joining Hilal's couple, as the server returns it: the
  /// couple's own [relationshipStart] (Hilal's), whatever [me] had.
  static SessionSnapshot joinedHilal(
    SessionSnapshot me, {
    DateTime? relationshipStart,
  }) => SessionSnapshot(
    userId: me.userId,
    displayName: me.displayName,
    onboarded: me.onboarded,
    allowFlirty: me.allowFlirty,
    couple: CoupleInfo(
      id: 'c-joined',
      status: CoupleStatus.active,
      timezone: 'Europe/Istanbul',
      relationshipStart: relationshipStart,
      connectedAt: DateTime(2026, 10, 1, 9, 59),
    ),
    partner: const Person(id: TestSessions.partnerId, displayName: 'Hilal'),
  );

  /// Just linked with Hilal; together since 14 May 2023 (1.236 days on
  /// 1 Ekim 2026).
  static SessionSnapshot justConnected({DateTime? connectedAt}) =>
      SessionSnapshot(
        userId: TestSessions.me,
        displayName: 'Selman',
        onboarded: true,
        allowFlirty: false,
        couple: CoupleInfo(
          id: 'c-solo',
          status: CoupleStatus.active,
          timezone: 'Europe/Istanbul',
          relationshipStart: DateTime(2023, 5, 14),
          connectedAt: connectedAt ?? DateTime(2026, 10, 1, 9, 58),
        ),
        partner: const Person(id: TestSessions.partnerId, displayName: 'Hilal'),
      );
}
