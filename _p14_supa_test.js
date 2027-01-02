const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) res(); else setTimeout(ping,200); }); })(); }); }
(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8901' }), stdio: 'ignore' });
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  try {
    await waitPort('http://localhost:8901/');
    const room = 'P14' + Math.floor(100 + Math.random() * 899);
    const base = 'http://localhost:8901/?n=6';
    const A = await (await browser.newContext({ viewport: { width: 412, height: 860 } })).newPage();
    const B = await (await browser.newContext({ viewport: { width: 412, height: 860 } })).newPage();
    const errs = [];
    A.on('pageerror', e => errs.push('A:' + e.message)); B.on('pageerror', e => errs.push('B:' + e.message));
    await A.goto(base); await A.fill('#nameIn', '房主A'); await A.fill('#roomIn', room); await A.click('#netJoin');
    await A.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await B.goto(base); await B.fill('#nameIn', '客B'); await B.fill('#roomIn', room); await B.click('#netJoin');
    await B.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 2, null, { timeout: 15000 });
    await A.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 35000 });
    await B.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 20000 });
    await A.waitForTimeout(2500);
    assert(await B.evaluate(() => window.__G().netRole === 'guest'), 'B is guest in real Supabase room');

    const bSlot = await B.evaluate(() => window.__G().mySlot);
    // stop autoSpawn on host so counts stay clean, and create 5 squads for guest B
    await A.evaluate((slot) => {
      window.__AUTO(false); window.__EVO(false); window.__GOLD(slot, 9999);
      window.__SPAWNF(slot, 'sword', 8, -22, 12); window.__SPAWNF(slot, 'arch', 8, -16, 16);
      window.__SPAWNF(slot, 'pike', 8, -10, 10); window.__SPAWNF(slot, 'militia', 8, -26, 20); window.__SPAWNF(slot, 'sword', 6, -20, 22);
    }, bSlot);
    await B.waitForTimeout(1000);

    // Guest taps #bAll then IMMEDIATELY (before next snapshot) issues destination via real canvas tap
    await B.evaluate(() => { window.__CAMTO(-12, 12, 1.1); });
    await B.waitForTimeout(300);
    await B.click('#bAll');
    const destS = await B.evaluate(() => window.__W2S(-4, 4));
    // find canvas point near destination not on UI
    console.log('B dest screen:', JSON.stringify(destS));
    await B.mouse.click(destS.x, destS.y);

    // Watch over 20s
    for (let t = 1; t <= 4; t++) {
      await B.waitForTimeout(5000);
      const stA = await A.evaluate((slot) => {
        const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === slot);
        const m = window.__MOVEPROBE(slot);
        return { squads: gs.map(g => ({ id: g.id, n: g.n, x: +g.x.toFixed(1), z: +g.z.toFixed(1), otype: g.order.type, ox: g.order.x, oz: g.order.z })), selHost: window.__SELINFO().selGids };
      }, bSlot);
      const stB = await B.evaluate(() => window.__SELINFO());
      console.log(`T+${t*5}s host squads for B:`, JSON.stringify(stA.squads), 'guest selGids:', JSON.stringify(stB.selGids));
      if (t === 4) {
        const near = stA.squads.filter(g => Math.hypot(g.x - (-4), g.z - 4) < 6).length;
        assert(stA.squads.length === 1 && near === 1, `guest select-all + immediate ground tap merges B into 1 squad AT destination (squads=${stA.squads.length}, nearDest=${near})`);
        assert(stB.selGids.length === 1 && stA.squads[0] && stB.selGids[0] === stA.squads[0].id, `guest selection tracks merged squad id (${JSON.stringify(stB.selGids)} vs host ${stA.squads[0] && stA.squads[0].id})`);
      }
    }

    // Now guest issues a NEW destination for the single merged squad -> whole squad moves there
    await B.evaluate(() => window.__CAMTO(6, -4, 1.2));
    await B.waitForTimeout(300);
    const d2 = await B.evaluate(() => window.__W2S(6, -4));
    await B.mouse.click(d2.x, d2.y);
    let moved2 = false;
    try {
      await A.waitForFunction((slot) => {
        const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === slot);
        return gs.length === 1 && Math.hypot(gs[0].x - 6, gs[0].z - (-4)) < 4.5;
      }, bSlot, { timeout: 22000 });
      moved2 = true;
    } catch (e) {}
    assert(moved2, 'after merge, guest tapping new ground point moves whole single squad there');

    console.log('JS errors:', JSON.stringify(errs));
    assert(errs.length === 0, 'no page errors in Supabase session');
  } finally { await browser.close(); srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
