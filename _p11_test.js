/* Patch 11：召喚圈紫色讀秒環＋音效、魔皇可控、全選分點落腳、陣型間距 */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>50) res(); else setTimeout(ping,200); }); })(); }); }

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8850' }), stdio: 'ignore' });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8850/');
    const p = await b.newPage({ viewport: { width: 390, height: 844 } });
    const errs = []; p.on('pageerror', e => errs.push((e.stack || String(e)).split('\n').slice(0, 3).join(' | ')));
    await p.goto('http://localhost:8850/?p=6');
    await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
    await p.reload(); await p.waitForTimeout(700);
    await p.click('#ready');
    await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
    await p.waitForTimeout(500);
    await p.evaluate(() => { window.__HURT(1, 99); window.__HURT(2, 99); window.__HURT(3, 99); });
    await p.waitForTimeout(200);

    // 1) 召喚圈：底部紫色環圈讀秒 + 填充進度
    await p.evaluate(() => {
      window.__SPAWNF(0, 'sword', 3, 0, 0);
      window.__DEVILSET({ done: false, active: false, holder: 0, holdT: 12, deathBase: window.__DEVILDEATHS(0), life: 0, eid: -1 });
    });
    await p.waitForTimeout(400);
    const hud = await p.evaluate(() => {
      const h = document.getElementById('summonHud');
      const arc = document.getElementById('shArc');
      return { show: h.classList.contains('show'), on: h.classList.contains('on'), txt: document.getElementById('shTxt').textContent,
               off: parseFloat(arc.style.strokeDashoffset), stroke: getComputedStyle(arc).stroke,
               rect: h.getBoundingClientRect() };
    });
    const C = 2 * Math.PI * 19;
    assert(hud.show && hud.on && hud.txt === '12s', 'bottom purple summon ring shown with seconds text (' + JSON.stringify({ show: hud.show, on: hud.on, txt: hud.txt }) + ')');
    assert(Math.abs(hud.off - C * (1 - 0.4)) < 6, 'ring fills proportionally to seconds (' + hud.off.toFixed(1) + ' vs ' + (C * 0.6).toFixed(1) + ')');
    assert(hud.rect.width >= 40 && /rgb\(181, 107, 255\)|rgb\(226, 172, 255\)/.test(hud.stroke), 'ring is purple & visible size (' + hud.stroke + ', ' + Math.round(hud.rect.width) + 'px)');

    // 2) 企入圈：音效提示（全場提示音 + 每秒 tick）
    const cue0 = await p.evaluate(() => window.__SUMMONCUE());
    await p.waitForTimeout(1600);
    const cue1 = await p.evaluate(() => window.__SUMMONCUE());
    assert(cue1.start >= 1 && cue1.tick > cue0.tick, 'summon start chime + per-second ticks fired (' + JSON.stringify(cue0) + ' -> ' + JSON.stringify(cue1) + ')');

    // 3) 魔皇可控：附近有敵人都不斷起手都仍然跟指令移動
    await p.evaluate(() => {
      window.__DEVILSET({ done: false, active: false, holder: 0, holdT: 0, life: 0, eid: -1 });
      window.__DEVILSPAWN(0);
    });
    await p.waitForTimeout(2300);
    await p.evaluate(() => { window.__SPAWNF(1, 'sword', 4, 0, 5); const pos = window.__DEVILPOS(); window.__CMD({ c: 'order', gid: pos.gid, x: -13, z: 0 }); });
    await p.waitForTimeout(2500);
    const moved = await p.evaluate(() => { const pos = window.__DEVILPOS(); return pos ? { x: +pos.x.toFixed(2), z: +pos.z.toFixed(2), dist: +Math.hypot(pos.x, pos.z).toFixed(2) } : null; });
    assert(moved && moved.dist > 2.6, 'Demon King keeps marching on order even while casting at nearby enemy (' + JSON.stringify(moved) + ')');
    // 點魔皇：優先揀中魔皇（唔會被身邊自己兵搶）
    const selDev = await p.evaluate(() => {
      const pos = window.__DEVILPOS();
      window.__CAMTO(pos.x, pos.z, 1.1);
      return pos;
    });
    await p.waitForTimeout(300);
    await p.evaluate((pos) => { window.__SPAWNF(0, 'sword', 5, pos.x + 0.6, pos.z + 0.4); }, selDev);
    await p.waitForTimeout(200);
    const tapPt = await p.evaluate(() => { const pos = window.__DEVILPOS(); return window.__W2S(pos.x, pos.z); });
    await p.mouse.click(tapPt.x, tapPt.y);
    await p.waitForTimeout(300);
    const selInfo = await p.evaluate(() => {
      const slot = window.__G().mySlot;
      const selG = window.__G().groups.filter(g => g.owner === slot && g.kind === 'player' && g.sel === slot);
      const pos = window.__DEVILPOS();
      return { n: selG.length, gid: selG[0] && selG[0].id, devilGid: pos && pos.gid, n2: selG[0] && selG[0].n };
    });
    assert(selInfo.n === 1 && selInfo.gid === selInfo.devilGid, 'tapping Demon King selects the Demon King (not nearby soldiers) ' + JSON.stringify(selInfo));

    // 4) 全選後多隊落點分開，唔會疊埋同一點互推（卡卡）
    await p.evaluate(() => { window.__DEVILSET({ done: true, active: false }); window.__HURT(0, 999); });
    await p.waitForTimeout(200);
    await p.evaluate(() => {
      window.__HURT(1, 999);
      window.__SPAWNF(0, 'sword', 5, -12, -12);
      window.__SPAWNF(0, 'arch', 5, -10, -10);
      window.__SPAWNF(0, 'pike', 5, -8, -12);
    });
    await p.waitForTimeout(200);
    const spread = await p.evaluate(() => {
      const slot = window.__G().mySlot;
      window.__CMD({ c: 'all' });
      const ids = window.__G().groups.filter(g => g.owner === slot && g.kind === 'player').map(g => g.id);
      window.__CMD({ c: 'orderMulti', gids: ids, x: 4, z: -12 });
      const s = window.__SNAP();
      return { ids: ids.length, pts: s.g.filter(g => ids.indexOf(g[0]) >= 0).map(g => [g[9], g[10]]) };
    });
    let minSep = 99;
    for (let i = 0; i < spread.pts.length; i++) for (let j = i + 1; j < spread.pts.length; j++)
      minSep = Math.min(minSep, Math.hypot(spread.pts[i][0] - spread.pts[j][0], spread.pts[i][1] - spread.pts[j][1]));
    assert(spread.pts.length >= 3 && minSep > 3.5, 'multi-select order gives each squad its own drop point (' + spread.ids + ' squads, min sep ' + minSep.toFixed(2) + ' pts=' + JSON.stringify(spread.pts) + ')');

    // 5) 陣型：整齊／箭嘴／圓形 真係排得明顯分開（揀一塊遠離城池／金幣嘅空地試）
    /* 每個陣型都用新一局乾淨場（冇 AI 行過、冇金幣）嚟驗 */
    const runShape = async (form) => {
      for (let attempt = 0; attempt < 2; attempt++){
        await p.reload(); await p.waitForTimeout(650);
        await p.click('#ready');
        await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
        await p.waitForTimeout(350);
        const r = await p.evaluate(async (form) => {
          const g = window.__G();
          const pts = (window.__SNAP().u || '').split(';').filter(Boolean).map(t => t.split(',')).map(a => [Number(a[3]) / 10, Number(a[4]) / 10]);
          let best = { x: -16, z: -16 }, bs = -1;
          for (let x = -18; x <= 18; x += 2) for (let z = -18; z <= 18; z += 2){
            let md = 99;
            for (const c of g.cities) md = Math.min(md, Math.hypot(x - c.x, z - c.z) - 4);
            for (const c of g.groups) md = Math.min(md, Math.hypot(x - c.x, z - c.z) - 3);
            for (const e of pts) md = Math.min(md, Math.hypot(x - e[0], z - e[1]) - 2);
            if (md > bs){ bs = md; best = { x, z }; }
          }
          const gid = window.__SPAWNF(0, 'sword', 12, best.x, best.z);
          window.__CMD({ c: 'form', form: form, gid: gid });
          await new Promise(r => setTimeout(r, 4000));
          const o = window.__OFFS(gid);
          return { form: o.form, op: o.op, spot: best, offs: o.es.map(e => [e.ox, e.oz]), pos: o.es.map(e => [e.x, e.z]) };
        }, form);
        if (settle(r).ok >= 10) return r;
      }
      return null;
    };
    const settle = (r) => {
      let ok = 0;
      const rel = r.pos.map(p => [p[0] - r.op.x, p[1] - r.op.z]);
      for (let i = 0; i < rel.length; i++){
        if (Math.hypot(rel[i][0] - r.offs[i][0], rel[i][1] - r.offs[i][1]) < 0.7) ok++;
      }
      const good = rel.filter((p, i) => Math.hypot(p[0] - r.offs[i][0], p[1] - r.offs[i][1]) < 0.7);
      let mn = 99;
      for (let i = 0; i < good.length; i++) for (let j = i + 1; j < good.length; j++) mn = Math.min(mn, Math.hypot(good[i][0] - good[j][0], good[i][1] - good[j][1]));
      return { ok, mn, good };
    };
    const offGap = (src) => { let mn = 99; for (let i = 0; i < src.length; i++) for (let j = i + 1; j < src.length; j++) mn = Math.min(mn, Math.hypot(src[i][0] - src[j][0], src[i][1] - src[j][1])); return mn; };

    // --- 整齊（4×3 方陣）---
    const line = await runShape('line'); if (!line) throw new Error('line shape retries exhausted');
    const lineSet = settle(line);
    const lineXs = [...new Set(line.offs.map(p => p[0].toFixed(2)))], lineZs = [...new Set(line.offs.map(p => p[1].toFixed(2)))];
    assert(line.form === 'line' && lineXs.length === 4 && lineZs.length === 3 && offGap(line.offs) > 1.0,
      'line formation offsets = neat 4x3 grid, gap ' + offGap(line.offs).toFixed(2) + 'm');
    assert(lineSet.ok >= 10 && lineSet.mn > 0.9, 'line soldiers physically stand in the neat grid (' + lineSet.ok + '/12 on target, min gap ' + lineSet.mn.toFixed(2) + 'm)');

    // --- 圓形（內圈 8 + 外圈 4）---
    const circle = await runShape('circle'); if (!circle) throw new Error('circle shape retries exhausted');
    const circSet = settle(circle);
    const radii = circle.offs.map(p => +Math.hypot(p[0], p[1]).toFixed(2));
    const ring1 = radii.filter(r => Math.abs(r - 1.58) < 0.05).length, ring2 = radii.filter(r => Math.abs(r - 3.16) < 0.05).length;
    assert(circle.form === 'circle' && ring1 === 8 && ring2 === 4 && offGap(circle.offs) > 1.0,
      'circle formation offsets = 8 inner ring + 4 outer ring, gap ' + offGap(circle.offs).toFixed(2) + 'm');
    assert(circSet.ok >= 10 && circSet.mn > 0.9, 'circle soldiers physically stand on the ring (' + circSet.ok + '/12 on target, min gap ' + circSet.mn.toFixed(2) + 'm)');

    // --- 箭嘴（1-2-3-4-2 三角形，最前 1 隻、越後越闊）---
    const wedge = await runShape('wedge'); if (!wedge) throw new Error('wedge shape retries exhausted');
    const wedgeSet = settle(wedge);
    const wrows = {};
    wedge.offs.forEach(p => { const k = p[1].toFixed(2); wrows[k] = (wrows[k] || 0) + 1; });
    const wOrder = Object.keys(wrows).map(Number).sort((a, b) => b - a).map(k => wrows[k.toFixed(2)]);
    assert(wedge.form === 'wedge' && JSON.stringify(wOrder) === JSON.stringify([1, 2, 3, 4, 2]), 'wedge formation offsets = arrowhead rows ' + JSON.stringify(wOrder));
    assert(wedgeSet.ok >= 10 && wedgeSet.mn > 0.9, 'wedge soldiers physically stand in the arrowhead (' + wedgeSet.ok + '/12 on target, min gap ' + wedgeSet.mn.toFixed(2) + 'm) spot=' + JSON.stringify(wedge.spot) + ' rel=' + JSON.stringify(wedge.pos.map((p, i) => [+(p[0] - wedge.op.x).toFixed(2), +(p[1] - wedge.op.z).toFixed(2)])) + ' off=' + JSON.stringify(wedge.offs));
    await p.screenshot({ path: '_p11_wedge.png' });

    assert(errs.length === 0, 'zero JS errors (' + errs.slice(0, 2).join(' | ') + ')');
    await p.screenshot({ path: '_p11_end.png' });
    await b.close();
  } finally { srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
