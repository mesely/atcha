import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/review_models.dart';

/// "Bu Ay Biz" on the server. Every call is an RPC (the tables are closed);
/// the server enforces the window, the sealing and the rules of the reveal.
abstract interface class MonthlyReviewRepository {
  /// Where the review of [month] stands for you (a nonexistent one reads as
  /// `exists: false`).
  Future<ReviewState> state(DateTime month);

  /// Begins or resumes the review of [month]; the first partner to start
  /// fixes [plan].
  Future<ReviewState> start(DateTime month, List<String> plan);

  /// Saves one step as a draft (a skip is an answer with no value).
  Future<ReviewState> save(DateTime month, ReviewAnswer answer);

  /// Submits your answers, sealing them. [answers] carries every step so a
  /// spotty connection loses nothing. Idempotent.
  Future<ReviewState> submit(DateTime month, List<ReviewAnswer> answers);

  /// Chooses what to talk about (an item key) or `none`.
  Future<ReviewState> chooseTopic(DateTime month, String topic);

  /// "Konuştuk": your own tap.
  Future<ReviewState> done(DateTime month);

  /// The couple's postcards, newest first.
  Future<List<MonthlyCard>> cards({int limit = 36});
}

String _date(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-01';

class SupabaseMonthlyReviewRepository implements MonthlyReviewRepository {
  SupabaseMonthlyReviewRepository(this._client);

  final SupabaseClient _client;

  Future<Object?> _rpc(String fn, Map<String, Object?> params) async {
    try {
      return await _client
          .rpc<Object?>(fn, params: params)
          .timeout(const Duration(seconds: 25));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<ReviewState> _state(String fn, Map<String, Object?> params) async {
    final json = await _rpc(fn, params);
    if (json is! Map) throw const UnknownFailure();
    return ReviewState.fromJson(json.cast<String, Object?>());
  }

  @override
  Future<ReviewState> state(DateTime month) =>
      _state('monthly_review_state', {'p_month': _date(month)});

  @override
  Future<ReviewState> start(DateTime month, List<String> plan) =>
      _state('monthly_review_start', {'p_month': _date(month), 'p_plan': plan});

  @override
  Future<ReviewState> save(DateTime month, ReviewAnswer a) =>
      _state('monthly_review_save', {
        'p_month': _date(month),
        'p_key': a.key,
        if (a.heart != null) 'p_heart': a.heart,
        if (a.body != null) 'p_body': a.body,
        if (a.choice != null) 'p_choice': a.choice,
        'p_skipped': a.skipped,
        'p_shared': a.shared,
        'p_starred': a.starred,
      });

  @override
  Future<ReviewState> submit(DateTime month, List<ReviewAnswer> answers) =>
      _state('monthly_review_submit', {
        'p_month': _date(month),
        'p_answers': [for (final a in answers) a.toJson()],
      });

  @override
  Future<ReviewState> chooseTopic(DateTime month, String topic) => _state(
    'monthly_review_choose_topic',
    {'p_month': _date(month), 'p_topic': topic},
  );

  @override
  Future<ReviewState> done(DateTime month) =>
      _state('monthly_review_done', {'p_month': _date(month)});

  @override
  Future<List<MonthlyCard>> cards({int limit = 36}) async {
    final json = await _rpc('monthly_review_cards', {'p_limit': limit});
    return [
      for (final c in (json as List?) ?? const [])
        if (c is Map) MonthlyCard.fromJson(c.cast<String, Object?>()),
    ];
  }
}

final monthlyReviewRepositoryProvider = Provider<MonthlyReviewRepository>(
  (ref) => SupabaseMonthlyReviewRepository(ref.watch(supabaseClientProvider)),
);
