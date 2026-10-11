import fs from 'node:fs/promises';
import assert from 'node:assert/strict';
const {PGlite}=await import(process.env.ATCHA_PGLITE_MODULE??'@electric-sql/pglite');
const db=new PGlite();
await db.exec(`create role anon;create role authenticated;create schema auth;
create function auth.uid() returns uuid language sql stable as $$select nullif(current_setting('request.jwt.claim.sub',true),'')::uuid$$;
create table couples(id uuid,timezone text);
create table couple_members(couple_id uuid,user_id uuid);
create function my_couple_id() returns uuid language sql stable security definer as $$select couple_id from couple_members where user_id=auth.uid() limit 1$$;
create table activities(id uuid,couple_id uuid,kind text,day date,completed_at timestamptz,game_type_id text,guide_id text);
create table activity_items(id uuid,activity_id uuid,couple_id uuid,revealed_at timestamptz,prompt jsonb);
create table game_types(id text,title jsonb);create table guides(id text,title jsonb);
create table memories(id uuid,couple_id uuid,title text,happened_on date,created_at timestamptz);`);
await db.exec(await fs.readFile(new URL('../../supabase/migrations/20261011003000_couple_calendar.sql',import.meta.url),'utf8'));
const c='10000000-0000-0000-0000-000000000001',c2='10000000-0000-0000-0000-000000000002',u='20000000-0000-0000-0000-000000000001',v='20000000-0000-0000-0000-000000000002';
await db.query("insert into couples values($1,'Europe/Istanbul'),($2,'America/New_York')",[c,c2]);
await db.query('insert into couple_members values($1,$2),($3,$4)',[c,u,c2,v]);
let n=0;
const uuid=()=>`30000000-0000-0000-0000-${String(++n).padStart(12,'0')}`;
async function daily(offset,{complete=true,sealed=false,couple=c}={}){
 const a=uuid();
 await db.query("insert into activities values($1,$2,'daily',(now() at time zone 'Europe/Istanbul')::date-$3::integer,case when $4 then now() else null end,null,null)",[a,couple,offset,complete]);
 await db.query('insert into activity_items values($1,$2,$3,case when $4 then null else now() end,$5)',[uuid(),a,couple,sealed,{tr:'Gerçek soru'}]);
}
await daily(1);await daily(2);await daily(4);await daily(0,{complete:false,sealed:true});await daily(0,{couple:c2});
await db.query("insert into memories values($1,$2,'Bugün eklenen geçmiş anı',date '2020-01-01',now())",[uuid(),c]);
await db.exec(`set role authenticated;set request.jwt.claim.sub='${u}';`);
async function call(params=[null,null,0]){return (await db.query('select couple_calendar($1,$2,$3) d',params)).rows[0].d;}
let d=await call();assert.equal(d.streak,2);assert.equal(d.today_complete,false);assert.equal(d.entries.filter(e=>e.type==='answer').length,3);assert.equal(d.entries.filter(e=>e.type==='memory').length,1);assert.equal(d.completed.includes(d.today),false);
assert.equal(JSON.stringify(d).includes('sealed'),false);
await assert.rejects(call([null,'2030-01-01',0]));await assert.rejects(call([null,null,-1]));
await db.exec(`set request.jwt.claim.sub='${v}';`);d=await call();assert.equal(d.entries.some(e=>e.type==='memory'),false);
await db.exec('reset role');await db.query("update activities set completed_at=now() where couple_id=$1 and day=(now() at time zone 'Europe/Istanbul')::date",[c]);
await db.query('update activity_items set revealed_at=now() where couple_id=$1 and revealed_at is null',[c]);
await db.exec(`set role authenticated;set request.jwt.claim.sub='${u}';`);d=await call();assert.equal(d.streak,3);assert.equal(d.today_complete,true);
// Full pagination: exactly 100 rows per page, no discarded day history.
await db.exec('reset role');for(let i=0;i<110;i++)await db.query('insert into memories values($1,$2,$3,current_date,now())',[uuid(),c,'Ek anı']);
await db.exec(`set role authenticated;set request.jwt.claim.sub='${u}';`);let first=await call(),second=await call([first.month,first.selected,100]);assert.equal(first.entries.length,100);assert.equal(first.has_more,true);assert.equal(second.has_more,false);assert.equal(new Set([...first.entries,...second.entries].map(e=>e.id)).size,first.entries.length+second.entries.length);
await db.exec('reset role;set role anon');await assert.rejects(call());
await db.close();console.log('Calendar: auth isolation, reveal gate, daily streak/gap, memory creation date, boundaries and pagination passed.');
