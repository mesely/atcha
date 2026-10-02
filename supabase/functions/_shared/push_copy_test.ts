import { assert, assertEquals } from 'jsr:@std/assert@1';
import { firstName, normalizeLocale, PUSH_KINDS, pushTemplates, renderPushCopy } from './push_copy.ts';

Deno.test('push copy: exact Turkish strings', () => {
  const tr = (k: Parameters<typeof renderPushCopy>[0]) => renderPushCopy(k, 'Hilal', 'tr');
  assertEquals(tr('daily_ready'), 'Bugünün sorusu hazır.');
  assertEquals(tr('partner_answered'), 'Hilal bugünün sorusunu cevapladı.');
  assertEquals(tr('reveal_ready'), 'Cevaplar açılmaya hazır.');
  assertEquals(tr('partner_reacted'), 'Hilal cevabına bir tepki bıraktı.');
  assertEquals(tr('game_started'), 'Hilal yeni bir oyun başlattı.');
  assertEquals(tr('game_turn'), 'Hilal oyundaki turunu tamamladı.');
  assertEquals(tr('game_results'), 'Oyunun sonuçları açılmaya hazır.');
  assertEquals(tr('partner_joined'), 'Hilal katıldı. Artık ikiniz de buradasınız.');
  assertEquals(tr('partner_left'), 'Ortak alanınız kapatıldı.');
  assertEquals(tr('anniversary'), 'Bugün sizin için özel bir gün.');
  assertEquals(tr('milestone'), 'Yeni bir dönüm noktası.');
  assertEquals(tr('gentle_reminder'), 'Bugünün sorusu hâlâ açık.');
  assertEquals(tr('premium_shared'), "Hilal Premium'u ikiniz için açtı.");
});

Deno.test('push copy: English strings exist for every kind and are natural', () => {
  assertEquals(renderPushCopy('partner_answered', 'Can', 'en'), "Can answered today's question.");
  assertEquals(renderPushCopy('premium_shared', 'Can', 'en'), 'Can unlocked Premium for both of you.');
  for (const k of PUSH_KINDS) assert(renderPushCopy(k, 'Can', 'en').length > 5, k);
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
  assertEquals(out, 'Hilal bugünün sorusunu cevapladı.');
  // Kinds without {name} never include it.
  assertEquals(renderPushCopy('daily_ready', 'Hilal', 'tr').includes('Hilal'), false);
});

Deno.test('push copy: name sanitising and fallbacks', () => {
  assertEquals(renderPushCopy('partner_answered', null, 'tr'), 'Partnerin bugünün sorusunu cevapladı.');
  assertEquals(renderPushCopy('partner_answered', '   ', 'en'), "Your partner answered today's question.");
  assertEquals(firstName('  Ayşe\u0000‮ Nur '), 'Ayşe');
  assertEquals(firstName('{name}x'), 'name');
  assertEquals(firstName('Abcdefghijklmnopqrstuvwxyz0123'), 'Abcdefghijklmnopqrstuvwx');
  assertEquals(normalizeLocale('en'), 'en');
  assertEquals(normalizeLocale('en-GB'), 'en');
  assertEquals(normalizeLocale('de'), 'tr');
  assertEquals(normalizeLocale(undefined), 'tr');
});
