import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../question/data/answer_repository.dart' show isItemId;
import '../domain/memory.dart';
import '../domain/memory_streak.dart';
import 'photo_processor.dart';

/// The private bucket couple photos live in.
const coupleMediaBucket = 'couple-media';

/// Reads and writes memories and their photos. Direct table writes are
/// RLS-guarded (`memories_rw`, `memory_media_*`); the storage policy only
/// accepts uploads under `<couple>/<memory>/` of a memory the uploader's
/// couple owns. Ownership columns are stamped by the server.
abstract interface class MemoryRepository {
  Future<Memory> fetch(String id);

  /// Every memory in [coupleId]'s space (RLS also scopes the rows), the
  /// most recent day first, with their photo rows.
  Future<List<Memory>> list({
    required String coupleId,
    DateTime? beforeDate,
    String? beforeId,
  });

  /// Creates the memory in [coupleId]'s space and returns its id.
  Future<String> create(MemoryDraft draft, {required String coupleId});

  Future<void> update(String id, MemoryDraft draft);

  /// Deletes the memory and its photo rows; the media janitor removes the
  /// stored files.
  Future<void> delete(String id);

  /// Uploads [photo] and records it at [position].
  Future<MemoryPhoto> addPhoto({
    required String coupleId,
    required String memoryId,
    required ProcessedPhoto photo,
    required int position,
  });

  Future<void> removePhoto(MemoryPhoto photo);

  /// A short-lived URL to show one photo.
  Future<String> signedUrl(String storagePath);

  /// The weeks in a row in which the couple added a memory.
  Future<MemoryStreak> weekStreak();
}

class SupabaseMemoryRepository implements MemoryRepository {
  SupabaseMemoryRepository(this._client);

  final SupabaseClient _client;

  static const _columns =
      'id, title, body, happened_on, location_label, category, created_by, '
      'edited_by, '
      'memory_media(id, storage_path, width, height, position)';

  /// Signed URLs stay valid this long; the UI caches them for less.
  static const signedUrlLifetime = Duration(hours: 1);

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<Memory> fetch(String id) => _guard(() async {
    if (!isItemId(id)) throw const BackendFailure(BackendCode.notFound);
    final row = await _client
        .from('memories')
        .select(_columns)
        .eq('id', id)
        .maybeSingle();
    if (row == null) throw const BackendFailure(BackendCode.notFound);
    return Memory.fromJson(row);
  });

  @override
  Future<List<Memory>> list({
    required String coupleId,
    DateTime? beforeDate,
    String? beforeId,
  }) => _guard(() async {
    var query = _client
        .from('memories')
        .select(_columns)
        .eq('couple_id', coupleId);
    if (beforeDate != null && beforeId != null) {
      final day = beforeDate.toIso8601String().split('T').first;
      query = query.or(
        'happened_on.lt.$day,and(happened_on.eq.$day,id.gt.$beforeId)',
      );
    }
    final rows = await query
        .order('happened_on', ascending: false)
        .order('id')
        .limit(listLimit);
    return [for (final row in rows) Memory.fromJson(row)];
  });

  /// The gallery reads at most this many memories in one request.
  static const listLimit = 30;

  @override
  Future<String> create(MemoryDraft draft, {required String coupleId}) =>
      _guard(() async {
        final row = await _client
            .from('memories')
            .insert({...draft.toRow(), 'couple_id': coupleId})
            .select('id')
            .single();
        return row['id']! as String;
      });

  @override
  Future<void> update(String id, MemoryDraft draft) => _guard(() async {
    final rows = await _client
        .from('memories')
        .update(draft.toRow())
        .eq('id', id)
        .select('id');
    // RLS hides rows of other couples: an update that touched nothing is a
    // memory that is gone (deleted by the partner, or the couple ended).
    if (rows.isEmpty) throw const BackendFailure(BackendCode.notFound);
  });

  @override
  Future<void> delete(String id) =>
      _guard(() => _client.from('memories').delete().eq('id', id));

  @override
  Future<MemoryPhoto> addPhoto({
    required String coupleId,
    required String memoryId,
    required ProcessedPhoto photo,
    required int position,
  }) => _guard(() async {
    final name = const Uuid().v4().replaceAll('-', '');
    final path = '$coupleId/$memoryId/$name.jpg';
    final bucket = _client.storage.from(coupleMediaBucket);
    await bucket.uploadBinary(
      path,
      photo.bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    try {
      final row = await _client
          .from('memory_media')
          .insert({
            'memory_id': memoryId,
            'couple_id': coupleId,
            'storage_path': path,
            'width': photo.width,
            'height': photo.height,
            'position': position,
          })
          .select('id, storage_path, width, height, position')
          .single();
      return MemoryPhoto.fromJson(row);
    } on Object {
      // The row was refused (photo limit, memory gone): don't leave the
      // uploaded file behind.
      try {
        await bucket.remove([path]);
      } on Object {
        // Orphaned objects grant nothing (no row → unreadable).
      }
      rethrow;
    }
  });

  @override
  Future<void> removePhoto(MemoryPhoto photo) =>
      _guard(() => _client.from('memory_media').delete().eq('id', photo.id));

  @override
  Future<MemoryStreak> weekStreak() => _guard(() async {
    final json = await _client
        .rpc<Object?>('memory_week_streak')
        .timeout(const Duration(seconds: 15));
    return MemoryStreak.fromJson((json! as Map).cast<String, Object?>());
  });

  final _signing = <String, Completer<String>>{};
  Timer? _signBatch;

  @override
  Future<String> signedUrl(String storagePath) {
    final existing = _signing[storagePath];
    if (existing != null) return existing.future;
    final pending = Completer<String>();
    _signing[storagePath] = pending;
    _signBatch ??= Timer(const Duration(milliseconds: 10), () async {
      final batch = Map<String, Completer<String>>.of(_signing);
      _signing.clear();
      _signBatch = null;
      try {
        final results = await _client.storage
            .from(coupleMediaBucket)
            .createSignedUrlsResult(
              batch.keys.toList(),
              signedUrlLifetime.inSeconds,
            );
        final urls = {
          for (final r in results.whereType<SignedUrlSuccess>())
            r.path: r.signedUrl,
        };
        for (final entry in batch.entries) {
          final url = urls[entry.key];
          if (url == null) {
            entry.value.completeError(
              const BackendFailure(BackendCode.notFound),
            );
          } else {
            entry.value.complete(url);
          }
        }
      } catch (e) {
        for (final pending in batch.values) {
          pending.completeError(mapError(e));
        }
      }
    });
    return pending.future;
  }
}

final memoryRepositoryProvider = Provider<MemoryRepository>(
  (ref) => SupabaseMemoryRepository(ref.watch(supabaseClientProvider)),
);
