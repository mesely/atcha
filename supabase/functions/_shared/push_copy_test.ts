import { assert, assertEquals } from 'jsr:@std/assert@1';
import {
  firstName,
  normalizeLocale,
  PUSH_KINDS,
  PUSH_LOCALES,
  pushTemplates,
  renderPushCopy,
} from './push_copy.ts';

Deno.test('push copy: exact Turkish strings', () => {
  const tr = (k: Parameters<typeof renderPushCopy>[0]) => renderPushCopy(k, 'Hilal', 'tr');
  assertEquals(tr('daily_ready'), 'Bugünün sorusu hazır.');
  assertEquals(
    tr('partner_answered'),
    'Hilal cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.',
  );
  assertEquals(tr('reveal_ready'), 'İkiniz de cevapladınız. Cevaplarınız yan yana.');
  assertEquals(tr('partner_reacted'), 'Hilal cevabına tepki verdi.');
  assertEquals(tr('game_started'), 'Hilal oyunu cevaplamaya başladı.');
  assertEquals(tr('game_turn'), 'Hilal kendi turunu bitirdi. Sıra sende.');
  assertEquals(tr('game_results'), 'Oyunun sonuçları açılmaya hazır.');
  assertEquals(tr('guide_started'), 'Hilal yolculuğu cevaplamaya başladı.');
  assertEquals(tr('guide_turn'), 'Hilal yolculuktaki cevaplarını tamamladı.');
  assertEquals(tr('guide_results'), 'Yolculuktaki cevaplar açılmaya hazır.');
  assertEquals(tr('question_asked'), 'Hilal sana bir soru sordu.');
  assertEquals(tr('question_answered'), 'Hilal sorduğun soruyu cevapladı.');
  assertEquals(tr('partner_joined'), 'Hilal katıldı. Artık ikiniz de buradasınız.');
  assertEquals(tr('partner_left'), 'Ortak alanınız kapatıldı.');
  assertEquals(tr('anniversary'), 'Bugün sizin için özel bir gün.');
  assertEquals(tr('milestone'), 'Yeni bir dönüm noktası.');
  assertEquals(tr('gentle_reminder'), 'Bugünün sorusu hazır. Birkaç dakikan varsa başlayalım.');
  assertEquals(tr('premium_shared'), "Hilal Atcha+'ı ikiniz için açtı.");
  assertEquals(tr('date_plan_reminder'), 'Yarın birlikte bir planınız var.');
  assertEquals(tr('weekly_report'), 'Haftalık raporunuz hazır. Geçen haftanıza birlikte bakmak ister misiniz?');
  assertEquals(tr('important_date'), 'Bugün takviminizde özel bir gün var.');
  // The message card counts what it stands for; still no message text.
  assertEquals(renderPushCopy('discussion_message', 'Hilal', 'tr', 7), 'Hilal sana 7 yeni mesaj yazdı.');
  assertEquals(renderPushCopy('discussion_message', 'Hilal', 'tr', 1), 'Hilal sana bir mesaj yazdı.');
  assertEquals(
    renderPushCopy('reveal_ready', 'Hilal', 'tr', 5),
    'İkiniz de cevapladınız. Cevaplarınız yan yana.',
  );
});

Deno.test('push copy: English strings exist for every kind and are natural', () => {
  assertEquals(
    renderPushCopy('partner_answered', 'Can', 'en'),
    'Can left their answer. Answer too and both open together.',
  );
  assertEquals(renderPushCopy('premium_shared', 'Can', 'en'), 'Can unlocked Atcha+ for both of you.');
  for (const k of PUSH_KINDS) assert(renderPushCopy(k, 'Can', 'en').length > 5, k);
});

