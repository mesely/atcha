import 'dart:async';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/custom_question/data/custom_question_repository.dart';
import 'package:atcha/features/custom_question/domain/custom_question.dart';
import 'package:atcha/features/insights/data/insights_repository.dart';
import 'package:atcha/features/insights/domain/insights_overview.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/play/data/pack_catalog_repository.dart';
import 'package:atcha/features/play/domain/pack_catalog.dart';
import 'package:atcha/features/saved/data/saved_items_repository.dart';
import 'package:atcha/features/saved/domain/saved_item.dart';
import 'package:atcha/features/settings/data/avatar_repository.dart';

Map<String, Object?> _t(String tr, String en) => {'tr': tr, 'en': en};

// ─────────────────────────────────────────────────────────────────────────────
// Saved reveals
// ─────────────────────────────────────────────────────────────────────────────

/// In-memory saved shelf. [setSaved] on an item not in [savable] answers
/// `not_found`, like the server does for unrevealed or foreign items.
class FakeSavedItemsRepository implements SavedItemsRepository {
  FakeSavedItemsRepository({List<SavedItem>? items, Set<String>? savable})
    : items = items ?? [Round4Fixtures.savedItem()],
      savable = savable ?? {};

  List<SavedItem> items;

  /// Item ids that are revealed and may be saved.
  Set<String> savable;
  AppFailure? listFailure;
  final calls = <(String, bool)>[];

  @override
  Future<List<SavedItem>> list({SavedCursor? cursor, int limit = 30}) async {
    final f = listFailure;
    if (f != null) throw f;
    final sorted = [...items]
      ..sort((a, b) {
        final byAt = b.savedAt.compareTo(a.savedAt);
        return byAt != 0 ? byAt : a.id.compareTo(b.id);
      });
    final after = cursor == null
        ? sorted
        : sorted.where(
            (s) =>
                s.savedAt.isBefore(cursor.before) ||
                (s.savedAt == cursor.before &&
                    s.id.compareTo(cursor.beforeId) > 0),
          );
    return after.take(limit).toList();
  }

