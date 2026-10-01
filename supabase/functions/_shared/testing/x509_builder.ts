// TEST-ONLY: mints throwaway X.509 certificate chains with WebCrypto so the
// x5c verifier can be exercised end-to-end (valid chain, tampering, wrong
// root, missing Apple marker OIDs, expiry). Never imported by function code.

import { ecdsaRawToDer } from '../asn1.ts';
import { b64Encode, b64urlEncode, type Bytes, concat, sha256, toHex, utf8 } from '../bytes.ts';
import { APPLE_INTERMEDIATE_MARKER_OID, APPLE_LEAF_MARKER_OID } from '../x5c.ts';

function len(n: number): number[] {
  if (n < 0x80) return [n];
  const out: number[] = [];
  while (n > 0) {
    out.unshift(n & 0xff);
    n = Math.floor(n / 256);
  }
  return [0x80 | out.length, ...out];
}

export function tlv(tag: number, ...content: Uint8Array[]): Bytes {
  const body = concat(...content);
  return concat(Uint8Array.of(tag, ...len(body.length)), body);
}

const seq = (...c: Uint8Array[]) => tlv(0x30, ...c);

export function oid(dotted: string): Bytes {
  const parts = dotted.split('.').map(Number);
  const out: number[] = [40 * parts[0] + parts[1]];
  for (const p of parts.slice(2)) {
    const stack = [p & 0x7f];
    let v = Math.floor(p / 128);
    while (v > 0) {
      stack.unshift((v & 0x7f) | 0x80);
      v = Math.floor(v / 128);
    }
    out.push(...stack);
  }
  return tlv(0x06, Uint8Array.from(out));
}

function time(d: Date): Bytes {
  const p = (n: number) => String(n).padStart(2, '0');
  const body = `${p(d.getUTCMonth() + 1)}${p(d.getUTCDate())}${p(d.getUTCHours())}${p(d.getUTCMinutes())}${
    p(d.getUTCSeconds())
  }Z`;
  const y = d.getUTCFullYear();
  return y >= 2050 ? tlv(0x18, utf8(`${y}${body}`)) : tlv(0x17, utf8(`${String(y).slice(2)}${body}`));
}

function name(cn: string): Bytes {
  return seq(tlv(0x31, seq(oid('2.5.4.3'), tlv(0x0c, utf8(cn)))));
}

export interface KeyPair {
  privateKey: CryptoKey;
  publicKey: CryptoKey;
  curve: 'P-256' | 'P-384';
}

export async function ecKeyPair(curve: 'P-256' | 'P-384' = 'P-256'): Promise<KeyPair> {
  const kp = await crypto.subtle.generateKey({ name: 'ECDSA', namedCurve: curve }, true, ['sign', 'verify']);
  return { privateKey: kp.privateKey, publicKey: kp.publicKey, curve };
}

export interface CertSpec {
  subject: string;
  issuer: string;
  subjectKey: KeyPair;
  issuerKey: KeyPair;
  isCA: boolean;
  extraOids?: string[];
  notBefore?: Date;
  notAfter?: Date;
  serial?: number;
}

export async function mintCert(spec: CertSpec): Promise<Bytes> {
  const sha = spec.issuerKey.curve === 'P-384' ? 'SHA-384' : 'SHA-256';
  const sigAlg = seq(oid(sha === 'SHA-384' ? '1.2.840.10045.4.3.3' : '1.2.840.10045.4.3.2'));
  const spki = new Uint8Array(await crypto.subtle.exportKey('spki', spec.subjectKey.publicKey));
  const exts: Bytes[] = [];
  if (spec.isCA) {
    exts.push(
      seq(oid('2.5.29.19'), tlv(0x01, Uint8Array.of(0xff)), tlv(0x04, seq(tlv(0x01, Uint8Array.of(0xff))))),
    );
  }
  for (const o of spec.extraOids ?? []) exts.push(seq(oid(o), tlv(0x04, Uint8Array.of(0x05, 0x00))));
  const tbs = seq(
    tlv(0xa0, tlv(0x02, Uint8Array.of(2))),
    tlv(0x02, Uint8Array.of(spec.serial ?? 1)),
    sigAlg,
    name(spec.issuer),
    seq(
      time(spec.notBefore ?? new Date(Date.now() - 86400_000)),
      time(spec.notAfter ?? new Date(Date.now() + 365 * 86400_000)),
    ),
    name(spec.subject),
    spki,
    ...(exts.length ? [tlv(0xa3, seq(...exts))] : []),
  );
  const raw = new Uint8Array(
    await crypto.subtle.sign({ name: 'ECDSA', hash: sha }, spec.issuerKey.privateKey, tbs),
  );
  return seq(tbs, sigAlg, tlv(0x03, Uint8Array.of(0), ecdsaRawToDer(raw)));
}

