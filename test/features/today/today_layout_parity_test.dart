// Bugün in every language is the same interface: at one device and text size
// the three invitations (quiz, game, question) keep the same rhythm between
// them whatever the words, and a longer language only ever adds one line of
// text to a card (its topic line wraps), never more; at large text they grow
// without running off the screen. (The one-line summary above them may take
// a second line too, so positions are compared relative to each other.)
import 'package:atcha/features/today/domain/today_payload.dart';
import 'package:atcha/features/today/presentation/today_screen.dart';
import 'package:atcha/features/today/presentation/widgets/daily_question_invitation.dart';
import 'package:atcha/features/today/presentation/widgets/daily_round_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_today_repository.dart';
import '../../helpers/pump.dart';
import 'today_menu_test.dart' show rounds;

const _locales = [
  Locale('tr'),
  Locale('en'),
  Locale('de'),
  Locale('uk'),
  Locale('pt', 'BR'),
  Locale('fr'),
  Locale('es'),
];

Future<List<Rect>> _measure(
  WidgetTester tester, {
  required Locale locale,
  required AtchaDevice device,
  double textScale = 1,
}) async {
  final payload = Fixtures.todayPayload().toJson();
  final today = (payload['today'] as Map).cast<String, Object?>();
  today['rounds'] = rounds();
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
  expect(tester.takeException(), isNull, reason: '$locale ${textScale}x');
  expect(find.byType(DailyRoundCard), findsNWidgets(2));
  final rects = [
    for (final f in [
      find.byType(DailyRoundCard),
      find.byType(DailyQuestionInvitation),
    ])
      for (var i = 0; i < f.evaluate().length; i++) tester.getRect(f.at(i)),
  ];
  await tester.pump(const Duration(seconds: 1));
  return rects;
}

void main() {
  for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
    testWidgets('Bugün keeps one rhythm in all languages on ${device.name}', (
      tester,
    ) async {
      final reference = await _measure(
        tester,
        locale: _locales.first,
        device: device,
      );
      for (final locale in _locales.skip(1)) {
        final rects = await _measure(tester, locale: locale, device: device);
        expect(rects.length, reference.length, reason: '$locale');
        for (var i = 0; i < rects.length; i++) {
          expect(
            rects[i].height,
            inInclusiveRange(
              reference[i].height - 0.5,
              reference[i].height + 20,
            ),
            reason: '$locale card $i grows by at most one line',
          );
          // The gap to the card above: one rhythm in every language.
          if (i > 0) {
            expect(
              rects[i].top - rects[i - 1].bottom,
              closeTo(reference[i].top - reference[i - 1].bottom, 14.5),
              reason: '$locale gap above card $i',
            );
          }
        }
      }
    });
  }

  testWidgets('Bugün at large text stays inside the screen in every language', (
    tester,
  ) async {
    for (final locale in _locales) {
      final rects = await _measure(
        tester,
        locale: locale,
        device: AtchaDevice.small,
        textScale: 2,
      );
      for (final r in rects) {
        expect(r.left, greaterThanOrEqualTo(0), reason: '$locale');
        expect(r.right, lessThanOrEqualTo(360.5), reason: '$locale');
      }
    }
  });
}
