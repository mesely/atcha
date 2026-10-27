import 'review_items.dart';

/// What the serving rule needs to know about a couple and a month.
class ReviewContext {
  const ReviewContext({
    this.relationshipMonth,
    this.longDistance = false,
    this.recentPlans = const [],
  });

  /// The reviewed month's place in the relationship, counted from the month
  /// it started (the start month is 1). Null when no start date exists.
  final int? relationshipMonth;
  final bool longDistance;

  /// The plans of earlier reviews, most recent first.
  final List<List<String>> recentPlans;
}

/// The month's place in the relationship: the start month is 1.
int? relationshipMonthOf(DateTime? origin, DateTime month) {
  if (origin == null) return null;
  final n = (month.year - origin.year) * 12 + (month.month - origin.month) + 1;
  return n < 1 ? null : n;
}

/// The constructs the rotating slot cycles through. The anchors already cover
/// understanding, time and support, and the fixed items cover appreciation and
/// reflection, so the rotation spends the month's one free slot on the rest.
const List<ReviewConstruct> _rotationConstructs = [
  ReviewConstruct.load,
  ReviewConstruct.closeness,
  ReviewConstruct.future,
  ReviewConstruct.autonomy,
  ReviewConstruct.play,
  ReviewConstruct.repair,
  ReviewConstruct.outside,
  ReviewConstruct.digital,
];

/// The rotating pool: items that are served without anyone opting in and
/// without a special context.
List<ReviewItem> _rotationPool(ReviewConstruct c) => [
  for (final i in reviewItems.values)
    if (i.construct == c &&
        i.cadence == ReviewCadence.rotation &&
        i.phase == ReviewPhaseOfItem.before &&
        i.key != 'tme_03')
      i,
];

/// The fixed order of a month: three anchors, an appreciation, the best
/// moment, what weighed on you outside, one rotating item, one word.
///
/// The order and the block positions are the same every month and for every
/// couple (a trend on the anchors stays readable); only the alternating and
/// rotating items change. The same inputs always give the same plan; the
/// server keeps whichever plan was fixed first, so both partners always see
/// one list.
List<String> planForMonth(DateTime month, ReviewContext ctx) {
  final ordinal = month.year * 12 + month.month; // stable, ever-increasing
  final even = ordinal.isEven;
  final rotating = _rotating(ordinal, ctx);
  // Mostly words: the outside-stress question is a choice only in a month
  // whose rotating item is itself words, so at least half the steps are
  // written and the hearts stay a few.
  final stress = even || !reviewItems[rotating]!.isText ? 'sup_04' : 'sup_03';
  return [
    'rsp_02',
    'tme_01',
    'sup_01',
    even ? 'apr_03' : 'apr_04',
    'opn_02',
    stress,
    rotating,
    'opn_01',
  ];
}

String _rotating(int ordinal, ReviewContext ctx) {
  final rel = ctx.relationshipMonth;
  // A context variant takes the slot when it applies.
  if (rel != null && rel <= 2) return 'ctx_04';
  if (rel != null && rel >= 3 && rel % 3 == 0) return 'fut_07';
  if (ctx.longDistance && ordinal.isOdd) return 'ctx_01';

  // Constructs used in the rotating slot in the last two months are rested.
  final rested = <ReviewConstruct>{};
  for (final plan in ctx.recentPlans.take(2)) {
    for (final key in plan) {
      final item = reviewItems[key];
      if (item != null && _isRotating(item)) rested.add(item.construct);
    }
  }
  final eligible = [
    for (final c in _rotationConstructs)
      if (!rested.contains(c)) c,
  ];
  final constructs = eligible.isEmpty ? _rotationConstructs : eligible;
  final construct = constructs[ordinal % constructs.length];
  final pool = _rotationPool(construct);
  // An item is not served again within four months of its last time.
  final recentKeys = <String>{
    for (final plan in ctx.recentPlans.take(4)) ...plan,
  };
  final fresh = [
    for (final i in pool)
      if (!recentKeys.contains(i.key)) i,
  ];
  final candidates = fresh.isEmpty ? pool : fresh;
  return candidates[(ordinal ~/ _rotationConstructs.length) % candidates.length]
      .key;
}

bool _isRotating(ReviewItem i) =>
    i.cadence == ReviewCadence.rotation &&
    _rotationConstructs.contains(i.construct);

/// The role of a step within a month, for the eyebrow and the order of the
/// reveal.
enum ReviewBlock { anchor, appreciation, moment, stress, rotating, word }

ReviewBlock blockOf(String key) => switch (key) {
  'rsp_02' || 'tme_01' || 'sup_01' => ReviewBlock.anchor,
  'apr_01' || 'apr_03' || 'apr_04' => ReviewBlock.appreciation,
  'opn_02' => ReviewBlock.moment,
  'sup_03' || 'sup_04' => ReviewBlock.stress,
  'opn_01' => ReviewBlock.word,
  _ => ReviewBlock.rotating,
};
