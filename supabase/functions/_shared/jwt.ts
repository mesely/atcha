// JWT / JWS helpers on WebCrypto: ES256 and RS256 signing (App Store Server API
// auth, Google service-account assertions) and compact-JWS parsing/verification.

import { b64urlDecode, b64urlEncode, type Bytes, fromUtf8, pemToDer, utf8 } from './bytes.ts';

export type JwtAlg = 'ES256' | 'RS256';

export class JwsError extends Error {
  constructor(public readonly reason: string) {
    super(`jws_${reason}`);
  }
}

const ALGS: Record<
  JwtAlg,
  { importParams: EcKeyImportParams | RsaHashedImportParams; signParams: EcdsaParams | AlgorithmIdentifier }
> = {
  ES256: {
    importParams: { name: 'ECDSA', namedCurve: 'P-256' },
    signParams: { name: 'ECDSA', hash: 'SHA-256' },
  },
  RS256: {
    importParams: { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    signParams: { name: 'RSASSA-PKCS1-v1_5' },
  },
};

/** Imports a PKCS#8 PEM private key (Apple .p8, Google service-account `private_key`). */
export function importPrivateKeyPem(pem: string, alg: JwtAlg): Promise<CryptoKey> {
  let der: Bytes;
  try {
    der = pemToDer(pem);
  } catch {
    throw new JwsError('invalid_private_key');
  }
  return crypto.subtle.importKey('pkcs8', der, ALGS[alg].importParams, false, ['sign']).catch(() => {
    throw new JwsError('invalid_private_key');
  });
}

export async function signJwt(
  header: Record<string, unknown>,
  payload: Record<string, unknown>,
  key: CryptoKey,
  alg: JwtAlg,
): Promise<string> {
  const h = b64urlEncode(utf8(JSON.stringify({ ...header, alg })));
  const p = b64urlEncode(utf8(JSON.stringify(payload)));
  const input = `${h}.${p}`;
  // WebCrypto ECDSA already produces the JOSE (IEEE P1363 r||s) form.
  const sig = new Uint8Array(await crypto.subtle.sign(ALGS[alg].signParams, key, utf8(input)));
  return `${input}.${b64urlEncode(sig)}`;
}

export interface DecodedJws {
  header: Record<string, unknown>;
  payload: Record<string, unknown>;
  signingInput: Bytes;
  signature: Bytes;
}

/** Parses a compact JWS WITHOUT verifying it. Callers must verify before trusting anything. */
export function decodeJws(jws: string): DecodedJws {
  if (typeof jws !== 'string' || jws.length > 64 * 1024) throw new JwsError('malformed');
  const parts = jws.split('.');
  if (parts.length !== 3 || !parts[0] || !parts[1] || !parts[2]) throw new JwsError('malformed');
  try {
    const header = JSON.parse(fromUtf8(b64urlDecode(parts[0])));
    const payload = JSON.parse(fromUtf8(b64urlDecode(parts[1])));
    if (!isObject(header) || !isObject(payload)) throw new Error();
    return {
      header,
      payload,
      signingInput: utf8(`${parts[0]}.${parts[1]}`),
      signature: b64urlDecode(parts[2]),
    };
  } catch {
    throw new JwsError('malformed');
  }
}

export async function verifyJwsSignature(decoded: DecodedJws, key: CryptoKey, alg: JwtAlg): Promise<void> {
  if (decoded.header.alg !== alg) throw new JwsError('alg_mismatch');
  if (alg === 'ES256' && decoded.signature.length !== 64) throw new JwsError('bad_signature');
  const ok = await crypto.subtle.verify(ALGS[alg].signParams, key, decoded.signature, decoded.signingInput);
  if (!ok) throw new JwsError('bad_signature');
}

export function isObject(v: unknown): v is Record<string, unknown> {
  return typeof v === 'object' && v !== null && !Array.isArray(v);
}
