import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/analytics/analytics.dart';
import '../../../core/realtime/couple_pulse.dart';
import '../../../core/supabase/failure.dart';
import '../../../core/time/clock.dart';
import '../../session/presentation/session_controller.dart';
import '../../us/presentation/us_providers.dart';
import '../data/memory_repository.dart';
import '../data/photo_processor.dart';
import '../data/stored_photo_image.dart';
import '../domain/memory.dart';

/// The couple's memories for the gallery, the most recent day first.
/// Empty without a couple space (nothing to show yet).
final memoriesProvider =
    AsyncNotifierProvider<MemoriesController, List<Memory>>(
      MemoriesController.new,
      retry: (_, _) => null,
    );

class MemoriesController extends AsyncNotifier<List<Memory>> {
  int _generation = 0;
  bool hasMore = true;
  bool loadingMore = false;
  @override
  Future<List<Memory>> build() async {
    _generation++;
    final coupleId = await ref.watch(
      sessionProvider.selectAsync((s) => s?.couple?.id),
    );
    if (coupleId == null) return const [];
    // A memory your partner just added appears without a pull to refresh.
    ref.watch(pulseProvider(PulseTopic.memories));
    final rows = await ref
        .watch(memoryRepositoryProvider)
        .list(coupleId: coupleId);
    hasMore = rows.length == SupabaseMemoryRepository.listLimit;
    return rows;
  }

  Future<void> loadMore() async {
    final current = state.value;
    final coupleId = ref.read(sessionProvider).value?.couple?.id;
    if (current == null ||
        current.isEmpty ||
        coupleId == null ||
        loadingMore ||
        !hasMore) {
      return;
    }
    loadingMore = true;
    final generation = _generation;
    try {
      final last = current.last;
      final page = await ref
          .read(memoryRepositoryProvider)
          .list(
            coupleId: coupleId,
            beforeDate: last.happenedOn,
            beforeId: last.id,
          );
      if (!ref.mounted || generation != _generation) return;
      hasMore = page.length == SupabaseMemoryRepository.listLimit;
      final ids = current.map((m) => m.id).toSet();
      state = AsyncData([
        ...current,
        ...page.where((m) => !ids.contains(m.id)),
      ]);
    } finally {
      loadingMore = false;
    }
  }
}

/// One memory for the detail screen.
final memoryProvider = FutureProvider.autoDispose.family<Memory, String>(
  (ref, id) => ref.watch(memoryRepositoryProvider).fetch(id),
  retry: (_, _) => null,
);

/// One stored photo as an image keyed by its path (memory and disk cache
/// survive re-signing and navigation; see [StoredPhotoImage]).
final storedPhotoProvider = Provider.family<StoredPhotoImage, String>(
  (ref, path) => StoredPhotoImage(
    path,
    sign: () => ref.read(memoryRepositoryProvider).signedUrl(path),
  ),
);

/// A signed URL for one stored photo. Kept for 45 minutes (URLs live an
/// hour), so scrolling back never re-signs and an open screen never shows
/// an expired link.
final photoUrlProvider = FutureProvider.autoDispose.family<String, String>((
  ref,
  path,
) async {
  ref.watch(
    sessionProvider.select((s) => (s.value?.userId, s.value?.couple?.id)),
  );
  final link = ref.keepAlive();
  final timer = Timer(const Duration(minutes: 45), () {
    link.close();
    ref.invalidateSelf();
  });
  ref.onDispose(timer.cancel);
  return ref.watch(memoryRepositoryProvider).signedUrl(path);
});

enum PhotoUploadState { pending, uploading, failed }

/// A photo in the editor: one already stored, or one picked on this device
/// (processed, waiting to upload or failed).
@immutable
class EditorPhoto {
  const EditorPhoto.remote(MemoryPhoto this.remote)
    : local = null,
      state = null,
      key = '';

  const EditorPhoto.local(
    ProcessedPhoto this.local, {
    required this.key,
    this.state = PhotoUploadState.pending,
  }) : remote = null;

  final MemoryPhoto? remote;
  final ProcessedPhoto? local;
  final PhotoUploadState? state;

