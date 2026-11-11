import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/art/art.dart';
import '../design/design.dart';
import '../features/auth/presentation/sign_in_screen.dart';
import '../features/auth/presentation/verify_code_screen.dart';
import '../features/auth/presentation/welcome_screen.dart';
import '../features/board/board_screen.dart';
import '../features/capsule/capsule_screen.dart';
import '../features/couple/presentation/connect_screen.dart';
import '../features/couple/presentation/connected_moment.dart';
import '../features/couple/presentation/join_screen.dart';
import '../features/custom_question/presentation/ask_screen.dart';
import '../features/dates/presentation/date_ideas_screen.dart';
import '../features/dates/presentation/important_dates_screen.dart';
import '../features/dates/presentation/plans/plan_screen.dart';
import '../features/discuss/presentation/discuss_screen.dart';
import '../features/discuss/presentation/discussion_screen.dart';
import '../features/duel/duel_screen.dart';
import '../features/guides/presentation/guide_screen.dart';
import '../features/guides/presentation/guide_session_screen.dart';
import '../features/guides/presentation/guides_screen.dart';
import '../features/inbox/presentation/inbox_screen.dart';
import '../features/memories/presentation/memories_screen.dart';
import '../features/memories/presentation/memory_detail_screen.dart';
import '../features/memories/presentation/memory_editor_screen.dart';
import '../features/memories/presentation/photo_viewer_screen.dart';
import '../features/monthly_review/presentation/card_view.dart';
import '../features/monthly_review/presentation/deck_screen.dart';
import '../features/monthly_review/presentation/mementos_screen.dart';
import '../features/monthly_review/presentation/review_screen.dart';
import '../features/monthly_review/presentation/small_gesture_screen.dart';
import '../features/onboarding/data/onboarding_draft.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/personalization/personalization_screen.dart';
import '../features/play/presentation/game_screen.dart';
import '../features/play/presentation/play_screen.dart';
import '../features/play/presentation/session_screen.dart';
import '../features/play/presentation/solo_round_screen.dart';
import '../features/play/presentation/theme_screen.dart';
import '../features/play/presentation/themes_screen.dart';
import '../features/play/presentation/together_places_screen.dart';
import '../features/premium/presentation/paywall_screen.dart';
import '../features/question/presentation/answer_screen.dart';
import '../features/question/presentation/open_items_screen.dart';
import '../features/quiz/quiz_entry.dart';
import '../features/quiz/quiz_screen.dart';
import '../features/safety/report_screen.dart';
import '../features/saved/presentation/saved_screen.dart';
import '../features/session/domain/session_snapshot.dart';
import '../features/session/presentation/session_controller.dart';
import '../features/settings/presentation/notification_settings_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/settings/presentation/safety_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/today/presentation/today_screen.dart';
import '../features/us/calendar/calendar_screen.dart';
import '../features/us/presentation/us_screen.dart';
import '../features/us/weekly/weekly_screen.dart';
import '../features/weekly_game/weekly_game_screen.dart';
import '../features/year/year_screen.dart';
import '../features/year/yearbook_preview_screen.dart';
import 'app_tab.dart';
import 'deep_links.dart';
import 'splash_screen.dart';
import 'tab_stack.dart';

