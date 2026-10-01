import { assertEquals, assertRejects } from 'jsr:@std/assert@1';
import { b64urlDecode, b64urlEncode, fromUtf8, pemToDer, sha256, toHex, utf8 } from './bytes.ts';
import { JwsError } from './jwt.ts';
import { ecKeyPair, makeTestChain, mintCert } from './testing/x509_builder.ts';
import {
  APPLE_INTERMEDIATE_MARKER_OID,
  APPLE_LEAF_MARKER_OID,
  APPLE_ROOT_CA_G3_SHA256,
  APPLE_X5C_POLICY,
  verifyX5cJws,
  type X5cPolicy,
} from './x5c.ts';
import { parseCertificate } from './asn1.ts';

const policyFor = (rootSha256: string): X5cPolicy => ({
  rootSha256,
  leafOid: APPLE_LEAF_MARKER_OID,
  intermediateOid: APPLE_INTERMEDIATE_MARKER_OID,
});

async function rejectsWith(p: Promise<unknown>, reason: string) {
  const e = await assertRejects(() => p, JwsError);
  assertEquals((e as JwsError).reason, reason);
}

Deno.test('x5c: a valid Apple-shaped chain verifies and returns the payload', async () => {
  const chain = await makeTestChain();
  const jws = await chain.sign({ transactionId: '2000000123', bundleId: 'app.atcha.ios' });
  const payload = await verifyX5cJws(jws, policyFor(chain.rootSha256));
  assertEquals(payload.transactionId, '2000000123');
});

Deno.test("x5c: the parsed test certificates look like Apple's (CA flags, curves, markers)", async () => {
  const chain = await makeTestChain();
  const root = parseCertificate(chain.root);
  const leaf = parseCertificate(chain.leaf);
  assertEquals(root.isCA, true);
  assertEquals(root.keyCurve, '1.3.132.0.34');
  assertEquals(leaf.isCA, false);
  assertEquals(leaf.keyCurve, '1.2.840.10045.3.1.7');
  assertEquals(leaf.extensions.has(APPLE_LEAF_MARKER_OID), true);
});

Deno.test('x5c: tampered payload fails', async () => {
  const chain = await makeTestChain();
  const jws = await chain.sign({ productId: 'atcha_premium_monthly', expiresDate: 1 });
  const [h, p, s] = jws.split('.');
  const forged = JSON.parse(fromUtf8(b64urlDecode(p)));
  forged.expiresDate = 4102444800000;
  const tampered = `${h}.${b64urlEncode(utf8(JSON.stringify(forged)))}.${s}`;
  await rejectsWith(verifyX5cJws(tampered, policyFor(chain.rootSha256)), 'bad_signature');
});

Deno.test('x5c: tampered signature fails', async () => {
  const chain = await makeTestChain();
  const jws = await chain.sign({ a: 1 });
  const sig = b64urlDecode(jws.split('.')[2]);
  sig[10] ^= 0x01;
  const bad = jws.split('.').slice(0, 2).join('.') + '.' + b64urlEncode(sig);
  await rejectsWith(verifyX5cJws(bad, policyFor(chain.rootSha256)), 'bad_signature');
});

Deno.test('x5c: a chain to a different root fails the pin (wrong root)', async () => {
  const chain = await makeTestChain();
  const other = await makeTestChain();
  const jws = await chain.sign({ a: 1 });
  await rejectsWith(verifyX5cJws(jws, policyFor(other.rootSha256)), 'untrusted_root');
  // The production Apple policy never accepts a self-made root.
  await rejectsWith(verifyX5cJws(jws, APPLE_X5C_POLICY), 'untrusted_root');
});

Deno.test('x5c: substituting the pinned root under a foreign intermediate fails', async () => {
  const chain = await makeTestChain();
  const attacker = await makeTestChain();
  // Attacker's leaf + intermediate, but the genuine (pinned) root appended.
  const jws = await attacker.sign({ a: 1 }, { x5c: [attacker.leaf, attacker.intermediate, chain.root] });
  await rejectsWith(verifyX5cJws(jws, policyFor(chain.rootSha256)), 'chain_signature_invalid');
});

