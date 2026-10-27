import 'dart:async' as async;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../app/app_locale.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../memories/data/memory_repository.dart' show coupleMediaBucket;
import '../../memories/data/photo_processor.dart';
import '../domain/date_idea.dart';

/// Date ideas and the couple's saved ones. Which ideas are readable is the
/// `date_ideas` policy's call (premium ideas for premium couples only);
/// saving goes through `set_date_idea_saved`, which re-checks it.
abstract interface class DateIdeasRepository {
  Future<DateIdeasData> fetch();

  /// Saves or forgets [ideaId] for the couple.
  Future<void> setSaved(String ideaId, {required bool saved});

  /// Saves [ideaId] if needed and replaces its plan with [draft]
  /// (`save_date_plan`).
  Future<DatePlan> savePlan(String ideaId, PlanDraft draft);

  /// Uploads a processed photo into the plan's folder (the memory photos'
  /// bucket and policy) and returns its storage path.
  Future<String> uploadPlanPhoto({
    required String coupleId,
    required String planId,
    required ProcessedPhoto photo,
  });
}

class SupabaseDateIdeasRepository implements DateIdeasRepository {
  SupabaseDateIdeasRepository(this._client, {String Function()? language})
    : _language = language ?? (() => 'tr');

  final SupabaseClient _client;

  /// The reader's content language: culture-bound ideas (`locales`) show
  /// only to readers of those languages; the rest are for everyone.
  final String Function() _language;

  @override
  Future<DateIdeasData> fetch() async {
    try {
      final (ideas, saved) = await (
        _client
            .from('date_ideas')
            .select('id, title, body, tags, budget, art, minutes, locales')
            .order('sort_order'),
        _client.from('saved_date_ideas').select(DatePlan.columns),
      ).wait;
      final plans = [for (final r in saved) DatePlan.fromJson(r)];
      return DateIdeasData(
        ideas: [
          for (final r in ideas)
            if (plans.any((p) => p.ideaId == r['id']) ||
                (!retiredDateIdeas.contains(r['id']) &&
                    dateIdeaFits(r['locales'], _language())))
              DateIdea.fromJson(r),
        ],
        saved: {for (final p in plans) p.ideaId},
        plans: {for (final p in plans) p.ideaId: p},
      );
    } on ParallelWaitError<Object?, Object?> catch (e) {
      final errors = e.errors;
      final first = errors is (async.AsyncError?, async.AsyncError?)
          ? (errors.$1 ?? errors.$2)?.error
          : null;
      throw mapError(first ?? e);
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<void> setSaved(String ideaId, {required bool saved}) async {
    try {
      await _client.rpc<Object?>(
        'set_date_idea_saved',
        params: {'p_idea': ideaId, 'p_saved': saved},
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<DatePlan> savePlan(String ideaId, PlanDraft draft) async {
    try {
      final json = await _client.rpc<Object?>(
        'save_date_plan',
        params: draft.toParams(ideaId),
      );
      return DatePlan.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<String> uploadPlanPhoto({
    required String coupleId,
    required String planId,
    required ProcessedPhoto photo,
  }) async {
    try {
      final name = const Uuid().v4().replaceAll('-', '');
      final path = '$coupleId/$planId/$name.jpg';
      await _client.storage
          .from(coupleMediaBucket)
          .uploadBinary(
            path,
            photo.bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      return path;
    } catch (e) {
      throw mapError(e);
    }
  }
}

final dateIdeasRepositoryProvider = Provider<DateIdeasRepository>(
  (ref) => SupabaseDateIdeasRepository(
    ref.watch(supabaseClientProvider),
    language: () => ref.read(contentLanguageProvider),
  ),
);

/// Whether a date idea with [locales] (null: everyone) suits a reader of
/// [language]. A saved plan always stays visible.
bool dateIdeaFits(Object? locales, String language) {
  if (locales is! List || locales.isEmpty) return true;
  final base = language.split(RegExp('[-_]')).first;
  return locales.any(
    (l) => l == language || '$l'.split(RegExp('[-_]')).first == base,
  );
}