/// Route paths. Features navigate with these, never with string literals.
abstract final class Routes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const auth = '/auth';
  static const authCode = '/auth/code';
  static const onboarding = '/onboarding';
  static const connect = '/connect';

  /// `/connect` opened on "Kodu gir": the user already has a partner's code.
  static final connectEnter = Uri(
    path: connect,
    queryParameters: {'mode': ConnectMode.enter.name},
  ).toString();
  static const connected = '/connected';
  static const today = '/today';

  /// Keşfet (the path stays `/play` for links already out there).
  static const play = '/play';
  static const explore = play;

  /// Keşfet opened at "Birlikte vaktiniz varsa" (Layer 3).
  static final exploreDeep = Uri(
    path: play,
    queryParameters: {'section': 'deep'},
  ).toString();
  static const discuss = '/discuss';

  /// Anılar: the memories timeline, a tab.
  static const timeline = '/memories';
  static const us = '/us';
  static const open = '/open';
  static const settings = '/settings';
  static const dateIdeas = '/play/ideas';

  /// "Yolculuklar ve buluşma fikirleri": one page for both, behind a button
  /// on Keşfet.
  static const togetherPlaces = '/play/together';
  static const importantDates = '/dates';
  static const newMemory = '/memories/new';
  static String newMemoryFromPlan(String planId) =>
      Uri(path: newMemory, queryParameters: {'plan': planId}).toString();
  static String newMemoryTitled(String title) =>
      Uri(path: newMemory, queryParameters: {'title': title}).toString();
  static const memories = '/memories';
  static const themes = '/play/themes';
  static const duel = '/play/duel';
  static const weeklyGame = '/play/weekly';

  /// Haftanın Quizi (Neşter IV).
  static const quiz = '/play/quiz';

  /// Ateş Yolu, the board game for two (and the tester's own test game).
  static const board = '/play/board';
  static const boardTest = '/play/board?test=1';
  static const capsule = '/us/capsule';

  /// The capsule straight to writing, with a suggested topic: an index of
  /// capsuleTopicsTr, or the moment's own topic ([title], [prompt]), e.g.
  /// this week's quiz winner.
  static String capsuleWrite({int? topic, String? title, String? prompt}) =>
      Uri(
        path: capsule,
        queryParameters: {
          'write': '1',
          if (topic != null && topic >= 0) 'topic': '$topic',
          'mt': ?title,
          'mp': ?prompt,
        },
      ).toString();
  static const year = '/us/year';

  /// The year's book, page by page (a preview; it stays in the app).
  static String yearBookOf(int year) => '/us/year/book/$year';

  /// "Bu Ay Biz": the monthly review of the window's month.
  static const monthlyReview = '/monthly';

  /// The monthly review of [monthKey] (`2026-10`).
  static String monthlyReviewOf(String monthKey) => '/monthly/$monthKey';

  /// One month's postcard (`2026-10`), from Biz.
  static String monthlyCard(String monthKey) => '/us/cards/$monthKey';

  /// Hatıralarımız: the collection of postcards, journeys and special days.
  static const mementos = '/us/mementos';

  /// Kartpostallarımız: the postcards of every month, as a fanned stack.
  static const postcards = '/us/postcards';

  /// Küçük jest: a small thing the partner asked for, if you like.
  static const jest = '/jest';
  static String soloRound(String gameTypeId) => '/play/solo/$gameTypeId';
  static const guides = '/guides';
  static const ask = '/ask';
  static const saved = '/saved';
  static const inbox = '/notifications';
  static const insights = '/insights';
  static const notificationSettings = '/settings/notifications';
  static const personalization = '/settings/personalization';
  static String report({String kind = 'partner', String? target}) => Uri(
    path: '/settings/report',
    queryParameters: {'kind': kind, 'target': ?target},
  ).toString();
  static const safety = '/settings/safety';
  static const profile = '/settings/profile';

  static String game(String gameTypeId) => '/play/game/$gameTypeId';

  /// One activity's result and conversation; [focus] opens the keyboard.
  /// [recap] is Geçmiş's read-only record of it (no new messages).
  static String discussion(
    String activityId, {
    bool focus = false,
    bool recap = false,
  }) => Uri(
    path: '/discussion/$activityId',
    queryParameters: focus
        ? {'focus': '1'}
        : recap
        ? {'recap': '1'}
        : null,
  ).toString();
  static String session(String activityId, {String? then}) => Uri(
    path: '/play/session/$activityId',
    queryParameters: then == null ? null : {'then': then},
  ).toString();
  static String plan(String planId) => '/play/plans/$planId';
  static String memory(String memoryId) => '/memories/$memoryId';
  static String editMemory(String memoryId) => '/memories/$memoryId/edit';
  static String photo(String memoryId, int index) =>
      '/memories/$memoryId/photos/$index';
  static String theme(String packId) => '/play/theme/$packId';
  static String guide(String guideId) => '/guides/$guideId';
  static String guideSession(String activityId) =>
      '/guides/session/$activityId';

  /// The Atcha+ paywall. With [returnOnSuccess] it closes itself with
  /// `true` once a purchase is verified, so the caller can continue into
  /// what was locked; closing it returns to where it was opened.
  static String premium({String? source, bool returnOnSuccess = false}) => Uri(
    path: '/premium',
    queryParameters: {
      'source': ?source,
      if (returnOnSuccess) 'then': '1',
    }.nullIfEmpty,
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

/// `?mode=` on `/connect`.
ConnectMode? connectModeFromQuery(String? mode) =>
    ConnectMode.values.where((m) => m.name == mode).firstOrNull;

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
/// invite instead of Today. One who came in through "Davet kodum var"
/// ([connectIntent]) and has no partner yet goes straight to code entry.
String? sessionRedirect(
  AsyncValue<SessionSnapshot?> session,
  Uri uri, {
  String? pendingInviteCode,
  ConnectMode? connectIntent,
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
    if (pendingInviteCode != null) return Routes.join(pendingInviteCode);
    if (connectIntent == ConnectMode.enter && !snapshot.isConnected) {
      return Routes.connectEnter;
    }
    return Routes.today;
  }
  return null;
}

/// Every route is a [MaterialPage], so the theme's page transitions (and the
/// wine backdrop they paint under each page) apply. Left to itself go_router
/// can fall back to transition-less pages with nothing painted behind the
/// transparent scaffolds.
Page<void> _page(GoRouterState state, Widget child) => MaterialPage<void>(
  key: state.pageKey,
  name: state.name,
  arguments: state.extra,
  restorationId: state.pageKey.value,
  child: child,
);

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
      connectIntent: ref.read(onboardingStoreProvider).connectIntent,
    ),
    routes: [
      GoRoute(
        path: Routes.personalization,
        pageBuilder: (context, state) =>
            _page(state, const PersonalizationScreen()),
      ),
      GoRoute(
        path: '/settings/report',
        pageBuilder: (context, state) => _page(
          state,
          ReportScreen(
            kind: state.uri.queryParameters['kind'] ?? 'partner',
            target: state.uri.queryParameters['target'],
          ),
        ),
      ),
      GoRoute(
        path: Routes.splash,
        pageBuilder: (context, state) => _page(state, const SplashScreen()),
      ),
      GoRoute(
        path: Routes.welcome,
        pageBuilder: (context, state) => _page(state, const WelcomeScreen()),
      ),
      GoRoute(
        path: Routes.auth,
        pageBuilder: (context, state) => _page(state, const SignInScreen()),
      ),
      GoRoute(
        path: Routes.authCode,
        pageBuilder: (context, state) => _page(
          state,
          VerifyCodeScreen(email: state.uri.queryParameters['email'] ?? ''),
        ),
      ),
      GoRoute(
        path: Routes.onboarding,
        pageBuilder: (context, state) => _page(state, const OnboardingScreen()),
      ),
      GoRoute(
        path: Routes.connect,
        pageBuilder: (context, state) => _page(
          state,
          ConnectScreen(
            initialMode: connectModeFromQuery(
              state.uri.queryParameters['mode'],
            ),
          ),
        ),
      ),
      GoRoute(
        path: Routes.connected,
        pageBuilder: (context, state) => _page(
          state,
          PartnerConnectedScreen(
            restored: state.uri.queryParameters['restored'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: '/join/:code',
        pageBuilder: (context, state) =>
            _page(state, JoinScreen(code: state.pathParameters['code']!)),
      ),
      GoRoute(
        path: '/answer/:itemId',
        pageBuilder: (context, state) =>
            _page(state, AnswerScreen(itemId: state.pathParameters['itemId']!)),
      ),
      GoRoute(
        path: Routes.open,
        pageBuilder: (context, state) => _page(state, const OpenItemsScreen()),
      ),
      GoRoute(
        path: Routes.settings,
        pageBuilder: (context, state) => _page(state, const SettingsScreen()),
      ),
      GoRoute(
        path: Routes.notificationSettings,
        pageBuilder: (context, state) =>
            _page(state, const NotificationSettingsScreen()),
      ),
      GoRoute(
        path: Routes.safety,
        pageBuilder: (context, state) => _page(state, const SafetyScreen()),
      ),
      GoRoute(
        path: Routes.profile,
        pageBuilder: (context, state) => _page(state, const ProfileScreen()),
      ),
      GoRoute(
        path: Routes.ask,
        pageBuilder: (context, state) => _page(state, const AskScreen()),
      ),
      GoRoute(
        path: Routes.inbox,
        pageBuilder: (context, state) => _page(state, const InboxScreen()),
      ),
      GoRoute(
        path: Routes.saved,
        pageBuilder: (context, state) => _page(state, const SavedScreen()),
      ),
      GoRoute(
        path: '/us/calendar',
        pageBuilder: (context, state) =>
            _page(state, const CoupleCalendarScreen()),
      ),
      GoRoute(
        path: '/us/week',
        pageBuilder: (context, state) => _page(state, const WeeklyScreen()),
      ),
      GoRoute(
        path: '/us/weeks/:reportId',
        pageBuilder: (context, state) => _page(
          state,
          WeeklyScreen(reportId: state.pathParameters['reportId']!),
        ),
      ),
      GoRoute(path: Routes.insights, redirect: (context, state) => '/us/week'),
      GoRoute(
        path: Routes.themes,
        pageBuilder: (context, state) => _page(state, const ThemesScreen()),
      ),
      GoRoute(
        path: Routes.duel,
        pageBuilder: (context, state) => _page(state, const DuelScreen()),
      ),
      GoRoute(
        path: Routes.year,
        pageBuilder: (context, state) => _page(
          state,
          YearScreen(preview: state.uri.queryParameters['preview'] == '1'),
        ),
      ),
      GoRoute(
        path: '/us/year/book/:year',
        pageBuilder: (context, state) => _page(
          state,
          YearbookPreviewScreen(
            year: int.tryParse(state.pathParameters['year'] ?? ''),
          ),
        ),
      ),
      GoRoute(
        path: Routes.capsule,
        pageBuilder: (context, state) => _page(
          state,
          CapsuleScreen(
            write: state.uri.queryParameters['write'] == '1',
            topic: int.tryParse(state.uri.queryParameters['topic'] ?? ''),
            momentTitle: state.uri.queryParameters['mt'],
            momentPrompt: state.uri.queryParameters['mp'],
          ),
        ),
      ),
      GoRoute(
        path: Routes.monthlyReview,
        pageBuilder: (context, state) =>
            _page(state, const MonthlyReviewScreen()),
      ),
      GoRoute(
        path: '/monthly/:month',
        pageBuilder: (context, state) => _page(
          state,
          MonthlyReviewScreen(monthKey: state.pathParameters['month']),
        ),
      ),
      GoRoute(
        path: '/us/cards/:month',
        pageBuilder: (context, state) => _page(
          state,
          MonthlyCardScreen(monthKey: state.pathParameters['month']!),
        ),
      ),
      GoRoute(
        path: Routes.mementos,
        pageBuilder: (context, state) => _page(state, const MementosScreen()),
      ),
      GoRoute(
        path: Routes.jest,
        pageBuilder: (context, state) =>
            _page(state, const SmallGestureScreen()),
      ),
      GoRoute(
        path: Routes.postcards,
        pageBuilder: (context, state) =>
            _page(state, const PostcardDeckScreen()),
      ),
      GoRoute(
        path: Routes.weeklyGame,
        pageBuilder: (context, state) => _page(state, const WeeklyGameScreen()),
      ),
      GoRoute(
        path: Routes.quiz,
        pageBuilder: (context, state) => _page(state, const QuizScreen()),
      ),
      GoRoute(
        path: Routes.board,
        pageBuilder: (context, state) => _page(
          state,
          BoardScreen(test: state.uri.queryParameters['test'] == '1'),
        ),
      ),
      GoRoute(
        path: '/play/solo/:game',
        pageBuilder: (context, state) => _page(
          state,
          SoloRoundScreen(gameTypeId: state.pathParameters['game']!),
        ),
      ),
      GoRoute(
        path: '/play/theme/:packId',
        pageBuilder: (context, state) =>
            _page(state, ThemeScreen(packId: state.pathParameters['packId']!)),
      ),
      GoRoute(
        path: Routes.guides,
        pageBuilder: (context, state) => _page(state, const GuidesScreen()),
      ),
      GoRoute(
        path: '/guides/session/:activityId',
        pageBuilder: (context, state) => _page(
          state,
          GuideSessionScreen(activityId: state.pathParameters['activityId']!),
        ),
      ),
      GoRoute(
        path: '/guides/:guideId',
        pageBuilder: (context, state) => _page(
          state,
          GuideScreen(guideId: state.pathParameters['guideId']!),
        ),
      ),
      GoRoute(
        path: '/premium',
        pageBuilder: (context, state) => _page(
          state,
          PaywallScreen(
            source: state.uri.queryParameters['source'],
            returnOnSuccess: state.uri.queryParameters['then'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: Routes.dateIdeas,
        pageBuilder: (context, state) => _page(state, const DateIdeasScreen()),
      ),
      GoRoute(
        path: Routes.togetherPlaces,
        pageBuilder: (context, state) => _page(
          state,
          TogetherPlacesScreen(
            ideas: state.uri.queryParameters['ideas'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: '/play/plans/:planId',
        pageBuilder: (context, state) =>
            _page(state, PlanScreen(planId: state.pathParameters['planId']!)),
      ),
      GoRoute(
        path: '/play/game/:gameTypeId',
        pageBuilder: (context, state) => _page(
          state,
          GameScreen(gameTypeId: state.pathParameters['gameTypeId']!),
        ),
      ),
      GoRoute(
        path: '/play/session/:activityId',
        pageBuilder: (context, state) => _page(
          state,
          SessionScreen(
            activityId: state.pathParameters['activityId']!,
            thenItemId: state.uri.queryParameters['then'],
          ),
        ),
      ),
      GoRoute(
        path: Routes.importantDates,
        pageBuilder: (context, state) => _page(
          state,
          ImportantDatesScreen(focus: state.uri.queryParameters['focus']),
        ),
      ),
      GoRoute(
        path: '/discussion/:activityId',
        pageBuilder: (context, state) => _page(
          state,
          DiscussionScreen(
            activityId: state.pathParameters['activityId']!,
            focusComposer: state.uri.queryParameters['focus'] == '1',
            recap: state.uri.queryParameters['recap'] == '1',
          ),
        ),
      ),
      GoRoute(
        path: Routes.newMemory,
        pageBuilder: (context, state) => _page(
          state,
          MemoryEditorScreen(
            initialPlanId: state.uri.queryParameters['plan'],
            initialTitle: state.uri.queryParameters['title'],
          ),
        ),
      ),
      GoRoute(
        path: '/memories/:memoryId/discussion',
        pageBuilder: (context, state) => _page(
          state,
          DiscussionScreen(
            activityId: 'memory:${state.pathParameters['memoryId']}',
          ),
        ),
      ),
      GoRoute(
        path: '/memories/:memoryId/photos/:index',
        pageBuilder: (context, state) => _page(
          state,
          PhotoViewerScreen(
            memoryId: state.pathParameters['memoryId']!,
            index: int.tryParse(state.pathParameters['index']!) ?? 0,
          ),
        ),
      ),
      GoRoute(
        path: '/memories/:memoryId',
        pageBuilder: (context, state) => _page(
          state,
          MemoryDetailScreen(memoryId: state.pathParameters['memoryId']!),
        ),
      ),
      GoRoute(
        path: '/memories/:memoryId/edit',
        pageBuilder: (context, state) => _page(
          state,
          MemoryEditorScreen(memoryId: state.pathParameters['memoryId']),
        ),
      ),
      StatefulShellRoute(
        // Your partner's quiz invitation arrives on any tab while the app
        // is open (Neşter IV).
        pageBuilder: (context, state, shell) =>
            _page(state, QuizInviteListener(child: AppShell(shell: shell))),
        // Every tab stays alive; the one you switch to arrives (fade + 8 pt).
        navigatorContainerBuilder: (context, shell, children) =>
            TabStack(index: shell.currentIndex, children: children),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                pageBuilder: (context, state) =>
                    _page(state, const TodayScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.play,
                pageBuilder: (context, state) => _page(
                  state,
                  PlayScreen(section: state.uri.queryParameters['section']),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.discuss,
                pageBuilder: (context, state) =>
                    _page(state, const DiscussScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.timeline,
                pageBuilder: (context, state) =>
                    _page(state, const MemoriesScreen()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.us,
                pageBuilder: (context, state) => _page(state, const UsScreen()),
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

/// The five-tab frame: Bugün, Keşfet, Konuş, Anılar, Biz. Each tab keeps
/// its own navigation stack and state (an indexed stack): switching never
/// rebuilds or refetches a tab; tabs refresh themselves when shown again
/// after a while ([appTabProvider]).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tab = AppTab.values[shell.currentIndex];
    // Deep links and redirects change the branch too: keep the provider in
    // step after the frame.
    if (ref.read(appTabProvider) != tab) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(appTabProvider.notifier).show(tab);
      });
    }
    return Scaffold(
      // Tab content scrolls under the glass navigation bar.
      extendBody: true,
      // Shows "Bağlandınız" once when the partner joins while the tabs are
      // open (the inviter's side of the link).
      body: ConnectedMomentListener(
        onConnected: (_) => context.push(Routes.connected),
        child: _ArtPrecache(
          // Every tab draws its own top row (the board's `topbar`).
          child: shell,
        ),
      ),
      bottomNavigationBar: AtchaNavBar(
        currentIndex: shell.currentIndex,
        onSelected: (index) {
          ref.read(appTabProvider.notifier).show(AppTab.values[index]);
          shell.goBranch(
            index,
            // Tapping the active tab returns it to its root.
            initialLocation: index == shell.currentIndex,
          );
        },
        destinations: [
          AtchaNavDestination(
            icon: AtchaIcons.today,
            label: l10n.navToday,
            iconName: AtIcons.today,
            atHue: AtHue.saffron,
            blob: 'a',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.explore,
            label: l10n.navExplore,
            hue: AtchaHue.play,
            iconName: AtIcons.explore,
            atHue: AtHue.cini,
            blob: 'b',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.discuss,
            label: l10n.navDiscuss,
            hue: AtchaHue.talk,
            iconName: AtIcons.talk,
            atHue: AtHue.rose,
            blob: 'c',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.timeline,
            label: l10n.navTimeline,
            hue: AtchaHue.memories,
            iconName: AtIcons.history,
            atHue: AtHue.kraft,
            blob: 'd',
          ),
          AtchaNavDestination(
            icon: AtchaIcons.us,
            label: l10n.navUs,
            hue: AtchaHue.shared,
            iconName: AtIcons.us,
            atHue: AtHue.nar,
            blob: 'lens',
          ),
        ],
      ),
    );
  }
}

/// Decodes the art of tiles that appear in lists (game families, guide
/// concepts) once per theme, so rows show their art instead of filling in.
class _ArtPrecache extends StatefulWidget {
  const _ArtPrecache({required this.child});

  final Widget child;

  @override
  State<_ArtPrecache> createState() => _ArtPrecacheState();
}

class _ArtPrecacheState extends State<_ArtPrecache> {
  AtchaThemeVariant? _done;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final variant = context.colors.variant;
    if (_done == variant) return;
    _done = variant;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(precachePairArt(context));
      unawaited(
        precacheAtchaArt(context, {
          for (final key in const [
            'predict',
            'who_more',
            'would_you_rather',
            'this_or_that',
            'what_would_you_do',
            'bize_gore',
          ])
            ?AtchaArtwork.forGameType(key),
          AtchaArtwork.miniQuiz,
          AtchaArtwork.conversation,
          AtchaArtwork.dailyRitual,
          AtchaArtwork.sharedHistory,
          AtchaArtwork.ideasHero,
          AtchaArtwork.checkIn,
        }, logicalWidth: 64),
      );
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

extension on Map<String, String> {
  Map<String, String>? get nullIfEmpty => isEmpty ? null : this;
}
