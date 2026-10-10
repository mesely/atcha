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