export interface TestChain {
  rootKey: KeyPair;
  intermediateKey: KeyPair;
  leafKey: KeyPair;
  root: Bytes;
  intermediate: Bytes;
  leaf: Bytes;
  rootSha256: string;
  /** Signs a payload as an Apple-style x5c JWS with this chain. */
  sign(
    payload: Record<string, unknown>,
    opts?: { x5c?: Bytes[]; key?: CryptoKey; alg?: string },
  ): Promise<string>;
}

export interface ChainOptions {
  leafOids?: string[];
  intermediateOids?: string[];
  leafNotAfter?: Date;
}

/** Apple-shaped chain: P-384 root and intermediate, P-256 leaf, Apple marker OIDs. */
export async function makeTestChain(opts: ChainOptions = {}): Promise<TestChain> {
  const rootKey = await ecKeyPair('P-384');
  const intermediateKey = await ecKeyPair('P-384');
  const leafKey = await ecKeyPair('P-256');
  const root = await mintCert({
    subject: 'Test Root CA',
    issuer: 'Test Root CA',
    subjectKey: rootKey,
    issuerKey: rootKey,
    isCA: true,
  });
  const intermediate = await mintCert({
    subject: 'Test WWDR',
    issuer: 'Test Root CA',
    subjectKey: intermediateKey,
    issuerKey: rootKey,
    isCA: true,
    extraOids: opts.intermediateOids ?? [APPLE_INTERMEDIATE_MARKER_OID],
    serial: 2,
  });
  const leaf = await mintCert({
    subject: 'Test StoreKit Signing',
    issuer: 'Test WWDR',
    subjectKey: leafKey,
    issuerKey: intermediateKey,
    isCA: false,
    extraOids: opts.leafOids ?? [APPLE_LEAF_MARKER_OID],
    notAfter: opts.leafNotAfter,
    serial: 3,
  });
  const rootSha256 = toHex(await sha256(root));
  return {
    rootKey,
    intermediateKey,
    leafKey,
    root,
    intermediate,
    leaf,
    rootSha256,
    async sign(payload, o = {}) {
      const header = {
        alg: o.alg ?? 'ES256',
        x5c: (o.x5c ?? [leaf, intermediate, root]).map((c) => b64Encode(c)),
      };
      const input = `${b64urlEncode(utf8(JSON.stringify(header)))}.${
        b64urlEncode(utf8(JSON.stringify(payload)))
      }`;
      const sig = new Uint8Array(
        await crypto.subtle.sign(
          { name: 'ECDSA', hash: 'SHA-256' },
          o.key ?? leafKey.privateKey,
          utf8(input),
        ),
      );
      return `${input}.${b64urlEncode(sig)}`;
    },
  };
}

/** PKCS#8 PEM for a freshly generated key (Apple .p8 / Google service-account style). */
export async function pkcs8Pem(key: CryptoKey): Promise<string> {
  const der = new Uint8Array(await crypto.subtle.exportKey('pkcs8', key));
  const b64 = b64Encode(der).replace(/(.{64})/g, '$1\n');
  return `-----BEGIN PRIVATE KEY-----\n${b64}\n-----END PRIVATE KEY-----\n`;
}

export async function rsaKeyPair(): Promise<CryptoKeyPair> {
  return await crypto.subtle.generateKey(
    {
      name: 'RSASSA-PKCS1-v1_5',
      modulusLength: 2048,
      publicExponent: Uint8Array.of(1, 0, 1),
      hash: 'SHA-256',
    },
    true,
    ['sign', 'verify'],
  );
}
