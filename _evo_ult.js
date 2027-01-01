const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8791'}),stdio:'ignore'});
  try{
    await waitPort('http://localhost:8791/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const p = await b.newPage({viewport:{width:390,height:844}});
    const errs=[]; p.on('pageerror',e=>errs.push(String(e).slice(0,240)));
    await p.goto('http://localhost:8791/?n=6');
    await p.evaluate(()=>{ localStorage.setItem('kfd_sbOff','1'); });
    await p.reload(); await p.waitForTimeout(700);
    await p.click('#ready'); await p.waitForTimeout(4400);
    console.log('start phase:', await p.evaluate(()=>window.__G().phase));

    // 1) 20 小兵 -> 1 高級兵（1.5 秒變身）
    await p.evaluate(()=>window.__CMD({c:'evoForce', k:'sword', tier:1}));
    await p.waitForTimeout(380);
    const mid1 = await p.evaluate(()=>({ tiers: window.__TIERS(0), fx: window.__FX().map(f=>f.kind) }));
    console.log('EVO1 mid (0.4s):', JSON.stringify(mid1));
    // 將鏡頭對準主城集結點附近影低變身光柱
    await p.evaluate(()=>{ const c0 = window.__G().cities[0]; window.__CAMTO(c0.x*0.75, c0.z*0.75, 1.25); });
    await p.screenshot({path:'_evo_charge.png'});
    await p.waitForFunction(()=>{ const t = window.__TIERS(0); return t.evoing === 0 && t.t1 >= 1; }, null, {timeout:8000});
    const end1 = await p.evaluate(()=>({ tiers: window.__TIERS(0), fx: window.__FX().map(f=>f.kind) }));
    console.log('EVO1 done:', JSON.stringify(end1));
    await p.screenshot({path:'_evo_done1.png'});

    // 2) 5 高級兵 -> 1 終極兵
    const t1Before = (await p.evaluate(()=>window.__TIERS(0))).t1;
    await p.evaluate(()=>window.__CMD({c:'evoForce', k:'sword', tier:2}));
    await p.waitForTimeout(380);
    console.log('EVO2 mid:', JSON.stringify(await p.evaluate(()=>({ tiers: window.__TIERS(0), fx: window.__FX().map(f=>f.kind) }))));
    await p.waitForFunction(()=>{ const t = window.__TIERS(0); return t.evoing === 0 && t.t2 >= 1; }, null, {timeout:8000});
    console.log('EVO2 done:', JSON.stringify(await p.evaluate(()=>({ tiers: window.__TIERS(0), fx: window.__FX().map(f=>f.kind) }))));
    await p.screenshot({path:'_evo_done2.png'});

    // 3) 大招 40 殺：左上角閃現 + 二選一
    console.log('ult hidden initially:', await p.evaluate(()=>document.getElementById('ultBox').classList.contains('ultHide')));
    await p.evaluate(()=>window.__SETULT(0, 39)); await p.waitForTimeout(200);
    console.log('ult at 39 hidden:', await p.evaluate(()=>document.getElementById('ultBox').classList.contains('ultHide')));
    await p.evaluate(()=>window.__SETULT(0, 40)); await p.waitForTimeout(200);
    console.log('ult at 40 shown:', await p.evaluate(()=>!document.getElementById('ultBox').classList.contains('ultHide')));
    await p.screenshot({path:'_ult_ready.png'});
    await p.click('#ultSprint'); await p.waitForTimeout(250);
    console.log('after ultSprint:', JSON.stringify(await p.evaluate(()=>({ charge: window.__ULT(0), sk: window.__G().sk, hidden: document.getElementById('ultBox').classList.contains('ultHide') }))));
    await p.evaluate(()=>window.__SETULT(0, 40)); await p.waitForTimeout(200);
    await p.click('#ultGuard'); await p.waitForTimeout(250);
    console.log('after ultGuard:', JSON.stringify(await p.evaluate(()=>({ charge: window.__ULT(0), sk: window.__G().sk, hidden: document.getElementById('ultBox').classList.contains('ultHide') }))));

    // 4) 右上角金幣掣／商店／合成條已清除，底部卡升級正常
    console.log('old UI gone:', await p.evaluate(()=>({ goldBtn: !!document.getElementById('goldBtn'), shop: !!document.getElementById('shopPanel'), mbar: !!document.getElementById('mergeBar'), goldBadge: !!document.getElementById('goldChip') })));
    await p.click('#skUpg'); await p.waitForTimeout(200);
    await p.evaluate(()=>window.__GOLD(0, 300)); await p.waitForTimeout(200);
    const card = p.locator('#upgCards .card[data-t="sword"]'), bb = await card.boundingBox();
    await p.mouse.move(bb.x+bb.width/2, bb.y+bb.height/2); await p.mouse.down(); await p.waitForTimeout(60); await p.mouse.up();
    await p.waitForTimeout(200);
    await p.click('#upgClose');
    console.log('upg modal card upgrade works:', JSON.stringify(await p.evaluate(()=>window.__UPG(0,'sword'))), 'gold left:', await p.evaluate(()=>window.__G().cities.length && document.getElementById('goldTxt').textContent));
    console.log('errs:', errs.join(' | ')||'none');
    await b.close();
  } finally { srv.kill(); }
})().catch(e=>{ console.log('FAIL', e); process.exit(1); });
