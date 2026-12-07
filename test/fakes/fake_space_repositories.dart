import 'dart:async';
import 'dart:typed_data';

import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/dates/data/important_dates_repository.dart';
import 'package:atcha/features/dates/domain/important_date.dart';
import 'package:atcha/features/memories/data/memory_repository.dart';
import 'package:atcha/features/memories/data/photo_picker.dart';
import 'package:atcha/features/memories/data/photo_processor.dart';
import 'package:atcha/features/memories/domain/memory.dart';
import 'package:atcha/features/memories/domain/memory_streak.dart';

/// In-memory memories. Photos "upload" into [stored]; [failUploads] makes
/// the next uploads fail (one per entry).
class FakeMemoryRepository implements MemoryRepository {
  FakeMemoryRepository([Map<String, Memory>? memories])
    : memories = memories ?? {};

  final Map<String, Memory> memories;
  final created = <(String, MemoryDraft)>[];
  final updated = <(String, MemoryDraft)>[];
  final deleted = <String>[];
  final uploads = <(String, int)>[];
  final removedPhotos = <String>[];
  final failUploads = <AppFailure>[];
  AppFailure? createFailure;
  var _seq = 0;

  /// When set, [fetch] and [list] wait for it (to hold a loading state).
  Completer<void>? gate;

  /// When set, [list] throws it (the gallery's error state).
  AppFailure? listFailure;

  /// The weekly streak as the server would count it; [create] adds this
  /// week to it, as a new memory does.
  /// By default this week already has one (three weeks in a row).
  MemoryStreak streak = MemoryStreak(
    weeks: 3,
    thisWeek: true,
    weekStart: DateTime(2026, 9, 28),
    recent: const [false, true, false, true, true, true],
  );

  @override
  Future<Memory> fetch(String id) async {
    await gate?.future;
    final m = memories[id];
    if (m == null) throw const BackendFailure(BackendCode.notFound);
    return m;
  }

  @override
  Future<List<Memory>> list({
    required String coupleId,
    DateTime? beforeDate,
    String? beforeId,
  }) async {
    await gate?.future;
    if (listFailure case final f?) throw f;
    final rows =
        memories.values
            .where(
              (m) =>
                  beforeDate == null ||
                  m.happenedOn.isBefore(beforeDate) ||
                  (m.happenedOn == beforeDate && m.id.compareTo(beforeId!) > 0),
            )
            .toList()
          ..sort((a, b) {
            final day = b.happenedOn.compareTo(a.happenedOn);
            return day == 0 ? a.id.compareTo(b.id) : day;
          });
    return rows.take(SupabaseMemoryRepository.listLimit).toList();
  }

  @override
  Future<String> create(MemoryDraft draft, {required String coupleId}) async {
    final f = createFailure;
    if (f != null) throw f;
    final id = 'm-${_seq++}';
    created.add((coupleId, draft));
    if (!streak.thisWeek) {
      streak = MemoryStreak(
        weeks: streak.weeks + 1,
        thisWeek: true,
        weekStart: streak.weekStart,
        recent: [...streak.recent.take(streak.recent.length - 1), true],
      );
    }
    memories[id] = Memory(
      id: id,
      title: draft.title.trim(),
      happenedOn: draft.happenedOn,
      category: draft.category,
      photos: const [],
    );
    return id;
  }

  @override
  Future<void> update(String id, MemoryDraft draft) async =>
      updated.add((id, draft));

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    memories.remove(id);
  }

  @override
  Future<MemoryPhoto> addPhoto({
    required String coupleId,
    required String memoryId,
    required ProcessedPhoto photo,
    required int position,
  }) async {
    uploads.add((memoryId, position));
    if (failUploads.isNotEmpty) throw failUploads.removeAt(0);
    return MemoryPhoto(
      id: 'p-${_seq++}',
      storagePath: '$coupleId/$memoryId/photo$position.jpg',
      width: photo.width,
      height: photo.height,
      position: position,
    );
  }

  @override
  Future<void> removePhoto(MemoryPhoto photo) async =>
      removedPhotos.add(photo.id);

  @override
  Future<MemoryStreak> weekStreak() async => streak;

  /// Never resolves to a real image in tests: tiles show their placeholder.
  @override
  Future<String> signedUrl(String storagePath) async =>
      throw const OfflineFailure();
}

class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker([this.next = const []]);

  List<Uint8List> next;
  bool denied = false;

  @override
  Future<List<Uint8List>> pick({required int limit}) async {
    if (denied) throw const PhotoPermissionDenied();
    return next.take(limit).toList();
  }
}

/// Returns a fixed processed photo for anything, or refuses.
class FakePhotoProcessor implements PhotoProcessor {
  PhotoProblem? problem;

  @override
  Future<ProcessedPhoto> process(Uint8List original) async {
    final p = problem;
    if (p != null) throw PhotoProcessingException(p);
    return ProcessedPhoto(bytes: original, width: 1600, height: 1200);
  }
}

class FakeImportantDatesRepository implements ImportantDatesRepository {
  FakeImportantDatesRepository([List<ImportantDate>? dates])
    : dates = dates ?? [];

  final List<ImportantDate> dates;
  final created = <ImportantDateDraft>[];
  final deleted = <String>[];

  /// When set, [fetch] waits for it (loading state) / throws it (error).
  Completer<void>? gate;
  AppFailure? fetchFailure;

  @override
  Future<List<ImportantDate>> fetch() async {
    await gate?.future;
    if (fetchFailure case final f?) throw f;
    return List.of(dates);
  }

  @override
  Future<void> create(
    ImportantDateDraft draft, {
    required String coupleId,
  }) async {
    created.add(draft);
    dates.add(
      ImportantDate(
        id: 'd-${dates.length}',
        title: draft.title.trim(),
        date: draft.date,
        kind: draft.kind,
        recurring: draft.recurring,
      ),
    );
  }

  @override
  Future<void> update(String id, ImportantDateDraft draft) async {}

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    dates.removeWhere((d) => d.id == id);
  }
}
