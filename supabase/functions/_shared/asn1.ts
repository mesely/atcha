// Minimal, strict DER reader and X.509 certificate parser — just enough to
// verify Apple's x5c certificate chains with WebCrypto. No dependency on a
// third-party ASN.1 library.

import type { Bytes } from './bytes.ts';

export const TAG = {
  BOOLEAN: 0x01,
  INTEGER: 0x02,
  BIT_STRING: 0x03,
  OCTET_STRING: 0x04,
  NULL: 0x05,
  OID: 0x06,
  UTC_TIME: 0x17,
  GENERALIZED_TIME: 0x18,
  SEQUENCE: 0x30,
  CTX0: 0xa0,
  CTX3: 0xa3,
} as const;

export interface Tlv {
  tag: number;
  /** Full encoding (tag + length + content). */
  raw: Bytes;
  content: Bytes;
  /** Offset just past this element in the parent buffer. */
  next: number;
}

export class Asn1Error extends Error {
  constructor(reason: string) {
    super(`asn1_${reason}`);
  }
}

export function readTlv(buf: Bytes, offset = 0): Tlv {
  if (offset + 2 > buf.length) throw new Asn1Error('truncated');
  const tag = buf[offset];
  if ((tag & 0x1f) === 0x1f) throw new Asn1Error('high_tag_unsupported');
  let len = buf[offset + 1];
  let p = offset + 2;
  if (len & 0x80) {
    const n = len & 0x7f;
    if (n === 0 || n > 4) throw new Asn1Error('bad_length');
    if (p + n > buf.length) throw new Asn1Error('truncated');
    len = 0;
    for (let i = 0; i < n; i++) len = len * 256 + buf[p + i];
    p += n;
    if (len < 0x80) throw new Asn1Error('non_minimal_length');
  }
  if (p + len > buf.length) throw new Asn1Error('truncated');
  return { tag, raw: buf.subarray(offset, p + len), content: buf.subarray(p, p + len), next: p + len };
}

export function children(node: Tlv): Tlv[] {
  if ((node.tag & 0x20) === 0) throw new Asn1Error('not_constructed');
  const out: Tlv[] = [];
  let p = 0;
  while (p < node.content.length) {
    const c = readTlv(node.content, p);
    out.push(c);
    p = c.next;
  }
  return out;
}

function expect(node: Tlv | undefined, tag: number): Tlv {
  if (!node || node.tag !== tag) throw new Asn1Error(`expected_tag_${tag.toString(16)}`);
  return node;
}

export function decodeOid(content: Uint8Array): string {
  if (content.length === 0) throw new Asn1Error('empty_oid');
  const parts: number[] = [];
  let v = 0;
  for (let i = 0; i < content.length; i++) {
    v = v * 128 + (content[i] & 0x7f);
    if ((content[i] & 0x80) === 0) {
      if (parts.length === 0) {
        const first = v < 80 ? Math.floor(v / 40) : 2;
        parts.push(first, v - first * 40);
      } else {
        parts.push(v);
      }
      v = 0;
    }
  }
  return parts.join('.');
}

function decodeTime(node: Tlv): Date {
  const s = String.fromCharCode(...node.content);
  let m: RegExpMatchArray | null;
  if (node.tag === TAG.UTC_TIME && (m = s.match(/^(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})Z$/))) {
    const yy = Number(m[1]);
    const year = yy >= 50 ? 1900 + yy : 2000 + yy;
    return new Date(Date.UTC(year, Number(m[2]) - 1, Number(m[3]), Number(m[4]), Number(m[5]), Number(m[6])));
  }
  if (node.tag === TAG.GENERALIZED_TIME && (m = s.match(/^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})Z$/))) {
    return new Date(
      Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3]), Number(m[4]), Number(m[5]), Number(m[6])),
    );
  }
  throw new Asn1Error('bad_time');
}

export interface X509Extension {
  critical: boolean;
  value: Bytes;
}

export interface X509Certificate {
  der: Bytes;
  tbs: Bytes;
  signatureAlgorithm: string;
  /** Raw signature bytes (BIT STRING payload without the unused-bits byte). */
  signature: Bytes;
  issuer: Bytes;
  subject: Bytes;
  notBefore: Date;
  notAfter: Date;
  /** DER SubjectPublicKeyInfo, importable with WebCrypto `spki`. */
  spki: Bytes;
  keyAlgorithm: string;
  /** Named-curve OID for EC keys. */
  keyCurve: string | null;
  extensions: Map<string, X509Extension>;
  isCA: boolean;
}

function bitStringBytes(node: Tlv): Bytes {
  expect(node, TAG.BIT_STRING);
  if (node.content.length < 1 || node.content[0] !== 0) throw new Asn1Error('bad_bit_string');
  return node.content.subarray(1);
}

