/* 網路頻寬 / 流暢度基準：300 兵 P2P 雙端 */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const room = 'BNC' + String(Math.floor(Math.random()*900+100));
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8794'}),stdio:'ignore'});
  try{
    await waitPort('http://localhost:8794/');
    const browser = await chromium.launch({ channel:'chrome', headless:true });
    const mk = async () => { const p = await browser.newPage({ viewport:{width:390,height:844} }); p._errs=[]; p.on('pageerror', e=>p._errs.push(String(e).slice(0,200))); return p; };
    const A = await mk(), B = await mk();
    await A.goto('http://localhost:8794/?room='+room); await B.goto('http://localhost:8794/?room='+room);
    await A.waitForTimeout(800); await B.waitForTimeout(800);
    await A.fill('#nameIn','HA'); await A.click('#netJoin'); await A.waitForTimeout(1100);
    await B.fill('#nameIn','GB'); await B.click('#netJoin'); await B.waitForTimeout(1800);
    for (let i=0;i<28;i++){ if (await A.evaluate(()=>window.__G().phase==='play')) break; await A.waitForTimeout(1000); }
    console.log('phase A/B:', await A.evaluate(()=>window.__G().phase), await B.evaluate(()=>window.__G().phase));
    await A.evaluate(() => { for (let i=0;i<150;i++) window.__CMD({ c:'spawn', k: ['sword','arch','pike'][i%3] }); });
    await B.evaluate(() => { for (let i=0;i<150;i++) window.__CMD({ c:'spawn', k: ['sword','arch','pike'][i%3] }); });
    await A.waitForTimeout(2500);
    console.log('p2p A/B:', await A.evaluate(()=>window.__NET().p2p), await B.evaluate(()=>window.__NET().p2p));
    console.log('units host:', JSON.stringify(await A.evaluate(()=>window.__FACTIONS())));
    console.log('snap bytes:', await A.evaluate(()=>JSON.stringify(window.__SNAP()).length));
    const n0A = await A.evaluate(()=>window.__NET().ns), t0 = Date.now();
    const rafB = B.evaluate(() => new Promise(res => { const ts=[]; let last=performance.now(); let n=0;
      function f(now){ ts.push(now-last); last=now; if(++n<220) requestAnimationFrame(f);
        else { const s=ts.slice(10); const avg=s.reduce((a,b)=>a+b,0)/s.length; const sorted=s.slice().sort((a,b)=>a-b);
          res({ avg:+avg.toFixed(2), p95:+sorted[Math.floor(s.length*0.95)].toFixed(2), max:+Math.max(...s).toFixed(2) }); } }
      requestAnimationFrame(f); }));
    await A.waitForTimeout(3200);
    const n1A = await A.evaluate(()=>window.__NET().ns), dt = (Date.now()-t0)/1000;
    console.log('host net delta:', JSON.stringify({ sendPerSec:+((n1A.sendPerSec-n0A.sendPerSec)/1).toFixed(1), kbDelta:+(((n1A.sendKBps-n0A.sendKBps))).toFixed(1), dup:n1A.dup }));
    console.log('guest rAF:', JSON.stringify(await rafB));
    console.log('perf A:', JSON.stringify(await A.evaluate(()=>window.__PERF())));
    console.log('perf B:', JSON.stringify(await B.evaluate(()=>window.__PERF())));
    console.log('errs:', A._errs.concat(B._errs).join('|')||'none');
    await browser.close();
  } finally { srv.kill(); }
})().catch(e=>{ console.log('FAIL', e); process.exit(1); });
