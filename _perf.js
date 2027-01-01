/* 幀率壓力測試：0 / 200 / 500 隻兵下嘅平均幀時間 */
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
  const srv = spawn('node', ['server.js'], { env: Object.assign({}, process.env, { PORT: '8796' }), stdio: 'ignore' });
  try {
    await waitPort('http://localhost:8796/');
    const browser = await chromium.launch({ channel: 'chrome', headless: true });
    const page = await browser.newPage({ viewport: { width: 420, height: 820 } });
    const errs = [];
    page.on('pageerror', e => errs.push(String(e)));
    await page.goto('http://localhost:8796/?warm=1');
    await page.waitForTimeout(600);

    async function sample(label, add){
      if (add) await page.evaluate(n => { for (let i = 0; i < n; i++) window.__CMD({ c: 'spawn', k: 'sword' }); }, add);
      await page.waitForTimeout(400);
      const r = await page.evaluate(() => new Promise(res => {
        const ts = [];
        let last = performance.now();
        function f(now){
          ts.push(now - last); last = now;
          if (ts.length < 60) requestAnimationFrame(f);
          else {
            const s = ts.slice(10).sort((a, b) => a - b);
            res({ units: window.__G().units, avg: +(s.reduce((a, b) => a + b, 0) / s.length).toFixed(1),
                  p95: +s[Math.floor(s.length * 0.95)].toFixed(1), max: +s[s.length - 1].toFixed(1) });
          }
        }
        requestAnimationFrame(f);
      }));
      console.log(label, JSON.stringify(r));
    }

    await sample('0 units  ', 0);
    await sample('200 units', 200);
    await sample('500 units', 300);
    console.log('errors:', errs.length ? errs.join(' | ') : 'none');
    await browser.close();
  } finally { srv.kill(); }
})().catch(e => { console.log('FAIL', e); process.exit(1); });
