import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/supabase/failure.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/activity_item.dart';

/// Why the daily question is skipped (`question_skips.reason`).
enum SkipReason {
  skip('skip'),
  notForUs('not_for_us');

  const SkipReason(this.wire);
  final String wire;
}

/// One research source behind a question (`evidence_sources`).
class EvidenceSource {
  const EvidenceSource({
    required this.id,
    required this.citation,
    required this.grade,
    required this.shows,
    required this.limits,
    this.url,
  });

  factory EvidenceSource.fromJson(Map<String, Object?> json) => EvidenceSource(
    id: json['id']! as String,
    citation: json['citation']! as String,
    grade: json['grade']! as String,
    shows: LocalizedText.fromJson(json['shows']),
    limits: LocalizedText.fromJson(json['limits']),
    url: json['url'] as String?,
  );

  final String id;
  final String citation;
  final String grade;
  final LocalizedText shows;
  final LocalizedText limits;
  final String? url;
}

/// What "Bu soru neden burada?" shows for an item (`question_context`).
class QuestionContext {
  const QuestionContext({
    this.construct,
    this.followupType,
    this.reviewLevel = 'editorial',
    this.reviewedBy,
    this.evidence = const [],
  });

  factory QuestionContext.fromJson(Map<String, Object?> json) =>
      QuestionContext(
        construct: json['construct'] as String?,
        followupType: json['followup_type'] as String?,
        reviewLevel: (json['review_level'] as String?) ?? 'editorial',
        reviewedBy: json['reviewed_by'] as String?,
        evidence: [
          for (final e in (json['evidence'] as List?) ?? const [])
            EvidenceSource.fromJson((e as Map).cast<String, Object?>()),
        ],
      );

  final String? construct;
  final String? followupType;
  final String reviewLevel;

  /// Set only when a real reviewer signed the item off.
  final String? reviewedBy;
  final List<EvidenceSource> evidence;
}

/// The content trust layer: skipping the daily question and explaining an
/// item. Both go through RPCs that check the couple on the server.
abstract interface class QuestionTrustRepository {
  /// Swaps today's unanswered daily question for the next one, for both
  /// partners. Once a day; `already_answered` after anyone answered.
  Future<void> skipDaily(String itemId, SkipReason reason);

  /// Construct, follow-up, review and evidence for [itemId]; null when the
  /// item has no catalog question (a couple's own question).
  Future<QuestionContext?> context(String itemId);
}

class SupabaseQuestionTrustRepository implements QuestionTrustRepository {
  SupabaseQuestionTrustRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<void> skipDaily(String itemId, SkipReason reason) async {
    try {
      await _client.rpc<Object?>(
        'skip_daily_question',
        params: {'p_item': itemId, 'p_reason': reason.wire},
      );
    } catch (e) {
      throw mapError(e);
    }
  }

  @override
  Future<QuestionContext?> context(String itemId) async {
    try {
      final json = await _client.rpc<Object?>(
        'question_context',
        params: {'p_item': itemId},
      );
      if (json is! Map) return null;
      return QuestionContext.fromJson(json.cast<String, Object?>());
    } catch (e) {
      throw mapError(e);
    }
  }
}

final questionTrustRepositoryProvider = Provider<QuestionTrustRepository>(
  (ref) => SupabaseQuestionTrustRepository(ref.watch(supabaseClientProvider)),
);

/// The context of one item; fetched once per screen.
final questionContextProvider = FutureProvider.autoDispose
    .family<QuestionContext?, String>(
      (ref, itemId) =>
          ref.watch(questionTrustRepositoryProvider).context(itemId),
    );
