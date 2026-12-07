@Tags(['golden'])
library;

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/guides/presentation/guide_session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/fake_session_repository.dart';
import '../../fakes/play_showcase.dart';
import '../../fakes/spoken_guides.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../play/play_test_harness.dart';

/// A spoken journey ("Aynada sen": a setup, the part said out loud, hearts
/// and words about the other's telling) at each stage, in both looks.
/// Goldens: `test/features/guides/goldens/journey_<stage>_<theme>.png`.
void main() {
  const activity = 'guide-act-1';

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  /// [mine] / [partner] are the answer positions each of you answered.
  PlayKit kit({Set<int> mine = const {}, Set<int> partner = const {}}) {
    final kit = PlayKit.showcase()..extra = castFaces();
    final session = SpokenGuides.session(
      SpokenGuides.mirror,
      mine: mine,
      partner: partner,
      opened: mine.intersection(partner),
    );
    kit.guides!.sessions[activity] = session;
    final words = {
      2: (const ScaleAnswer(4), const ScaleAnswer(5)),
      3: (
        const TextAnswer('Kaşlarımı bu kadar kaldırdığımı hiç bilmiyordum.'),
        const TextAnswer('Sabah sesimi fazla iyi yaptı, biraz alındım.'),
      ),
    };
    for (final item in PlayShowcase.itemsOf(session)) {
      kit.answers.put(item);
      final pair = words[item.position]!;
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

  Future<void> next(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pump(const Duration(milliseconds: 500));
    await settle(tester);
  }

  /// Opens the journey in [variant], walks it with [walk] and records
  /// `journey_<stage>_<red|sun>`.
  void shot(
    String stage,
    PlayKit Function() make, {
    List<String> walk = const [],
    Future<void> Function(WidgetTester tester)? then,
  }) {
    for (final variant in [AtchaThemeVariant.red, AtchaThemeVariant.yellow]) {
      final name =
          'journey_${stage}_${variant == AtchaThemeVariant.red ? 'red' : 'sun'}';
      testWidgets(name, (tester) async {
        await pumpPlay(
          tester,
          make(),
          const GuideSessionScreen(activityId: activity),
          variant: variant,
          forGolden: true,
        );
        await settle(tester);
        for (final label in walk) {
          await next(tester, label);
        }
        await then?.call(tester);
        await precacheCastFaces(tester);
        expect(tester.takeException(), isNull);
        await boardShot(tester, name);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/$name.png'),
        ).whenComplete(() => debugDisableShadows = true);
      });
    }
  }

  shot('setup', kit);
  shot('talk', kit, walk: ['Hazırız']);
  shot(
    'reflection',
    kit,
    walk: ['Hazırız', 'Konuştuk'],
    then: (tester) async {
      await tester.tap(find.byKey(const ValueKey('heart-4')));
      await tester.pump(const Duration(milliseconds: 400));
    },
  );
  shot('waiting', () => kit(mine: {2, 3}, partner: {2}));
  shot('reveal', () => kit(mine: {2, 3}, partner: {2, 3}));
}
