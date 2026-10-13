import '../../l10n/generated/app_localizations.dart';
import '../notifications/domain/push_route.dart';
import '../today/domain/today_payload.dart';

/// A closed privacy schema. Never accepts or serializes answer/message text.
class AtchaWidgetSnapshot {
  const AtchaWidgetSnapshot({
    this.coupleId,
    this.partnerName = '',
    this.showNames = true,
    this.theme = 'red',
    this.states = const ['open', 'open', 'open'],
    this.kind = '',
    this.targetType,
    this.targetId,
    this.eventAt,
    this.week = const {},
    this.focus = 'week',
    this.days = 0,
  });
  final String? coupleId;
  final String partnerName;
  final bool showNames;
  final String theme;
  final List<String> states;
  final String kind;
  final String? targetType;
  final String? targetId;
  final DateTime? eventAt;
  final Map<String, Object?> week;

  /// What the medium widget leads with: `week` (this week's numbers) or
  /// `days` (how many days together). Chosen in Size göre.
  final String focus;

  /// Days together (0 when unknown).
  final int days;

  static List<String> todayStates(TodayPayload? p) {
    String state(int mine, int partner, int total) => total <= 0
        ? 'open'
        : mine >= total && partner >= total
        ? 'both'
        : mine >= total
        ? 'mine'
        : partner >= total
        ? 'partner'
        : 'open';
    final i = p?.item;
    final rounds = p?.rounds;
    return [
      i == null
          ? 'open'
          : state(
              i.status.myAnswered ? 1 : 0,
              i.status.partnerAnswered ? 1 : 0,
              1,
            ),
      rounds?.quiz == null
          ? 'open'
          : state(
              rounds!.quiz!.myAnswered,
              rounds.quiz!.partnerAnswered,
              rounds.quiz!.total,
            ),
      rounds?.game == null
          ? 'open'
          : state(
              rounds!.game!.myAnswered,
              rounds.game!.partnerAnswered,
              rounds.game!.total,
            ),
    ];
  }

  Map<String, Object?> toJson() => {
    'couple_id': coupleId,
    'partner_name': showNames ? partnerName : '',
    'show_names': showNames,
    'theme': theme,
    'states': states,
    'kind': kind,
    'target_type': targetType,
    'target_id': targetId,
    'event_at': eventAt?.toUtc().toIso8601String(),
    'week': safeWidgetWeek(week),
    'focus': focus == 'days' ? 'days' : 'week',
    'days': days,
  };
  factory AtchaWidgetSnapshot.fromJson(Map<String, Object?> json) =>
      AtchaWidgetSnapshot(
        coupleId: json['couple_id'] as String?,
        partnerName: json['partner_name'] as String? ?? '',
        showNames: json['show_names'] != false,
        theme: json['theme'] == 'sun' ? 'sun' : 'red',
        states: [
          for (final s
              in (json['states'] as List? ?? const ['open', 'open', 'open']))
            const {'open', 'mine', 'partner', 'both'}.contains(s)
                ? '$s'
                : 'open',
        ],
        kind: json['kind'] as String? ?? '',
        targetType: json['target_type'] as String?,
        targetId: json['target_id'] as String?,
        eventAt: DateTime.tryParse('${json['event_at']}'),
        focus: json['focus'] == 'days' ? 'days' : 'week',
        days: (json['days'] as num?)?.toInt() ?? 0,
        week: safeWidgetWeek(
          json['week'] is Map
              ? (json['week'] as Map).cast<String, Object?>()
              : const {},
        ),
      );
  Uri get link => Uri(
    scheme: 'atcha',
    host: 'widget',
    queryParameters: {
      'kind': kind,
      'target_type': targetType ?? 'today',
      'target_id': ?targetId,
    },
  );
}

String? widgetRoute(Uri? uri) => uri?.scheme == 'atcha' && uri?.host == 'widget'
    ? pushRoute(PushTap.fromData(uri!.queryParameters))
    : null;

/// Drop any unexpected payload fields, including private free-form text.
Map<String, Object?> safeWidgetWeek(Map<String, Object?> raw) {
  final start = DateTime.tryParse('${raw['start']}');
  final end = DateTime.tryParse('${raw['end_at']}');
  if (start == null || end == null) return const {};
  return {
    'start': start.toIso8601String().split('T').first,
    'end_at': end.toUtc().toIso8601String(),
    for (final k in ['answers', 'games', 'same', 'different'])
      k: (raw[k] is num ? (raw[k] as num).toInt() : 0).clamp(0, 1000000),
  };
}

/// The widget's words, in the app's language. Written beside the snapshot so
/// the native widget never carries its own copy. `{a}`-style tokens are
/// filled natively, where the numbers can change without the app (a push).
/// Counts use "label: n" wording, which stays grammatical in every language.
Map<String, String> widgetLabels(AppLocalizations l, {required int days}) => {
  'question': l.askKindQuestion,
  'quiz': l.discussKindQuiz,
  'game': l.discussKindGame,
  'both': l.widgetStateBoth,
  'mine': l.widgetStateMine,
  'partner': l.widgetStatePartner,
  'open': l.widgetStateOpen,
  'open_button': l.widgetOpen,
  'open_space': l.widgetOpenSpace,
  'week': l.widgetWeekLine('{a}', '{g}', '{s}', '{d}'),
  'week_short': l.widgetWeekShort('{a}'),
  'days': days > 0 ? l.widgetDaysTogether(days) : '',
  'action_line': l.widgetActionLine('{name}', '{action}'),
  'action_message': l.widgetActionMessage,
  'action_answered': l.widgetActionAnswered,
  'action_game': l.widgetActionGame,
  'action_journey': l.widgetActionJourney,
  'action_memory': l.widgetActionMemory,
  'action_nudge': l.widgetActionNudge,
  'action_reveal': l.widgetActionReveal,
  'action_default': l.widgetActionDefault,
  'just_now': l.widgetJustNow,
  'minutes_ago': l.widgetMinutesAgo('{n}'),
  'hours_ago': l.widgetHoursAgo('{n}'),
  'yesterday': l.widgetYesterday,
  'days_ago': l.widgetDaysAgo('{n}'),
};
