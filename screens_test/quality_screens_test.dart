import 'package:atcha/features/discuss/domain/discussion.dart';
import 'package:atcha/features/today/domain/today_payload.dart';

import 'support/play_world.dart';
import 'support/screens.dart';

ScreenWorld qualityWorld() {
  final w = ScreenWorld.couple()..seedPlay();
  final raw = w.today.payload!.toJson();
  final today = (raw['today'] as Map).cast<String, Object?>();
  final quiz = Showcase.round('predict');
  final gameSeed = Showcase.round('this_or_that');
  final game = gameSeed.withItems(gameSeed.items.take(5).toList());
  w.play.sessions[quiz.id] = quiz;
  w.play.sessions[game.id] = game;
  today['rounds'] = {
    'partner_required': false,
    for (final (slot, r, title) in [
      ('quiz', quiz, 'Ne kadar benziyoruz?'),
      ('game', game, 'Bu mu, o mu?'),
    ])
      slot: {
        'slot': slot,
        'activity_id': r.id,
        'game_type_id': r.gameTypeId,
        'category': slot,
        'title': {'tr': title},
        'subtitle': {'tr': 'Küçük seçimler, yeni keşifler'},
        'pack': {
          'id': 'romantik',
          'title': {'tr': 'Romantik'},
        },
        'total': 5,
        'my_answered': 0,
        'partner_answered': 0,
        'revealed': 0,
        'message_count': 0,
      },
  };
  w.today.payload = TodayPayload.fromJson({...raw, 'today': today});
  final d = DiscussionDetail.fromJson({
    'id': 'quality-thread',
    'kind': 'daily',
    'category': 'question',
    'day': '2026-10-08',
    'at': '2026-10-08T12:00:00Z',
    'title': const {'tr': 'Bugünün sorusu'},
    'prompt': const {'tr': 'Birlikte en sevdiğiniz küçük an hangisi?'},
    'total': 1,
    'my_answered': 1,
    'partner_answered': 1,
    'revealed': 1,
    'can_discuss': true,
    'message_count': 2,
    'items': const [],
    'messages': [
      for (final (mine, body) in [
        (false, 'Sabah hazırladığın kahve. Hâlâ gülümsüyorum.'),
        (true, 'Yarın da birlikte içelim.'),
      ])
        {
          'id': mine ? 'm2' : 'm1',
          'activity_id': 'quality-thread',
          'user_id': mine ? Showcase.me : Showcase.partnerId,
          'body': body,
          'client_id': mine ? 'c2' : 'c1',
          'created_at': mine ? '2026-10-08T12:02:00Z' : '2026-10-08T12:00:00Z',
          'mine': mine,
        },
    ],
  });
  w.discussion.details['quality-thread'] = d;
  w.discussion.rows.add(d.summary);
  final mid = w.memories.memories.keys.first;
  w.discussion.details['memory:$mid'] = DiscussionDetail.fromJson({
    'id': mid,
    'kind': 'custom',
    'category': 'question',
    'at': '2026-10-08T12:00:00Z',
    'title': {'tr': w.memories.memories[mid]!.title},
    'total': 0,
    'can_discuss': true,
    'message_count': 2,
    'messages': [
      for (final message in d.messages)
        {
          'id': message.id,
          'activity_id': mid,
          'user_id': message.userId,
          'body': message.mine
              ? 'O gün denizin rengi hâlâ aklımda.'
              : 'Buraya birlikte yeniden gidelim.',
          'client_id': message.clientId,
          'created_at': message.createdAt.toIso8601String(),
          'mine': message.mine,
        },
    ],
  });
  return w;
}

ScreenWorld qualityTodayState(String state) {
  final w = qualityWorld();
  final raw = w.today.payload!.toJson();
  final today = (raw['today'] as Map).cast<String, Object?>();
  final done = state == 'complete';
  final waiting = state == 'waiting';
  final item = Showcase.dailyItemJson(
    my: true,
    partner: done,
    revealed: done,
    myOpened: done,
    partnerOpened: done,
  );
  today['item'] = item;
  final rounds = (today['rounds'] as Map).cast<String, Object?>();
  for (final slot in ['quiz', 'game']) {
    final r = (rounds[slot] as Map).cast<String, Object?>();
    r['my_answered'] = done || waiting ? 5 : 2;
    r['partner_answered'] = done ? 5 : 1;
    r['revealed'] = done ? 5 : 0;
    r['message_count'] = done ? 2 : 0;
    rounds[slot] = r;
  }
  today['rounds'] = rounds;
  w.today.payload = TodayPayload.fromJson({
    ...raw,
    'today': today,
    'answers': [
      Showcase.myDailyAnswerJson(),
      if (done) Showcase.partnerDailyAnswerJson(),
    ],
  });
  w.answers.put(ActivityItem.fromJson(item));
  w.answers.answers.addAll([
    AnswerRecord.fromJson(Showcase.myDailyAnswerJson()),
    if (done) AnswerRecord.fromJson(Showcase.partnerDailyAnswerJson()),
  ]);
  if (done) {
    final id = ActivityItem.fromJson(item).activityId;
    w.discussion.details[id] = w.discussion.details['quality-thread']!;
  }
  return w;
}

void main() {
  surface('quality', () {
    shot('today', world: qualityWorld, at: Routes.today);
    for (final state in ['partial', 'waiting', 'complete']) {
      shot(
        'today_$state',
        world: () => qualityTodayState(state),
        at: Routes.today,
      );
    }
    shot(
      'question_conversation',
      world: () => qualityTodayState('complete'),
      at: Routes.answer(Showcase.dailyItemId),
      fullPage: true,
    );
    shot('explore', world: qualityWorld, at: Routes.play);
    shot('discuss', world: qualityWorld, at: Routes.discuss);
    shot(
      'thread',
      world: qualityWorld,
      at: '/discussion/quality-thread',
      fullPage: true,
    );
    shot('memories', world: qualityWorld, at: Routes.timeline);
    shot(
      'memory',
      world: qualityWorld,
      at: Routes.memory(qualityWorld().memories.memories.keys.first),
      fullPage: true,
    );
    shot(
      'memory_chat',
      world: qualityWorld,
      at: '/memories/${qualityWorld().memories.memories.keys.first}/discussion',
    );
    shot('biz', world: qualityWorld, at: Routes.us);
    shot('guide', world: qualityWorld, at: Routes.guide('g_gunun_sonunda'));
    shot(
      'quiz',
      world: qualityWorld,
      at: Routes.session(Showcase.roundId('predict')),
    );
    shot(
      'game',
      world: qualityWorld,
      at: Routes.session(Showcase.roundId('this_or_that')),
    );
  });
}
