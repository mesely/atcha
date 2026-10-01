// Invite hijacking: brute force, replay of dead codes, races.
import 'dart:math';

import 'package:test/test.dart';

import 'support/harness.dart';

const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
final _r = Random.secure();
String _randomCode() => List.generate(8, (_) => _alphabet[_r.nextInt(_alphabet.length)]).join();

Future<String> _invite(TestUser u) async => ((await u.rpc('create_invite')) as List).first['code'] as String;

void main() {
  setUpHarness();

  test('brute force: after 10 failed guesses per hour → rate_limited, even for a valid code', () async {
    final victim = await newUser('BfVictim');
    final valid = await _invite(victim);
    final attacker = await newUser('BfAttacker');
    for (var i = 0; i < 6; i++) {
      await expectCode(attacker.rpc('accept_invite', {'p_code': _randomCode()}), 'invite_invalid');
    }
    for (var i = 0; i < 4; i++) {
      await expectCode(attacker.rpc('preview_invite', {'p_code': _randomCode()}), 'invite_invalid');
    }
    expect(await Db.scalar('select count(*) from invite_attempts where user_id = @u::uuid and not succeeded',
        {'u': attacker.id}), 10, reason: 'failed attempts must be persisted');
    await expectCode(attacker.rpc('preview_invite', {'p_code': valid}), 'rate_limited');
    await expectCode(attacker.rpc('accept_invite', {'p_code': valid}), 'rate_limited');
    expect((await victim.rpc('get_session_state') as Map)['couple']['status'], 'solo');
    // Attackers cannot reset their counter.
    expectRefused(await attacker.rest('DELETE', 'invite_attempts?user_id=eq.${attacker.id}'));
    // An honest user is unaffected.
    final friend = await newUser('BfFriend');
    expect(((await friend.rpc('accept_invite', {'p_code': valid})) as List).first['restored'], false);
  });

  test('accepting your own invite → invite_own', () async {
    final u = await newUser('OwnInv');
    final code = await _invite(u);
    await expectCode(u.rpc('accept_invite', {'p_code': code}), 'invite_own');
    await expectCode(u.rpc('preview_invite', {'p_code': code}), 'invite_own');
  });

  test('accepting while already connected → already_connected; inviter stays solo', () async {
    final c = await linkedCouple('AlreadyConn');
    final x = await newUser('AlreadyConnX');
    final code = await _invite(x);
    await expectCode(c.b.rpc('accept_invite', {'p_code': code}), 'already_connected');
    expect((await x.rpc('get_session_state') as Map)['couple']['status'], 'solo');
    expect((await c.b.rpc('get_session_state') as Map)['couple']['id'], c.id);
  });

  test('accepting an invite of someone already connected fails', () async {
    final a = await newUser('StaleInvA');
    final code = await _invite(a);
    final b = await newUser('StaleInvB');
    final x = await newUser('StaleInvX');
    final xCode = await _invite(x);
    // A joins X instead; A's own pending code must die with A's solo space.
    await a.rpc('accept_invite', {'p_code': xCode});
    await expectCode(b.rpc('accept_invite', {'p_code': code}), 'invite_invalid');
  });

  test('expired code → invite_expired', () async {
    final a = await newUser('ExpInv');
    final code = await _invite(a);
    await Db.sql("update invites set expires_at = now() - interval '1 minute' where code = @c", {'c': code});
    final b = await newUser('ExpInvB');
    await expectCode(b.rpc('preview_invite', {'p_code': code}), 'invite_invalid');
    await expectCode(b.rpc('accept_invite', {'p_code': code}), 'invite_expired');
    expect((await a.rpc('get_session_state') as Map)['couple']['status'], 'solo');
    expect(await Db.scalar('select status::text from invites where code = @c', {'c': code}), 'expired');
  });

  test('cancelled code → invite_invalid', () async {
    final a = await newUser('CancelInv');
    final code = await _invite(a);
    await a.rpc('cancel_invite');
    expect((await a.rpc('get_session_state') as Map)['pending_invite'], isNull);
    final b = await newUser('CancelInvB');
    await expectCode(b.rpc('accept_invite', {'p_code': code}), 'invite_invalid');
  });

  test('superseded code → invite_invalid; the new one works', () async {
    final a = await newUser('SupInv');
    final old = await _invite(a);
    final fresh = await _invite(a);
    expect(fresh, isNot(old));
    final b = await newUser('SupInvB');
    await expectCode(b.rpc('accept_invite', {'p_code': old}), 'invite_invalid');
    await b.rpc('accept_invite', {'p_code': fresh});
  });

  test('a used code cannot be replayed by a third user', () async {
    final a = await newUser('ReplayA');
    final code = await _invite(a);
    final b = await newUser('ReplayB');
    await b.rpc('accept_invite', {'p_code': code});
    final c = await newUser('ReplayC');
    await expectCode(c.rpc('accept_invite', {'p_code': code}), 'invite_invalid');
    await expectCode(c.rpc('preview_invite', {'p_code': code}), 'invite_invalid');
  });

  test('concurrent acceptance of one code: exactly one wins', () async {
    final a = await newUser('RaceA');
    await a.today();
    final code = await _invite(a);
    final racers = [for (var i = 0; i < 4; i++) await newUser('Racer$i')];
    final results = await Future.wait(racers.map((u) async {
      try {
        await u.rpc('accept_invite', {'p_code': code});
        return 'ok';
      } catch (e) {
        return e.toString();
      }
    }));
    expect(results.where((r) => r == 'ok'), hasLength(1), reason: results.join('\n'));
    for (final r in results.where((r) => r != 'ok')) {
      expect(r, anyOf(contains('invite_invalid'), contains('invite_unavailable')));
    }
    final coupleId = (await a.rpc('get_session_state') as Map)['couple']['id'];
    expect(await Db.scalar('select count(*) from couple_members where couple_id = @c::uuid and left_at is null',
        {'c': coupleId}), 2);
  });

  test('invite rows are private to their creator; codes cannot be enumerated via select', () async {
    final a = await newUser('PrivInv');
    final code = await _invite(a);
    final b = await newUser('PrivInvB');
    expect(await b.select('invites?code=eq.$code'), isEmpty);
    expect(await b.select('invites'), isEmpty);
    expectNoData(await restCall('GET', 'invites?code=eq.$code'), what: 'anon invites');
    expectRefused(await b.rest('POST', 'invites', body: {'couple_id': uuid(), 'created_by': b.id, 'code': 'ABCDEFGH'}));
    expectRefused(await a.rest('PATCH', 'invites?code=eq.$code', body: {'expires_at': '2099-01-01T00:00:00Z'}));
  });

  test('normalization: whitespace, dashes and case only; no look-alike mapping (O-1)', () async {
    Future<String> norm(String? v) async =>
        await Db.scalar('select public.normalize_invite_code(@v)', {'v': v}) as String;
    expect(await norm(' k7qm-2xab\t'), 'K7QM2XAB');
    expect(await norm('k7qm 2x ab'), 'K7QM2XAB');
    // 0/O and 1/I are all outside the alphabet: nothing is mapped.
    expect(await norm('0o1i'), '0O1I');
    expect(await norm(null), '');
    Future<bool> wellFormed(String v) async =>
        await Db.scalar('select public.is_well_formed_invite_code(public.normalize_invite_code(@v))', {'v': v})
            as bool;
    expect(await wellFormed('k7qm-2xab'), true);
    for (final bad in ['K7QM2XA', 'K7QM2XABC', 'K7QM2XA0', 'K7QM2XA1', 'K7QM2XAO', 'K7QM2XAI', 'K7QM2XAİ', 'K7QM.2XA', '']) {
      expect(await wellFormed(bad), false, reason: bad);
    }
  });

  test('a real code still works in any case/spacing; its look-alike typo does not', () async {
    final a = await newUser('NormInv');
    final code = await _invite(a);
    final b = await newUser('NormInvB');
    final p = (await b.rpc('preview_invite', {'p_code': ' ${code.substring(0, 4).toLowerCase()} - ${code.substring(4)} '}))
        as List;
    expect(p.single['inviter_name'], 'NormInv');
    // Replace one character with a look-alike outside the alphabet: never a
    // different valid code, and never silently "fixed" into this one.
    final typo = '${code.substring(0, 7)}0';
    await expectCode(b.rpc('preview_invite', {'p_code': typo}), 'invite_invalid');
  });

  test('malformed codes are refused before lookup and still count toward the limit (O-1)', () async {
    final u = await newUser('Malformed');
    final malformed = <Object?>['ABC', 'ABCDEFGHJ', 'ABCDEFG0', 'ABCDEFGO', 'ABCDEFG1', 'ABCDEFGI', 'ABCDÉFGH', '', null];
    for (final m in malformed.take(5)) {
      await expectCode(u.rpc('preview_invite', {'p_code': m}), 'invite_invalid');
    }
    for (final m in malformed.skip(5)) {
      await expectCode(u.rpc('accept_invite', {'p_code': m}), 'invite_invalid');
    }
    expect(await Db.scalar('select count(*) from invite_attempts where user_id = @u::uuid and not succeeded',
        {'u': u.id}), malformed.length, reason: 'the server cannot tell a typo from a probe');
    await expectCode(u.rpc('preview_invite', {'p_code': 'ABCDEFGH'}), 'invite_invalid');
    await expectCode(u.rpc('preview_invite', {'p_code': 'ABCDEFGH'}), 'rate_limited');
  });

  test('anonymous callers cannot preview or accept', () async {
    final a = await newUser('AnonInv');
    final code = await _invite(a);
    expectRefused(await anonRpc('preview_invite', {'p_code': code}));
    expectRefused(await anonRpc('accept_invite', {'p_code': code}));
  });
}
