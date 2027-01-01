/* 回歸：Patch 10 揀兵失效 — guest 點兵揀中要跨快照保持、可拖動；全選後仍可點返單隊 */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
const path = require('path');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) res(); else setTimeout(ping,200); }); })(); }); }
let failed = false;
const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8811' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8811/');
    const browser = await chromium.launch({ channel: 'chrome', headless: true });
    try {
      const room = 'SG' + Math.floor(1000 + Math.random() * 8999);
      const base = 'file:///' + path.resolve('index.html').replace(/\\/g, '/');
      const cA = await browser.newContext({ viewport: { width: 390, height: 844 } });
      const cB = await browser.newContext({ viewport: { width: 390, height: 844 } });
      const A = await cA.newPage(), B = await cB.newPage();
      const errA = [], errB = [];
      A.on('pageerror', e => errA.push(e.message)); B.on('pageerror', e => errB.push(e.message));
      await A.goto(base + '?n=6'); await A.fill('#nameIn', '房主明'); await A.fill('#roomIn', room); await A.click('#netJoin');
      await A.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
      await B.goto(base + '?n=6'); await B.fill('#nameIn', '阿強'); await B.fill('#roomIn', room); await B.click('#netJoin');
      await B.waitForFunction(r => window.__G() && window.__G().roomCode === r, room, { timeout: 20000 });
      await A.waitForFunction(() => Object.keys(window.__G().humanSlots).length === 2, null, { timeout: 12000 });
      await A.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 30000 });
      await B.waitForFunction(() => window.__G() && window.__G().phase === 'play', null, { timeout: 20000 });
      await A.waitForTimeout(3200);

      const guestSlot = await B.evaluate(() => window.__G().mySlot);
      // 鏡頭拉去 guest 自己一隊兵，計出螢幕座標
      const pick = await B.evaluate(() => {
        const slot = window.__G().mySlot;
        const gs = window.__G().groups.filter(g => g.owner === slot && g.kind === 'player').sort((a, b) => b.n - a.n);
        if (!gs.length) return null;
        const g = gs[0];
        window.__CAMTO(g.x, g.z, 1.4);
        return { id: g.id, x: g.x, z: g.z, n: g.n };
      });
      assert(!!pick, 'guest has own squad to select (' + JSON.stringify(pick) + ')');
      await B.waitForTimeout(350);
      const pt = await B.evaluate((p) => { const r = document.getElementById('cv').getBoundingClientRect(); const s = window.__W2S(p.x, p.z); return { x: Math.max(r.left + 30, Math.min(r.right - 30, s.x)), y: Math.max(r.top + 30, Math.min(r.bottom - 30, s.y)) }; }, pick);

      // 1) 點兵：要揀中，而且 0.9 秒（多個快照）之後仍然揀中
      await B.mouse.click(pt.x, pt.y);
      await B.waitForTimeout(900);
      const sel1 = await B.evaluate(() => {
        const slot = window.__G().mySlot;
        return { ids: window.__G().groups.filter(g => g.owner === slot && g.kind === 'player' && g.sel === slot).map(g => g.id), chip: document.getElementById('sqChip').className, chipTxt: document.getElementById('sqChip').textContent };
      });
      assert(sel1.ids.length >= 1 && sel1.chip.indexOf('show') >= 0, 'guest tap selects squad & survives snapshots (' + JSON.stringify(sel1) + ')');

      // 2) 揀中之後點地面 → 會行去目標
      const dst = { x: Math.min(360, pt.x + 62), y: Math.min(640, pt.y + 58) };
      await B.mouse.click(dst.x, dst.y);
      await B.waitForTimeout(1200);
      const ord = await A.evaluate((ids) => {
        const s = window.__SNAP();
        return ids.map(id => { const g = s.g.find(x => x[0] === id); return g ? { id: g[0], otype: g[6], opx: g[9], opz: g[10] } : null; }).filter(Boolean);
      }, sel1.ids);
      assert(ord.some(o => o.otype === 'move' && Math.hypot(o.opx - pick.x, o.opz - pick.z) > 0.8), 'selected guest squad receives move order on tap (' + JSON.stringify(ord) + ')');

      // 3) ★全選：全部選中（只計撳之前已存在嘅隊；之後新自動生成嘅細隊本來就未選）
      const preIds = await B.evaluate(() => { const slot = window.__G().mySlot; return window.__G().groups.filter(g => g.owner === slot && g.kind === 'player').map(g => g.id); });
      await B.click('#bAll');
      await B.waitForTimeout(800);
      const selAll = await B.evaluate((ids) => {
        const slot = window.__G().mySlot;
        const gs = window.__G().groups.filter(g => g.owner === slot && g.kind === 'player' && ids.indexOf(g.id) >= 0);
        return { total: ids.length, sel: gs.filter(g => g.sel === slot).length };
      }, preIds);
      assert(selAll.total >= 1 && selAll.sel === selAll.total, 'guest select-all selects every own squad (' + JSON.stringify(selAll) + ')');

      // 4) 全選狀態下淨係「點一下」兵團 → 轉為只揀嗰隊（可以離開全選）
      await B.mouse.click(pt.x, pt.y);
      await B.waitForTimeout(800);
      const selOne = await B.evaluate(() => {
        const slot = window.__G().mySlot;
        return window.__G().groups.filter(g => g.owner === slot && g.kind === 'player' && g.sel === slot).length;
      });
      assert(selOne === 1, 'tap on a squad in multi-select narrows selection to that single squad (' + selOne + ')');

      // 5) 再全選，然後由兵團拖出去 → 全部一齊收到移動指令（同一落點）
      await B.click('#bAll');
      await B.waitForTimeout(500);
      const draggedIds = await B.evaluate(() => { const slot = window.__G().mySlot; return window.__G().groups.filter(g => g.owner === slot && g.kind === 'player' && g.sel === slot).map(g => g.id); });
      const pt2 = await B.evaluate((p) => { const r = document.getElementById('cv').getBoundingClientRect(); const s = window.__W2S(p.x, p.z); return { x: Math.max(r.left + 30, Math.min(r.right - 30, s.x)), y: Math.max(r.top + 30, Math.min(r.bottom - 30, s.y)) }; }, pick);
      const drop = { x: Math.min(360, pt2.x - 55), y: Math.max(70, pt2.y - 70) };
      await B.mouse.move(pt2.x, pt2.y); await B.mouse.down();
      await B.mouse.move((pt2.x + drop.x) / 2, (pt2.y + drop.y) / 2, { steps: 5 });
      await B.mouse.move(drop.x, drop.y, { steps: 5 });
      await B.mouse.up();
      await B.waitForTimeout(1100);
      const snapAfter = await B.evaluate((ids) => {
        const s = window.__SNAP();
        return s.g.filter(g => ids.indexOf(g[0]) >= 0).map(g => ({ id: g[0], otype: g[6], opx: g[9], opz: g[10] }));
      }, draggedIds);
      const moves = snapAfter.filter(g => g.otype === 'move');
      /* 多選拖動：每隊都有移動指令，落點散開喺拖放點附近（唔會全部疊死同一點） */
      let maxSpread = 0;
      for (let i = 0; i < moves.length; i++) for (let j = i + 1; j < moves.length; j++)
        maxSpread = Math.max(maxSpread, Math.hypot(moves[i].opx - moves[j].opx, moves[i].opz - moves[j].opz));
      const allNear = moves.length === draggedIds.length && moves.every(g => Math.abs(g.opx) < 40 && Math.abs(g.opz) < 40) && maxSpread < 14;
      assert(allNear, 'guest drag with multi-select orders every squad to the drop area, spread apart (sel=' + draggedIds.length + ' spread=' + maxSpread.toFixed(2) + ' ' + JSON.stringify(moves.slice(0, 4)) + ')');

      assert(errA.length === 0 && errB.length === 0, 'zero JS errors (' + errA.concat(errB).slice(0, 2).join(' | ') + ')');
      await B.screenshot({ path: '_sel_guest.png' });
      await cA.close(); await cB.close();
      await browser.close();
    } catch (inner) { await browser.close(); throw inner; }
  } finally { srv.kill(); }
  process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });
