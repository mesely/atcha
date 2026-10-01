// Verification of JWS signed with an x5c certificate chain (Apple StoreKit 2
// transactions, renewal info, App Store Server Notifications V2).
//
// Trust model
// -----------
// Apple signs every JWS with a leaf certificate whose chain is embedded in the
// `x5c` header: [leaf, Apple WWDR intermediate (G6), Apple Root CA - G3].
// We accept a JWS only if ALL of the following hold:
//   1. The last certificate in x5c is byte-for-byte the pinned root: its
//      SHA-256 fingerprint equals APPLE_ROOT_CA_G3_SHA256 (constant-time compare).
//      The pin replaces a trust store — no other root is ever accepted.
//   2. Every certificate is signed by the next one (WebCrypto verify over the
//      TBSCertificate), issuer/subject names chain, and every issuing
//      certificate is a CA (basicConstraints cA=TRUE). The root is self-signed.
//   3. Every certificate is within its validity window at verification time.
//   4. Apple's marker extensions are present: leaf has OID
//      1.2.840.113635.100.6.11.1 and the intermediate has 1.2.840.113635.100.6.2.1.
//   5. The JWS header alg is ES256 and the signature verifies with the leaf key.
//
// Apple Root CA - G3 (https://www.apple.com/certificateauthority/AppleRootCA-G3.cer)
//   SHA-256: 63:34:3A:BF:B8:9A:6A:03:EB:B5:7E:9B:3F:5F:A7:BE:7C:4F:5C:75:6F:30:17:B3:A8:C4:88:C3:65:3E:91:79
//   Valid until 2039-04-30. If Apple ever rotates the root, update the pin here
//   after checking the new certificate from apple.com/certificateauthority.
//   To re-derive: `openssl x509 -inform der -in AppleRootCA-G3.cer -noout -fingerprint -sha256`.
//
// Revocation (OCSP) is not checked: Edge Functions cannot do OCSP cheaply and
// every JWS we act on is either fetched from the App Store Server API over TLS
// or re-fetched from it before state changes.

import { ecdsaDerToRaw, parseCertificate, type X509Certificate } from './asn1.ts';
import { b64Decode, type Bytes, sha256, toHex } from './bytes.ts';
import { decodeJws, JwsError, verifyJwsSignature } from './jwt.ts';
import { timingSafeEqual } from './timing_safe.ts';

export const APPLE_ROOT_CA_G3_SHA256 = '63343abfb89a6a03ebb57e9b3f5fa7be7c4f5c756f3017b3a8c488c3653e9179';
export const APPLE_LEAF_MARKER_OID = '1.2.840.113635.100.6.11.1';
export const APPLE_INTERMEDIATE_MARKER_OID = '1.2.840.113635.100.6.2.1';

export interface X5cPolicy {
  /** Lowercase hex SHA-256 of the DER root certificate that must terminate the chain. */
  rootSha256: string;
  leafOid?: string;
  intermediateOid?: string;
  /** Verification time; defaults to now. */
  now?: () => Date;
}

export const APPLE_X5C_POLICY: X5cPolicy = {
  rootSha256: APPLE_ROOT_CA_G3_SHA256,
  leafOid: APPLE_LEAF_MARKER_OID,
  intermediateOid: APPLE_INTERMEDIATE_MARKER_OID,
};

export type JwsVerifier = (jws: string) => Promise<Record<string, unknown>>;

const CURVES: Record<string, { name: string; size: number }> = {
  '1.2.840.10045.3.1.7': { name: 'P-256', size: 32 },
  '1.3.132.0.34': { name: 'P-384', size: 48 },
  '1.3.132.0.35': { name: 'P-521', size: 66 },
};

const SIG_ALGS: Record<string, { kind: 'ec' | 'rsa'; hash: string }> = {
  '1.2.840.10045.4.3.2': { kind: 'ec', hash: 'SHA-256' },
  '1.2.840.10045.4.3.3': { kind: 'ec', hash: 'SHA-384' },
  '1.2.840.10045.4.3.4': { kind: 'ec', hash: 'SHA-512' },
  '1.2.840.113549.1.1.11': { kind: 'rsa', hash: 'SHA-256' },
  '1.2.840.113549.1.1.12': { kind: 'rsa', hash: 'SHA-384' },
  '1.2.840.113549.1.1.13': { kind: 'rsa', hash: 'SHA-512' },
};

