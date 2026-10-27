// A journey that is finished does not walk you back through its steps: the
// top button is a close that leaves to Keşfet. Mid-journey it still steps back.
import 'package:atcha/features/guides/presentation/guide_session_screen.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_session_repository.dart';
import '../../fakes/play_showcase.dart';
import '../../helpers/pump.dart';
import '../play/play_test_harness.dart';

void main() {
  const guide = 'g_gunun_sonunda';
  const activity = 'guide-act-1';

  PlayKit kit({
    Set<int> mine = const {},
    Set<int> partner = const {},
    Set<int> opened = const {},
  }) {
    final kit = PlayKit.showcase();
    final session = PlayShowcase.guideSession(
      guide,
      mine: mine,
      partner: partner,
      opened: opened,
    );
    kit.guides!.sessions[activity] = session;
    for (final item in PlayShowcase.itemsOf(session)) {
      kit.answers.put(item);
      if (mine.contains(item.position)) {
        kit.answers.answers.add(
          AnswerRecord(
            itemId: item.id,
            userId: TestSessions.me,
            value: const ScaleAnswer(4),
          ),
        );
      }
      if (partner.contains(item.position)) {
        kit.answers.answers.add(
          AnswerRecord(
            itemId: item.id,
            userId: TestSessions.partnerId,
            value: const ScaleAnswer(3),
          ),
        );
      }
    }
    return kit;
  }

  Future<void> open(WidgetTester tester, PlayKit kit) async {
    await pumpPlay(
      tester,
      kit,
      const GuideSessionScreen(activityId: activity),
      device: AtchaDevice.standard.withHeight(1100),
    );
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('on the last page the top button closes, it does not go back', (
    tester,
  ) async {
    await open(tester, kit(mine: {2, 3}, partner: {2, 3}, opened: {2, 3}));
    expect(find.bySemanticsLabel('Kapat'), findsOneWidget);
    expect(find.bySemanticsLabel('Geri'), findsNothing);
  });

  testWidgets('in the middle of a journey the top button still steps back', (
    tester,
  ) async {
    await open(tester, kit());
    // The first step: the way out is a close; one step on it is a back.
    expect(find.bySemanticsLabel('Kapat'), findsOneWidget);
    await tester.tap(find.text('Devam'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.bySemanticsLabel('Geri'), findsOneWidget);
  });
}
