// The relationship start date is shared couple data (MVP P0): the joiner
// never overwrites it, and both partners read the same date back.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  Future<Map> session(TestUser u) async =>
      await u.rpc('get_session_state') as Map;

  Future<String> invite(TestUser u) async =>
      ((await u.rpc('create_invite')) as List).first['code'] as String;

  test('inviter date survives a joiner who finishes onboarding without one', () async {
    final a = await newUser('ShareA');
    final b = await newUser('ShareB');
    // A is still onboarding: the date reaches the couple when A leaves the
    // date step, before any invite exists.
    await a.rpc('save_onboarding_couple', {
      'p_relationship_start': '2021-06-12',
      'p_long_distance': true,
      'p_timezone': tz,
    });
    final code = await invite(a);
    // B joins while A still waits on the invite screen (not onboarded).
    await b.rpc('accept_invite', {'p_code': code});
    // B finishes onboarding with no date and default long distance.
    await b.rpc('complete_onboarding', {
      'p_display_name': 'Berk',
      'p_relationship_start': null,
      'p_long_distance': false,
      'p_timezone': tz,
    });
    for (final u in [a, b]) {
      final s = await session(u);
      expect(s['couple']['status'], 'active');
      expect(s['couple']['relationship_start'], '2021-06-12', reason: u.email);
      expect(s['couple']['long_distance'], true, reason: u.email);
    }
    // A finishes afterwards; nothing changes.
    await a.rpc('complete_onboarding', {
      'p_display_name': 'Ayla',
      'p_relationship_start': '2021-06-12',
      'p_long_distance': true,
      'p_timezone': tz,
    });
    expect((await session(b))['couple']['relationship_start'], '2021-06-12');
  });

  test('an onboarded inviter: a joiner sending a date of their own cannot replace it', () async {
    final a = await newUser('ShareC');
    final b = await newUser('ShareD');
    await a.rpc('complete_onboarding', {
      'p_display_name': 'Cem',
      'p_relationship_start': '2019-03-01',
      'p_long_distance': false,
      'p_timezone': tz,
    });
    final code = await invite(a);
    await b.rpc('accept_invite', {'p_code': code});
    await b.rpc('complete_onboarding', {
      'p_display_name': 'Deniz',
      'p_relationship_start': '2026-01-01',
      'p_long_distance': true,
      'p_timezone': tz,
    });
    await b.rpc('save_onboarding_couple', {'p_relationship_start': '2025-01-01'});
    for (final u in [a, b]) {
      final s = await session(u);
      expect(s['couple']['relationship_start'], '2019-03-01', reason: u.email);
      expect(s['couple']['long_distance'], false, reason: u.email);
    }
  });

  test('a couple without a date: the joiner may fill it, once', () async {
    final a = await newUser('ShareE');
    final b = await newUser('ShareF');
    await a.rpc('complete_onboarding', {'p_display_name': 'Ece', 'p_timezone': tz});
    final code = await invite(a);
    await b.rpc('accept_invite', {'p_code': code});
    expect((await session(b))['couple']['relationship_start'], isNull);
    await b.rpc('complete_onboarding', {
      'p_display_name': 'Fırat',
      'p_relationship_start': '2022-09-09',
      'p_timezone': tz,
    });
    expect((await session(a))['couple']['relationship_start'], '2022-09-09');
    await a.rpc('complete_onboarding', {
      'p_display_name': 'Ece',
      'p_relationship_start': '2010-01-01',
      'p_timezone': tz,
    });
    expect((await session(b))['couple']['relationship_start'], '2022-09-09');
  });

  test('save_onboarding_couple on a solo couple writes as given, null clears', () async {
    final a = await newUser('ShareG');
    await a.rpc('save_onboarding_couple', {'p_relationship_start': '2018-08-08', 'p_timezone': tz});
    expect((await session(a))['couple']['relationship_start'], '2018-08-08');
    expect((await session(a))['couple']['status'], 'solo');
    await a.rpc('save_onboarding_couple', {'p_relationship_start': null});
    expect((await session(a))['couple']['relationship_start'], isNull);
    await expectCode(a.rpc('save_onboarding_couple', {'p_relationship_start': '1900-01-01'}), 'invalid_date');
  });

  test('save_onboarding_couple needs a session', () async {
    final r = await anonRpc('save_onboarding_couple', {'p_relationship_start': '2020-01-01'});
    expectRefused(r, what: 'anon save_onboarding_couple');
  });
}
