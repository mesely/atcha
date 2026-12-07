import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/dates/data/date_ideas_repository.dart';
import 'package:atcha/features/dates/domain/date_idea.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/play/data/play_repository.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/play/domain/play_catalog.dart';
import 'package:atcha/features/question/domain/activity_item.dart';

import 'fake_session_repository.dart';

/// In-memory Play backend. [sessions] are keyed by activity id; answers
/// are whatever the test puts in [answers] (RLS is the real gate; the fake
/// only mirrors what the server would return).
class FakePlayRepository implements PlayRepository {
  @override
  Future<void> skipItems(String activityId, List<String> itemIds) async {}
  FakePlayRepository({
    PlayCatalog? catalog,
    List<SessionSummary>? summaries,
    Map<String, GameSession>? sessions,
    List<AnswerRecord>? answers,
  }) : catalog = catalog ?? PlayFixtures.catalog(),
       summaries = summaries ?? [],
       sessions = sessions ?? {},
       answers = answers ?? [];

  PlayCatalog catalog;
  List<SessionSummary> summaries;
  Map<String, GameSession> sessions;
  List<AnswerRecord> answers;

  /// Thrown by the next [startGame].
  AppFailure? startFailure;
  AppFailure? catalogFailure;
  String nextActivityId = 'act-new';
  final started = <({String game, String? pack, String clientId})>[];

  /// When set, reads wait for it (to hold a loading state).
  Completer<void>? gate;

  @override
  Future<PlayCatalog> fetchCatalog() async {
    await gate?.future;
    final f = catalogFailure;
    if (f != null) throw f;
    return catalog;
  }

  @override
  Future<List<SessionSummary>> listSessions({int limit = 20}) async {
    await gate?.future;
    return summaries;
  }

  @override
  Future<String> startGame({
    required String gameTypeId,
    String? packId,
    required String clientId,
  }) async {
    started.add((game: gameTypeId, pack: packId, clientId: clientId));
    final f = startFailure;
    if (f != null) {
      startFailure = null;
      throw f;
    }
    return nextActivityId;
  }

  @override
  Future<GameSession> fetchSession(String activityId) async {
    await gate?.future;
    final s = sessions[activityId];
    if (s == null) throw const BackendFailure(BackendCode.notFound);
    return s;
  }

  @override
  Future<List<AnswerRecord>> fetchAnswers(List<String> itemIds) async => [
    for (final a in answers)
      if (itemIds.contains(a.itemId)) a,
  ];
}

class FakeDateIdeasRepository implements DateIdeasRepository {
  FakeDateIdeasRepository({List<DateIdea>? ideas, Set<String>? saved})
    : ideas = ideas ?? PlayFixtures.ideas(),
      saved = saved ?? {};

  List<DateIdea> ideas;
  Set<String> saved;
  AppFailure? saveFailure;
  final calls = <(String, bool)>[];

  /// When set, [fetch] waits for it (loading state) / throws it (error).
  Completer<void>? gate;
  AppFailure? fetchFailure;

  /// Plans by idea id, as the server keeps them.
  final plans = <String, DatePlan>{};
  final planCalls = <(String, PlanDraft)>[];
  final uploads = <String>[];
  AppFailure? planFailure;

  @override
  Future<DateIdeasData> fetch() async {
    await gate?.future;
    if (fetchFailure case final f?) throw f;
    return DateIdeasData(
      ideas: ideas,
      saved: {...saved, ...plans.keys},
      plans: {
        for (final id in {...saved, ...plans.keys})
          id: plans[id] ?? DatePlan(planId: 'plan_$id', ideaId: id),
      },
    );
  }

  @override
  Future<DatePlan> savePlan(String ideaId, PlanDraft draft) async {
    planCalls.add((ideaId, draft));
    if (planFailure case final f?) throw f;
    saved.add(ideaId);
    final broad = draft.when != null && draft.when!.isBroad;
    final plan = DatePlan(
      planId: 'plan_$ideaId',
      ideaId: ideaId,
      venue: draft.venue?.trim().isEmpty ?? true ? null : draft.venue!.trim(),
      photoPath: draft.photoPath,
      when: draft.when,
      date: draft.when == PlanWhen.date ? draft.date : null,
      windowStart: broad ? DateTime(2026, 10, 10) : null,
      windowEnd: broad ? DateTime(2026, 10, 11) : null,
      remind: draft.remind,
    );
    plans[ideaId] = plan;
    return plan;
  }

