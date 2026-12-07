import 'package:flutter/foundation.dart';

import 'review_items.dart';
import 'review_models.dart';
import 'review_serving.dart';

/// Where two hearts stand relative to each other. Neither is good or bad, and
/// nothing is subtracted, averaged or coloured: two or more steps apart is
/// "farklı yerlerde", closer is "yakın". Agreement is not compatibility.
enum Vantage { near, apart }

/// The warm-first order the answers are opened in.
enum RevealGroup {
  /// The two single words.
  word,

  /// What each noticed and never said.
  appreciation,

  /// The best moment.
  moment,

  /// Hearts and choices: two places to stand.
  positions,

  /// What weighed on each outside the relationship.
  stress,

  /// Anything else, in the plan's order.
  other,
}

RevealGroup revealGroupOf(ReviewItem item) {
  switch (blockOf(item.key)) {
    case ReviewBlock.word:
      return RevealGroup.word;
    case ReviewBlock.appreciation:
      return item.isPosition ? RevealGroup.positions : RevealGroup.appreciation;
    case ReviewBlock.moment:
      return RevealGroup.moment;
    case ReviewBlock.stress:
      return item.isPosition ? RevealGroup.positions : RevealGroup.stress;
    case ReviewBlock.anchor:
      return RevealGroup.positions;
    case ReviewBlock.rotating:
      return item.isPosition ? RevealGroup.positions : RevealGroup.other;
  }
}

/// One item both of you answered and shared, side by side.
@immutable
class RevealEntry {
  const RevealEntry({
    required this.item,
    required this.mine,
    required this.theirs,
  });

  final ReviewItem item;
  final ReviewAnswer mine;
  final ReviewAnswer theirs;

  bool get starredByMe => mine.starred;
  bool get starredByThem => theirs.starred;
  bool get starred => starredByMe || starredByThem;

  /// For a heart: how far apart the two stand (in steps); 0 for the rest.
  int get distance => item.isHeart && mine.heart != null && theirs.heart != null
      ? (mine.heart! - theirs.heart!).abs()
      : 0;

  /// For a heart: near or apart. Null for the rest.
  Vantage? get vantage =>
      item.isHeart && mine.heart != null && theirs.heart != null
      ? (distance >= 2 ? Vantage.apart : Vantage.near)
      : null;

  /// Both chose the same option.
  bool get sameChoice =>
      item.isChoice && mine.choice != null && mine.choice == theirs.choice;
}

@immutable
class RevealSection {
  const RevealSection(this.group, this.entries);

  final RevealGroup group;
  final List<RevealEntry> entries;
}

/// The items to open, in order. Only what both answered and both shared
/// appears: a skipped or private item is simply not there, and nothing says
/// which of you left it out.
List<RevealSection> buildReveal(ReviewState state) {
  final theirs = state.theirsByKey;
  final mine = state.mineByKey;
  final entries = <RevealEntry>[];
  for (final key in state.plan) {
    final item = reviewItemOf(key);
    final m = mine[key];
    final t = theirs[key];
    if (item == null || m == null || t == null) continue;
    if (!m.hasValue || !m.shared || !t.hasValue) continue;
    entries.add(RevealEntry(item: item, mine: m, theirs: t));
  }
  return [
    for (final g in RevealGroup.values)
      if (entries.any((e) => revealGroupOf(e.item) == g))
        RevealSection(g, [
          for (final e in entries)
            if (revealGroupOf(e.item) == g) e,
        ]),
  ];
}

/// Why a topic is suggested. Each reason is visible and none is a judgement.
enum TopicReason {
  /// One of you marked it "Bunu konuşmak isterim".
  starred,

  /// You stand in different places.
  apart,

  /// You stand close, and high.
  together,

  /// Simply something from this month.
  month,
}

@immutable
class TopicSuggestion {
  const TopicSuggestion(this.item, this.reason);

  final ReviewItem item;
  final TopicReason reason;

  String get key => item.key;
}

/// Up to three topics to talk about, by a rule the couple can see: what one of
/// you marked, where you stand furthest apart, and something that is going
/// well, one of each in turn, then anything else from the month. The choice
/// is theirs, including choosing none.
List<TopicSuggestion> suggestTopics(ReviewState state, {int max = 3}) {
  final entries = [
    for (final s in buildReveal(state))
      for (final e in s.entries)
        if (e.item.modality != ReviewModality.word) e,
  ];
  final positions = [
    for (final e in entries)
      if (e.item.isPosition) e,
  ];
  final starred = [
    for (final e in positions)
      if (e.starred) e,
  ];
  // The furthest apart first: hearts by distance, a differing choice counts
  // as two steps.
  int reach(RevealEntry e) => e.item.isHeart ? e.distance : 2;
  final apart = [
    for (final e in positions)
      if (e.vantage == Vantage.apart || (e.item.isChoice && !e.sameChoice)) e,
  ]..sort((a, b) => reach(b).compareTo(reach(a)));
  final together = [
    for (final e in positions)
      if (e.item.isHeart &&
          (e.mine.heart ?? 0) >= 4 &&
          (e.theirs.heart ?? 0) >= 4)
        e,
  ];

  final out = <TopicSuggestion>[];
  void add(RevealEntry e, TopicReason r) {
    if (out.length >= max || out.any((s) => s.key == e.item.key)) return;
    out.add(TopicSuggestion(e.item, r));
  }

  final lanes = [
    (TopicReason.starred, starred),
    (TopicReason.apart, apart),
    (TopicReason.together, together),
  ];
  for (var round = 0; round < max; round++) {
    for (final (reason, list) in lanes) {
      if (round < list.length) add(list[round], reason);
    }
  }
  for (final e in entries) {
    add(e, TopicReason.month);
  }
  return out;
}

