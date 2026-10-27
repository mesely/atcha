@Tags(['golden'])
library;

import 'package:atcha/design/design.dart';
import 'package:atcha/features/custom_question/data/custom_question_repository.dart';
import 'package:atcha/features/custom_question/domain/custom_question.dart';
import 'package:atcha/features/custom_question/presentation/ask_screen.dart';
import 'package:atcha/features/premium/data/entitlement_repository.dart';
import 'package:atcha/features/premium/domain/entitlement.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/session/presentation/session_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/daily_ritual_harness.dart';
import '../../fakes/fake_round4_repositories.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';

/// "Kendi sorunu sor" in the Atölye language (no frame of the board: it is
/// built like `answer`: ruled paper, tape, the pair peeking, a paper button).
/// Goldens: `goldens/ask_<name>.png`.
void main() {
  Future<void> golden(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/ask_$name.png'),
  ).whenComplete(() => debugDisableShadows = true);

  AskedQuestion asked(String id, {required bool byMe, bool revealed = false}) =>
      AskedQuestion.fromJson({
        'id': 'act-$id',
        'created_by_me': byMe,
        'created_at': '2026-10-01T10:00:00Z',
        'item': {
          'id': 'item-$id',
          'prompt': {
            'tr': id == '1'
                ? 'Birlikte yaşlandığımızda en çok neyi özleyeceğimizi düşünüyorsun?'
                : 'Bu hafta seni en çok ne mutlu etti?',
          },
          'format': 'text',
          'my_answered': revealed || byMe,
          'partner_answered': true,
          'revealed': revealed,
        },
      });

  Future<void> pumpAsk(
    WidgetTester tester, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
    SessionSnapshot? session,
    bool premium = true,
    List<AskedQuestion> list = const [],
  }) async {
    await pumpScreen(
      tester,
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sessionProvider.overrideWith(
            () => FixedSession(session ?? TestSessions.connected()),
          ),
          entitlementProvider.overrideWith(
            (ref) async => premium
                ? const Entitlement(isPremium: true, purchasedByMe: true)
                : Entitlement.free,
          ),
          customQuestionRepositoryProvider.overrideWithValue(
            FakeCustomQuestionRepository(premium: premium, asked: [...list]),
          ),
        ],
        child: const AskScreen(),
      ),
      device: device,
      textScale: textScale,
      variant: variant,
      forGolden: true,
    );
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }
    await settleImages(tester);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    expect(tester.takeException(), isNull);
    await boardShot(tester, 'ask_$name');
    await golden(name);
  }

  final tall = AtchaDevice.standard.withHeight(1500);

  for (final (variant, look) in [
    (AtchaThemeVariant.red, ''),
    (AtchaThemeVariant.yellow, '_sun'),
  ]) {
    testWidgets('writing on ruled paper$look', (tester) async {
      await pumpAsk(
        tester,
        variant: variant,
        device: tall,
        list: [asked('1', byMe: false), asked('2', byMe: true, revealed: true)],
      );
      await tester.enterText(
        find.byType(EditableText).first,
        'Bir hafta sonu her şeyi bırakıp gitsek nereye gitmek isterdin?',
      );
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, 'write$look');
    });

    testWidgets('options of a question$look', (tester) async {
      await pumpAsk(tester, variant: variant, device: tall);
      await tester.enterText(
        find.byType(EditableText).first,
        'Bir hafta sonu kaçsak nereye gideriz?',
      );
      await tester.tap(find.text('Seçenekler'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(EditableText).at(1), 'Kaş');
      await tester.pump(const Duration(milliseconds: 300));
      await shot(tester, 'options$look');
    });

    testWidgets('Atcha+ asks first$look', (tester) async {
      await pumpAsk(tester, variant: variant, premium: false);
      await shot(tester, 'premium$look');
    });

    testWidgets('no partner yet$look', (tester) async {
      await pumpAsk(tester, variant: variant, session: TestSessions.solo());
      await shot(tester, 'solo$look');
    });
  }

  testWidgets('a compact phone at 2x text', (tester) async {
    await pumpAsk(
      tester,
      device: AtchaDevice.small.withHeight(1900),
      textScale: 2,
      list: [asked('1', byMe: false)],
    );
    await tester.enterText(
      find.byType(EditableText).first,
      'Bu hafta seni en çok ne mutlu etti?',
    );
    await tester.tap(find.text('Seçenekler'));
    await tester.pumpAndSettle();
    await shot(tester, 'text2x');
  });
}
