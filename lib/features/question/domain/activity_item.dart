import 'package:flutter/foundation.dart';

import '../../../l10n/locale_registry.dart';

/// Content stored as a map of language tags (`{"tr": "…", "en": "…",
/// "pt-BR": "…"}`). Resolves with the registry's content fallback: the
/// reader's language, then English, then Turkish ([resolveContent]).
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

  String resolve(String languageCode) => resolveContent(values, languageCode);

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
  who,

  /// Put every option in your own order ("Sırala").
  rank;

  static AnswerFormat parse(Object? v) =>
      values.firstWhere((f) => f.name == v, orElse: () => AnswerFormat.text);
}

/// How an item's two answers are put together. An item from before partner
/// guessing was removed may still say `predict` on the wire; like any value
/// this build does not know, it reads as [match].
enum CompareMode {
  match,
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

/// What an item belongs to (`activities.kind`). Unknown values from a newer
/// server read as [daily].
enum ActivityKind {
  daily,
  game,

  /// A guided activity ("Rehberler").
  guide,

  /// A question one partner wrote for both (premium).
  custom;

  static ActivityKind parse(Object? v) =>
      values.firstWhere((k) => k.name == v, orElse: () => ActivityKind.daily);
}

/// How a daily item is framed on Today (`activity_items.presentation`).
/// Null for game, guide and custom items. Unknown values from a newer
/// server read as [question], the classic card.
enum DailyPresentation {
  question('question'),

  /// Days from before partner guessing was removed. Nothing is guessed any
  /// more: they read and answer like [question].
  prediction('prediction'),

  /// Two options, one pick (format binary).
  wouldYouRather('would_you_rather'),

  /// How are you, on a 1–5 scale with labels.
  checkIn('check_in'),

  /// A short memory, written down.
  memoryPrompt('memory_prompt'),

  /// Do this together today; the answer is a short reflection.
  tinyChallenge('tiny_challenge'),

  /// A slower question meant to be talked through.
  conversation('conversation');

  const DailyPresentation(this.wire);

  final String wire;

  /// Null for null (not a daily item); unknown strings read as [question].
  static DailyPresentation? parse(Object? v) {
    if (v == null) return null;
    for (final p in values) {
      if (p.wire == v) return p;
    }
    return question;
  }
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
    required this.prompt,
    required this.options,
    required this.tone,
    required this.status,
    this.packId,
    this.scaleMin,
    this.scaleMax,
    this.day,
    this.position = 0,
    this.presentation,
    this.questionId,
    this.hearts = false,
    this.target,
    this.promptOther,
    this.key,
    this.myNote,
    this.partnerNote,
    this.followUp,
  });

  factory ActivityItem.fromJson(Map<String, Object?> json) {
    final labels = json['scale_labels'];
    final other = json['prompt_other'];
    final follow = json['follow_up'];
    return ActivityItem(
      id: json['id']! as String,
      activityId: (json['activity_id'] as String?) ?? '',
      format: AnswerFormat.parse(json['format']),
      mode: CompareMode.parse(json['mode']),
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
      presentation: DailyPresentation.parse(json['presentation']),
      questionId: json['question_id'] as String?,
      hearts: labels is Map && labels['kind'] == 'hearts',
      target: ItemTarget.parse(json['target']),
      promptOther: other is Map ? LocalizedText.fromJson(other) : null,
      key: AnswerValue.fromJson(json['key']),
      myNote: json['mine_note'] as String?,
      partnerNote: json['partner_note'] as String?,
      followUp: follow is Map ? LocalizedText.fromJson(follow) : null,
      status: ItemStatus.fromJson(json),
    );
  }

  final String id;
  final String activityId;
  final AnswerFormat format;
  final CompareMode mode;
  final LocalizedText prompt;
  final List<ItemOption> options;
  final Tone tone;
  final String? packId;
  final LocalizedText? scaleMin;
  final LocalizedText? scaleMax;
  final DateTime? day;
  final int position;
  final ItemStatus status;

  /// How Today frames a daily item; null for game, guide and custom items.
  final DailyPresentation? presentation;

  /// The catalog question this item shows, when the server sent it. A
  /// skipped daily question swaps it in place; answers carry it so one
  /// written for the old question is not stored under the new one.
  final String? questionId;

  /// A "Kaç Kalp?" statement: 1–5 glass hearts instead of numbers.
  final bool hearts;

  /// Who the item is about (Bizim Quizimiz: an answer one of you gave
  /// before), relative to the viewer; null when it is about both of you.
  final ItemTarget? target;

  /// The wording for the person the item is not about ("…partnerin ne
  /// demişti?").
  final LocalizedText? promptOther;

  /// The right answer, sent only once both have answered (Bizim Quizimiz).
  final AnswerValue? key;

  /// The note you added to your answer (1.0.9), if any.
  final String? myNote;

  /// Your partner's note; the server sends it only once both answered.
  final String? partnerNote;

  /// The conversation line under a revealed item (1.2 Neşter II: every
  /// Hangi Bayrak? card has one); the server sends it only after the reveal.
  final LocalizedText? followUp;

  /// The prompt this viewer should read: their own wording when the item is
  /// about them or about both, the wording about the partner otherwise.
  LocalizedText get promptForMe =>
      target == ItemTarget.partner && promptOther != null
      ? promptOther!
      : prompt;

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
    prompt: prompt,
    options: options,
    tone: tone,
    packId: packId,
    scaleMin: scaleMin,
    scaleMax: scaleMax,
    day: day,
    position: position,
    presentation: presentation,
    questionId: questionId,
    hearts: hearts,
    target: target,
    promptOther: promptOther,
    key: key,
    myNote: myNote,
    partnerNote: partnerNote,
    followUp: followUp,
    status: status,
  );
}

