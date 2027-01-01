const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>50) res(); else setTimeout(ping,200); }); })(); }); }

(async () => {
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8840' }), stdio: 'ignore' });
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  const b = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    await waitPort('http://localhost:8840/');
    const p = await b.newPage({ viewport: { width: 390, height: 844 } });
    const errs = []; p.on('pageerror', e => errs.push((e.stack || String(e)).split('\n').slice(0, 3).join(' | ')));
    await p.goto('http://localhost:8840/?p=6');
    await p.evaluate(() => localStorage.setItem('kfd_sbOff', '1'));
    await p.reload(); await p.waitForTimeout(700);
    await p.click('#ready');
    await p.waitForFunction(() => window.__G && window.__G().phase === 'play', null, { timeout: 10000 });
    await p.waitForTimeout(500);

    // 1. 弓兵射程 ×2 (2.30 -> 4.60)
    const arch = await p.evaluate(() => window.__TYPES().arch);
    assert(Math.abs(arch.range - 4.60) < 0.01, 'archer range doubled to 4.60 (was 2.30) -> ' + arch.range);
    await p.evaluate(() => { window.__SPAWNF(0, 'arch', 4, 0, 0); window.__SPAWNF(1, 'sword', 4, 3.9, 0); });
    await p.waitForTimeout(80);
    const archIds = await p.evaluate(() => window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1).map(a => Number(a[0])));
    const archHp0 = await p.evaluate((ids) => window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => ids.includes(Number(a[0]))).reduce((s, a) => s + Number(a[5]), 0), archIds);
    await p.waitForTimeout(1400);
    const archFight = await p.evaluate((ids) => {
      const rows = window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(','));
      const en = rows.filter(a => ids.includes(Number(a[0])));
      const my = rows.filter(a => Number(a[2]) === 0 && Number(a[1]) === 0);
      return { enemyHp: en.reduce((s, a) => s + Number(a[5]), 0), enemyN: en.length, myArchN: my.length };
    }, archIds);
    assert(archFight.enemyHp < archHp0 - 20, 'long-range archers damage enemy at ~3.9m without closing (hp ' + archHp0 + ' -> ' + archFight.enemyHp + ')');

    // 2. 全選只選唔移動／唔合體
    await p.evaluate(() => { window.__SPAWNF(0, 'sword', 4, -6, -6); window.__SPAWNF(0, 'pike', 4, 6, 6); });
    await p.waitForTimeout(200);
    const beforeSel = await p.evaluate(() => window.__G().groups.filter(g => g.owner === 0 && g.kind === 'player').map(g => ({ id: g.id, x: g.x, z: g.z, op: g.order })));
    await p.evaluate(() => window.__CMD({ c: 'all' }));
    await p.waitForTimeout(1200);
    const afterSel = await p.evaluate(() => window.__G().groups.filter(g => g.owner === 0 && g.kind === 'player').map(g => ({ id: g.id, x: g.x, z: g.z, sel: g.sel, op: g.order })));
    assert(afterSel.length >= beforeSel.length && afterSel.every(g => g.sel === 0), 'select-all marks every own squad selected (n=' + afterSel.length + ')');
    assert(afterSel.every(g => Math.hypot(g.x - (beforeSel.find(b => b.id === g.id) || g).x, g.z - (beforeSel.find(b => b.id === g.id) || g).z) < 2.5),
      'select-all does NOT march distant squads into one point (' + JSON.stringify(afterSel.map(g => [g.x, g.z])) + ')');

    // 3. 城牆拖動定向 rot 落 snapshot
    const wallPt = await p.evaluate(() => {
      const me = window.__G().cities[0];
      return { x: me.x + 4, z: me.z + 2, rot: -Math.atan2(2, 4) };
    });
    await p.evaluate(() => window.__GOLD(0, 200));
    await p.evaluate((pt) => window.__CMD({ c: 'buildWall', x: pt.x, z: pt.z, rot: pt.rot }), wallPt);
    await p.waitForTimeout(250);
    const wl = await p.evaluate(() => window.__SNAP().wl);
    assert(wl.some(w => Math.abs(w[5] - wallPt.rot) < 0.02), 'wall drag direction (rot) persisted in wall snapshot');
    await p.screenshot({ path: '_p10_wall.png' });

    // 4. 攻擊目標指示（底部明确顯示攻打邊個）
    const tgt = await p.evaluate(() => {
      const c = window.__G().cities.find(x => x.id !== 0);
      const gid = window.__G().groups.find(g => g.owner === 0 && g.kind === 'player').id;
      window.__CMD({ c: 'order', gid: gid, x: c.x, z: c.z, explicit: { type: 'city', id: c.id } });
      return c;
    });
    await p.waitForTimeout(250);
    const bar = await p.evaluate(() => window.__TARGETBAR());
    assert(bar.cls.indexOf('atk') >= 0 && bar.text.indexOf('正在攻打') >= 0 && bar.text.indexOf('主城') >= 0,
      'attack order shows explicit bottom target bar: ' + JSON.stringify(bar));

    // 5. 提示瘦身 + 分兵消失 + 頭頂圓圈／數字隱藏
    const slim = await p.evaluate(() => {
      const labels = [...document.querySelectorAll('.alabel')];
      window.__WEIRD('ufo');
      return {
        noSplit: !document.getElementById('bSplit'),
        weirdSub: getComputedStyle(document.querySelector('#weirdBanner .wbS')).display,
        ultSmall: getComputedStyle(document.querySelector('#superUltBtn small')).display,
        upgH: document.getElementById('upgPanel').getBoundingClientRect().height,
        allLabelsHidden: labels.every(l => l.style.display === 'none'),
        pill: document.getElementById('pill').textContent,
        tickerMax: getComputedStyle(document.getElementById('ticker')).maxWidth
      };
    });
    assert(slim.noSplit, 'split button removed');
    assert(slim.weirdSub === 'none' && slim.ultSmall === 'none', 'long banner/ult sub-labels hidden');
    assert(slim.upgH < 220, 'upgrade panel compact (' + Math.round(slim.upgH) + 'px)');
    assert(slim.allLabelsHidden, 'unit group head labels hidden');
    assert(slim.pill.length < 30, 'bottom hint slim: ' + slim.pill);

    // 6. 中央召喚圈：填滿進度視覺（圈慢慢填滿）
    await p.evaluate(() => {
      window.__HURT(1, 99); window.__HURT(2, 99); window.__HURT(3, 99);
      window.__SPAWNF(0, 'sword', 3, 0, 0);
      window.__DEVILSET({ done: false, active: false, holder: 0, holdT: 15, deathBase: window.__DEVILDEATHS(0), life: 0, eid: -1 });
    });
    await p.evaluate(() => {
      const g = window.__G().groups.find(x => x.owner === 0 && x.kind === 'player');
      if (g) window.__CMD({ c: 'order', gid: g.id, x: 0, z: 0 });
    });
    await p.waitForTimeout(500);
    const fill = await p.evaluate(() => window.__SKYDARK());
    const barFill = await p.evaluate(() => window.__TARGETBAR());
    assert(fill.fill > 0.5, 'summoning circle fills up gradually as troops stand on it (fill=' + fill.fill + ')');
    assert(barFill.text.indexOf('召喚圈') >= 0, 'bottom bar shows summoning-circle progress: ' + barFill.text);

    // 6b. 魔皇：30 秒無死兵自動降臨、可控、60 秒壽命、一局一次
    const initDevil = await p.evaluate(() => window.__DEVIL());
    assert(initDevil.done === false && initDevil.active === false, 'devil not spawned at start');
    await p.evaluate(() => {
      /* 清走場上其他兵，確保中央圓點只有我方兵 */
      window.__HURT(1, 99); window.__HURT(2, 99); window.__HURT(3, 99);
      window.__SPAWNF(0, 'sword', 3, 0, 0);
      window.__DEVILSET({ done: false, active: false, holder: 0, holdT: 29.6, deathBase: window.__DEVILDEATHS(0), life: 0, eid: -1 });
    });
    await p.waitForTimeout(900);
    const spawned = await p.evaluate(() => ({ d: window.__DEVIL(), pos: window.__DEVILPOS(), bar: window.__TARGETBAR(), fall: window.__DEVILFALL() }));
    assert(spawned.d.done && spawned.d.active && spawned.d.owner === 0, '30s sole hold with zero friendly deaths spawns Devil King for holder');
    assert(spawned.pos && spawned.pos.hp === 520 && spawned.pos.faction === 0 && spawned.pos.gid > 0,
      'Devil King is a controllable player-squad entity (' + JSON.stringify(spawned.pos) + ')');
    assert(spawned.fall > 0, 'Demon King starts descending from the sky (' + spawned.fall + 's left)');
    await p.evaluate(() => { const pos = window.__DEVILPOS(); if (pos) window.__CMD({ c: 'order', gid: pos.gid, x: 0, z: 0 }); });
    await p.waitForFunction(() => window.__DEVILFALL() < 0.02, null, { timeout: 4000 });
    await p.waitForTimeout(600);
    const sky = await p.evaluate(() => ({ s: window.__SKYDARK(), fall: window.__DEVILFALL() }));
    assert(sky.fall < 0.02 && sky.s.dark > 0.45 && sky.s.bg !== '2ea8d4' && parseFloat(sky.s.ov) > 0.4,
      'Demon King landed and the whole sky turned dark (' + JSON.stringify(sky) + ')');
    const devilBar = await p.evaluate(() => window.__TARGETBAR());
    assert(devilBar.cls.indexOf('dev') >= 0 && devilBar.text.indexOf('魔皇') >= 0, 'bottom bar shows Demon King countdown: ' + devilBar.text);
    assert((await p.evaluate(() => window.__DEVILSPAWN(1))) === false, 'Demon King spawns only ONCE per match');
    // 魔皇遠程法術：5 米外敵兵會被射中，魔皇自己唔會行埋去
    await p.evaluate(() => window.__SPAWNF(1, 'sword', 3, 0, 5));
    const hp0 = await p.evaluate(() => window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1).reduce((s, a) => s + Number(a[5]), 0));
    let maxBolts = 0;
    for (let i = 0; i < 22; i++){
      await p.waitForTimeout(100);
      const b = await p.evaluate(() => window.__DEVILBOLTS());
      if (b > maxBolts) maxBolts = b;
    }
    const ranged = await p.evaluate((hp0) => {
      const hp1 = window.__SNAP().u.split(';').filter(Boolean).map(x => x.split(',')).filter(a => Number(a[2]) === 1).reduce((s, a) => s + Number(a[5]), 0);
      const pos = window.__DEVILPOS();
      return { hp0, hp1, devilDist: pos ? Math.hypot(pos.x, pos.z) : 99 };
    }, hp0);
    assert(maxBolts > 0 && ranged.hp1 < ranged.hp0 - 10 && ranged.devilDist < 2.2,
      'Demon King casts ranged spells at 5m (bolts=' + maxBolts + ', enemy hp ' + ranged.hp0 + '~ -> ' + ranged.hp1.toFixed(0) + ', stayed at ' + ranged.devilDist.toFixed(2) + 'm)');
    await p.screenshot({ path: '_p10_devil.png' });

    // 魔鬼大王指揮：可以直接下 order
    const devilOrder = await p.evaluate(() => {
      const pos = window.__DEVILPOS();
      const c = window.__G().cities.find(x => x.id !== 0);
      return window.__CMD({ c: 'order', gid: pos.gid, x: c.x, z: c.z, explicit: { type: 'city', id: c.id } });
    });
    assert(devilOrder, 'Devil King squad accepts direct attack order');

    // 60 秒壽命到即消失
    await p.evaluate(() => window.__DEVILSET({ life: 0.2 }));
    await p.waitForTimeout(700);
    const expired = await p.evaluate(() => ({ d: window.__DEVIL(), pos: window.__DEVILPOS() }));
    assert(!expired.d.active && expired.d.life === 0 && !expired.pos, 'Devil King expires after 60s lifetime');

    // 7. 死兵即重置中央 30 秒計時
    await p.evaluate(() => {
      window.__DEVILSET({ done: false, active: false, holder: 0, holdT: 20, deathBase: window.__DEVILDEATHS(0), life: 0, eid: -1 });
      window.__SPAWNF(0, 'sword', 3, 0, 0);
      window.__HURT(0, 1);
    });
    await p.waitForTimeout(350);
    const afterDeath = await p.evaluate(() => window.__DEVIL());
    assert(afterDeath.holdT < 3, 'friendly unit death resets central hold timer (' + afterDeath.holdT + ')');

    // 8. Death Match：3 分鐘到唔直接結算，改為唔再生兵＋速度 ×2
    await p.evaluate(() => window.__SETTIME(0.05));
    await p.waitForTimeout(700);
    const dm = await p.evaluate(() => ({
      phase: window.__G().phase, timeLeft: window.__G().timeLeft,
      dm: window.__SNAP().dm, timer: document.getElementById('timer').textContent,
      prod: document.getElementById('prod').textContent
    }));
    assert(dm.phase === 'play' && dm.dm === 1 && dm.timeLeft === 0, 'time=0 enters DEATH MATCH instead of ending match (' + JSON.stringify(dm) + ')');
    assert(dm.timer === '💀DM' && dm.prod === '+0/s', 'Death Match HUD shows DM and +0/s production');
    const pool0 = await p.evaluate(() => window.__SNAP().c[0][3] + window.__SNAP().c[0][4] + window.__SNAP().c[0][5]);
    await p.waitForTimeout(1100);
    const pool1 = await p.evaluate(() => window.__SNAP().c[0][3] + window.__SNAP().c[0][4] + window.__SNAP().c[0][5]);
    assert(pool1 <= pool0 + 0.01, 'Death Match stops unit production (' + pool0 + ' -> ' + pool1 + ')');
    await p.screenshot({ path: '_p10_deathmatch.png' });

    assert(errs.length === 0, 'zero JS errors (' + errs.slice(0, 2).join(' | ') + ')');
    await b.close();
  } finally { srv.kill(); }
  process.exit(failed ? 1 : 0);
})();
