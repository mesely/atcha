import 'package:flutter/foundation.dart';

import '../../play/domain/game_session.dart';
import '../../question/domain/activity_item.dart';

/// Editorial grouping of guides (`guide_category`). Unknown values from a
/// newer server read as [conversation].
enum GuideCategory {
  conversation,
  appreciation,
  communication,
  trust,
  repair,
  ritual;

  static GuideCategory parse(Object? v) => values.firstWhere(
    (c) => c.name == v,
    orElse: () => GuideCategory.conversation,
  );
}

/// One step of a guide. [position] is the step's index in the guide; answer
/// steps of a started guide also carry the id of the item both partners
/// answer.
@immutable
sealed class GuideStep {
  const GuideStep({required this.position, this.title});

  /// Parses a step; null for step kinds this build does not know yet, so a
  /// newer catalog never breaks a guide.
  static GuideStep? fromJson(
    Map<String, Object?> json, {
    int? fallbackPosition,
  }) {
    final position =
        (json['position'] as num?)?.toInt() ?? fallbackPosition ?? 0;
    final title = json['title'] is Map
        ? LocalizedText.fromJson(json['title'])
        : null;
    switch (json['kind']) {
      case 'read':
        return ReadStep(
          position: position,
          title: title,
          body: LocalizedText.fromJson(json['body']),
        );
      case 'together':
        final seconds = (json['timer_seconds'] as num?)?.toInt();
        return TogetherStep(
          position: position,
          title: title,
          body: LocalizedText.fromJson(json['body']),
          timer: seconds == null ? null : Duration(seconds: seconds),
        );
      case 'answer':
        final labels = json['scale_labels'];
        return AnswerStep(
          position: position,
          title: title,
          prompt: LocalizedText.fromJson(json['prompt']),
          format: AnswerFormat.parse(json['format']),
          options: [
            for (final o in (json['options'] as List?) ?? const [])
              ItemOption.fromJson((o as Map).cast<String, Object?>()),
          ],
          scaleMin: labels is Map
              ? LocalizedText.fromJson(labels['min'])
              : null,
          scaleMax: labels is Map
              ? LocalizedText.fromJson(labels['max'])
              : null,
          itemId: json['item_id'] as String?,
        );
    }
    return null;
  }

  final int position;
  final LocalizedText? title;
}

/// A short editorial text.
final class ReadStep extends GuideStep {
  const ReadStep({required super.position, required this.body, super.title});

  final LocalizedText body;
}

/// Do or say this together; nothing is stored. [timer] is a suggested
/// duration for a timed exercise.
final class TogetherStep extends GuideStep {
  const TogetherStep({
    required super.position,
    required this.body,
    super.title,
    this.timer,
  });

  final LocalizedText body;
  final Duration? timer;
}

/// A private answer, revealed when both partners answered.
final class AnswerStep extends GuideStep {
  const AnswerStep({
    required super.position,
    required this.prompt,
    required this.format,
    super.title,
    this.options = const [],
    this.scaleMin,
    this.scaleMax,
    this.itemId,
  });

  final LocalizedText prompt;
  final AnswerFormat format;
  final List<ItemOption> options;
  final LocalizedText? scaleMin;
  final LocalizedText? scaleMax;

  /// The activity item of a started guide; null in the catalog.
  final String? itemId;
}

List<GuideStep> _steps(Object? json) {
  final out = <GuideStep>[];
  final list = json is List ? json : const [];
  for (final (i, raw) in list.indexed) {
    if (raw is! Map) continue;
    final step = GuideStep.fromJson(
      raw.cast<String, Object?>(),
      fallbackPosition: i,
    );
    if (step != null) out.add(step);
  }
  return out;
}

/// A guide as the catalog lists it (`guide_catalog`): metadata and counts,
/// never the steps. [intro] is the public teaser.
@immutable
class GuideSummary {
  const GuideSummary({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.minutes,
    required this.tone,
    required this.isPremium,
    required this.locked,
    required this.art,
    required this.stepCount,
    required this.answerCount,
    this.packId,
    this.activeSessionId,
    this.completedCount = 0,
  });

