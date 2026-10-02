// Push notification copy.
//
// Privacy contract: copy is rendered from the notification `kind` and the
// partner's FIRST NAME only. The renderer's signature makes it impossible to
// pass answer text, memory text or anything else a partner wrote.
//
// Tone (Turkish is the primary locale): neutral and warm. Never guilt, never
// "bekliyor", no sad emoji, no exclamation pressure.

export const PUSH_KINDS = [
  'daily_ready',
  'partner_answered',
  'reveal_ready',
  'partner_reacted',
  'game_started',
  'game_turn',
  'game_results',
  'partner_joined',
  'partner_left',
  'anniversary',
  'milestone',
  'gentle_reminder',
  'premium_shared',
] as const;

export type PushKind = typeof PUSH_KINDS[number];
export type PushLocale = 'tr' | 'en';

const COPY: Record<PushLocale, Record<PushKind, string>> = {
  tr: {
    daily_ready: 'Bugünün sorusu hazır.',
    partner_answered: '{name} bugünün sorusunu cevapladı.',
    reveal_ready: 'Cevaplar açılmaya hazır.',
    partner_reacted: '{name} cevabına bir tepki bıraktı.',
    game_started: '{name} yeni bir oyun başlattı.',
    game_turn: '{name} oyundaki turunu tamamladı.',
    game_results: 'Oyunun sonuçları açılmaya hazır.',
    partner_joined: '{name} katıldı. Artık ikiniz de buradasınız.',
    partner_left: 'Ortak alanınız kapatıldı.',
    anniversary: 'Bugün sizin için özel bir gün.',
    milestone: 'Yeni bir dönüm noktası.',
    gentle_reminder: 'Bugünün sorusu hâlâ açık.',
    premium_shared: "{name} Premium'u ikiniz için açtı.",
  },
  en: {
    daily_ready: "Today's question is ready.",
    partner_answered: "{name} answered today's question.",
    reveal_ready: 'Your answers are ready to open.',
    partner_reacted: '{name} left a reaction to your answer.',
    game_started: '{name} started a new game.',
    game_turn: '{name} finished their turn in your game.',
    game_results: 'Your game results are ready to open.',
    partner_joined: "{name} joined. You're both here now.",
    partner_left: 'Your shared space was closed.',
    anniversary: 'Today is a special day for you two.',
    milestone: 'A new milestone.',
    gentle_reminder: "Today's question is still open.",
    premium_shared: '{name} unlocked Premium for both of you.',
  },
};

const FALLBACK_NAME: Record<PushLocale, string> = { tr: 'Partnerin', en: 'Your partner' };

export function isPushKind(v: unknown): v is PushKind {
  return typeof v === 'string' && (PUSH_KINDS as readonly string[]).includes(v);
}

export function normalizeLocale(v: unknown): PushLocale {
  return typeof v === 'string' && v.toLowerCase().startsWith('en') ? 'en' : 'tr';
}

/** First word of a display name, stripped of control/format characters, capped at 24 chars. */
export function firstName(displayName: string | null | undefined): string | null {
  if (!displayName) return null;
  const cleaned = displayName.replace(/[\p{Cc}\p{Cf}{}]/gu, ' ').trim();
  const first = cleaned.split(/\s+/)[0] ?? '';
  const capped = Array.from(first).slice(0, 24).join('');
  return capped.length ? capped : null;
}

/**
 * Renders the notification body. Accepts ONLY kind, the partner's display
 * name (reduced to a first name here) and the recipient locale.
 */
export function renderPushCopy(kind: PushKind, partnerName: string | null, locale: PushLocale): string {
  const template = COPY[locale][kind];
  return template.replace('{name}', firstName(partnerName) ?? FALLBACK_NAME[locale]);
}

/** Raw templates, exposed for tests and copy review. */
export function pushTemplates(): Readonly<Record<PushLocale, Readonly<Record<PushKind, string>>>> {
  return COPY;
}
