/* Patch 13 real Supabase guest verification: tight selection, switch squad, multi-select persists across snapshots, orderMulti same point on host */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) res(); else setTimeout(ping,200); }); })(); }); }
let failed = false;
const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8888' }), stdio: 'ignore' });
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8888/');
    const room = 'P13' + Math.floor(100 + Math.random() * 899);
    const base = 'http://localhost:8888/?n=6';
    const A = await (await browser.newContext({ viewport: { width: 412, height: 860 } })).newPage();
    const B = await (await browser.newContext({ viewport: { width: 412, height: 860 } })).newPage();
    const errs = [];
    A.on('pageerror', e => errs.push(e.message)); B.on('pageerror', e => errs.push(e.message));
    await A.goto(base); await A.fill('#nameIn', '房主A'); await A.fill('#roomIn', room); await A.click('#netJoin');
    await A.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await B.goto(base); await B.fill('#nameIn', '客B'); await B.fill('#roomIn', room); await B.click('#netJoin');
    await B.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 2, null, { timeout: 12000 });
    await A.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 35000 });
    await B.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 20000 });
    await A.waitForTimeout(3500);
    assert(await B.evaluate(() => window.__G().netRole === 'guest'), 'B joined as guest');

    // Spawn two clean squads for guest on host authority via __CMD? __CMD on host uses mySlot=0. Use runCmd with from=guest slot on host!
    const bSlot = await B.evaluate(() => window.__G().mySlot);
    const bIds = await A.evaluate((slot) => {
      // use runCmd with from = slot via __RUNCMD_FROM? __SPAWNF takes faction directly!
      const a = window.__SPAWNF(slot, 'sword', 6, -20, 14), b = window.__SPAWNF(slot, 'pike', 6, -26, 20);
      return [a, b];
    }, bSlot);
    await B.waitForTimeout(1200);

    // 1. Guest taps squad 1 by projecting its actual position; then taps squad 2 -> switches cleanly across snapshots
    async function tapGroup(pg, gid) {
      await pg.evaluate((id) => { const g = window.__G().groups.find(x=>x.id===id); if (g) window.__CAMTO(g.x, g.z, 1.4); }, gid);
      await pg.waitForTimeout(350);
      const pt = await pg.evaluate((id) => { const g = window.__G().groups.find(x=>x.id===id); return window.__W2S(g.x, g.z); }, gid);
      await pg.mouse.click(pt.x, pt.y);
      await pg.waitForTimeout(250);
    }
    await tapGroup(B, bIds[0]);
    await B.waitForTimeout(1300);
    const s1 = await B.evaluate(() => window.__SELINFO());
    assert(s1.selectedGid === bIds[0] && s1.selGids.length === 1 && s1.selIds.includes(bIds[0]), 'guest tap squad 1 stays selected across host snapshots (' + JSON.stringify(s1.selGids) + ')');

    await tapGroup(B, bIds[1]);
    await B.waitForTimeout(1300);
    const s2 = await B.evaluate(() => window.__SELINFO());
    assert(s2.selectedGid === bIds[1] && s2.selGids.length === 1, 'guest tap squad 2 switches selection to squad 2 across snapshots (' + JSON.stringify(s2.selGids) + ')');

    // 2. Guest presses ★全選 -> selects all own squads and keeps them selected across 3s of snapshots
    await B.click('#bAll');
    await B.waitForTimeout(400);
    const m1 = await B.evaluate(() => window.__SELINFO());
    await B.waitForTimeout(2800);
    const m2 = await B.evaluate(() => window.__SELINFO());
    assert(m1.selGids.length >= 2 && m2.selGids.length === m1.selGids.length && m1.selGids.every(id => m2.selGids.includes(id)), 'guest ★全選 keeps ALL squads selected across 2.8s of host snapshots (' + m2.selGids.length + ' squads)');

    // 3. Guest taps ground destination -> orderMulti to ONE same point reaches host
    await B.evaluate(() => window.__CAMTO(-24, 8, 1.25));
    await B.waitForTimeout(350);
    const ds = await B.evaluate(() => window.__W2S(-24, 8));
    await B.mouse.click(ds.x, ds.y);
    await B.waitForTimeout(1500);
    const hostOrders = await A.evaluate((ids) => ids.map(id => { const g = window.__G().groups.find(x=>x.id===id); return g && g.order; }).filter(Boolean), bIds);
    assert(hostOrders.length >= 2 && hostOrders.every(o => Math.hypot(o.x - (-24), o.z - 8) < 2.5 || o.type === 'attack'), 'guest multi-order sends all selected squads to the SAME destination on host (' + JSON.stringify(hostOrders) + ')');

    assert(errs.length === 0, 'no page errors (' + JSON.stringify(errs) + ')');
  } catch (e) { console.log('EXCEPTION', e.message); failed = true; }
  finally { await browser.close(); srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
