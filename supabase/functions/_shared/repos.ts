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
  /** Where the tap opens (notification_target); absent on old rows. */
  target_type?: string | null;
  target_id?: string | null;
  /** 'messages', 'act:<activity>' or null (its own card). */
  group_key?: string | null;
  /** Unopened messages this card stands for (message group only). */
  bundle_count?: number | null;
  couple_id?: string;
  event_at?: string;
  activity_id?: string | null;
  question_id?: string | null;
  couple_day?: string | null;
  resource_type?: string | null;
  resource_id?: string | null;
  week_stats?: Record<string, unknown>;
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
