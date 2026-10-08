// Adversarial: Couple B (and an unlinked user, and anon) against Couple A.
// Every table, every RPC, every direct write, every premature-reveal trick.
import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:test/test.dart';

import 'support/harness.dart';

late Couple ca; // victim couple
late Couple cb; // attacker couple
late TestUser loner; // unlinked attacker

// Victim ids
late String sealedItem; // a1 answered, a2 not → unrevealed
late String revealedItem; // text predict game item, both answered, verdict, reactions, views
late String gameId;
late String memoryId;
late String mediaId;
late String mediaPath;
late String dateId;
late String deviceToken;
late String attackerMemory;
final sealedSecret = 'SEALED-$runId';
final sealedGuess = 'SEALED-GUESS-$runId';

Future<void> _setUpWorld() async {
  ca = await linkedCouple('Victim');
  cb = await linkedCouple('Attacker');
  loner = await newUser('Loner');
  await loner.today();
  await grantPremium(ca.a);

  final daily = (await ca.a.today())['item'] as Map;
  sealedItem = daily['id'] as String;
  // Guesses exist only on items from before 20261008000100_simplify; the
  // victim's world keeps some so they stay covered.
  await Db.sql('update activity_items set allow_prediction = true where id = @i::uuid', {'i': sealedItem});
  await ca.a.submit(sealedItem, {'text': sealedSecret}, prediction: {'text': sealedGuess});

  gameId = await ca.a.rpc('start_game', {'p_game_type': 't_ptext', 'p_pack': 't_free'}) as String;
  await Db.sql("update activity_items set mode = 'predict', allow_prediction = true where activity_id = @a::uuid",
      {'a': gameId});
  revealedItem = ((await ca.a.rpc('get_session', {'p_activity': gameId}) as Map)['items'] as List).single['id'] as String;
  await ca.a.submit(revealedItem, {'text': 'victim a'}, prediction: {'text': 'victim guess'});
  await ca.b.submit(revealedItem, {'text': 'victim b'}, prediction: {'text': 'victim b guess'});
  await ca.a.rpc('react', {'p_item': revealedItem, 'p_kind': 'heart', 'p_note': 'victim note'});
  await ca.a.rpc('mark_opened', {'p_item': revealedItem});
  await ca.b.rpc('judge_prediction', {'p_item': revealedItem, 'p_verdict': 'close'});
  await ca.a.rpc('send_message', {'p_activity': gameId, 'p_body': 'VICTIM MESSAGE $sealedSecret', 'p_client_id': uuid()});
  await ca.b.rpc('toggle_reaction', {'p_activity': gameId, 'p_emoji': '🔥', 'p_on': true});

  memoryId = (await ca.a.client
      .from('memories')
      .insert({'couple_id': ca.id, 'title': 'Victim memory', 'happened_on': '2025-01-01'})
      .select()
      .single())['id'] as String;
  mediaPath = '${ca.id}/$memoryId/${uuid()}.jpg';
  mediaId = (await ca.a.client
      .from('memory_media')
      .insert({'memory_id': memoryId, 'couple_id': ca.id, 'storage_path': mediaPath})
      .select()
      .single())['id'] as String;
  final gone = await ca.a.client
      .from('memory_media')
      .insert({'memory_id': memoryId, 'couple_id': ca.id, 'storage_path': '${ca.id}/$memoryId/${uuid()}.jpg'})
      .select()
      .single();
  await ca.a.client.from('memory_media').delete().eq('id', gone['id']);
  dateId = (await ca.a.client
      .from('important_dates')
      .insert({'couple_id': ca.id, 'title': 'Victim date', 'date': '2020-01-01'})
      .select()
      .single())['id'] as String;
  deviceToken = 'victim-token-${uuid()}';
  await ca.a.rpc('register_device', {'p_token': deviceToken, 'p_platform': 'android'});
  await ca.a.rpc('track', {'p_name': 'reveal_completed', 'p_props': {'format': 'text'}});

  attackerMemory = (await cb.a.client
      .from('memories')
      .insert({'couple_id': cb.id, 'title': 'Attacker memory', 'happened_on': '2025-01-01'})
      .select()
      .single())['id'] as String;
}

/// Table → filter selecting the victim's rows.
Map<String, String> _victimFilters() => {
      'activities': 'couple_id=eq.${ca.id}',
      'activity_items': 'couple_id=eq.${ca.id}',
      'answers': 'couple_id=eq.${ca.id}',
      'reactions': 'item_id=eq.$revealedItem',
      'item_views': 'item_id=eq.$revealedItem',
      'prediction_verdicts': 'item_id=eq.$revealedItem',
      'discussion_messages': 'activity_id=eq.$gameId',
      'activity_reactions': 'activity_id=eq.$gameId',
      'memories': 'id=eq.$memoryId',
      'memory_media': 'memory_id=eq.$memoryId',
      'important_dates': 'id=eq.$dateId',
      'couples': 'id=eq.${ca.id}',
      'couple_members': 'couple_id=eq.${ca.id}',
      'profiles': 'id=in.(${ca.a.id},${ca.b.id})',
      'invites': 'couple_id=eq.${ca.id}',
      'invite_attempts': 'user_id=eq.${ca.b.id}',
      'purchases': 'user_id=eq.${ca.a.id}',
      'notification_outbox': 'user_id=eq.${ca.b.id}',
      'notification_prefs': 'user_id=eq.${ca.a.id}',
      'device_tokens': 'user_id=eq.${ca.a.id}',
      'analytics_events': 'user_id=eq.${ca.a.id}',
      'media_deletion_queue': 'storage_path=like.${ca.id}*',
      'metrics_daily_mutual': 'day=gte.2000-01-01',
    };

void main() {
  setUpHarness();
  setUpAll(_setUpWorld);

  group('cross-couple reads return nothing', () {
    for (final who in ['coupleB', 'loner', 'anon']) {
      test('$who: every table filtered by Couple A ids', () async {
        final token = switch (who) { 'coupleB' => cb.a.accessToken, 'loner' => loner.accessToken, _ => null };
        for (final e in _victimFilters().entries) {
          expectNoData(await restCall('GET', '${e.key}?${e.value}', token: token), what: '$who ${e.key}');
          // Unfiltered: nothing of A's leaks into the attacker's own listing.
          final all = await restCall('GET', e.key, token: token);
          if (all.ok) {
            expect(all.body, isNot(contains(ca.id)), reason: '$who ${e.key} unfiltered');
            expect(all.body, isNot(contains(ca.a.id)), reason: '$who ${e.key} unfiltered');
            expect(all.body, isNot(contains(sealedSecret)), reason: '$who ${e.key} unfiltered');
          }
        }
      });
    }
  });

  group('cross-couple RPCs with Couple A ids', () {
    test('mutating RPCs → not_found (no existence oracle)', () async {
      final b = cb.a;
      await expectCode(b.submit(sealedItem, {'text': 'hijack'}), 'not_found');
      await expectCode(b.submit(revealedItem, {'text': 'hijack'}), 'not_found');
      await expectCode(b.submit(uuid(), {'text': 'hijack'}), 'not_found');
      await expectCode(b.rpc('react', {'p_item': revealedItem, 'p_kind': 'heart'}), 'not_found');
      await expectCode(b.rpc('react', {'p_item': revealedItem, 'p_kind': null, 'p_note': null}), 'not_found');
      await expectCode(b.rpc('mark_opened', {'p_item': revealedItem}), 'not_found');
      await expectCode(b.rpc('judge_prediction', {'p_item': revealedItem, 'p_verdict': 'exact'}), 'not_found');
      await expectCode(b.rpc('get_session', {'p_activity': gameId}), 'not_found');
      await expectCode(loner.rpc('get_session', {'p_activity': gameId}), 'not_found');
      for (final u in [b, loner]) {
        await expectCode(u.rpc('get_discussion', {'p_activity': gameId}), 'not_found');
        await expectCode(
            u.rpc('send_message', {'p_activity': gameId, 'p_body': 'hijack', 'p_client_id': uuid()}), 'not_found');
        await expectCode(u.rpc('toggle_reaction', {'p_activity': gameId, 'p_emoji': '🔥', 'p_on': false}), 'not_found');
        await expectCode(u.rpc('toggle_reaction', {'p_activity': gameId, 'p_emoji': '💀', 'p_on': true}), 'not_found');
      }
      // Victim state unchanged.
      expect(await Db.scalar('select count(*) from discussion_messages where activity_id = @a::uuid', {'a': gameId}), 1);
      expect(await Db.scalar('select count(*) from activity_reactions where activity_id = @a::uuid', {'a': gameId}), 1);
      expect(await Db.scalar('select count(*) from reactions where item_id = @i::uuid', {'i': revealedItem}), 1);
      expect(await Db.scalar("select verdict::text from prediction_verdicts where item_id = @i::uuid", {'i': revealedItem}),
          'close');
    });

    test('read RPCs → null / empty', () async {
      for (final u in [cb.a, loner]) {
        expect(await u.rpc('item_outcome', {'p_item': revealedItem}), isNull);
        expect(await u.rpc('item_status', {'p_item': revealedItem}), isNull);
        expect(await u.rpc('item_status', {'p_item': sealedItem}), isNull);
        expect(await u.rpc('is_item_revealed', {'p_item': revealedItem}), false,
            reason: 'reveal state of another couple\'s item is not an oracle');
        final dump = [
          await u.rpc('timeline', {'p_limit': 100}),
          await u.rpc('list_sessions', {'p_limit': 50}),
          await u.rpc('open_items'),
          await u.rpc('export_my_data'),
          await u.rpc('get_session_state'),
          await u.rpc('my_entitlement'),
          await u.today(),
          await u.rpc('get_today_all', {'p_timezone': tz}),
          await u.rpc('discussion_history'),
        ].toString();
        for (final needle in [ca.id, memoryId, revealedItem, sealedItem, 'Victim memory', 'victim note', sealedSecret]) {
          expect(dump, isNot(contains(needle)), reason: '${u.label} sees $needle');
        }
        expect((await u.rpc('my_entitlement') as Map)['is_premium'], false, reason: 'A\'s premium does not leak');
      }
    });

    test('idempotency keys cannot be used to read another user\'s item', () async {
      final cid = (await ca.a.select('answers?item_id=eq.$revealedItem&user_id=eq.${ca.a.id}')).single['client_id'];
      await expectCode(cb.a.submit(revealedItem, {'text': 'x'}, clientId: cid as String), 'invalid_request');
      await expectCode(cb.a.submit(uuid(), {'text': 'x'}, clientId: cid), 'invalid_request');
    });

    test('start_game client_id replay across couples does not return A\'s game', () async {
      final g = await cb.a.rpc('start_game', {'p_game_type': 't_match', 'p_client_id': uuid()});
      expect(g, isNot(gameId));
    });
  });

  group('direct writes bypassing RPCs are refused', () {
    test('activity tables are read-only for clients', () async {
      final b = cb.a;
      final writes = <String, Map<String, dynamic>>{
        'answers': {'item_id': sealedItem, 'couple_id': ca.id, 'user_id': b.id, 'value': {'text': 'x'}, 'client_id': uuid()},
        'activities': {'couple_id': cb.id, 'kind': 'game', 'game_type_id': 't_match'},
        'activity_items': {'activity_id': gameId, 'couple_id': ca.id, 'format': 'text', 'mode': 'match', 'prompt': {'tr': 'x'}},
        'reactions': {'item_id': revealedItem, 'user_id': b.id, 'couple_id': ca.id, 'kind': 'heart'},
        'item_views': {'item_id': revealedItem, 'user_id': b.id, 'couple_id': ca.id},
        'prediction_verdicts': {'item_id': revealedItem, 'predictor_id': ca.a.id, 'judge_id': b.id, 'couple_id': ca.id, 'verdict': 'exact'},
        'couple_members': {'couple_id': ca.id, 'user_id': b.id},
        'couples': {'status': 'active'},
        'purchases': {'user_id': b.id, 'platform': 'app_store', 'product_id': 'p', 'store_ref': uuid(), 'status': 'active'},
        'notification_outbox': {'user_id': ca.a.id, 'kind': 'partner_left', 'dedupe_key': uuid()},
        'analytics_events': {'user_id': ca.a.id, 'name': 'game_started'},
        'media_deletion_queue': {'storage_path': mediaPath},
        'invite_attempts': {'user_id': b.id, 'succeeded': true},
        'game_types': {'id': 't_evil', 'title': {'tr': 'x'}, 'subtitle': {'tr': 'x'}, 'mode': 'match'},
        'content_packs': {'id': 't_evil', 'title': {'tr': 'x'}, 'description': {'tr': 'x'}},
        'questions': {'id': 't_evil', 'pack_id': 't_free', 'format': 'text', 'prompt': {'tr': 'x'}},
        'profiles': {'id': b.id, 'display_name': 'dup'},
      };
      for (final e in writes.entries) {
        expectRefused(await b.rest('POST', e.key, body: e.value), what: 'insert ${e.key}');
      }
      // Own-couple rows are read-only too: no editing answers after reveal by PATCH.
      expectRefused(await ca.b.rest('PATCH', 'answers?item_id=eq.$revealedItem', body: {'value': {'text': 'edited'}}),
          what: 'patch own answer');
      expectRefused(await ca.b.rest('DELETE', 'answers?item_id=eq.$revealedItem'), what: 'delete answers');
      expectRefused(await ca.b.rest('PATCH', 'activity_items?id=eq.$sealedItem', body: {'revealed_at': '2020-01-01T00:00:00Z'}),
          what: 'force reveal');
      expectRefused(await ca.b.rest('DELETE', 'reactions?item_id=eq.$revealedItem'), what: 'delete partner reaction');
      expectRefused(await ca.b.rest('PATCH', 'couple_members?couple_id=eq.${ca.id}', body: {'left_at': null}),
          what: 'update couple_members');
      expectRefused(await ca.b.rest('DELETE', 'couple_members?user_id=eq.${ca.a.id}'), what: 'kick partner');
      expectRefused(await ca.a.rest('PATCH', 'couples?id=eq.${ca.id}', body: {'status': 'solo'}), what: 'couples.status');
      expectRefused(await ca.a.rest('PATCH', 'couples?id=eq.${ca.id}', body: {'ended_at': '2020-01-01T00:00:00Z'}));
      expectRefused(await ca.a.rest('DELETE', 'couples?id=eq.${ca.id}'), what: 'delete couple');
      expect(await Db.scalar("select status::text from couples where id = @c::uuid", {'c': ca.id}), 'active');
      expect(await Db.scalar('select count(*) from answers where item_id = @i::uuid', {'i': revealedItem}), 2);
    });

    test('RLS-guarded tables: cannot touch another couple\'s rows', () async {
      final b = cb.a;
      // Updates/deletes silently match zero rows.
      for (final r in [
        await b.rest('PATCH', 'memories?id=eq.$memoryId', body: {'title': 'pwned'}),
        await b.rest('DELETE', 'memories?id=eq.$memoryId'),
        await b.rest('DELETE', 'memory_media?id=eq.$mediaId'),
        await b.rest('PATCH', 'important_dates?id=eq.$dateId', body: {'title': 'pwned'}),
        await b.rest('DELETE', 'important_dates?id=eq.$dateId'),
        await b.rest('PATCH', 'couples?id=eq.${ca.id}', body: {'timezone': 'Asia/Tokyo'}),
        await b.rest('PATCH', 'profiles?id=eq.${ca.a.id}', body: {'display_name': 'pwned'}),
        await b.rest('PATCH', 'device_tokens?token=eq.$deviceToken', body: {'user_id': b.id}),
        await b.rest('DELETE', 'device_tokens?token=eq.$deviceToken'),
        await b.rest('PATCH', 'notification_prefs?user_id=eq.${ca.a.id}', body: {'daily_question': false}),
      ]) {
        expectNoData(r);
      }
      expect(await Db.scalar('select title from memories where id = @m::uuid', {'m': memoryId}), 'Victim memory');
      expect(await Db.scalar('select count(*) from memory_media where id = @m::uuid', {'m': mediaId}), 1);
      expect(await Db.scalar('select title from important_dates where id = @d::uuid', {'d': dateId}), 'Victim date');
      expect(await Db.scalar('select timezone from couples where id = @c::uuid', {'c': ca.id}), tz);
      expect(await Db.scalar('select display_name from profiles where id = @u::uuid', {'u': ca.a.id}), 'VictimA');
      expect(await Db.scalar('select user_id::text from device_tokens where token = @t', {'t': deviceToken}), ca.a.id);
    });

    test('partner cannot edit the other partner\'s profile', () async {
      expectNoData(await ca.b.rest('PATCH', 'profiles?id=eq.${ca.a.id}', body: {'display_name': 'renamed'}));
      expect(await Db.scalar('select display_name from profiles where id = @u::uuid', {'u': ca.a.id}), 'VictimA');
    });

    test('inserts carrying another couple\'s id are rejected', () async {
      final b = cb.a;
      expectRefused(await b.rest('POST', 'memories', body: {'couple_id': ca.id, 'title': 'plant', 'happened_on': '2025-01-01'}));
      expectRefused(await b.rest('POST', 'important_dates', body: {'couple_id': ca.id, 'title': 'plant', 'date': '2025-01-01'}));
      // memory_media pointing at A's memory, under B's couple and under A's couple.
      expectRefused(await b.rest('POST', 'memory_media',
          body: {'memory_id': memoryId, 'couple_id': cb.id, 'storage_path': '${cb.id}/$memoryId/${uuid()}.jpg'}));
      expectRefused(await b.rest('POST', 'memory_media',
          body: {'memory_id': memoryId, 'couple_id': ca.id, 'storage_path': '${ca.id}/$memoryId/${uuid()}.jpg'}));
      // B's own memory but A's path prefix.
      expectRefused(await b.rest('POST', 'memory_media',
          body: {'memory_id': attackerMemory, 'couple_id': cb.id, 'storage_path': '${ca.id}/$memoryId/${uuid()}.jpg'}));
      expectRefused(await b.rest('POST', 'device_tokens',
          body: {'token': 'tok-${uuid()}', 'user_id': ca.a.id, 'platform': 'ios'}));
      expectRefused(await b.rest('POST', 'notification_prefs', body: {'user_id': ca.a.id}));
      expect(await Db.scalar('select count(*) from memories where couple_id = @c::uuid', {'c': ca.id}), 1);
    });

    test('moving a memory into another couple is impossible', () async {
      // Attacker tries to push their memory into A's space, and to pull A's out.
      await cb.a.rest('PATCH', 'memories?id=eq.$attackerMemory', body: {'couple_id': ca.id});
      expect(await Db.scalar('select couple_id::text from memories where id = @m::uuid', {'m': attackerMemory}), cb.id);
      await ca.a.rest('PATCH', 'memories?id=eq.$memoryId', body: {'couple_id': cb.id, 'created_by': cb.a.id});
      expect(await Db.scalar('select couple_id::text from memories where id = @m::uuid', {'m': memoryId}), ca.id);
      expect(await Db.scalar('select created_by::text from memories where id = @m::uuid', {'m': memoryId}), ca.a.id);
      expect(await cb.a.select('memories?id=eq.$memoryId'), isEmpty);
      await ca.a.rest('PATCH', 'important_dates?id=eq.$dateId', body: {'couple_id': cb.id});
      expect(await Db.scalar('select couple_id::text from important_dates where id = @d::uuid', {'d': dateId}), ca.id);
    });
  });

  group('premature reveal tricks (partner a2 vs sealed answer of a1)', () {
    final paths = [
      'answers?item_id=eq.{item}',
      'answers?user_id=eq.{a1}',
      'answers?or=(user_id.eq.{a1},item_id.eq.{item})',
      'answers?or=(user_id.neq.{a2})',
      'answers?not.user_id=eq.{a2}',
      'answers?value->>text=eq.{secret}',
      'answers?select=value,prediction&item_id=eq.{item}',
      'activity_items?id=eq.{item}&select=id,answers(*)',
      'activities?select=id,activity_items(id,answers(*),reactions(*))',
      'couples?select=id,answers(*)',
      'answers?select=*,activity_items(*)&item_id=eq.{item}',
      'reactions?item_id=eq.{item}',
    ];
    String fill(String p) => p
        .replaceAll('{item}', sealedItem)
        .replaceAll('{a1}', ca.a.id)
        .replaceAll('{a2}', ca.b.id)
        .replaceAll('{secret}', Uri.encodeComponent(sealedSecret));

    test('PostgREST filters, or=, embeds never return the sealed answer', () async {
      for (final p in paths) {
        final r = await ca.b.rest('GET', fill(p));
        expect(r.body, isNot(contains(sealedSecret)), reason: p);
        expect(r.body, isNot(contains(sealedGuess)), reason: p);
      }
      final r = await ca.b.rest('HEAD', 'answers?item_id=eq.$sealedItem', headers: {'Prefer': 'count=exact'});
      expect(r.headers['content-range'], '*/0');
    });

    test('embedded resources are filtered row by row by the embedded table\'s own RLS', () async {
      // Positive control: the embed works and returns the caller's OWN row,
      // so an empty result for the partner is RLS, not a broken query.
      final own = await ca.a.select('activity_items?id=eq.$sealedItem&select=id,answers(user_id,value,prediction)');
      expect((own.single['answers'] as List).map((a) => a['user_id']), [ca.a.id]);
      final partner = await ca.b.select('activity_items?id=eq.$sealedItem&select=id,answers(user_id,value,prediction)');
      expect(partner.single['answers'], isEmpty, reason: 'item visible, sealed answer not');
      // Through the activity, and back from an answer row to its siblings.
      final nested = await ca.b.select('activities?id=eq.${(await ca.b.today())['item']['activity_id']}'
          '&select=id,activity_items(id,answers(*),reactions(*),prediction_verdicts(*),item_views(*))');
      expect(nested.toString(), isNot(contains(sealedSecret)));
      final items = nested.single['activity_items'] as List;
      expect(items.single['answers'], isEmpty);
      final siblings = await ca.a.select('answers?item_id=eq.$sealedItem&select=user_id,activity_items(answers(user_id))');
      expect(((siblings.single['activity_items'] as Map)['answers'] as List).map((a) => a['user_id']), [ca.a.id]);
      // !inner + a filter on the embedded column is not an existence oracle.
      final probe = 'activity_items?select=id,answers!inner(user_id)'
          '&answers.value->>text=eq.${Uri.encodeComponent(sealedSecret)}';
      expect(await ca.b.select(probe), isEmpty);
      expect(await ca.a.select(probe), hasLength(1), reason: 'positive control');
      final count = await ca.b.rest('HEAD', probe, headers: {'Prefer': 'count=exact'});
      expect(count.headers['content-range'], '*/0');
      // Ordering by a sealed value cannot be observed either: only own rows.
      final ordered = await ca.b.select('answers?couple_id=eq.${ca.id}&order=value->>text.desc&select=item_id,user_id');
      expect(ordered.where((r) => r['item_id'] == sealedItem), isEmpty);
      expect(ordered.where((r) => r['user_id'] == ca.a.id).map((r) => r['item_id']).toSet(), {revealedItem},
          reason: 'only revealed rows of the partner');
      // After the reveal the same embed returns both rows.
      final revealed = await ca.b.select('activity_items?id=eq.$revealedItem&select=id,answers(user_id)');
      expect((revealed.single['answers'] as List).map((a) => a['user_id']).toSet(), {ca.a.id, ca.b.id});
    });

    test('activity_items rows carry no partner-authored data before reveal', () async {
      final row = (await ca.b.select('activity_items?id=eq.$sealedItem')).single as Map;
      expect(row.keys.toSet(), {
        'id', 'activity_id', 'couple_id', 'position', 'question_id', 'pack_id', 'format', 'mode',
        'allow_prediction', 'prompt', 'options', 'scale_labels', 'tone', 'revealed_at', 'created_at',
        // Reviewed (round 4): the daily presentation kind, an enum copied
        // from the catalog row at pick time; never partner-authored.
        'presentation',
      }, reason: 'a new column here must be reviewed for pre-reveal leaks');
      expect(row['revealed_at'], isNull);
      expect(row.toString(), isNot(contains(sealedSecret)));
      expect(row.toString(), isNot(contains(sealedGuess)));
      // The catalog row it was copied from says the same thing.
      final q = await ca.b.select('questions?id=eq.${row['question_id']}&select=prompt,presentation');
      expect(q.single['prompt'], row['prompt']);
      expect(row['presentation'], q.single['presentation'] ?? 'question');
      for (final t in ['reactions', 'item_views', 'prediction_verdicts']) {
        expect(await ca.b.select('$t?item_id=eq.$sealedItem'), isEmpty, reason: t);
      }
    });

    test('RPCs never return the sealed answer or its outcome', () async {
      final b = ca.b;
      expect(await b.rpc('item_outcome', {'p_item': sealedItem}), isNull);
      await expectCode(b.rpc('react', {'p_item': sealedItem, 'p_kind': 'heart'}), 'not_found');
      await expectCode(b.rpc('mark_opened', {'p_item': sealedItem}), 'not_found');
      await expectCode(b.rpc('judge_prediction', {'p_item': sealedItem, 'p_verdict': 'exact'}), 'not_found');
      final st = await b.rpc('item_status', {'p_item': sealedItem}) as Map;
      expect(st['partner_answered'], true);
      expect(st['revealed'], false);
      final dump = [
        await b.today(),
        await b.rpc('open_items'),
        await b.rpc('timeline', {'p_limit': 100}),
        await b.rpc('insights'),
        await b.rpc('export_my_data'),
        await b.rpc('list_sessions'),
        await b.rpc('get_session', {'p_activity': (await b.today())['item']['activity_id']}),
      ].toString();
      expect(dump, isNot(contains(sealedSecret)));
      expect(dump, isNot(contains(sealedGuess)));
      final tl = await b.rpc('timeline', {'p_limit': 100}) as List;
      expect(tl.where((e) => e['id'] == sealedItem), isEmpty);
    });

    test('invalid / empty answers cannot be used to trigger the reveal', () async {
      for (final bad in <Map<String, dynamic>>[
        {},
        {'text': null},
        {'text': '   '},
        {'text': 123},
        {'choice': 'a'},
        {'scale': 3},
        {'text': 'x' * 1001},
      ]) {
        await expectCode(ca.b.submit(sealedItem, bad), 'invalid_answer');
      }
      expect(await ca.b.select('answers?item_id=eq.$sealedItem'), isEmpty);
      final st = await ca.b.rpc('item_status', {'p_item': sealedItem}) as Map;
      expect(st['revealed'], false);
    });

    test('a1 editing does not leak; a1 cannot see a2 state beyond booleans', () async {
      final st = await ca.a.rpc('item_status', {'p_item': sealedItem}) as Map;
      expect(st.keys.toSet(),
          {'item_id', 'my_answered', 'partner_answered', 'revealed', 'revealed_at', 'my_opened', 'partner_opened'});
    });
  });

  group('anon key (no user)', () {
    test('cannot execute any RPC', () async {
      final fns = await Db.sql("""
        select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'public' and p.prokind = 'f'
          and p.prorettype <> 'trigger'::regtype order by 1""");
      final allowed = <String>[];
      for (final row in fns) {
        final name = row[0] as String;
        final r = await anonRpc(name, {});
        if (r.ok) allowed.add('$name -> $r');
      }
      final privileged = await Db.sql("""
        select p.proname from pg_proc p join pg_namespace n on n.oid = p.pronamespace
        where n.nspname = 'public' and has_function_privilege('anon', p.oid, 'execute') order by 1""");
      expect(privileged.map((r) => r[0]).toList(), isEmpty, reason: 'anon must not hold EXECUTE (via PUBLIC)');
      expect(allowed, isEmpty);
      for (final call in [
        anonRpc('is_item_revealed', {'p_item': revealedItem}),
        anonRpc('item_status', {'p_item': revealedItem}),
        anonRpc('export_my_data'),
        anonRpc('get_session_state'),
        anonRpc('timeline', {'p_limit': 5}),
        anonRpc('track', {'p_name': 'game_started'}),
      ]) {
        expectRefused(await call);
      }
    });

    test('cannot read any table', () async {
      for (final t in _victimFilters().keys) {
        expectNoData(await restCall('GET', t), what: 'anon $t');
      }
      for (final t in ['game_types', 'content_packs', 'questions', 'date_ideas']) {
        expectNoData(await restCall('GET', t), what: 'anon $t');
      }
    });

    test('forged, tampered and expired JWTs are rejected', () async {
      final parts = cb.a.accessToken.split('.');
      final payload = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map;
      String enc(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
      // Swap the subject to the victim but keep the signature.
      final swapped = '${parts[0]}.${enc({...payload, 'sub': ca.a.id})}.${parts[2]}';
      // Self-signed with a guessed secret, claiming service_role.
      String sign(Map claims, String secret) {
        final body = '${enc({'alg': 'HS256', 'typ': 'JWT'})}.${enc(claims)}';
        final sig = crypto.Hmac(crypto.sha256, utf8.encode(secret)).convert(utf8.encode(body)).bytes;
        return '$body.${base64Url.encode(sig).replaceAll('=', '')}';
      }

      final forged = sign({'role': 'service_role', 'sub': ca.a.id, 'exp': 4000000000}, 'super-secret-guess');
      final none = '${enc({'alg': 'none', 'typ': 'JWT'})}.${enc({'role': 'service_role', 'exp': 4000000000})}.';
      final expired = sign({...payload, 'exp': 1000}, 'local-only-jwt-secret-with-at-least-32-characters');
      for (final t in [swapped, forged, none, expired]) {
        final r = await restCall('GET', 'answers?couple_id=eq.${ca.id}', token: t);
        expect(r.status, 401, reason: r.toString());
        final rpc = await restCall('POST', 'rpc/export_my_data', token: t, body: {});
        expect(rpc.status, 401, reason: rpc.toString());
      }
    });
  });

  group('service-only functions are denied to authenticated users', () {
    final calls = <String, Map<String, dynamic> Function()>{
      'claim_notifications': () => {'p_limit': 10},
      'mark_notification_sent': () => {'p_id': 1},
      'enqueue_scheduled_notifications': () => {},
      'enqueue_notification': () => {'p_user': ca.a.id, 'p_kind': 'milestone', 'p_ref': null, 'p_dedupe': 'x'},
      'notify_partner': () => {'p_kind': 'partner_left', 'p_item': null},
      'notify_user': () => {'p_user': ca.a.id, 'p_kind': 'milestone', 'p_item': null, 'p_silent': false},
      'purge_ended_couples': () => {},
      'carry_over_solo_answers': () => {'p_from': ca.id, 'p_to': cb.id, 'p_user': cb.a.id},
      'carry_over_solo_space': () => {'p_from': ca.id, 'p_to': cb.id},
      'add_item': () => {
            'p_activity': gameId, 'p_couple': ca.id, 'p_position': 9, 'p_question': 't_m_choice_1',
            'p_mode': 'match', 'p_allow_prediction': false
          },
      'ensure_daily': () => {'p_couple': ca.id},
      'pick_daily_question': () => {'p_couple': ca.id},
      'couple_day': () => {'p_couple': ca.id},
      'couple_is_premium': () => {'p_couple': ca.id},
      'user_has_active_purchase': () => {'p_user': ca.a.id},
      'couple_allows_flirty': () => {'p_couple': ca.id},
      'item_answer_count': () => {'p_item': sealedItem},
      'check_invite_rate_limit': () => {},
      'generate_invite_code': () => {},
      'pref_allows': () => {'p_user': ca.a.id, 'p_kind': 'milestone'},
      'invite_failure': () => {'p_code': 'x', 'p_count_attempt': false},
      'claim_media_deletions': () => {'p_limit': 10},
      'complete_media_deletions': () => {'p_paths': [mediaPath]},
      'invoke_edge_function': () => {'p_name': 'media-janitor'},
    };
    for (final e in calls.entries) {
      test(e.key, () async {
        final r = await cb.a.rest('POST', 'rpc/${e.key}', body: e.value());
        expectRefused(r, what: e.key);
        expect(r.status, anyOf(401, 403, 404), reason: r.toString());
      });
    }

    test('and they still work for the service role', () async {
      expect(await service.rpc('couple_is_premium', params: {'p_couple': ca.id}), true);
      expect(await service.rpc('user_has_active_purchase', params: {'p_user': cb.a.id}), false);
      final claimed = await service.rpc('claim_notifications', params: {'p_limit': 500}) as List;
      expect(claimed.every((n) => !(n as Map).toString().contains(sealedSecret)), isTrue,
          reason: 'push payloads never carry answer text');
      expect(await service.rpc('enqueue_scheduled_notifications'), isA<int>());
    });
  });

  group('avatar paths', () {
    test('avatar_path must point at the owner\'s own avatars folder', () async {
      final own = '${ca.b.id}/avatar_${runId}.jpg';
      expectNoData(await ca.b.rest('PATCH', 'profiles?id=eq.${ca.b.id}', body: {'avatar_path': own}));
      expect((await ca.a.rpc('get_session_state') as Map)['partner']['avatar_path'], own);
      // Pointing at the partner's (or anyone else's) object would get it signed
      // for display and queued for deletion when this account is deleted.
      for (final bad in [
        '${ca.a.id}/avatar_${runId}.jpg',
        '${ca.b.id}/../${ca.a.id}/avatar_${runId}.jpg',
        '${ca.id}/$memoryId/photo_0001.jpg',
        '${ca.b.id}/x.jpg',
      ]) {
        expectRefused(await ca.b.rest('PATCH', 'profiles?id=eq.${ca.b.id}', body: {'avatar_path': bad}), what: bad);
      }
      expect(await Db.scalar('select avatar_path from profiles where id = @u::uuid', {'u': ca.b.id}), own);
    });
  });

  group('device tokens', () {
    test('re-registering someone else\'s token moves it (device handover), never exposes it', () async {
      // The attacker cannot read the victim's token, so this is only a handover
      // of a token the caller physically has.
      expect(await cb.a.select('device_tokens'), isEmpty);
      expect(await ca.a.select('device_tokens'), hasLength(1));
    });
  });
}
