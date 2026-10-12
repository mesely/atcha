// Push notification copy.
//
// Privacy contract: copy is rendered from the notification `kind` and the
// partner's FIRST NAME only. The renderer's signature makes it impossible to
// pass answer text, memory text or anything else a partner wrote.
//
// Tone (Turkish is the primary locale): neutral and warm. Never guilt, never
// "bekliyor", no sad emoji, no exclamation pressure.

export const PUSH_KINDS = [
  'game_nudge',
  'guide_nudge',
  'question_nudge',
  'duel_invite',
  'daily_ready',
  'partner_answered',
  'reveal_ready',
  'partner_reacted',
  'game_started',
  'game_turn',
  'game_results',
  'guide_started',
  'guide_turn',
  'guide_results',
  'question_asked',
  'question_answered',
  'partner_joined',
  'partner_left',
  'anniversary',
  'milestone',
  'gentle_reminder',
  'premium_shared',
  'daily_urgent',
  'discussion_message',
  'memory_added',
  'memory_message',
  'date_plan_reminder',
  'important_date',
  'weekly_report',
] as const;

export type PushKind = typeof PUSH_KINDS[number];
export type PushLocale = 'tr' | 'en';

const COPY: Record<PushLocale, Record<PushKind, string>> = {
  tr: {
    weekly_report: 'Haftalık raporunuz hazır. Geçen haftanıza birlikte bakın.',
    game_nudge: '{name} seni dürttü — oyunda sıra sende.',
    guide_nudge: '{name} seni dürttü — yolculukta sıra sende.',
    question_nudge: '{name} seni dürttü — soruda sıra sende.',
    duel_invite: '{name} seni Haftanın Düellosu’na çağırıyor.',
    daily_urgent: 'Bugünün sorusu hâlâ açık. Bir dakika yeter.',
    discussion_message: '{name} sana bir mesaj yazdı.',
    memory_added: '{name} yeni bir anı ekledi.',
    memory_message: '{name} anınıza bir yorum yazdı.',
    daily_ready: 'Bugünün sorusu hazır.',
    partner_answered: '{name} cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.',
    reveal_ready: 'İkiniz de cevapladınız. Bakalım nerede buluştunuz.',
    partner_reacted: '{name} cevabına tepki verdi.',
    game_started: '{name} oyunu cevaplamaya başladı.',
    game_turn: '{name} kendi turunu bitirdi. Sıra sende.',
    game_results: 'Oyunun sonuçları açılmaya hazır.',
    guide_started: '{name} yolculuğu cevaplamaya başladı.',
    guide_turn: '{name} yolculuktaki cevaplarını tamamladı.',
    guide_results: 'Yolculuktaki cevaplar açılmaya hazır.',
    question_asked: '{name} sana bir soru sordu.',
    question_answered: '{name} sorduğun soruyu cevapladı.',
    partner_joined: '{name} katıldı. Artık ikiniz de buradasınız.',
    partner_left: 'Ortak alanınız kapatıldı.',
    anniversary: 'Bugün sizin için özel bir gün.',
    milestone: 'Yeni bir dönüm noktası.',
    gentle_reminder: 'Bugünün sorusu hazır. Birkaç dakikan varsa başlayalım.',
    premium_shared: "{name} Atcha+'ı ikiniz için açtı.",
    date_plan_reminder: 'Yarın birlikte bir planınız var.',
    important_date: 'Bugün takviminizde özel bir gün var.',
  },
  en: {
    weekly_report: 'Your weekly report is ready. Look back on your week together.',
    game_nudge: '{name} nudged you — it’s your turn in the game.',
    guide_nudge: '{name} nudged you — it’s your turn in the journey.',
    question_nudge: '{name} nudged you — it’s your turn to answer.',
    duel_invite: '{name} invited you to the Duel of the week.',
    daily_urgent: "Today's question is still open. A minute is enough.",
    discussion_message: '{name} sent a message in your conversation.',
    memory_added: '{name} added a memory.',
    memory_message: '{name} sent a message about your memory.',
    daily_ready: "Today's question is ready.",
    partner_answered: '{name} left their answer. Answer too and both open together.',
    reveal_ready: "You both answered. Let's see where you met.",
    partner_reacted: '{name} left a reaction to your answer.',
    game_started: '{name} started a new game.',
    game_turn: '{name} finished their turn in your game.',
    game_results: 'Your game results are ready to open.',
    guide_started: '{name} started a journey for you two.',
    guide_turn: '{name} finished their answers in your journey.',
    guide_results: 'Your journey answers are ready to open.',
    question_asked: '{name} asked you a question.',
    question_answered: '{name} answered the question you asked.',
    partner_joined: "{name} joined. You're both here now.",
    partner_left: 'Your shared space was closed.',
    anniversary: 'Today is a special day for you two.',
    milestone: 'A new milestone.',
    gentle_reminder: "Today's question is ready. Got a few minutes?",
    premium_shared: '{name} unlocked Atcha+ for both of you.',
    date_plan_reminder: 'You have a plan together tomorrow.',
    important_date: "There's a special day on your calendar today.",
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
 * Several unopened messages share one card: its body counts them. A number,
 * never the messages themselves.
 */
const BUNDLE: Record<PushLocale, string> = {
  tr: '{name} sana {count} yeni mesaj yazdı.',
  en: '{name} sent you {count} new messages.',
};

/**
 * Renders the notification body. Accepts ONLY kind, the partner's display
 * name (reduced to a first name here), the recipient locale and, for the
 * message group, how many unopened messages the card stands for.
 */
export function renderPushCopy(
  kind: PushKind,
  partnerName: string | null,
  locale: PushLocale,
  count = 1,
): string {
  const bundled = count > 1 && (kind === 'discussion_message' || kind === 'memory_message');
  const template = bundled
    ? BUNDLE[locale].replace('{count}', String(Math.min(count, 99)))
    : COPY[locale][kind];
  return template.replace('{name}', firstName(partnerName) ?? FALLBACK_NAME[locale]);
}

/** Raw templates, exposed for tests and copy review. */
export function pushTemplates(): Readonly<Record<PushLocale, Readonly<Record<PushKind, string>>>> {
  return COPY;
}
