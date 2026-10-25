import 'package:flutter/foundation.dart';

/// The caller's push preferences (`notification_prefs`). Defaults match the
/// server's: reminders default on; existing explicit opt-outs remain off.
@immutable
class NotificationPrefs {
  const NotificationPrefs({
    this.enabled = true,
    this.datePlans = true,
    this.dailyQuestion = true,
    this.partnerActivity = true,
    this.milestones = true,
    this.gentleReminder = true,
    this.messages = true,
    this.memories = true,
    this.reactions = true,
    this.reminderHour = defaultReminderHour,
    this.reminderAuto = true,
  });

  /// The hour the daily reminder comes, local time (server default 20:00).
  static const defaultReminderHour = 20;

  /// The choices offered in Settings: morning, noon, early evening, evening.
  static const reminderHours = [9, 13, 18, 20];

  factory NotificationPrefs.fromJson(Map<String, Object?> json) =>
      NotificationPrefs(
        enabled: json['enabled'] != false,
        datePlans: json['date_plans'] != false,
        dailyQuestion: json['daily_question'] != false,
        partnerActivity: json['partner_activity'] != false,
        milestones: json['milestones'] != false,
        gentleReminder: json['gentle_reminder'] != false,
        messages: json['messages'] != false,
        memories: json['memories'] != false,
        reactions: json['reactions'] != false,
        reminderHour: switch (json['reminder_hour']) {
          final int h when h >= 8 && h <= 22 => h,
          _ => defaultReminderHour,
        },
        reminderAuto: json['reminder_auto'] != false,
      );

  final bool enabled;
  final bool datePlans;
  final bool dailyQuestion;
  final bool partnerActivity;
  final bool milestones;
  final bool gentleReminder;
  final bool messages;
  final bool memories;
  final bool reactions;
  final int reminderHour;

  /// 1.0.9: the reminder follows the hour you usually answer (until you
  /// pick an hour yourself).
  final bool reminderAuto;

  Map<String, Object?> toRow() => {
    'enabled': enabled,
    'date_plans': datePlans,
    'daily_question': dailyQuestion,
    'partner_activity': partnerActivity,
    'milestones': milestones,
    'gentle_reminder': gentleReminder,
    'messages': messages,
    'memories': memories,
    'reactions': reactions,
    'reminder_hour': reminderHour,
    'reminder_auto': reminderAuto,
  };

  NotificationPrefs copyWith({
    bool? enabled,
    bool? datePlans,
    bool? dailyQuestion,
    bool? partnerActivity,
    bool? milestones,
    bool? gentleReminder,
    bool? messages,
    bool? memories,
    bool? reactions,
    int? reminderHour,
    bool? reminderAuto,
  }) => NotificationPrefs(
    enabled: enabled ?? this.enabled,
    datePlans: datePlans ?? this.datePlans,
    dailyQuestion: dailyQuestion ?? this.dailyQuestion,
    partnerActivity: partnerActivity ?? this.partnerActivity,
    milestones: milestones ?? this.milestones,
    gentleReminder: gentleReminder ?? this.gentleReminder,
    messages: messages ?? this.messages,
    memories: memories ?? this.memories,
    reactions: reactions ?? this.reactions,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderAuto: reminderAuto ?? this.reminderAuto,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.enabled == enabled &&
      other.datePlans == datePlans &&
      other.dailyQuestion == dailyQuestion &&
      other.partnerActivity == partnerActivity &&
      other.milestones == milestones &&
      other.gentleReminder == gentleReminder &&
      other.messages == messages &&
      other.memories == memories &&
      other.reactions == reactions &&
      other.reminderHour == reminderHour &&
      other.reminderAuto == reminderAuto;

  @override
  int get hashCode => Object.hash(
    enabled,
    datePlans,
    dailyQuestion,
    partnerActivity,
    milestones,
    gentleReminder,
    messages,
    memories,
    reactions,
    reminderHour,
    reminderAuto,
  );
}
