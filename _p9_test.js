const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const path = require('path');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>50) res(); else setTimeout(ping,200); }); })(); }); }

(async () => {
  let srv; srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8831' }), stdio: 'ignore' });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8831/');
    const p = await b.newPage({ viewport: { width: 390, height: 844 } });
    const errs = []; p.on('pageerror', e => errs.push(e.message));
    await p.goto('http://localhost:8831/?p=6');
    await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
    await p.reload(); await p.waitForTimeout(700);
    await p.click('#ready');
    await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
    await p.waitForTimeout(800);

    // 1. Deck/shuffle button gone, hand auto-random refills
    assert(await p.evaluate(() => !document.getElementById('skMagic') && !document.getElementById('deckPanel')),
      'deck/shuffle button & panel removed');
    const hand0 = await p.evaluate(() => window.__HAND().hand.slice());
    await p.evaluate(() => window.__GOLD(0, 300));
    await p.locator('#spellHand .scard').nth(0).click();
    await p.waitForTimeout(100);
    const scr0 = await p.evaluate(() => window.__W2S(0, 0));
    await p.mouse.click(scr0.x, scr0.y);
    await p.waitForTimeout(250);
    const hand1 = await p.evaluate(() => window.__HAND().hand.slice());
    assert(hand1[0] !== hand0[0] && hand0.indexOf(hand1[0]) < 0,
      'used card auto-random replaced with different card not already in hand (' + hand0[0] + ' -> ' + hand1[0] + ')');

    // 2. Tower range restriction + grounded build + upgrade
    assert((await p.evaluate(() => window.__BUILD().homeRange)) === 8.5, 'castle build radius = 8.5m');
    const findBuildPt = async (minR, maxR, avoidRange) => p.evaluate(([minR, maxR, avoidRange]) => {
      const me = window.__G().cities[0];
      let best = null, bestScore = -1e9;
      for (let a = 0; a < 6.28; a += 0.22) for (let r = minR; r <= maxR; r += 0.7) {
        const x = me.x + Math.cos(a) * r, z = me.z + Math.sin(a) * r;
        if (Math.hypot(x, z) > 18) continue;
        const s = window.__W2S(x, z);
        if (s.x < 20 || s.x > 370 || s.y < 80 || s.y > 660) continue;
        const dbg = window.__TBDBG(x, z); const err = dbg.err || dbg.werr;
        let score = r;
        if (err && err.indexOf('只可以起') < 0) score = -100;
        if (err && err.indexOf('只可以起') >= 0) score = -50;
        if (avoidRange && err && err.indexOf('只可以起') >= 0) score = 200;
        if (score > bestScore){ bestScore = score; best = { x: s.x, y: s.y, wx: x, wz: z, err: err }; }
      }
      return best;
    }, [minR, maxR, avoidRange]);

    const far = await findBuildPt(9.5, 12, true);
    assert(far && far.x > 0, 'found far test point ' + JSON.stringify(far));
    await p.click('#skTower');
    await p.waitForTimeout(150);
    assert((await p.evaluate(() => window.__BUILD().ringVis)), 'build-range circle visible around own castle');
    await p.mouse.click(far.x, far.y);
    await p.waitForTimeout(200);
    assert((await p.evaluate(() => window.__BUILD().towers.length)) === 0, 'tower rejected outside 8.5m castle range');
    await p.screenshot({ path: '_p9_range_ring.png' });
    const near = await findBuildPt(4.0, 7.5, false);
    assert(near && !near.err, 'found near valid build point (' + JSON.stringify(near) + ')');
    await p.mouse.click(near.x, near.y);
    await p.waitForTimeout(250);
    let tw = (await p.evaluate(() => window.__BUILD().towers))[0];
    assert(tw && tw.lv === 1 && Math.hypot(tw.x - (await p.evaluate(() => window.__G().cities[0].x)), tw.z - (await p.evaluate(() => window.__G().cities[0].z))) <= 8.5,
      'tower built inside castle range at Lv1 (dist=' + (tw ? Math.hypot(tw.x, tw.z).toFixed(2) : '?') + ')');
    // Upgrade via panel (tap tower while not aiming)
    await p.mouse.click(near.x, near.y);
    await p.waitForTimeout(250);
    assert(await p.evaluate(() => !document.getElementById('towerPanel').classList.contains('hide')), 'tapping own tower opens upgrade panel');
    await p.screenshot({ path: '_p9_tower_panel.png' });
    const gBefore = await p.evaluate(() => window.__SNAP().gd[0]);
    await p.click('#towerUpgBtn');
    await p.waitForTimeout(250);
    tw = (await p.evaluate(() => window.__BUILD().towers))[0];
    const gAfter = await p.evaluate(() => window.__SNAP().gd[0]);
    assert(tw.lv === 2 && tw.maxHp > 135 && gAfter < gBefore, 'tower upgraded to Lv2 (hp=' + tw.maxHp + ', gold ' + gBefore + '->' + gAfter + ')');
    await p.evaluate(() => window.__GOLD(0, 300));
    await p.click('#towerUpgBtn');
    await p.waitForTimeout(250);
    tw = (await p.evaluate(() => window.__BUILD().towers))[0];
    assert(tw.lv === 3 && tw.maxHp >= 320, 'tower upgraded to Lv3 max (hp=' + tw.maxHp + ')');
    await p.click('#towerClose');

    // 3. Walls: build inside range, block movement, damageable
    await p.click('#skWall');
    await p.waitForTimeout(150);
    const wpt = await findBuildPt(4.0, 7.5, false);
    assert(wpt && !wpt.err, 'found valid wall point (' + JSON.stringify(wpt) + ')');
    await p.mouse.move(wpt.x, wpt.y);
    await p.mouse.down();
    await p.mouse.move(wpt.x + 40, wpt.y + 8, { steps: 6 });
    await p.mouse.up();
    await p.waitForTimeout(250);
    let wl = await p.evaluate(() => window.__BUILD().walls);
    assert(wl.length >= 1 && wl[0].hp === 95 && Math.abs(wl[0].rot) > 0.01, 'wall built by drag with direction rot (rot=' + (wl[0] && wl[0].rot) + ')');
    await p.screenshot({ path: '_p9_wall_tower.png' });

    // 4. Tier1 spin attack & Tier2 slam shockwave knockback
    const tierRes = await p.evaluate(async () => {
      window.__GOLD(0, 500);
      // tier1 (tier=1) sword vs 3 tier0 enemies right around it
      const gT1 = window.__SPAWNTIER(0, 1, 1, 0, 0);
      window.__SPAWNF(1, 'sword', 3, 0.8, 0.2);
      await new Promise(r => setTimeout(r, 900));
      const s = window.__SNAP();
      const tier1Units = s.u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 0 && ((Number(a[6]) >> 1) & 3) === 1);
      // tier2 (tier=2) sword vs nearby enemies (inside 2.55) + outside enemies (3.7m)
      const gT2 = window.__SPAWNTIER(0, 2, 1, 10, 0);
      window.__SPAWNF(1, 'sword', 4, 11.0, 0.2);
      window.__SPAWNF(1, 'sword', 3, 13.8, 0.2);
      const outerBefore = window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1 && Number(a[3]) / 10 > 13).map(a => [Number(a[3]) / 10, Number(a[4]) / 10]);
      const outerBeforeHp = window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1 && Number(a[3]) / 10 > 13).map(a => Number(a[5]));
      await new Promise(r => setTimeout(r, 1600));   /* 新陣型間距令巨兵行多兩步＋前搖，等多陣先採樣 */
      const s2 = window.__SNAP();
      const outerAfter = s2.u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1 && Number(a[3]) / 10 > 13).map(a => [Number(a[3]) / 10, Number(a[4]) / 10]);
      const outerAfterHp = s2.u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1 && Number(a[3]) / 10 > 13).map(a => Number(a[5]));
      const enemy1 = s2.u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1 && Number(a[3]) / 10 > 10 && Number(a[3]) / 10 < 12.5);
      return { tier1Count: tier1Units.length, outerBefore, outerAfter, outerBeforeHp, outerAfterHp, innerEnemyCount: enemy1.length, tier2Ids: [gT1, gT2] };
    });
    assert(tierRes.tier1Count >= 1, 'tier-1 upgraded soldier exists with star gear');
    const movedOuter = tierRes.outerBefore.length > 0 && tierRes.outerAfter.length > 0 &&
      Math.abs(tierRes.outerAfter[0][0] - tierRes.outerBefore[0][0]) + Math.abs(tierRes.outerAfter[0][1] - tierRes.outerBefore[0][1]) > 0.15;
    assert(movedOuter || tierRes.outerBeforeHp.join() !== tierRes.outerAfterHp.join(),
      'tier-2 slam shockwave pushed/damaged outer soldiers outside the AoE (' + JSON.stringify(tierRes.outerBefore) + ' -> ' + JSON.stringify(tierRes.outerAfter) + ')');
    assert(tierRes.innerEnemyCount < 4, 'tier-2 slam AoE wiped nearby inner enemies (' + tierRes.innerEnemyCount + '/4 left)');

    // 5. Tornado visual + notification pruning
    await p.evaluate(() => window.__WEIRD('tornado'));
    await p.waitForTimeout(400);
    const tors = await p.evaluate(() => window.__TWISTER());
    assert(tors.length >= 1 && tors[0].layers >= 8 && tors[0].ribbons >= 3 && tors[0].debris >= 8,
      'tornado is a layered funnel with spiral ribbons & debris (' + JSON.stringify(tors[0]) + ')');
    await p.screenshot({ path: '_p9_tornado.png' });
    const sayRes = await p.evaluate(() => {
      const el = document.getElementById('ticker');
      el.classList.remove('show'); el.textContent = '';
      const r1 = window.__SAYTEST('酒樓老闆 推 20 劍士 打 中立城');
      el.classList.remove('show'); el.textContent = '';
      const r2 = window.__SAYTEST('💥 你嘅城堡被攻陷！');
      return { r1, r2 };
    });
    assert(!sayRes.r1.show && sayRes.r2.show && sayRes.r2.text.indexOf('攻陷') >= 0,
      'routine spawn spam hidden; critical message still shown');
    assert(errs.length === 0, 'zero JS errors (' + errs.join(' | ') + ')');
    await b.close();
  } finally { srv.kill(); }
  process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });
