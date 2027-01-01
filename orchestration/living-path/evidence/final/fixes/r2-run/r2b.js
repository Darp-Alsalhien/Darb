const c=require('./common');
const W=c.W;
async function signin(p,who,loc='en'){await p.goto(`${W}/${loc}/login`);await p.locator('input[type=email]').fill(c.A[who].email);await p.locator('input[type=password]').fill(c.A[who].password);await p.locator('button[type=submit]').click();await p.waitForURL(/dashboard|onboarding|admin|mosques|circles/)}
const who=p=>p.evaluate(()=>JSON.parse(localStorage.getItem('darb.user')||'null')?.email||null);
const sleep=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await c.chromium.launch();
const mode=process.argv[2];
const ctx=await b.newContext({viewport:{width:1440,height:900}});
const calls=[];ctx.on('response',r=>{if(r.url().includes('/auth/refresh'))calls.push(r.status())});
await ctx.clock.install();
if(mode==='tabs'||mode==='onetab'){
 const a=await ctx.newPage();await signin(a,'teacher.a1');await a.waitForTimeout(2500);
 let bb;if(mode==='tabs'){bb=await ctx.newPage();await bb.goto(W+'/en/dashboard');await bb.waitForTimeout(2500);}
 for(let i=1;i<=5;i++){await ctx.clock.fastForward(15*60*1000);await sleep(3000);console.log(mode,'cycle',i,'refresh statuses',calls.join(','),'| stored user',await who(a),'| tabA',a.url().replace(W,''),bb?'| tabB '+bb.url().replace(W,''):'');calls.length=0;if(!(await who(a)))break;}
}
if(mode==='roster'){
 const a=await ctx.newPage();await signin(a,'teacher.a1');await a.waitForTimeout(2000);
 await a.goto(`${W}/en/attendance/circle/${c.A['student.rich'].circleId}`);await a.waitForTimeout(3000);
 await a.getByRole('button',{name:'All present'}).click();await a.waitForTimeout(500);
 const line=async()=>(await c.text(a)).split('\n').find(l=>/unsaved/.test(l));
 console.log('before',await line());await ctx.clock.fastForward(14*60*1000+30000);await sleep(4000);console.log('after token refresh',await line(),'refresh',calls.join(','));
 await c.shot(a,'r2-roster-after-refresh',false);
}
if(mode==='switch'){
 const a=await ctx.newPage();await signin(a,'admin.a');await a.waitForTimeout(2000);
 const nav=async name=>{await a.getByRole('link',{name,exact:true}).first().click();await a.waitForTimeout(2000)};
 await nav('Students');console.log('admin students has Sophie',(await c.text(a)).includes('Sophie Whitaker'));
 // second tab signs out and another account signs in
 const bb=await ctx.newPage();await bb.goto(W+'/en/dashboard');await bb.waitForTimeout(2000);
 await bb.getByRole('button',{name:/Huda/}).first().click();await bb.getByRole('menuitem',{name:/sign out|log ?out/i}).click();await sleep(2000);
 console.log('after sign-out in tab B: tabA',a.url().replace(W,''),'user',await who(a));
 await bb.locator('input[type=email]').fill(c.A['parent.two'].email);await bb.locator('input[type=password]').fill(c.A['parent.two'].password);
 // same SPA, no reload, in tab A
 await a.route('**/api/v1/students?**',async r=>{await sleep(6000);await r.continue()});
 await a.locator('input[type=email]').fill(c.A['parent.two'].email);await a.locator('input[type=password]').fill(c.A['parent.two'].password);await a.locator('button[type=submit]').click();await a.waitForURL(u=>!/login/.test(u.pathname));await a.waitForTimeout(2500);console.log('after sign-in',a.url().replace(W,''));console.log('first view has Sophie:',(await c.text(a)).includes('Sophie Whitaker'));
 await nav('Students');const t=await c.text(a);console.log('as parent, same tab: user',await who(a),'| sees Sophie Whitaker (not their child):',t.includes('Sophie Whitaker'));
 await c.shot(a,'r2-parent-after-admin',false);
}
await b.close()})();
