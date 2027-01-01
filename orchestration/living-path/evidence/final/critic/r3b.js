const c=require('./common');const fs=require('fs');const W=c.W;const API='http://localhost:18089';
const st=JSON.parse(fs.readFileSync('/tmp/critic-api/state.json'));const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const sub=h=>{try{return JSON.parse(Buffer.from(h.authorization.split('.')[1],'base64url')).sub.slice(0,8)}catch{return '-'}};
async function ui(p,who){await p.locator('input[type=email]').fill(c.A[who].email);await p.locator('input[type=password]').fill(c.A[who].password);await p.locator('button[type=submit]').click();await p.waitForURL(u=>!/login/.test(u.pathname))}
const signout=async(p,name)=>{await p.getByRole('button',{name}).first().click();await p.getByRole('menuitem',{name:/sign out|log ?out/i}).click();await p.waitForURL(/login/)};
const mode=process.argv[2];
(async()=>{const b=await c.chromium.launch();const ctx=await b.newContext({viewport:{width:1440,height:900}});
const errs=[];ctx.on('weberror',e=>errs.push(e.error().message.slice(0,120)));
if(mode==='midsave'||mode==='signout'){
 const a=await ctx.newPage();await a.goto(W+'/en/login');await ui(a,'admin.a');await a.goto(`${W}/en/attendance/circle/${st.cid}`);await a.waitForTimeout(2500);
 await a.locator('input[type=date]').fill(mode==='midsave'?'2026-12-16':'2026-12-17');await a.waitForTimeout(1500);
 const posts=[];ctx.on('request',q=>{if(/POST|PUT/.test(q.method()))posts.push('['+q.method()+' '+q.url().split('/api/v1/')[1]+' '+sub(q.headers())+']')});await ctx.route(API+'/api/v1/attendance',async r=>{if(r.request().method()!=='POST')return r.continue();posts.push(sub(r.request().headers()));await sleep(7000);const x=await r.fetch().catch(()=>null);if(x){posts.push('->'+x.status());await r.fulfill({response:x}).catch(()=>{})}});
 await a.getByRole('button',{name:'All present'}).click();await a.getByRole('button',{name:'Save attendance'}).click();await sleep(1000);
 const t=await ctx.newPage();await t.goto(W+'/en/dashboard');await t.waitForTimeout(1500);await signout(t,/Huda/);
 if(mode==='midsave')await ui(t,'teacher.a1');
 await sleep(24000);console.log(mode,'posts (token owner, status)',posts.join(' '),'| tab A',a.url().replace(W,''),'|',(await c.text(a)).split('\n').filter(l=>/abort|fail|Saved|could|signal/i.test(l)).slice(0,4));
}
if(mode==='nolocks'){
 await ctx.addInitScript(()=>{Object.defineProperty(Navigator.prototype,'locks',{get:()=>undefined})});await ctx.clock.install();
 const calls=[];ctx.on('response',r=>{if(r.url().includes('/auth/refresh'))calls.push(r.status())});
 const a=await ctx.newPage();await a.goto(W+'/en/login');await ui(a,'teacher.a1');await a.waitForTimeout(2000);const t=await ctx.newPage();await t.goto(W+'/en/dashboard');await t.waitForTimeout(2000);
 console.log('locks',await a.evaluate(()=>typeof navigator.locks));
 for(let i=1;i<=8;i++){await ctx.clock.fastForward(15*60*1000);await sleep(2500);const s=await a.evaluate(()=>!!localStorage.getItem('darb.refreshToken'));console.log('cycle',i,calls.splice(0).join(','),'signed in',s,a.url().replace(W,''),t.url().replace(W,''));if(!s)break}
}
if(mode==='form'){
 await ctx.clock.install();const calls=[];ctx.on('response',r=>{if(r.url().includes('/auth/refresh'))calls.push(r.status())});
 const a=await ctx.newPage();await a.goto(W+'/en/login');await ui(a,'admin.a');await a.goto(W+'/en/achievements');await a.waitForTimeout(3000);
 await a.getByRole('button',{name:'Award achievement'}).first().click();const d=a.getByRole('dialog');await d.locator('#achievement-title').fill('half filled');
 await ctx.clock.fastForward(14.5*60*1000);await sleep(3000);console.log('this tab refresh',calls.splice(0).join(','),'| dialog open',await d.count(),'title',await d.locator('#achievement-title').inputValue().catch(()=>null));
 const t=await ctx.newPage();await t.goto(W+'/en/dashboard');await t.waitForTimeout(1500);
 await t.evaluate(async api=>{const r=await fetch(api+'/api/v1/auth/refresh',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({refreshToken:localStorage.getItem('darb.refreshToken')})});const s=(await r.json()).data;localStorage.setItem('darb.accessToken',s.accessToken);localStorage.setItem('darb.refreshToken',s.refreshToken);new BroadcastChannel('darb:auth').postMessage({type:'SESSION_UPDATED',session:s})},API);
 await sleep(3000);console.log('other tab refresh',calls.splice(0).join(','),'| dialog open',await d.count(),'title',await d.locator('#achievement-title').inputValue().catch(()=>null));
}
if(mode==='aba'){
 const a=await ctx.newPage();await a.goto(W+'/en/login');await ui(a,'admin.a');await a.goto(W+'/en/students');await a.waitForTimeout(2000);
 const t=await ctx.newPage();await t.goto(W+'/en/dashboard');await t.waitForTimeout(1500);
 await signout(t,/Huda/);await ui(t,'admin.b');await t.waitForTimeout(300);await t.locator('header button').last().click();await t.getByRole('menuitem',{name:/sign out|log ?out/i}).click();await t.waitForURL(/login/);await ui(t,'admin.a');await sleep(4000);
 console.log('A-B-A: tab A',a.url().replace(W,''),(await c.text(a)).includes('Huda'),'Sophie visible',(await c.text(a)).includes('Sophie'));
}
if(mode==='expired'){
 const a=await ctx.newPage();await a.goto(W+'/en/login');await ui(a,'parent.two');await a.waitForTimeout(1500);
 await a.evaluate(()=>{localStorage.setItem('darb.accessToken','x.y.z');localStorage.setItem('darb.refreshToken','garbage')});
 await a.goto(W+'/en/attendance');await a.waitForURL(/login/,{timeout:15000});console.log('expired ->',a.url().replace(W,''));
 await ui(a,'parent.two');await a.waitForTimeout(3000);console.log('same account again',a.url().replace(W,''),(await c.text(a)).includes('Maryam'));
 await a.evaluate(()=>{localStorage.setItem('darb.accessToken','x.y.z');localStorage.setItem('darb.refreshToken','garbage')});
 await a.getByRole('link',{name:'Messages',exact:true}).first().click();await a.waitForURL(/login/,{timeout:15000});await ui(a,'admin.b');await a.waitForTimeout(3000);
 console.log('other account after expiry',a.url().replace(W,''),(await c.text(a)).includes('Maryam'));
}
console.log('page errors',errs.slice(0,3));await b.close()})();