  /// Stable identity of a local photo across rebuilds.
  final String key;

  bool get isLocal => local != null;

  EditorPhoto withState(PhotoUploadState next) =>
      EditorPhoto.local(local!, key: key, state: next);
}

@immutable
class MemoryEditorState {
  const MemoryEditorState({
    required this.draft,
    required this.initial,
    this.memoryId,
    this.photos = const [],
    this.removed = const [],
    this.saving = false,
    this.failure,
    this.saved = false,
  });

  final MemoryDraft draft;

  /// The draft as loaded, to tell whether anything changed.
  final MemoryDraft initial;

  /// Null until the memory exists on the server.
  final String? memoryId;
  final List<EditorPhoto> photos;

  /// Stored photos the person removed; deleted on save.
  final List<MemoryPhoto> removed;
  final bool saving;
  final AppFailure? failure;

  /// The text is saved (photos may still be failing).
  final bool saved;

  bool get dirty =>
      draft != initial || removed.isNotEmpty || photos.any((p) => p.isLocal);

  int get failedCount =>
      photos.where((p) => p.state == PhotoUploadState.failed).length;

  bool get canAddPhotos => photos.length < MemoryRules.photosPerMemory;

  MemoryEditorState copyWith({
    MemoryDraft? draft,
    MemoryDraft? initial,
    String? memoryId,
    List<EditorPhoto>? photos,
    List<MemoryPhoto>? removed,
    bool? saving,
    AppFailure? Function()? failure,
    bool? saved,
  }) => MemoryEditorState(
    draft: draft ?? this.draft,
    initial: initial ?? this.initial,
    memoryId: memoryId ?? this.memoryId,
    photos: photos ?? this.photos,
    removed: removed ?? this.removed,
    saving: saving ?? this.saving,
    failure: failure == null ? this.failure : failure(),
    saved: saved ?? this.saved,
  );
}

/// Editor for a new memory (`null`) or an existing one (its id).
final memoryEditorProvider = AsyncNotifierProvider.autoDispose
    .family<MemoryEditorController, MemoryEditorState, String?>(
      MemoryEditorController.new,
      retry: (_, _) => null,
    );

class MemoryEditorController extends AsyncNotifier<MemoryEditorState> {
  MemoryEditorController(this.memoryId);

  final String? memoryId;
  var _localSeq = 0;

  MemoryRepository get _repo => ref.read(memoryRepositoryProvider);

  @override
  Future<MemoryEditorState> build() async {
    final id = memoryId;
    if (id == null) {
      final now = ref.read(clockProvider)();
      final draft = MemoryDraft(
        title: '',
        happenedOn: DateTime(now.year, now.month, now.day),
      );
      return MemoryEditorState(draft: draft, initial: draft);
    }
    final memory = await _repo.fetch(id);
    final draft = memory.toDraft();
    return MemoryEditorState(
      draft: draft,
      initial: draft,
      memoryId: memory.id,
      photos: [for (final p in memory.photos) EditorPhoto.remote(p)],
    );
  }

  void _set(MemoryEditorState next) {
    if (ref.mounted) state = AsyncData(next);
  }

  void edit(MemoryDraft draft) {
    final s = state.value;
    if (s != null) _set(s.copyWith(draft: draft));
  }

  /// Adds processed photos picked on this device (beyond the per-memory
  /// limit they are dropped).
  void addPhotos(List<ProcessedPhoto> picked) {
    final s = state.value;
    if (s == null) return;
    final room = MemoryRules.photosPerMemory - s.photos.length;
    _set(
      s.copyWith(
        photos: [
          ...s.photos,
          for (final p in picked.take(room))
            EditorPhoto.local(p, key: 'local-${_localSeq++}'),
        ],
      ),
    );
  }

  void removePhoto(EditorPhoto photo) {
    final s = state.value;
    if (s == null || photo.state == PhotoUploadState.uploading) return;
    _set(
      s.copyWith(
        photos: [
          for (final p in s.photos)
            if (!identical(p, photo)) p,
        ],
        removed: [...s.removed, ?photo.remote],
      ),
    );
  }

