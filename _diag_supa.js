/* 真 Supabase 雙端測試：slot 分配、guest 指令歸屬、魔法就地特效、斷線掣 */
const { chromium } = require('playwright-core');
const http = require('http');
const { spawn } = require('child_process');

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
  const room = 'V21' + String(Math.floor(Math.random() * 900 + 100));
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8797' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8797/');
    const browser = await chromium.launch({ channel: 'chrome', headless: true });
    const errsA = [], errsB = [];
    const mk = async (errs) => {
      const page = await browser.newPage({ viewport: { width: 420, height: 820 } });
      page.on('pageerror', e => errs.push(String(e).slice(0, 300)));
      return page;
    };
    const A = await mk(errsA), B = await mk(errsB);
    await A.goto('http://localhost:8797/?room=' + room);
    await B.goto('http://localhost:8797/?room=' + room);
    await A.waitForTimeout(900);
    await B.waitForTimeout(900);
    await A.fill('#nameIn', 'HostA');
    await A.click('#netJoin');
    await A.waitForTimeout(1200);
    await B.fill('#nameIn', 'GuestB');
    await B.click('#netJoin');
    await B.waitForTimeout(2500);
    let gA = await A.evaluate(() => window.__G()), gB = await B.evaluate(() => window.__G());
    console.log('slots:', JSON.stringify({ A: { slot: gA.mySlot, role: gA.netRole, phase: gA.phase }, B: { slot: gB.mySlot, role: gB.netRole, phase: gB.phase } }));
    const netA = await A.evaluate(() => window.__NET());
    console.log('netA:', JSON.stringify({ mode: netA.mode, room: netA.room, chan: netA.chan }));
    console.log('leaveBtn on B:', await B.evaluate(() => document.getElementById('netLeaveBtn').classList.contains('show')));
    console.log('initMs:', JSON.stringify({ A: await A.evaluate(() => window.__lastInitMs), B: await B.evaluate(() => window.__lastInitMs) }));
    console.log('lobby names on B:', (await B.locator('#lobbyNames').textContent()).trim().slice(0, 80));

    // 等自動倒數開戰（最多 26 秒）
    for (let i = 0; i < 26; i++){
      const p = (await A.evaluate(() => window.__G().phase));
      if (p === 'play') break;
      await A.waitForTimeout(1000);
    }
    gA = await A.evaluate(() => window.__G()); gB = await B.evaluate(() => window.__G());
    console.log('after start:', JSON.stringify({ A: { phase: gA.phase, slot: gA.mySlot }, B: { phase: gB.phase, slot: gB.mySlot, yaw: gB.camYaw } }));

    // 兩端各自出兵，檢查指令歸屬
    await B.evaluate(() => { for (let i = 0; i < 12; i++) window.__NETCMD({ c: 'spawn', k: 'sword' }); });
    await A.evaluate(() => { for (let i = 0; i < 8; i++) window.__NETCMD({ c: 'spawn', k: 'arch' }); });
    await A.waitForTimeout(1200);
    const cnt = await A.evaluate(() => window.__FACTIONS());
    console.log('host faction unit counts:', JSON.stringify(cnt), '| expect B slot', gB.mySlot, '>=12, A slot', gA.mySlot, '>=8');

    // guest 先補兵至 20+ 再施法：應就地爆發（fx kind === fireBurst）
    await B.evaluate(() => { for (let i = 0; i < 12; i++) window.__NETCMD({ c: 'spawn', k: 'sword' }); });
    await B.waitForTimeout(400);
    await B.evaluate(() => window.__NETCMD({ c: 'spell', k: 'fire', x: 3, z: -3 }));
    await A.waitForTimeout(200);
    const fxInfo = await A.evaluate(() => window.__FX().map(f => ({ kind: f.kind, sx: f.sx, sz: f.sz, tx: f.tx, tz: f.tz })));
    console.log('fire fx on host:', JSON.stringify(fxInfo));

    // 斷線掣
    await B.click('#netLeaveBtn');
    await B.waitForTimeout(300);
    console.log('after disconnect B:', JSON.stringify(await B.evaluate(() => ({ role: window.__G().netRole, tag: document.getElementById('netTag').classList.contains('show'), btn: document.getElementById('netLeaveBtn').classList.contains('show'), stat: document.getElementById('netStat').textContent }))));

    console.log('errorsA:', errsA.length ? errsA.join(' | ') : 'none');
    console.log('errorsB:', errsB.length ? errsB.join(' | ') : 'none');
    await browser.close();
  } finally { srv.kill(); }
})().catch(e => { console.log('FAIL', e); process.exit(1); });
