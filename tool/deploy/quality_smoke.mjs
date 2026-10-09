// Isolated hosted smoke. Uses ONLY accounts created in this invocation.
// ATCHA_SMOKE_KEYS points to a 0600 Supabase CLI API-key JSON file outside Git.
import fs from 'node:fs';
import crypto from 'node:crypto';
const url = process.env.ATCHA_SMOKE_URL;
if (url !== 'https://fbjmfrfafdmpanbmjhlj.supabase.co') throw Error('Unexpected project');
const keys = JSON.parse(fs.readFileSync(process.env.ATCHA_SMOKE_KEYS, 'utf8'));
const adminKey = keys.find(k => k.name === 'service_role')?.api_key;
const anon = keys.find(k => k.name === 'anon')?.api_key;
if (!adminKey || !anon) throw Error('Missing keys');
const run = 'quality-smoke-' + Date.now();
const users = [];
let passes = 0;
function check(ok, label) { if (!ok) throw Error(label); passes++; console.log('PASS', label); }
async function call(path, {token=adminKey, method='GET', body, headers={}, raw=false}={}) {
 const r = await fetch(url + path, {method, headers:{apikey:token === adminKey ? adminKey : anon, Authorization:'Bearer '+token, ...(body && !raw ? {'Content-Type':'application/json'}:{}), ...headers},body:body ? (raw ? body : JSON.stringify(body)):undefined});
 const data=raw ? await r.arrayBuffer() : await r.json().catch(()=>null);
 return {r,data};
}
async function ok(path, options) { const {r,data}=await call(path,options);if(!r.ok)throw Error(`${path.split('?')[0]} HTTP ${r.status} ${data?.code??data?.error??''}`);return data; }
async function rpc(u,name,body={}) { return ok('/rest/v1/rpc/'+name,{token:u.token,method:'POST',body}); }
async function makeUser(n) {
 const email=`${run}-${n}@atcha.test`;const password=crypto.randomBytes(24).toString('base64url');
 const data=await ok('/auth/v1/admin/users',{method:'POST',body:{email,password,email_confirm:true,user_metadata:{display_name:'Smoke '+n}}});
 const user={id:data.id,email};users.push(user);
 const session=await ok('/auth/v1/token?grant_type=password',{token:anon,method:'POST',body:{email,password}});user.token=session.access_token;return user;
}
try {
 const a=await makeUser('a'),b=await makeUser('b'),outside=await makeUser('outside');
 await rpc(a,'get_today',{p_timezone:'Europe/Istanbul'});
 const invite=await rpc(a,'create_invite');const joined=await rpc(b,'accept_invite',{p_code:invite[0].code});const couple=joined[0].couple_id;
 const today=await rpc(a,'get_today_all',{p_timezone:'Europe/Istanbul'});
 // get_today_all is the Today transport document: {today, answers, reactions}.
 const daily=today.today??today;
 check(Boolean(daily.item&&daily.rounds?.quiz&&daily.rounds?.game),'question + quiz + game available in one request');
 const again=await rpc(b,'get_today_all',{p_timezone:'Europe/Istanbul'});const other=again.today??again;
 check(daily.rounds.quiz.activity_id===other.rounds.quiz.activity_id&&daily.rounds.game.activity_id===other.rounds.game.activity_id,'same stable couple/day assignments');
 const quiz=await rpc(a,'get_session',{p_activity:daily.rounds.quiz.activity_id});check(quiz.items.length===5,'daily quiz contains five items');
 const packIds=[daily.rounds.quiz.pack?.id,daily.rounds.game.pack?.id].filter(Boolean).join(',');
 const tones=await ok(`/rest/v1/content_packs?id=in.(${packIds})&select=id,tone`);
 check([daily.rounds.quiz,daily.rounds.game].filter(r=>tones.find(p=>p.id===r.pack?.id)?.tone==='flirty').length===1,'a default couple gets exactly one flirty round');
 const copy=(await ok('/rest/v1/questions?id=eq.pr_eglenceli_12&select=options'))[0];
 check(copy.options[0].label.tr==='Kedilerle'&&copy.options[0].label.en==='A rule about cats','Turkish copy pass keeps option meaning and English');
 const item=daily.item;
 const value=item.format==='text'?{text:'Isolated smoke answer'}:item.format==='scale'?{scale:3}:item.format==='who'?{who:'me'}:{choice:item.options[0].id};
 await rpc(a,'submit_answer',{p_item:item.id,p_value:value,p_client_id:crypto.randomUUID()});
 let history=await rpc(a,'discussion_history');check(history.length>=1,'Discuss loads new daily answer');
 await rpc(b,'submit_answer',{p_item:item.id,p_value:value,p_client_id:crypto.randomUUID()});
 const aid=history.find(x=>x.kind==='daily').id;
 await rpc(a,'send_message',{p_activity:aid,p_body:'Isolated conversation',p_client_id:crypto.randomUUID()});
 const thread=await rpc(b,'get_discussion',{p_activity:aid});check(thread.messages.some(m=>m.body==='Isolated conversation'),'partner receives contextual chat');
 await rpc(a,'toggle_reaction',{p_activity:aid,p_emoji:'❤️',p_on:true});await rpc(a,'toggle_reaction',{p_activity:aid,p_emoji:'✨',p_on:true});
 const reactions=await rpc(b,'get_discussion',{p_activity:aid});check(reactions.reactions.length===2,'multiple emoji reactions preserved');
 const memory=(await ok('/rest/v1/memories',{token:a.token,method:'POST',headers:{Prefer:'return=representation'},body:{couple_id:couple,title:'Isolated smoke memory',body:'Temporary validation',happened_on:'2026-10-08'}}))[0];
 const photoPath=`${couple}/${memory.id}/${crypto.randomUUID().replaceAll('-','')}.jpg`;
 const photo=fs.readFileSync(new URL('../../screens_test/fixtures/photos/coffee.jpg',import.meta.url));
 await ok('/storage/v1/object/couple-media/'+photoPath,{token:a.token,method:'POST',headers:{'Content-Type':'image/jpeg'},body:photo,raw:true});
 await ok('/rest/v1/memory_media',{token:a.token,method:'POST',body:{couple_id:couple,memory_id:memory.id,storage_path:photoPath,width:600,height:600,position:0}});
 const list=await ok('/rest/v1/memories?id=eq.'+memory.id+'&select=*,memory_media(*)',{token:b.token});check(list.length===1&&list[0].title==='Isolated smoke memory'&&list[0].body==='Temporary validation'&&list[0].memory_media.length===1,'partner sees memory, caption and photo row');
 const signed=await ok('/storage/v1/object/sign/couple-media/'+photoPath,{token:b.token,method:'POST',body:{expiresIn:60}});
 const downloaded=await fetch(url+'/storage/v1'+signed.signedURL);const downloadedBytes=Buffer.from(await downloaded.arrayBuffer());check(downloaded.ok&&crypto.createHash('sha256').update(downloadedBytes).digest('hex')===crypto.createHash('sha256').update(photo).digest('hex'),'partner signed photo URL downloads original bytes');
 const denied=await call('/storage/v1/object/sign/couple-media/'+photoPath,{token:outside.token,method:'POST',body:{expiresIn:60}});check(!denied.r.ok,'unrelated couple cannot sign photo');
 await rpc(b,'send_memory_message',{p_memory:memory.id,p_body:'Partner comment',p_client_id:crypto.randomUUID()});
 await rpc(a,'send_memory_message',{p_memory:memory.id,p_body:'Creator reply',p_client_id:crypto.randomUUID()});
 const comments=await rpc(b,'get_memory_discussion',{p_memory:memory.id});check(comments.messages.length===2,'both partners converse on memory');
 const deniedChat=await call('/rest/v1/rpc/get_memory_discussion',{token:outside.token,method:'POST',body:{p_memory:memory.id}});check(!deniedChat.r.ok,'outsider cannot read memory discussion');
 // 1.0.2: skip, stale answers, question context, culture pack, products.
 const c=await makeUser('c'),d=await makeUser('d');
 await rpc(c,'get_today',{p_timezone:'Europe/Istanbul'});
 const inv2=await rpc(c,'create_invite');await rpc(d,'accept_invite',{p_code:inv2[0].code});
 const t2=await rpc(c,'get_today_all',{p_timezone:'Europe/Istanbul'});const day2=(t2.today??t2).item;
 const before=(await ok(`/rest/v1/activity_items?id=eq.${day2.id}&select=question_id`))[0].question_id;
 const skipped=await rpc(c,'skip_daily_question',{p_item:day2.id,p_reason:'not_for_us'});
 check(skipped.item_id===day2.id&&skipped.question_id!==before,'skipping swaps today\'s question in place');
 const stale=await call('/rest/v1/rpc/submit_answer',{token:d.token,method:'POST',body:{p_item:day2.id,p_value:{text:'x'},p_client_id:crypto.randomUUID(),p_question:before}});
 check(!stale.r.ok&&JSON.stringify(stale.data).includes('question_changed'),'an answer for the skipped question is refused');
 const ctx=await rpc(d,'question_context',{p_item:day2.id});
 check(typeof ctx.construct==='string'&&!('risk' in ctx)&&ctx.reviewed_by===null,'question context explains without risk tier or invented reviewer');
 const culture=await rpc(c,'start_game',{p_game_type:'what_would_you_do',p_pack:'kayin_aile',p_client_id:crypto.randomUUID()});
 const cultureRound=await rpc(c,'get_session',{p_activity:culture});check(cultureRound.items.length>=5,'a free culture pack plays a full round');
 const retired=(await ok('/rest/v1/questions?id=in.(rg_aile_04,rg_kiskanclik_03)&select=id,is_active'));
 check(retired.length===2&&retired.every(q=>q.is_active===false),'retired red/green items stay in the catalog, inactive');
 const plus=await call('/functions/v1/verify-purchase',{token:c.token,method:'POST',body:{platform:'play_store',product_id:'atcha_plus_monthly',receipt:'smoke-not-a-token'}});
 const unknown=await call('/functions/v1/verify-purchase',{token:c.token,method:'POST',body:{platform:'play_store',product_id:'atcha_lifetime',receipt:'smoke-not-a-token'}});
 check(unknown.r.status===400&&unknown.data?.error==='unknown_product'&&plus.data?.error!=='unknown_product','verify-purchase accepts atcha_plus_*, rejects unknown products');
 console.log(`HOSTED SMOKE ${passes} passed / 0 failed`);
} finally {
 for (const u of users) {
  if (!u.email.startsWith(run+'-')) throw Error('Cleanup scope mismatch');
  // Application lifecycle removes only this newly-created account's space.
  if (u.token) await rpc(u,'delete_my_account').catch(()=>null);
  const exists=await call('/auth/v1/admin/users/'+u.id);
  if(exists.r.ok) await ok('/auth/v1/admin/users/'+u.id,{method:'DELETE'});
 }
 console.log('Temporary smoke accounts cleaned');
}
