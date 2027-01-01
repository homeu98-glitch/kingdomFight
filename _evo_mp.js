/* 多人同步測試：host 觸發 20→1 進化，guest 收到變身 FX + 快照高級兵；guest 40 殺大招跨端同步 */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }

(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8799'}),stdio:'ignore'});
  try{
    await waitPort('http://localhost:8799/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const errsA = [], errsB = [];
    const mk = async (errs) => { const p = await b.newPage({viewport:{width:390,height:844}}); p.on('pageerror',e=>errs.push(String(e).slice(0,200))); return p; };
    const A = await mk(errsA), B = await mk(errsB);
    for (const p of [A,B]) await p.addInitScript(()=>{ try{ localStorage.setItem('kfd_sbOff','1'); }catch(e){} });
    await A.goto('http://localhost:8799/?room=EVMP');
    await A.waitForTimeout(800); await A.fill('#nameIn','房主A'); await A.click('#netJoin'); await A.waitForTimeout(800);
    await B.goto('http://localhost:8799/?room=EVMP');
    await B.waitForTimeout(800); await B.fill('#nameIn','賓客B'); await B.click('#netJoin'); await B.waitForTimeout(1200);
    await A.click('#ready'); await A.waitForTimeout(4500);
    const roles = await Promise.all([A,B].map(p=>p.evaluate(()=>({role:window.__G().netRole, slot:window.__G().mySlot, phase:window.__G().phase}))));
    console.log('roles:', JSON.stringify(roles));

    // 1) host 觸發 20→1 變身
    await A.evaluate(()=>window.__CMD({c:'evoForce', k:'arch', tier:1}));
    await B.waitForFunction(()=>window.__FX().some(f=>f.kind==='evoCharge'), null, {timeout:4000});
    console.log('guest saw evoCharge fx: true');
    await B.waitForFunction(()=>{ const t = window.__TIERS(0); return t.evoing === 0 && t.t1 >= 1; }, null, {timeout:8000});
    console.log('guest tiers after evo:', JSON.stringify(await B.evaluate(()=>window.__TIERS(0))));

    // 2) guest (slot 1) 儲滿 40 → 左上角彈出 → 撳護城 → 雙端 charge 清零
    const bSlot = roles[1].slot;
    await A.evaluate((s)=>window.__SETULT(s, 40), bSlot);
    await B.waitForFunction(()=>!document.getElementById('ultBox').classList.contains('ultHide'), null, {timeout:4000});
    console.log('guest ult popup shown at 40: true');
    await B.screenshot({path:'_mp_guest_ult.png'});
    await B.click('#ultGuard');
    await A.waitForFunction((s)=>window.__ULT(s)===0, bSlot, {timeout:4000});
    await B.waitForFunction(()=>window.__ULT(window.__G().mySlot)===0 && document.getElementById('ultBox').classList.contains('ultHide'), null, {timeout:4000});
    console.log('after guest ultGuard: host charge B =', await A.evaluate((s)=>window.__ULT(s), bSlot), '| guest charge =', await B.evaluate(()=>window.__ULT(window.__G().mySlot)));

    console.log('snapErr B:', await B.evaluate(()=>window.__snapErr||null));
    console.log('errsA:', errsA.join(' | ')||'none', '| errsB:', errsB.join(' | ')||'none');
    await b.close();
  } finally { srv.kill(); }
})().catch(e=>{ console.log('FAIL', e); process.exit(1); });
