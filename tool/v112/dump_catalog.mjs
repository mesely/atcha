// Replays every migration on PGlite and dumps the live catalogue (questions, packs, game types)
// as JSON, for the audit and the repeat checks.
//   ATCHA_PGLITE=/tmp/atcha_pg/node_modules/@electric-sql/pglite node tool/v112/dump_catalog.mjs <out.json> [maxMigration]
import fs from 'node:fs/promises';
if (process.argv[3]) process.env.ATCHA_MAX_MIGRATION = process.argv[3];
const { db } = await import('../v108/pg.mjs');
const q = (await db.query(`select q.id, q.pack_id, q.game_type_id as gt, q.format, q.prompt, q.options, q.scale_labels, q.tone,
  q.daily_rank, q.is_active, q.presentation, q.construct, q.depth, q.risk, q.target_effect, q.followup_type, q.locales, q.intensity,
  q.cultural_tags, q.evidence_ids from public.questions q order by q.id`)).rows;
const packs = (await db.query(`select id, title, description, tone, is_premium, sort_order, is_active, art, requires_intimate, locales, intimacy_tier
  from public.content_packs order by sort_order, id`)).rows;
const games = (await db.query(`select id, title, subtitle, mode, round_size, sort_order, is_active, category from public.game_types order by sort_order`)).rows;
await fs.writeFile(process.argv[2], JSON.stringify({ questions: q, packs, games }, null, 1));
console.log('questions', q.length, 'packs', packs.length, 'games', games.length);
await db.close();
