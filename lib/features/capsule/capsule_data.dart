import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../memories/data/memory_repository.dart' show coupleMediaBucket;
import '../memories/data/photo_processor.dart';
import '../session/presentation/session_controller.dart';

/// One capsule as the server shows it before the day: when it opens and
/// whether it has a photo. Never what it says.
@immutable
class CapsuleInfo {
  const CapsuleInfo({
    required this.id,
    required this.opensOn,
    required this.hasPhoto,
    required this.ready,
    required this.daysLeft,
    this.sealed = true,
    this.mine = false,
  });

  factory CapsuleInfo.fromJson(Map<String, Object?> json) => CapsuleInfo(
    id: json['id']! as String,
    opensOn: json['opens_on'] == null
        ? null
        : DateTime.parse(json['opens_on']! as String),
    hasPhoto: json['has_photo'] == true,
    ready: json['ready'] == true,
    daysLeft: (json['days_left'] as num?)?.toInt() ?? 0,
    sealed: json['sealed'] != false,
    mine: json['mine'] == true,
  );

  final String id;
  final DateTime? opensOn;
  final bool hasPhoto;
  final bool ready;
  final int daysLeft;

  /// False for a draft whose photo is still being added.
  final bool sealed;

  /// Yours (in [CapsuleState.sealed], where both of you are listed).
  final bool mine;
}

@immutable
class OpenedCapsule {
  const OpenedCapsule({required this.id, required this.mine});

  final String id;
  final bool mine;
}

@immutable
class CapsuleState {
  const CapsuleState({
    required this.today,
    this.mine,
    this.partner,
    this.sealed = const [],
    this.opened = const [],
    this.openedId,
  });

  factory CapsuleState.fromJson(Map<String, Object?> json) {
    Map<String, Object?>? m(Object? v) =>
        v is Map ? v.cast<String, Object?>() : null;
    final mine = m(json['mine']);
    final partner = m(json['partner']);
    return CapsuleState(
      today: DateTime.parse(json['today']! as String),
      mine: mine == null ? null : CapsuleInfo.fromJson(mine),
      partner: partner == null ? null : CapsuleInfo.fromJson(partner),
      sealed: [
        for (final c in (json['sealed'] as List?) ?? const [])
          if (c is Map) CapsuleInfo.fromJson(c.cast<String, Object?>()),
      ],
      opened: [
        for (final o in (json['opened'] as List?) ?? const [])
          OpenedCapsule(
            id: (o as Map)['id']! as String,
            mine: o['mine'] == true,
          ),
      ],
      openedId: json['opened_id'] as String?,
    );
  }

  final DateTime today;

  /// Your open capsule (a sealed one, or null when you have none).
  final CapsuleInfo? mine;
  final CapsuleInfo? partner;

  /// Every sealed capsule of both of you not opened yet, the soonest first:
  /// who wrote it and when it opens, never what it says.
  final List<CapsuleInfo> sealed;
  final List<OpenedCapsule> opened;

  /// Set right after opening one: the memory it became.
  final String? openedId;

  bool get canWrite => mine == null || !mine!.sealed;
  bool get anyReady => sealed.any((c) => c.ready);
}

/// The server's rules, mirrored for the composer (the server decides).
abstract final class CapsuleRules {
  static const maxChars = 1000;
  static const minDays = 30;
  static const maxDays = 730;
}

abstract interface class CapsuleRepository {
  Future<CapsuleState> state();

  /// Seals [body] until [opensOn]; [photo] is uploaded first when given.
  Future<CapsuleState> seal({
    required String coupleId,
    required String body,
    required DateTime opensOn,
    ProcessedPhoto? photo,
  });

  Future<CapsuleState> delete(String id);

  Future<CapsuleState> open(String id, String memoryTitle);
}

class SupabaseCapsuleRepository implements CapsuleRepository {
  SupabaseCapsuleRepository(this._client);

  final SupabaseClient _client;

