import 'package:atcha/design/design.dart' show AtButton;
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/question/presentation/widgets/session_faces.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fake_play_repository.dart';
import '../../helpers/board_shot.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

GameSession custom(
  String game, {
  String format = 'choice',
  String mode = 'match',
  List<String>? options,
  List<String>? prompts,
  bool hearts = false,
  String? target,
  int myAnswered = 0,
}) {
  Map<String, Object?> t(String s) => {'tr': s};
  final texts =
      prompts ??
      [
        'Bir tatilde ilk gün ne yapmak isterim?',
        'Yorgun bir akşam en çok neye ihtiyaç duyarım?',
        'Moralim bozukken beni en çok ne iyi gelir?',
        'Hafta sonu sabahı ilk ne yaparım?',
        'Hangi hediye beni en çok şaşırtır?',
      ];
  return GameSession.fromJson({
    'id': 'act-1',
    'game_type_id': game,
    'pack_id': 'eglenceli',
    'created_at': '2026-10-01T18:00:00Z',
    'created_by_me': true,
    'items': [
      for (var i = 0; i < 5; i++)
        {
          'id': 'it-$i',
          'position': i,
          'format': format,
          'mode': mode,
          'prompt': t(texts[i % texts.length]),
          'target': ?target,
          'options': options == null
              ? null
              : [
                  for (final (j, o) in options.indexed)
                    {'id': 'o$j', 'label': t(o)},
                ],
          if (format == 'scale')
            'scale_labels': {
              'min': t('Hiç'),
              'max': t('Çok'),
              if (hearts) 'kind': 'hearts',
            },
          'tone': 'light',
          'my_answered': i < myAnswered,
          'partner_answered': i < 2,
          'revealed': false,
          'my_opened': false,
          'partner_opened': false,
        },
    ],
  });
}

/// One item of every kind a round screen can show, in the order of the
/// grammars: [name], the session, what to tap to pick, and what the screen
/// must say.
typedef _Case = ({
  String name,
  GameSession session,
  String? tap,
  String? heading,
});

List<_Case> _cases() => [
  (
    name: 'predict_choice',
    session: custom(
      'predict',
      options: ['Uzun bir yürüyüş', 'Evde film', 'Arkadaşlarla yemek'],
    ),
    tap: 'Evde film',
    heading: 'SENİN CEVABIN',
  ),
  (
    name: 'predict_text',
    session: custom('predict', format: 'text'),
    tap: null,
    heading: 'SENİN CEVABIN',
  ),
  (
    name: 'predict_scale',
    session: custom('predict', format: 'scale'),
    tap: '4',
    heading: 'SENİN CEVABIN',
  ),
  (
    name: 'who',
    session: custom('who_more', format: 'who', mode: 'who'),
    tap: 'Hilal',
    heading: null,
  ),
  (
    name: 'wyr',
    session: custom(
      'would_you_rather',
      format: 'binary',
      options: ['Sabah erkenden yürüyüş', 'Gece geç saatte film'],
    ),
    tap: 'Gece geç saatte film',
    heading: null,
  ),
  (
    name: 'tot',
    session: custom(
      'this_or_that',
      format: 'binary',
      options: ['Deniz', 'Dağ'],
      prompts: ['Tatil için'],
    ),
    tap: 'Dağ',
    heading: null,
  ),
  (
    name: 'flags',
    session: custom(
      'red_green',
      format: 'binary',
      options: ['Kırmızı bayrak', 'Yeşil bayrak'],
      prompts: ['Mesajlara saatler sonra cevap vermek'],
    ),
    tap: 'Yeşil bayrak',
    heading: 'SENİN CEVABIN',
  ),
  (
    // 1.2 Neşter II: Hangi Bayrak? with the grey flag between the two.
    name: 'flags3',
    session: custom(
      'red_green',
      options: ['Kırmızı bayrak', 'Gri bayrak', 'Yeşil bayrak'],
      prompts: [
        'Biri, sevgilisinin ailesine söylemediği bir derdini "sen de rahatla" diye kendi annesine anlatıyor.',
      ],
    ),
    tap: 'Gri bayrak',
    heading: 'SENİN CEVABIN',
  ),
  (
    name: 'scenario',
    session: custom(
      'what_would_you_do',
      options: ['Hemen konuşurum', 'Biraz zaman tanırım', 'Sarılıp susarım'],
      prompts: [
        'Akşam yemeği hazır, partnerin geç kalıyor. Mesaj da yok. Sen ne yapardın?',
      ],
    ),
    tap: 'Biraz zaman tanırım',
    heading: 'SENARYO 1',
  ),
  (
    name: 'guess_choice',
    session: custom(
      'bizim_quiz',
      options: ['Uzun bir yürüyüş', 'Evde film', 'Arkadaşlarla yemek'],
      target: 'partner',
    ),
    tap: 'Evde film',
    heading: 'HİLAL HAKKINDA',
  ),
  (
    name: 'guess_scale',
    session: custom('bizim_quiz', format: 'scale', target: 'partner'),
    tap: '3',
    heading: 'HİLAL HAKKINDA',
  ),
  (
    name: 'guess_text',
    session: custom('bizim_quiz', format: 'text', target: 'partner'),
    tap: null,
    heading: 'HİLAL HAKKINDA',
  ),
  (
    name: 'hearts',
    session: custom('kac_kalp', format: 'scale', hearts: true),
    tap: null,
    heading: 'SENİN CEVABIN',
  ),
];

