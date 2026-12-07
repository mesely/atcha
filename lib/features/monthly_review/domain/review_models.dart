import 'package:flutter/foundation.dart';

import 'review_items.dart';
import 'review_window.dart';

/// One answer (or one skipped step) to an item of the review.
@immutable
class ReviewAnswer {
  const ReviewAnswer({
    required this.key,
    this.heart,
    this.body,
    this.choice,
    this.skipped = false,
    this.shared = true,
    this.starred = false,
  });

  /// A step passed without an answer.
  const ReviewAnswer.skip(this.key)
    : heart = null,
      body = null,
      choice = null,
      skipped = true,
      shared = true,
      starred = false;

  factory ReviewAnswer.fromJson(Map<String, Object?> json) => ReviewAnswer(
    key: json['key']! as String,
    heart: (json['heart'] as num?)?.toInt(),
    body: json['body'] as String?,
    choice: (json['choice'] as num?)?.toInt(),
    skipped: json['skipped'] == true,
    // A partner's rows carry no flag: only shared ones are returned.
    shared: json['shared'] != false,
    starred: json['starred'] == true,
  );

  final String key;

  /// 1 (Hiç) … 5 (Hemen hep) for a heart.
  final int? heart;
  final String? body;

  /// The index of the chosen option.
  final int? choice;
  final bool skipped;

  /// False: answered but kept to yourself (never opened for the partner).
  final bool shared;

  /// "Bunu konuşmak isterim".
  final bool starred;

  ReviewItem? get item => reviewItemOf(key);

  bool get hasValue =>
      !skipped && (heart != null || choice != null || body != null);

  Map<String, Object?> toJson() => {
    'key': key,
    if (!skipped && heart != null) 'heart': heart,
    if (!skipped && body != null) 'body': body,
    if (!skipped && choice != null) 'choice': choice,
    'skipped': skipped,
    'shared': shared,
    'starred': starred,
  };

  ReviewAnswer copyWith({bool? shared, bool? starred}) => ReviewAnswer(
    key: key,
    heart: heart,
    body: body,
    choice: choice,
    skipped: skipped,
    shared: shared ?? this.shared,
    starred: starred ?? this.starred,
  );

  @override
  bool operator ==(Object other) =>
      other is ReviewAnswer &&
      other.key == key &&
      other.heart == heart &&
      other.body == body &&
      other.choice == choice &&
      other.skipped == skipped &&
      other.shared == shared &&
      other.starred == starred;

  @override
  int get hashCode =>
      Object.hash(key, heart, body, choice, skipped, shared, starred);
}

/// How full the seal on a card is, from the viewer's side. The partner's tap
/// is never visible before your own: [none] until you tapped "Konuştuk",
/// [half] once you did, [full] when both did.
enum SealLevel {
  none,
  half,
  full;

  static SealLevel fromWire(Object? v) => switch (v) {
    2 => full,
    1 => half,
    _ => none,
  };
}

/// The card as the review state carries it (before it is a collection item).
@immutable
class ReviewCardRef {
  const ReviewCardRef({
    required this.id,
    required this.scene,
    required this.seal,
    this.sealedAt,
  });

  factory ReviewCardRef.fromJson(Map<String, Object?> json) => ReviewCardRef(
    id: json['id']! as String,
    scene: (json['scene'] as String?) ?? '',
    seal: SealLevel.fromWire(json['seal']),
    sealedAt: DateTime.tryParse('${json['sealed_at']}'),
  );

  final String id;
  final String scene;
  final SealLevel seal;
  final DateTime? sealedAt;
}

/// The review of one month as one person sees it (`monthly_review_state`).
@immutable
class ReviewState {
  const ReviewState({
    required this.month,
    this.exists = false,
    this.id,
    this.plan = const [],
    this.started = false,
    this.submitted = false,
    this.done = false,
    this.revealed = false,
    this.partnerProgress,
    this.mine = const [],
    this.theirs,
    this.topic,
    this.topicIsMine = false,
    this.card,
  });

  factory ReviewState.fromJson(Map<String, Object?> json) {
    Map<String, Object?>? obj(Object? v) =>
        v is Map ? v.cast<String, Object?>() : null;
    List<ReviewAnswer> answers(Object? v) => [
      for (final a in (v as List?) ?? const [])
        if (a is Map) ReviewAnswer.fromJson(a.cast<String, Object?>()),
    ];
    final month = DateTime.parse(json['month']! as String);
    final me = obj(json['me']);
    final partner = obj(json['partner']);
    final topic = obj(json['topic']);
    final card = obj(json['card']);
    return ReviewState(
      month: DateTime.utc(month.year, month.month),
      exists: json['exists'] == true,
      id: json['id'] as String?,
      plan: [
        for (final k in (json['plan'] as List?) ?? const [])
          if (k is String) k,
      ],
      started: me?['started'] == true,
      submitted: me?['submitted'] == true,
      done: me?['done'] == true,
      revealed: json['revealed_at'] != null,
      partnerProgress: (partner?['progress'] as num?)?.toInt(),
      mine: answers(json['mine']),
      theirs: json['theirs'] == null ? null : answers(json['theirs']),
      topic: topic?['key'] as String?,
      topicIsMine: topic?['mine'] == true,
      card: card == null ? null : ReviewCardRef.fromJson(card),
    );
  }

  /// The first day of the month under review (UTC).
  final DateTime month;
  final bool exists;
  final String? id;

  /// The ordered keys both of you answer. Fixed by whoever started first.
  final List<String> plan;
  final bool started;
  final bool submitted;

