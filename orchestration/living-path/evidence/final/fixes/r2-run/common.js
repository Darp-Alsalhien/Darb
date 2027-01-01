const R='/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62';
const {chromium}=require(R+'/e2e/node_modules/playwright');
const fs=require('fs');
const A={};for(const a of JSON.parse(fs.readFileSync(R+'/orchestration/living-path/stack/accounts.json')))A[a.email.split('@')[0]]=a;
const OUT=R+'/orchestration/living-path/evidence/final/fixes/r2-run';
const W=process.env.DARB_W||'http://localhost:4177';
const LIVE=/:(8089|8090|8091|15432)\b/;
const log=[];
async function open(browser,who,locale,width,opts={}){
  const ctx=await browser.newContext({viewport:{width,height:width<600?844:900},...opts});
  await ctx.route(LIVE,r=>{log.push('BLOCKED LIVE '+r.request().url());r.abort()});
  const page=await ctx.newPage();
  page.on('console',m=>{if(m.type()==='error')log.push(`[${who} ${locale}] console ${m.text().slice(0,200)}`)});
  page.on('pageerror',e=>log.push(`[${who} ${locale}] pageerror ${e.message.slice(0,200)}`));
  page.on('request',r=>{const u=new URL(r.url());if(![new URL(W).host,'localhost:18089'].includes(u.host)&&u.protocol.startsWith('http'))log.push('3rd '+u.host)});
  if(who){await page.goto(`${W}/${locale}/login`);
    await page.locator('input[type=email]').fill(A[who].email);await page.locator('input[type=password]').fill(A[who].password);
    await page.locator('button[type=submit]').click();await page.waitForURL(/dashboard|admin|onboarding|mosques/,{timeout:20000});}
  return {ctx,page};
}
async function go(page,path){await page.goto(W+path);await page.waitForLoadState('networkidle').catch(()=>{});await page.waitForTimeout(1500)}
async function shot(page,name,full=true){await page.screenshot({path:`${OUT}/${name}.png`,fullPage:full})}
const text=p=>p.locator('body').innerText();
module.exports={chromium,A,OUT,W,open,go,shot,text,log,R};
