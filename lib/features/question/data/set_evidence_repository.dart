import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../l10n/locale_registry.dart';

/// The research behind a question set (`set_evidence`, migration
/// 20261010002100): one verified article per pack / daily construct.
@immutable
class SetEvidence {
  const SetEvidence({
    required this.setType,
    required this.setId,
    required this.applies,
    required this.citation,
    required this.summary,
    required this.limits,
    this.url,
  });

  factory SetEvidence.fromJson(Map<String, Object?> json) {
    final source = (json['source']! as Map).cast<String, Object?>();
    Map<String, String> text(Object? v) =>
        (v as Map? ?? const {}).map((k, v) => MapEntry('$k', '$v'));
    return SetEvidence(
      setType: json['set_type']! as String,
      setId: json['set_id']! as String,
      applies: text(json['applies']),
      citation: source['citation']! as String,
      summary: text(source['summary']),
      limits: text(source['limits']),
      url: source['url'] as String?,
    );
  }

  final String setType;
  final String setId;
  final Map<String, String> applies;
  final String citation;
  final Map<String, String> summary;
  final Map<String, String> limits;
  final String? url;

  String pick(Map<String, String> m, String lang) => resolveContent(m, lang);
}

abstract interface class SetEvidenceRepository {
  /// Null when the set has no mapped source (custom questions).
  Future<SetEvidence?> forItem(String itemId);
}

class SupabaseSetEvidenceRepository implements SetEvidenceRepository {
  SupabaseSetEvidenceRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<SetEvidence?> forItem(String itemId) async {
    try {
      final json = await _client.rpc<Object?>(
        'set_evidence',
        params: {'p_item': itemId},
      );
      return json is Map
          ? SetEvidence.fromJson(json.cast<String, Object?>())
          : null;
    } catch (e) {
      throw mapError(e);
    }
  }
}

final setEvidenceRepositoryProvider = Provider<SetEvidenceRepository>(
  (ref) => SupabaseSetEvidenceRepository(ref.watch(supabaseClientProvider)),
);

/// Kept per item for the session: the article does not change.
final setEvidenceProvider = FutureProvider.family<SetEvidence?, String>(
  (ref, itemId) => ref.watch(setEvidenceRepositoryProvider).forItem(itemId),
);
