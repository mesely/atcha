import 'package:atcha/app/app.dart';
import 'package:atcha/app/router.dart';
import 'package:atcha/core/storage/preferences.dart';
import 'package:atcha/features/session/data/session_repository.dart';
import 'package:atcha/l10n/locale_registry.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fakes/fake_session_repository.dart';

Future<void> _pumpApp(WidgetTester tester, Locale deviceLocale) async {
  tester.platformDispatcher.localesTestValue = [deviceLocale];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        sessionRepositoryProvider.overrideWithValue(
          FakeSessionRepository(TestSessions.connected()),
        ),
      ],
      child: const AtchaApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('five tabs in Turkish, tab switching', (tester) async {
    await _pumpApp(tester, const Locale('tr', 'TR'));

    expect(find.text('Bugün'), findsWidgets);
    expect(find.text('Keşfet'), findsOneWidget);
    expect(find.text('Biz'), findsOneWidget);

    await tester.tap(find.text('Keşfet'));
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.text('Keşfet').first));
    expect(router.state.uri.path, Routes.play);
  });

  testWidgets('an English device still gets Turkish labels (1.1)', (
    tester,
  ) async {
    await _pumpApp(tester, const Locale('en', 'US'));
    expect(find.text('Bugün'), findsWidgets);
    expect(find.text('Keşfet'), findsOneWidget);
    expect(find.text('Biz'), findsOneWidget);
    expect(find.text('Today'), findsNothing);
  });

  testWidgets('invite links land on /join/<code>', (tester) async {
    await _pumpApp(tester, const Locale('tr', 'TR'));
    final router = GoRouter.of(tester.element(find.text('Keşfet')));

    router.go('/i/K7QM2X');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/join/K7QM2X');
  });

  test('locale: Turkish whatever the phone speaks (1.1 is Turkish only)', () {
    for (final l in const [
      Locale('en', 'GB'),
      Locale('tr', 'TR'),
      Locale('de', 'AT'),
      Locale('pt', 'PT'),
      Locale('uk'),
      Locale('ru'),
    ]) {
      expect(resolveAtchaLocale(l), const Locale('tr'));
    }
    expect(resolveAtchaLocale(null), const Locale('tr'));
    expect(supportedAtchaLocales, const [Locale('tr')]);
  });
}
