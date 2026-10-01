import 'dart:async';
import 'dart:math';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/domain/activity_item.dart';
import 'package:atcha/features/session/domain/session_snapshot.dart';
import 'package:atcha/features/us/data/us_repository.dart';
import 'package:atcha/features/us/domain/month_insights.dart';
import 'package:atcha/features/us/domain/timeline_entry.dart';
import 'package:atcha/features/us/domain/us_catalog.dart';

/// In-memory [UsRepository] that pages exactly like the SQL `timeline`:
/// ordered by `at desc, id`; after the cursor `(p_before, p_before_id)`
/// (or `at < p_before` without an id); at most `p_limit` rows.
class FakeUsRepository implements UsRepository {
  FakeUsRepository({
    List<Map<String, Object?>> rows = const [],
    this.insights,
    this.catalog = UsFixtures.catalog,
  }) : rows = [...rows]..sort(_order);

  /// Raw rows, newest first.
  final List<Map<String, Object?>> rows;
  Map<String, Object?>? insights;
  UsCatalog catalog;

  /// When set, every call throws it.
  AppFailure? failure;

  /// When set, timeline calls wait for it (to observe loading states).
  Completer<void>? gate;

  final List<DateTime?> timelineCalls = [];

  /// The `p_before_id` of each timeline call, in order.
  final List<String?> timelineCursorIds = [];
  int insightsCalls = 0;
  int catalogCalls = 0;

  static int _order(Map<String, Object?> a, Map<String, Object?> b) {
    final byAt = DateTime.parse(b['at']! as String)
        .compareTo(DateTime.parse(a['at']! as String));
    return byAt != 0
        ? byAt
        : (a['id']! as String).compareTo(b['id']! as String);
  }

  @override
  Future<List<TimelineEntry>> fetchTimeline({
    DateTime? before,
    String? beforeId,
    int limit = 30,
  }) async {
    timelineCalls.add(before);
    timelineCursorIds.add(beforeId);
    await gate?.future;
    if (failure case final f?) throw f;
    bool after(Map<String, Object?> r) {
      if (before == null) return true;
      final at = DateTime.parse(r['at']! as String);
      if (at.isBefore(before)) return true;
      return beforeId != null &&
          at.isAtSameMomentAs(before) &&
          (r['id']! as String).compareTo(beforeId) > 0;
    }

    final page = [
      for (final r in rows)
        if (after(r)) r,
    ].take(limit.clamp(1, 100));
    return parseTimelinePage(page.toList());
  }

  @override
  Future<MonthInsights> fetchInsights(DateTime month) async {
    insightsCalls++;
    if (failure case final f?) throw f;
    final json = insights;
    if (json == null) throw const BackendFailure(BackendCode.notFound);
    return MonthInsights.fromJson(json);
  }

  @override
  Future<UsCatalog> fetchCatalog() async {
    catalogCalls++;
    if (failure case final f?) throw f;
    return catalog;
  }
}

/// Deterministic couples for tests and screen renders.
abstract final class UsFixtures {
  /// "Today" in every render: a Saturday in late October.
  static final today = DateTime(2026, 10, 24, 10, 30);

  static const catalog = UsCatalog(
    packs: {
      'gunluk': LocalizedTextFixture.gunluk,
      'romantik': LocalizedTextFixture.romantik,
      'gelecek': LocalizedTextFixture.gelecek,
      'eglenceli': LocalizedTextFixture.eglenceli,
    },
    gameTypes: {
      'predict': LocalizedTextFixture.predict,
      'this_or_that': LocalizedTextFixture.thisOrThat,
      'would_you_rather': LocalizedTextFixture.wouldYouRather,
    },
  );

  static SessionSnapshot session({
    required CoupleStatus status,
    DateTime? relationshipStart,
    DateTime? connectedAt,
    bool withPartner = true,
  }) => SessionSnapshot(
    userId: 'u-selman',
    displayName: 'Selman',
    onboarded: true,
    allowFlirty: false,
    couple: CoupleInfo(
      id: 'c-1',
      status: status,
      timezone: 'Europe/Istanbul',
      relationshipStart: relationshipStart,
      connectedAt: connectedAt,
    ),
    partner: withPartner
        ? const Person(id: 'u-hilal', displayName: 'Hilal')
        : null,
  );

