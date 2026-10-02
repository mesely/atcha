import 'package:atcha/features/custom_question/domain/custom_question.dart';

import '../test/fakes/daily_faces_fixtures.dart';
import 'support/screens.dart';

/// A question one of you asked, in the shape `list_custom_questions` returns.
AskedQuestion asked(
  String id,
  String prompt, {
  required bool byMe,
  bool my = false,
  bool partner = false,
  bool revealed = false,
}) => AskedQuestion.fromJson({
  'id': 'act-$id',
  'kind': 'custom',
  'created_by_me': byMe,
  'created_at': '2026-10-20T19:00:00Z',
  'completed_at': revealed ? '2026-10-21T21:00:00Z' : null,
  'item': {
    'id': 'ask-$id',
    'prompt': {'tr': prompt, 'en': prompt},
    'format': 'text',
    'my_answered': my || revealed,
    'partner_answered': partner || revealed,
    'revealed': revealed,
  },
});

final askHistory = [
  asked(
    '3',
    'Bu kış birlikte öğrenmek istediğin bir şey var mı?',
    byMe: false,
    partner: true,
  ),
  asked('2', 'Seni en son ne zaman çok güldürdüm?', byMe: true, my: true),
  asked(
    '1',
    'Hayalindeki pazar sabahı nasıl başlıyor?',
    byMe: true,
    revealed: true,
  ),
];

