const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const room = 'EN' + String(Math.floor(Math.random()*9000+1000));
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8792'}),stdio:'ignore'});
  let failed = false;
  const assert = (cond, msg) => { console.log((cond ? 'PASS ' : 'FAIL ') + msg); if (!cond) failed = true; };
  try{
    await waitPort('http://localhost:8792/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const ctxA = await b.newContext({viewport:{width:400,height:820}}), ctxB = await b.newContext({viewport:{width:400,height:820}});
    const A = await ctxA.newPage(), B = await ctxB.newPage();
    const errs=[]; A.on('pageerror',e=>errs.push('A:'+String(e).slice(0,200))); B.on('pageerror',e=>errs.push('B:'+String(e).slice(0,200)));
    // 模擬真實用戶：直接開分享連結 ?room=... 自動入房，之後先打名
    await A.goto('http://localhost:8792/?room='+room);
    await B.goto('http://localhost:8792/?room='+room);
    await A.waitForTimeout(1500);
    await A.fill('#nameIn', '小明王');
    await B.fill('#nameIn', '阿珍靚');
    // 等雙方 netNames 都穩定包含兩個自訂名
    const bothNamed = ()=>{ const nn = window.__G().netNames; return (nn[0]==='小明王'||nn[1]==='小明王') && (nn[0]==='阿珍靚'||nn[1]==='阿珍靚'); };
    await Promise.all([
      A.waitForFunction(bothNamed, null, {timeout:10000}),
      B.waitForFunction(bothNamed, null, {timeout:10000})
    ]);
    await A.waitForTimeout(400);
    const gA = await A.evaluate(()=>window.__G()), gB = await B.evaluate(()=>window.__G());
    console.log('roles/slots A,B:', gA.netRole, gA.mySlot, '|', gB.netRole, gB.mySlot);
    console.log('gA human/netNames:', JSON.stringify(gA.humanSlots), JSON.stringify(gA.netNames), '| gB human/netNames:', JSON.stringify(gB.humanSlots), JSON.stringify(gB.netNames));
    const chipA = await A.locator('#lobbyNames').textContent(), chipB = await B.locator('#lobbyNames').textContent();
    console.log('lobby chips A:', chipA, '| B:', chipB);
    assert(chipA.includes('小明王') && chipA.includes('阿珍靚'), 'A lobby chips both custom names');
    assert(chipB.includes('小明王') && chipB.includes('阿珍靚'), 'B lobby chips both custom names');

    // 喺真正嘅 host 頁面開戰
    const isAHost = gA.netRole === 'host';
    const hostPage = isAHost ? A : B, guestPage = isAHost ? B : A;
    const hostSlot = isAHost ? gA.mySlot : gB.mySlot, guestSlot = isAHost ? gB.mySlot : gA.mySlot;
    await hostPage.evaluate(()=>window.__NETCMD({c:'start'}));
    await A.waitForTimeout(5000);
    await B.waitForTimeout(800);
    const gA2 = await A.evaluate(()=>window.__G()), gB2 = await B.evaluate(()=>window.__G());
    console.log('phase after start on A/B:', gA2.phase, gB2.phase, 'names B:', JSON.stringify(gB2.netNames));
    assert(gA2.phase === 'play' && gB2.phase === 'play', 'both enter play phase');
    const labelsA = await A.evaluate(()=>[...document.querySelectorAll('.clabel')].map(e=>e.textContent).filter(t=>t.includes('阿珍')||t.includes('小明')));
    const labelsB = await B.evaluate(()=>[...document.querySelectorAll('.clabel')].map(e=>e.textContent).filter(t=>t.includes('阿珍')||t.includes('小明')));
    console.log('custom name labels A sees:', JSON.stringify(labelsA), '| B sees:', JSON.stringify(labelsB));
    assert(labelsA.some(t=>t.includes('阿珍靚')), 'A map label shows B custom name 阿珍靚');
    assert(labelsB.some(t=>t.includes('小明王')), 'B map label shows A custom name 小明王');

    // 重現截圖場景：喺 host 端模擬 guest 攻破 host 主城（captureCity 只喺 host 跑）
    await hostPage.evaluate((gs)=>{ window.__CAP(0, gs); }, guestSlot);
    await hostPage.waitForTimeout(500);
    const phAfterKill = await hostPage.evaluate(()=>window.__G().phase);
    console.log('phase after guest kills host base (should still be play):', phAfterKill, '| over hidden on guest:', await guestPage.evaluate(()=>document.getElementById('over').classList.contains('hide')));
    assert(phAfterKill === 'end', 'pure 2-human no-AI match: destroying opponent castle wins immediately (got ' + phAfterKill + ')');

    // guest 將其他敵國亦滅掉觸發 last（呢度直接喺 host 結算 winner = guestSlot）
    await hostPage.evaluate((ws)=>{ window.__END('last', ws); }, guestSlot);
    await guestPage.waitForTimeout(700);
    const endH = await hostPage.evaluate(()=>({ t: document.getElementById('ovTitle').textContent, why: document.getElementById('ovWhy').textContent, vis: !document.getElementById('over').classList.contains('hide') }));
    const endG = await guestPage.evaluate(()=>({ t: document.getElementById('ovTitle').textContent, why: document.getElementById('ovWhy').textContent, vis: !document.getElementById('over').classList.contains('hide') }));
    console.log('END host(loser):', JSON.stringify(endH));
    console.log('END guest(winner):', JSON.stringify(endG));
    assert(endH.t === '你輸咗' && endH.vis && !endH.why.includes('被 你 '), 'host loser screen correct, killer not "你"');
    assert(endG.t === '你贏咗！' && endG.vis, 'guest winner screen correct');

    // guest 撳 #again → 全房重新倒數、主城全部復活
    await guestPage.locator('#again').click();
    await hostPage.waitForTimeout(1000);
    const gh2 = await hostPage.evaluate(()=>window.__G()), gg2 = await guestPage.evaluate(()=>window.__G());
    console.log('rematch: phase host/guest =', gh2.phase, gg2.phase, 'alive home count =', gh2.cities.filter(c=>c.alive).length, gg2.cities.filter(c=>c.alive).length, 'guest mySlot unchanged =', gg2.mySlot === guestSlot);
    assert((gh2.phase==='count'||gh2.phase==='play') && gh2.phase===gg2.phase && gh2.cities.filter(c=>c.owner >= 0 && c.alive).length===2 && gg2.cities.filter(c=>c.owner >= 0 && c.alive).length===2, 'rematch resets both & revives ONLY 2 human kingdoms (no AI revived)');
    assert(errs.length === 0, 'no page errors');
    console.log('errs:', errs.join(' | ')||'none');
    await b.close();
    if (failed) process.exitCode = 2;
  } finally { srv.kill(); }
})().catch(e=>{ console.log('FAIL', e); process.exit(1); });
