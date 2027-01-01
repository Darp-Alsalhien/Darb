const c=require('./common');const fs=require('fs');const W=c.W;const API='http://localhost:18089';
const st=JSON.parse(fs.readFileSync('/tmp/critic-api/state.json'));const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const k=i=>`critic.k${i}.${st.sfx}@livingpath.test`;
const H={'access-control-allow-origin':W,'access-control-allow-credentials':'true','access-control-allow-headers':'authorization,content-type','access-control-allow-methods':'GET,PUT,POST,DELETE'};
async function login(email){const r=await fetch(API+'/api/v1/auth/login',{method:'POST',headers:{'content-type':'application/json'},body:JSON.stringify({email,password:st.pw})});return (await r.json()).data}
const world=async i=>{const s=await login(k(i));const r=await fetch(`${API}/api/v1/journey/student/${st.kids[i][0]}`,{headers:{authorization:'Bearer '+s.accessToken}});return (await r.json()).data.pathWorld};
const setWorld=async(i,w)=>{const s=await login(k(i));await fetch(`${API}/api/v1/journey/me/world`,{method:'PUT',headers:{'content-type':'application/json',authorization:'Bearer '+s.accessToken},body:JSON.stringify({world:w})})};
async function ui(p,email){await p.locator('input[type=email]').fill(email);await p.locator('input[type=password]').fill(st.pw);await p.locator('button[type=submit]').click();await p.waitForURL(u=>!/login/.test(u.pathname))}
(async()=>{const b=await c.chromium.launch();
for(const variant of ['second tab signs in while the refresh is slow','B already stored, this tab not yet told']){
 await setWorld(0,'VALLEY');await setWorld(1,'VALLEY');
 const ctx=await b.newContext({viewport:{width:1440,height:900}});const a=await ctx.newPage();
 await a.goto(W+'/en/login');await ui(a,k(0));await a.goto(W+'/en/journey');await a.waitForTimeout(3000);
 const puts=[];let first=true;const other=await login(k(1));
 const who=h=>{try{return JSON.parse(Buffer.from(h.authorization.split('.')[1],'base64url')).sub.slice(0,8)}catch{return '-'}};
 await a.route(API+'/api/v1/journey/me/world',async route=>{const q=route.request();if(q.method()!=='PUT')return route.fulfill({status:204,headers:H});
   puts.push(who(q.headers()));if(!first)return route.continue();first=false;
   if(variant.startsWith('B already'))await a.evaluate(s=>{localStorage.setItem('darb.accessToken',s.accessToken);localStorage.setItem('darb.refreshToken',s.refreshToken);localStorage.setItem('darb.user',JSON.stringify({userId:s.userId,fullName:s.fullName,role:s.role,email:s.email,tokenType:s.tokenType,expiresIn:s.expiresIn}))},other);
   await route.fulfill({status:401,headers:H,contentType:'application/json',body:'{"success":false}'})});
 if(variant.startsWith('second'))await a.route(API+'/api/v1/auth/refresh',async route=>{if(route.request().method()==='POST')await sleep(15000);await route.continue().catch(()=>{})});
 await a.getByRole('radio',{name:/Sea of Light/}).click({force:true});
 if(variant.startsWith('second')){await sleep(1500);const t=await ctx.newPage();await t.goto(W+'/en/dashboard');await t.waitForTimeout(2000);
   await t.getByRole('button',{name:/Omar Critic/}).first().click();await t.getByRole('menuitem',{name:/sign out|log ?out/i}).click();await t.waitForURL(/login/);await ui(t,k(1));await sleep(16000);}
 else await sleep(5000);
 console.log(variant,'| PUTs sent with token of',puts,'| A userId',(await login(k(0))).userId.slice(0,8),'B',other.userId.slice(0,8),'| world A',await world(0),'world B',await world(1));
 await ctx.close();}
await b.close()})();
