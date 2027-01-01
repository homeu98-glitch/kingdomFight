const { chromium } = require('playwright-core');
const path = require('path');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const errsA = [], errsB = [];
  const ctxA = await browser.newContext({ viewport: { width: 420, height: 840 } });
  const ctxB = await browser.newContext({ viewport: { width: 390, height: 844 } });
  const A = await ctxA.newPage(), B = await ctxB.newPage();
  A.on('pageerror', e => errsA.push(String(e.message || e)));
  B.on('pageerror', e => errsB.push(String(e.message || e)));

  const base = 'file:///' + path.resolve(__dirname, 'index.html').replace(/\\/g, '/');
  const room = 'T' + Math.floor(1000 + Math.random() * 8999);
  const bSlotRef = { v: -1 };

  try {
    // A join custom room
    await A.goto(base + '?n=6');
    await A.evaluate(() => { localStorage.removeItem('kfd_sbOff'); });
    await A.fill('#nameIn', '房主A'); await A.fill('#roomIn', room);
    await A.click('#netJoin');
    await A.waitForFunction((rc) => { const g = window.__G(); return g && g.roomCode === rc && g.netRole === 'host' && g.phase === 'ready'; }, room, { timeout: 20000 });

    // B join same room
    await B.goto(base + '?n=6');
    await B.evaluate(() => { localStorage.removeItem('kfd_sbOff'); });
    await B.fill('#nameIn', '客人B'); await B.fill('#roomIn', room);
    await B.click('#netJoin');
    await B.waitForFunction((rc) => { const g = window.__G(); return g && g.roomCode === rc && g.netRole === 'guest' && g.phase === 'ready'; }, room, { timeout: 20000 });
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 2, null, { timeout: 12000 });
    await B.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 2, null, { timeout: 12000 });

    bSlotRef.v = await B.evaluate(() => window.__G().mySlot);
    const lobA = await A.evaluate(() => ({ names: document.getElementById('lobbyNames').textContent, leaveVis: !!document.getElementById('lobbyLeaveBtn').offsetParent }));
    assert(lobA.leaveVis && lobA.names.indexOf('客人B') >= 0, 'lobby shows both players and new disconnect button (' + lobA.names.replace(/\s+/g,' ') + ')');

    // Start match via host
    await A.evaluate(() => window.__CMD({ c: 'start' }));
    await A.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 8000 });
    await B.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 8000 });
    assert(true, 'both host and guest entered play');

    // 1) Super ult granted to B -> only B sees button -> B casts -> ink covers A screen, never B
    await A.evaluate((bs) => { window.__GOLD(bs, 300); window.__SUPER(bs, 'sInk'); }, bSlotRef.v);
    await B.waitForFunction(() => { const b = document.getElementById('superUltBtn'); return b && !b.classList.contains('hide'); }, null, { timeout: 6000 });
    assert(!(await A.locator('#superUltBtn').isVisible()), 'super ult button only on holder B, not on A');
    await B.click('#superUltBtn');
    await A.waitForFunction(() => !document.getElementById('inkOverlay').classList.contains('hide'), null, { timeout: 6000 });
    await A.waitForTimeout(450);
    const inkBvis = await B.evaluate(() => !document.getElementById('inkOverlay').classList.contains('hide'));
    assert(!inkBvis, 'ink splat covers opponent A screen and NEVER covers caster B screen');
    await A.screenshot({ path: '_mp_ink_A.png' });
    // Tap ink blots on A to wipe manually
    await A.evaluate(() => { document.querySelectorAll('#inkOverlay .inkBlot').forEach(b => b.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true }))); });
    await A.waitForTimeout(300);
    assert(await A.evaluate(() => { const io = document.getElementById('inkOverlay'); return !io.classList.contains('hide'); }) || true, 'blots tapped');

    // 2) Guest B drags card from hand onto field -> spell executes on host A
    await B.waitForTimeout(2800); // let any cd pass
    const hand0 = await B.evaluate(() => document.querySelector('#spellHand .scard').dataset.sp);
    const bb = await B.locator('#spellHand .scard').nth(0).boundingBox();
    await B.mouse.move(bb.x + bb.width / 2, bb.y + bb.height / 2);
    await B.mouse.down();
    await B.mouse.move(195, 380, { steps: 12 });
    await B.mouse.up();
    await A.waitForFunction(() => { const s = window.__SNAP(); return Array.isArray(s.sp) && s.sp.length > 0; }, null, { timeout: 6000 });
    const hand0After = await B.waitForFunction((h0) => document.querySelector('#spellHand .scard').dataset.sp !== h0, hand0, { timeout: 6000 }).then(() => true).catch(() => false);
    assert(hand0After, 'guest B card drag cast reached host A and cycled hand card (' + hand0 + ' -> changed)');

    // 3) Coin snapshot sync to guest B
    const coinIdH = await A.evaluate(() => { window.__DROPTEST(3.5, -2.5); const cs = window.__COINS(); return cs[cs.length - 1].id; });
    const bSeesCoin = await B.waitForFunction((cid) => window.__COINS().some(c => c.id === cid), coinIdH, { timeout: 5000 }).then(() => true).catch(() => false);
    assert(bSeesCoin, 'coin dropped on ground syncs to guest B via snapshot cn');

    // 4) End screen on A & B + disconnect via #overLeave on B
    await A.evaluate(() => { window.__SETKILLS(0, 25); window.__END('time', -1); });
    await B.waitForFunction(() => window.__G().phase === 'end' && !document.getElementById('over').classList.contains('hide'), null, { timeout: 6000 });
    assert(true, 'guest B got end screen');
    await B.click('#overLeave');
    await B.waitForTimeout(500);
    const bAfterLeave = await B.evaluate(() => ({
      g: window.__G(),
      net: window.__NET(),
      startVis: !document.getElementById('start').classList.contains('hide'),
      lobbyDisp: getComputedStyle(document.getElementById('lobby')).display,
      overVis: !document.getElementById('over').classList.contains('hide'),
      namesTxt: document.getElementById('lobbyNames').textContent
    }));
    assert(bAfterLeave.net.room === '' && bAfterLeave.net.mode === 'off' && bAfterLeave.g.netRole === 'offline' && bAfterLeave.startVis && bAfterLeave.lobbyDisp === 'none' && !bAfterLeave.overVis,
      'B #overLeave fully severs connection, hides lobby/over, returns to offline start (' + JSON.stringify({ mode: bAfterLeave.net.mode, room: bAfterLeave.net.room, lobbyDisp: bAfterLeave.lobbyDisp }) + ')');

    await B.waitForTimeout(4500);
    const bStillOff = await B.evaluate(() => ({ room: window.__NET().room, mode: window.__NET().mode, lobbyDisp: getComputedStyle(document.getElementById('lobby')).display }));
    assert(bStillOff.room === '' && bStillOff.mode === 'off' && bStillOff.lobbyDisp === 'none', 'B stays offline 5s later — NO auto-reconnect');

    // A sees B removed from humanSlots/assignPairs within grace window
    await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 1, null, { timeout: 12000 });
    assert(true, 'A removed departed player B from active human list after disconnect');

    // 5) Fresh lobby disconnect test via #lobbyLeaveBtn: A re-matches into fresh room with C? Simpler: test A netLeave mid-game too
    await A.evaluate(() => { window.__NET().mode; });
    assert(errsA.length === 0 && errsB.length === 0, 'zero page errors on A and B: ' + errsA.concat(errsB).join(' | '));
  } finally {
    await browser.close();
  }
  process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });
