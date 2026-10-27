@Tags(['golden'])
library;

import 'dart:convert';

import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/question/data/answer_draft_store.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/presentation/answer_screen.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/activity_fixtures.dart';
import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_answer_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// The two frames of the Atölye board that belong to the answer flow
/// (`answer`, `reveal`), with the board's own names and words.
void main() {
  const s = Fixtures.status;
  const me = TestSessions.me;
  const prompt = 'Bizim bir şarkımız olsa hangisi olurdu?';
  const defne =
      'Hep aynı yere gidip aynı şarkıyı açıyoruz sanki. İkimizin de ezbere '
      'bildiği o şarkı';
  const kerem =
      'Arabada yüksek sesle söylediğimiz o eski şarkı. Sözlerini yanlış '
      'bilsek de.';

  final session = SessionSnapshot(
    userId: me,
    displayName: 'Defne',
    onboarded: true,
    allowFlirty: false,
    couple: TestSessions.connected().couple,
    partner: const Person(id: TestSessions.partnerId, displayName: 'Kerem'),
  );

  ActivityItem item(Map<String, Object?> status) =>
      ActivityItem.fromJson(Fixtures.itemJson(prompt: prompt, status: status));

  RitualEnv compose() => RitualEnv(
    session: session,
    answers: FakeAnswerRepository(items: {'item-1': item(s())}),
  );

  RitualEnv revealed() => RitualEnv(
    session: session,
    answers: FakeAnswerRepository(
      items: {
        'item-1': item(
          s(my: true, partner: true, revealed: true, myOpened: true),
        ),
      },
      answers: [
        Fixtures.answer('item-1', me, const TextAnswer('$defne.')),
        Fixtures.answer(
          'item-1',
          TestSessions.partnerId,
          const TextAnswer(kerem),
        ),
      ],
    ),
  );

  Future<void> frame(
    WidgetTester tester,
    RitualEnv env,
    String name, {
    Map<String, Object> prefs = const {},
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    await env.init(prefs);
    await pumpScreen(
      tester,
      env.scope(const AnswerScreen(itemId: 'item-1')),
      device: device,
      variant: variant,
      textScale: textScale,
      forGolden: true,
    );
    await tester.pump(const Duration(milliseconds: 600));
    await settleImages(tester);
    await boardShot(tester, name);
    expect(tester.takeException(), isNull);
    debugDisableShadows = true;
  }

  final draft = {
    AnswerDraftStore.key(me, 'item-1'): jsonEncode({
      'value': const TextAnswer(defne).toJson(),
      'prediction': null,
    }),
  };

  testWidgets('board: answer', (tester) async {
    await frame(tester, compose(), 'answer', prefs: draft);
  });

  testWidgets('board: reveal', (tester) async {
    await frame(tester, revealed(), 'reveal');
  });
}
