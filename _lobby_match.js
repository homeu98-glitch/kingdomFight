/* 真 Supabase 測試：
   1) 自動配對入同一房 → 大廳倒數 10 秒；中途有新人加入 → 兩邊倒數重設返 10 秒
   2) 倒數到 0 自動開戰
   3) 完場結算畫面撳「🔌 斷線 · 自動配對新對手」→ 離開舊房並自動配對入新房 */
const { chromium } = require('playwright-core');
const fs = require('fs');
const path = require('path');

(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const errsA = [], errsB = [];
  const ctxA = await browser.newContext({ viewport: { width: 420, height: 840 } });
  const ctxB = await browser.newContext({ viewport: { width: 420, height: 840 } });
  const A = await ctxA.newPage();
  const B = await ctxB.newPage();
  A.on('pageerror', e => errsA.push(e.message));
  B.on('pageerror', e => errsB.push(e.message));

  const base = 'file:///' + path.resolve(__dirname, 'index.html').replace(/\\/g, '/');

  // 1. A 撳自動配對
  await A.goto(base + '?n=6');
  await A.fill('#nameIn', '房主阿明');
  await A.click('#autoBtn');
  await A.waitForFunction(() => {
    const g = window.__G();
    return g && g.roomCode && g.netRole !== 'offline' && g.phase === 'ready' && g.lobbyT > 0;
  }, null, { timeout: 20000 });
  const room1 = await A.evaluate(() => window.__G().roomCode);
  console.log('A matched into room:', room1, 'lobbyT:', await A.evaluate(() => window.__G().lobbyT));

  // 等倒數行低約 3.2 秒，證明新人加入前倒數已經跌低咗
  await A.waitForTimeout(3200);
  const beforeJoinCd = await A.evaluate(() => window.__G().lobbyT);
  console.log('A lobbyT before B joins (~7 expected):', beforeJoinCd);

  // 2. B 撳自動配對 → 應該配對入 A 同房，並觸發 10 秒重新倒數
  await B.goto(base + '?n=6');
  await B.fill('#nameIn', '新仔阿強');
  await B.click('#autoBtn');
  await B.waitForFunction((rc) => {
    const g = window.__G();
    return g && g.roomCode === rc && g.netRole !== 'offline' && g.phase === 'ready';
  }, room1, { timeout: 20000 });

  await A.waitForFunction(() => {
    const g = window.__G();
    return Object.keys(g.humanSlots).length >= 2 && g.lobbyT >= 9;
  }, null, { timeout: 15000 });
  const afterJoin = {
    A: await A.evaluate(() => ({ cd: window.__G().lobbyT, txt: document.getElementById('lobbyCd').textContent, humans: window.__G().humanSlots.length })),
    B: await B.waitForFunction(() => window.__G().lobbyT >= 8 && window.__G().lobbyT <= 10, null, { timeout: 10000 }).then(() => B.evaluate(() => ({ cd: window.__G().lobbyT, txt: document.getElementById('lobbyCd').textContent, humans: window.__G().humanSlots.length })))
  };
  console.log('After B joined countdown reset:', JSON.stringify(afterJoin));
  if (!(beforeJoinCd <= 8 && afterJoin.A.cd >= 9 && afterJoin.B.cd >= 8)) throw new Error('countdown did not reset to 10 on new player join');

  // 3. 等倒數完自動開戰（雙端 phase = play）
  await A.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 18000 });
  await B.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 10000 });
  console.log('Both auto-started play OK');

  // 4. 房主觸發結算 → 兩邊出現結算畫面同新按鈕
  await A.evaluate(() => window.__END('time', window.__G().mySlot));
  await B.waitForFunction(() => window.__G().phase === 'end' && !document.getElementById('over').classList.contains('hide'), null, { timeout: 10000 });
  const btnVisA = await A.evaluate(() => {
    const b = document.getElementById('againMatch'), r = b.getBoundingClientRect();
    return r.width > 100 && r.height >= 40 && r.bottom <= window.innerHeight && !document.getElementById('over').classList.contains('hide');
  });
  console.log('End screen #againMatch visible on A:', btnVisA, '| B over shown OK');
  if (!btnVisA) await A.screenshot({ path: '_end_btn_debug.png' });

  // 5. 雙方撳「🔌 斷線 · 自動配對新對手」→ 斷開舊房，重新配對去新房
  await Promise.all([A.click('#againMatch'), B.click('#againMatch')]);
  await A.waitForFunction((oldR) => {
    const g = window.__G();
    return g.roomCode && g.roomCode !== oldR && g.netRole !== 'offline' && g.phase === 'ready';
  }, room1, { timeout: 25000 });
  await B.waitForFunction((oldR) => {
    const g = window.__G();
    return g.roomCode && g.roomCode !== oldR && g.netRole !== 'offline' && g.phase === 'ready';
  }, room1, { timeout: 20000 });
  const room2A = await A.evaluate(() => window.__G().roomCode);
  const room2B = await B.evaluate(() => window.__G().roomCode);
  console.log('Re-matched rooms:', room2A, room2B, 'differs from old:', room1);
  if (room2A !== room2B || room2A === room1) throw new Error('did not re-match into a new shared room');

  // 順便截圖結算畫面俾用戶睇兩個掣（喺 B 再開一次 end 畫面截圖）
  await A.evaluate(() => window.__END('time', window.__G().mySlot));
  await A.waitForTimeout(300);
  await A.setViewportSize({ width: 420, height: 900 });
  await A.screenshot({ path: '_end_buttons.png' });

  console.log('errs:', { A: errsA.length ? errsA : 'none', B: errsB.length ? errsB : 'none' });
  await browser.close();
  if (errsA.length || errsB.length) process.exit(1);
})();
