/* 全選後撳地圖一齊行過去（回歸：slot is not defined + 單兵到步誤判全隊到步） */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
const path = require('path');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) res(); else setTimeout(ping,200); }); })(); }); }
let failed = false;
const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };

function groupOrderExpr(gidExpr){
  return `(() => {
    const s = window.__SNAP();
    const g = s.g.find(x => x[0] === ${gidExpr});
    if (!g) return null;
    const gid = g[0];
    const pts = s.u.split(';').filter(Boolean).map(t => t.split(',')).filter(a => Number(a[7]) === gid).map(a => [a[3]/10, a[4]/10]);
    let sx = 0, sz = 0; for (const p of pts){ sx += p[0]; sz += p[1]; }
    const cx = pts.length ? sx/pts.length : 0, cz = pts.length ? sz/pts.length : 0;
    const dists = pts.map(p => Math.hypot(p[0] - g[9], p[1] - g[10])).sort((a,b)=>a-b);
    return { id: gid, otype: g[6], opx: +g[9].toFixed(2), opz: +g[10].toFixed(2), cx: +cx.toFixed(2), cz: +cz.toFixed(2), n: pts.length, medDist: dists.length ? +dists[Math.floor(dists.length/2)].toFixed(2) : 99, arrived: g[13] };
  })()`;
}

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8810' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8810/');
    const browser = await chromium.launch({ channel: 'chrome', headless: true });
    try {
      // ---- A. Local offline: press ★全選 -> tap map point -> all walk together ----
      const ctx = await browser.newContext({ viewport: { width: 390, height: 844 } });
      const p = await ctx.newPage();
      const perrs = [];
      p.on('pageerror', e => perrs.push(e.message));
      await p.goto('http://localhost:8810/?n=6');
      await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
      await p.reload(); await p.waitForTimeout(700);
      await p.click('#ready');
      await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
      await p.waitForTimeout(2500);
      // Spawn a second squad so there are multiple groups before select-all
      await p.evaluate(() => { window.__SPAWNF(0, 'arch', 5, -8, -8); });
      await p.waitForTimeout(200);

      await p.click('#bAll');
      await p.waitForTimeout(350);
      const chipTxt = await p.locator('#sqChip').textContent();
      assert(await p.locator('#sqChip').evaluate(el => el.classList.contains('show')), '★全選 chip shown: ' + chipTxt.trim());

      // Pick clear world point with max min-distance to enemy cities and use __W2S to tap exact spot
      const scr = await p.evaluate(() => {
        const snap = window.__SNAP(), cs = snap.c;
        const myU = snap.u.split(';').filter(Boolean).map(t=>t.split(',')).filter(a=>Number(a[2])===0);
        let cx=0, cz=0; for(const a of myU){ cx+=a[3]/10; cz+=a[4]/10; } cx/=myU.length; cz/=myU.length;
        let best = null, bestMin = -1;
        for (let a = 0; a < 6.28; a += 0.25) for (const r of [5, 7]) {
          const x = cx + Math.cos(a)*r, z = cz + Math.sin(a)*r;
          if (Math.hypot(x, z) > 15) continue;
          let minD = 99;
          for (const c of cs) minD = Math.min(minD, Math.hypot(x - c[0], z - c[1]));
          for (const t of snap.u.split(';')){ if(!t) continue; const a=t.split(','); if (Number(a[2]) !== 0) minD = Math.min(minD, Math.hypot(x - a[3]/10, z - a[4]/10)); }
          const s = window.__W2S(x, z);
          if (s.x > 35 && s.x < 355 && s.y > 230 && s.y < 600 && minD > 4.2) { if (minD > bestMin) { bestMin = minD; best = [x, z, s.x, s.y]; } }
        }
        if (!best) { const s = window.__W2S(cx, cz + 5); return { x: s.x, y: s.y, wx: cx, wz: cz + 5 }; }
        return { x: best[2], y: best[3], wx: best[0], wz: best[1] };
      });
      const clickX = scr.x, clickY = scr.y;

      // Deliberately spawn a tiny 1-3 man squad right near the tap point to prove it cannot hijack selection on tap
      await p.evaluate(([wx, wz]) => window.__SPAWNF(0, 'pike', 2, wx + 0.3, wz + 0.3), [scr.wx, scr.wz]);
      await p.waitForTimeout(150);
      await p.mouse.click(clickX, clickY);
      await p.waitForTimeout(300);
      const redBanner = await p.evaluate(() => Array.from(document.querySelectorAll('div')).filter(d => d.style && d.style.zIndex === '99999').map(d => d.textContent));
      assert(redBanner.length === 0 && perrs.length === 0, 'tap with squad selected: NO slot ReferenceError / red banner (' + redBanner.join('|') + perrs.join('|') + ')');

      const st1 = await p.evaluate(`(() => { const s = window.__SNAP(); const g = s.g.find(x => x[1] === 0 && x[2] === 'player' && x[11] === 0); return g ? groupCheck(g) : null; function groupCheck(g){ return { id:g[0], otype:g[6], opx:g[9], opz:g[10], selected: g[11] }; } })()`);
      assert(st1 && st1.otype === 'move' && Math.hypot(st1.opx - scr.wx, st1.opz - scr.wz) < 2.5, 'tapping ground issued MOVE order to selected army near clicked point (' + scr.wx + ',' + scr.wz + ') got ' + JSON.stringify(st1));
      expectWX = st1 ? st1.opx : clickX; expectWZ = st1 ? st1.opz : clickY;

      // Ensure target is not near enemy soldiers to avoid combat distraction: wait & measure centroid + median dist to op
      await p.waitForTimeout(4500);
      const st2 = await p.evaluate(`(${groupOrderExpr('s.g.find(x => x[1] === 0 && x[11] === 0) ? s.g.find(x => x[1] === 0 && x[11] === 0)[0] : -1')})`);
      const distCentroidToOp = st2 ? Math.hypot(st2.cx - st2.opx, st2.cz - st2.opz) : 99;
      assert(st2 && st2.n >= 1 && distCentroidToOp < 1.8 && st2.medDist < 2.6, 'whole selected army walked together to tapped point (n=' + (st2 && st2.n) + ', centroid->op=' + distCentroidToOp.toFixed(2) + 'm, median soldier dist=' + (st2 && st2.medDist) + 'm)');
      await p.screenshot({ path: '_selectall_after.png' });
      assert(perrs.length === 0, 'zero pageerrors throughout local select-all march');
      await ctx.close();

      // ---- B. Real Supabase guest (non-slot0) presses ★全選 -> taps map ----
      const room = 'SA' + Math.floor(1000 + Math.random() * 8999);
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
      await A.waitForTimeout(2000);

      const guestSlot = await B.evaluate(() => window.__G().mySlot);
      await B.click('#bAll');
      await B.waitForFunction(() => { const s = window.__SNAP(); return s && s.g.some(g => g[1] === window.__G().mySlot && g[2] === 'player' && g[11] === window.__G().mySlot); }, null, { timeout: 8000 });
      assert(true, 'guest ★全選 synced selection via snapshot (guest slot=' + guestSlot + ')');

      // tap an open map spot on guest screen (slightly offset from center)
      await B.mouse.click(210, 400);
      await B.waitForTimeout(900);
      const bSel = await B.evaluate(() => { const s = window.__SNAP(); const g = s.g.find(x => x[11] === window.__G().mySlot); return g ? { otype: g[6], opx: g[9], opz: g[10] } : null; });
      const bRed = await B.evaluate(() => Array.from(document.querySelectorAll('div')).filter(d => d.style && d.style.zIndex === '99999').length);
      assert(bSel && bSel.otype && errB.length === 0 && errA.length === 0 && bRed === 0, 'guest map tap sent order cleanly with no ReferenceError (' + JSON.stringify(bSel) + ')');
      await cA.close(); await cB.close();
      await browser.close();
    } catch (inner) { await browser.close(); throw inner; }
  } finally { srv.kill(); }
  process.exit(failed ? 1 : 0);
})().catch(e => { console.error(e); process.exit(1); });
