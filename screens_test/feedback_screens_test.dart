import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/play/domain/game_session.dart';
import 'package:atcha/features/today/domain/today_payload.dart';

import 'quality_screens_test.dart' show qualityWorld, qualityTodayState;
import 'support/screens.dart';

ScreenWorld feedbackWorld() {
  final w = qualityWorld();
  w.play.summaries = [
    for (final (family, mine, partner, minutes) in [
      ('predict', 0, 2, 3),
      ('this_or_that', 3, 1, 18),
    ])
      SessionSummary(
        id: Showcase.roundId(family),
        gameTypeId: family,
        total: 5,
        myAnswered: mine,
        partnerAnswered: partner,
        createdAt: w.now.subtract(const Duration(days: 2)),
        lastMeaningfulAt: w.now.subtract(Duration(minutes: minutes)),
        partnerActionAt: w.now.subtract(Duration(minutes: minutes)),
      ),
  ];
  final row = DiscussionSummary.fromJson({
    'id': 'quality-thread',
    'kind': 'daily',
    'category': 'question',
    'total': 1,
    'my_answered': 1,
    'partner_answered': 1,
    'revealed': 1,
    'prompt': const {'tr': 'Birlikte en sevdiğiniz küçük an hangisi?'},
    'at': w.now.subtract(const Duration(minutes: 3)).toIso8601String(),
    'latest_partner_action_at': w.now
        .subtract(const Duration(minutes: 3))
        .toIso8601String(),
    'latest_partner_action': 'answer',
    'unread': true,
    'unread_count': 2,
    'message_count': 2,
  });
  w.discussion.rows
    ..clear()
    ..add(row);
  return w;
}

ScreenWorld roundWorld(String family, {bool revealed = false}) {
  final w = feedbackWorld();
  final round = Showcase.round(family, revealed: revealed);
  w.play.sessions[round.id] = round;
  w.play.answers = Showcase.roundAnswers(family, mineOnly: revealed ? null : 0);
  if (revealed) {
    final answers = Showcase.roundAnswers(family);
    final detail = DiscussionDetail.fromJson({
      'id': round.id,
      'kind': 'game',
      'category': family == 'predict' ? 'quiz' : 'game',
      'game_type_id': family,
      'title': {
        'tr': family == 'predict'
            ? 'Beni Ne Kadar Tanıyorsun?'
            : 'Bu mu, o mu?',
      },
      'total': round.items.length,
      'my_answered': round.items.length,
      'partner_answered': round.items.length,
      'revealed': round.items.length,
      'can_discuss': true,
      'same': {'same': 2, 'total': round.items.length},
      'items': [
        for (final item in round.items)
          {
            'id': item.id,
            'format': item.format.name,
            'mode': item.mode.name,
            'prompt': {'tr': item.prompt.resolve('tr')},
            'options': [
              for (final option in item.options)
                {
                  'id': option.id,
                  'label': {'tr': option.label.resolve('tr')},
                },
            ],
            'revealed': true,
            'mine': answers
                .firstWhere(
                  (a) => a.itemId == item.id && a.userId == Showcase.me,
                )
                .value
                .toJson(),
            'partner': answers
                .firstWhere(
                  (a) => a.itemId == item.id && a.userId == Showcase.partnerId,
                )
                .value
                .toJson(),
          },
      ],
    });
    w.discussion.details[round.id] = detail;
  }
  return w;
}

ScreenWorld todayUnread() {
  final w = qualityTodayState('complete');
  final raw = w.today.payload!.toJson();
  final today = (raw['today'] as Map).cast<String, Object?>();
  today['discussion'] = {'message_count': 5, 'unread_count': 2};
  final rounds = (today['rounds'] as Map).cast<String, Object?>();
  final q = (rounds['quiz'] as Map).cast<String, Object?>();
  q['unread_count'] = 1;
  rounds['quiz'] = q;
  today['rounds'] = rounds;
  w.today.payload = TodayPayload.fromJson({...raw, 'today': today});
  return w;
}

ScreenWorld freeWorld() {
  final w = feedbackWorld();
  final raw = w.today.payload!.toJson();
  final today = (raw['today'] as Map).cast<String, Object?>();
  today['access'] = {
    'state': 'free',
    'order': ['question', 'quiz', 'game'],
    'free_slot': 'question',
    'locked': ['quiz', 'game'],
  };
  w.today.payload = TodayPayload.fromJson({...raw, 'today': today});
  return w;
}

void main() {
  surface('feedback', () {
    shot('today', world: feedbackWorld, at: Routes.today);
    shot('today_result_unread', world: todayUnread, at: Routes.today);
    shot('continue_pending', world: feedbackWorld, at: Routes.play);
    shot('topics', world: feedbackWorld, at: Routes.themes);
    shot('guide_list', world: feedbackWorld, at: Routes.guides);
    shot(
      'guide_detail',
      world: feedbackWorld,
      at: Routes.guide('g_gunun_sonunda'),
    );
    shot(
      'red_green',
      world: () => roundWorld('red_green'),
      at: Routes.session(Showcase.roundId('red_green')),
    );
    shot(
      'quiz',
      world: () => roundWorld('predict'),
      at: Routes.session(Showcase.roundId('predict')),
    );
    shot(
      'game',
      world: () => roundWorld('this_or_that'),
      at: Routes.session(Showcase.roundId('this_or_that')),
    );
    shot(
      'quiz_result',
      world: () => roundWorld('predict', revealed: true),
      at: Routes.session(Showcase.roundId('predict')),
    );
    shot(
      'game_result',
      world: () => roundWorld('this_or_that', revealed: true),
      at: Routes.session(Showcase.roundId('this_or_that')),
    );
    shot('free_locked', world: freeWorld, at: Routes.today);
    shot('discuss_relative', world: feedbackWorld, at: Routes.discuss);
  });
}
