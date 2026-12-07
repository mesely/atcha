import 'package:atcha/design/design.dart' show AtButton;
import 'package:atcha/design/tokens.dart' show AtchaThemeVariant;
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/play_catalog.dart';
import 'package:atcha/features/play/presentation/session_screen.dart';
import 'package:atcha/features/play/presentation/widgets/rounds/hearts_rounds.dart'
    show withSubject;
import 'package:atcha/features/play/presentation/widgets/rounds/round_look.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/question/domain/pending_answer.dart'
    show submitAnswerRpc;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/cast_faces.dart';
import '../../fakes/fake_play_repository.dart';
import '../../fakes/fake_session_repository.dart';
import '../../helpers/golden.dart';
import '../../helpers/pump.dart';
import 'play_test_harness.dart';

Map<String, Object?> _t(String s) => {'tr': s};

const _ladders = [
  (
    'Bir pazar gününü en çok ne güzelleştirir?',
    ['Uzun bir kahvaltı', 'Deniz kenarı', 'Eşe dosta uğramak', 'Evde film'],
  ),
  (
    'Bir tartışmadan sonra sana en çok ne iyi gelir?',
    ['Sarılmak', 'Biraz yalnız kalmak', 'Hemen konuşmak', 'Bir yürüyüş'],
  ),
];

const _hearts = [
  'Bu hafta seni ne kadar güldürdü?',
  'Yorulduğunda seni ne kadar kolladı?',
  'Bu hafta seni ne kadar dinledi?',
];

/// Today's Merdiven: two rankings of four.
GameSession ladderRound({bool revealed = false, String format = 'rank'}) =>
    GameSession.fromJson({
      'id': 'act-1',
      'game_type_id': 'merdiven',
      'pack_id': 'eglenceli',
      'created_at': '2026-12-08T18:00:00Z',
      'created_by_me': true,
      'items': [
        for (final (i, (prompt, options)) in _ladders.indexed)
          {
            'id': 'it-$i',
            'position': i,
            'format': format,
            'mode': 'match',
            'prompt': _t(prompt),
            if (format == 'rank')
              'options': [
                for (final (j, o) in options.indexed)
                  {'id': 'abcd'[j], 'label': _t(o)},
              ],
            'tone': 'light',
            'my_answered': revealed,
            'partner_answered': revealed,
            'revealed': revealed,
            'my_opened': false,
            'partner_opened': false,
          },
      ],
    });

/// Today's Fark Ettim: three questions about the other, one to five hearts.
GameSession heartsRound({bool revealed = false, String format = 'scale'}) =>
    GameSession.fromJson({
      'id': 'act-1',
      'game_type_id': 'fark_ettim',
      'pack_id': 'takdir_minnet',
      'created_at': '2026-12-08T18:00:00Z',
      'created_by_me': true,
      'items': [
        for (final (i, prompt) in _hearts.indexed)
          {
            'id': 'it-$i',
            'position': i,
            'format': format,
            'mode': 'match',
            'prompt': _t(prompt),
            if (format == 'scale')
              'scale_labels': {
                'kind': 'hearts',
                'min': _t('Biraz'),
                'max': _t('Çok'),
              },
            'tone': 'light',
            'my_answered': revealed,
            'partner_answered': revealed,
            'revealed': revealed,
            'my_opened': false,
            'partner_opened': false,
          },
      ],
    });

/// The two warm-ups as the catalogue names them.
final _catalog = PlayCatalog.fromJson({
  'is_premium': true,
  'free_games_per_day': 2,
  'games': [
    for (final (id, title, size) in [
      ('merdiven', 'Merdiven', 2),
      ('fark_ettim', 'Fark Ettim', 3),
    ])
      {
        'id': id,
        'title': _t(title),
        'subtitle': _t(''),
        'mode': 'match',
        'round_size': size,
        'packs': const <Object?>[],
      },
  ],
});

List<AnswerRecord> _answers(List<(AnswerValue, AnswerValue)> pairs) => [
  for (final (i, (mine, theirs)) in pairs.indexed) ...[
    AnswerRecord(itemId: 'it-$i', userId: TestSessions.me, value: mine),
    AnswerRecord(
      itemId: 'it-$i',
      userId: TestSessions.partnerId,
      value: theirs,
    ),
  ],
];

