/* Patch 13 verification: tight tap selection (no accidental order), select-all to ONE point without merge/jitter,
   formation slot uniqueness, post-evolution slot cleanliness & movement, AI march speed. */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>50) res(); else setTimeout(ping,200); }); })(); }); }

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8885' }), stdio: 'ignore' });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8885/');
    const errs = [];
    async function freshMatch() {
      const p = await b.newPage({ viewport: { width: 412, height: 860 } });
      p.on('pageerror', e => errs.push(e.message));
      await p.goto('http://localhost:8885/?p=6');
      await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
      await p.reload(); await p.waitForTimeout(500);
      await p.click('#ready');
      await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
      return p;
    }

    /* ===== Game 1: selection + select-all to same point + slot uniqueness ===== */
    let p = await freshMatch();
    const sq = await p.evaluate(() => {
      const A = window.__SPAWNF(0, 'sword', 6, -24, -22), B = window.__SPAWNF(0, 'arch', 5, -30, -14);
      window.__CAMTO(-27, -18, 1.2);
      return { A, B };
    });
    await p.waitForTimeout(500);
    const preOrdA = await p.evaluate((id) => { const g = window.__G().groups.find(x=>x.id===id); return { ox: g.order.x, oz: g.order.z }; }, sq.A);
    const pA = await p.evaluate((id) => { const g = window.__G().groups.find(x=>x.id===id); return window.__W2S(g.x, g.z); }, sq.A);
    await p.mouse.click(pA.x, pA.y);
    await p.waitForTimeout(300);
    const selA = await p.evaluate((a) => ({ sel: window.__SELINFO(), ord: window.__G().groups.find(x=>x.id===a).order }), sq.A);
    assert(selA.sel.selectedGid === sq.A && selA.sel.selGids.length === 1, 'tap squad A selects A (' + JSON.stringify(selA.sel.selGids) + ')');
    assert(Math.abs(selA.ord.x - preOrdA.ox) < 0.01 && Math.abs(selA.ord.z - preOrdA.oz) < 0.01, 'tapping squad A issues NO move order (order unchanged)');

    // Tap squad B -> switches selection cleanly to B, no order on B
    const preOrdB = await p.evaluate((id) => { const g = window.__G().groups.find(x=>x.id===id); return { ox: g.order.x, oz: g.order.z }; }, sq.B);
    const pB = await p.evaluate((id) => { const g = window.__G().groups.find(x=>x.id===id); return window.__W2S(g.x, g.z); }, sq.B);
    await p.mouse.click(pB.x, pB.y);
    await p.waitForTimeout(300);
    const selB = await p.evaluate(({ b, preOrdB }) => {
      const g = window.__G().groups.find(x=>x.id===b);
      return { sel: window.__SELINFO(), ordSame: Math.abs(g.order.x - preOrdB.ox) < 0.01 && Math.abs(g.order.z - preOrdB.oz) < 0.01 };
    }, { b: sq.B, preOrdB });
    assert(selB.sel.selectedGid === sq.B && selB.sel.selGids.length === 1 && selB.ordSame, 'tap squad B while A selected switches to B without ordering either squad');

    // Tap open ground -> B moves there (ensure the screen point is canvas & away from buttons/labels)
    const destB = { x: -24, z: -12 };
    const destBS = await p.evaluate((d) => {
      const s = window.__W2S(d.x, d.z);
      const el = document.elementFromPoint(s.x, s.y);
      return { x: s.x, y: s.y, tag: el && el.id };
    }, destB);
    console.log('tap ground B at', JSON.stringify(destBS));
    await p.mouse.click(destBS.x, destBS.y);
    await p.waitForTimeout(2200);
    const movedB = await p.evaluate((id) => {
      const gs = window.__G().groups.filter(g=>g.owner===0).map(g=>({id:g.id, x:+g.x.toFixed(1), z:+g.z.toFixed(1)}));
      const g = window.__G().groups.find(x=>x.id===id);
      return g ? { x: g.x, z: g.z, ox: (window.__OFFS(id).op || g.order).x, oz: (window.__OFFS(id).op || g.order).z } : { lost: true, gs };
    }, sq.B);
    if (movedB.lost) console.log('LOST B diag:', JSON.stringify(movedB));
    assert(Math.abs(movedB.ox - destB.x) < 0.5 && !movedB.lost && Math.hypot(movedB.x - (-30), movedB.z - (-14)) > 1.5, 'tap open ground commands selected squad B to that point (' + JSON.stringify(movedB) + ')');

    // Select-all on 4 distinct squads -> keeps groups separate (no merge), all selected
    const s4 = await p.evaluate(() => {
      const ids = [window.__SPAWNF(0,'sword',6,-18,-26), window.__SPAWNF(0,'pike',5,-26,-20), window.__SPAWNF(0,'arch',6,-10,-22), window.__SPAWNF(0,'sword',4,-18,-12)];
      return ids;
    });
    await p.click('#bAll');
    await p.waitForTimeout(500);
    const allSel = await p.evaluate(() => {
      const mine = window.__G().groups.filter(g => g.owner === 0 && g.kind === 'player');
      return { groupCount: mine.length, sel: window.__SELINFO(), chip: document.getElementById('sqChip').textContent };
    });
    assert(s4.every(id => allSel.sel.selGids.includes(id)) && allSel.sel.selIds.length === allSel.sel.selGids.length, '★全選 selects every own squad without merging groups (' + allSel.sel.selGids.length + ' squads, chip="' + allSel.chip + '")');

    // Command all selected to ONE point D via tapping open ground
    const D = { x: -20, z: -30 };
    await p.evaluate(() => window.__CAMTO(-20, -24, 1.2));
    await p.waitForTimeout(350);
    // find screen point near D that hits canvas (not a unit label/button)
    const DS = await p.evaluate((d) => window.__W2S(d.x, d.z), D);
    await p.mouse.click(DS.x, DS.y);
    await p.waitForTimeout(400);
    const sameOrd = await p.evaluate(({ ids, D }) => {
      return ids.map(id => { const g = window.__G().groups.find(x=>x.id===id); const op = window.__OFFS(id).op || g.order; return g ? { id, ox: +(op.x||0).toFixed(2), oz: +(op.z||0).toFixed(2), sel: g.sel } : null; });
    }, { ids: s4, D });
    const allSameDest = sameOrd.every(o => o && Math.hypot(o.ox - D.x, o.oz - D.z) < 1.5);
    assert(allSameDest, 'after ★全選, tap point gives ALL squads the SAME destination (' + JSON.stringify(sameOrd) + ')');

    // Verify combined slot uniqueness right after order (wait until squads arrive & settle, up to 15s)
    await p.waitForFunction((args) => {
      const ids = args.ids;
      const allEs = ids.map(id => window.__OFFS(id)).filter(Boolean).flatMap(o => o.es);
      return allEs.length > 0 && allEs.filter(e => e.mov).length <= Math.max(1, Math.ceil(allEs.length * 0.1));
    }, { ids: s4 }, { timeout: 15000 }).catch(() => {});
    await p.waitForTimeout(400);
    const settle = await p.evaluate(({ ids, D }) => {
      const mine = ids.map(id => { const g = window.__G().groups.find(x=>x.id===id); return g ? { x: g.x, z: g.z } : null; }).filter(Boolean);
      const avgD = mine.reduce((s, g) => s + Math.hypot(g.x - D.x, g.z - D.z), 0) / mine.length;
      const allEs = ids.map(id => window.__OFFS(id)).filter(Boolean).flatMap(o => o.es);
      let minPair = 99;
      for (let i = 0; i < allEs.length; i++) for (let j = i+1; j < allEs.length; j++) minPair = Math.min(minPair, Math.hypot(allEs[i].x - allEs[j].x, allEs[i].z - allEs[j].z));
      const movingN = allEs.filter(e => e.mov).length;
      return { nSquadsFound: mine.length, avgDistToD: +avgD.toFixed(2), minPairDist: +minPair.toFixed(2), movingN, totalUnits: allEs.length };
    }, { ids: s4, D });
    assert(settle.avgDistToD < 4.5 && settle.minPairDist > 0.45 && settle.movingN <= settle.totalUnits * 0.2, 'all selected squads converge to same point & settle without jitter (' + JSON.stringify(settle) + ')');
    await p.close();

    /* ===== Game 2: home squad 30 spawns slot uniqueness + natural evolution + post-evo march ===== */
    p = await freshMatch();
    await p.evaluate(() => { window.__GOLD(0, 999); for (let i = 0; i < 32; i++) window.__CMD({ c: 'spawn', k: 'sword' }); });
    await p.waitForTimeout(1200);
    const homeCheck = await p.evaluate(() => {
      const mine = window.__G().groups.filter(g => g.owner === 0 && g.kind === 'player');
      let minPair = 99, total = 0, offs = [];
      for (const g of mine){
        const o = window.__OFFS(g.id).es;
        offs = offs.concat(o.map(e => ({ ox: e.ox, oz: e.oz })));
      }
      for (let i = 0; i < offs.length; i++) for (let j = i+1; j < offs.length; j++) minPair = Math.min(minPair, Math.hypot(offs[i].ox - offs[j].ox, offs[i].oz - offs[j].oz));
      return { squads: mine.length, totalSlots: offs.length, minSlotGap: +minPair.toFixed(2), tiers: window.__TIERS(0) };
    });
    assert(homeCheck.minSlotGap > 1.0, 'continuous spawns into home squad have ZERO colliding formation slots (' + JSON.stringify(homeCheck) + ')');

    // Wait for natural evolution to produce at least one tier-1 unit and finish evoing
    await p.waitForFunction(() => window.__TIERS(0).t1 >= 1 && window.__TIERS(0).evoing === 0, null, { timeout: 20000 });
    await p.waitForTimeout(400);
    const postEvoSlots = await p.evaluate(() => {
      const mine = window.__G().groups.filter(g => g.owner === 0 && g.kind === 'player');
      const offs = mine.flatMap(g => window.__OFFS(g.id).es.map(e => ({ ox: e.ox, oz: e.oz, gid: g.id })));
      let minPair = 99;
      for (let i = 0; i < offs.length; i++) for (let j = i+1; j < offs.length; j++) minPair = Math.min(minPair, Math.hypot(offs[i].ox - offs[j].ox, offs[i].oz - offs[j].oz));
      return { minSlotGapAfterEvo: +minPair.toFixed(2), tiers: window.__TIERS(0) };
    });
    assert(postEvoSlots.minSlotGapAfterEvo > 1.0, 'after evolution completes, all unit formation offsets stay non-overlapping (' + JSON.stringify(postEvoSlots) + ')');

    // Select-all & order the evolved army to a destination far away; verify whole force moves & settles
    await p.click('#bAll');
    await p.waitForTimeout(300);
    await p.evaluate(() => {
      const ids = window.__SELINFO().selGids;
      for (const id of ids) window.__CMD({ c: 'orderMulti', gids: ids, x: -14, z: 12 });
    });
    const beforeMove = await p.evaluate(() => { const s = window.__SELINFO().selGids.map(id => window.__G().groups.find(g=>g.id===id)).filter(Boolean); return { cx: s.reduce((a,g)=>a+g.x,0)/s.length, cz: s.reduce((a,g)=>a+g.z,0)/s.length }; });
    await p.waitForFunction(() => {
      const es = window.__SELINFO().selGids.map(id => window.__OFFS(id)).filter(Boolean).flatMap(o => o.es);
      return es.length > 0 && es.filter(e => e.mov).length <= Math.max(1, Math.ceil(es.length * 0.12));
    }, null, { timeout: 16000 }).catch(() => {});
    const afterMove = await p.evaluate(() => {
      const s = window.__SELINFO().selGids.map(id => window.__G().groups.find(g=>g.id===id)).filter(Boolean);
      const cx = s.length ? s.reduce((a,g)=>a+g.x,0)/s.length : 999, cz = s.length ? s.reduce((a,g)=>a+g.z,0)/s.length : 999;
      const allEs = window.__SELINFO().selGids.map(id => window.__OFFS(id)).filter(Boolean).flatMap(o => o.es);
      return { cx: +cx.toFixed(2), cz: +cz.toFixed(2), movingN: allEs.filter(e => e.mov).length, n: allEs.length };
    });
    const movedDist = Math.hypot(afterMove.cx - beforeMove.cx, afterMove.cz - beforeMove.cz);
    assert(movedDist > 12 && Math.hypot(afterMove.cx - (-14), afterMove.cz - 12) < 4.5 && afterMove.movingN <= afterMove.n * 0.25, 'post-evolution army still marches to new destination & settles cleanly (' + movedDist.toFixed(1) + 'm moved, end=' + JSON.stringify(afterMove) + ')');
    await p.close();

    /* ===== Game 3: AI march units keep moving (no 1.05 m/s chase slowdown / wave freeze) ===== */
    p = await freshMatch();
    // track individual march group entity positions over 10s
    const marchIds = await p.evaluate(() => new Promise(res => {
      let n = 0;
      const iv = setInterval(() => {
        const ids = window.__G().groups.filter(g => g.kind === 'march').map(g => g.id);
        if (ids.length >= 3 || ++n > 25) { clearInterval(iv); res(ids); }
      }, 400);
    }));
    const speedTrack = await p.evaluate((ids) => new Promise(res => {
      const hist = {};
      let step = 0;
      const sample = () => {
        step++;
        for (const id of ids){
          const o = window.__OFFS(id); if (!o) continue;
          const g = window.__G().groups.find(x=>x.id===id); if (!g) continue;
          for (let i = 0; i < o.es.length; i++){
            const key = id + ':' + i + ':' + o.es[i].x.toFixed(0); // approximate track by group
          }
          hist[id] = hist[id] || { d: 0, last: o.es.map(e => ({ x: e.x, z: e.z })), samples: 0, movSum: 0, dtSum: 0, lastT: window.__G().elapsed };
          const h = hist[id];
          if (o.es.length === h.last.length){
            const dt = window.__G().elapsed - h.lastT;
            for (let i = 0; i < o.es.length; i++) h.d += Math.hypot(o.es[i].x - h.last[i].x, o.es[i].z - h.last[i].z) / Math.max(1, o.es.length);
            h.dtSum += dt; h.samples++;
            h.movSum += (o.es.filter(e => e.mov).length / o.es.length);
            h.last = o.es.map(e => ({ x: e.x, z: e.z })); h.lastT = window.__G().elapsed;
          }
        }
        if (step < 40) setTimeout(sample, 250); else {
          res(Object.values(hist).filter(h => h.dtSum > 5).map(h => ({ avgSpd: +(h.d / h.dtSum).toFixed(2), movFrac: +(h.movSum / h.samples).toFixed(2), sec: +h.dtSum.toFixed(1) })));
        }
      };
      sample();
    }), marchIds);
    console.log('AI march unit speed samples:', JSON.stringify(speedTrack.slice(0, 8)));
    const overallMov = speedTrack.length ? speedTrack.reduce((s, r) => s + r.movFrac, 0) / speedTrack.length : 0;
    assert(speedTrack.length >= 2 && overallMov > 0.65, 'AI march waves keep moving instead of freezing (avg moving unit fraction = ' + overallMov.toFixed(2) + ', groups=' + speedTrack.length + ')');
    await p.close();

    assert(errs.length === 0, 'no page JS errors (' + JSON.stringify(errs) + ')');
  } finally { await b.close(); srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
