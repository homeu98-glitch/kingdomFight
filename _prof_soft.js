/* 真 GPU 瀏覽器性能剖析：分段耗時 + draw calls + DPR */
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
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8797' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8797/');
    const browser = await chromium.launch({ channel: 'chrome', headless: true, args: ['--disable-gpu','--disable-background-timer-throttling','--disable-renderer-backgrounding'] });
    const ctx = await browser.newContext({ viewport: { width: 390, height: 844 },
      deviceScaleFactor: 3, isMobile: true, hasTouch: true,
      userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1' });
    const page = await ctx.newPage();
    const cdp = await ctx.newCDPSession(page);
    await cdp.send('Emulation.setCPUThrottlingRate', { rate: 6 });
    const errs = [];
    page.on('pageerror', e => errs.push(String(e)));
    await page.goto('http://localhost:8797/?warm=1');
    await page.waitForTimeout(800);

    async function sample(label, add){
      if (add) await page.evaluate(n => { for (let i = 0; i < n; i++) window.__CMD({ c: 'spawn', k: 'sword' }); }, add);
      await page.waitForTimeout(1200);
      const r = await page.evaluate(() => window.__PERF());
      console.log(label, JSON.stringify(r));
    }
    await sample('0 units   ', 0);
    await sample('70 units  ', 70);
    await sample('300 units ', 230);
    console.log('errors:', errs.length ? errs.join(' | ') : 'none');
    await browser.close();
  } finally { srv.kill(); }
})().catch(e => { console.log('FAIL', e); process.exit(1); });
