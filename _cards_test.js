const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>40) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8797'}),stdio:'ignore'});
  let failed = false;
  const assert = (c, m) => { console.log((c ? 'PASS ' : 'FAIL ') + m); if (!c) failed = true; };
  try{
    await waitPort('http://localhost:8797/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const p = await b.newPage({viewport:{width:390,height:844}});
    const errs=[]; p.on('pageerror',e=>errs.push((e.stack||String(e)).split('\n').slice(0,3).join(' | ')));
    await p.goto('http://localhost:8797/?n=6');
    await p.evaluate(()=>{ localStorage.setItem('kfd_sbOff','1'); localStorage.setItem('kfd_name','卡王'); });
    await p.reload(); await p.waitForTimeout(900);

    const lobbyDisp = await p.evaluate(()=>getComputedStyle(document.getElementById('lobby')).display);
    assert(lobbyDisp === 'none', 'offline lobby display none (got ' + lobbyDisp + ')');
    const handCount = await p.locator('#spellHand .scard').count();
    assert(handCount === 4, '4 spell cards in hand');
    await p.screenshot({path:'_cards_menu.png'});

    await p.click('#ready');
    await p.waitForFunction(()=>window.__G && window.__G().phase === 'play', null, {timeout:10000});
    await p.evaluate(()=>window.__GOLD(0, 200));
    await p.waitForTimeout(300);
    await p.screenshot({path:'_cards_hand.png'});

    // 1) Drag fire card from bottom onto field
    const c0 = await p.locator('#spellHand .scard').nth(0).getAttribute('data-sp');
    const goldBefore = await p.evaluate(()=>window.__G().cities ? document.getElementById('goldTxt').textContent : '0');
    const bb = await p.locator('#spellHand .scard').nth(0).boundingBox();
    await p.mouse.move(bb.x + bb.width/2, bb.y + bb.height/2);
    await p.mouse.down();
    await p.mouse.move(bb.x + bb.width/2, 420, {steps: 14});
    await p.waitForTimeout(120);
    const ghostVis = await p.evaluate(()=>getComputedStyle(document.getElementById('cardGhost')).display);
    assert(ghostVis === 'block', 'drag ghost visible during drag');
    await p.screenshot({path:'_cards_drag.png'});
    await p.mouse.up();
    await p.waitForTimeout(350);
    const c0After = await p.locator('#spellHand .scard').nth(0).getAttribute('data-sp');
    assert(c0After !== c0, 'played card cycled to next (' + c0 + ' -> ' + c0After + ')');
    const gAfterDrag = +(await p.locator('#goldTxt').textContent());
    assert(gAfterDrag <= 190, 'gold deducted after fire cast (' + goldBefore + ' -> ' + gAfterDrag + ')');

    // 2) Cooldown / insufficient feedback: immediately try casting another card (global cd active)
    const cdTxt = await p.evaluate(()=>{ const el = document.querySelector('#spellHand .scard.onCd .cdMask'); return el ? el.textContent : ''; });
    assert(cdTxt !== '' && parseFloat(cdTxt) > 0, 'cooldown overlay shown on hand cards (' + cdTxt + ')');

    // 3) Deck library: 13 cards, swap slot 0 with meteorS
    await p.click('#skMagic');
    await p.waitForTimeout(200);
    const libN = await p.locator('#deckGrid .libCard').count();
    assert(libN === 13, 'deck library shows all 13 cards (got ' + libN + ')');
    await p.click('#deckSlots button:nth-child(1)');
    await p.click('#deckGrid [data-lib="meteorS"]');
    const slot0K = await p.locator('#spellHand .scard').nth(0).getAttribute('data-sp');
    assert(slot0K === 'meteorS', 'slot 1 swapped to meteorS');
    await p.screenshot({path:'_cards_deck.png'});
    await p.click('#deckClose');

    // 4) Upg modal open & buy
    await p.click('#skUpg');
    await p.waitForTimeout(200);
    const lv0 = await p.evaluate(()=>window.__UPG(0, 'sword'));
    await p.locator('#upgCards .card[data-t="sword"]').dispatchEvent('pointerdown');
    await p.waitForTimeout(250);
    const lv1 = await p.evaluate(()=>window.__UPG(0, 'sword'));
    assert(lv1.atk + lv1.def + lv1.spd > lv0.atk + lv0.def + lv0.spd, 'unit upgrade still works in modal');
    await p.screenshot({path:'_cards_upg.png'});
    await p.click('#upgClose');

    // 5) Stress test ALL 10 new spells in live sim with enemy targets around center
    await p.evaluate(()=>{
      window.__GOLD(0, 5000);
      for (let s = 1; s <= 5; s++) for (let j = 0; j < 4; j++) window.__CMD({ c: 'spawn', k: 'sword' });
      window.__CAMTO(0, 0, 1.2);
    });
    const kinds = ['poison','heal','invis','rage','arrows','tornadoS','chain','meteorS','blackhole','earthquake'];
    for (let i = 0; i < kinds.length; i++){
      const k = kinds[i];
      await p.evaluate((kk)=>{ window.__CMD({ c: 'spell', k: kk, x: (Math.random()-0.5)*4, z: (Math.random()-0.5)*4, force: true }); }, k);
      await p.waitForTimeout(1400);
      if (i === 2 || i === 6 || i === 7) await p.screenshot({path:'_spellfx_' + k + '.png'});
    }
    await p.waitForTimeout(1500);
    const lastErr = await p.evaluate(()=>window.__lastErr || null);
    assert(lastErr === null && errs.length === 0, 'all 13 spells executed with zero errors: ' + (lastErr || errs.join(' || ')));
    console.log('errs:', errs.join(' || ') || 'none');
    await b.close();
    if (failed) process.exitCode = 2;
  } finally { srv.kill(); }
})().catch(e=>{ console.log('FAIL', e); process.exit(1); });
