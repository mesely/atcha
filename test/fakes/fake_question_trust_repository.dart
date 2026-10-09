import 'package:atcha/core/supabase/failure.dart';
import 'package:atcha/features/question/data/question_trust_repository.dart';
import 'package:atcha/features/question/domain/activity_item.dart';

/// In-memory content trust layer: records skips, serves one context.
class FakeQuestionTrustRepository implements QuestionTrustRepository {
  FakeQuestionTrustRepository({QuestionContext? context, this.skipError})
    : contextResult = context ?? sampleContext;

  static final sampleContext = QuestionContext(
    construct: 'capitalization',
    followupType: 'capitalize',
    evidence: [
      EvidenceSource(
        id: 'gable_2004',
        citation:
            'Gable, S. L. ve ark. (2004). What do you do when things go right?',
        grade: 'B',
        shows: LocalizedText.fromJson(const {
          'tr': 'İyi haberi paylaşmak ve coşkuyla karşılanmak ilişki doyumuyla ilişkili.',
        }),
        limits: LocalizedText.fromJson(const {
          'tr': 'Tek bir sorunun etkisini ölçmez.',
        }),
      ),
    ],
  );

  QuestionContext? contextResult;
  BackendCode? skipError;
  final skips = <(String, SkipReason)>[];

  @override
  Future<void> skipDaily(String itemId, SkipReason reason) async {
    final e = skipError;
    if (e != null) throw BackendFailure(e);
    skips.add((itemId, reason));
  }

  @override
  Future<QuestionContext?> context(String itemId) async => contextResult;
}