final _ladderAnswers = _answers([
  (
    const RankAnswer(['b', 'a', 'd', 'c']),
    const RankAnswer(['b', 'd', 'a', 'c']),
  ),
  (
    const RankAnswer(['a', 'c', 'd', 'b']),
    const RankAnswer(['c', 'b', 'd', 'a']),
  ),
]);

final _heartAnswers = _answers([
  (const ScaleAnswer(5), const ScaleAnswer(4)),
  (const ScaleAnswer(3), const ScaleAnswer(5)),
  (const ScaleAnswer(4), const ScaleAnswer(4)),
]);

void main() {
  // Golden pumps turn shadows on; every test turns them back off.
  void t(String name, Future<void> Function(WidgetTester) body) =>
      testWidgets(name, (tester) async {
        try {
          await body(tester);
        } finally {
          debugDisableShadows = true;
        }
      });

  Future<PlayKit> open(
    WidgetTester tester,
    GameSession session, {
    List<AnswerRecord> answers = const [],
    AtchaThemeVariant variant = AtchaThemeVariant.red,
    AtchaDevice device = AtchaDevice.standard,
    double textScale = 1,
  }) async {
    await tester.pumpWidget(const SizedBox());
    final kit = PlayKit(
      play: FakePlayRepository(
        catalog: _catalog,
        sessions: {'act-1': session},
        answers: answers,
      ),
    );
    if (answers.isNotEmpty) {
      // The server names a round by its game (game_types.title).
      kit.discussion.details['act-1'] = roundResultDetail(
        session,
        answers,
        title: _catalog.game(session.gameTypeId)?.title.resolve('tr') ?? '',
      );
    }
    kit.extra = castFaces();
    await pumpPlay(
      tester,
      kit,
      const SessionScreen(activityId: 'act-1'),
      variant: variant,
      device: device,
      textScale: textScale,
      forGolden: true,
    );
    await precacheCastFaces(tester);
    return kit;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  final note = find.byKey(const ValueKey('answer-note-field'));

  AtButton button(WidgetTester tester, String label) =>
      tester.widget<AtButton>(find.widgetWithText(AtButton, label));

  test('the two warm-ups have their own grammar', () {
    expect(RoundLook.of('merdiven').grammar, RoundGrammar.ladder);
    expect(RoundLook.of('fark_ettim').grammar, RoundGrammar.hearts);
    expect(RoundLook.of('who_more').grammar, RoundGrammar.whoMore);
  });

  group('Merdiven', () {
    t('taps climb from the top; a full ladder is the answer', (tester) async {
      final kit = await open(tester, ladderRound());
      Future<void> tap(String label) async {
        await tester.tap(find.text(label));
        await settle(tester);
      }

      expect(find.text('SENİN MERDİVENİN'), findsOneWidget);
      expect(
        find.text('İlk dokunduğun en üst basamağa yerleşir'),
        findsOneWidget,
      );
      expect(button(tester, 'Devam').onPressed, isNull);
      expect(find.text('Önceki'), findsNothing, reason: 'nowhere back to');
      expect(find.text('Atla'), findsOneWidget);
      expect(note, findsNothing, reason: 'the ladder speaks first');

      await tap('Deniz kenarı');
      expect(find.bySemanticsLabel('1. basamak: Deniz kenarı'), findsOneWidget);
      expect(
        find.text('Sıradaki seçimin bir alt basamağa yerleşir'),
        findsOneWidget,
      );
      await tap('Uzun bir kahvaltı');
      await tap('Evde film');
      expect(button(tester, 'Devam').onPressed, isNull, reason: 'one to go');
      await tap('Eşe dosta uğramak');
      expect(
        find.text('1/2'),
        findsOneWidget,
        reason: 'a ladder never moves on alone',
      );
      expect(find.text('Bir basamağa dokunursan aşağı iner'), findsOneWidget);
      expect(button(tester, 'Devam').onPressed, isNotNull);
      expect(note, findsOneWidget, reason: 'a whole ladder takes a note');

      // A tap on a rung brings its option down and the ones under it step
      // up: no answer until it is back.
      await tester.tap(find.bySemanticsLabel('2. basamak: Uzun bir kahvaltı'));
      await settle(tester);
      expect(button(tester, 'Devam').onPressed, isNull);
      expect(find.bySemanticsLabel('2. basamak: Evde film'), findsOneWidget);
      await tap('Uzun bir kahvaltı');
      expect(
        find.bySemanticsLabel('4. basamak: Uzun bir kahvaltı'),
        findsOneWidget,
      );

      await tap('Devam');
      expect(find.text('2/2'), findsOneWidget);
      for (final o in [
        'Sarılmak',
        'Bir yürüyüş',
        'Hemen konuşmak',
        'Biraz yalnız kalmak',
      ]) {
        await tap(o);
      }
      await tap('Gönder');
      final sent = [
        for (final (rpc, params) in kit.server.calls)
          if (rpc == submitAnswerRpc) params['p_value'],
      ];
      expect(sent, [
        {
          'rank': ['b', 'd', 'c', 'a'],
        },
        {
          'rank': ['a', 'd', 'c', 'b'],
        },
      ]);
      expect(tester.takeException(), isNull);
    });

    t('a long press drags an option onto a rung', (tester) async {
      await open(tester, ladderRound());
      await tester.tap(find.text('Deniz kenarı'));
      await settle(tester);
      final from = tester.getCenter(find.text('Evde film'));
      final to = tester.getCenter(
        find.bySemanticsLabel('1. basamak: Deniz kenarı'),
      );
      final drag = await tester.startGesture(from);
      await tester.pump(const Duration(milliseconds: 400));
      await drag.moveTo(to);
      await tester.pump();
      await drag.up();
      await settle(tester);
      expect(find.bySemanticsLabel('1. basamak: Evde film'), findsOneWidget);
      expect(find.bySemanticsLabel('2. basamak: Deniz kenarı'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    t('a written card from before still opens on paper', (tester) async {
      await open(tester, ladderRound(format: 'text'));
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    t('the result: two ladders and where you met', (tester) async {
      await open(tester, ladderRound(revealed: true), answers: _ladderAnswers);
      await settle(tester);
      expect(find.text('İki sıralama yan yana'), findsOneWidget);
      expect(find.byKey(const ValueKey('ladder-line-it-0')), findsOneWidget);
      // They met on the first and the last rung: the line says both.
      expect(find.text('İlk ve son basamakta anlaştınız'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('ladder-line-it-1')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.text('“Eşe dosta uğramak” ikinizde de aynı basamakta'),
        findsNothing,
      );
      expect(
        find.text('“Bir yürüyüş” ikinizde de aynı basamakta'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Fark Ettim', () {
    test('the name becomes the question\'s subject', () {
      expect(
        withSubject('Hilal', 'Bu hafta seni ne kadar dinledi?'),
        'Hilal bu hafta seni ne kadar dinledi?',
      );
      expect(
        withSubject('Selman', '<i>İyi</i> bir gününde seni ne kadar şaşırttı?'),
        'Selman <i>iyi</i> bir gününde seni ne kadar şaşırttı?',
      );
      expect(
        withSubject('Hilal', 'Hilal seni güldürdü mü?'),
        'Hilal seni güldürdü mü?',
      );
      expect(withSubject('', 'Seni dinledi mi?'), 'Seni dinledi mi?');
    });

    t('hearts for the other, their face on the question', (tester) async {
      final kit = await open(tester, heartsRound());
      // Their name is the question's subject, under their face.
      expect(
        find.textContaining(
          'Hilal bu hafta seni ne kadar güldürdü?',
          findRichText: true,
        ),
        findsOneWidget,
      );
      expect(find.text('Kalplere dokun'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('heart-4')));
      await settle(tester);
      expect(find.text('2/3'), findsOneWidget, reason: 'hearts are quick');
      await tester.tap(find.byKey(const ValueKey('heart-5')));
      await settle(tester);
      await tester.tap(find.byKey(const ValueKey('heart-3')));
      await tester.pump();
      await tester.tap(find.text('Gönder'));
      await settle(tester);
      expect(
        [
          for (final (rpc, params) in kit.server.calls)
            if (rpc == submitAnswerRpc) params['p_value'],
        ],
        [
          {'scale': 4},
          {'scale': 5},
          {'scale': 3},
        ],
      );
    });

    t('a written card from before still opens on paper', (tester) async {
      await open(tester, heartsRound(format: 'text'));
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    t('the result: who gave whom how many hearts', (tester) async {
      await open(tester, heartsRound(revealed: true), answers: _heartAnswers);
      await settle(tester);
      expect(find.text('Birbirinize kalp verdiniz'), findsOneWidget);
      // Short rows, who gave whom, you first; the number only in the
      // hearts (and for screen readers).
      expect(find.text('Sen Hilal’e'), findsWidgets);
      expect(find.text('Hilal sana'), findsWidgets);
      expect(
        tester.getTopLeft(find.text('Sen Hilal’e').first).dy,
        lessThan(tester.getTopLeft(find.text('Hilal sana').first).dy),
      );
      expect(find.text('Hilal sana 4 kalp verdi'), findsNothing);
      Finder said(String label) => find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == label,
      );
      expect(said('Hilal sana 4 kalp verdi'), findsWidgets);
      expect(said("Sen Hilal'e 5 kalp verdin"), findsOneWidget);
      expect(find.text('İkiniz de dolu dolu kalp verdiniz'), findsWidgets);
      // Hearts apart: the line names the distance, never who gave more.
      expect(find.text('Kalpleriniz arasında biraz mesafe var'), findsWidgets);
      expect(find.textContaining('cömert'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('goldens', () {
    Future<void> golden(String name, AtchaDevice device) => expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${name}_${device.name}.png'),
    );

    for (final device in [AtchaDevice.standard, AtchaDevice.small]) {
      for (final (theme, variant) in [
        ('red', AtchaThemeVariant.red),
        ('sun', AtchaThemeVariant.yellow),
      ]) {
        t('ladder $theme ${device.name}', (tester) async {
          await open(tester, ladderRound(), variant: variant, device: device);
          await tester.tap(find.text('Deniz kenarı'));
          await settle(tester);
          await tester.tap(find.text('Uzun bir kahvaltı'));
          await settle(tester);
          await settleImages(tester, finishArtFade: true);
          await golden('warmup_ladder_$theme', device);
        });

        t('ladder result $theme ${device.name}', (tester) async {
          await open(
            tester,
            ladderRound(revealed: true),
            answers: _ladderAnswers,
            variant: variant,
            device: device,
          );
          await settle(tester);
          await settleImages(tester, finishArtFade: true);
          await golden('warmup_ladder_result_$theme', device);
        });

        t('hearts $theme ${device.name}', (tester) async {
          await open(tester, heartsRound(), variant: variant, device: device);
          // The last card waits for "Gönder": its hearts stay on screen.
          await tester.tap(find.text('Atla'));
          await settle(tester);
          await tester.tap(find.text('Atla'));
          await settle(tester);
          await tester.tap(find.byKey(const ValueKey('heart-4')));
          await settle(tester);
          await settleImages(tester, finishArtFade: true);
          await golden('warmup_hearts_$theme', device);
        });

        t('hearts result $theme ${device.name}', (tester) async {
          await open(
            tester,
            heartsRound(revealed: true),
            answers: _heartAnswers,
            variant: variant,
            device: device,
          );
          await settle(tester);
          await settleImages(tester, finishArtFade: true);
          await golden('warmup_hearts_result_$theme', device);
        });
      }
    }

    t('ladder, large text on a small phone', (tester) async {
      await open(
        tester,
        ladderRound(),
        device: AtchaDevice.small,
        textScale: 2,
      );
      await tester.tap(find.text('Deniz kenarı'));
      await settle(tester);
      expect(tester.takeException(), isNull);
    });

    t('hearts, large text on a small phone', (tester) async {
      await open(
        tester,
        heartsRound(),
        device: AtchaDevice.small,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
