/* Patch 12 verification (isolated fresh matches per section so random battles / deaths / weird events don't cross-contaminate) */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>50) res(); else setTimeout(ping,200); }); })(); }); }

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8871' }), stdio: 'ignore' });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8871/');
    const errs = [];
    async function freshMatch(){
      const p = await b.newPage({ viewport: { width: 412, height: 860 } });
      p.on('pageerror', e => errs.push(e.message));
      await p.goto('http://localhost:8871/?p=6');
      await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
      await p.reload(); await p.waitForTimeout(500);
      await p.click('#ready');
      await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
      return p;
    }

    /* ============ Game A: selection + drag + select-all ============ */
    let p = await freshMatch();
    const bRect = await p.evaluate(() => { const r = document.getElementById('bAll').getBoundingClientRect(); return { l: r.left, r: r.right, w: r.width }; });
    assert(bRect.l >= 0 && bRect.r <= 412 && bRect.w > 40, '★全選 button fully inside screen viewport (' + JSON.stringify(bRect) + ')');

    const sq = await p.evaluate(() => {
      const A = window.__SPAWNF(0, 'sword', 5, -12, -12), B = window.__SPAWNF(0, 'arch', 5, -16, -6);
      window.__CAMTO(-12, -12, 1.35);
      return { A, B, ax: -12, az: -12 };
    });
    await p.waitForTimeout(600);
    const ptA = await p.evaluate((id) => { const g = window.__G().groups.find(x => x.id === id); return window.__W2S(g.x, g.z); }, sq.A);
    await p.mouse.click(ptA.x, ptA.y);
    await p.waitForTimeout(450);
    const selA = await p.evaluate(() => window.__SELINFO());
    assert(selA.squad && selA.squad.id === sq.A && selA.selIds.length === 1, 'tap own squad selects only that squad (' + JSON.stringify(selA) + ')');

    const dropW = { x: sq.ax + 7, z: sq.az + 5 };
    const dropS = await p.evaluate((d) => window.__W2S(d.x, d.z), dropW);
    await p.mouse.move(ptA.x, ptA.y); await p.mouse.down();
    for (let k = 1; k <= 6; k++) await p.mouse.move(ptA.x + (dropS.x - ptA.x) * k / 6, ptA.y + (dropS.y - ptA.y) * k / 6);
    await p.mouse.up();
    await p.waitForTimeout(2000);
    const afterDrag = await p.evaluate((idA) => {
      const ga = window.__G().groups.find(x => x.id === idA);
      return { aPos: ga ? { x: ga.x, z: ga.z } : null, aOrd: ga && ga.order };
    }, sq.A);
    assert(afterDrag.aOrd && Math.hypot(afterDrag.aOrd.x - dropW.x, afterDrag.aOrd.z - dropW.z) < 2.5, 'dragging selected squad orders drop point (' + JSON.stringify(afterDrag.aOrd) + ')');
    assert(afterDrag.aPos && Math.hypot(afterDrag.aPos.x - sq.ax, afterDrag.aPos.z - sq.az) > 2.5, 'squad A walked after drag');

    await p.click('#bAll');
    await p.waitForTimeout(500);
    const selAll = await p.evaluate(() => {
      const slot = window.__G().mySlot;
      const mine = window.__G().groups.filter(g => g.owner === slot && g.kind === 'player');
      const big = mine.filter(g => g.n >= 8);
      return { nGroups: mine.length, bigCount: big.length, sel: window.__SELINFO() };
    });
    assert(selAll.bigCount === 1 && selAll.sel.squad && selAll.sel.selIds.length === 1 && selAll.sel.squad.n >= 10, 'select-all merges own troops into one selected group (' + JSON.stringify(selAll) + ')');

    const bigId = selAll.sel.squad.id;
    const preC = await p.evaluate((id) => { const g = window.__G().groups.find(x => x.id === id); window.__CAMTO(g.x, g.z, 1.2); return { x: g.x, z: g.z }; }, bigId);
    await p.waitForTimeout(350);
    const destW = { x: preC.x + 7, z: preC.z - 5 };
    const ds = await p.evaluate((d) => window.__W2S(d.x, d.z), destW);
    await p.mouse.click(ds.x, ds.y);
    await p.waitForTimeout(2600);
    const postTap = await p.evaluate((id) => { const g = window.__G().groups.find(x => x.id === id); return g ? { x: g.x, z: g.z, ord: g.order } : null; }, bigId);
    assert(postTap && postTap.ord && Math.hypot(postTap.ord.x - destW.x, postTap.ord.z - destW.z) < 2 && Math.hypot(postTap.x - preC.x, postTap.z - preC.z) > 1.2, 'after select-all, tapping destination orders & moves whole army (' + JSON.stringify({ preC, destW, postTap }) + ')');
    await p.close();

    /* ============ Game B: ground purple ring + natural summon + subtle dark sky ============ */
    p = await freshMatch();
    await p.evaluate(() => {
      window.__SPAWNF(0, 'sword', 10, 0.4, 0.3);
      window.__CAMTO(0, 0, 1.25);
    });
    await p.waitForTimeout(2200);
    const r1 = await p.evaluate(() => ({ ring: window.__DEVILRING(), dv: window.__DEVIL(), cue: window.__SUMMONCUE() }));
    await p.waitForTimeout(1600);
    const r2 = await p.evaluate(() => ({ ring: window.__DEVILRING(), dv: window.__DEVIL(), cue: window.__SUMMONCUE() }));
    assert(!r1.ring.hudExists, 'no screen HUD circle (#summonHud absent)');
    assert(r1.dv.holder === 0 && r2.dv.holdT > r1.dv.holdT && r2.dv.holdT > 2, 'standing in center circle accumulates seconds naturally (' + r1.dv.holdT.toFixed(2) + ' -> ' + r2.dv.holdT.toFixed(2) + ')');
    assert(r2.ring.arcVis && r2.ring.arcDraw > r1.ring.arcDraw && r2.ring.arcDraw > 50, 'ground purple arc ring grows with seconds (' + r1.ring.arcDraw + ' -> ' + r2.ring.arcDraw + ')');
    assert(r2.ring.arcY < 0.2 && r2.ring.fillVis && r2.ring.secVis, 'purple ring & fill are on the ground + world seconds label (' + JSON.stringify(r2.ring) + ')');
    assert(r2.cue.start >= 1 && r2.cue.tick >= 1, 'summon sound cues fired (' + JSON.stringify(r2.cue) + ')');

    await p.evaluate(() => { window.__DEVILSET({ holdT: 18, holder: 0 }); });
    await p.waitForTimeout(300);
    const rMid = await p.evaluate(() => window.__DEVILRING());
    assert(rMid.arcDraw > 400 && rMid.arcDraw < 470, 'ground purple arc at ~18s is ~60% full (' + rMid.arcDraw + '/720)');
    await p.screenshot({ path: '_p12_ground_ring.png' });

    await p.evaluate(() => { window.__DEVILSET({ holdT: 29.6, holder: 0, deathBase: window.__DEVILDEATHS(0) }); });
    await p.waitForFunction(() => window.__DEVIL().active, null, { timeout: 8000 });
    assert(true, 'devil king naturally summoned at 30s fill');
    await p.waitForTimeout(3000);
    const sky = await p.evaluate(() => window.__SKYDARK());
    assert(sky.dark > 0.5 && sky.hemi >= 0.55 && sky.sun >= 0.35, 'subtle darkness active with bright lights still on (' + JSON.stringify(sky) + ')');
    await p.evaluate(() => { const d = window.__DEVILPOS(); window.__CAMTO(d.x, d.z, 1.05); });
    await p.waitForTimeout(400);
    await p.screenshot({ path: '_p12_dark_sky.png' });
    await p.close();

    /* ============ Game C: devil surrounded & dragged twice ============ */
    p = await freshMatch();
    await p.evaluate(() => window.__DEVILSPAWN(0));
    await p.waitForTimeout(2600);
    await p.evaluate(() => {
      const d0 = window.__DEVILPOS();
      for (let k = 0; k < 5; k++) window.__SPAWNF(0, 'sword', 6, d0.x + (k - 2) * 0.6, d0.z + 0.4);
    });
    for (let leg = 0; leg < 2; leg++) {
      const start = await p.evaluate(() => { const d = window.__DEVILPOS(); window.__CAMTO(d.x, d.z, 1.45); return { x: d.x, z: d.z, gid: d.gid }; });
      await p.waitForTimeout(350);
      const stScr = await p.evaluate(() => { const d = window.__DEVILPOS(); return window.__W2S(d.x, d.z); });
      await p.mouse.click(stScr.x, stScr.y);
      await p.waitForTimeout(200);
      const sel = await p.evaluate(() => window.__SELINFO());
      if (leg === 0) assert(sel.squad && sel.squad.id === start.gid, 'tap on devil selects devil group (' + JSON.stringify(sel) + ')');
      const dropW = leg === 0 ? { x: start.x + 5.5, z: start.z + 3 } : { x: start.x - 5, z: start.z - 3.5 };
      const dropS = await p.evaluate((d) => window.__W2S(d.x, d.z), dropW);
      await p.mouse.move(stScr.x, stScr.y); await p.mouse.down();
      for (let k = 1; k <= 6; k++) await p.mouse.move(stScr.x + (dropS.x - stScr.x) * k / 6, stScr.y + (dropS.y - stScr.y) * k / 6);
      await p.mouse.up();
      await p.waitForTimeout(2800);
      const end = await p.evaluate(() => { const d = window.__DEVILPOS(); const g = window.__G().groups.find(x => x.id === d.gid); return { x: d.x, z: d.z, ord: g && g.order }; });
      const dist = Math.hypot(end.x - start.x, end.z - start.z);
      assert(dist > 3.2 && end.ord && end.ord.type === 'move', 'devil leg ' + leg + ' marches to dragged point when surrounded (' + dist.toFixed(2) + 'm, order=' + JSON.stringify(end.ord) + ')');
    }
    await p.close();

    assert(errs.length === 0, 'no page JS errors (' + JSON.stringify(errs) + ')');
  } finally { await b.close(); srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
