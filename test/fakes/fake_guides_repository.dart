import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/guides/data/guides_repository.dart';
import 'package:atcha/features/guides/domain/guide.dart';

/// In-memory guides backend. Mirrors the server's gates: a locked guide
/// answers `premium_required` from [fetchGuide] and [startGuide]; a retried
/// [startGuide] with the same client id returns the same session.
class FakeGuidesRepository implements GuidesRepository {
  FakeGuidesRepository({
    GuideCatalog? catalog,
    Map<String, Guide>? guides,
    Map<String, GuideSession>? sessions,
    List<GuideSessionSummary>? summaries,
  }) : catalog = catalog ?? GuideFixtures.catalog(),
       guides = guides ?? {for (final g in GuideFixtures.guides()) g.id: g},
       sessions = sessions ?? {},
       summaries = summaries ?? [];

  GuideCatalog catalog;
  Map<String, Guide> guides;
  Map<String, GuideSession> sessions;
  List<GuideSessionSummary> summaries;

  AppFailure? catalogFailure;

  /// Refusals of [fetchGuide] by guide id (e.g. `tone_not_enabled`).
  final Map<String, AppFailure> guideFailures = {};

  /// Thrown by the next [startGuide].
  AppFailure? startFailure;
  String nextActivityId = 'guide-act-new';
  final started = <({String guide, String clientId})>[];
  final _byClientId = <String, String>{};

  @override
  Future<GuideCatalog> fetchCatalog() async {
    final f = catalogFailure;
    if (f != null) throw f;
    return catalog;
  }

  @override
  Future<Guide> fetchGuide(String guideId) async {
    final refusal = guideFailures[guideId];
    if (refusal != null) throw refusal;
    if (catalog.guide(guideId)?.locked ?? false) {
      throw const BackendFailure(BackendCode.premiumRequired);
    }
    final g = guides[guideId];
    if (g == null) throw const BackendFailure(BackendCode.notFound);
    return g;
  }

  @override
  Future<String> startGuide({
    required String guideId,
    required String clientId,
  }) async {
    started.add((guide: guideId, clientId: clientId));
    final previous = _byClientId[clientId];
    if (previous != null) return previous;
    final f = startFailure;
    if (f != null) {
      startFailure = null;
      throw f;
    }
    if (catalog.guide(guideId)?.locked ?? false) {
      throw const BackendFailure(BackendCode.premiumRequired);
    }
    return _byClientId[clientId] = nextActivityId;
  }

  @override
  Future<GuideSession> fetchSession(String activityId) async {
    final s = sessions[activityId];
    if (s == null) throw const BackendFailure(BackendCode.notFound);
    return s;
  }

  @override
  Future<List<GuideSessionSummary>> listSessions({int limit = 20}) async =>
      summaries.take(limit).toList();
}

/// Realistic Turkish guides (shapes exactly as the RPCs return them).
abstract final class GuideFixtures {
  static Map<String, Object?> _t(String tr, String en) => {'tr': tr, 'en': en};

  static Map<String, Object?> summaryJson({
    String id = 'g_uc_guzel_sey',
    bool premium = false,
    bool locked = false,
    String category = 'appreciation',
    String art = 'sparkles',
    String? activeSession,
    int completed = 0,
  }) => {
    'id': id,
    'pack_id': 'romantik',
    'category': category,
    'title': _t('Üç güzel şey', 'Three good things'),
    'subtitle': _t(
      'Bu haftadan birbirinize üç küçük teşekkür.',
      'Three small thank-yous from this week.',
    ),
    'intro': _t(
      'Teşekkür etmek için büyük bir sebep gerekmez.',
      "You don't need a big reason to say thank you.",
    ),
    'minutes': 5,
    'tone': 'light',
    'is_premium': premium,
    'locked': locked,
    'art': art,
    'step_count': 4,
    'answer_count': 1,
    'active_session': activeSession,
    'completed_count': completed,
  };

  static GuideCatalog catalog({bool premium = false}) => GuideCatalog.fromJson({
    'is_premium': premium,
    'guides': [
      summaryJson(),
      summaryJson(id: 'g_gunun_sonunda', category: 'ritual', art: 'moon'),
      summaryJson(
        id: 'g_tartismadan_sonra',
        premium: true,
        locked: !premium,
        category: 'repair',
        art: 'tea',
      ),
    ],
  });

  static List<Map<String, Object?>> stepsJson({String? firstItemId}) => [
    {
      'position': 0,
      'kind': 'read',
      'title': _t('Nasıl işler?', 'How it works'),
      'body': _t(
        'Sırayla, bu hafta partnerinin yaptığı üç küçük şeyi söyleyeceksiniz.',
        "You'll take turns naming three small things your partner did this week.",
      ),
    },
    {
      'position': 1,
      'kind': 'together',
      'title': _t('Birinci tur', 'Round one'),
      'body': _t(
        'Biriniz başlasın ve ilk şeyi söylesin.',
        'One of you starts with the first thing.',
      ),
      'timer_seconds': 120,
    },
    {
      'position': 2,
      'kind': 'answer',
      'prompt': _t(
        'Bugün duyduğun teşekkürlerden hangisi seni en çok şaşırttı?',
        'Which of the thank-yous you heard today surprised you the most?',
      ),
      'format': 'text',
      'item_id': ?firstItemId,
    },
  ];

  static List<Guide> guides() => [
    Guide.fromJson({...summaryJson(), 'steps': stepsJson()}),
  ];

  /// A started guide with one answer item.
  static GuideSession session({
    String id = 'guide-act-1',
    String itemId = 'guide-item-1',
    bool myAnswered = false,
    bool partnerAnswered = false,
  }) => GuideSession.fromJson({
    'id': id,
    'kind': 'guide',
    'guide_id': 'g_uc_guzel_sey',
    'created_at': '2026-10-02T18:00:00Z',
    'completed_at': myAnswered && partnerAnswered
        ? '2026-10-02T18:10:00Z'
        : null,
    'created_by_me': true,
    'guide': {
      'id': 'g_uc_guzel_sey',
      'title': _t('Üç güzel şey', 'Three good things'),
      'subtitle': _t(
        'Bu haftadan birbirinize üç küçük teşekkür.',
        'Three small thank-yous from this week.',
      ),
      'category': 'appreciation',
      'minutes': 5,
      'tone': 'light',
      'art': 'sparkles',
    },
    'steps': stepsJson(firstItemId: itemId),
    'items': [
      {
        'id': itemId,
        'position': 2,
        'format': 'text',
        'mode': 'match',
        'allow_prediction': false,
        'prompt': _t(
          'Bugün duyduğun teşekkürlerden hangisi seni en çok şaşırttı?',
          'Which of the thank-yous you heard today surprised you the most?',
        ),
        'tone': 'light',
        'pack_id': 'romantik',
        'presentation': null,
        'outcome': null,
        'my_answered': myAnswered,
        'partner_answered': partnerAnswered,
        'revealed': myAnswered && partnerAnswered,
      },
    ],
  });
}
