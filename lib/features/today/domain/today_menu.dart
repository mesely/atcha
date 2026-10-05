import 'package:flutter/foundation.dart';

import '../../guides/domain/guide.dart';
import '../../question/domain/activity_item.dart';

/// Today's menu beside the daily question (`get_today_menu`): one pick per
/// game family and one optional guide. The server chooses both, once per
/// couple and day, so the two of you always see the same menu.
@immutable
class TodayMenu {
  const TodayMenu({
    required this.isPremium,
    required this.partnerRequired,
    required this.picks,
    this.day,
    this.guide,
  });

  factory TodayMenu.fromJson(Map<String, Object?> json) => TodayMenu(
    day: DateTime.tryParse(json['day'] as String? ?? ''),
    isPremium: json['is_premium'] == true,
    partnerRequired: json['partner_required'] == true,
    picks: [
      for (final g in (json['games'] as List?) ?? const [])
        DailyPick.fromJson((g as Map).cast<String, Object?>()),
    ],
    guide: json['guide'] is Map
        ? DailyGuide.fromJson((json['guide'] as Map).cast<String, Object?>())
        : null,
  );

  final DateTime? day;
  final bool isPremium;

  /// A solo space: the families show, the picks wait for the partner.
  final bool partnerRequired;
  final List<DailyPick> picks;
  final DailyGuide? guide;
}

/// One family's question for today: a one-item round, answered and revealed
/// like any other.
@immutable
class DailyPick {
  const DailyPick({
    required this.gameTypeId,
    required this.title,
    required this.subtitle,
    required this.mode,
    this.activityId,
    this.packTitle,
    this.packTone,
    this.item,
  });

  factory DailyPick.fromJson(Map<String, Object?> json) {
    final pack = (json['pack'] as Map?)?.cast<String, Object?>();
    final item = (json['item'] as Map?)?.cast<String, Object?>();
    return DailyPick(
      gameTypeId: json['game_type_id']! as String,
      title: LocalizedText.fromJson(json['title']),
      subtitle: LocalizedText.fromJson(json['subtitle']),
      mode: json['mode'] as String? ?? 'reveal',
      activityId: json['activity_id'] as String?,
      packTitle: pack == null ? null : LocalizedText.fromJson(pack['title']),
      packTone: pack == null ? null : Tone.parse(pack['tone']),
      item: item == null ? null : ActivityItem.fromJson(item),
    );
  }

  final String gameTypeId;
  final LocalizedText title;

  /// The family's one-line promise.
  final LocalizedText subtitle;
  final String mode;
  final String? activityId;
  final LocalizedText? packTitle;
  final Tone? packTone;
  final ActivityItem? item;

  DailyPickState get state {
    final s = item?.status;
    if (activityId == null || s == null) return DailyPickState.needsPartner;
    if (s.revealed) return DailyPickState.revealed;
    if (s.myAnswered) return DailyPickState.waitingForPartner;
    if (s.partnerAnswered) return DailyPickState.partnerWaiting;
    return DailyPickState.yourTurn;
  }
}

enum DailyPickState {
  yourTurn,

  /// Your partner answered; it opens when you do.
  partnerWaiting,
  waitingForPartner,
  revealed,
  needsPartner,
}

/// Today's guide: an invitation, never a task.
@immutable
class DailyGuide {
  const DailyGuide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.minutes,
    required this.art,
    this.activeSessionId,
  });

  factory DailyGuide.fromJson(Map<String, Object?> json) => DailyGuide(
    id: json['id']! as String,
    title: LocalizedText.fromJson(json['title']),
    subtitle: LocalizedText.fromJson(json['subtitle']),
    category: GuideCategory.parse(json['category']),
    minutes: (json['minutes'] as num?)?.toInt() ?? 10,
    art: json['art'] as String? ?? '',
    activeSessionId: json['active_session'] as String?,
  );

  final String id;
  final LocalizedText title;
  final LocalizedText subtitle;
  final GuideCategory category;
  final int minutes;
  final String art;
  final String? activeSessionId;
}