  /// Saves the text, removes dropped photos, then uploads new ones one by
  /// one. Returns true when everything landed; photos that failed stay in
  /// the editor marked "Yüklenemedi" with a retry, and the memory itself is
  /// saved either way.
  Future<bool> save() async {
    final s = state.value;
    if (s == null || s.saving || !s.draft.isValid) return false;
    // A save outlives a passing loss of listeners (the screen rebuilding or
    // leaving while the photos upload): the memory row and every photo must
    // land, never stop half way.
    final keep = ref.keepAlive();
    try {
      return await _save(s);
    } finally {
      keep.close();
    }
  }

  Future<bool> _save(MemoryEditorState s) async {
    _set(s.copyWith(saving: true, failure: () => null));
    var current = state.value!;
    try {
      var id = current.memoryId;
      if (id == null) {
        final coupleId = (await ref.read(sessionProvider.future))?.couple?.id;
        if (coupleId == null) throw const BackendFailure(BackendCode.notFound);
        id = await _repo.create(current.draft, coupleId: coupleId);
        unawaited(
          ref.read(analyticsProvider).track(AnalyticsEvent.memoryCreated),
        );
      } else if (current.draft != current.initial) {
        await _repo.update(id, current.draft);
      }
      for (final p in current.removed) {
        await _repo.removePhoto(p);
      }
      current = current.copyWith(
        memoryId: id,
        initial: current.draft,
        removed: const [],
        saved: true,
      );
      _set(current);
    } on Object catch (e) {
      _set(
        (state.value ?? s).copyWith(saving: false, failure: () => mapError(e)),
      );
      return false;
    }
    final ok = await _uploadPending();
    _set((state.value ?? current).copyWith(saving: false));
    ref
      ..invalidate(usTimelineProvider)
      ..invalidate(memoriesProvider);
    if (memoryId != null) ref.invalidate(memoryProvider(memoryId!));
    return ok;
  }

  /// Retries every failed photo.
  Future<bool> retryFailed() async {
    final s = state.value;
    if (s == null || s.saving || s.memoryId == null) return false;
    final keep = ref.keepAlive();
    try {
      _set(s.copyWith(saving: true, failure: () => null));
      final ok = await _uploadPending();
      _set((state.value ?? s).copyWith(saving: false));
      ref
        ..invalidate(usTimelineProvider)
        ..invalidate(memoriesProvider);
      return ok;
    } finally {
      keep.close();
    }
  }

  Future<bool> _uploadPending() async {
    var allOk = true;
    final coupleId = (await ref.read(sessionProvider.future))?.couple?.id;
    for (var i = 0; i < (state.value?.photos.length ?? 0); i++) {
      final s = state.value!;
      final photo = s.photos[i];
      if (!photo.isLocal || coupleId == null) continue;
      _set(
        s.copyWith(
          photos: _replace(
            s.photos,
            i,
            photo.withState(PhotoUploadState.uploading),
          ),
        ),
      );
      try {
        final stored = await _repo.addPhoto(
          coupleId: coupleId,
          memoryId: s.memoryId!,
          photo: photo.local!,
          position: i,
        );
        final now = state.value!;
        _set(
          now.copyWith(
            photos: _replace(now.photos, i, EditorPhoto.remote(stored)),
          ),
        );
      } on Object catch (e) {
        allOk = false;
        final now = state.value!;
        _set(
          now.copyWith(
            photos: _replace(
              now.photos,
              i,
              photo.withState(PhotoUploadState.failed),
            ),
            failure: () => mapError(e),
          ),
        );
      }
    }
    return allOk;
  }

  static List<EditorPhoto> _replace(
    List<EditorPhoto> list,
    int i,
    EditorPhoto p,
  ) => [...list]..[i] = p;

  /// Deletes the memory (from the detail screen's confirm).
  Future<void> delete() async {
    final id = state.value?.memoryId ?? memoryId;
    if (id == null) return;
    await _repo.delete(id);
    ref
      ..invalidate(usTimelineProvider)
      ..invalidate(memoriesProvider);
  }
}
