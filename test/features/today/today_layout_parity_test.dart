// Bugün in every language is the same interface: the path card and
// the journey step card render without overflow on a standard and a small phone, the
// focus action stays on the first screen, and at large text everything
// grows without running off the screen.
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';
import 'today_menu_test.dart' show journey, rounds, topic;

const _locales = [
  Locale('tr'),
  Locale('en'),
  Locale('de'),
  Locale('uk'),
  Locale('pt', 'BR'),
  Locale('fr'),
  Locale('es'),
];

Future<void> _pump(
  WidgetTester tester, {
  required Locale locale,
  required AtchaDevice device,
  double textScale = 1,
}) async {
  final payload = Fixtures.todayPayload().toJson();
  final today = (payload['today'] as Map).cast<String, Object?>();
  today['rounds'] = rounds();
  today['journey'] = journey();
  today['topic'] = topic();
  final env = RitualEnv(
    today: FakeTodayRepository(
      payload: TodayPayload.fromJson({...payload, 'today': today}),
    ),
  );
  await env.init();
  await pumpScreen(
    tester,
    env.scope(const ShellFrame(child: TodayScreen())),
    device: device,
    locale: locale,
    textScale: textScale,
  );
  await tester.pump(const Duration(seconds: 1));
  expect(tester.takeException(), isNull, reason: '$locale ${textScale}x');
  expect(find.byKey(const ValueKey('today-flow')), findsOne);
  expect(find.byKey(const ValueKey('today-flow-step-warmup')), findsOne);
  expect(find.byKey(const ValueKey('today-journey')), findsOne);
}

void main() {
  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    testWidgets(
      'Bugün keeps its hierarchy in all languages on ${device.name}',
      (tester) async {
        for (final locale in _locales) {
          await _pump(tester, locale: locale, device: device);
          final cta = tester.getRect(
            find.byKey(const ValueKey('today-flow-cta')),
          );
          final screen =
              tester.view.physicalSize / tester.view.devicePixelRatio;
          expect(cta.bottom, lessThan(screen.height - 64), reason: '$locale');
        }
      },
    );
  }

  testWidgets('Bugün at large text stays inside the screen in every language', (
    tester,
  ) async {
    for (final locale in _locales) {
      await _pump(
        tester,
        locale: locale,
        device: AtchaDevice.standard,
        textScale: 2,
      );
    }
  });
}
