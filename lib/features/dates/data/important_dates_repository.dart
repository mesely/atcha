import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/important_date.dart';

/// The couple's important dates. Direct, RLS-guarded table writes
/// (`important_dates_rw`); `couple_id` and `created_by` are stamped by the
/// server and can't be moved.
abstract interface class ImportantDatesRepository {
  Future<List<ImportantDate>> fetch();

  Future<void> create(ImportantDateDraft draft, {required String coupleId});

  Future<void> update(String id, ImportantDateDraft draft);

  Future<void> delete(String id);
}

class SupabaseImportantDatesRepository implements ImportantDatesRepository {
  SupabaseImportantDatesRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<List<ImportantDate>> fetch() => _guard(() async {
    final rows = await _client
        .from('important_dates')
        .select('id, title, date, kind, recurring')
        .order('date');
    return [for (final r in rows) ImportantDate.fromJson(r)];
  });

  @override
  Future<void> create(ImportantDateDraft draft, {required String coupleId}) =>
      _guard(
        () => _client.from('important_dates').insert({
          ...draft.toRow(),
          'couple_id': coupleId,
        }),
      );

  @override
  Future<void> update(String id, ImportantDateDraft draft) => _guard(() async {
    final rows = await _client
        .from('important_dates')
        .update(draft.toRow())
        .eq('id', id)
        .select('id');
    if (rows.isEmpty) throw const BackendFailure(BackendCode.notFound);
  });

  @override
  Future<void> delete(String id) =>
      _guard(() => _client.from('important_dates').delete().eq('id', id));
}

final importantDatesRepositoryProvider = Provider<ImportantDatesRepository>(
  (ref) => SupabaseImportantDatesRepository(ref.watch(supabaseClientProvider)),
);