export function parseCertificate(der: Bytes): X509Certificate {
  const cert = expect(readTlv(der), TAG.SEQUENCE);
  if (cert.next !== der.length) throw new Asn1Error('trailing_data');
  const [tbsNode, sigAlgNode, sigNode, ...rest] = children(cert);
  if (rest.length) throw new Asn1Error('bad_certificate');
  expect(tbsNode, TAG.SEQUENCE);
  const signatureAlgorithm = decodeOid(
    expect(children(expect(sigAlgNode, TAG.SEQUENCE))[0], TAG.OID).content,
  );
  const signature = bitStringBytes(sigNode);

  const tbs = children(tbsNode);
  let i = 0;
  if (tbs[i]?.tag === TAG.CTX0) i++; // version
  expect(tbs[i++], TAG.INTEGER); // serial
  const innerSigAlg = decodeOid(expect(children(expect(tbs[i++], TAG.SEQUENCE))[0], TAG.OID).content);
  if (innerSigAlg !== signatureAlgorithm) throw new Asn1Error('sigalg_mismatch');
  const issuer = expect(tbs[i++], TAG.SEQUENCE).raw;
  const [nb, na] = children(expect(tbs[i++], TAG.SEQUENCE));
  const subject = expect(tbs[i++], TAG.SEQUENCE).raw;
  const spkiNode = expect(tbs[i++], TAG.SEQUENCE);
  const [keyAlgNode] = children(spkiNode);
  const keyAlgParts = children(expect(keyAlgNode, TAG.SEQUENCE));
  const keyAlgorithm = decodeOid(expect(keyAlgParts[0], TAG.OID).content);
  const keyCurve = keyAlgParts[1]?.tag === TAG.OID ? decodeOid(keyAlgParts[1].content) : null;

  const extensions = new Map<string, X509Extension>();
  for (; i < tbs.length; i++) {
    if (tbs[i].tag !== TAG.CTX3) continue; // issuer/subject unique ids are ignored
    const list = expect(children(tbs[i])[0], TAG.SEQUENCE);
    for (const ext of children(list)) {
      const parts = children(expect(ext, TAG.SEQUENCE));
      const oid = decodeOid(expect(parts[0], TAG.OID).content);
      let critical = false;
      let valueNode = parts[1];
      if (valueNode?.tag === TAG.BOOLEAN) {
        critical = valueNode.content[0] !== 0;
        valueNode = parts[2];
      }
      if (extensions.has(oid)) throw new Asn1Error('duplicate_extension');
      extensions.set(oid, { critical, value: expect(valueNode, TAG.OCTET_STRING).content });
    }
  }

  let isCA = false;
  const bc = extensions.get('2.5.29.19');
  if (bc) {
    const seq = expect(readTlv(bc.value), TAG.SEQUENCE);
    const first = children(seq)[0];
    isCA = first?.tag === TAG.BOOLEAN && first.content[0] !== 0;
  }

  return {
    der,
    tbs: tbsNode.raw,
    signatureAlgorithm,
    signature,
    issuer,
    subject,
    notBefore: decodeTime(nb),
    notAfter: decodeTime(na),
    spki: spkiNode.raw,
    keyAlgorithm,
    keyCurve,
    extensions,
    isCA,
  };
}

/** Converts a DER `Ecdsa-Sig-Value` (SEQUENCE { r, s }) to the raw r||s form WebCrypto expects. */
export function ecdsaDerToRaw(der: Bytes, size: number): Bytes {
  const seq = expect(readTlv(der), TAG.SEQUENCE);
  if (seq.next !== der.length) throw new Asn1Error('trailing_data');
  const [r, s, ...rest] = children(seq);
  if (rest.length) throw new Asn1Error('bad_signature');
  const out = new Uint8Array(size * 2);
  for (const [k, node] of [[0, r], [1, s]] as const) {
    let v = expect(node, TAG.INTEGER).content;
    while (v.length > 1 && v[0] === 0) v = v.subarray(1);
    if (v.length > size) throw new Asn1Error('bad_signature');
    out.set(v, k * size + (size - v.length));
  }
  return out;
}

/** Converts a raw r||s ECDSA signature to DER (used by tests that mint certificates). */
export function ecdsaRawToDer(raw: Uint8Array): Bytes {
  const half = raw.length / 2;
  const int = (v: Uint8Array): Uint8Array => {
    let i = 0;
    while (i < v.length - 1 && v[i] === 0) i++;
    let body = v.subarray(i);
    if (body[0] & 0x80) body = Uint8Array.of(0, ...body);
    return Uint8Array.of(TAG.INTEGER, body.length, ...body);
  };
  const r = int(raw.subarray(0, half));
  const s = int(raw.subarray(half));
  const len = r.length + s.length;
  const header = len < 0x80 ? [TAG.SEQUENCE, len] : [TAG.SEQUENCE, 0x81, len];
  return Uint8Array.of(...header, ...r, ...s);
}