  @override
  Future<String> uploadPlanPhoto({
    required String coupleId,
    required String planId,
    required ProcessedPhoto photo,
  }) async {
    final path = '$coupleId/$planId/photo${uploads.length}.jpg';
    uploads.add(path);
    return path;
  }

  @override
  Future<void> setSaved(String ideaId, {required bool saved}) async {
    calls.add((ideaId, saved));
    final f = saveFailure;
    if (f != null) throw f;
    if (saved) {
      this.saved.add(ideaId);
    } else {
      this.saved.remove(ideaId);
      plans.remove(ideaId);
    }
  }
}

/// Realistic Turkish catalog and rounds for widget tests and goldens.
abstract final class PlayFixtures {
  static Map<String, Object?> _t(String tr) => {'tr': tr};

  static Map<String, Object?> _pack(
    String id,
    String title, {
    bool premium = false,
    bool locked = false,
    int count = 8,
    String tone = 'light',
  }) => {
    'id': id,
    'title': _t(title),
    'description': _t('$title soruları'),
    'tone': tone,
    'is_premium': premium,
    'locked': locked,
    'question_count': count,
  };

  static PlayCatalog catalog({bool premium = false}) => PlayCatalog.fromJson({
    'is_premium': premium,
    'free_games_per_day': 2,
    'date_ideas': {'available': 26, 'locked': premium ? 0 : 15},
    'games': [
      {
        'id': 'predict',
        'title': _t('Yan Yana'),
        'subtitle': _t(
          'Beş soru. İkiniz de kendinizi anlatırsınız; farklar en güzel sohbetler.',
        ),
        'mode': 'predict',
        'round_size': 5,
        'packs': [
          _pack('eglenceli', 'Eğlenceli', count: 12),
          _pack('derin', 'Derin', count: 9, tone: 'deep'),
          _pack('para', 'Para', premium: true, locked: !premium, count: 6),
          _pack('aile', 'Aile', premium: true, locked: !premium, count: 7),
        ],
      },
      {
        'id': 'who_more',
        'title': _t('Hangimiz Daha...?'),
        'subtitle': _t('Sen mi, o mu? İkiniz de seçin, sonra karşılaştırın.'),
        'mode': 'who',
        'round_size': 5,
        'packs': [_pack('eglenceli', 'Eğlenceli')],
      },
      {
        'id': 'would_you_rather',
        'title': _t('Hangisini Seçerdin?'),
        'subtitle': _t('İki seçenek, tek tercih.'),
        'mode': 'match',
        'round_size': 5,
        'packs': [_pack('romantik', 'Romantik')],
      },
      {
        'id': 'this_or_that',
        'title': _t('Bu mu, O mu?'),
        'subtitle': _t('Düşünmeden seç: sekiz hızlı soru.'),
        'mode': 'match',
        'round_size': 8,
        'packs': [
          _pack(
            'birlikte_yasam',
            'Birlikte Yaşam',
            premium: true,
            locked: !premium,
          ),
        ],
      },
    ],
  });

  static ActivityItem item(
    String id,
    int position, {
    required String prompt,
    String format = 'choice',
    String mode = 'match',
    List<(String, String)> options = const [
      ('a', 'Uzun bir yürüyüş'),
      ('b', 'Evde film'),
      ('c', 'Arkadaşlarla yemek'),
    ],
    bool myAnswered = false,
    bool partnerAnswered = false,
    bool revealed = false,
  }) => ActivityItem.fromJson({
    'id': id,
    'activity_id': 'act-1',
    'position': position,
    'format': format,
    'mode': mode,
    'prompt': _t(prompt),
    'options': format == 'choice' || format == 'binary'
        ? [
            for (final (oid, label) in options) {'id': oid, 'label': _t(label)},
          ]
        : null,
    'scale_labels': format == 'scale'
        ? {'min': _t('Hiç'), 'max': _t('Çok')}
        : null,
    'tone': 'light',
    'my_answered': myAnswered,
    'partner_answered': partnerAnswered,
    'revealed': revealed,
    'my_opened': false,
    'partner_opened': false,
  });

  static const prompts = [
    'Yorgun bir akşam en çok neye ihtiyaç duyarım?',
    'Bir tatilde ilk gün ne yapmak isterim?',
    'Moralim bozukken bana en çok ne iyi gelir?',
    'Hafta sonu sabahı ilk ne yaparım?',
    'Hangi hediye beni en çok şaşırtır?',
  ];

