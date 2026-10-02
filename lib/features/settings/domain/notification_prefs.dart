import 'package:flutter/foundation.dart';

/// The caller's push preferences (`notification_prefs`). Defaults match the
/// server's: everything on except the gentle reminder, which is opt-in.
@immutable
class NotificationPrefs {
  const NotificationPrefs({
    this.dailyQuestion = true,
    this.partnerActivity = true,
    this.milestones = true,
    this.gentleReminder = false,
  });

  factory NotificationPrefs.fromJson(Map<String, Object?> json) =>
      NotificationPrefs(
        dailyQuestion: json['daily_question'] != false,
        partnerActivity: json['partner_activity'] != false,
        milestones: json['milestones'] != false,
        gentleReminder: json['gentle_reminder'] == true,
      );

  final bool dailyQuestion;
  final bool partnerActivity;
  final bool milestones;
  final bool gentleReminder;

  Map<String, Object?> toRow() => {
    'daily_question': dailyQuestion,
    'partner_activity': partnerActivity,
    'milestones': milestones,
    'gentle_reminder': gentleReminder,
  };

  NotificationPrefs copyWith({
    bool? dailyQuestion,
    bool? partnerActivity,
    bool? milestones,
    bool? gentleReminder,
  }) => NotificationPrefs(
    dailyQuestion: dailyQuestion ?? this.dailyQuestion,
    partnerActivity: partnerActivity ?? this.partnerActivity,
    milestones: milestones ?? this.milestones,
    gentleReminder: gentleReminder ?? this.gentleReminder,
  );

  @override
  bool operator ==(Object other) =>
      other is NotificationPrefs &&
      other.dailyQuestion == dailyQuestion &&
      other.partnerActivity == partnerActivity &&
      other.milestones == milestones &&
      other.gentleReminder == gentleReminder;

  @override
  int get hashCode =>
      Object.hash(dailyQuestion, partnerActivity, milestones, gentleReminder);
}
