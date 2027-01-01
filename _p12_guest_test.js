/* Real Supabase 2-client test: guest single select, tap order, select-all merge persistence & commands */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) res(); else setTimeout(ping,200); }); })(); }); }
let failed = false;
const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8874' }), stdio: 'ignore' });
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8874/');
    const room = 'P12' + Math.floor(100 + Math.random() * 899);
    const base = 'http://localhost:8874/?n=6';
    const cA = await browser.newContext({ viewport: { width: 412, height: 860 } });
    const cB = await browser.newContext({ viewport: { width: 412, height: 860 } });
    const A = await cA.newPage(), B = await cB.newPage();
    const errA = [], errB = [];
    A.on('pageerror', e => errA.push(e.message)); B.on('pageerror', e => errB.push(e.message));
    await A.goto(base); await A.fill('#nameIn', '房主A'); await A.fill('#roomIn', room); await A.click('#netJoin');
    await A.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await B.goto(base); await B.fill('#nameIn', '客B'); await B.fill('#roomIn', room); await B.click('#netJoin');
    await B.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 2, null, { timeout: 12000 });
    await A.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 35000 });
    await B.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 20000 });
    await A.waitForTimeout(3500);
    assert((await B.evaluate(() => window.__G().netRole)) === 'guest', 'B connected as guest to Supabase room');

    // Helper: pick a clean screen point on canvas near given world pos (fallback to world offset)
    async function pickScreenPoint(pg, wx, wz){
      const r = await pg.evaluate(({ x, z }) => {
        window.__CAMTO(x, z, 1.3);
        return true;
      }, { x: wx, z: wz });
      await pg.waitForTimeout(350);
      return await pg.evaluate(({ x, z }) => {
        const s = window.__W2S(x, z);
        return { sx: Math.max(30, Math.min(380, s.x)), sy: Math.max(115, Math.min(700, s.y)), cx: s.x, cy: s.y };
      }, { x: wx, z: wz });
    }

    /* 1. Guest taps own squad and stays selected across snapshots */
    const pick = await B.evaluate(() => {
      const slot = window.__G().mySlot;
      const gs = window.__G().groups.filter(g => g.owner === slot && g.kind === 'player').sort((a, b) => b.n - a.n);
      return gs.length ? { id: gs[0].id, x: gs[0].x, z: gs[0].z } : null;
    });
    assert(!!pick, 'guest has own squad (' + JSON.stringify(pick) + ')');
    const sPt = await pickScreenPoint(B, pick.x, pick.z);
    await B.mouse.click(sPt.cx, sPt.cy);
    await B.waitForTimeout(1300);
    const gSel = await B.evaluate(() => window.__SELINFO());
    assert(gSel.squad && gSel.selIds.indexOf(gSel.squad.id) >= 0 && gSel.selectedGid === gSel.squad.id, 'guest tap selects squad & selection survives 1.3s of host snapshots (' + JSON.stringify(gSel) + ')');

    /* 2. Guest tap order on open ground away from squad center */
    const ordBefore = await A.evaluate((gid) => { const g = window.__G().groups.find(x => x.id === gid); return g ? { x: g.order.x, z: g.order.z } : null; }, gSel.squad.id);
    const tapDestW = { x: pick.x + 3, z: pick.z + 1 };
    const tdS = await pickScreenPoint(B, tapDestW.x, tapDestW.z);
    // keep camera on pick so squad order screen tap is unambiguous
    await B.evaluate(({ x, z }) => window.__CAMTO(x, z, 1.3), { x: pick.x, z: pick.z });
    await B.waitForTimeout(300);
    const tapXY = await B.evaluate((d) => window.__W2S(d.x, d.z), tapDestW);
    await B.mouse.click(Math.max(25, Math.min(385, tapXY.x)), Math.max(110, Math.min(700, tapXY.y)));
    await B.waitForTimeout(1800);
    const ordHost = await A.evaluate((gid) => { const g = window.__G().groups.find(x => x.id === gid); return g ? { order: g.order, x: g.x, z: g.z } : null; }, gSel.squad.id);
    assert(ordHost && ordHost.order && Math.hypot(ordHost.x - pick.x, ordHost.z - pick.z) > 1.0 || (ordHost && ordHost.order && Math.hypot(ordHost.order.x - tapDestW.x, ordHost.order.z - tapDestW.z) < 2.5), 'guest order reaches host and squad moves (' + JSON.stringify(ordHost) + ')');

    /* 3. Guest ★全選 merges guest troops into ONE group on host and stays selected on guest across snapshots */
    const gsSlot = await B.evaluate(() => window.__G().mySlot);
    const preN = await A.evaluate((s) => window.__CNT(s), gsSlot);
    await B.click('#bAll');
    await B.waitForTimeout(1200);
    const selAll1 = await B.evaluate(() => {
      const slot = window.__G().mySlot;
      return { sel: window.__SELINFO(), tot: window.__CNT(slot) };
    });
    const postHostN = await A.evaluate((s) => window.__CNT(s), gsSlot);
    await B.waitForTimeout(1500);
    const selAll2 = await B.evaluate(() => window.__SELINFO());
    assert(selAll1.sel.squad && selAll1.sel.selIds.length === 1, 'guest select-all leaves one selected group on guest (' + JSON.stringify(selAll1) + ')');
    assert(Math.abs(postHostN - preN) <= Math.max(3, preN * 0.25), 'select-all did NOT lose guest troop count on host (' + preN + ' -> ' + postHostN + ')');
    assert(selAll2.squad && selAll2.squad.id === selAll1.sel.squad.id, 'guest select-all selection STILL selected after another 1.5s of snapshots (' + JSON.stringify(selAll2) + ')');

    /* 4. Guest commands merged army via tap and via drag -> host moves whole group */
    const mergedId = selAll1.sel.squad.id;
    const mPos0 = await A.evaluate((id) => { const g = window.__G().groups.find(x => x.id === id); return g ? { x: g.x, z: g.z } : null; }, mergedId);
    await B.evaluate((id) => { const g = window.__G().groups.find(x => x.id === id); window.__CAMTO(g.x, g.z, 1.3); }, mergedId);
    await B.waitForTimeout(350);
    const mDropW = { x: mPos0.x + 7, z: mPos0.z - 5 };
    const mDropS = await B.evaluate((d) => window.__W2S(d.x, d.z), mDropW);
    await B.mouse.click(Math.max(25, Math.min(385, mDropS.x)), Math.max(110, Math.min(700, mDropS.y)));
    await B.waitForTimeout(3200);
    const mPos1 = await A.evaluate((id) => { const g = window.__G().groups.find(x => x.id === id); return g ? { x: g.x, z: g.z, ord: g.order } : null; }, mergedId);
    assert(mPos1 && Math.hypot(mPos1.x - mPos0.x, mPos1.z - mPos0.z) > 2, 'guest commands merged army after select-all -> host army walks (' + JSON.stringify({ mPos0, mPos1 }) + ')');

    assert(errA.length === 0 && errB.length === 0, 'no page errors on A/B (' + JSON.stringify(errA.concat(errB)) + ')');
  } catch (e) { console.log('EXCEPTION', e.message); failed = true; }
  finally { await browser.close(); srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