/// A month in a few descriptive lines. No score, no verdict. (The words and
/// the best moment are among the questions and answers, shown on their own.)
@immutable
class ReviewSummary {
  const ReviewSummary({
    this.apart = const [],
    this.promises = const [],
    this.topic,
  });

  /// The hearts where you stood in different places (items only).
  final List<ReviewItem> apart;
  final List<CardPromise> promises;

  /// The topic you chose, if you did.
  final ReviewItem? topic;

  static ReviewSummary of(ReviewState state, [MonthlyCard? card]) {
    final apart = [
      for (final s in buildReveal(state))
        for (final e in s.entries)
          if (e.vantage == Vantage.apart) e.item,
    ];
    final topicKey = state.topic;
    return ReviewSummary(
      apart: apart,
      promises: card?.promises ?? const [],
      topic: topicKey == null || topicKey == 'none'
          ? null
          : reviewItemOf(topicKey),
    );
  }
}

/// Every question both of you answered and shared, side by side, in the
/// reveal's warm-first order (the small promises have their own place).
List<RevealEntry> answeredTogether(List<RevealSection> sections) => [
  for (final s in sections)
    for (final e in s.entries)
      if (e.item.modality != ReviewModality.request) e,
];

/// A postcard's questions and both answers, as the Biz list carries them.
List<RevealEntry> cardEntries(MonthlyCard card) {
  final mine = {for (final a in card.myAnswers) a.key: a};
  final theirs = {for (final a in card.theirAnswers) a.key: a};
  final keys = [
    ...card.plan,
    for (final k in mine.keys)
      if (!card.plan.contains(k)) k,
  ];
  return answeredTogether(
    buildReveal(
      ReviewState(
        month: card.month,
        plan: keys,
        mine: [for (final k in keys) ?mine[k]],
        theirs: [for (final k in keys) ?theirs[k]],
      ),
    ),
  );
}

/// The one question a keepsake shows: the topic you chose to talk about,
/// else the month's word, else the best moment, else the first one.
RevealEntry? featuredEntry(MonthlyCard card) {
  final entries = cardEntries(card);
  if (entries.isEmpty) return null;
  for (final key in [card.topic, 'opn_01', 'opn_02']) {
    for (final e in entries) {
      if (e.item.key == key) return e;
    }
  }
  return entries.first;
}

/// What one answer says, as words: a heart's word, the chosen option, or
/// what was written.
String answerText(ReviewItem item, ReviewAnswer a) {
  if (item.isHeart) return heartWords[((a.heart ?? 1) - 1).clamp(0, 4)];
  if (item.isChoice) {
    final i = a.choice ?? -1;
    return i >= 0 && i < item.options.length ? item.options[i] : '';
  }
  return a.body ?? '';
}

/// The postcard for a review, built from what you can see of it: the words
/// both of you shared, the promises you wrote (and your partner's once the
/// card is sealed), the topic and the seal. Null while the answers are
/// sealed in their envelopes.
MonthlyCard? cardOf(ReviewState state) {
  final ref = state.card;
  if (ref == null) return null;
  final words = <CardWord>[];
  for (final s in buildReveal(state)) {
    if (s.group != RevealGroup.word) continue;
    for (final e in s.entries) {
      if (e.mine.body != null) {
        words.add(CardWord(mine: true, text: e.mine.body!));
      }
      if (e.theirs.body != null) {
        words.add(CardWord(mine: false, text: e.theirs.body!));
      }
    }
  }
  final promises = <CardPromise>[];
  for (final key in afterItemKeys) {
    final mine = state.mineByKey[key];
    if (mine != null && mine.hasValue && mine.shared) {
      promises.add(CardPromise(mine: true, key: key, text: mine.body!));
    }
  }
  for (final key in afterItemKeys) {
    final theirs = state.theirsByKey[key];
    if (theirs != null && theirs.hasValue) {
      promises.add(CardPromise(mine: false, key: key, text: theirs.body!));
    }
  }
  return MonthlyCard(
    id: ref.id,
    month: state.month,
    scene: ref.scene,
    seal: ref.seal,
    sealedAt: ref.sealedAt,
    topic: state.topic,
    plan: state.plan,
    words: words,
    promises: promises,
  );
}
