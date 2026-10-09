import { assertEquals, assertThrows } from 'jsr:@std/assert@1';
import { UpstreamError } from './errors.ts';
import {
  allowedProductIds,
  applyStoreUpdate,
  bindPurchase,
  type StoreSnapshot,
  toWrite,
} from './purchases.ts';
import { envOf, MemoryPurchaseRepo } from './testing/fakes.ts';

const NOW = new Date('2026-10-01T12:00:00Z');
const snap = (o: Partial<StoreSnapshot> = {}): StoreSnapshot => ({
  platform: 'play_store',
  storeRef: 'token-A',
  productId: 'atcha_plus_yearly',
  status: 'active',
  autoRenewing: true,
  expiresAt: '2027-10-01T12:00:00.000Z',
  environment: 'production',
  summary: {},
  ...o,
});

Deno.test('product ids: env list with default', () => {
  // Atcha+ ids, and the earlier ones so purchases from before 1.0.2 still verify.
  assertEquals([...allowedProductIds(envOf({}))], [
    'atcha_plus_monthly',
    'atcha_plus_yearly',
    'atcha_premium_monthly',
    'atcha_premium_yearly',
  ]);
  assertEquals([...allowedProductIds(envOf({ ATCHA_PRODUCT_IDS: ' a , b,,' }))], ['a', 'b']);
});

Deno.test('bindPurchase: first caller owns the receipt; others get receipt_in_use', async () => {
  const repo = new MemoryPurchaseRepo();
  const row = toWrite(snap(), NOW);
  assertEquals((await bindPurchase(repo, 'user-1', row)).ok, true);
  assertEquals(await bindPurchase(repo, 'user-2', row), { ok: false, error: 'receipt_in_use' });
  // Same owner re-verifying (restore) updates in place.
  const again = await bindPurchase(repo, 'user-1', { ...row, status: 'cancelled' });
  assertEquals(again.ok, true);
  assertEquals(repo.rows.length, 1);
  assertEquals(repo.rows[0].status, 'cancelled');
  assertEquals(repo.rows[0].user_id, 'user-1');
});

Deno.test('bindPurchase: losing an insert race re-applies the ownership rule', async () => {
  const repo = new MemoryPurchaseRepo();
  const row = toWrite(snap(), NOW);
  const realFind = repo.findByRef.bind(repo);
  let first = true;
  repo.findByRef = (p, r) => {
    if (first) {
      first = false;
      // Another request inserts between our select and insert.
      repo.rows.push({ ...row, id: 'other', user_id: 'user-2' });
      return Promise.resolve(null);
    }
    return realFind(p, r);
  };
  assertEquals(await bindPurchase(repo, 'user-1', row), { ok: false, error: 'receipt_in_use' });
});

Deno.test('toWrite: refuses granting statuses without an expiry and pending purchases', () => {
  assertThrows(() => toWrite(snap({ expiresAt: null }), NOW), UpstreamError);
  assertThrows(() => toWrite(snap({ status: 'pending' }), NOW));
  assertEquals(toWrite(snap({ status: 'expired', expiresAt: null }), NOW).status, 'expired');
});

Deno.test('applyStoreUpdate: updates known purchases, ignores unknown, links Google upgrades', async () => {
  const repo = new MemoryPurchaseRepo();
  await bindPurchase(repo, 'user-1', toWrite(snap(), NOW));
  assertEquals(await applyStoreUpdate(repo, snap({ status: 'grace' }), NOW), 'updated');
  assertEquals(repo.rows[0].status, 'grace');
  assertEquals(await applyStoreUpdate(repo, snap({ storeRef: 'unknown' }), NOW), 'unknown');
  assertEquals(
    await applyStoreUpdate(repo, snap({ storeRef: 'token-B', linkedStoreRef: 'token-A' }), NOW),
    'linked',
  );
  const b = repo.rows.find((r) => r.store_ref === 'token-B')!;
  assertEquals(b.user_id, 'user-1');
  assertEquals(repo.rows.find((r) => r.store_ref === 'token-A')!.status, 'expired');
  assertEquals(await applyStoreUpdate(repo, snap({ status: 'pending' }), NOW), 'pending');
});
