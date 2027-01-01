/* 陣亡爆兵變金幣＋灰階觀戰＋禁止再控兵（真 Supabase 雙端測試） */
const { chromium } = require('playwright-core');
const path = require('path');
let failed = false;
const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const room = 'D' + Math.floor(10000 + Math.random() * 89999);
    const base = 'file:///' + path.resolve('index.html').replace(/\\/g, '/');
    const cA = await browser.newContext({ viewport: { width: 390, height: 844 } });
    const cB = await browser.newContext({ viewport: { width: 390, height: 844 } });
    const A = await cA.newPage(), B = await cB.newPage();
    const cC = await browser.newContext({ viewport: { width: 390, height: 844 } });
    const C = await cC.newPage();
    const errA = [], errB = [];
    A.on('pageerror', e => errA.push(e.message)); B.on('pageerror', e => errB.push(e.message));
    await A.goto(base + '?n=6'); await A.fill('#nameIn', '明仔'); await A.fill('#roomIn', room); await A.click('#netJoin');
    await A.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await B.goto(base + '?n=6'); await B.fill('#nameIn', '肥仔強'); await B.fill('#roomIn', room); await B.click('#netJoin');
    await B.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await C.goto(base + '?n=6'); await C.fill('#nameIn', '第三玩家'); await C.fill('#roomIn', room); await C.click('#netJoin');
    await C.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 3, null, { timeout: 12000 });
    await A.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 30000 });
    await B.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 20000 });
    await C.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 20000 });
    await A.waitForTimeout(1500);

    const bSlot = await B.evaluate(() => window.__G().mySlot);
    // Spawn extra troops for B on host so victim definitely has a sizeable army on map
    const aliveBefore = await A.evaluate((bs) => {
      const home = window.__SNAP().c.find(c => c[0] === bs);
      window.__SPAWNF(bs, 'sword', 12, home[0] ? 8 : 8, 10);
      return true;
    }, bSlot);
    await A.waitForTimeout(400);
    const countUnitsA = (bs) => A.evaluate((b) => {
      const u = window.__SNAP().u.split(';').filter(Boolean).map(t => t.split(','));
      return u.filter(a => Number(a[2]) === b).length;
    }, bs);

    const beforeUnits = await countUnitsA(bSlot);
    const coinsBefore = await A.evaluate(() => window.__COINS().length);
    assert(beforeUnits >= 12, 'guest B has an army on map before elimination (' + beforeUnits + ' units)');

    // Eliminate guest B: home city id for home cities equals slot (verified via snapshot lookup)
    const homeCityId = await A.evaluate((bs) => {
      // find city whose owner is bs and home: check via __G() cities if exposed, else cityId = bs (id===slot per snapshot)
      const c = window.__SNAP().c.find(x => x[1] === bs && x[0] === bs);
      return c ? c[0] : bs;
    }, bSlot);
    await A.evaluate(([cid, killer]) => window.__CAP(cid, killer), [homeCityId, 0]);
    await A.waitForTimeout(200);

    const afterUnitsA = await countUnitsA(bSlot);
    const coinsAfter = await A.evaluate(() => window.__COINS().length);
    assert(afterUnitsA === 0, 'on host: ALL victim soldiers removed from map immediately after death (0 left, was ' + beforeUnits + ')');
    assert(coinsAfter >= coinsBefore + Math.min(20, beforeUnits) - 2, 'victim soldiers turned into ground gold coins (ground coins ' + coinsBefore + ' -> ' + coinsAfter + ')');

    // Even direct host runCmd spoofing from victim slot must be rejected
    const spoof = await A.evaluate((bs) => {
      const r1 = window.__RUNCMD_FROM({ c: 'all', slot: bs }, bs);
      const r2 = window.__RUNCMD_FROM({ c: 'rally', slot: bs }, bs);
      const r3 = window.__RUNCMD_FROM({ c: 'split', gid: 99999, slot: bs }, bs);
      const r4 = window.__RUNCMD_FROM({ c: 'form', form: 'shield' }, bs);
      return [r1, r2, r3, r4];
    }, bSlot);
    assert(spoof.every(x => x === false), 'host authoritative runCmd rejects all order/all/rally/split/form commands from dead slot (' + JSON.stringify(spoof) + ')');

    // Guest local client checks: grayscale view, banner, no chip, client netCmd rejected, still watching (phase === play)
    await B.waitForFunction(() => window.__DEADVIEW().deadClass === true, null, { timeout: 6000 });
    await B.waitForTimeout(900); // allow CSS filter transition
    const dv = await B.evaluate(() => {
      const d = window.__DEADVIEW();
      const barVis = getComputedStyle(document.getElementById('deadOverlayBar')).display;
      const cmdNet = window.__NETCMD({ c: 'all', slot: window.__G().mySlot });
      return Object.assign(d, { barVis, cmdNet, phase: window.__G().phase, aliveMe: window.__SNAP().c.find(x => x[0] === window.__G().mySlot)[6] });
    });
    assert(dv.deadClass && /grayscale\(1\)/.test(dv.grayFilter), 'guest screen canvas turned grayscale on death (' + dv.grayFilter + ')');
    assert(dv.barVis === 'block' && dv.bar.indexOf('已陣亡') >= 0, 'dead spectator banner visible: ' + dv.bar);
    assert(!dv.chipShown, 'squad selection chip hidden after death');
    assert(dv.cmdNet === false && dv.phase === 'play' && dv.aliveMe === 0, 'guest cannot issue commands & match continues for remaining players (phase=' + dv.phase + ')');

    await B.screenshot({ path: '_dead_gray_guest.png' });
    await A.screenshot({ path: '_dead_explode_host.png' });
    assert(errA.length === 0 && errB.length === 0, 'zero pageerrors on both ends (' + errA.join('|') + errB.join('|') + ')');
    await browser.close();
  } catch (e) { await browser.close(); console.error(e); process.exit(1); }
  process.exit(failed ? 1 : 0);
})();
