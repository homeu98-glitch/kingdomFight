/* 雙端多人煙霧測試：host 合成巨人 + guest 收快照 + guest 施魔法 */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');

function waitPort(url, tries){
  return new Promise(function(res, rej){
    let n = 0;
    (function ping(){
      http.get(url, function(r){ res(); }).on('error', function(){
        if (++n > (tries || 40)) rej(new Error('server not up')); else setTimeout(ping, 250);
      });
    })();
  });
}

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8795' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8795/');
    const browser = await chromium.launch({ channel: 'chrome', headless: true });
    const errsA = [], errsB = [];
    const mk = async (errs) => {
      const page = await browser.newPage({ viewport: { width: 420, height: 820 } });
      page.on('pageerror', e => errs.push('PAGEERROR: ' + String(e).slice(0, 300)));
      return page;
    };
    const A = await mk(errsA), B = await mk(errsB);
    await A.goto('http://localhost:8795/?room=VG20');
    await A.waitForTimeout(1200);
    await A.fill('#nameIn', 'AA');
    await A.click('#netJoin');
    await A.waitForTimeout(1200);
    await B.goto('http://localhost:8795/?room=VG20');
    await B.waitForTimeout(1200);
    await B.fill('#nameIn', 'BB');
    await B.click('#netJoin');
    await B.waitForTimeout(1800);
    await A.click('#ready');
    await A.waitForTimeout(4500);

    const gA = await A.evaluate(() => window.__G());
    const gB = await B.evaluate(() => window.__G());
    console.log('A:', JSON.stringify({ phase: gA.phase, role: gA.netRole, slot: gA.mySlot, units: gA.units, yaw: gA.camYaw }));
    console.log('B:', JSON.stringify({ phase: gB.phase, role: gB.netRole, slot: gB.mySlot, units: gB.units, yaw: gB.camYaw }));

    // host 連發 55 隻劍士（模擬按住連發）— 經 UI 按鈕其實係 netCmd，呢度直接 call 模擬
    await A.evaluate(() => { for (let i = 0; i < 55; i++) window.__CMD({ c: 'spawn', k: 'sword' }); });
    await A.waitForTimeout(1500);
    const cnt = await A.evaluate(() => window.__TROOPS(window.__G().mySlot, 'sword'));
    console.log('sword troops on host:', cnt);

    // 進化：補 20 劍士觸發 1.5 秒自動變身高級兵
    await A.evaluate(() => window.__CMD({ c: 'evoForce', k: 'sword', tier: 1 }));
    await A.waitForTimeout(2400);
    console.log('tiers on host after evo:', JSON.stringify(await A.evaluate(() => window.__TIERS(window.__G().mySlot))));
    const giantA = await A.evaluate(() => window.__GIANTS());
    console.log('giants on host:', JSON.stringify(giantA));

    // guest 先出 20 兵再施魔法（火球，犧牲 15 兵）
    await B.evaluate(() => { for (let i = 0; i < 20; i++) window.__CMD({ c: 'spawn', k: 'sword' }); });
    await B.waitForTimeout(300);
    await B.evaluate(() => window.__GOLD(window.__G().mySlot, 100));
    await B.evaluate(() => window.__CMD({ c: 'spell', k: 'fire', x: 0, z: 0 }));
    await B.waitForTimeout(280);
    const fx = await A.evaluate(() => window.__FX().length);

    // guest 快照狀態（有冇收到 giant？）
    await B.waitForTimeout(1500);
    const giantB = await B.evaluate(() => window.__GIANTS());
    console.log('fx list len on host:', fx, '| giants on guest:', JSON.stringify(giantB));
    const snapErr = await B.evaluate(() => window.__snapErr || null);

    await A.screenshot({ path: '_shot_host.png' });
    await B.screenshot({ path: '_shot_guest.png' });
    console.log('snapErr:', snapErr || 'none');
    console.log('errorsA:', errsA.length ? errsA.join(' | ') : 'none');
    console.log('errorsB:', errsB.length ? errsB.join(' | ') : 'none');
    await browser.close();
  } finally { srv.kill(); }
})().catch(e => { console.log('FAIL', e); process.exit(1); });