const EC_KEY = '1.2.840.10045.2.1';
const RSA_KEY = '1.2.840.113549.1.1.1';

function sameBytes(a: Uint8Array, b: Uint8Array): boolean {
  if (a.length !== b.length) return false;
  for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) return false;
  return true;
}

/** Verifies that `cert` was signed by `issuer`'s key. */
async function verifyCertSignature(cert: X509Certificate, issuer: X509Certificate): Promise<boolean> {
  const alg = SIG_ALGS[cert.signatureAlgorithm];
  if (!alg) return false;
  if (alg.kind === 'ec') {
    if (issuer.keyAlgorithm !== EC_KEY || !issuer.keyCurve) return false;
    const curve = CURVES[issuer.keyCurve];
    if (!curve) return false;
    const key = await crypto.subtle.importKey(
      'spki',
      issuer.spki,
      { name: 'ECDSA', namedCurve: curve.name },
      false,
      [
        'verify',
      ],
    );
    const raw = ecdsaDerToRaw(cert.signature, curve.size);
    return crypto.subtle.verify({ name: 'ECDSA', hash: alg.hash }, key, raw, cert.tbs);
  }
  if (issuer.keyAlgorithm !== RSA_KEY) return false;
  const key = await crypto.subtle.importKey(
    'spki',
    issuer.spki,
    { name: 'RSASSA-PKCS1-v1_5', hash: alg.hash },
    false,
    [
      'verify',
    ],
  );
  return crypto.subtle.verify({ name: 'RSASSA-PKCS1-v1_5' }, key, cert.signature, cert.tbs);
}

/**
 * Verifies a compact JWS whose `x5c` header chains to the pinned root and
 * returns its payload. Throws JwsError on any failure.
 */
export async function verifyX5cJws(jws: string, policy: X5cPolicy): Promise<Record<string, unknown>> {
  const decoded = decodeJws(jws);
  if (decoded.header.alg !== 'ES256') throw new JwsError('alg_not_allowed');
  const x5c = decoded.header.x5c;
  if (!Array.isArray(x5c) || x5c.length < 2 || x5c.length > 5 || !x5c.every((c) => typeof c === 'string')) {
    throw new JwsError('missing_x5c');
  }

  let chain: X509Certificate[];
  try {
    chain = (x5c as string[]).map((c) => parseCertificate(b64Decode(c) as Bytes));
  } catch {
    throw new JwsError('bad_certificate');
  }

  const root = chain[chain.length - 1];
  const rootFingerprint = toHex(await sha256(root.der));
  if (!timingSafeEqual(rootFingerprint, policy.rootSha256.toLowerCase().replace(/:/g, ''))) {
    throw new JwsError('untrusted_root');
  }

  const at = (policy.now ?? (() => new Date()))().getTime();
  for (const cert of chain) {
    if (at < cert.notBefore.getTime() || at > cert.notAfter.getTime()) {
      throw new JwsError('certificate_expired');
    }
  }

  for (let i = 0; i < chain.length; i++) {
    const cert = chain[i];
    const issuer = chain[Math.min(i + 1, chain.length - 1)];
    if (i > 0 && !cert.isCA) throw new JwsError('issuer_not_ca');
    if (!sameBytes(cert.issuer, issuer.subject)) throw new JwsError('name_chain_broken');
    let ok = false;
    try {
      ok = await verifyCertSignature(cert, issuer);
    } catch {
      ok = false;
    }
    if (!ok) throw new JwsError('chain_signature_invalid');
  }

  if (policy.leafOid && !chain[0].extensions.has(policy.leafOid)) throw new JwsError('leaf_marker_missing');
  if (policy.intermediateOid && !chain[1].extensions.has(policy.intermediateOid)) {
    throw new JwsError('intermediate_marker_missing');
  }

  const leaf = chain[0];
  if (leaf.keyAlgorithm !== EC_KEY || leaf.keyCurve !== '1.2.840.10045.3.1.7') {
    throw new JwsError('leaf_key_not_p256');
  }
  const leafKey = await crypto.subtle.importKey(
    'spki',
    leaf.spki,
    { name: 'ECDSA', namedCurve: 'P-256' },
    false,
    [
      'verify',
    ],
  );
  await verifyJwsSignature(decoded, leafKey, 'ES256');
  return decoded.payload;
}

export function x5cVerifier(policy: X5cPolicy): JwsVerifier {
  return (jws) => verifyX5cJws(jws, policy);
}
