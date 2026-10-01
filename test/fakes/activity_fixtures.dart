import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/today/domain/today_payload.dart';

import 'fake_session_repository.dart';

/// Canonical Turkish content for Today / answer tests: the same questions
/// and answers in every render, so goldens are comparable across states.
abstract final class Fixtures {
  static const today = '2026-10-01';
  static final DateTime now = DateTime(2026, 10, 1, 9, 30);

  static const textPrompt =
      'Birlikte geçirdiğimiz en sıradan ama en güzel gün hangisiydi?';
  static const myText =
      'Geçen kış elektrikler kesildiğinde mum ışığında makarna yaptığımız '
      'akşam.';
  static const partnerText =
      'Kadıköy’de yağmura yakalanıp bir kitapçıya sığındığımız gün.';
  static const myGuess = 'Sanırım Kadıköy’deki o yağmurlu gün.';
  static const partnerGuess = 'Bisikletle sahile gittiğimiz gün.';

  static Map<String, Object?> status({
    bool my = false,
    bool partner = false,
    bool revealed = false,
    bool myOpened = false,
    bool partnerOpened = false,
  }) => {
    'my_answered': my,
    'partner_answered': partner,
    'revealed': revealed,
    'my_opened': myOpened,
    'partner_opened': partnerOpened,
    'revealed_at': revealed ? '2026-10-01T18:20:00Z' : null,
  };

  static Map<String, Object?> itemJson({
    String id = 'item-1',
    String format = 'text',
    String mode = 'match',
    String tone = 'deep',
    String prompt = textPrompt,
    bool allowPrediction = true,
    List<Map<String, Object?>>? options,
    Map<String, Object?>? scaleLabels,
    String? day = today,
    Map<String, Object?>? status,
  }) => {
    'id': id,
    'activity_id': 'act-$id',
    'format': format,
    'mode': mode,
    'allow_prediction': allowPrediction,
    'prompt': {'tr': prompt, 'en': prompt},
    'options': options,
    'scale_labels': scaleLabels,
    'tone': tone,
    'pack_id': 'gunluk',
    'day': day,
    ...(status ?? Fixtures.status()),
  };

  static Map<String, Object?> option(String id, String tr) => {
    'id': id,
    'label': {'tr': tr, 'en': tr},
  };

  static ActivityItem text({
    String id = 'item-1',
    Map<String, Object?>? status,
    bool allowPrediction = true,
    String? day = today,
  }) => ActivityItem.fromJson(
    itemJson(
      id: id,
      status: status,
      allowPrediction: allowPrediction,
      day: day,
    ),
  );

  static ActivityItem choice({
    String id = 'item-choice',
    Map<String, Object?>? status,
  }) => ActivityItem.fromJson(
    itemJson(
      id: id,
      format: 'choice',
      tone: 'light',
      prompt: 'Bir pazar sabahı için hangisi?',
      options: [
        option('a', 'Uzun bir kahvaltı'),
        option('b', 'Erken bir yürüyüş'),
        option('c', 'Yataktan hiç çıkmamak'),
      ],
      status: status,
    ),
  );

  static ActivityItem binary({
    String id = 'item-binary',
    Map<String, Object?>? status,
  }) => ActivityItem.fromJson(
    itemJson(
      id: id,
      format: 'binary',
      tone: 'light',
      prompt: 'Tatilde deniz mi, dağ mı?',
      options: [option('sea', 'Deniz'), option('mountain', 'Dağ')],
      status: status,
    ),
  );

  static ActivityItem scale({
    String id = 'item-scale',
    Map<String, Object?>? status,
  }) => ActivityItem.fromJson(
    itemJson(
      id: id,
      format: 'scale',
      tone: 'light',
      prompt: 'Bu hafta kendini ne kadar dinlenmiş hissediyorsun?',
      scaleLabels: {
        'min': {'tr': 'Hiç', 'en': 'Not at all'},
        'max': {'tr': 'Çok', 'en': 'Very'},
      },
      status: status,
    ),
  );

  static ActivityItem who({
    String id = 'item-who',
    Map<String, Object?>? status,
  }) => ActivityItem.fromJson(
    itemJson(
      id: id,
      format: 'who',
      mode: 'who',
      tone: 'light',
      prompt: 'Bir tartışmadan sonra ilk adımı genelde kim atar?',
      allowPrediction: false,
      status: status,
    ),
  );

  static Map<String, Object?> answerJson({
    required String itemId,
    required String userId,
    required Map<String, Object?> value,
    Map<String, Object?>? prediction,
  }) => {
    'item_id': itemId,
    'user_id': userId,
    'value': value,
    'prediction': prediction,
    'updated_at': '2026-10-01T08:00:00Z',
  };

  static AnswerRecord answer(
    String itemId,
    String userId,
    AnswerValue value, {
    AnswerValue? prediction,
  }) => AnswerRecord(
    itemId: itemId,
    userId: userId,
    value: value,
    prediction: prediction,
  );

  static AnswerRecord myText1({String itemId = 'item-1', bool guess = false}) =>
      answer(
        itemId,
        TestSessions.me,
        const TextAnswer(myText),
        prediction: guess ? const TextAnswer(myGuess) : null,
      );

  static AnswerRecord partnerText1({
    String itemId = 'item-1',
    bool guess = false,
  }) => answer(
    itemId,
    TestSessions.partnerId,
    const TextAnswer(partnerText),
    prediction: guess ? const TextAnswer(partnerGuess) : null,
  );

  /// A Today payload as the server + RLS would return it.
  static TodayPayload todayPayload({
    Map<String, Object?>? item,
    bool noItem = false,
    int openCount = 0,
    bool solo = false,
    List<Map<String, Object?>> answers = const [],
    List<Map<String, Object?>> reactions = const [],
  }) => TodayPayload.fromJson(
    TodayPayload.document(
      today: {
        'couple': {
          'id': solo ? 'c-solo' : 'c-1',
          'status': solo ? 'solo' : 'active',
          'timezone': 'Europe/Istanbul',
          'day': today,
        },
        'me': {'id': TestSessions.me, 'display_name': 'Selman'},
        'partner': solo
            ? null
            : {'id': TestSessions.partnerId, 'display_name': 'Hilal'},
        'item': noItem ? null : (item ?? itemJson()),
        'open_count': openCount,
      },
      answers: answers,
      reactions: reactions,
    ),
  );

  static Map<String, Object?> myTextAnswerJson({bool guess = false}) =>
      answerJson(
        itemId: 'item-1',
        userId: TestSessions.me,
        value: {'text': myText},
        prediction: guess ? {'text': myGuess} : null,
      );

  static Map<String, Object?> partnerTextAnswerJson() => answerJson(
    itemId: 'item-1',
    userId: TestSessions.partnerId,
    value: {'text': partnerText},
  );

  static Map<String, Object?> reactionJson(
    String userId, {
    String? kind,
    String? note,
  }) => {'item_id': 'item-1', 'user_id': userId, 'kind': kind, 'note': note};
}
