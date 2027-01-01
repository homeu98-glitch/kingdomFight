const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url){ return new Promise((res)=>{ (function ping(){ http.get(url,r=>res()).on('error',()=>setTimeout(ping,200)); })(); }); }
(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8822'}),stdio:'ignore'});
  let failed = false;
  const assert = (c,m)=>{ console.log((c?'PASS ':'FAIL ')+m); if(!c) failed=true; };
  try{
    await waitPort('http://localhost:8822/');
    const b = await chromium.launch({channel:'chrome', headless:true});
    const p = await b.newPage({viewport:{width:390,height:844}});
    const errs=[]; p.on('pageerror',e=>errs.push(e.message));
    await p.goto('http://localhost:8822/?p=6');
    await p.evaluate(()=>localStorage.setItem('kfd_sbOff','1'));
    await p.reload(); await p.waitForTimeout(700);
    await p.click('#ready');
    await p.waitForFunction(()=>window.__G() && window.__G().phase==='play', null, {timeout:10000});
    await p.evaluate(()=>window.__GOLD(0, 0));
    await p.waitForTimeout(300);
    const st0 = await p.evaluate(()=>({
      cards: [...document.querySelectorAll('#spellHand .scard')].map(x=>({dis:x.classList.contains('dis'), f:getComputedStyle(x).filter})),
      towerOff: document.getElementById('skTower').classList.contains('off'),
      towerF: getComputedStyle(document.getElementById('skTower')).filter,
      splitDis: document.getElementById('bSplit').classList.contains('dis')
    }));
    assert(st0.cards.length===4 && st0.cards.every(c=>c.dis && c.f.indexOf('grayscale(1)')>=0), 'gold=0 -> all 4 hand cards fully grayscale');
    assert(st0.towerOff && st0.towerF.indexOf('grayscale(1)')>=0, 'gold=0 -> tower button off & grayscale');
    assert(st0.splitDis, 'no squad selected -> split button greyed');
    await p.click('#skUpg'); await p.waitForTimeout(250);
    const upg0 = await p.evaluate(()=>[...document.querySelectorAll('#upgCards .card[data-t]')].map(x=>({dis:x.classList.contains('dis'), f:getComputedStyle(x).filter})));
    assert(upg0.every(u=>u.dis && u.f.indexOf('grayscale(1)')>=0), 'gold=0 -> all upgrade cards greyed');
    await p.click('#upgClose');
    await p.screenshot({path:'_greyout_no_gold.png'});
    await p.evaluate(()=>window.__GOLD(0, 200));
    await p.waitForTimeout(300);
    const st1 = await p.evaluate(()=>({
      cards: [...document.querySelectorAll('#spellHand .scard')].map(x=>x.classList.contains('dis')),
      towerOff: document.getElementById('skTower').classList.contains('off')
    }));
    assert(st1.cards.every(d=>!d) && !st1.towerOff, 'gold=200 -> hand cards & tower button restored to full colour');
    await p.locator('#spellHand .scard').nth(0).click();
    await p.waitForTimeout(100);
    const scr = await p.evaluate(()=>window.__W2S(0, 0));
    await p.mouse.click(scr.x, scr.y);
    await p.waitForTimeout(250);
    const stCd = await p.evaluate(()=>[...document.querySelectorAll('#spellHand .scard')].map(x=>({cd:x.classList.contains('onCd'), dis:x.classList.contains('dis'), mask:x.querySelector('.cdMask').textContent})));
    assert(stCd.every(c=>c.cd && c.dis && parseFloat(c.mask)>0), 'during spell cooldown -> all cards grey with countdown overlay ('+JSON.stringify(stCd[0])+')');
    assert(errs.length===0, 'zero JS errors ('+errs.join('|')+')');
    await b.close();
  } finally { srv.kill(); }
  process.exit(failed?1:0);
})();
