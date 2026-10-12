import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/realtime/couple_pulse.dart';
import '../../core/supabase/failure.dart';
import '../../core/supabase/supabase_providers.dart';
import '../session/presentation/session_controller.dart';

/// Relationship stages of 1.0.5. The 1.0.3 values (`building`,
/// `transition`) still read, but are no longer offered.
const relationshipStages = [
  'discovering',
  'established',
  'committed',
  'long_distance',
];

/// What the couple chose about themselves (`couple_context`): a nickname,
/// a cover photo from their memories, both people's stages, and access.
@immutable
class CoupleContext {
  const CoupleContext({
    this.nickname,
    this.coverPath,
    this.coverMedia,
    this.stages = const [],
    this.access,
    this.previewExpiresAt,
  });

  factory CoupleContext.fromJson(Map<String, Object?> json) => CoupleContext(
    nickname: json['nickname'] as String?,
    coverPath: json['cover_path'] as String?,
    coverMedia: json['cover_media'] as String?,
    stages: [
      for (final s in (json['stages'] as List?) ?? const [])
        if (s is String) s,
    ],
    access: json['access'] as String?,
    previewExpiresAt: DateTime.tryParse('${json['preview_expires_at']}'),
  );

  final String? nickname;
  final String? coverPath;
  final String? coverMedia;

  /// Both people's chosen stages (order not meaningful).
  final List<String> stages;

  /// `paid`, `preview`, `free` or `solo`.
  final String? access;
  final DateTime? previewExpiresAt;

  bool get longDistance => stages.contains('long_distance');
  bool get committed => stages.contains('committed');
  bool get newCouple => stages.contains('discovering');

  /// The 72-hour Atcha+ preview is running.
  bool get inPreview => access == 'preview';
}

final coupleContextProvider = FutureProvider<CoupleContext>((ref) async {
  ref
    ..watch(sessionProvider.select((s) => s.value?.couple?.id))
    ..watch(pulseProvider(PulseTopic.access));
  try {
    final json = await ref
        .read(supabaseClientProvider)
        .rpc<Object?>('couple_context')
        .timeout(const Duration(seconds: 20));
    return json is Map
        ? CoupleContext.fromJson(json.cast<String, Object?>())
        : const CoupleContext();
  } catch (e) {
    throw mapError(e);
  }
}, retry: (_, _) => null);
