const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8799'}),stdio:'ignore'});
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  try{
    await waitPort('http://localhost:8799/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const p = await b.newPage({viewport:{width:390,height:844}});
    const errs=[];
    p.on('pageerror',e=>errs.push((e.stack||String(e)).split('\n').slice(0,4).join(' | ')));
    await p.goto('http://localhost:8799/?n=6');
    await p.evaluate(()=>{ localStorage.setItem('kfd_sbOff','1'); localStorage.setItem('kfd_name','測試王'); });
    await p.reload(); await p.waitForTimeout(900);
    await p.click('#ready');
    await p.waitForFunction(()=>window.__G && window.__G().phase === 'play', null, {timeout:10000});
    await p.evaluate(()=>window.__GOLD(0, 300));

    // 1) Drag range circle visible
    const bb = await p.locator('#spellHand .scard').nth(0).boundingBox();
    await p.mouse.move(bb.x+bb.width/2, bb.y+bb.height/2);
    await p.mouse.down();
    await p.mouse.move(220, 470, {steps: 12});
    await p.waitForTimeout(150);
    const cd = await p.evaluate(()=>window.__CARDDBG());
    assert(cd.active && cd.vis, 'card range circle group visible while dragging (' + JSON.stringify(cd) + ')');
    await p.screenshot({path:'_p4_drag_ring.png'});
    await p.mouse.up();
    await p.waitForTimeout(400);

    // 2) Coins drop on kill & picked up by walking over; cross-faction pickup
    await p.evaluate(()=>{ window.__SPAWNF(1, 'sword', 6, -10, -8); });
    await p.waitForTimeout(200);
    const goldBeforeKill = +(await p.locator('#goldTxt').textContent());
    const hurt = await p.evaluate(()=>window.__HURT(1, 5));
    await p.waitForTimeout(100);
    const coinsAfterKill = await p.evaluate(()=>window.__COINS());
    const goldImmediate = +(await p.locator('#goldTxt').textContent());
    assert(hurt === 5 && coinsAfterKill.length >= 4, 'killing ' + hurt + ' soldiers dropped ' + coinsAfterKill.length + ' ground coins');
    assert(goldImmediate === goldBeforeKill, 'gold NOT credited instantly (stays ' + goldImmediate + ', ground coins must be picked up)');

    // Isolated coin A: slot 0 picks up; isolated coin B: slot 1 (another player/AI) also can pick it up!
    const spawnCoinAndSquad = function(fac){
      return p.evaluate((f)=>{
        const u = window.__SNAP().u.split(';').filter(Boolean).map(s=>{ const a=s.split(','); return {x:a[3]/10, z:a[4]/10}; });
        let gx = 0, gz = 0;
        outer: for (let r = 3; r <= 16; r += 3){
          for (let a = 0; a < 6.28; a += 0.4){
            const x = Math.cos(a)*r, z = Math.sin(a)*r;
            let minD = 99;
            for (const e of u) minD = Math.min(minD, Math.hypot(e.x-x, e.z-z));
            if (minD > 5.5){ gx = x; gz = z; break outer; }
          }
        }
        window.__DROPTEST(gx, gz);
        const cs = window.__COINS();
        const c = cs[cs.length-1];
        window.__SPAWNF(f, 'sword', 8, c.x, c.z); // squad placed exactly on coin before it lands
        return { id: c.id };
      }, fac);
    };
    const gd0Before = await p.evaluate(()=>window.__SNAP().gd[0]);
    const ca = await spawnCoinAndSquad(0);
    await p.waitForTimeout(1100);
    const stillA = await p.evaluate((id)=>window.__COINS().some(c=>c.id===id), ca.id);
    const gd0After = await p.evaluate(()=>window.__SNAP().gd[0]);
    assert(!stillA && gd0After >= gd0Before + 5, 'slot 0 soldier walked over ground coin & collected +5 gold (' + gd0Before + '->' + gd0After + ')');

    const gd1Before = await p.evaluate(()=>window.__SNAP().gd[1]);
    const cb = await spawnCoinAndSquad(1);
    await p.waitForTimeout(1100);
    const stillB = await p.evaluate((id)=>window.__COINS().some(c=>c.id===id), cb.id);
    const gd1After = await p.evaluate(()=>window.__SNAP().gd[1]);
    assert(!stillB && gd1After > gd1Before, 'other faction (slot 1) can ALSO pick up coins off ground (' + gd1Before + '->' + gd1After + ')');

    // 3) Neutral city capture bursts 5 coins instead of instant gold
    const neutId = await p.evaluate(()=>{ const s = window.__SNAP(); const r = s.c.find(x => x[1] === -1); return r ? r[0] : null; });
    const gBeforeCap = +(await p.locator('#goldTxt').textContent());
    const cBeforeCap = (await p.evaluate(()=>window.__COINS())).length;
    await p.evaluate((id)=>window.__CAP(id, 0), neutId);
    await p.waitForTimeout(120);
    const cAfterCap = await p.evaluate(()=>window.__COINS().length);
    const gAfterCap = +(await p.locator('#goldTxt').textContent());
    assert(cAfterCap - cBeforeCap === 5, 'neutral city capture burst exactly 5 ground coins (diff ' + (cAfterCap - cBeforeCap) + ')');
    console.log('  gold around capture: ' + gBeforeCap + ' -> ' + gAfterCap + ' (can increase slightly from nearby pickup, not +10 instant)');

    // 4) Super ult: button shows for holder, cast sFreeze clears, sInk never covers caster offline
    await p.evaluate(()=>window.__SUPER(0, 'sFreeze'));
    await p.waitForTimeout(250);
    assert(await p.locator('#superUltBtn').isVisible(), 'super ult button visible when holder granted sFreeze');
    await p.screenshot({path:'_p5_sult_btn.png'});
    await p.click('#superUltBtn');
    await p.waitForTimeout(350);
    const s1 = await p.evaluate(()=>window.__SUPER());
    assert(s1.slot === -1 && !(await p.locator('#superUltBtn').isVisible()), 'super ult fired & button hidden');
    await p.evaluate(()=>window.__SUPER(0, 'sInk'));
    await p.waitForTimeout(150);
    await p.click('#superUltBtn');
    await p.waitForTimeout(500);
    const inkDisp = await p.evaluate(()=>getComputedStyle(document.getElementById('inkOverlay')).display);
    assert(inkDisp === 'none', 'ink overlay NEVER covers caster (offline own screen display=' + inkDisp + ')');

    // 5) Five weird events live
    await p.evaluate(()=>{ window.__SPAWNF(1, 'sword', 10, 0, 0); window.__SPAWNF(2, 'arch', 8, 2, 1); window.__CAMTO(0, 0, 0.95); });
    await p.evaluate(()=>window.__WEIRD('ufo'));
    await p.waitForTimeout(3600);
    const wUfo = await p.evaluate(()=>window.__WEIRD());
    assert(wUfo.ufos === 2 && wUfo.abducted > 0, 'UFO event spawned 2 saucers and beamed up ' + wUfo.abducted + ' soldiers');
    await p.screenshot({path:'_p5_ufo.png'});
    await p.waitForTimeout(6000);
    const wUfoEnd = await p.evaluate(()=>window.__WEIRD());
    assert(wUfoEnd.returned >= 3, 'UFO-abducted soldiers beamed back down onto map (returned=' + wUfoEnd.returned + ', currently in UFO=' + wUfoEnd.abducted + ')');

    await p.evaluate(()=>window.__WEIRD('zombie'));
    await p.waitForTimeout(400);
    const wZb0 = await p.evaluate(()=>window.__WEIRD());
    assert(wZb0.zombies === 16, 'zombie event spawned 16 zombies');
    await p.waitForTimeout(2500);
    await p.screenshot({path:'_p5_zombie.png'});

    await p.evaluate(()=>{ window.__WEIRD('tornado'); for(let k=0;k<8;k++){ const a=k*0.785; window.__SPAWNF(1+(k%3),'sword',6,Math.cos(a)*10,Math.sin(a)*10); } });
    let wTor = null;
    for (let k = 0; k < 8; k++){
      await p.waitForTimeout(500);
      wTor = await p.evaluate(()=>window.__WEIRD());
      if (wTor.swirled > 0) break;
    }
    assert(wTor.tornadoes === 2 && wTor.swirled > 0, 'tornado event spinning ' + wTor.swirled + ' soldiers in air');
    await p.screenshot({path:'_p5_tornado.png'});

    await p.evaluate(()=>window.__WEIRD('chicken'));
    await p.waitForTimeout(3200);
    const wCk = await p.evaluate(()=>window.__WEIRD());
    assert(wCk.chickens === 3, '3 giant yellow chickens stampeding');
    await p.screenshot({path:'_p5_chicken.png'});

    await p.evaluate(()=>window.__WEIRD('meteor'));
    await p.waitForTimeout(1300);
    const wMet = await p.evaluate(()=>window.__WEIRD());
    assert(wMet.meteors > 0, 'meteor shower warning rings active (' + wMet.meteors + ')');
    await p.screenshot({path:'_p5_meteor.png'});
    await p.waitForTimeout(4200);

    assert(errs.length === 0, 'zero page errors across coins/ult/5 weird events: ' + errs.join(' || '));

    // 6) End game: time compare kills + winner detail + crown + confetti
    await p.evaluate(()=>{ window.__SETKILLS(0, 66); window.__SETKILLS(1, 41); window.__SETKILLS(2, 25); window.__END('time', -1); });
    await p.waitForTimeout(700);
    const endInfo = await p.evaluate(()=>({
      tag: document.getElementById('ovTag').textContent,
      title: document.getElementById('ovTitle').textContent,
      why: document.getElementById('ovWhy').textContent,
      wb: document.getElementById('ovWinnerBox').textContent,
      wbVis: !document.getElementById('ovWinnerBox').classList.contains('hide'),
      crownVis: !document.getElementById('ovCrown').classList.contains('hide'),
      confetti: document.querySelectorAll('#confettiLayer .cf').length,
      topRank: document.querySelector('#ovRank .rk').textContent
    }));
    assert(endInfo.tag.indexOf('比殺敵') >= 0 && endInfo.title.indexOf('贏') >= 0 && endInfo.wb.indexOf('66') >= 0, 'time-over compares kills, winner box shows kills: ' + JSON.stringify(endInfo));
    assert(endInfo.crownVis && endInfo.confetti > 30, 'victory crown + confetti rain active (' + endInfo.confetti + ' ribbons)');
    await p.screenshot({path:'_p4_end.png'});

    assert(errs.length === 0, 'final zero page errors: ' + errs.join(' || '));
    await b.close();
  } finally { srv.kill(); }
  process.exit(failed ? 1 : 0);
})().catch(e=>{ console.error(e); process.exit(1); });