  /// The questions of a "Hangimiz Daha…?" round: each is answered with one
  /// of the two of you.
  static const whoPrompts = [
    'Hangimiz sabahları daha zor uyanır?',
    'Hangimiz yolu daha sık kaybeder?',
    'Hangimiz bir tartışmadan sonra ilk adımı atar?',
    'Hangimiz hediyeyi son güne bırakır?',
    'Hangimiz bir filmde daha çok ağlar?',
  ];

  /// A five-item round in the given state.
  static GameSession round({
    String id = 'act-1',
    int myAnswered = 0,
    int partnerAnswered = 0,
    bool revealed = false,
    Map<String, Object?>? outcomes,
    String gameTypeId = 'predict',
    String mode = 'match',
  }) => GameSession.fromJson({
    'id': id,
    'game_type_id': gameTypeId,
    'pack_id': 'eglenceli',
    'created_at': '2026-10-01T18:00:00Z',
    'completed_at': revealed ? '2026-10-01T21:00:00Z' : null,
    'created_by_me': true,
    'items': [
      for (var i = 0; i < 5; i++)
        {
          'id': 'it-$i',
          'position': i,
          'format': mode == 'who' ? 'who' : 'choice',
          'mode': mode,
          'prompt': _t(mode == 'who' ? whoPrompts[i] : prompts[i]),
          'options': mode == 'who'
              ? null
              : [
                  {'id': 'a', 'label': _t('Uzun bir yürüyüş')},
                  {'id': 'b', 'label': _t('Evde film')},
                  {'id': 'c', 'label': _t('Arkadaşlarla yemek')},
                ],
          'tone': 'light',
          'my_answered': revealed || i < myAnswered,
          'partner_answered': revealed || i < partnerAnswered,
          'revealed': revealed,
          'my_opened': false,
          'partner_opened': false,
          'outcome': outcomes?['it-$i'],
        },
    ],
  });

  /// The picks of [revealedRound], card by card: the same on the even
  /// cards, apart on the odd ones, and no two cards alike.
  static const _mine = ['a', 'b', 'b', 'a', 'c'];
  static const _theirs = ['a', 'c', 'b', 'b', 'c'];

  /// A revealed round of five choice items: you and your partner agree on
  /// the even ones and part on the odd ones.
  static (GameSession, List<AnswerRecord>) revealedRound() {
    final outcomes = <String, Object?>{
      for (var i = 0; i < 5; i++)
        'it-$i': {'item_id': 'it-$i', 'same': i.isEven},
    };
    final session = round(revealed: true, outcomes: outcomes);
    final answers = <AnswerRecord>[
      for (var i = 0; i < 5; i++) ...[
        AnswerRecord(
          itemId: 'it-$i',
          userId: TestSessions.me,
          value: ChoiceAnswer(_mine[i]),
        ),
        AnswerRecord(
          itemId: 'it-$i',
          userId: TestSessions.partnerId,
          value: ChoiceAnswer(_theirs[i]),
        ),
      ],
    ];
    return (session, answers);
  }

  static List<DateIdea> ideas() => [
    for (final (id, title, body, tags) in const [
      (
        'di_kahvalti',
        'Uzun bir kahvaltı',
        'Telefonları başka odaya bırakın, acele etmeden kahvaltı edin.',
        ['evde', 'dusuk_butce', 'yemek', 'romantik'],
      ),
      (
        'di_gun_batimi',
        'Gün batımı yürüyüşü',
        'Gün batımını en güzel gördüğünüz yere yürüyün.',
        ['disarida', 'ucretsiz', 'romantik', 'kisa'],
      ),
      (
        'di_sinema',
        'Evde sinema gecesi',
        'İkiniz de birer film önerin ve yazı turayla seçin.',
        ['evde', 'ucretsiz', 'eglenceli'],
      ),
      (
        'di_muze',
        'Bir müze ya da sergi',
        'Çıkışta ikiniz de en sevdiğiniz eseri seçip nedenini anlatın.',
        ['disarida', 'ucretsiz', 'kultur'],
      ),
    ])
      DateIdea.fromJson({
        'id': id,
        'title': {'tr': title},
        'body': {'tr': body},
        'tags': tags,
      }),
  ];
}
