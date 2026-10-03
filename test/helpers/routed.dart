import 'package:atcha/core/analytics/analytics.dart';
import 'package:atcha/core/time/clock.dart';
import 'package:atcha/design/design.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:atcha/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../fakes/daily_ritual_harness.dart';
import '../fakes/fake_session_repository.dart';
import '../fakes/recording_analytics.dart';
import 'pump.dart';

/// Turkish strings, for finders that follow the copy.
final trL10n = lookupAppLocalizations(const Locale('tr'));

/// Pumps [screen] at [path] under a real [GoRouter]; every other location
/// is a stub that names itself ("/answer/x" → "at /answer/x"), so a test
/// can see where a tap led. A connected couple unless [session] says so.
Future<GoRouter> pumpRouted(
  WidgetTester tester, {
  required String path,
  required Widget screen,
  List<Override> overrides = const [],
  SessionSnapshot? session,
  DateTime? now,
}) async {
  final view = tester.view;
  view.physicalSize =
      AtchaDevice.standard.size * AtchaDevice.standard.pixelRatio;
  view.devicePixelRatio = AtchaDevice.standard.pixelRatio;
  addTearDown(view.reset);

  final router = GoRouter(
    initialLocation: path,
    routes: [
      GoRoute(path: path, builder: (_, _) => screen),
      GoRoute(
        path: '/:a/:b',
        builder: (_, state) =>
            Scaffold(body: Center(child: Text('at ${state.uri.path}'))),
      ),
      GoRoute(
        path: '/:a',
        builder: (_, state) =>
            Scaffold(body: Center(child: Text('at ${state.uri.path}'))),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        sessionProvider.overrideWith(
          () => FixedSession(session ?? TestSessions.connected()),
        ),
        analyticsProvider.overrideWithValue(RecordingAnalytics()),
        clockProvider.overrideWithValue(() => now ?? DateTime(2026, 10, 3, 20)),
        ...overrides,
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildAtchaTheme(Brightness.light),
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
  await tester.pump(const Duration(milliseconds: 600));
  return router;
}