Deno.test('push copy: every kind the outbox accepts has copy in both locales', () => {
  // Mirrors notification_outbox_kind_check (20261025005700_v109_core.sql).
  const outboxKinds = [
    'game_nudge',
    'guide_nudge',
    'question_nudge',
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
    'duel_invite',
    'quiz_invite',
    'capsule_ready',
    'partner_mood',
    'mood_reply',
    'talk_topic',
    'talk_reminder',
  ];
  assertEquals([...PUSH_KINDS].sort(), [...outboxKinds].sort());
  for (const k of PUSH_KINDS) {
    assert(pushTemplates().tr[k].length > 5, k);
    assert(pushTemplates().en[k].length > 5, k);
  }
  // Guide and custom-question copy names no content, only the partner.
  assertEquals(renderPushCopy('question_asked', 'Can Yılmaz', 'en'), 'Can asked you a question.');
  assertEquals(renderPushCopy('guide_results', 'Can', 'tr').includes('Can'), false);
  // 1.0.9: a state, a reply and tonight's topic never carry what was said.
  assertEquals(renderPushCopy('partner_mood', 'Can', 'tr'), 'Can bugün nasıl olduğunu paylaştı.');
  assertEquals(renderPushCopy('talk_topic', 'Can', 'en'), 'Can left something they’d like to talk about.');
  // 1.1: "Konuşalım mı?" — the reminder invites, never counts, never carries the topic.
  assertEquals(renderPushCopy('talk_reminder', null, 'tr'), 'Birlikte konuşmak istediğiniz bir konu var. Konuşalım mı?');
  for (const loc of ['tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'uk'] as const) {
    for (const k of ['partner_mood', 'mood_reply', 'talk_topic', 'talk_reminder'] as const) {
      assert(pushTemplates()[loc][k].length > 5, `${loc} ${k}`);
    }
  }
});

Deno.test('push copy: tone rules — no guilt words, no "bekliyor", no emoji, no exclamation', () => {
  const all = [...Object.values(pushTemplates().tr), ...Object.values(pushTemplates().en)];
  for (const s of all) {
    assert(!/bekliyor|waiting|miss|don't forget|unutma|hâlâ cevaplamadı/i.test(s), s);
    assert(!/\p{Extended_Pictographic}/u.test(s), `emoji in: ${s}`);
    assert(!s.includes('!'), s);
  }
});

Deno.test('push copy: renderer only accepts kind + name + locale and never leaks extra input', () => {
  assertEquals(renderPushCopy.length, 3);
  // Templates contain no placeholder other than {name}.
  for (const locale of ['tr', 'en'] as const) {
    for (const s of Object.values(pushTemplates()[locale])) {
      assertEquals(s.replace('{name}', '').includes('{'), false, s);
    }
  }
  // A display name is reduced to a first name; anything after it is dropped.
  const out = renderPushCopy('partner_answered', 'Hilal Seni çok seviyorum gizli cevap', 'tr');
  assertEquals(out, 'Hilal cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.');
  // Kinds without {name} never include it.
  assertEquals(renderPushCopy('daily_ready', 'Hilal', 'tr').includes('Hilal'), false);
});

Deno.test('push copy: name sanitising and fallbacks', () => {
  assertEquals(
    renderPushCopy('partner_answered', null, 'tr'),
    'Partnerin cevabını bıraktı. Sen de cevaplayınca ikinizinki birlikte açılacak.',
  );
  assertEquals(
    renderPushCopy('partner_answered', '   ', 'en'),
    'Your partner left their answer. Answer too and both open together.',
  );
  assertEquals(firstName('  Ayşe\u0000‮ Nur '), 'Ayşe');
  assertEquals(firstName('{name}x'), 'name');
  assertEquals(firstName('Abcdefghijklmnopqrstuvwxyz0123'), 'Abcdefghijklmnopqrstuvwx');
  assertEquals(normalizeLocale('en'), 'en');
  assertEquals(normalizeLocale('en-GB'), 'en');
  assertEquals(normalizeLocale('de'), 'de');
  assertEquals(normalizeLocale(undefined), 'tr');
});

Deno.test('every language has every kind, names the partner, and leaks no Turkish', () => {
  const templates = pushTemplates();
  for (const locale of PUSH_LOCALES) {
    for (const k of PUSH_KINDS) {
      const t = templates[locale][k];
      assert(t && t.length > 5, `${locale}/${k}`);
      // A template may only ever carry the first name.
      assertEquals(t.replace('{name}', '').includes('{'), false, `${locale}/${k}`);
      if (locale !== 'tr') assertEquals(/[ıİğĞşŞ]/.test(t), false, `${locale}/${k}: ${t}`);
      // Same kinds name the partner in every language.
      assertEquals(t.includes('{name}'), templates.tr[k].includes('{name}'), `${locale}/${k}`);
    }
  }
});

Deno.test('the app language picks the push language; unknown reads English', () => {
  assertEquals(normalizeLocale('pt-BR'), 'pt-BR');
  assertEquals(normalizeLocale('pt'), 'pt-BR');
  assertEquals(normalizeLocale('pt_BR'), 'pt-BR');
  assertEquals(normalizeLocale('es'), 'es');
  assertEquals(normalizeLocale('fr-FR'), 'fr');
  assertEquals(normalizeLocale('uk'), 'uk');
  assertEquals(normalizeLocale('tr'), 'tr');
  assertEquals(normalizeLocale('ja'), 'en');
  assertEquals(normalizeLocale(''), 'tr');
  assertEquals(renderPushCopy('discussion_message', 'Олена', 'uk'), 'Олена надсилає тобі повідомлення.');
  assertEquals(renderPushCopy('partner_answered', null, 'es').startsWith('Tu pareja'), true);
});

Deno.test('bundled messages count in every language, Ukrainian plurals included', () => {
  assertEquals(renderPushCopy('discussion_message', 'Олена', 'uk', 3), 'Олена: 3 нові повідомлення.');
  assertEquals(renderPushCopy('discussion_message', 'Олена', 'uk', 5), 'Олена: 5 нових повідомлень.');
  assertEquals(renderPushCopy('discussion_message', 'Олена', 'uk', 12), 'Олена: 12 нових повідомлень.');
  assertEquals(renderPushCopy('discussion_message', 'Олена', 'uk', 22), 'Олена: 22 нові повідомлення.');
  assertEquals(renderPushCopy('memory_message', 'Ana', 'pt-BR', 4), 'Ana te mandou 4 mensagens novas.');
  assertEquals(
    renderPushCopy('discussion_message', 'Lukas', 'de', 120),
    'Lukas hat dir 99 neue Nachrichten geschrieben.',
  );
});
