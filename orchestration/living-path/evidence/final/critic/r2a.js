const c=require('./common');const fs=require('fs');
const r=JSON.parse(fs.readFileSync('/tmp/critic-api/r2.json')),st=JSON.parse(fs.readFileSync('/tmp/critic-api/state.json'));
(async()=>{const b=await c.chromium.launch();
{const ctx=await b.newContext({viewport:{width:390,height:844}});const p=await ctx.newPage();
 await p.goto(c.W+'/de/login');await p.locator('input[type=email]').fill(r.par);await p.locator('input[type=password]').fill(st.pw);await p.locator('button[type=submit]').click();await p.waitForURL(/dashboard/);await p.waitForTimeout(3000);
 await c.shot(p,'r2-parent-attention-de-390');const t=await c.text(p);console.log('DASH',t.split('\n').filter(l=>/Entschuld|Aufmerk|Critic|gefehlt/i.test(l)).slice(0,8));
 await c.go(p,`/de/family/${r.kid}`);await p.waitForTimeout(2000);console.log('CHILD',(await c.text(p)).split('\n').filter(l=>/Entschuld|Grund|Warte|warte/i.test(l)).slice(0,8));await c.shot(p,'r2-parent-child-de-390');
 await ctx.close();}
{const {ctx,page}=await c.open(b,'parent.two','en',1440);const third=[];page.on('request',q=>{const u=new URL(q.url());if(!/localhost/.test(u.host)&&u.protocol.startsWith('http'))third.push(u.host)});
 await c.go(page,'/en/achievements');await page.waitForTimeout(2000);await c.shot(page,'r2-parent-awards');console.log('AWARDS',(await page.locator('main li').allInnerTexts()).map(s=>s.replace(/\n+/g,' | ')));
 const f=await page.evaluate(async()=>{await document.fonts.ready;return [...new Set([...document.fonts].filter(f=>f.status==='loaded').map(f=>f.family+' '+f.weight))]});console.log('FONTS',f,'third',third);await ctx.close();}
for(const l of ['en','ar','de']){const ctx=await b.newContext();const p=await ctx.newPage();const third=new Set(),fonts=[];p.on('request',q=>{const u=new URL(q.url());if(u.host!=='localhost:4173'&&u.protocol.startsWith('http'))third.add(u.host)});p.on('response',q=>{if(/woff|ttf/.test(q.url()))fonts.push(q.status()+' '+q.url().split('/').pop())});
 await p.goto(`${c.W}/${l}/login`);await p.waitForTimeout(2000);console.log(l,'third',[...third],fonts);await ctx.close();}
await b.close()})();
