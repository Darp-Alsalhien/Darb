const c=require('./common');const sleep=ms=>new Promise(r=>setTimeout(r,ms));
(async()=>{const b=await c.chromium.launch();
for(const mode of [500,'offline']){
const ctx=await b.newContext({viewport:{width:1440,height:900}});await ctx.clock.install();const a=await ctx.newPage();
await a.goto(c.W+'/en/login');await a.locator('input[type=email]').fill(c.A['teacher.a1'].email);await a.locator('input[type=password]').fill(c.A['teacher.a1'].password);await a.locator('button[type=submit]').click();await a.waitForURL(u=>!/login/.test(u.pathname));await a.waitForTimeout(2000);
let n=0;const down=r=>{n++;return mode===500?r.fulfill({status:500,body:'{}',headers:{'access-control-allow-origin':c.W,'access-control-allow-credentials':'true'},contentType:'application/json'}):r.abort()};
await ctx.route('http://localhost:18089/**',down);
for(let i=0;i<40;i++){await ctx.clock.fastForward(30000);await sleep(150)}
console.log(mode,'20 simulated minutes down: requests',n,'| signed in',!!(await a.evaluate(()=>localStorage.getItem('darb.refreshToken'))),'|',a.url().replace(c.W,''));
await a.reload();for(let i=0;i<6;i++){await ctx.clock.fastForward(2000);await sleep(500)}
console.log(' reload while down:',a.url().replace(c.W,''),(await c.text(a)).replace(/\n+/g,' | ').slice(0,200));
await ctx.unroute('http://localhost:18089/**',down);
await a.getByRole('button',{name:/try again|retry/i}).first().click({timeout:5000}).catch(e=>console.log(' no retry button'));for(let i=0;i<6;i++){await ctx.clock.fastForward(1000);await sleep(500)}
console.log(' after recovery:',a.url().replace(c.W,''),(await c.text(a)).replace(/\n+/g,' | ').slice(0,160));await ctx.close();}
await b.close()})();
