// Caller authentication for app-facing functions.
//
// The gateway already rejects requests without a valid JWT when
// `verify_jwt = true`, but we still resolve the user through GoTrue
// (`auth.getUser(jwt)`) so revoked sessions and deleted users are refused and
// the user id never comes from client input.

import { bearerToken } from './http.ts';
import type { UserGateway } from './repos.ts';

export interface AuthedUser {
  id: string;
  jwt: string;
}

export async function authenticate(req: Request, users: UserGateway): Promise<AuthedUser | null> {
  const jwt = bearerToken(req);
  if (!jwt || jwt.length > 8192) return null;
  const id = await users.getUserId(jwt);
  return id ? { id, jwt } : null;
}
