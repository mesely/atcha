import 'package:flutter/foundation.dart';

/// The caller's push preferences (`notification_prefs`). Defaults match the
/// server's: reminders default on; existing explicit opt-outs remain off.
@immutable
class NotificationPrefs {
  const NotificationPrefs({
    this.dailyQuestion = true,
    this.partnerActivity = true,
    this.milestones = true,
    this.gentleReminder = true,
    this.messages = true,
    this.memories = true,
    this.reactions = true,
  });

  factory NotificationPrefs.fromJson(Map<String, Object?> json) =>
      NotificationPrefs(
        dailyQuestion: json['daily_question'] != false,
        partnerActivity: json['partner_activity'] != false,
        milestones: json['milestones'] != false,
        gentleReminder: json['gentle_reminder'] != false,
        messages: json['messages'] != false,
        memories: json['memories'] != false,
        reactions: json['reactions'] != false,
      );

  final bool dailyQuestion;
  final bool partnerActivity;
  final bool milestones;
  final bool gentleReminder;
  final bool messages;
  final bool memories;
  final bool reactions;

  Map<String, Object?> toRow() => {
    'daily_question': dailyQuestion,
    'partner_activity': partnerActivity,
    'milestones': milestones,
    'gentle_reminder': gentleReminder,
    'messages': messages,
    'memories': memories,
    'reactions': reactions,
  };

  NotificationPrefs copyWith({
    bool? dailyQuestion,
    bool? partnerActivity,
    bool? milestones,
    bool? gentleReminder,
    bool? messages,
    bool? memories,
    bool? reactions,
  }) => NotificationPrefs(
    dailyQuestion: dailyQuestion ?? this.dailyQuestion,
    partnerActivity: partnerActivity ?? this.partnerActivity,
    milestones: milestones ?? this.milestones,
    gentleReminder: gentleReminder ?? this.gentleReminder,
    messages: messages ?? this.messages,
    memories: memories ?? this.memories,
    reactions: reactions ?? this.reactions,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.dailyQuestion == dailyQuestion &&
      other.partnerActivity == partnerActivity &&
      other.milestones == milestones &&
      other.gentleReminder == gentleReminder &&
      other.messages == messages &&
      other.memories == memories &&
      other.reactions == reactions;

  @override
  int get hashCode => Object.hash(
    dailyQuestion,
    partnerActivity,
    milestones,
    gentleReminder,
    messages,
    memories,
    reactions,
  );
}