  /// You tapped "Konuştuk". Never the partner's.
  final bool done;

  /// The answers are open (both submitted).
  final bool revealed;

  /// How many steps the partner has passed, only while you wait.
  final int? partnerProgress;
  final List<ReviewAnswer> mine;

  /// The partner's shared answers for items you shared too; null until open.
  final List<ReviewAnswer>? theirs;

  /// The chosen topic (an item key or `none`), if any.
  final String? topic;
  final bool topicIsMine;
  final ReviewCardRef? card;

  String get monthKey => ReviewWindow.monthKeyOf(month);

  /// Your answers by item key.
  Map<String, ReviewAnswer> get mineByKey => {for (final a in mine) a.key: a};

  /// The partner's answers by item key.
  Map<String, ReviewAnswer> get theirsByKey => {
    for (final a in theirs ?? const <ReviewAnswer>[]) a.key: a,
  };

  /// The steps with a saved row (answered or skipped).
  int get stepsPassed => [
    for (final k in plan)
      if (mineByKey.containsKey(k)) k,
  ].length;

  /// The first step without a saved row; [plan] length when all are passed.
  int get resumeIndex {
    final by = mineByKey;
    for (final (i, k) in plan.indexed) {
      if (!by.containsKey(k)) return i;
    }
    return plan.length;
  }

  SealLevel get seal => card?.seal ?? SealLevel.none;
  bool get sealed => seal == SealLevel.full;

  @override
  bool operator ==(Object other) =>
      other is ReviewState &&
      other.month == month &&
      other.exists == exists &&
      other.id == id &&
      listEquals(other.plan, plan) &&
      other.started == started &&
      other.submitted == submitted &&
      other.done == done &&
      other.revealed == revealed &&
      other.partnerProgress == partnerProgress &&
      listEquals(other.mine, mine) &&
      listEquals(other.theirs, theirs) &&
      other.topic == topic &&
      other.topicIsMine == topicIsMine &&
      other.card?.seal == card?.seal &&
      other.card?.id == card?.id;

  @override
  int get hashCode => Object.hash(
    month,
    exists,
    id,
    Object.hashAll(plan),
    started,
    submitted,
    done,
    revealed,
    partnerProgress,
    Object.hashAll(mine),
    topic,
    card?.seal,
  );
}

/// A word on a card: whose it is and what it says.
@immutable
class CardWord {
  const CardWord({required this.mine, required this.text});

  final bool mine;
  final String text;
}

/// A small promise on a card (a wish or an offer), whose it is.
@immutable
class CardPromise {
  const CardPromise({
    required this.mine,
    required this.key,
    required this.text,
  });

  final bool mine;

  /// `opn_12` (a wish) or `opn_13` (an offer).
  final String key;
  final String text;
}

/// One month's postcard as the Biz collection lists it
/// (`monthly_review_cards`): a scene of the pair, the two words, the topic,
/// the promises once sealed, and the seal.
@immutable
class MonthlyCard {
  const MonthlyCard({
    required this.id,
    required this.month,
    required this.scene,
    required this.seal,
    this.words = const [],
    this.promises = const [],
    this.topic,
    this.plan = const [],
    this.sealedAt,
    this.myAnswers = const [],
    this.theirAnswers = const [],
  });

  factory MonthlyCard.fromJson(Map<String, Object?> json) {
    final month = DateTime.parse(json['month']! as String);
    final answers = [
      for (final a in (json['answers'] as List?) ?? const [])
        if (a is Map) a.cast<String, Object?>(),
    ];
    return MonthlyCard(
      id: json['id']! as String,
      month: DateTime.utc(month.year, month.month),
      scene: (json['scene'] as String?) ?? '',
      seal: SealLevel.fromWire(json['seal']),
      sealedAt: DateTime.tryParse('${json['sealed_at']}'),
      topic: json['topic'] as String?,
      plan: [
        for (final k in (json['plan'] as List?) ?? const [])
          if (k is String) k,
      ],
      words: [
        for (final w in (json['words'] as List?) ?? const [])
          if (w is Map && (w['text'] as String?)?.isNotEmpty == true)
            CardWord(mine: w['mine'] == true, text: w['text']! as String),
      ],
      promises: [
        for (final p in (json['promises'] as List?) ?? const [])
          if (p is Map && (p['text'] as String?)?.isNotEmpty == true)
            CardPromise(
              mine: p['mine'] == true,
              key: (p['key'] as String?) ?? '',
              text: p['text']! as String,
            ),
      ],
      myAnswers: [
        for (final a in answers)
          if (a['mine'] == true) ReviewAnswer.fromJson(a),
      ],
      theirAnswers: [
        for (final a in answers)
          if (a['mine'] != true) ReviewAnswer.fromJson(a),
      ],
    );
  }

  final String id;

  /// The first day of the month (UTC).
  final DateTime month;

  /// An `AtchaLove` scene name, as the server chose it.
  final String scene;
  final SealLevel seal;
  final DateTime? sealedAt;

  /// The topic they chose to talk about (an item key), `none`, or null.
  final String? topic;
  final List<String> plan;
  final List<CardWord> words;
  final List<CardPromise> promises;

  /// The month's questions both of you answered and shared, once the answers
  /// opened: yours and your partner's (the promises are [promises]).
  final List<ReviewAnswer> myAnswers;
  final List<ReviewAnswer> theirAnswers;

  String get monthKey => ReviewWindow.monthKeyOf(month);
  bool get sealed => seal == SealLevel.full;
}