  factory GuideSummary.fromJson(Map<String, Object?> json) => GuideSummary(
    id: json['id']! as String,
    packId: json['pack_id'] as String?,
    category: GuideCategory.parse(json['category']),
    title: LocalizedText.fromJson(json['title']),
    subtitle: LocalizedText.fromJson(json['subtitle']),
    intro: LocalizedText.fromJson(json['intro']),
    minutes: (json['minutes'] as num?)?.toInt() ?? 0,
    tone: Tone.parse(json['tone']),
    isPremium: json['is_premium'] == true,
    locked: json['locked'] == true,
    art: (json['art'] as String?) ?? '',
    stepCount: (json['step_count'] as num?)?.toInt() ?? 0,
    answerCount: (json['answer_count'] as num?)?.toInt() ?? 0,
    activeSessionId: json['active_session'] as String?,
    completedCount: (json['completed_count'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String? packId;
  final GuideCategory category;
  final LocalizedText title;
  final LocalizedText subtitle;
  final LocalizedText intro;

  /// Approximate duration.
  final int minutes;
  final Tone tone;
  final bool isPremium;

  /// Premium guide for a free couple: shown, not openable.
  final bool locked;

  /// A key from the shared art vocabulary.
  final String art;
  final int stepCount;
  final int answerCount;

  /// The couple's latest unfinished session of this guide, to continue.
  final String? activeSessionId;
  final int completedCount;
}

/// What the Guides screen can offer this couple.
@immutable
class GuideCatalog {
  const GuideCatalog({required this.isPremium, required this.guides});

  factory GuideCatalog.fromJson(Map<String, Object?> json) => GuideCatalog(
    isPremium: json['is_premium'] == true,
    guides: [
      for (final g in (json['guides'] as List?) ?? const [])
        GuideSummary.fromJson((g as Map).cast<String, Object?>()),
    ],
  );

  static const empty = GuideCatalog(isPremium: false, guides: []);

  final bool isPremium;
  final List<GuideSummary> guides;

  GuideSummary? guide(String id) {
    for (final g in guides) {
      if (g.id == id) return g;
    }
    return null;
  }

  List<GuideSummary> inCategory(GuideCategory category) => [
    for (final g in guides)
      if (g.category == category) g,
  ];

  List<GuideSummary> forPack(String packId) => [
    for (final g in guides)
      if (g.packId == packId) g,
  ];
}

/// A guide with its steps (`get_guide`), for a couple allowed to open it.
@immutable
class Guide {
  const Guide({
    required this.id,
    required this.category,
    required this.title,
    required this.subtitle,
    required this.intro,
    required this.minutes,
    required this.tone,
    required this.isPremium,
    required this.art,
    required this.steps,
    this.packId,
  });

  factory Guide.fromJson(Map<String, Object?> json) => Guide(
    id: json['id']! as String,
    packId: json['pack_id'] as String?,
    category: GuideCategory.parse(json['category']),
    title: LocalizedText.fromJson(json['title']),
    subtitle: LocalizedText.fromJson(json['subtitle']),
    intro: LocalizedText.fromJson(json['intro']),
    minutes: (json['minutes'] as num?)?.toInt() ?? 0,
    tone: Tone.parse(json['tone']),
    isPremium: json['is_premium'] == true,
    art: (json['art'] as String?) ?? '',
    steps: _steps(json['steps']),
  );

  final String id;
  final String? packId;
  final GuideCategory category;
  final LocalizedText title;
  final LocalizedText subtitle;
  final LocalizedText intro;
  final int minutes;
  final Tone tone;
  final bool isPremium;
  final String art;
  final List<GuideStep> steps;
}

/// A started guide (`get_session` of a guide activity): the steps as they
/// were when it started (a snapshot, readable even if premium lapsed later)
/// and the answer items with their status and outcomes.
@immutable
class GuideSession {
  const GuideSession({
    required this.session,
    required this.guideId,
    required this.steps,
    this.title = const LocalizedText({}),
    this.subtitle = const LocalizedText({}),
    this.category = GuideCategory.conversation,
    this.minutes = 0,
    this.tone = Tone.light,
    this.art = '',
  });

  factory GuideSession.fromJson(Map<String, Object?> json) {
    final guide = (json['guide'] as Map?)?.cast<String, Object?>() ?? const {};
    return GuideSession(
      session: GameSession.fromJson(json),
      guideId: (json['guide_id'] as String?) ?? (guide['id'] as String?) ?? '',
      steps: _steps(json['steps']),
      title: LocalizedText.fromJson(guide['title']),
      subtitle: LocalizedText.fromJson(guide['subtitle']),
      category: GuideCategory.parse(guide['category']),
      minutes: (guide['minutes'] as num?)?.toInt() ?? 0,
      tone: Tone.parse(guide['tone']),
      art: (guide['art'] as String?) ?? '',
    );
  }

  /// Items, statuses and outcomes, exactly like a game round (so
  /// [sessionPhase] and [nextItem] apply unchanged).
  final GameSession session;
  final String guideId;
  final List<GuideStep> steps;
  final LocalizedText title;
  final LocalizedText subtitle;
  final GuideCategory category;
  final int minutes;
  final Tone tone;
  final String art;

  String get id => session.id;

  bool get completed => session.completedAt != null;

  /// The item an answer step stands for, with its live status.
  ActivityItem? itemFor(AnswerStep step) {
    for (final i in session.items) {
      if (i.id == step.itemId ||
          (step.itemId == null && i.position == step.position)) {
        return i;
      }
    }
    return null;
  }
}

/// A row of `list_sessions(p_kind: 'guide')`.
@immutable
class GuideSessionSummary {
  const GuideSessionSummary({
    required this.id,
    required this.guideId,
    required this.total,
    required this.myAnswered,
    required this.partnerAnswered,
    required this.createdAt,
    this.lastMeaningfulAt,
    this.partnerActionAt,
    this.title = const LocalizedText({}),
    this.art = '',
    this.category = GuideCategory.conversation,
    this.minutes = 0,
    this.completedAt,
    this.createdByMe = false,
  });

  factory GuideSessionSummary.fromJson(Map<String, Object?> json) {
    final guide = (json['guide'] as Map?)?.cast<String, Object?>() ?? const {};
    return GuideSessionSummary(
      id: json['id']! as String,
      guideId: (json['guide_id'] as String?) ?? '',
      title: LocalizedText.fromJson(guide['title']),
      art: (guide['art'] as String?) ?? '',
      category: GuideCategory.parse(guide['category']),
      minutes: (guide['minutes'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      myAnswered: (json['my_answered'] as num?)?.toInt() ?? 0,
      partnerAnswered: (json['partner_answered'] as num?)?.toInt() ?? 0,
      createdAt: _date(json['created_at']) ?? DateTime.now(),
      lastMeaningfulAt: _date(json['last_meaningful_activity_at']),
      partnerActionAt: _date(json['latest_partner_action_at']),
      completedAt: _date(json['completed_at']),
      createdByMe: json['created_by_me'] == true,
    );
  }

  final String id;
  final String guideId;
  final LocalizedText title;
  final String art;
  final GuideCategory category;
  final int minutes;
  final int total;
  final int myAnswered;
  final int partnerAnswered;
  final DateTime createdAt;
  final DateTime? lastMeaningfulAt;
  final DateTime? partnerActionAt;
  final DateTime? completedAt;
  final bool createdByMe;

  bool get completed => completedAt != null;

  bool get yourTurn => !completed && myAnswered < total;
}

/// Where a couple is in a journey it has begun: the answers you gave of the
/// ones asked ([total]), and your partner's. The "where are we" of a journey's
/// card: shown only while a session is open.
@immutable
class JourneyProgress {
  const JourneyProgress({
    required this.done,
    required this.total,
    this.partnerDone = 0,
  });

  /// The progress of an open session.
  factory JourneyProgress.of(GuideSessionSummary s) => JourneyProgress(
    done: s.myAnswered,
    total: s.total,
    partnerDone: s.partnerAnswered,
  );

  /// Questions you have answered.
  final int done;

  /// Questions the journey asks.
  final int total;

  /// Questions your partner has answered.
  final int partnerDone;

  /// Whether the counts mean anything (a session that reports no total
  /// shows only "Devam ediyor").
  bool get known => total > 0;

  /// 0..1, your share.
  double get value => known ? (done / total).clamp(0.0, 1.0) : 0;

  @override
  bool operator ==(Object other) =>
      other is JourneyProgress &&
      other.done == done &&
      other.total == total &&
      other.partnerDone == partnerDone;

  @override
  int get hashCode => Object.hash(done, total, partnerDone);
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
