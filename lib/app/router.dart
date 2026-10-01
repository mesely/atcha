import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/design.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/couple/presentation/connect_screen.dart';
import '../features/couple/presentation/connected_moment.dart';
import '../features/couple/presentation/join_screen.dart';
import '../features/dates/presentation/date_ideas_screen.dart';
import '../features/dates/presentation/important_dates_screen.dart';
import '../features/memories/presentation/memory_detail_screen.dart';
import '../features/memories/presentation/memory_editor_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/play/presentation/game_screen.dart';
import '../features/play/presentation/play_screen.dart';
import '../features/play/presentation/session_screen.dart';
import '../features/premium/presentation/paywall_screen.dart';
import '../features/question/presentation/answer_screen.dart';
import '../features/question/presentation/open_items_screen.dart';
import '../features/session/domain/session_snapshot.dart';
import '../features/session/presentation/session_controller.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/us/presentation/us_screen.dart';
import 'deep_links.dart';
import 'splash_screen.dart';

/// Route paths. Features navigate with these, never with string literals.
abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const auth = '/auth';
  static const authCode = '/auth/code';
  static const onboarding = '/onboarding';
  static const connect = '/connect';
  static const connected = '/connected';
  static const today = '/today';
  static const play = '/play';
  static const us = '/us';
  static const open = '/open';
  static const settings = '/settings';
  static const dateIdeas = '/play/ideas';
  static const importantDates = '/dates';
  static const newMemory = '/memories/new';

  static String game(String gameTypeId) => '/play/game/$gameTypeId';
  static String session(String activityId) => '/play/session/$activityId';
  static String memory(String memoryId) => '/memories/$memoryId';
  static String editMemory(String memoryId) => '/memories/$memoryId/edit';
  static String premium({String? source}) => Uri(
    path: '/premium',
    queryParameters: source == null ? null : {'source': source},
  ).toString();

  static String join(String code) => '/join/${Uri.encodeComponent(code)}';
  static String answer(String itemId) => '/answer/$itemId';
  static String verifyCode(String email) =>
      Uri(path: authCode, queryParameters: {'email': email}).toString();

  /// The "Bağlandınız" moment; [restored] when an old space came back.
  static String connectedMoment({bool restored = false}) => restored
      ? Uri(path: connected, queryParameters: {'restored': '1'}).toString()
      : connected;
}

/// The OAuth / magic-link return (`atcha://auth/callback?code=…`).
/// supabase_flutter consumes the code through app_links; the router only has
/// to land somewhere sensible instead of a 404. Depending on the platform the
/// location arrives with or without the host.
bool isAuthCallbackUri(Uri uri) =>
    (uri.scheme == 'atcha' && uri.host == 'auth') ||
    uri.path == '/auth/callback' ||
    uri.path == '/callback';

const _signedOutRoutes = {Routes.welcome, Routes.auth, Routes.authCode};

/// Where the app must go for the current session, or null to stay.
///
///   loading (no snapshot yet) → splash (join links wait in place)
///   signed out                → welcome / sign-in (join links allowed)
///   signed in, not onboarded  → onboarding (join links allowed)
///   onboarded                 → anywhere but the entry screens
///
/// An onboarded user arriving at an entry screen with an invite code stashed
/// from a link opened while signed out ([pendingInviteCode]) goes to that
/// invite instead of Today.
String? sessionRedirect(
  AsyncValue<SessionSnapshot?> session,
  Uri uri, {
  String? pendingInviteCode,
}) {
  final code = inviteCodeFromUri(uri);
  if (code != null) return Routes.join(code);
  if (isAuthCallbackUri(uri)) return Routes.splash;

  final location = uri.path;
  final isJoin = location.startsWith('/join/');
  if (!session.hasValue) {
    // An invite link opened from a cold start must survive the first load;
    // the join screen waits for the session itself.
    return location == Routes.splash || isJoin ? null : Routes.splash;
  }
  final snapshot = session.value;
  if (snapshot == null) {
    return _signedOutRoutes.contains(location) || isJoin
        ? null
        : Routes.welcome;
  }
  if (!snapshot.onboarded) {
    return location == Routes.onboarding || isJoin ? null : Routes.onboarding;
  }
  if (_signedOutRoutes.contains(location) ||
      location == Routes.onboarding ||
      location == Routes.splash) {
    return pendingInviteCode == null
        ? Routes.today
        : Routes.join(pendingInviteCode);
  }
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => refresh.value++);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => sessionRedirect(
      ref.read(sessionProvider),
      state.uri,
      pendingInviteCode: ref.read(pendingInviteCodeProvider),
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (context, _) => const SplashScreen(),
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, _) => const WelcomeScreen(),
      ),
      GoRoute(path: Routes.auth, builder: (context, _) => const SignInScreen()),
      GoRoute(
        path: Routes.authCode,
        builder: (context, state) =>
            VerifyCodeScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: Routes.connect,
        builder: (context, _) => const ConnectScreen(),
      ),
      GoRoute(
        path: Routes.connected,
        builder: (context, state) => PartnerConnectedScreen(
          restored: state.uri.queryParameters['restored'] == '1',
        ),
      ),
      GoRoute(
        path: '/join/:code',
        builder: (context, state) =>
            JoinScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(
        path: '/answer/:itemId',
        builder: (context, state) =>
            AnswerScreen(itemId: state.pathParameters['itemId']!),
      ),
      GoRoute(
        path: Routes.open,
        builder: (context, _) => const OpenItemsScreen(),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/premium',
        builder: (context, state) =>
            PaywallScreen(source: state.uri.queryParameters['source']),
      ),
      GoRoute(
        path: Routes.dateIdeas,
        builder: (context, _) => const DateIdeasScreen(),
      ),
      GoRoute(
        path: '/play/game/:gameTypeId',
        builder: (context, state) =>
            GameScreen(gameTypeId: state.pathParameters['gameTypeId']!),
      ),
      GoRoute(
        path: '/play/session/:activityId',
        builder: (context, state) =>
            SessionScreen(activityId: state.pathParameters['activityId']!),
      ),
      GoRoute(
        path: Routes.importantDates,
        builder: (context, _) => const ImportantDatesScreen(),
      ),
      GoRoute(
        path: Routes.newMemory,
        builder: (context, _) => const MemoryEditorScreen(),
      ),
      GoRoute(
        path: '/memories/:memoryId',
        builder: (context, state) =>
            MemoryDetailScreen(memoryId: state.pathParameters['memoryId']!),
      ),
      GoRoute(
        path: '/memories/:memoryId/edit',
        builder: (context, state) =>
            MemoryEditorScreen(memoryId: state.pathParameters['memoryId']),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (context, _) => const TodayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.play,
                builder: (context, _) => const PlayScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.us,
                builder: (context, _) => const UsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

/// The three-tab frame around Bugün / Oyna / Biz.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      // Shows "Bağlandınız" once when the partner joins while the tabs are
      // open (the inviter's side of the link).
      body: ConnectedMomentListener(
        onConnected: (_) => context.push(Routes.connected),
        child: shell,
      ),
      bottomNavigationBar: AtchaNavBar(
        currentIndex: shell.currentIndex,
        onSelected: (index) => shell.goBranch(
          index,
          // Tapping the active tab returns it to its root.
          initialLocation: index == shell.currentIndex,
        ),
        destinations: [
          AtchaNavDestination(icon: AtchaIcons.today, label: l10n.navToday),
          AtchaNavDestination(icon: AtchaIcons.play, label: l10n.navPlay),
          AtchaNavDestination(icon: AtchaIcons.us, label: l10n.navUs),
        ],
      ),
    );
  }
}