/// Bugün: the daily question in every state of the card, plus the earlier
/// questions list and the loading / error / offline / empty frames.
void main() {
  const id = Showcase.dailyItemId;

  ScreenWorld today({
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
    List<Map<String, Object?>> answers = const [],
    List<Map<String, Object?>> reactions = const [],
    int openCount = 2,
  }) {
    final world = ScreenWorld.couple();
    final item = Showcase.dailyItemJson(
      my: my,
      partner: partner,
      revealed: revealed,
      myOpened: myOpened,
      partnerOpened: partnerOpened,
    );
    world.today.payload = Showcase.todayPayload(
      item: item,
      openCount: openCount,
      answers: answers,
      reactions: reactions,
    );
    world.answers.put(ActivityItem.fromJson(item));
    return world;
  }

  final both = [
    Showcase.myDailyAnswerJson(),
    Showcase.partnerDailyAnswerJson(),
  ];

  /// Today with the [face] daily item in the given state.
  ScreenWorld faceWorld(
    String face, {
    bool my = false,
    bool partner = false,
    bool opened = false,
    bool reacted = false,
  }) {
    final world = ScreenWorld.couple();
    final both = my && partner;
    final item = DailyFaces.itemJson(
      face,
      my: my,
      partner: partner,
      revealed: both,
      myOpened: opened,
      partnerOpened: opened,
    );
    final itemId = DailyFaces.itemId(face);
    world.today.payload = Showcase.todayPayload(
      item: item,
      answers: [
        if (my) DailyFaces.myAnswerJson(face),
        if (both) DailyFaces.partnerAnswerJson(face),
      ],
      reactions: [
        if (reacted) ...[
          {'item_id': itemId, 'user_id': Showcase.me, 'kind': 'heart'},
          {
            'item_id': itemId,
            'user_id': Showcase.partnerId,
            'kind': 'me_too',
          },
        ],
      ],
    );
    world.answers.put(ActivityItem.fromJson(item));
    world.saved.savable.add(itemId);
    return world;
  }

  surface('today', () {
    for (final face in DailyFaces.all) {
      shot(
        'face_${face}_invite',
        note: 'Format hero ($face): neither of you answered yet.',
        world: () => faceWorld(face),
        at: Routes.today,
      );
      shot(
        'face_${face}_revealed',
        note: 'Format hero ($face): both answers opened.',
        world: () => faceWorld(face, my: true, partner: true, opened: true),
        at: Routes.today,
        fullPage: true,
      );
    }

    shot(
      'supporting_modules',
      note: 'Under the hero, "Biraz daha biz": your turn in a game, a date, '
          'a guide, asking your own question, saved answers.',
      world: today,
      at: Routes.today,
      act: (s) => s.scrollTo(find.text(s.t.todayTogetherTitle)),
    );

    shot(
      'supporting_modules_premium',
      note: 'Premium couple: asking is open (no crown).',
      world: () => today()..premium(),
      at: Routes.today,
      act: (s) async {
        await s.scrollTo(find.text(s.t.todayTogetherTitle));
        await s.tester.ensureVisible(find.text(s.t.askTitle));
        await s.settle();
      },
      devices: {'iphone15'},
    );

    shot(
      'supporting_modules_partner_asked',
      note: 'Emre asked you his own question: it waits in "Biraz daha biz" '
          'with his circle, above the countdown and the guide.',
      world: () => today()
        ..premium()
        ..asks.asked = [askHistory.first],
      at: Routes.today,
      act: (s) => s.scrollTo(find.text(s.t.todayTogetherTitle)),
    );

    shot(
      'ask_premium',
      note: 'Kendi sorunu sor, premium: the question as a sheet passed to '
          'Emre, three ways to answer, the questions between you.',
      world: () => today()
        ..premium()
        ..asks.asked = askHistory,
      at: Routes.ask,
    );

    shot(
      'ask_premium_choice',
      note: 'Writing a choice question: typed, three options.',
      world: () => today()..premium(),
      at: Routes.ask,
      act: (s) async {
        await s.type(
          'Bir hafta sonu kaçsak nereye gideriz?',
          field: find.byType(EditableText).first,
        );
        await s.tapText(s.t.askChoice);
        await s.tapText(s.t.askAddOption);
        final fields = find.byType(EditableText);
        await s.type('Kaş', field: fields.at(1));
        await s.type('Kapadokya', field: fields.at(2));
        await s.type('Ayvalık', field: fields.at(3));
        await s.unfocus();
        expect(find.text('Ayvalık'), findsOneWidget);
      },
      fullPage: true,
    );

    shot(
      'ask_locked_free',
      note: 'Not premium: a sample question on the sheet, why, and the way '
          'to Premium.',
      world: today,
      at: Routes.ask,
    );

    shot(
      'ask_partner_required',
      note: 'No partner yet: their place on the sheet is a waiting ring.',
      world: ScreenWorld.solo,
      at: Routes.ask,
    );

    shot(
      'ask_from_today',
      note: 'Tapping "Kendi sorunu sor" on Today opens the ask page.',
      world: () => today()..premium(),
      at: Routes.today,
      act: (s) async {
        await s.scrollTo(find.text(s.t.askTitle));
        await s.tapText(s.t.askTitle);
        expect(find.text(s.t.askFormatLabel), findsOneWidget);
      },
    );

    shot(
      'saved_from_today',
      note: 'Tapping "Kaydedilenler" on Today opens the saved answers.',
      world: today,
      at: Routes.today,
      act: (s) async {
        await s.scrollTo(find.text(s.t.savedTitle));
        await s.tapText(s.t.savedTitle);
        expect(find.text(s.t.todayTogetherTitle), findsNothing);
      },
    );

    shot(
      'neither_answered',
      note: 'Neither of you answered yet; two earlier questions are open.',
      world: today,
      at: Routes.today,
    );

    shot(
      'you_answered_sealed',
      note: 'You answered; your answer is sealed until Emre answers.',
      world: () => today(my: true, answers: [Showcase.myDailyAnswerJson()]),
      at: Routes.today,
    );

    shot(
      'you_answered_sending',
      note: 'Your answer is on its way (outbox).',
      world: () =>
          today()..queueAnswer(id, {'text': Showcase.myAnswer}, hold: true),
      at: Routes.today,
    );

    shot(
      'you_answered_failed',
      note: 'The server refused the queued answer.',
      world: () => today()
        ..queueAnswer(id, {
          'text': Showcase.myAnswer,
        }, failure: 'invalid_answer'),
      at: Routes.today,
    );

    shot(
      'partner_answered',
      note: 'Emre answered; your turn.',
      world: () => today(partner: true),
      at: Routes.today,
    );

    shot(
      'reveal_ready',
      note: 'Both answered: the reveal is ready.',
      world: () =>
          today(my: true, partner: true, revealed: true, answers: both),
      at: Routes.today,
    );

    shot(
      'revealed',
      note: 'Opened: both answers side by side.',
      world: () => today(
        my: true,
        partner: true,
        revealed: true,
        myOpened: true,
        answers: both,
      ),
      at: Routes.today,
    );

    shot(
      'reacted_with_note',
      note: 'Both reacted; Emre left a note.',
      world: () => today(
        my: true,
        partner: true,
        revealed: true,
        myOpened: true,
        partnerOpened: true,
        answers: both,
        reactions: [
          {'item_id': id, 'user_id': Showcase.me, 'kind': 'heart'},
          {
            'item_id': id,
            'user_id': Showcase.partnerId,
            'kind': 'me_too',
            'note': Showcase.partnerNote,
          },
        ],
      ),
      at: Routes.today,
    );

    shot(
      'push_prompt_first_reveal',
      note: 'The one-time notification ask after the first reveal.',
      world: () => today(
        my: true,
        partner: true,
        revealed: true,
        myOpened: true,
        answers: both,
      )..prefs.remove(pushPromptShownKey),
      at: Routes.today,
    );

    shot(
      'solo',
      note: 'No partner yet: answer now, open together later.',
      world: ScreenWorld.solo,
      at: Routes.today,
    );

    shot(
      'solo_answered',
      note: 'Solo, answered; waiting for a partner to join.',
      world: () {
        final world = ScreenWorld.solo();
        final item = Showcase.dailyItemJson(my: true);
        world.today.payload = Showcase.todayPayload(
          solo: true,
          item: item,
          answers: [Showcase.myDailyAnswerJson(guess: false)],
        );
        return world;
      },
      at: Routes.today,
    );

    shot(
      'open_questions',
      note: 'Earlier questions still open (Açık sorular).',
      world: ScreenWorld.couple,
      at: Routes.open,
    );

    shot(
      'open_questions_empty',
      note: 'No open questions.',
      world: () => ScreenWorld.couple()..answers.open = [],
      at: Routes.open,
    );

    shot(
      'offline_cached',
      note: 'Offline: the last copy, with a queued answer.',
      world: () {
        final world = ScreenWorld.couple()..online = false;
        world.today
          ..cache = Showcase.todayPayload(openCount: 2)
          ..error = const OfflineFailure();
        return world..queueAnswer(id, {'text': Showcase.myAnswer});
      },
      at: Routes.today,
    );

    shot(
      'loading',
      note: 'First load, nothing cached.',
      world: () => ScreenWorld.couple()..today.gate = Completer<void>(),
      at: Routes.today,
    );

    shot(
      'error',
      note: 'The load failed and nothing is cached.',
      world: () => ScreenWorld.couple()..today.error = const UnknownFailure(),
      at: Routes.today,
    );

    shot(
      'empty',
      note: 'No question could be picked today.',
      world: () =>
          ScreenWorld.couple()
            ..today.payload = Showcase.todayPayload(noItem: true),
      at: Routes.today,
    );
  });
}
