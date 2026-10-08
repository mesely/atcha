// Narrow data-access interfaces the handlers depend on. Implemented with
// supabase-js in supabase.ts and with in-memory fakes in tests.

export type { PurchaseRef, PurchaseRepo, PurchaseWrite } from './purchases.ts';

export interface UserGateway {
  /** Verifies the access token with GoTrue; null when invalid/expired. */
  getUserId(jwt: string): Promise<string | null>;
  /** public.my_entitlement() evaluated as the user. */
  entitlement(jwt: string): Promise<unknown>;
}

export interface ClaimedNotification {
  id: number;
  user_id: string;
  kind: string;
  ref_id: string | null;
  partner_name: string | null;
  tokens: { token: string; platform: string; locale: string }[];
}

export interface NotificationRepo {
  claim(limit: number): Promise<ClaimedNotification[]>;
  markSent(id: number, status?: string): Promise<void>;
  deleteTokens(tokens: string[]): Promise<void>;
}

export interface MediaDeletion {
  storage_path: string;
  bucket: string;
}

export interface MediaRepo {
  claim(limit: number): Promise<MediaDeletion[]>;
  removeObjects(bucket: string, paths: string[]): Promise<void>;
  complete(paths: string[]): Promise<void>;
}
