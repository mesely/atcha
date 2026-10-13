import 'package:flutter/foundation.dart';

import '../../question/domain/activity_item.dart';
import 'date_plan.dart';

export 'date_plan.dart';

/// Facets a date idea can carry (`date_ideas.tags`). Places come first,
/// then cost, then mood. Unknown tags from a newer catalog are ignored.
enum IdeaTag {
  evde,
  disarida,
  ucretsiz,
  dusukButce('dusuk_butce'),
  ortaButce('orta_butce'),
  kisa,
  spontane,
  romantik,
  eglenceli,
  yemek,
  kultur,
  uzakMesafe('uzak_mesafe');

  const IdeaTag([this._wire]);

  final String? _wire;

  String get wire => _wire ?? name;

  static IdeaTag? parse(String v) {
    for (final t in values) {
      if (t.wire == v) return t;
    }
    return null;
  }

  /// Where it happens: shown as a two-way choice, not as chips.
  static const places = [evde, disarida];

  /// What you can narrow by beside the place, kept to the six that split the catalog most usefully: two rows of
  /// chips, not a wall.
  static const filters = [
    ucretsiz,
    kisa,
    romantik,
    eglenceli,
    yemek,
    uzakMesafe,
  ];

  /// Shown on cards (beyond the filters) so an idea reads fully.
  static const display = [...places, ...filters, kultur, spontane];
}

/// An activity idea. Never a venue: ATCHA describes something to do, the
/// couple picks where.
@immutable
class DateIdea {
  const DateIdea({
    required this.id,
    required this.title,
    required this.body,
    required this.tags,
    this.budget = 0,
    this.art,
    this.minutes,
  });

  factory DateIdea.fromJson(Map<String, Object?> json) => DateIdea(
    id: json['id']! as String,
    title: dateIdeaDisplayTitle(
      json['id']! as String,
      LocalizedText.fromJson(json['title']),
    ),
    body: LocalizedText.fromJson(json['body']),
    tags: {
      for (final t in (json['tags'] as List?) ?? const [])
        if (t is String) ?IdeaTag.parse(t),
    },
    budget: (json['budget'] as num?)?.toInt() ?? 0,
    art: json['art'] as String?,
    minutes: (json['minutes'] as num?)?.toInt(),
  );

  final String id;
  final LocalizedText title;
  final LocalizedText body;
  final Set<IdeaTag> tags;

  /// 0 free, 1 low, 2 medium.
  final int budget;

  /// A key from the shared art vocabulary (`coffee`, `picnic`, …).
  final String? art;

  /// Rough duration in minutes; null when the catalog doesn't say.
  final int? minutes;

  /// Every chosen filter applies (and), so adding one narrows the list.
  bool matches({IdeaTag? place, Set<IdeaTag> filters = const {}}) =>
      (place == null || tags.contains(place)) && tags.containsAll(filters);
}

/// The ideas readable for this couple (premium ones only when premium; the
/// `date_ideas` policy decides) and the ones they kept.
@immutable
class DateIdeasData {
  const DateIdeasData({
    required this.ideas,
    required this.saved,
    this.plans = const {},
  });

  final List<DateIdea> ideas;

  /// Saved idea ids.
  final Set<String> saved;

  /// The couple's plans by idea id (one per saved idea; possibly bare).
  final Map<String, DatePlan> plans;

  DateIdeasData withSaved(Set<String> next) => DateIdeasData(
    ideas: ideas,
    saved: next,
    plans: {
      for (final e in plans.entries)
        if (next.contains(e.key)) e.key: e.value,
    },
  );

  DateIdeasData withPlan(DatePlan plan) => DateIdeasData(
    ideas: ideas,
    saved: {...saved, plan.ideaId},
    plans: {...plans, plan.ideaId: plan},
  );

  DatePlan? planById(String planId) {
    for (final p in plans.values) {
      if (p.planId == planId) return p;
    }
    return null;
  }

  DateIdea? idea(String id) {
    for (final i in ideas) {
      if (i.id == id) return i;
    }
    return null;
  }
}

/// Ideas taken out of browsing because no artwork represents them well.
/// A couple who already saved or planned one still keeps it.
const retiredDateIdeas = {
  'di_tek_cicek',
  'di_bitki_buyutun',
  'di_kucuk_tohum_takas',
};

LocalizedText dateIdeaDisplayTitle(String id, LocalizedText original) {
  const titles = <String, (String, String)>{
    'di_iki_masalci': (
      'Birlikte kısa bir hikâye yazın',
      'Write a short story together',
    ),
    'di_haritada_hayal': (
      'Haritada hayalinizdeki günü planlayın',
      'Plan your dream day on a map',
    ),
    'di_ters_playlist': (
      'Birbirinize üç şarkı seçin',
      'Choose three songs for each other',
    ),
    'di_bes_kare_gun': (
      'Gününüzü beş fotoğrafla anlatın',
      'Share your day in five photos',
    ),
  };
  final t = titles[id];
  // Only Turkish and English are overridden; other languages keep the
  // catalog's own translation of the same idea.
  return t == null
      ? original
      : LocalizedText({...original.values, 'tr': t.$1, 'en': t.$2});
}