void main() {
  _bridge();
  void t(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          debugDisableShadows = true;
        }
      });

  Future<void> open(
    WidgetTester tester,
    GameSession session, {
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    double textScale = 1,
    AtchaDevice device = AtchaDevice.standard,
  }) async {
    // A fresh tree: the screen keeps what it read for the last session.
    await tester.pumpWidget(const SizedBox());
    await pumpPlay(
      tester,
      PlayKit(play: FakePlayRepository(sessions: {'act-1': session})),
      const SessionScreen(activityId: 'act-1'),
      variant: variant,
      textScale: textScale,
      device: device,
      forGolden: true,
    );
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settleImages(tester, finishArtFade: true);
    await boardShot(tester, name);
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('every family reads in its own grammar', () {
    for (final c in _cases()) {
      t('${c.name}: looks right, a pick moves on', (tester) async {
        await open(tester, c.session);
        expect(tester.takeException(), isNull);
        expect(find.text('1/5'), findsOneWidget);
        if (c.heading != null) expect(find.text(c.heading!), findsOneWidget);
        await shot(tester, '${c.name}_red');
        final tap = c.tap;
        if (tap != null) {
          await tester.tap(find.text(tap).first);
          await settle(tester);
          expect(find.text('2/5'), findsOneWidget, reason: 'the pick moved on');
        }
        expect(tester.takeException(), isNull);
      });

      t('${c.name}: fits a small phone at 2x text', (tester) async {
        await open(tester, c.session, textScale: 2, device: AtchaDevice.small);
        expect(tester.takeException(), isNull);
        await shot(tester, '${c.name}_2x');
      });

      t('${c.name}: the light look', (tester) async {
        await open(tester, c.session, variant: AtchaThemeVariant.yellow);
        expect(tester.takeException(), isNull);
        await shot(tester, '${c.name}_yellow');
      });
    }
  });

  t('a written answer is sent with the button', (tester) async {
    await open(tester, custom('predict', format: 'text'));
    expect(
      tester.widget<AtButton>(find.widgetWithText(AtButton, 'Devam')).onPressed,
      isNull,
      reason: 'nothing written yet',
    );
    await tester.enterText(find.byType(TextField).first, 'Deniz kenarı');
    await tester.pump();
    await tester.tap(find.text('Devam'));
    await settle(tester);
    expect(find.text('2/5'), findsOneWidget);
  });

  t('the partner is present in the round; the pick is a draft', (tester) async {
    await open(
      tester,
      custom(
        'predict',
        options: ['Uzun bir yürüyüş', 'Evde film', 'Arkadaşlarla yemek'],
      ),
    );
    expect(find.text('Hilal · 2/5'), findsOneWidget);
    expect(
      find.text('Cevapların, iki taraf da bitirene kadar gizli kalır.'),
      findsOneWidget,
    );
    expect(find.byType(SessionFace), findsWidgets);
  });

  t('your last answers are on their way: the sealed letter', (tester) async {
    final kit = PlayKit(
      play: FakePlayRepository(
        sessions: {
          'act-1': custom(
            'predict',
            options: ['Uzun bir yürüyüş', 'Evde film', 'Arkadaşlarla yemek'],
            myAnswered: 4,
          ),
        },
      ),
    )..online = false;
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      forGolden: true,
    );
    await tester.tap(find.text('Evde film'));
    await settle(tester);
    await tester.tap(find.text('Gönder'));
    await settle(tester);
    expect(find.text('Senin turun tamam.'), findsOneWidget);
    expect(find.text('5 cevabın mühürlendi'), findsOneWidget);
    expect(find.text('Bağlantı gelince gönderilecek'), findsOneWidget);
    expect(find.text('Hilal · 2/5'), findsOneWidget);
    await shot(tester, 'waiting_red');
    expect(tester.takeException(), isNull);
  });
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void _bridge() {
  // Bugün 1.2: a warm-up opened from Today hands over to the day's question.
  testWidgets('the warm-up ends on an invitation to the day\'s question', (
    tester,
  ) async {
    final kit = PlayKit(
      play: FakePlayRepository(
        sessions: {
          'act-1': custom(
            'predict',
            options: ['Uzun bir yürüyüş', 'Evde film', 'Arkadaşlarla yemek'],
            myAnswered: 4,
          ),
        },
      ),
    );
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1', thenItemId: 'item-1'),
    );
    await tester.tap(find.text('Evde film'));
    await _settle(tester);
    await tester.tap(find.text('Gönder'));
    await _settle(tester);
    expect(find.byKey(const ValueKey('flow-bridge')), findsOneWidget);
    expect(find.text('Soruya geç'), findsOneWidget);
    expect(find.text('Sonra'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
