const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');
function waitPort(url, tries){ return new Promise((res,rej)=>{ let n=0; (function ping(){ http.get(url,r=>res()).on('error',()=>{ if(++n>(tries||40)) rej(new Error('no server')); else setTimeout(ping,250); }); })(); }); }
(async()=>{
  const srv = spawn('node',['server.js'],{env:Object.assign({},process.env,{PORT:'8798'}),stdio:'ignore'});
  try{
    await waitPort('http://localhost:8798/');
    const b = await chromium.launch({channel:'chrome',headless:true});
    const p = await b.newPage({viewport:{width:420,height:820}});
    const errs=[]; p.on('pageerror',e=>errs.push(String(e).slice(0,200)));
    await p.goto('http://localhost:8798/');
    await p.waitForTimeout(1000);
    await p.click('#ready');
    await p.waitForTimeout(4200);
    await p.evaluate(()=>{ for(let i=0;i<18;i++) window.__CMD({c:'spawn',k:'sword'}); window.__GOLD(0,250); });
    await p.waitForTimeout(400);
    await p.click('#goldBtn');
    await p.waitForTimeout(300);
    await p.screenshot({path:'_ui_shop.png'});
    const ok = await p.evaluate(()=>window.__CMD({c:'buy',k:'sword',s:'atk'}));
    console.log('buy atk:',ok,'gold:',await p.evaluate(()=>document.getElementById("goldTxt").textContent),'lv:',await p.evaluate(()=>window.__UPG(0,"sword").atk));
    await p.click('#shopClose');
    await p.click('#skMagic');
    await p.waitForTimeout(250);
    await p.screenshot({path:'_ui_menu.png'});
    const menuVisible = await p.evaluate(()=>!document.getElementById('magicMenu').classList.contains('hide'));
    console.log('menuVisible:',menuVisible,'errs:',errs.length?errs.join('|'):'none');
    await b.close();
  } finally { srv.kill(); }
})().catch(e=>{console.log('FAIL',e);process.exit(1);});