  /// Together since 12 Nov 2023, in ATCHA since 19 Apr 2025.
  static SessionSnapshot richSession() => session(
    status: CoupleStatus.active,
    relationshipStart: DateTime(2023, 11, 12),
    connectedAt: DateTime(2025, 4, 19),
  );

  /// Linked this morning, no start date given.
  static SessionSnapshot newSession() =>
      session(status: CoupleStatus.active, connectedAt: DateTime(2026, 10, 24));

  /// Together since 1 Mar 2026, linked on 30 Aug 2026: short enough that
  /// the whole timeline, down to its first day, fits on one page.
  static SessionSnapshot earlySession() => session(
    status: CoupleStatus.active,
    relationshipStart: DateTime(2026, 3),
    connectedAt: DateTime(2026, 8, 30),
  );

  /// A dozen answers and a game since 30 Aug 2026.
  static List<Map<String, Object?>> earlyHistory() => [
    for (var i = 0; i < 12; i++)
      answer(
        'e$i',
        DateTime(2026, 8, 30 + i * 4),
        prompt: prompts[(i * 5) % prompts.length],
        tone: i.isEven ? 'light' : 'deep',
      ),
    game('eg1', DateTime(2026, 9, 12), type: 'this_or_that', total: 8),
  ];

  static SessionSnapshot soloSession() =>
      session(status: CoupleStatus.solo, withPartner: false);

  static const prompts = [
    'Beni üç kelimeyle anlatsan hangi üç kelimeyi seçerdin?',
    'Beni ilk gördüğünde aklından ne geçmişti?',
    'Birlikte bir hafta sonu kaçamağı yapsak, hangisi olsun?',
    'Bende fark ettiğin ama bana hiç söylemediğin küçük bir alışkanlık var mı?',
    'Şu sıralar hayatında seni en çok heyecanlandıran şey ne?',
    'Çocukluğundan kalan, hâlâ vazgeçemediğin bir lezzet hangisi?',
    'Son zamanlarda seni en çok ne güldürdü?',
    'Bir yıl sonra bugün birlikte ne yapıyor olmak isterdin?',
    'Hep ertelediğin ama aslında çok yapmak istediğin bir şey var mı?',
    'Hayatının bir film müziği olsa, şu anki sahnede hangi şarkı çalardı?',
    'Sence ben hangi konuda gizli bir uzmanım?',
    'Bu yıl kendin için verdiğin en iyi karar neydi?',
    'Bayram sabahları sana neyi hatırlatır?',
    'Bu hafta seni sevindiren küçük bir şey neydi?',
    'Aramızdaki çekimi ilk ne zaman fark ettin?',
    'Beş yıl sonra nasıl bir evde yaşamak isterdin?',
    'Arkadaşların seni bana nasıl anlatırdı?',
    'Bütçe ne olursa olsun vazgeçmediğin küçük bir keyif ne?',
  ];

  static Map<String, Object?> answer(
    String id,
    DateTime day, {
    String? prompt,
    String tone = 'light',
    int hour = 20,
  }) => {
    'type': 'answer',
    'id': id,
    'at': DateTime.utc(day.year, day.month, day.day, hour).toIso8601String(),
    'data': {
      'prompt': {'tr': prompt ?? prompts[0], 'en': 'Prompt $id'},
      'pack_id': 'gunluk',
      'tone': tone,
      'format': 'text',
      'day': _iso(day),
      'activity_id': 'a-$id',
    },
  };

  static Map<String, Object?> game(
    String id,
    DateTime day, {
    String type = 'predict',
    String pack = 'romantik',
    int total = 5,
  }) => {
    'type': 'game',
    'id': id,
    'at': DateTime.utc(day.year, day.month, day.day, 12).toIso8601String(),
    'data': {'game_type_id': type, 'pack_id': pack, 'total': total},
  };

  static Map<String, Object?> memory(
    String id,
    DateTime day, {
    required String title,
    String? body,
    String? location,
    String category = 'moment',
    bool byMe = true,
    int photos = 0,
  }) => {
    'type': 'memory',
    'id': id,
    'at': DateTime.utc(day.year, day.month, day.day, 12).toIso8601String(),
    'data': {
      'title': title,
      'body': body,
      'happened_on': _iso(day),
      'location_label': location,
      'category': category,
      'created_by_me': byMe,
      'cover_path': photos > 0 ? 'c-1/$id/cover0001.jpg' : null,
      'photo_count': photos,
    },
  };

