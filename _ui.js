const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url, tries){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>(tries||40)) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8798'}),stdio:'ignore'});
  try{
    await waitPort('http://localhost:8798/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const p = await b.newPage({viewport:{width:390,height:844}});
    const errs=[]; p.on('pageerror',e=>errs.push(String(e).slice(0,200)));
    await p.goto('http://localhost:8798/?n=6');
    await p.evaluate(()=>{ localStorage.setItem('kfd_sbOff','1'); });
    await p.reload(); await p.waitForTimeout(600);
    await p.click('#ready');
    await p.waitForTimeout(4300);
    await p.evaluate(()=>window.__GOLD(0,250));
    await p.waitForTimeout(300);
    const card = p.locator('.card').nth(0), bb = await card.boundingBox();
    await p.mouse.move(bb.x+bb.width/2, bb.y+bb.height/2); await p.mouse.down(); await p.waitForTimeout(60); await p.mouse.up();
    await p.waitForTimeout(250);
    const ok = await p.evaluate(()=>window.__UPG(0,'sword').atk) >= 2;
    await p.click('#skMagic');
    await p.waitForTimeout(250);
    await p.screenshot({path:'_ui_menu.png'});
    console.log('bottom card buy ok:', ok, '| goldBadge:', await p.evaluate(()=>document.getElementById('goldTxt').textContent), 'menuVisible:', await p.evaluate(()=>!document.getElementById('magicMenu').classList.contains('hide')), 'errs:', errs.length?errs.join('|'):'none');
    await b.close();
  } finally { srv.kill(); }
})().catch(e=>{console.log('FAIL',e);process.exit(1);});
