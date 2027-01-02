const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>50) res(); else setTimeout(ping,200); }); })(); }); }
(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8898' }), stdio: 'ignore' });
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const errs = [];
  try {
    await waitPort('http://localhost:8898/');
    async function mk() {
      const p = await b.newPage({ viewport: { width: 412, height: 860 } });
      p.on('pageerror', e => errs.push(e.message));
      await p.goto('http://localhost:8898/?p=6');
      await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
      await p.reload(); await p.waitForTimeout(400);
      await p.click('#ready');
      await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
      return p;
    }
    const squadCount = (p) => p.evaluate(() => window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0).length);
    const minPairDist = (p) => p.evaluate(() => {
      const m = window.__MOVEPROBE().filter(u => u.md); let mn = 99, pair = null;
      for (let i = 0; i < m.length; i++) for (let j = i + 1; j < m.length; j++) { const d = Math.hypot(m[i].x - m[j].x, m[i].z - m[j].z); if (d < mn){ mn = d; pair = [m[i], m[j]]; } }
      window.__minPairInfo = { mn: +mn.toFixed(3), pair, pairSlotD: pair ? +Math.hypot(pair[0].slotX - pair[1].slotX, pair[0].slotZ - pair[1].slotZ).toFixed(3) : 0 };
      return +mn.toFixed(3);
    });

    /* T-M1: 5 scattered squads -> slow press #bAll (650ms) -> gathers & merges into ONE squad */
    {
      const p = await mk();
      await p.evaluate(() => {
        window.__AUTO(false); window.__EVO(false); window.__GOLD(0, 99999);
        window.__SPAWNF(0, 'sword', 10, -18, -8); window.__SPAWNF(0, 'arch', 11, -8, -16);
        window.__SPAWNF(0, 'pike', 9, 2, -10); window.__SPAWNF(0, 'militia', 8, -14, 2); window.__SPAWNF(0, 'sword', 7, 0, -2);
      });
      await p.waitForTimeout(300);
      const c0 = await squadCount(p), u0 = (await p.evaluate(() => window.__MOVEPROBE())).length;
      const box = await p.locator('#bAll').boundingBox();
      await p.mouse.move(box.x + box.width/2, box.y + box.height/2);
      await p.mouse.down(); await p.waitForTimeout(650); await p.mouse.up();
      let finalC = c0;
      try {
        await p.waitForFunction((uBefore) => {
          const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0);
          return gs.length === 1 && window.__SELINFO().selGids.length === 1;
        }, u0, { timeout: 18000 });
        finalC = 1;
      } catch (e) { finalC = await squadCount(p); }
      const u1 = (await p.evaluate(() => window.__MOVEPROBE())).length;
      await p.waitForFunction(() => { const m = window.__MOVEPROBE(); return m.length > 0 && m.filter(e => e.md).length >= m.length * 0.9; }, null, { timeout: 10000 }).catch(() => {});
      await p.waitForTimeout(1200);
      const mpd = await minPairDist(p);
      assert(c0 >= 5 && finalC === 1, `slow-press #bAll gathers & merges ${c0} squads into 1 squad (final=${finalC})`);
      assert(u1 === u0, `no units lost during gather-merge (unit entities ${u0} -> ${u1})`);
      if (mpd < 0.42) console.log('MPD INFO', JSON.stringify(await p.evaluate(() => window.__minPairInfo)));
      assert(mpd >= 0.42, `merged single squad has clean non-overlapping formation (minPairDist=${mpd}m)`);
      await p.close();
    }

    /* T-M2: 5 squads -> tap #bAll -> immediately tap destination (4, -8) -> merges into 1 squad AT destination -> tap 2nd dest moves whole squad there */
    {
      const p = await mk();
      await p.evaluate(() => {
        window.__AUTO(false); window.__EVO(false); window.__GOLD(0, 99999);
        window.__SPAWNF(0, 'sword', 10, -18, -8); window.__SPAWNF(0, 'sword', 10, -8, -16);
        window.__SPAWNF(0, 'sword', 10, 2, -10); window.__SPAWNF(0, 'arch', 10, -14, 4); window.__SPAWNF(0, 'pike', 10, 0, 0);
      });
      await p.waitForTimeout(300);
      await p.click('#bAll');
      await p.waitForTimeout(150);
      const opOk = await p.evaluate(() => { window.__CMD({ c: 'orderMulti', gids: window.__SELINFO().selGids, x: 4, z: -8 }); return true; });
      let reachedAndMerged = false;
      try {
        await p.waitForFunction(() => {
          const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0);
          return gs.length === 1 && Math.hypot(gs[0].x - 4, gs[0].z + 8) < 4.5;
        }, null, { timeout: 25000 });
        reachedAndMerged = true;
      } catch (e) {}
      const st = await p.evaluate(() => { const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0); return { count: gs.length, x: +gs[0].x.toFixed(1), z: +gs[0].z.toFixed(1), n: window.__MOVEPROBE().length, sel: window.__SELINFO().selGids }; });
      assert(reachedAndMerged && st.count === 1, `after #bAll + destination tap, all squads merge into 1 at destination (got ${JSON.stringify(st)})`);
      // Now command the single merged squad to a second point (0, 8)
      await p.evaluate(() => { const ids = window.__SELINFO().selGids; window.__CMD({ c: 'order', gid: ids[0], x: 0, z: 8 }); });
      let secondOk = true;
      try {
        await p.waitForFunction(() => {
          const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0);
          return gs.length === 1 && Math.hypot(gs[0].x - 0, gs[0].z - 8) < 3.0;
        }, null, { timeout: 20000 });
      } catch (e) { secondOk = false; }
      const st2 = await p.evaluate(() => { const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0); return { count: gs.length, x: +gs[0].x.toFixed(1), z: +gs[0].z.toFixed(1), n: gs[0].n }; });
      assert(secondOk && st2.count === 1, `merged single squad responds cleanly to next single order -> (0,8) (got ${JSON.stringify(st2)})`);
      await p.close();
    }

    /* T-M3: NO select-all, real mouse drags 5 different squads (using an actual soldier's screen pos) -> each dragged squad goes to ITS intended target */
    {
      const p = await mk();
      await p.evaluate(() => {
        window.__AUTO(false);
        window.__SPAWNF(0, 'sword', 6, -18, -6); window.__SPAWNF(0, 'sword', 6, -8, -12);
        window.__SPAWNF(0, 'sword', 6, 2, -6); window.__SPAWNF(0, 'arch', 6, -14, 4); window.__SPAWNF(0, 'pike', 6, 0, 4);
      });
      await p.waitForTimeout(400);
      const targets = [[-4, -14], [10, -2], [-6, 10], [12, 10], [-2, -2]];
      const results = [];
      for (let k = 0; k < 5; k++) {
        const prep = await p.evaluate((k) => {
          window.__CAMTO(-2, 0, 0.95);
          const m = window.__MOVEPROBE().filter(e => e.hr || true);
          const byG = {}; for (const e of m) (byG[e.gid] = byG[e.gid] || []).push(e);
          const gids = Object.keys(byG).map(Number).filter(id => byG[id].length >= 3).sort((a,b)=>a-b);
          const gid = gids[k];
          if (!gid) return null;
          const es = byG[gid], c = es[Math.floor(es.length/2)];
          window.__CAMTO(c.x, c.z, 1.25);
          const s = window.__W2S(c.x, c.z);
          return { gid, sx: s.x, sy: s.y, beforeOrd: (window.__G().groups.find(g=>g.id===gid)||{}).order };
        }, k);
        await p.waitForTimeout(150); // allow camera to apply render
        const freshScr = await p.evaluate((gid) => {
          const m = window.__MOVEPROBE().filter(e => e.gid === gid);
          const c = m[Math.floor(m.length/2)];
          const s = window.__W2S(c.x, c.z);
          return { x: s.x, y: s.y, id: (document.elementFromPoint(s.x, s.y)||{}).id };
        }, prep.gid);
        // Compute destination screen from CURRENT camera using __W2S and ensure camera unchanged during drag
        const dstScr = await p.evaluate((t) => window.__W2S(t[0], t[1]), targets[k]);
        await p.mouse.move(freshScr.x, freshScr.y);
        await p.mouse.down();
        for (let stp = 1; stp <= 6; stp++) {
          await p.mouse.move(freshScr.x + (dstScr.x - freshScr.x) * stp / 6, freshScr.y + (dstScr.y - freshScr.y) * stp / 6);
          await p.waitForTimeout(20);
        }
        await p.mouse.up();
        await p.waitForTimeout(250);
        const ord = await p.evaluate((gid) => { const op = window.__OFFS(gid).op; const g = window.__G().groups.find(g => g.id === gid); return op ? { type: g.order.type, x: +op.x.toFixed(1), z: +op.z.toFixed(1) } : null; }, prep.gid);
        results.push({ gid: prep.gid, want: targets[k], got: ord, sel: (await p.evaluate(() => window.__SELINFO().selectedGid)) });
      }
      const mismatch = results.filter(r => !r.got || Math.hypot(r.got.x - r.want[0], r.got.z - r.want[1]) > 3.0 || r.sel !== r.gid);
      assert(mismatch.length === 0, `5 real mouse drags each select & order the exact intended squad (mismatches=${JSON.stringify(mismatch)})`);
      // verify each dragged squad actually arrives near its own order point within 20s
      let arrivedAll = true;
      try {
        await p.waitForFunction(() => {
          const m = window.__MOVEPROBE(); const by = {};
          for (const e of m) { by[e.gid] = by[e.gid] || { sx:0, sz:0, ox:0, oz:0, n:0 }; const b = by[e.gid]; b.sx+=e.x; b.sz+=e.z; b.ox+=e.opx; b.oz+=e.opz; b.n++; }
          return Object.values(by).filter(b => b.n >= 3).every(b => Math.hypot(b.sx/b.n - b.ox/b.n, b.sz/b.n - b.oz/b.n) < 4.0);
        }, null, { timeout: 20000 });
      } catch (e) { arrivedAll = false; }
      assert(arrivedAll, 'after 5 single-squad drags, every squad actually marched to its own order point (avg center <4m)');
      const arr = await p.evaluate(() => {
        const m = window.__MOVEPROBE(); const by = {};
        for (const e of m) { by[e.gid] = by[e.gid] || { sx:0, sz:0, opx:e.opx, opz:e.opz, n:0 }; by[e.gid].sx+=e.x; by[e.gid].sz+=e.z; by[e.gid].n++; }
        return Object.values(by).map(o => ({ cx:+(o.sx/o.n).toFixed(1), cz:+(o.sz/o.n).toFixed(1), dGoal:+Math.hypot(o.sx/o.n-o.opx, o.sz/o.n-o.opz).toFixed(1) }));
      });
      console.log('T-M3 after drags initial group states:', JSON.stringify(arr));
      await p.close();
    }

    /* T-M4: auto-spawn ON for 25s — squad count at castle stays small (no 30 one-man squads), select-all merges fine */
    {
      const p = await mk();
      await p.evaluate(() => { window.__GOLD(0, 9999); window.__CMD({ c: 'order', gid: window.__SPAWNF(0,'sword',6,-10,-10), x: -6, z: -6 }); });
      await p.waitForTimeout(4000);
      await p.click('#bAll');
      await p.waitForTimeout(6000);
      await p.click('#bAll');
      await p.waitForTimeout(10000);
      const r = await p.evaluate(() => {
        const gs = window.__G().groups.filter(g => g.kind === 'player' && g.owner === 0);
        return { squads: gs.length, perSquad: gs.map(g => g.n), selLen: window.__SELINFO().selGids.length };
      });
      console.log('T-M4 25s with auto-spawn + 2x bAll:', JSON.stringify(r));
      assert(r.squads <= 4, `auto-spawn does NOT explode into dozens of tiny squads (got ${r.squads} squads)`);
      await p.close();
    }

    console.log('JS errors:', JSON.stringify(errs));
    assert(errs.length === 0, 'no JS errors across merge tests');
  } finally { await b.close(); srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
