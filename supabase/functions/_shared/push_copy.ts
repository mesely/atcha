// Push notification copy.
//
// Privacy contract: copy is rendered from the notification `kind` and the
// partner's FIRST NAME only. The renderer's signature makes it impossible to
// pass answer text, memory text or anything else a partner wrote.
//
// Tone (Turkish is the primary locale): neutral and warm. Never guilt, never
// "bekliyor", no sad emoji, no exclamation pressure. Seven languages, the
// app's registry; Ukrainian copy avoids gendered past tenses (the partner's
// gender is never known) and declined names: the name stays nominative
// (present tense or "{name}: …").

export const PUSH_KINDS = [
  'game_nudge',
  'guide_nudge',
  'question_nudge',
  'duel_invite',
  'quiz_invite',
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
  'capsule_ready',
  'partner_mood',
  'mood_reply',
  'talk_topic',
  'talk_reminder',
] as const;

export type PushKind = typeof PUSH_KINDS[number];
export const PUSH_LOCALES = ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk'] as const;
export type PushLocale = typeof PUSH_LOCALES[number];

const COPY: Record<PushLocale, Record<PushKind, string>> = {
  tr: {
    weekly_report: 'Haftalık raporunuz hazır. Geçen haftanıza birlikte bakmak ister misiniz?',
    capsule_ready: 'Zaman kapsülünüz bugün açılıyor. Birlikte açmaya ne dersiniz?',
    game_nudge: '{name} seni dürttü — oyunda sıra sende.',
    guide_nudge: '{name} seni dürttü — yolculukta sıra sende.',
    question_nudge: '{name} seni dürttü — soruda sıra sende.',
    duel_invite: '{name} seni Haftanın Düellosu’na çağırıyor.',
    quiz_invite: '{name} seni Haftanın Quizi’ne çağırıyor.',
    daily_urgent: 'Bugünün sorusu duruyor; bir dakikan olursa.',
    discussion_message: '{name} sana bir mesaj yazdı.',
    memory_added: '{name} yeni bir anı ekledi.',
    memory_message: '{name} anınıza bir yorum yazdı.',
    daily_ready: 'Bugünün sorusu hazır.',
    partner_answered: '{name} cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.',
    reveal_ready: 'İkiniz de cevapladınız. Cevaplarınız yan yana.',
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
    partner_mood: '{name} bugün nasıl olduğunu paylaştı.',
    mood_reply: '{name} bugünkü hâline bir karşılık bıraktı.',
    talk_topic: '{name} konuşmak istediği bir konu bıraktı.',
    talk_reminder: 'Birlikte konuşmak istediğiniz bir konu var. Konuşalım mı?',
  },
  en: {
    weekly_report: 'Your weekly report is ready. Look back on your week together.',
    capsule_ready: 'Your time capsule opens today. Open it together.',
    game_nudge: '{name} nudged you — it’s your turn in the game.',
    guide_nudge: '{name} nudged you — it’s your turn in the journey.',
    question_nudge: '{name} nudged you — it’s your turn to answer.',
    duel_invite: '{name} invited you to the Duel of the week.',
    quiz_invite: '{name} invited you to the Quiz of the week.',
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
    partner_mood: '{name} shared how they’re doing today.',
    mood_reply: '{name} answered how you’re doing today.',
    talk_topic: '{name} left something they’d like to talk about.',
    talk_reminder: 'There’s something you wanted to talk about together. Shall we?',
  },
  es: {
    weekly_report: 'Su resumen semanal está listo. Repasen juntos la semana.',
    capsule_ready: 'Su cápsula del tiempo se abre hoy. Ábranla juntos.',
    game_nudge: '{name} te da un toque: te toca en el juego.',
    guide_nudge: '{name} te da un toque: te toca en el recorrido.',
    question_nudge: '{name} te da un toque: te toca responder.',
    duel_invite: '{name} te invita al Duelo de la semana.',
    quiz_invite: '{name} te invita al Quiz de la semana.',
    daily_urgent: 'La pregunta de hoy sigue abierta. Con un minuto alcanza.',
    discussion_message: '{name} te escribió un mensaje.',
    memory_added: '{name} agregó un recuerdo nuevo.',
    memory_message: '{name} comentó su recuerdo.',
    daily_ready: 'La pregunta de hoy está lista.',
    partner_answered: '{name} ya respondió. Cuando respondas tú, se abren las dos respuestas juntas.',
    reveal_ready: 'Los dos respondieron. Vean dónde coincidieron.',
    partner_reacted: '{name} reaccionó a tu respuesta.',
    game_started: '{name} empezó a responder el juego.',
    game_turn: '{name} terminó su turno. Te toca.',
    game_results: 'Los resultados del juego están listos.',
    guide_started: '{name} empezó un recorrido para los dos.',
    guide_turn: '{name} completó sus respuestas del recorrido.',
    guide_results: 'Las respuestas del recorrido están listas.',
    question_asked: '{name} te hizo una pregunta.',
    question_answered: '{name} respondió la pregunta que le hiciste.',
    partner_joined: '{name} se unió. Ya están los dos aquí.',
    partner_left: 'Su espacio compartido se cerró.',
    anniversary: 'Hoy es un día especial para ustedes.',
    milestone: 'Un nuevo hito.',
    gentle_reminder: 'La pregunta de hoy está lista. ¿Tienes unos minutos?',
    premium_shared: '{name} activó Atcha+ para los dos.',
    date_plan_reminder: 'Mañana tienen un plan juntos.',
    important_date: 'Hoy hay un día especial en su calendario.',
    partner_mood: '{name} compartió cómo está hoy.',
    mood_reply: '{name} respondió a cómo estás hoy.',
    talk_topic: '{name} dejó un tema del que quiere hablar contigo.',
    talk_reminder: 'Tienen un tema que querían hablar juntos. ¿Quieren hablar ahora?',
  },
  'pt-BR': {
    weekly_report: 'O resumo da semana está pronto. Revejam juntos a semana de vocês.',
    capsule_ready: 'A cápsula do tempo de vocês abre hoje. Abram juntos.',
    game_nudge: '{name} te cutucou: é sua vez no jogo.',
    guide_nudge: '{name} te cutucou: é sua vez na jornada.',
    question_nudge: '{name} te cutucou: é sua vez de responder.',
    duel_invite: '{name} te chamou pro Duelo da semana.',
    quiz_invite: '{name} te chamou pro Quiz da semana.',
    daily_urgent: 'A pergunta de hoje ainda está aberta. Um minutinho basta.',
    discussion_message: '{name} te mandou uma mensagem.',
    memory_added: '{name} adicionou uma nova lembrança.',
    memory_message: '{name} comentou a lembrança de vocês.',
    daily_ready: 'A pergunta de hoje está pronta.',
    partner_answered: '{name} já respondeu. Quando você responder, as duas respostas abrem juntas.',
    reveal_ready: 'Vocês dois responderam. Vejam onde se encontraram.',
    partner_reacted: '{name} reagiu à sua resposta.',
    game_started: '{name} começou a responder o jogo.',
    game_turn: '{name} terminou a vez. Agora é você.',
    game_results: 'Os resultados do jogo estão prontos.',
    guide_started: '{name} começou uma jornada pra vocês dois.',
    guide_turn: '{name} completou as respostas da jornada.',
    guide_results: 'As respostas da jornada estão prontas.',
    question_asked: '{name} te fez uma pergunta.',
    question_answered: '{name} respondeu a pergunta que você fez.',
    partner_joined: '{name} entrou. Agora vocês dois estão aqui.',
    partner_left: 'O espaço de vocês foi encerrado.',
    anniversary: 'Hoje é um dia especial pra vocês.',
    milestone: 'Um novo marco.',
    gentle_reminder: 'A pergunta de hoje está pronta. Tem uns minutinhos?',
    premium_shared: '{name} liberou o Atcha+ pra vocês dois.',
    date_plan_reminder: 'Amanhã vocês têm um plano juntos.',
    important_date: 'Hoje tem um dia especial na agenda de vocês.',
    partner_mood: '{name} contou como está hoje.',
    mood_reply: '{name} respondeu a como você está hoje.',
    talk_topic: '{name} deixou um assunto que quer conversar com você.',
    talk_reminder: 'Vocês têm um assunto que queriam conversar juntos. Que tal conversar agora?',
  },
  de: {
    weekly_report: 'Euer Wochenrückblick ist da. Schaut gemeinsam auf eure Woche.',
    capsule_ready: 'Eure Zeitkapsel öffnet sich heute. Öffnet sie gemeinsam.',
    game_nudge: '{name} stupst dich an: Du bist im Spiel dran.',
    guide_nudge: '{name} stupst dich an: Du bist im Weg dran.',
    question_nudge: '{name} stupst dich an: Du bist mit Antworten dran.',
    duel_invite: '{name} lädt dich zum Duell der Woche ein.',
    quiz_invite: '{name} lädt dich zum Quiz der Woche ein.',
    daily_urgent: 'Die Frage von heute ist noch offen. Eine Minute reicht.',
    discussion_message: '{name} hat dir eine Nachricht geschrieben.',
    memory_added: '{name} hat eine neue Erinnerung hinzugefügt.',
    memory_message: '{name} hat eure Erinnerung kommentiert.',
    daily_ready: 'Die Frage von heute ist da.',
    partner_answered: '{name} hat geantwortet. Sobald du antwortest, öffnen sich beide Antworten zusammen.',
    reveal_ready: 'Ihr habt beide geantwortet. Schaut, wo ihr euch trefft.',
    partner_reacted: '{name} hat auf deine Antwort reagiert.',
    game_started: '{name} hat mit dem Spiel angefangen.',
    game_turn: '{name} ist mit der eigenen Runde fertig. Du bist dran.',
    game_results: 'Die Ergebnisse des Spiels sind bereit.',
    guide_started: '{name} hat einen Weg für euch beide begonnen.',
    guide_turn: '{name} hat die Antworten im Weg abgeschlossen.',
    guide_results: 'Die Antworten im Weg sind bereit.',
    question_asked: '{name} hat dir eine Frage gestellt.',
    question_answered: '{name} hat deine Frage beantwortet.',
    partner_joined: '{name} ist dabei. Jetzt seid ihr beide hier.',
    partner_left: 'Euer gemeinsamer Bereich wurde geschlossen.',
    anniversary: 'Heute ist ein besonderer Tag für euch.',
    milestone: 'Ein neuer Meilenstein.',
    gentle_reminder: 'Die Frage von heute ist da. Hast du ein paar Minuten?',
    premium_shared: '{name} hat Atcha+ für euch beide freigeschaltet.',
    date_plan_reminder: 'Morgen habt ihr etwas zusammen vor.',
    important_date: 'Heute steht ein besonderer Tag in eurem Kalender.',
    partner_mood: '{name} hat geteilt, wie es heute geht.',
    mood_reply: '{name} hat auf deine Stimmung von heute geantwortet.',
    talk_topic: '{name} möchte mit dir über ein Thema sprechen.',
    talk_reminder: 'Ihr habt ein Thema, über das ihr sprechen wolltet. Wollt ihr jetzt reden?',
  },
  fr: {
    weekly_report: 'Votre bilan de la semaine est prêt. Regardez votre semaine ensemble.',
    capsule_ready: 'Votre capsule temporelle s’ouvre aujourd’hui. Ouvrez-la ensemble.',
    game_nudge: '{name} te fait signe : c’est ton tour dans le jeu.',
    guide_nudge: '{name} te fait signe : c’est ton tour dans le parcours.',
    question_nudge: '{name} te fait signe : c’est à toi de répondre.',
    duel_invite: '{name} t’invite au Duel de la semaine.',
    quiz_invite: '{name} t’invite au Quiz de la semaine.',
    daily_urgent: 'La question du jour est encore ouverte. Une minute suffit.',
    discussion_message: '{name} t’a écrit un message.',
    memory_added: '{name} a ajouté un nouveau souvenir.',
    memory_message: '{name} a commenté votre souvenir.',
    daily_ready: 'La question du jour est prête.',
    partner_answered: '{name} a répondu. Dès que tu réponds, vos deux réponses s’ouvrent ensemble.',
    reveal_ready: 'Vous avez répondu tous les deux. Voyez où vous vous rejoignez.',
    partner_reacted: '{name} a réagi à ta réponse.',
    game_started: '{name} a commencé le jeu.',
    game_turn: '{name} a terminé son tour. À toi.',
    game_results: 'Les résultats du jeu sont prêts.',
    guide_started: '{name} a commencé un parcours pour vous deux.',
    guide_turn: '{name} a terminé ses réponses du parcours.',
    guide_results: 'Les réponses du parcours sont prêtes.',
    question_asked: '{name} t’a posé une question.',
    question_answered: '{name} a répondu à ta question.',
    partner_joined: '{name} vous a rejoint. Vous êtes maintenant tous les deux là.',
    partner_left: 'Votre espace commun a été fermé.',
    anniversary: 'Aujourd’hui est un jour spécial pour vous deux.',
    milestone: 'Une nouvelle étape.',
    gentle_reminder: 'La question du jour est prête. Tu as quelques minutes ?',
    premium_shared: '{name} a activé Atcha+ pour vous deux.',
    date_plan_reminder: 'Demain, vous avez un projet ensemble.',
    important_date: 'Il y a un jour spécial dans votre calendrier aujourd’hui.',
    partner_mood: '{name} a partagé son humeur du jour.',
    mood_reply: '{name} a répondu à ton humeur du jour.',
    talk_topic: '{name} a laissé un sujet à discuter ensemble.',
    talk_reminder: 'Vous avez un sujet dont vous vouliez parler ensemble. On en parle ?',
  },
  uk: {
    weekly_report: 'Ваш тижневий підсумок готовий. Погляньте на свій тиждень разом.',
    capsule_ready: 'Ваша капсула часу відкривається сьогодні. Відкрийте її разом.',
    game_nudge: '{name} нагадує: у грі твоя черга.',
    guide_nudge: '{name} нагадує: у мандрівці твоя черга.',
    question_nudge: '{name} нагадує: твоя черга відповідати.',
    duel_invite: '{name} кличе тебе на Дуель тижня.',
    quiz_invite: '{name} кличе тебе на Квіз тижня.',
    daily_urgent: 'Сьогоднішнє питання ще відкрите. Вистачить хвилинки.',
    discussion_message: '{name} надсилає тобі повідомлення.',
    memory_added: '{name} додає новий спогад.',
    memory_message: '{name} коментує ваш спогад.',
    daily_ready: 'Сьогоднішнє питання готове.',
    partner_answered: '{name}: відповідь уже є. Щойно відповіси й ти, обидві відкриються разом.',
    reveal_ready: 'Ви обоє відповіли. Подивіться, де ваші думки зустрілися.',
    partner_reacted: '{name} реагує на твою відповідь.',
    game_started: '{name} починає гру.',
    game_turn: '{name} завершує свій хід. Твоя черга.',
    game_results: 'Результати гри готові.',
    guide_started: '{name} починає мандрівку для вас обох.',
    guide_turn: '{name}: відповіді в мандрівці готові.',
    guide_results: 'Відповіді в мандрівці готові.',
    question_asked: '{name} ставить тобі питання.',
    question_answered: '{name}: відповідь на твоє питання готова.',
    partner_joined: '{name} тепер тут. Ви обоє на місці.',
    partner_left: 'Ваш спільний простір закрито.',
    anniversary: 'Сьогодні особливий день для вас.',
    milestone: 'Нова важлива віха.',
    gentle_reminder: 'Сьогоднішнє питання готове. Маєш кілька хвилин?',
    premium_shared: '{name} відкриває Atcha+ для вас обох.',
    date_plan_reminder: 'Завтра у вас спільний план.',
    important_date: 'Сьогодні у вашому календарі особливий день.',
    partner_mood: '{name} ділиться настроєм на сьогодні.',
    mood_reply: '{name} відповідає на твій настрій сьогодні.',
    talk_topic: '{name} залишає тему для вашої розмови.',
    talk_reminder: 'У вас є тема, про яку хотілося поговорити разом. Поговоримо?',
  },
};

const FALLBACK_NAME: Record<PushLocale, string> = {
  tr: 'Partnerin',
  en: 'Your partner',
  es: 'Tu pareja',
  'pt-BR': 'Seu par',
  de: 'Dein Herzensmensch',
  fr: 'Ta moitié',
  uk: 'Твоя половинка',
};

export function isPushKind(v: unknown): v is PushKind {
  return typeof v === 'string' && (PUSH_KINDS as readonly string[]).includes(v);
}

/**
 * The device's app language (`device_tokens.locale`, a registry tag) →
 * push language. A device registered before 1.0.7 has no locale and was a
 * Turkish install; an unknown language reads English, like the app.
 */
export function normalizeLocale(v: unknown): PushLocale {
  if (typeof v !== 'string' || v.trim() === '') return 'tr';
  const tag = v.trim().replace('_', '-').toLowerCase();
  const base = tag.split('-')[0];
  switch (base) {
    case 'tr':
    case 'en':
    case 'es':
    case 'de':
    case 'fr':
    case 'uk':
      return base;
    case 'pt':
      return 'pt-BR';
    default:
      return 'en';
  }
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
  es: '{name} te escribió {count} mensajes nuevos.',
  'pt-BR': '{name} te mandou {count} mensagens novas.',
  de: '{name} hat dir {count} neue Nachrichten geschrieben.',
  fr: '{name} t’a écrit {count} nouveaux messages.',
  uk: '{name}: {count} {messages}.',
};

/** Ukrainian plural of "new message(s)" for 2…99. */
function ukMessages(n: number): string {
  const d = n % 10;
  const dd = n % 100;
  if (d >= 2 && d <= 4 && (dd < 12 || dd > 14)) return 'нові повідомлення';
  return 'нових повідомлень';
}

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
  const shown = Math.min(count, 99);
  const template = bundled
    ? BUNDLE[locale].replace('{count}', String(shown)).replace('{messages}', ukMessages(shown))
    : COPY[locale][kind];
  return template.replace('{name}', firstName(partnerName) ?? FALLBACK_NAME[locale]);
}

/** Raw templates, exposed for tests and copy review. */
export function pushTemplates(): Readonly<Record<PushLocale, Readonly<Record<PushKind, string>>>> {
  return COPY;
}
