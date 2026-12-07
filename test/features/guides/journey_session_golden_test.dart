@Tags(['golden'])
library;

import 'package:atcha/design/atolye/atolye.dart';
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/guides/presentation/guide_session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/play_showcase.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

/// The step player of a journey ("Günün sonunda": a read step, a together step
/// with its timer, a scale and a text question) in each state it can be in,
/// drawn in the board's language. Goldens:
/// `test/features/guides/goldens/journey_<name>_<device>.png`.
void main() {
  const guide = 'g_gunun_sonunda';
  const activity = 'guide-act-1';

  Future<void> golden(String name, AtchaDevice device) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/journey_${name}_${device.name}.png'),
  ).whenComplete(() => debugDisableShadows = true);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  /// The showcase with the journey open: [mine] / [partner] are the answer
  /// steps each of you answered, [opened] the ones you opened together.
  PlayKit kit({
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
  }) {
    final kit = PlayKit.showcase()..extra = castFaces();
    final session = PlayShowcase.guideSession(
      guide,
      mine: mine,
      partner: partner,
      opened: opened,
    );
    kit.guides!.sessions[activity] = session;
    final words = {
      2: (const ScaleAnswer(4), const ScaleAnswer(3)),
      3: (
        const TextAnswer('Yarın için ona sabah kahvesini hazırlarım.'),
        const TextAnswer(
          'Kapıda karşılayıp bütün gün nasıl geçtiğini sorarım.',
        ),
      ),
    };
    for (final item in PlayShowcase.itemsOf(session)) {
      kit.answers.put(item);
      final pair = words[item.position];
      if (pair == null) continue;
      if (mine.contains(item.position)) {
        kit.answers.answers.add(
          AnswerRecord(
            itemId: item.id,
            userId: TestSessions.me,
            value: pair.$1,
          ),
        );
      }
      if (partner.contains(item.position)) {
        kit.answers.answers.add(
          AnswerRecord(
            itemId: item.id,
            userId: TestSessions.partnerId,
            value: pair.$2,
          ),
        );
      }
    }
    return kit;
  }

  Future<void> open(
    WidgetTester tester,
    PlayKit kit, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double? height,
    double textScale = 1,
  }) async {
    // A phone's own height: a page that only fills a taller canvas would
    // show room no phone has.
    await pumpPlay(
      tester,
      kit,
      const GuideSessionScreen(activityId: activity),
      variant: variant,
      device: height == null ? device : device.withHeight(height),
      textScale: textScale,
      forGolden: true,
    );
    await settle(tester);
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.text('Devam'));
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.tap(find.byType(AtIconButton).first);
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
  }

  Future<void> shot(
    WidgetTester tester,
    String name, {
    AtchaDevice device = AtchaDevice.standard,
  }) async {
    await precacheCastFaces(tester);
    expect(tester.takeException(), isNull);
    await boardShot(tester, name);
    await golden(name, device);
  }

  testWidgets('a read step', (tester) async {
    await open(tester, kit());
    await shot(tester, 'read');
  });

  testWidgets('a read step, the daylight look', (tester) async {
    await open(tester, kit(), variant: AtchaThemeVariant.yellow);
    await shot(tester, 'read_sun');
  });

  testWidgets('a together step with its timer', (tester) async {
    await open(tester, kit());
    await next(tester);
    await shot(tester, 'together');
  });

  testWidgets('a question to answer', (tester) async {
    await open(tester, kit());
    await next(tester);
    await next(tester);
    await shot(tester, 'answer');
  });

  testWidgets('a question to answer, the daylight look', (tester) async {
    await open(tester, kit(), variant: AtchaThemeVariant.yellow);
    await next(tester);
    await next(tester);
    await shot(tester, 'answer_sun');
  });

  testWidgets('your answer sealed, waiting for your partner', (tester) async {
    await open(tester, kit(mine: {2}));
    await back(tester);
    await shot(tester, 'sealed');
  });

  testWidgets('both answered, ready to open', (tester) async {
    await open(tester, kit(mine: {2}, partner: {2}));
    await back(tester);
    await shot(tester, 'ready');
  });

  testWidgets('the answers opened, with the conversation', (tester) async {
    await open(tester, kit(mine: {2}, partner: {2}, opened: {2}));
    await back(tester);
    await shot(tester, 'reveal');
  });

  testWidgets('the answers opened, the daylight look', (tester) async {
    await open(
      tester,
      kit(mine: {2}, partner: {2}, opened: {2}),
      variant: AtchaThemeVariant.yellow,
    );
    await back(tester);
    await shot(tester, 'reveal_sun');
  });

  testWidgets('your part is done, your partner is on the way', (tester) async {
    await open(tester, kit(mine: {2, 3}, partner: {2}));
    await shot(tester, 'waiting');
  });

  testWidgets('finished together', (tester) async {
    await open(tester, kit(mine: {2, 3}, partner: {2, 3}, opened: {2, 3}));
    await shot(tester, 'done');
  });

  testWidgets('a together step at 2x text on a small phone', (tester) async {
    await open(
      tester,
      kit(),
      device: AtchaDevice.small,
      height: 1500,
      textScale: 2,
    );
    await next(tester);
    await shot(tester, 'together_text2x', device: AtchaDevice.small);
  });

  testWidgets('your answer sealed at 2x text on a small phone', (tester) async {
    await open(
      tester,
      kit(mine: {2}),
      device: AtchaDevice.small,
      height: 1500,
      textScale: 2,
    );
    await back(tester);
    await shot(tester, 'sealed_text2x', device: AtchaDevice.small);
  });
}
