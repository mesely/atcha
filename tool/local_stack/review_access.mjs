// Development-only review controls for the isolated verification stack.
// No shipped application switch, no embedded credentials, no hosted writes.
import fs from 'node:fs';
import { execFileSync } from 'node:child_process';
const mode = process.argv[2];
if (!['preview', 'free', 'paid'].includes(mode)) throw new Error('Usage: node tool/local_stack/review_access.mjs preview|free|paid');
const env = Object.fromEntries(fs.readFileSync(new URL('../.stack/docker/env', import.meta.url), 'utf8').split('\n').filter(x => x.includes('=')).map(x => [x.slice(0,x.indexOf('=')),x.slice(x.indexOf('=')+1)]));
if (env.SUPABASE_URL !== 'http://127.0.0.1:55321') throw new Error('Only the isolated local verification stack is allowed.');
const sql = `
do $$ declare a uuid; b uuid; c uuid; begin
  select id into a from auth.users where email='slmnylmz2002@gmail.com';
  select id into b from auth.users where email='hilalsayarr5@gmail.com';
  select x.couple_id into c from couple_members x join couple_members y on y.couple_id=x.couple_id
    where x.user_id=a and y.user_id=b and x.left_at is null and y.left_at is null;
  if a is null or b is null or c is null then raise exception 'Seeded review couple missing'; end if;
  -- Hide backend-test catalog fixtures during owner review; keep their history.
  update game_types set is_active=false where left(id,2)='t_';
  update content_packs set is_active=false where left(id,2)='t_';
  update questions set is_active=false where left(id,2)='t_';
  update guides set is_active=false where left(id,2)='t_';
  update date_ideas set is_active=false where left(id,2)='t_';
  -- Only our single marked test purchase changes; no real or other test purchases.
  update purchases set status='expired',expires_at=now()-interval '1 second'
    where store_ref='local-v103-review' and user_id=a and environment='sandbox';
  update couples set preview_started_at=now()-interval '${mode === 'free' ? '4 days' : '1 hour'}',
    preview_expires_at=now()+interval '${mode === 'free' ? '-1 day' : '71 hours'}' where id=c;
  ${mode === 'paid' ? `insert into purchases(user_id,platform,product_id,store_ref,status,expires_at,environment)
    values(a,'app_store','atcha_plus_monthly','local-v103-review','active',now()+interval '30 days','sandbox')
    on conflict(platform,store_ref) do update set status='active',expires_at=excluded.expires_at;` : ''}
  -- Explicit disposable review fixture, private to this local couple; idempotent.
  -- Older review runs inserted as a service user: replace only that ownerless fixture.
  delete from memories where couple_id=c and created_by is null
    and title='Yerel inceleme · geçen yıl bugün';
  perform set_config('request.jwt.claim.sub', a::text, true);
  if not exists(select 1 from memories where couple_id=c and title='Yerel inceleme · geçen yıl bugün') then
    insert into memories(couple_id,created_by,title,body,happened_on)
      values(c,a,'Yerel inceleme · geçen yıl bugün','Yalnızca aday tarayıcı incelemesi için örnek anı.',
        (couple_day(c)-interval '1 year')::date);
  end if;
  perform set_config('request.jwt.claim.sub', '', true);
  perform bump_pulse(c, 'access');
end $$;`;
execFileSync('docker', ['exec','-i','supabase_db_atcha-verification','psql','-U','postgres','-d','postgres','-v','ON_ERROR_STOP=1'], { input: sql, stdio: ['pipe','ignore','pipe'] });
console.log(`Local review access: ${mode}. Refresh the browser to see the authoritative state.`);
