import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../design/design.dart';
import 'deep_links.dart';
import 'placeholder_screens.dart';

/// Route paths. Features navigate with these, never with string literals.
abstract final class Routes {
  static const today = '/today';
  static const play = '/play';
  static const us = '/us';
  static const welcome = '/welcome';
  static const auth = '/auth';
  static const onboarding = '/onboarding';
  static const invite = '/invite';
  static const settings = '/settings';

  static String join(String code) => '/join/${Uri.encodeComponent(code)}';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.today,
    // Session-driven redirects (signed out → welcome, not onboarded →
    // onboarding) belong to the auth/couple features and are added here.
    redirect: (context, state) {
      final code = inviteCodeFromUri(state.uri);
      return code == null ? null : Routes.join(code);
    },
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.today,
                builder: (context, _) =>
                    PlaceholderScreen(title: context.l10n.navToday),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.play,
                builder: (context, _) =>
                    PlaceholderScreen(title: context.l10n.navPlay),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.us,
                builder: (context, _) =>
                    PlaceholderScreen(title: context.l10n.navUs),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.welcome,
        builder: (context, _) => WelcomePlaceholder(
          onStart: () => context.go(Routes.auth),
          onHaveCode: () => context.go(Routes.invite),
        ),
      ),
      GoRoute(
        path: Routes.auth,
        builder: (context, _) =>
            PlaceholderScreen(title: context.l10n.welcomeStart, showBack: true),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, _) =>
            PlaceholderScreen(title: context.l10n.welcomeTitle),
      ),
      GoRoute(
        path: Routes.invite,
        builder: (context, _) => PlaceholderScreen(
          title: context.l10n.welcomeHaveCode,
          showBack: true,
        ),
      ),
      GoRoute(
        path: '/join/:code',
        builder: (context, state) => PlaceholderScreen(
          title: state.pathParameters['code']!,
          showBack: true,
        ),
      ),
      GoRoute(
        path: Routes.settings,
        builder: (context, _) => PlaceholderScreen(
          title: context.l10n.settingsTitle,
          showBack: true,
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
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
      body: shell,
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
