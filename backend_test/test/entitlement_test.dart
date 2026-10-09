// Entitlements: one partner purchases → the couple is premium.
import 'package:test/test.dart';

import 'support/harness.dart';

void main() {
  setUpHarness();

  test('no purchase → not premium; premium questions unreadable', () async {
    final c = await freeCouple('EntNone');
    final e = await c.b.rpc('my_entitlement') as Map;
    expect(e['is_premium'], false);
    expect(e['purchased_by_me'], false);
    expect(e['purchased_by_partner'], false);
    expect(await c.b.select('questions?pack_id=eq.t_premium'), isEmpty);
    expect(await c.b.select('content_packs?id=eq.t_premium'), hasLength(1), reason: 'pack metadata stays visible');
  });

  test('purchase by A → B sees is_premium + purchased_by_partner; premium rows readable', () async {
    final c = await linkedCouple('EntPaid');
    await grantPremium(c.a);
    final eb = await c.b.rpc('my_entitlement') as Map;
    expect(eb['is_premium'], true);
    expect(eb['purchased_by_partner'], true);
    expect(eb['purchased_by_me'], false);
    expect(eb['product_id'], 'atcha_plus_monthly');
    expect(eb['will_renew'], true);
    expect(eb.containsKey('store_payload'), isFalse);
    final ea = await c.a.rpc('my_entitlement') as Map;
    expect(ea['purchased_by_me'], true);
    expect(await c.b.select('questions?pack_id=eq.t_premium'), hasLength(2));
    // Clients still cannot see the purchase rows.
    expectNoData(await c.b.rest('GET', 'purchases'), what: 'purchases select');
    expectNoData(await c.a.rest('GET', 'purchases'), what: 'own purchases select');
  });

  test('expired purchase → not premium', () async {
    final c = await freeCouple('EntExp');
    await grantPremium(c.a, validFor: const Duration(days: -1));
    expect((await c.b.rpc('my_entitlement') as Map)['is_premium'], false);
    expect(await c.b.select('questions?pack_id=eq.t_premium'), isEmpty);
    await expectCode(c.a.rpc('start_game', {'p_game_type': 't_match', 'p_pack': 't_premium'}), 'premium_required');
  });

  test('refunded / revoked purchases are not premium; cancelled stays premium until expiry', () async {
    final c = await freeCouple('EntStat');
    await grantPremium(c.a, status: 'refunded');
    expect((await c.b.rpc('my_entitlement') as Map)['is_premium'], false);
    await grantPremium(c.a, status: 'cancelled');
    final e = await c.b.rpc('my_entitlement') as Map;
    expect(e['is_premium'], true);
    expect(e['will_renew'], false);
  });

  test('premium follows the purchaser: leaving removes premium from the old couple', () async {
    final c = await linkedCouple('EntLeave');
    await grantPremium(c.a);
    await c.b.rpc('leave_couple');
    await c.b.today();
    expect((await c.b.rpc('my_entitlement') as Map)['is_premium'], false);
    expect((await c.a.rpc('my_entitlement') as Map)['is_premium'], true);
  });

  test('the purchaser carries Atcha+ into a new couple; an expired one carries nothing', () async {
    Future<TestUser> repair(TestUser a, String label) async {
      final c = await newUser(label);
      await a.today();
      final code = ((await a.rpc('create_invite')) as List).first['code'] as String;
      await c.rpc('accept_invite', {'p_code': code});
      return c;
    }

    final paid = await linkedCouple('EntCarry');
    await grantPremium(paid.a);
    await paid.b.rpc('leave_couple');
    final newPartner = await repair(paid.a, 'EntCarryC');
    final e = await newPartner.rpc('my_entitlement') as Map;
    expect(e['is_premium'], true);
    expect(e['purchased_by_partner'], true);
    expect((await paid.b.rpc('my_entitlement') as Map)['is_premium'], false);

    final lapsed = await linkedCouple('EntLapsed');
    await grantPremium(lapsed.a, validFor: const Duration(days: -1));
    await lapsed.b.rpc('leave_couple');
    final other = await repair(lapsed.a, 'EntLapsedC');
    // 1.0.3: the new couple gets its own three-day preview, but no purchase
    // carries over.
    final carried = await other.rpc('my_entitlement') as Map;
    expect(carried['is_paid'], false);
    expect(carried['access'], 'preview');
    expect((await lapsed.a.rpc('my_entitlement') as Map)['is_paid'], false);
  });

  test('clients cannot write purchases (entitlement spoofing)', () async {
    final u = await newUser('EntSpoof');
    final r = await u.rest('POST', 'purchases', body: {
      'user_id': u.id,
      'platform': 'app_store',
      'product_id': 'atcha_plus_monthly',
      'store_ref': 'fake-${uuid()}',
      'status': 'active',
      'expires_at': '2099-01-01T00:00:00Z',
    });
    expectRefused(r, what: 'insert purchase');
    expect((await u.rpc('my_entitlement') as Map)['is_premium'], false);
    // Premium is never a client-side flag: profile/couple have no such column to set.
    expectRefused(await u.rest('PATCH', 'profiles?id=eq.${u.id}', body: {'is_premium': true}));
  });
}
