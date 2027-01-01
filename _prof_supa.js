/* 真 Supabase 雙端 + 手機 DPR3 性能剖析 */
const { chromium } = require('playwright-core');
const { spawn } = require('child_process');
const http = require('http');

function waitPort(url, tries){
  return new Promise(function(res, rej){
    let n = 0;
    (function ping(){
      http.get(url, function(r){ res(); }).on('error', function(){
        if (++n > (tries || 40)) rej(new Error('server not up')); else setTimeout(ping, 250);
      });
    })();
  });
}

(async () => {
  const room = 'PRF' + String(Math.floor(Math.random() * 900 + 100));
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8798' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8798/');
    const browser = await chromium.launch({ channel: 'chrome', headless: false,
      args: ['--disable-background-timer-throttling', '--disable-renderer-backgrounding'] });
    const ctxOpts = { viewport: { width: 390, height: 844 }, deviceScaleFactor: 3, isMobile: true, hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1' };
    const A = await (await browser.newContext(ctxOpts)).newPage();
    const B = await (await browser.newContext(ctxOpts)).newPage();
    const errA = [], errB = [];
    A.on('pageerror', e => errA.push(String(e).slice(0, 160)));
    B.on('pageerror', e => errB.push(String(e).slice(0, 160)));

    await A.goto('http://localhost:8798/?room=' + room);
    await B.goto('http://localhost:8798/?room=' + room);
    await A.waitForTimeout(600); await B.waitForTimeout(600);
    await A.fill('#nameIn', 'HostA'); await A.click('#netJoin');
    await A.waitForTimeout(600);
    await B.fill('#nameIn', 'GuestB'); await B.click('#netJoin');
    for (let i = 0; i < 25; i++){
      if (await A.evaluate(() => window.__G().phase === 'play')) break;
      await A.waitForTimeout(1000);
    }
    console.log('phase:', await A.evaluate(() => window.__G().phase), await B.evaluate(() => window.__G().phase));

    // 兩端出兵（模擬按住連發 40 隻）
    await A.evaluate(() => { for (let i = 0; i < 40; i++) window.__NETCMD({ c: 'spawn', k: 'sword' }); });
    await B.evaluate(() => { for (let i = 0; i < 40; i++) window.__NETCMD({ c: 'spawn', k: 'arch' }); });
    await A.waitForTimeout(2500);
    console.log('A perf:', JSON.stringify(await A.evaluate(() => window.__PERF())));
    console.log('B perf:', JSON.stringify(await B.evaluate(() => window.__PERF())));
    console.log('A net:', JSON.stringify(await A.evaluate(() => window.__NET())));
    console.log('B net:', JSON.stringify(await B.evaluate(() => window.__NET())));

    // 量 5 秒實際 rAF 間隔（兩端同時）
    const raf = await Promise.all([A.evaluate(() => new Promise(res => {
      const ts = []; let last = performance.now();
      function f(now){ ts.push(now - last); last = now; if (ts.length < 150) requestAnimationFrame(f);
        else { const s = ts.slice(10); res({ avg: +(s.reduce((a,b)=>a+b,0)/s.length).toFixed(1), max: +Math.max(...s).toFixed(1) }); } }
      requestAnimationFrame(f);
    })), B.evaluate(() => new Promise(res => {
      const ts = []; let last = performance.now();
      function f(now){ ts.push(now - last); last = now; if (ts.length < 150) requestAnimationFrame(f);
        else { const s = ts.slice(10); res({ avg: +(s.reduce((a,b)=>a+b,0)/s.length).toFixed(1), max: +Math.max(...s).toFixed(1) }); } }
      requestAnimationFrame(f);
    }))]);
    console.log('rAF A:', JSON.stringify(raf[0]), ' B:', JSON.stringify(raf[1]));
    console.log('errs:', errA.length, errB.length, errA.concat(errB).slice(0, 3).join(' | '));
    await browser.close();
  } finally { srv.kill(); }
})().catch(e => { console.log('FAIL', e); process.exit(1); });
