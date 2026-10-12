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

  testWidgets('English device gets English labels', (tester) async {
    await _pumpApp(tester, const Locale('en', 'US'));
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Us'), findsOneWidget);
  });

  testWidgets('invite links land on /join/<code>', (tester) async {
    await _pumpApp(tester, const Locale('tr', 'TR'));
    final router = GoRouter.of(tester.element(find.text('Keşfet')));

    router.go('/i/K7QM2X');
    await tester.pumpAndSettle();
    expect(router.state.uri.path, '/join/K7QM2X');
  });

  test('locale: the phone language when Atcha speaks it, else English', () {
    expect(resolveAtchaLocale(const Locale('en', 'GB')), const Locale('en'));
    expect(resolveAtchaLocale(const Locale('tr', 'TR')), const Locale('tr'));
    expect(resolveAtchaLocale(const Locale('de', 'AT')), const Locale('de'));
    expect(resolveAtchaLocale(const Locale('pt', 'PT')), const Locale('pt', 'BR'));
    expect(resolveAtchaLocale(const Locale('uk')), const Locale('uk'));
    expect(resolveAtchaLocale(const Locale('ru')), const Locale('en'));
    expect(resolveAtchaLocale(const Locale('it')), const Locale('en'));
    expect(resolveAtchaLocale(null), const Locale('en'));
  });
}