  @override
  Future<bool> setSaved(String itemId, {required bool saved}) async {
    calls.add((itemId, saved));
    final known = items.any((s) => s.itemId == itemId);
    if (!known && !savable.contains(itemId)) {
      throw const BackendFailure(BackendCode.notFound);
    }
    if (!saved) items.removeWhere((s) => s.itemId == itemId);
    return saved;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Insights
// ─────────────────────────────────────────────────────────────────────────────

class FakeInsightsRepository implements InsightsRepository {
  FakeInsightsRepository({InsightsOverview? overview})
    : overview = overview ?? Round4Fixtures.insights();

  InsightsOverview overview;
  AppFailure? failure;
  int calls = 0;

  /// When set, [fetchOverview] waits for it (to observe loading states).
  Completer<void>? gate;

  @override
  Future<InsightsOverview> fetchOverview() async {
    calls++;
    await gate?.future;
    final f = failure;
    if (f != null) throw f;
    return overview;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Theme catalog
// ─────────────────────────────────────────────────────────────────────────────

class FakePackCatalogRepository implements PackCatalogRepository {
  FakePackCatalogRepository({PackCatalog? catalog})
    : catalog = catalog ?? Round4Fixtures.packCatalog();

  PackCatalog catalog;
  AppFailure? failure;

  /// Questions answered together, by pack id.
  Map<String, int> together = {};

  @override
  Future<Map<String, int>> bonds() async => together;

  @override
  Future<PackCatalog> fetch() async {
    final f = failure;
    if (f != null) throw f;
    return catalog;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Custom questions
// ─────────────────────────────────────────────────────────────────────────────

/// Mirrors `ask_partner`: premium only, the draft rules, [askPerDay] a day,
/// idempotent by client id.
class FakeCustomQuestionRepository implements CustomQuestionRepository {
  FakeCustomQuestionRepository({
    this.premium = true,
    List<AskedQuestion>? asked,
  }) : asked = asked ?? [];

  bool premium;
  List<AskedQuestion> asked;
  final drafts = <AskDraft>[];
  final _byClientId = <String, AskResult>{};
  var _seq = 0;

  @override
  Future<AskResult> ask(AskDraft draft, {required String clientId}) async {
    final previous = _byClientId[clientId];
    if (previous != null) return previous;
    if (!premium) throw const BackendFailure(BackendCode.premiumRequired);
    if (!draft.isValid) throw const BackendFailure(BackendCode.invalidRequest);
    if (drafts.length >= askPerDay) {
      throw const BackendFailure(BackendCode.rateLimited);
    }
    drafts.add(draft);
    _seq++;
    return _byClientId[clientId] = AskResult(
      activityId: 'ask-act-$_seq',
      itemId: 'ask-item-$_seq',
    );
  }

  @override
  Future<List<AskedQuestion>> list({int limit = 20}) async =>
      asked.take(limit).toList();
}

// ─────────────────────────────────────────────────────────────────────────────
// Avatars
// ─────────────────────────────────────────────────────────────────────────────

class FakeAvatarRepository implements AvatarRepository {
  FakeAvatarRepository({this.userId = 'me', this.path});

  final String userId;

  /// The current `profiles.avatar_path`.
  String? path;
  AppFailure? failure;
  final uploaded = <ProcessedPhoto>[];
  var _seq = 0;

  /// When set, [setAvatar] waits for it (the uploading state).
  Completer<void>? gate;

  /// Called whenever `profiles.avatar_path` changes, e.g. to mirror it into
  /// a fake session the way the server's session state would.
  void Function(String? path)? onChanged;

  /// Overrides the signed URL for a path (e.g. fixture photos in renders).
  String Function(String path)? urlFor;

  @override
  Future<String> setAvatar(ProcessedPhoto photo) async {
    if (photo.bytes.length > maxAvatarBytes) {
      throw const PhotoProcessingException(PhotoProblem.tooLarge);
    }
    await gate?.future;
    final f = failure;
    if (f != null) throw f;
    uploaded.add(photo);
    _seq++;
    final next = '$userId/avatar${_seq.toString().padLeft(8, '0')}.jpg';
    path = next;
    onChanged?.call(next);
    return next;
  }

  @override
  Future<void> clearAvatar() async {
    final f = failure;
    if (f != null) throw f;
    path = null;
    onChanged?.call(null);
  }

  @override
  Future<String> signedUrl(String path) async =>
      urlFor?.call(path) ?? 'https://example.invalid/avatars/$path?token=t';
}

// ─────────────────────────────────────────────────────────────────────────────
// Fixtures (shapes exactly as the RPCs return them)
// ─────────────────────────────────────────────────────────────────────────────

abstract final class Round4Fixtures {
  static Map<String, Object?> savedJson({
    String id = 'saved-1',
    String itemId = 'item-1',
    String kind = 'daily',
    String savedAt = '2026-10-01T20:00:00Z',
    bool savedByMe = true,
  }) => {
    'id': id,
    'item_id': itemId,
    'activity_id': 'act-1',
    'kind': kind,
    'day': kind == 'daily' ? '2026-10-01' : null,
    'game_type_id': kind == 'game' ? 'would_you_rather' : null,
    'guide_id': kind == 'guide' ? 'g_uc_guzel_sey' : null,
    'pack_id': 'gunluk',
    'presentation': kind == 'daily' ? 'would_you_rather' : null,
    'format': 'binary',
    'mode': 'match',
    'prompt': _t(
      'Ömür boyu yalnızca biri olsa: kahvaltı mı, akşam yemeği mi?',
      'If you could only ever have one: breakfast or dinner?',
    ),
    'options': [
      {'id': 'a', 'label': _t('Kahvaltı', 'Breakfast')},
      {'id': 'b', 'label': _t('Akşam yemeği', 'Dinner')},
    ],
    'scale_labels': null,
    'tone': 'light',
    'revealed_at': '2026-10-01T19:00:00Z',
    'saved_at': savedAt,
    'saved_by_me': savedByMe,
    'mine': {
      'value': {'choice': 'a'},
      'prediction': null,
    },
    'partner': {
      'value': {'choice': 'a'},
      'prediction': null,
    },
    'outcome': {
      'item_id': itemId,
      'same': true,
      'my_prediction': null,
      'partner_prediction': null,
      'my_prediction_similarity': null,
      'partner_prediction_similarity': null,
      'follow_up': null,
    },
  };

  static SavedItem savedItem({
    String id = 'saved-1',
    String itemId = 'item-1',
    String kind = 'daily',
  }) => SavedItem.fromJson(savedJson(id: id, itemId: itemId, kind: kind));

  static Map<String, Object?> insightsJson() => {
    'first_answer': {
      'item_id': 'item-first',
      'prompt': _t(
        'Beni üç kelimeyle anlatsan hangi üç kelimeyi seçerdin?',
        'If you had to describe me in three words, which would you pick?',
      ),
      'at': '2026-09-01T19:00:00Z',
      'day': '2026-09-01',
    },
    'totals': {
      'answered_together': 42,
      'daily': 25,
      'custom': 2,
      'games': 3,
      'guides': 1,
      'memories': 6,
      'photos': 14,
      'saved': 4,
    },
    'this_month': {
      'month': '2026-10-01',
      'answered_together': 5,
      'together_days': ['2026-10-01', '2026-10-02'],
      'games': 1,
      'guides': 1,
      'memories': 0,
    },
    'packs': [
      {
        'pack_id': 'gelecek',
        'title': _t('Gelecek', 'Future'),
        'art': 'map',
        'items_revealed': 12,
        'same': {'same': 7, 'total': 9},
        'predictions': {'hit': 3, 'close': 1, 'miss': 2},
      },
      {
        'pack_id': 'eglenceli',
        'title': _t('Eğlenceli', 'Fun'),
        'art': 'balloon',
        'items_revealed': 8,
        'same': {'same': 4, 'total': 8},
        'predictions': {'hit': 0, 'close': 0, 'miss': 0},
      },
    ],
    'themes': {
      'this_month': [
        {'pack_id': 'gelecek', 'title': _t('Gelecek', 'Future'), 'count': 3},
      ],
      'overall': [
        {'pack_id': 'gelecek', 'title': _t('Gelecek', 'Future'), 'count': 12},
        {'pack_id': 'eglenceli', 'title': _t('Eğlenceli', 'Fun'), 'count': 8},
      ],
    },
    'learned': {
      'count': 3,
      'prediction_misses': 2,
      'didnt_know': 1,
      'recent': [
        {
          'item_id': 'item-7',
          'prompt': _t(
            'Stresli bir günün sonunda en çok neye ihtiyaç duyarsın?',
            'At the end of a stressful day, what do you need most?',
          ),
          'at': '2026-10-02T20:00:00Z',
          'source': 'prediction',
        },
      ],
    },
  };

  static InsightsOverview insights() =>
      InsightsOverview.fromJson(insightsJson());

  static Map<String, Object?> packCatalogJson({bool premium = false}) => {
    'is_premium': premium,
    'packs': [
      {
        'id': 'eglenceli',
        'title': _t('Eğlenceli', 'Fun'),
        'description': _t(
          'Gülmek, şaşırmak ve birbirinizin tuhaflıklarını keşfetmek için.',
          "For laughing, being surprised and discovering each other's quirks.",
        ),
        'tone': 'light',
        'is_premium': false,
        'locked': false,
        'art': 'balloon',
        'question_count': 41,
        'guide_count': 0,
        'games': [
          {
            'id': 'would_you_rather',
            'title': _t('Hangisini Seçerdin?', 'Would You Rather?'),
            'mode': 'match',
            'round_size': 5,
            'question_count': 6,
            'full_round': true,
          },
        ],
      },
      {
        'id': 'para',
        'title': _t('Para', 'Money'),
        'description': _t(
          'Harcamak, biriktirmek ve hesabı kim öder meselesi.',
          'Spending, saving and the question of who pays.',
        ),
        'tone': 'deep',
        'is_premium': true,
        'locked': !premium,
        'art': 'market',
        'question_count': 18,
        'guide_count': 1,
        'games': [
          {
            'id': 'predict',
            'title': _t(
              'Beni Ne Kadar Tanıyorsun?',
              'How Well Do You Know Me?',
            ),
            'mode': 'predict',
            'round_size': 5,
            'question_count': 5,
            'full_round': true,
          },
        ],
      },
    ],
  };

  static PackCatalog packCatalog({bool premium = false}) =>
      PackCatalog.fromJson(packCatalogJson(premium: premium));
}