Deno.test('x5c: leaf not signed by the intermediate fails', async () => {
  const chain = await makeTestChain();
  const rogueKey = await ecKeyPair('P-384');
  const leafKey = await ecKeyPair('P-256');
  const rogueLeaf = await mintCert({
    subject: 'Test StoreKit Signing',
    issuer: 'Test WWDR', // claims the right issuer name...
    subjectKey: leafKey,
    issuerKey: rogueKey, // ...but is signed by another key
    isCA: false,
    extraOids: [APPLE_LEAF_MARKER_OID],
  });
  const jws = await chain.sign({ a: 1 }, {
    x5c: [rogueLeaf, chain.intermediate, chain.root],
    key: leafKey.privateKey,
  });
  await rejectsWith(verifyX5cJws(jws, policyFor(chain.rootSha256)), 'chain_signature_invalid');
});

Deno.test('x5c: missing Apple marker OIDs fail', async () => {
  const noLeafOid = await makeTestChain({ leafOids: [] });
  await rejectsWith(
    verifyX5cJws(await noLeafOid.sign({ a: 1 }), policyFor(noLeafOid.rootSha256)),
    'leaf_marker_missing',
  );
  const noIntOid = await makeTestChain({ intermediateOids: [] });
  await rejectsWith(
    verifyX5cJws(await noIntOid.sign({ a: 1 }), policyFor(noIntOid.rootSha256)),
    'intermediate_marker_missing',
  );
});

Deno.test('x5c: expired leaf certificate fails', async () => {
  const chain = await makeTestChain({ leafNotAfter: new Date(Date.now() - 1000) });
  await rejectsWith(
    verifyX5cJws(await chain.sign({ a: 1 }), policyFor(chain.rootSha256)),
    'certificate_expired',
  );
});

Deno.test('x5c: alg other than ES256 and missing x5c are rejected', async () => {
  const chain = await makeTestChain();
  await rejectsWith(
    verifyX5cJws(await chain.sign({ a: 1 }, { alg: 'none' }), policyFor(chain.rootSha256)),
    'alg_not_allowed',
  );
  await rejectsWith(
    verifyX5cJws(await chain.sign({ a: 1 }, { x5c: [chain.leaf] }), policyFor(chain.rootSha256)),
    'missing_x5c',
  );
  await rejectsWith(verifyX5cJws('not.a.jws', policyFor(chain.rootSha256)), 'malformed');
});

Deno.test('x5c: Apple Root CA G3 pin is the documented fingerprint', () => {
  assertEquals(
    APPLE_ROOT_CA_G3_SHA256,
    '63:34:3A:BF:B8:9A:6A:03:EB:B5:7E:9B:3F:5F:A7:BE:7C:4F:5C:75:6F:30:17:B3:A8:C4:88:C3:65:3E:91:79'
      .replace(/:/g, '').toLowerCase(),
  );
  assertEquals(APPLE_X5C_POLICY.rootSha256, APPLE_ROOT_CA_G3_SHA256);
});

// Chain produced by an independent encoder (OpenSSL 3: P-384 root and
// intermediate with SKI/AKI/keyUsage/pathlen, P-256 leaf, Apple marker OIDs).
// The leaf key is a throwaway test key used only here.
Deno.test('x5c: verifies an OpenSSL-generated chain (parser interoperability)', async () => {
  const dir = new URL('./testing/fixtures/', import.meta.url);
  const pem = (f: string) => Deno.readTextFile(new URL(f, dir));
  const der = async (f: string) => pemToDer(await pem(f));
  const [leaf, intermediate, root] = await Promise.all([
    der('openssl_leaf.pem'),
    der('openssl_intermediate.pem'),
    der('openssl_root.pem'),
  ]);
  const key = await crypto.subtle.importKey(
    'pkcs8',
    pemToDer(await pem('openssl_leaf_TEST_ONLY.p8')),
    { name: 'ECDSA', namedCurve: 'P-256' },
    false,
    ['sign'],
  );
  const chain = await makeTestChain(); // only used for its JWS signing helper
  const jws = await chain.sign({ ok: true }, { x5c: [leaf, intermediate, root], key });
  const rootSha = toHex(await sha256(root));
  assertEquals(rootSha, '8125a9e98cfd04f2875edd3107c16c485f7474cdc287756149be5d93c5b7c9e2');
  assertEquals((await verifyX5cJws(jws, policyFor(rootSha))).ok, true);
  await rejectsWith(verifyX5cJws(jws, APPLE_X5C_POLICY), 'untrusted_root');
});