  /// About 18 months of history since connecting: most days a daily
  /// question, a game every few days, a handful of memories, and an answer
  /// exactly a year before [today].
  static List<Map<String, Object?>> richHistory() {
    final random = Random(7);
    final rows = <Map<String, Object?>>[];
    final start = DateTime(2025, 4, 19);
    final end = DateTime(2026, 10, 24);
    var n = 0;
    for (
      var d = start;
      !d.isAfter(end);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      final yearAgoToday = d == DateTime(2025, 10, 24);
      if (yearAgoToday || d == start || random.nextDouble() < 0.72) {
        rows.add(
          answer(
            'q${n++}',
            d,
            prompt: yearAgoToday
                ? 'Bir yıl sonra bugün birlikte ne yapıyor olmak isterdin?'
                : prompts[random.nextInt(prompts.length)],
            tone: random.nextDouble() < 0.35 ? 'deep' : 'light',
          ),
        );
      }
      if (random.nextDouble() < 0.16 && d != start) {
        rows.add(
          game(
            'g${n++}',
            d,
            type: const [
              'predict',
              'this_or_that',
              'would_you_rather',
            ][random.nextInt(3)],
            pack: const ['romantik', 'eglenceli', 'gelecek'][random.nextInt(3)],
            total: random.nextBool() ? 5 : 8,
          ),
        );
      }
    }
    rows
      ..add(
        memory(
          'm1',
          DateTime(2026, 10, 18),
          title: 'Kaş, ekim sonu.',
          body: 'Denize son kez girdik. Akşam limanda balık, dönüşte yağmur.',
          location: 'Kaş',
          category: 'trip',
          byMe: false,
          photos: 6,
        ),
      )
      ..add(
        memory(
          'm2',
          DateTime(2026, 9, 7),
          title: 'Yeni evin anahtarı',
          body: 'Boş salonda yere oturup pizza yedik.',
          category: 'home',
        ),
      )
      ..add(
        memory(
          'm3',
          DateTime(2025, 12, 31),
          title: 'Yılbaşı, sadece ikimiz',
          location: 'Moda',
          byMe: false,
        ),
      );
    return rows;
  }

  static Map<String, Object?> insights({
    String month = '2026-10-01',
    int answered = 21,
    int daily = 17,
    int games = 3,
    int memories = 1,
    String? topPack = 'gelecek',
    int same = 7,
    int sameTotal = 10,
    int surprises = 4,
    int totalAnswered = 512,
  }) => {
    'month': month,
    'answered_together': answered,
    'daily_answered_together': daily,
    'games_completed': games,
    'memories_added': memories,
    'top_pack': topPack,
    'same_choice': {'same': same, 'total': sameTotal},
    'predictions': {'hits': 9, 'close': 2, 'surprises': surprises},
    'totals': {
      'answered_together': totalAnswered,
      'games_completed': 70,
      'memories': 3,
      'photos': 6,
    },
  };

  /// Insights for a couple linked today: everything zero.
  static Map<String, Object?> emptyInsights() => insights(
    answered: 0,
    daily: 0,
    games: 0,
    memories: 0,
    topPack: null,
    same: 0,
    sameTotal: 0,
    surprises: 0,
    totalAnswered: 0,
  );

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

/// Pack and game titles as `content_packs` / `game_types` hold them.
abstract final class LocalizedTextFixture {
  static const gunluk = LocalizedText({'tr': 'Günlük', 'en': 'Daily'});
  static const romantik = LocalizedText({'tr': 'Romantik', 'en': 'Romantic'});
  static const gelecek = LocalizedText({'tr': 'Gelecek', 'en': 'Future'});
  static const eglenceli = LocalizedText({'tr': 'Eğlenceli', 'en': 'Fun'});
  static const predict = LocalizedText({
    'tr': 'Beni Ne Kadar Tanıyorsun?',
    'en': 'How Well Do You Know Me?',
  });
  static const thisOrThat = LocalizedText({
    'tr': 'Bu mu, O mu?',
    'en': 'This or That?',
  });
  static const wouldYouRather = LocalizedText({
    'tr': 'Hangisini Seçerdin?',
    'en': 'Would You Rather?',
  });
}
