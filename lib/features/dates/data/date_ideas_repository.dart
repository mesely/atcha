import 'dart:async' as async;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/date_idea.dart';

/// Date ideas and the couple's saved ones. Which ideas are readable is the
/// `date_ideas` policy's call (premium ideas for premium couples only);
/// saving goes through `set_date_idea_saved`, which re-checks it.
abstract interface class DateIdeasRepository {
  Future<DateIdeasData> fetch();

  /// Saves or forgets [ideaId] for the couple.
  Future<void> setSaved(String ideaId, {required bool saved});
}

class SupabaseDateIdeasRepository implements DateIdeasRepository {
  SupabaseDateIdeasRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<DateIdeasData> fetch() async {
    try {
      final (ideas, saved) = await (
        _client
            .from('date_ideas')
            .select('id, title, body, tags, budget, art, minutes')
            .order('sort_order'),
        _client.from('saved_date_ideas').select('idea_id'),
      ).wait;
      return DateIdeasData(
        ideas: [for (final r in ideas) DateIdea.fromJson(r)],
        saved: {for (final r in saved) r['idea_id']! as String},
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
}

final dateIdeasRepositoryProvider = Provider<DateIdeasRepository>(
  (ref) => SupabaseDateIdeasRepository(ref.watch(supabaseClientProvider)),
);