/// Who an item is about, seen from the viewer.
enum ItemTarget {
  me,
  partner;

  static ItemTarget? parse(Object? v) => switch (v) {
    'me' => me,
    'partner' => partner,
    _ => null,
  };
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
    if (json['rank'] is List) {
      return RankAnswer([
        for (final id in json['rank'] as List)
          if (id is String) id,
      ]);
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
  /// 1–5, classic scale and "Kaç Kalp?" hearts alike. 0 exists only in
  /// answers given before 1.0.6 ("Hiç"); it still reads, never sends.
  const ScaleAnswer(this.value) : assert(value >= 0 && value <= 5);

  final int value;

  @override
  Map<String, Object?> toJson() => {'scale': value};

  @override
  bool operator ==(Object other) =>
      other is ScaleAnswer && other.value == value;

  @override
  int get hashCode => value.hashCode;
}

/// Every option of an item once, in the person's order (first = most).
final class RankAnswer extends AnswerValue {
  const RankAnswer(this.order);

  final List<String> order;

  @override
  Map<String, Object?> toJson() => {'rank': order};

  @override
  bool operator ==(Object other) =>
      other is RankAnswer && listEquals(other.order, order);

  @override
  int get hashCode => Object.hashAll(order);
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
    this.updatedAt,
    this.note,
  });

  factory AnswerRecord.fromJson(Map<String, Object?> json) => AnswerRecord(
    itemId: json['item_id']! as String,
    userId: json['user_id']! as String,
    value: AnswerValue.fromJson(json['value']) ?? const TextAnswer(''),
    updatedAt: _date(json['updated_at']),
    note: json['note'] as String?,
  );

  final String itemId;
  final String userId;
  final AnswerValue value;
  final DateTime? updatedAt;

  /// The optional context the answerer added (sealed like the answer: the
  /// partner's row, and so its note, only comes back after the reveal).
  final String? note;
}

enum ReactionKind {
  heart('heart'),
  meToo('me_too'),
  didntKnow('didnt_know'),
  letsTalk('lets_talk'),

  /// "Güldüm": a funny answer deserves more than a heart.
  laugh('laugh');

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
