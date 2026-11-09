// Geçmiş 1.2: "Sözlerinizden", one of your own opened daily answers from at
// least a week ago, both sides, one tap from its conversation.
import 'package:atcha/features/memories/presentation/answer_echo.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../helpers/pump.dart';

void main() {
  test('reads a full echo and nothing less', () {
    final e = AnswerEcho.fromJson(const {
      'activity_id': 'a-1',
      'day': '2026-10-20',
      'prompt': {'tr': 'En sevdiğin sabah?'},
      'mine': 'Pazar kahvaltısı',
      'partner': 'Denize karşı',
    });
    expect(e!.activityId, 'a-1');
    expect(e.day, DateTime(2026, 10, 20));
    expect(e.prompt.resolve('tr'), 'En sevdiğin sabah?');
    expect(AnswerEcho.fromJson(null), isNull);
    expect(AnswerEcho.fromJson(const {'activity_id': 'a-1'}), isNull);
  });

  testWidgets('both answers on paper, the partner first', (tester) async {
    final env = RitualEnv(
      extra: [
        answerEchoProvider.overrideWith(
          (ref) async => AnswerEcho(
            activityId: 'a-1',
            prompt: LocalizedText.fromJson(const {'tr': 'En sevdiğin sabah?'}),
            mine: 'Pazar kahvaltısı',
            partner: 'Denize karşı',
            day: DateTime(2026, 10, 20),
          ),
        ),
      ],
    );
    await env.init();
    await pumpScreen(tester, env.scope(const AnswerEchoPaper()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('gecmis-echo')), findsOne);
    expect(find.text('En sevdiğin sabah?'), findsOne);
    final partner = tester.getTopLeft(find.text('Denize karşı')).dy;
    final mine = tester.getTopLeft(find.text('Pazar kahvaltısı')).dy;
    expect(partner, lessThan(mine));
    expect(find.textContaining('Bugün olsa ne derdiniz?'), findsOne);
  });

  testWidgets('no echo yet: nothing at all', (tester) async {
    final env = RitualEnv(
      extra: [answerEchoProvider.overrideWith((ref) async => null)],
    );
    await env.init();
    await pumpScreen(tester, env.scope(const AnswerEchoPaper()));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('gecmis-echo')), findsNothing);
  });
}
