import 'dart:async';

import 'package:atcha/app/router.dart';
import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/core/supabase/supabase_providers.dart';
import 'package:atcha/features/notifications/data/push_service.dart';
import 'package:atcha/features/notifications/domain/push_route.dart';
import 'package:atcha/features/notifications/presentation/push_coordinator.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../fakes/fake_account.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/recording_analytics.dart';

const _item = '6f1c2b8e-1d2a-4b7e-9a51-0c3f4d5e6a7b';

/// A notification tapped while the app was closed opens its screen, not
/// Today, even though the session is still loading when the tap arrives.
void main() {
  Future<(GoRouter, FakeSessionRepository)> launch(
    WidgetTester tester, {
    required bool onboarded,
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final sessions = FakeSessionRepository(
      TestSessions.connected(onboarded: onboarded),
    )..fetchGate = Completer<void>();
    final push = FakePushService()
      ..initial = const PushTap(kind: 'reveal_ready', refId: _item);
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionRepositoryProvider.overrideWithValue(sessions),
        pushServiceProvider.overrideWithValue(push),
        analyticsProvider.overrideWithValue(RecordingAnalytics()),
        rpcInvokerProvider.overrideWithValue((_, _) async {}),
        routerProvider.overrideWith((ref) {
          final refresh = ValueNotifier<int>(0);
          ref.listen(sessionProvider, (_, _) => refresh.value++);
          Widget page(GoRouterState s) => Text(s.uri.toString());
          return GoRouter(
            initialLocation: Routes.splash,
            refreshListenable: refresh,
            redirect: (_, state) =>
                sessionRedirect(ref.read(sessionProvider), state.uri),
            routes: [
              for (final path in [
                Routes.splash,
                Routes.today,
                Routes.onboarding,
                Routes.welcome,
                '/answer/:id',
              ])
                GoRoute(path: path, builder: (_, s) => page(s)),
            ],
          );
        }),
      ],
    );
    addTearDown(container.dispose);
    final router = container.read(routerProvider);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    container
      ..listen(sessionProvider, (_, _) {})
      ..read(pushCoordinatorProvider);
    await tester.pump();
    return (router, sessions);
  }

  String where(GoRouter r) => r.routerDelegate.currentConfiguration.uri.path;

  testWidgets(
    'waits for the session, then opens the tapped answer over Today',
    (tester) async {
      final (router, sessions) = await launch(tester, onboarded: true);
      // Still loading: the tap is held, not opened and not lost.
      expect(find.text('/answer/$_item'), findsNothing);

      sessions.fetchGate!.complete();
      await tester.pumpAndSettle();
      // The answer is on screen, pushed over Today.
      expect(find.text('/answer/$_item'), findsOneWidget);
      expect(router.canPop(), isTrue);

      // Back lands on Today, not on the splash screen.
      router.pop();
      await tester.pumpAndSettle();
      expect(find.text(Routes.today), findsOneWidget);
      expect(where(router), Routes.today);
    },
  );

  testWidgets('opens nothing for a user who has not finished onboarding', (
    tester,
  ) async {
    final (router, sessions) = await launch(tester, onboarded: false);
    sessions.fetchGate!.complete();
    await tester.pumpAndSettle();
    expect(where(router), Routes.onboarding);
  });
}