  Future<CapsuleState> _rpc(String fn, [Map<String, Object?>? params]) async {
    try {
      final json = await _client
          .rpc<Object?>(fn, params: params)
          .timeout(const Duration(seconds: 25));
      return CapsuleState.fromJson((json! as Map).cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }

  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  @override
  Future<CapsuleState> state() => _rpc('capsule_state');

  @override
  Future<CapsuleState> seal({
    required String coupleId,
    required String body,
    required DateTime opensOn,
    ProcessedPhoto? photo,
  }) async {
    final id = const Uuid().v4();
    String? path;
    if (photo != null) {
      await _rpc('capsule_begin', {'p_id': id});
      path = '$coupleId/$id/${const Uuid().v4().replaceAll('-', '')}.jpg';
      try {
        await _client.storage
            .from(coupleMediaBucket)
            .uploadBinary(
              path,
              photo.bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
      } catch (e) {
        throw mapError(e);
      }
    }
    return _rpc('capsule_seal', {
      'p_id': id,
      'p_body': body,
      'p_opens_on': _date(opensOn),
      'p_photo_path': path,
    });
  }

  @override
  Future<CapsuleState> delete(String id) =>
      _rpc('capsule_delete', {'p_id': id});

  @override
  Future<CapsuleState> open(String id, String memoryTitle) =>
      _rpc('capsule_open', {'p_id': id, 'p_title': memoryTitle});
}

final capsuleRepositoryProvider = Provider<CapsuleRepository>(
  (ref) => SupabaseCapsuleRepository(ref.watch(supabaseClientProvider)),
);

/// The couple's capsules; null until a partner is connected.
final capsuleStateProvider = FutureProvider.autoDispose<CapsuleState?>((
  ref,
) async {
  final couple = ref.watch(sessionProvider.select((s) => s.value?.couple));
  if (couple?.isConnected != true) return null;
  return ref.read(capsuleRepositoryProvider).state();
}, retry: (_, _) => null);

/// The next anniversary of [start] that is at least [CapsuleRules.minDays]
/// days after [today] and within the maximum; null when none fits.
DateTime? nextAnniversary(DateTime? start, DateTime today) {
  if (start == null) return null;
  final from = DateTime(today.year, today.month, today.day);
  final min = from.add(const Duration(days: CapsuleRules.minDays));
  final max = from.add(const Duration(days: CapsuleRules.maxDays));
  for (var y = today.year; y <= today.year + 3; y++) {
    final candidate = DateTime(y, start.month, start.day);
    if (!candidate.isBefore(min) && !candidate.isAfter(max)) return candidate;
  }
  return null;
}

/// The day a capsule opens, said the way a sentence needs it: `14 Şubat’ta`,
/// or `14 Şubat 2027’de` when it is not this year. Month and year suffixes
/// are written out (vowel harmony is never guessed for a name).
String capsuleOpensDay(DateTime opens, DateTime today) {
  const months = [
    ('Ocak', 'Ocak’ta'),
    ('Şubat', 'Şubat’ta'),
    ('Mart', 'Mart’ta'),
    ('Nisan', 'Nisan’da'),
    ('Mayıs', 'Mayıs’ta'),
    ('Haziran', 'Haziran’da'),
    ('Temmuz', 'Temmuz’da'),
    ('Ağustos', 'Ağustos’ta'),
    ('Eylül', 'Eylül’de'),
    ('Ekim', 'Ekim’de'),
    ('Kasım', 'Kasım’da'),
    ('Aralık', 'Aralık’ta'),
  ];
  final (name, at) = months[opens.month - 1];
  if (opens.year == today.year) return '${opens.day} $at';
  // A year is read by its last word: 2026 "altı" → 'da, 2027 "yedi" → 'de.
  const ones = ['', 'de', 'de', 'te', 'te', 'te', 'da', 'de', 'de', 'da'];
  const tens = ['', 'da', 'de', 'da', 'ta', 'de', 'ta', 'te', 'de', 'da'];
  final y = opens.year;
  final suffix = y % 10 != 0
      ? ones[y % 10]
      : y % 100 != 0
      ? tens[(y ~/ 10) % 10]
      : 'de';
  return '${opens.day} $name $y’$suffix';
}
