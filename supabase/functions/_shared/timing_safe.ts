// Constant-time string comparison for shared secrets (cron secret header).
//
// The loop always runs over the longer of the two inputs and folds the length
// difference into the result, so timing does not reveal how many leading bytes
// matched or the secret's length.

import { utf8 } from './bytes.ts';

export function timingSafeEqual(a: string, b: string): boolean {
  const x = utf8(a);
  const y = utf8(b);
  const len = Math.max(x.length, y.length);
  let diff = x.length ^ y.length;
  for (let i = 0; i < len; i++) {
    diff |= (x[i % Math.max(x.length, 1)] ?? 0) ^ (y[i % Math.max(y.length, 1)] ?? 0);
  }
  // Inputs of different length never compare equal, even if one is a prefix.
  return diff === 0 && x.length === y.length;
}
