// The simplified product (20261008000100_simplify.sql): Today's two 5-item
// rounds, no partner prediction, a conversation per activity, multi-emoji
// reactions and the couple's answer history.
import 'package:postgres/postgres.dart';
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  // Two families with enough items in one free pack, so rounds can be made
  // without the content seed (ATCHA_SKIP_SEED runs).
  setUpAll(() async {
    await Db.sql('''
insert into public.game_types (id, title, subtitle, mode, round_size, sort_order, category) values
  ('t_quiz5', '{"tr":"T quiz"}', '{"tr":"t"}', 'match', 5, 906, 'quiz'),
  ('t_game5', '{"tr":"T oyun"}', '{"tr":"t"}', 'match', 5, 907, 'game')
on conflict (id) do update set mode = excluded.mode, round_size = excluded.round_size,
  category = excluded.category, is_active = true''');
    for (var i = 1; i <= 6; i++) {
      await Db.sql('''
insert into public.questions (id, pack_id, game_type_id, format, prompt, options, tone) values
  (@q, 't_free', 't_quiz5', 'choice', jsonb_build_object('tr', 'T quiz ' || @n),
   '[{"id":"a","label":{"tr":"A"}},{"id":"b","label":{"tr":"B"}}]', 'light'),
  (@g, 't_free', 't_game5', 'binary', jsonb_build_object('tr', 'T oyun ' || @n),
   '[{"id":"a","label":{"tr":"A"}},{"id":"b","label":{"tr":"B"}}]', 'light')
on conflict (id) do update set is_active = true''', {'q': 't_quiz5_$i', 'g': 't_game5_$i', 'n': '$i'});
    }
  });

  Future<Map> rounds(TestUser u) async =>
      await u.rpc('get_today_rounds', {'p_timezone': tz}) as Map;

  Future<Map> session(TestUser u, String activity) async =>
      await u.rpc('get_session', {'p_activity': activity}) as Map;

  /// Moves the couple's daily rounds before their oldest ones, as if the
  /// day had turned.
  Future<void> turnTheDay(String couple) => Db.sql(
        'update activities set daily_pick_day = ('
        '  select min(daily_pick_day) from activities where couple_id = @c and daily_pick_day is not null) - 1 '
        'where couple_id = @c and daily_pick_day = public.couple_day(@c)',
        {'c': couple},
      );

  /// Moves today's daily question before the couple's oldest one.
  Future<void> turnDailyDay(String couple) => Db.sql(
        'update activities set day = (select min(day) from activities where couple_id = @c and kind = \'daily\') - 1 '
        'where couple_id = @c and kind = \'daily\' and day = public.couple_day(@c)',
        {'c': couple},
      );

  /// Answers every item of [activity] as [u].
  Future<void> answerAll(TestUser u, String activity, {int variant = 0}) async {
    final s = await session(u, activity);
    for (final item in (s['items'] as List).cast<Map>()) {
      await u.submit(item['id'] as String, answerFor(item, variant: variant));
    }
  }

  group('daily rounds', () {
    test('one quiz and one game, five coherent items each, the same for both partners and on refresh', () async {
      final c = await linkedCouple('RoundA');
      final a = await rounds(c.a);
      final b = await rounds(c.b);
      final again = await rounds(c.a);
      expect(a['partner_required'], false);
      for (final slot in ['quiz', 'game']) {
        final r = a[slot] as Map;
        expect(r['slot'], slot);
        expect(r['category'], slot);
        expect(r['total'], 5);
        expect(r['my_answered'], 0);
        expect((b[slot] as Map)['activity_id'], r['activity_id'], reason: 'the partner gets the same $slot');
        expect((again[slot] as Map)['activity_id'], r['activity_id'], reason: 'a refresh changes nothing');
        final s = await session(c.a, r['activity_id'] as String);
        final items = (s['items'] as List).cast<Map>();
        expect(items, hasLength(5));
        expect(items.map((i) => i['pack_id']).toSet(), {(r['pack'] as Map)['id']},
            reason: 'one topic (pack) per round');
        final qs = await Db.sql(
            'select distinct q.game_type_id from activity_items i join questions q on q.id = i.question_id '
            'where i.activity_id = @a::uuid',
            {'a': r['activity_id']});
        expect(qs.map((row) => row[0]).toList(), [r['game_type_id']], reason: 'one family per round');
        for (final i in items) {
          expect(i['allow_prediction'], false);
          expect(i['mode'], isNot('predict'));
        }
      }
    });

    test('get_today_all carries the daily question and the rounds in one call', () async {
      final c = await linkedCouple('RoundAll');
      final all = await c.a.rpc('get_today_all', {'p_timezone': tz}) as Map;
      expect(all['item'], isNotNull);
      expect((all['item'] as Map)['allow_prediction'], false);
      final r = all['rounds'] as Map;
      expect((r['quiz'] as Map)['activity_id'], ((await rounds(c.a))['quiz'] as Map)['activity_id']);
    });

    test('the next day brings new rounds and no repeated items', () async {
      final c = await linkedCouple('RoundNext');
      final first = await rounds(c.a);
      final firstItems = <String>{};
      for (final slot in ['quiz', 'game']) {
        final s = await session(c.a, (first[slot] as Map)['activity_id'] as String);
        firstItems.addAll([for (final i in (s['items'] as List).cast<Map>()) i['id'] as String]);
      }
      await turnTheDay(c.id);
      final next = await rounds(c.a);
      for (final slot in ['quiz', 'game']) {
        expect((next[slot] as Map)['activity_id'], isNot((first[slot] as Map)['activity_id']));
      }
      final qFirst = await Db.sql(
          'select question_id from activity_items where id = any(@ids::uuid[])', {'ids': firstItems.toList()});
      final firstQuestions = {for (final r in qFirst) r[0]};
      for (final slot in ['quiz', 'game']) {
        final qNext = await Db.sql(
            'select question_id from activity_items where activity_id = @a::uuid',
            {'a': (next[slot] as Map)['activity_id']});
        final overlap = {for (final r in qNext) r[0]}.intersection(firstQuestions);
        // A pair is only reused once every other pair was used; then the
        // least-used questions come first.
        expect(overlap.length, lessThan(5), reason: '$slot repeats a whole round');
      }
    });

    test('rounds are free content for a free couple, never flirty after an opt-out, never in Play\'s list', () async {
      final c = await linkedCouple('RoundFree');
      await optOutFlirty(c);
      for (var day = 0; day < 3; day++) {
        final r = await rounds(c.a);
        for (final slot in ['quiz', 'game']) {
          final round = r[slot] as Map?;
          if (round == null) continue;
          expect((round['pack'] as Map)['is_premium'], false);
          final s = await session(c.a, round['activity_id'] as String);
          for (final i in (s['items'] as List).cast<Map>()) {
            expect(i['tone'], isNot('flirty'));
          }
        }
        await turnTheDay(c.id);
      }
      expect(await c.a.rpc('list_sessions', {'p_kind': 'game'}) as List, isEmpty);
    });

    test('flirty is built in: a new couple gets one flirty round every day', () async {
      final c = await linkedCouple('RoundFlirty');
      for (var day = 0; day < 4; day++) {
        final r = await rounds(c.a);
        var flirty = 0;
        for (final slot in ['quiz', 'game']) {
          final round = r[slot] as Map?;
          if (round == null) continue;
          final pack = await Db.scalar(
              'select p.tone::text from activities a join content_packs p on p.id = a.pack_id where a.id = @a::uuid',
              {'a': round['activity_id']});
          if (pack == 'flirty') flirty++;
        }
        expect(flirty, 1, reason: 'day $day');
        final again = await rounds(c.b);
        for (final slot in ['quiz', 'game']) {
          expect((again[slot] as Map)['activity_id'], (r[slot] as Map)['activity_id'],
              reason: 'day $day: the partner and a refresh get the same $slot');
          final qs = await Db.sql(
              'select count(distinct question_id), count(*) from activity_items where activity_id = @a::uuid',
              {'a': (r[slot] as Map)['activity_id']});
          expect(qs.single.toList(), [5, 5], reason: 'day $day: five distinct $slot items');
        }
        await turnTheDay(c.id);
      }
    });

    test('one partner opting out is enough; an answered day stays as it was, the next day follows the new choice',
        () async {
      final c = await linkedCouple('RoundFlirtyOut');
      await c.a.rpc('set_flirty_consent', {'p_allow': false});
      Future<int> flirtyRounds(Map r) async {
        var n = 0;
        for (final slot in ['quiz', 'game']) {
          final tone = await Db.scalar(
              'select p.tone::text from activities a join content_packs p on p.id = a.pack_id where a.id = @a::uuid',
              {'a': (r[slot] as Map)['activity_id']});
          if (tone == 'flirty') n++;
        }
        return n;
      }

      final today = await rounds(c.b);
      expect(await flirtyRounds(today), 0, reason: "A's opt-out keeps flirty rounds away");
      final quiz = (today['quiz'] as Map)['activity_id'] as String;
      await answerAll(c.a, quiz);
      final itemsBefore = await Db.sql(
          'select id, question_id from activity_items where activity_id = @a::uuid order by position', {'a': quiz});

      await c.a.rpc('set_flirty_consent', {'p_allow': true});
      final after = await rounds(c.a);
      for (final slot in ['quiz', 'game']) {
        expect((after[slot] as Map)['activity_id'], (today[slot] as Map)['activity_id'],
            reason: 'turning flirty back on does not rewrite today\'s $slot');
      }
      expect((after['quiz'] as Map)['my_answered'], 5);
      final itemsAfter = await Db.sql(
          'select id, question_id from activity_items where activity_id = @a::uuid order by position', {'a': quiz});
      expect([for (final r in itemsAfter) r.toList()], [for (final r in itemsBefore) r.toList()]);

      await turnTheDay(c.id);
      expect(await flirtyRounds(await rounds(c.a)), 1, reason: 'the next day follows the default again');
    });

    test('a solo couple gets no rounds, waiting for the partner', () async {
      final u = await newUser('RoundSolo');
      final r = await rounds(u);
      expect(r['partner_required'], true);
      expect(r['quiz'], isNull);
      expect(r['game'], isNull);
    });

    test('progress is kept on the server: answers survive a reload, the round completes', () async {
      final c = await linkedCouple('RoundProg');
      final quiz = (await rounds(c.a))['quiz'] as Map;
      final id = quiz['activity_id'] as String;
      final s = await session(c.a, id);
      final items = (s['items'] as List).cast<Map>();
      await c.a.submit(items[0]['id'] as String, answerFor(items[0]));
      await c.a.submit(items[1]['id'] as String, answerFor(items[1]));
      var now = (await rounds(c.a))['quiz'] as Map;
      expect(now['my_answered'], 2);
      expect(now['partner_answered'], 0);
      expect(((await rounds(c.b))['quiz'] as Map)['partner_answered'], 2);
      await answerAll(c.a, id);
      await answerAll(c.b, id, variant: 1);
      now = (await rounds(c.a))['quiz'] as Map;
      expect(now['revealed'], 5);
      expect(now['completed_at'], isNotNull);
    });
  });

  group('prediction is gone', () {
    test('new daily items and rounds never ask for a guess', () async {
      final c = await linkedCouple('NoGuess');
      for (var day = 0; day < 4; day++) {
        final t = await c.a.today();
        expect((t['item'] as Map)['allow_prediction'], false);
        await turnDailyDay(c.id);
      }
      final game = await c.a.rpc('start_game', {'p_game_type': 't_pchoice'}) as String;
      final s = await session(c.a, game);
      for (final i in (s['items'] as List).cast<Map>()) {
        expect(i['allow_prediction'], false);
        expect(i['mode'], 'match');
      }
    });

    test('an older predict item in progress can be finished with an answer alone', () async {
      final c = await linkedCouple('OldGuess');
      final game = await c.a.rpc('start_game', {'p_game_type': 't_pchoice'}) as String;
      final item = ((await session(c.a, game))['items'] as List).cast<Map>().single;
      // As it was created before this release.
      await Db.sql("update activity_items set mode = 'predict', allow_prediction = true where id = @i::uuid",
          {'i': item['id']});
      await c.a.submit(item['id'] as String, answerFor(item));
      final st = await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      expect(st['revealed'], true);
    });

    test('no active family uses the predict mode; merged families are inactive, their items moved', () async {
      expect(await Db.scalar("select count(*) from game_types where is_active and mode = 'predict' and id not like 't\\_%'"), 0);
      expect(await Db.scalar("select count(*) from game_types where is_active and id in ('guess', 'would_you_rather')"), 0);
      expect(await Db.scalar("select count(*) from questions where game_type_id in ('guess', 'would_you_rather')"), 0);
    });
  });

  group('conversation', () {
    Future<String> dailyActivity(Couple c) async => ((await c.a.today())['item'] as Map)['activity_id'] as String;

    test('nobody can talk before answering; both see the thread once they have', () async {
      final c = await linkedCouple('ChatA');
      final t = await c.a.today();
      final item = t['item'] as Map;
      final activity = item['activity_id'] as String;
      await expectCode(c.a.rpc('send_message', {'p_activity': activity, 'p_body': 'merhaba', 'p_client_id': uuid()}),
          'not_found');
      await c.a.submit(item['id'] as String, answerFor(item));
      final sent = await c.a.rpc('send_message',
          {'p_activity': activity, 'p_body': '  önce ben yazdım  ', 'p_client_id': uuid()}) as Map;
      expect(sent['body'], 'önce ben yazdım');
      expect(sent['mine'], true);
      expect(sent['user_id'], c.a.id);
      // B has not answered: reads nothing, by RPC or by table.
      final forB = await c.b.rpc('get_discussion', {'p_activity': activity}) as Map;
      expect(forB['can_discuss'], false);
      expect(forB['messages'], isEmpty);
      expect(await c.b.select('discussion_messages?activity_id=eq.$activity'), isEmpty);
      await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      await c.b.rpc('send_message', {'p_activity': activity, 'p_body': 'ben de buradayım', 'p_client_id': uuid()});
      for (final u in [c.a, c.b]) {
        final d = await u.rpc('get_discussion', {'p_activity': activity}) as Map;
        expect(d['can_discuss'], true);
        final msgs = (d['messages'] as List).cast<Map>();
        expect([for (final m in msgs) m['body']], ['önce ben yazdım', 'ben de buradayım']);
        expect([for (final m in msgs) m['mine']], u == c.a ? [true, false] : [false, true]);
        expect(await u.select('discussion_messages?activity_id=eq.$activity'), hasLength(2));
      }
    });

    test('a retry with the same client id stores one message; bodies are validated', () async {
      final c = await linkedCouple('ChatB');
      final t = await c.a.today();
      final item = t['item'] as Map;
      final activity = item['activity_id'] as String;
      await c.a.submit(item['id'] as String, answerFor(item));
      final id = uuid();
      final one = await c.a.rpc('send_message', {'p_activity': activity, 'p_body': 'tek', 'p_client_id': id}) as Map;
      final two = await c.a.rpc('send_message', {'p_activity': activity, 'p_body': 'tek', 'p_client_id': id}) as Map;
      expect(two['id'], one['id']);
      expect(await Db.scalar('select count(*) from discussion_messages where activity_id = @a::uuid', {'a': activity}), 1);
      await expectCode(
          c.a.rpc('send_message', {'p_activity': activity, 'p_body': '   ', 'p_client_id': uuid()}), 'invalid_request');
      await expectCode(c.a.rpc('send_message', {'p_activity': activity, 'p_body': 'x' * 1001, 'p_client_id': uuid()}),
          'invalid_request');
      // B cannot reuse A's client id to hijack or probe the message.
      await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      await expectCode(c.b.rpc('send_message', {'p_activity': activity, 'p_body': 'tek', 'p_client_id': id}),
          'invalid_request');
    });

    test('another couple can neither read nor write; nobody can write the table directly', () async {
      final c = await linkedCouple('ChatC');
      final other = await linkedCouple('ChatX');
      final item = (await c.a.today())['item'] as Map;
      final activity = item['activity_id'] as String;
      await c.a.submit(item['id'] as String, answerFor(item));
      await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      await c.a.rpc('send_message', {'p_activity': activity, 'p_body': 'GİZLİ MESAJ', 'p_client_id': uuid()});
      for (final x in [other.a, other.b]) {
        await expectCode(x.rpc('get_discussion', {'p_activity': activity}), 'not_found');
        await expectCode(
            x.rpc('send_message', {'p_activity': activity, 'p_body': 'sızma', 'p_client_id': uuid()}), 'not_found');
        expect(await x.select('discussion_messages?activity_id=eq.$activity'), isEmpty);
        expect(await x.select('discussion_messages'), isEmpty);
        final history = await x.rpc('discussion_history') as List;
        expect(history.where((h) => h['id'] == activity), isEmpty);
      }
      // Spoofing: a direct insert naming someone else (or yourself) is refused.
      final r = await c.b.rest('POST', 'discussion_messages', body: {
        'activity_id': activity,
        'couple_id': c.id,
        'user_id': c.a.id,
        'body': 'sahte',
        'client_id': uuid(),
      });
      expectRefused(r, what: 'direct insert');
      final u = await c.a.rest('PATCH', 'discussion_messages?activity_id=eq.$activity', body: {'body': 'değişti'});
      expect(u.ok ? (u.json as List?) ?? [] : [], isEmpty, reason: 'direct update must change nothing: $u');
      expect(
          await Db.scalar("select count(*) from discussion_messages where activity_id = @a::uuid", {'a': activity}), 1);
    });

    test('a former partner loses the thread at unlink', () async {
      final c = await linkedCouple('ChatEx');
      final item = (await c.a.today())['item'] as Map;
      final activity = item['activity_id'] as String;
      await c.a.submit(item['id'] as String, answerFor(item));
      await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      await c.a.rpc('send_message', {'p_activity': activity, 'p_body': 'eski', 'p_client_id': uuid()});
      await c.b.rpc('leave_couple');
      for (final u in [c.a, c.b]) {
        await expectCode(u.rpc('get_discussion', {'p_activity': activity}), 'not_found');
        expect(await u.select('discussion_messages?activity_id=eq.$activity'), isEmpty);
        await expectCode(
            u.rpc('send_message', {'p_activity': activity, 'p_body': 'hâlâ?', 'p_client_id': uuid()}), 'not_found');
      }
    });

    test('a 5-item round opens its thread only after all five are answered', () async {
      final c = await linkedCouple('ChatRound');
      final game = (await rounds(c.a))['game'] as Map;
      final id = game['activity_id'] as String;
      final items = ((await session(c.a, id))['items'] as List).cast<Map>();
      for (final i in items.take(4)) {
        await c.a.submit(i['id'] as String, answerFor(i));
      }
      await expectCode(c.a.rpc('send_message', {'p_activity': id, 'p_body': 'erken', 'p_client_id': uuid()}),
          'not_found');
      await c.a.submit(items[4]['id'] as String, answerFor(items[4]));
      final m = await c.a.rpc('send_message', {'p_activity': id, 'p_body': 'bitti', 'p_client_id': uuid()}) as Map;
      expect(m['activity_id'], id);
      expect(await dailyActivity(c), isNot(id));
    });
  });

  group('reactions', () {
    Future<(Couple, String)> revealed(String tag) async {
      final c = await linkedCouple(tag);
      final item = (await c.a.today())['item'] as Map;
      await c.a.submit(item['id'] as String, answerFor(item));
      await c.b.submit(item['id'] as String, answerFor(item, variant: 1));
      return (c, item['activity_id'] as String);
    }

    Future<List<Map>> toggle(TestUser u, String a, String emoji, bool on) async =>
        ((await u.rpc('toggle_reaction', {'p_activity': a, 'p_emoji': emoji, 'p_on': on})) as List).cast<Map>();

    test('several emoji per person, toggled off again, both partners counted, persisted', () async {
      final (c, a) = await revealed('ReactA');
      await toggle(c.a, a, '❤️', true);
      await toggle(c.a, a, '😂', true);
      await toggle(c.a, a, '🥹', true);
      await toggle(c.a, a, '😂', true); // idempotent
      var s = await toggle(c.b, a, '❤️', true);
      final heart = s.firstWhere((r) => r['emoji'] == '❤️');
      expect(heart['count'], 2);
      expect(heart['mine'], true);
      expect((heart['users'] as List).toSet(), {c.a.id, c.b.id});
      expect(s.map((r) => r['emoji']).toSet(), {'❤️', '😂', '🥹'});
      s = await toggle(c.a, a, '😂', false);
      expect(s.map((r) => r['emoji']).toSet(), {'❤️', '🥹'});
      final d = await c.b.rpc('get_discussion', {'p_activity': a}) as Map;
      final fromB = (d['reactions'] as List).cast<Map>();
      expect(fromB.firstWhere((r) => r['emoji'] == '🥹')['mine'], false);
      expect(fromB.firstWhere((r) => r['emoji'] == '❤️')['count'], 2);
      expect(await c.a.select('activity_reactions?activity_id=eq.$a'), hasLength(3));
    });

    test('only emoji; no reacting before answering; other couples see nothing', () async {
      final (c, a) = await revealed('ReactB');
      await expectCode(toggle(c.a, a, 'ok', true), 'invalid_request');
      await expectCode(toggle(c.a, a, '<b>', true), 'invalid_request');
      await expectCode(toggle(c.a, a, '', true), 'invalid_request');
      final other = await linkedCouple('ReactX');
      await expectCode(toggle(other.a, a, '❤️', true), 'not_found');
      await toggle(c.a, a, '🔥', true);
      expect(await other.a.select('activity_reactions?activity_id=eq.$a'), isEmpty);
      final fresh = await linkedCouple('ReactC');
      final item = (await fresh.a.today())['item'] as Map;
      await expectCode(toggle(fresh.a, item['activity_id'] as String, '❤️', true), 'not_found');
    });

    test('older single reactions and notes survive as emoji and messages', () async {
      final (c, a) = await revealed('ReactOld');
      final item = (await c.a.today())['item'] as Map;
      await c.a.rpc('react', {'p_item': item['id'], 'p_kind': 'laugh', 'p_note': 'ESKİ NOT'});
      // Replay the migration's copy step for this couple's legacy rows.
      final conn = await Db.conn;
      await conn.execute(Sql.named('''
insert into discussion_messages (activity_id, couple_id, user_id, body, client_id, created_at)
select i.activity_id, r.couple_id, r.user_id, btrim(r.note),
       md5('reaction_note:' || r.item_id::text || ':' || r.user_id::text)::uuid, r.created_at
from reactions r join activity_items i on i.id = r.item_id
where r.note is not null and r.couple_id = @c::uuid
on conflict (client_id) do nothing'''), parameters: {'c': c.id});
      await conn.execute(Sql.named('''
insert into activity_reactions (activity_id, user_id, couple_id, emoji, created_at)
select i.activity_id, r.user_id, r.couple_id,
       case r.kind::text when 'heart' then '❤️' when 'me_too' then '🙌' when 'didnt_know' then '😮'
         when 'lets_talk' then '💬' when 'laugh' then '😂' else '❤️' end, r.created_at
from reactions r join activity_items i on i.id = r.item_id
where r.kind is not null and r.couple_id = @c::uuid
on conflict do nothing'''), parameters: {'c': c.id});
      final d = await c.b.rpc('get_discussion', {'p_activity': a}) as Map;
      expect([for (final m in (d['messages'] as List).cast<Map>()) m['body']], ['ESKİ NOT']);
      expect((d['reactions'] as List).cast<Map>().map((r) => r['emoji']), contains('😂'));
    });
  });

  group('history', () {
    test('every completely answered activity, newest first, with type, answers, reactions and messages', () async {
      final c = await linkedCouple('HistA');
      final daily = (await c.a.today())['item'] as Map;
      await c.a.submit(daily['id'] as String, answerFor(daily, text: 'BENİM CEVABIM'));
      // Partner pending: in A's history (A answered), with B's state only.
      var h = (await c.a.rpc('discussion_history') as List).cast<Map>();
      final row = h.firstWhere((r) => r['id'] == daily['activity_id']);
      expect(row['category'], 'question');
      expect(row['partner_answered'], 0);
      expect((row['item'] as Map)['partner'], isNull);
      expect(row['message_count'], 0);
      expect(await c.b.rpc('discussion_history') as List, isEmpty, reason: 'B has answered nothing yet');

      await c.b.submit(daily['id'] as String, answerFor(daily, variant: 1, text: 'ONUN CEVABI'));
      final quiz = (await rounds(c.a))['quiz'] as Map;
      await answerAll(c.a, quiz['activity_id'] as String);
      await answerAll(c.b, quiz['activity_id'] as String);
      await c.a.rpc('send_message',
          {'p_activity': daily['activity_id'], 'p_body': 'konuşalım', 'p_client_id': uuid()});
      await c.a.rpc('toggle_reaction', {'p_activity': daily['activity_id'], 'p_emoji': '❤️', 'p_on': true});

      h = (await c.b.rpc('discussion_history') as List).cast<Map>();
      expect(h.map((r) => r['id']).take(2).toSet(), {daily['activity_id'], quiz['activity_id']});
      expect(h.first['id'], daily['activity_id'], reason: 'the latest message moves it up');
      final d = h.first;
      if (daily['format'] == 'text') {
        expect((d['item'] as Map)['mine'], {'text': 'ONUN CEVABI'});
        expect((d['item'] as Map)['partner'], {'text': 'BENİM CEVABIM'});
      }
      expect(d['message_count'], 1);
      expect((d['reactions'] as List).single['emoji'], '❤️');
      final q = h.firstWhere((r) => r['id'] == quiz['activity_id']);
      expect(q['category'], 'quiz');
      expect(q['total'], 5);
      // Free-text items are not compared; quick items are.
      expect((q['same'] as Map)['total'], inInclusiveRange(1, 5));

      final onlyQuiz = (await c.b.rpc('discussion_history', {'p_filter': 'quiz'}) as List).cast<Map>();
      expect(onlyQuiz.map((r) => r['category']).toSet(), {'quiz'});
      final onlyQuestions = (await c.b.rpc('discussion_history', {'p_filter': 'question'}) as List).cast<Map>();
      expect(onlyQuestions.map((r) => r['id']), contains(daily['activity_id']));
      await expectCode(c.b.rpc('discussion_history', {'p_filter': 'oops'}), 'invalid_request');
    });

    test('pages with the (at, id) cursor without gaps or repeats', () async {
      final c = await linkedCouple('HistPage');
      final ids = <String>[];
      for (var day = 0; day < 3; day++) {
        final daily = (await c.a.today())['item'] as Map;
        await c.a.submit(daily['id'] as String, answerFor(daily));
        ids.add(daily['activity_id'] as String);
        await turnDailyDay(c.id);
      }
      final first = (await c.a.rpc('discussion_history', {'p_limit': 2}) as List).cast<Map>();
      final next = (await c.a.rpc('discussion_history',
              {'p_limit': 2, 'p_before': first.last['at'], 'p_before_id': first.last['id']}) as List)
          .cast<Map>();
      final seen = [...first.map((r) => r['id']), ...next.map((r) => r['id'])];
      expect(seen.toSet(), hasLength(seen.length));
      expect(seen.toSet().containsAll(ids), true);
    });
  });

  test('analytics accepts the new events and drops content', () async {
    final u = await newUser('Track');
    for (final name in [
      'today_question_opened', 'today_quiz_opened', 'today_quiz_completed', 'today_game_opened',
      'today_game_completed', 'explore_activity_opened', 'discussion_message_sent', 'reaction_removed',
      'timeline_opened', 'discuss_opened',
    ]) {
      await u.rpc('track', {'p_name': name, 'p_props': {'category': 'quiz', 'body': 'GİZLİ METİN'}});
    }
    final rows = await Db.sql('select name, props from analytics_events where user_id = @u::uuid', {'u': u.id});
    expect(rows, hasLength(10));
    for (final r in rows) {
      expect((r[1] as Map).containsKey('body'), false);
      expect((r[1] as Map)['category'], 'quiz');
    }
  });
}
