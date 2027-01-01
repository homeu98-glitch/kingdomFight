/* 驗證：單機保留 AI；所有連機模式（自訂房／多人）零 AI、空地隱藏、中途退場爆兵變金幣且唔俾 AI 接管 */
const { chromium } = require('playwright-core');
const path = require('path');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const errs = [];

  try {
    // ---------- 1. 單機（offline）：AI 保留並且會出兵 ----------
    const ctx0 = await browser.newContext({ viewport: { width: 390, height: 844 } });
    const s0 = await ctx0.newPage();
    s0.on('pageerror', e => errs.push('s0:' + e.message));
    const base = 'file:///' + path.resolve('index.html').replace(/\\/g, '/');
    await s0.goto(base + '?p=6');
    await s0.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
    await s0.reload(); await s0.waitForTimeout(700);
    await s0.click('#ready');
    await s0.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 10000 });
    const sInit = await s0.evaluate(() => window.__AIINFO());
    assert(sInit.noAI === false && sInit.aliveHomes === 6 && sInit.visibleHomeCastles === 6,
      'single-player keeps 6 alive AI/player kingdoms & castles visible');
    await s0.waitForTimeout(11000);
    const sLater = await s0.evaluate(() => window.__AIINFO());
    const aiMarchN = Object.keys(sLater.marchByOwner).filter(k => Number(k) !== 0).reduce((a, k) => a + sLater.marchByOwner[k], 0);
    assert(aiMarchN > 0 || Object.keys(sLater.marchByOwner).length > 0, 'single-player AI actively sends waves (march groups=' + JSON.stringify(sLater.marchByOwner) + ')');
    await ctx0.close();

    // ---------- 2. 真 Supabase 3 人連機：零 AI 王國、空地隱藏 ----------
    const room = 'NA' + Math.floor(1000 + Math.random() * 8999);
    const pages = [];
    for (const nm of ['陳大文', '李小龍', '王小明']) {
      const ctx = await browser.newContext({ viewport: { width: 390, height: 844 } });
      const p = await ctx.newPage();
      p.on('pageerror', e => errs.push(nm + ':' + e.message));
      await p.goto(base + '?p=6');
      await p.fill('#nameIn', nm); await p.fill('#roomIn', room); await p.click('#netJoin');
      await p.waitForFunction((rc) => window.__G() && window.__G().roomCode === rc && window.__G().phase === 'ready', room, { timeout: 25000 });
      pages.push(p);
    }
    const [A, B, C] = pages;
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 3, null, { timeout: 15000 });
    await B.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 3, null, { timeout: 15000 });
    await C.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 3, null, { timeout: 15000 });
    await A.waitForTimeout(1200);

    const subTxt = await A.locator('#lobbySub').textContent();
    assert(subTxt.includes('冇電腦 AI'), 'lobby subtitle states pure human battle (' + subTxt + ')');

    for (const [tag, pg] of [['host', A], ['guestB', B], ['guestC', C]]) {
      const info = await pg.evaluate(() => window.__AIINFO());
      const nonHumanHomes = info.homes.filter(h => !h.human);
      assert(info.noAI === true && info.aliveHomes === 3 && info.visibleHomeCastles === 3 &&
        nonHumanHomes.every(h => !h.alive && !h.vis && !h.lbl),
        tag + ' lobby ready: only 3 human kingdoms exist, other 3 plots empty & hidden');
    }

    // Start match (A is host)
    await A.click('#ready');
    for (const pg of [A, B, C]) await pg.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 15000 });
    // Let AI-step interval (0.95–1.95s) run for 12 seconds — if AI existed, tons of march waves would appear
    await A.waitForTimeout(12000);

    for (const [tag, pg] of [['host', A], ['guestB', B]]) {
      const info = await pg.evaluate(() => window.__AIINFO());
      const badOwners = Object.keys(info.marchByOwner).map(Number).filter(o => info.humanSlots.indexOf(o) < 0);
      const nonHumanAlive = info.homes.filter(h => !h.human && h.alive);
      const nonHumanPool = info.homes.filter(h => !h.human && h.pool > 0);
      assert(info.aliveHomes === 3 && info.visibleHomeCastles === 3 && badOwners.length === 0 && nonHumanAlive.length === 0 && nonHumanPool.length === 0,
        tag + ' after 12s play: ZERO AI waves & ZERO AI kingdoms (' + JSON.stringify({ aliveHomes: info.aliveHomes, visCastles: info.visibleHomeCastles, marchByOwner: info.marchByOwner }) + ')');
    }
    await C.screenshot({ path: '_noai_online_map.png' });

    // ---------- 3. 3 人局中途 B 斷線退場：主城消失、兵爆金幣、唔俾 AI 接管、A 同 C 繼續打 ----------
    const slotB = await B.evaluate(() => window.__G().mySlot);
    // Give B a bunch of troops on field so we can see them explode into coins
    const coinsBefore = await A.evaluate(() => window.__COINS().length);
    await A.evaluate((b) => { window.__SPAWNF(b, 'sword', 14, 5, -4); }, slotB);
    await A.waitForTimeout(300);

    await B.evaluate(() => document.getElementById('netLeaveBtn').click());
    await A.waitForFunction((b) => window.__G().humanSlots.indexOf(b) < 0 && !window.__SNAP().c[b][6], slotB, { timeout: 12000 });
    await A.waitForTimeout(800);

    const afterLeaveA = await A.evaluate(() => window.__AIINFO());
    const hB = await A.evaluate((b) => {
      const s = window.__SNAP();
      const deadBUnits = s.u.split(';').filter(Boolean).map(t => t.split(',')).filter(a => Number(a[2]) === b && a[1] !== 'm').length;
      return { coinCount: window.__COINS().length, phase: window.__G().phase, humanSlots: window.__G().humanSlots.slice(), bUnitsLeft: deadBUnits, cities: window.__AIINFO().homes };
    }, slotB);
    assert(afterLeaveA.aliveHomes === 2 && afterLeaveA.visibleHomeCastles === 2, 'after B left: only A and C kingdoms remain (aliveHomes=' + afterLeaveA.aliveHomes + ', visCastles=' + afterLeaveA.visibleHomeCastles + ')');
    assert(hB.coinCount >= coinsBefore + 10, 'B\'s 14 troops exploded into ground gold coins (coins ' + coinsBefore + ' -> ' + hB.coinCount + ')');
    assert(hB.phase === 'play', 'remaining 2 humans (A & C) keep playing, game did not end early');

    // Guest C also sees B castle removed & hidden
    await C.waitForFunction((b) => !window.__AIINFO().homes.find(h => h.id === b).alive, slotB, { timeout: 8000 });
    const cInfo = await C.evaluate(() => window.__AIINFO());
    const bHomeC = cInfo.homes.find(h => h.id === slotB);
    assert(!bHomeC.vis && !bHomeC.lbl && cInfo.visibleHomeCastles === 2, 'guest C also hides B castle & label immediately');

    // Ensure still no AI waves after B left (8 more seconds — would trigger AI takeover previously)
    await A.waitForTimeout(8000);
    const infoEnd = await A.evaluate(() => window.__AIINFO());
    const badAfter = Object.keys(infoEnd.marchByOwner).map(Number).filter(o => infoEnd.humanSlots.indexOf(o) < 0);
    assert(badAfter.length === 0 && infoEnd.aliveHomes === 2, '8s after B left: NO AI takeover of B kingdom, still only 2 human kingdoms');

    // End screen ranking lists ONLY real human names
    await A.evaluate(() => window.__END('time', -1));
    await C.waitForFunction(() => window.__G().phase === 'end', null, { timeout: 8000 });
    const rankTxt = await C.locator('#ovRank').textContent();
    assert(rankTxt.includes('陳大文') && rankTxt.includes('王小明') && rankTxt.indexOf('阿明') < 0 && rankTxt.indexOf('阿Jen') < 0 && rankTxt.indexOf('細強') < 0,
      'end screen ranking shows real players only (no fake AI names): ' + rankTxt.replace(/\s+/g, ' ').slice(0, 140));

    assert(errs.length === 0, 'zero page errors across all pages (' + errs.join(' | ') + ')');
  } finally {
    await browser.close();
  }
  process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });
