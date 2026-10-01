import 'package:flutter/foundation.dart';

/// Content stored as `{"tr": "…", "en": "…"}`. Falls back to Turkish, the
/// source language, then to any available translation.
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Object? json) {
    if (json is Map) {
      return LocalizedText({
        for (final e in json.entries)
          if (e.value is String) e.key.toString(): e.value as String,
      });
    }
    return const LocalizedText({});
  }

  final Map<String, String> values;

  String resolve(String languageCode) =>
      values[languageCode] ??
      values['tr'] ??
      (values.isEmpty ? '' : values.values.first);

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && mapEquals(other.values, values);

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

enum AnswerFormat {
  text,
  choice,
  binary,
  scale,
  who;

  static AnswerFormat parse(Object? v) =>
      values.firstWhere((f) => f.name == v, orElse: () => AnswerFormat.text);
}

enum CompareMode {
  match,
  predict,
  who;

  static CompareMode parse(Object? v) =>
      values.firstWhere((m) => m.name == v, orElse: () => CompareMode.match);
}

/// Register label shown before content (HAFİF / DERİN / FLÖRTÖZ).
enum Tone {
  light,
  deep,
  flirty;

  static Tone parse(Object? v) =>
      values.firstWhere((t) => t.name == v, orElse: () => Tone.light);
}

@immutable
class ItemOption {
  const ItemOption({required this.id, required this.label});

  factory ItemOption.fromJson(Map<String, Object?> json) => ItemOption(
    id: json['id']! as String,
    label: LocalizedText.fromJson(json['label']),
  );

  final String id;
  final LocalizedText label;
}

/// What the caller knows about an item's progress. Booleans only: the
/// server never sends partner content through status.
@immutable
class ItemStatus {
  const ItemStatus({
    required this.myAnswered,
    required this.partnerAnswered,
    required this.revealed,
    required this.myOpened,
    required this.partnerOpened,
    this.revealedAt,
  });

  factory ItemStatus.fromJson(Map<String, Object?> json) => ItemStatus(
    myAnswered: json['my_answered'] == true,
    partnerAnswered: json['partner_answered'] == true,
    revealed: json['revealed'] == true,
    myOpened: json['my_opened'] == true,
    partnerOpened: json['partner_opened'] == true,
    revealedAt: _date(json['revealed_at']),
  );

  static const empty = ItemStatus(
    myAnswered: false,
    partnerAnswered: false,
    revealed: false,
    myOpened: false,
    partnerOpened: false,
  );

  final bool myAnswered;
  final bool partnerAnswered;
  final bool revealed;
  final bool myOpened;
  final bool partnerOpened;
  final DateTime? revealedAt;

  ItemStatus copyWith({
    bool? myAnswered,
    bool? partnerAnswered,
    bool? revealed,
    bool? myOpened,
  }) => ItemStatus(
    myAnswered: myAnswered ?? this.myAnswered,
    partnerAnswered: partnerAnswered ?? this.partnerAnswered,
    revealed: revealed ?? this.revealed,
    myOpened: myOpened ?? this.myOpened,
    partnerOpened: partnerOpened,
    revealedAt: revealedAt,
  );

  /// Both partners have answered: the server will return both rows.
  bool get bothAnswered => myAnswered && partnerAnswered;

  @override
  bool operator ==(Object other) =>
      other is ItemStatus &&
      other.myAnswered == myAnswered &&
      other.partnerAnswered == partnerAnswered &&
      other.revealed == revealed &&
      other.myOpened == myOpened &&
      other.partnerOpened == partnerOpened &&
      other.revealedAt == revealedAt;

  @override
  int get hashCode => Object.hash(
    myAnswered,
    partnerAnswered,
    revealed,
    myOpened,
    partnerOpened,
    revealedAt,
  );
}

/// One prompt both partners answer: a daily question or a game round.
/// Shared by Today, Play and the Us timeline.
@immutable
class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.activityId,
    required this.format,
    required this.mode,
    required this.allowPrediction,
    required this.prompt,
    required this.options,
    required this.tone,
    required this.status,
    this.packId,
    this.scaleMin,
    this.scaleMax,
    this.day,
    this.position = 0,
  });

  factory ActivityItem.fromJson(Map<String, Object?> json) {
    final labels = json['scale_labels'];
    return ActivityItem(
      id: json['id']! as String,
      activityId: (json['activity_id'] as String?) ?? '',
      format: AnswerFormat.parse(json['format']),
      mode: CompareMode.parse(json['mode']),
      allowPrediction: json['allow_prediction'] == true,
      prompt: LocalizedText.fromJson(json['prompt']),
      options: [
        for (final o in (json['options'] as List?) ?? const [])
          ItemOption.fromJson((o as Map).cast<String, Object?>()),
      ],
      tone: Tone.parse(json['tone']),
      packId: json['pack_id'] as String?,
      scaleMin: labels is Map ? LocalizedText.fromJson(labels['min']) : null,
      scaleMax: labels is Map ? LocalizedText.fromJson(labels['max']) : null,
      day: _date(json['day']),
      position: (json['position'] as num?)?.toInt() ?? 0,
      status: ItemStatus.fromJson(json),
    );
  }

  final String id;
  final String activityId;
  final AnswerFormat format;
  final CompareMode mode;
  final bool allowPrediction;
  final LocalizedText prompt;
  final List<ItemOption> options;
  final Tone tone;
  final String? packId;
  final LocalizedText? scaleMin;
  final LocalizedText? scaleMax;
  final DateTime? day;
  final int position;
  final ItemStatus status;

  ItemOption? option(String id) {
    for (final o in options) {
      if (o.id == id) return o;
    }
    return null;
  }

  ActivityItem withStatus(ItemStatus status) => ActivityItem(
    id: id,
    activityId: activityId,
    format: format,
    mode: mode,
    allowPrediction: allowPrediction,
    prompt: prompt,
    options: options,
    tone: tone,
    packId: packId,
    scaleMin: scaleMin,
    scaleMax: scaleMax,
    day: day,
    position: position,
    status: status,
  );
}

/// A single answer value, exactly as `submit_answer` expects it.
@immutable
sealed class AnswerValue {
  const AnswerValue();

  static AnswerValue? fromJson(Object? json) {
    if (json is! Map) return null;
    if (json['text'] is String) return TextAnswer(json['text'] as String);
    if (json['choice'] is String) return ChoiceAnswer(json['choice'] as String);
    if (json['scale'] is num) {
      return ScaleAnswer((json['scale'] as num).toInt());
    }
    if (json['who'] == 'me') return const WhoAnswer(WhoPick.me);
    if (json['who'] == 'partner') return const WhoAnswer(WhoPick.partner);
    return null;
  }

  Map<String, Object?> toJson();
}

final class TextAnswer extends AnswerValue {
  const TextAnswer(this.text);

  final String text;

  @override
  Map<String, Object?> toJson() => {'text': text};

  @override
  bool operator ==(Object other) => other is TextAnswer && other.text == text;

  @override
  int get hashCode => text.hashCode;
}

final class ChoiceAnswer extends AnswerValue {
  const ChoiceAnswer(this.optionId);

  final String optionId;

  @override
  Map<String, Object?> toJson() => {'choice': optionId};

  @override
  bool operator ==(Object other) =>
      other is ChoiceAnswer && other.optionId == optionId;

  @override
  int get hashCode => optionId.hashCode;
}

final class ScaleAnswer extends AnswerValue {
  const ScaleAnswer(this.value) : assert(value >= 1 && value <= 5);

  final int value;

  @override
  Map<String, Object?> toJson() => {'scale': value};

  @override
  bool operator ==(Object other) =>
      other is ScaleAnswer && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

enum WhoPick { me, partner }

final class WhoAnswer extends AnswerValue {
  const WhoAnswer(this.pick);

  final WhoPick pick;

  @override
  Map<String, Object?> toJson() => {'who': pick.name};

  @override
  bool operator ==(Object other) => other is WhoAnswer && other.pick == pick;

  @override
  int get hashCode => pick.hashCode;
}

/// A row of `answers`. RLS returns the partner's row only after reveal.
@immutable
class AnswerRecord {
  const AnswerRecord({
    required this.itemId,
    required this.userId,
    required this.value,
    this.prediction,
    this.updatedAt,
  });

  factory AnswerRecord.fromJson(Map<String, Object?> json) => AnswerRecord(
    itemId: json['item_id']! as String,
    userId: json['user_id']! as String,
    value: AnswerValue.fromJson(json['value']) ?? const TextAnswer(''),
    prediction: AnswerValue.fromJson(json['prediction']),
    updatedAt: _date(json['updated_at']),
  );

  final String itemId;
  final String userId;
  final AnswerValue value;
  final AnswerValue? prediction;
  final DateTime? updatedAt;
}

enum ReactionKind {
  heart('heart'),
  meToo('me_too'),
  didntKnow('didnt_know'),
  letsTalk('lets_talk');

  const ReactionKind(this.wire);

  final String wire;

  static ReactionKind? parse(Object? v) {
    for (final k in values) {
      if (k.wire == v) return k;
    }
    return null;
  }
}

/// A row of `reactions` (readable only after reveal).
@immutable
class ReactionRecord {
  const ReactionRecord({
    required this.itemId,
    required this.userId,
    this.kind,
    this.note,
  });

  factory ReactionRecord.fromJson(Map<String, Object?> json) => ReactionRecord(
    itemId: json['item_id']! as String,
    userId: json['user_id']! as String,
    kind: ReactionKind.parse(json['kind']),
    note: json['note'] as String?,
  );

  final String itemId;
  final String userId;
  final ReactionKind? kind;
  final String? note;
}

DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
