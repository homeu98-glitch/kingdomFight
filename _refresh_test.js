/* 測試：重新整理掣（主選單＋頂欄）同新版本自動偵測提示橫額 */
const { chromium } = require('playwright-core');
const http = require('http');
const fs = require('fs');
const path = require('path');

(async () => {
  const html = fs.readFileSync(path.join(__dirname, 'index.html'), 'utf8');
  const htmlNew = html.replace(/(<meta name="kfd-build" content=")[^"]+(")/, function(_, a, b){ return a + '99999999999999' + b; });
  const mIdx = htmlNew.indexOf('99999999999999');
  console.log('simulated new build injected at index:', mIdx > 0);

  let normalReqs = 0;
  const srv = http.createServer((req, res) => {
    if (req.url.indexOf('_verchk=') >= 0) {
      res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store' });
      res.end(htmlNew);
      return;
    }
    normalReqs++;
    res.writeHead(200, { 'Content-Type': 'text/html; charset=utf-8', 'Cache-Control': 'no-store' });
    res.end(html);
  });
  await new Promise(r => srv.listen(8797, '0.0.0.0', r));

  try {
    const browser = await chromium.launch({ channel: 'chrome', headless: true });
    const p = await browser.newPage({ viewport: { width: 360, height: 780 } });
    const errs = [];
    p.on('pageerror', e => errs.push(e.message));

    await p.goto('http://localhost:8797/');
    const ui0 = await p.evaluate(() => {
      const h = document.querySelector('header');
      const rb = document.getElementById('refreshBtn').getBoundingClientRect();
      const sb = document.getElementById('startRefreshBtn').getBoundingClientRect();
      return {
        build: window.__MYBUILD,
        headerScroll: h.scrollWidth, headerClient: h.clientWidth,
        refreshBtnRect: { right: Math.round(rb.right), w: Math.round(rb.width) },
        startRefreshH: Math.round(sb.height),
        bannerHidden: document.getElementById('verBanner').classList.contains('hide')
      };
    });
    console.log('initial UI (360px narrow phone):', JSON.stringify(ui0));
    if (!ui0.build || ui0.build === '__BUILD_ID__') throw new Error('build id not injected');
    if (ui0.headerScroll > ui0.headerClient + 2) throw new Error('header overflow at 360px');
    if (ui0.refreshBtnRect.right > 360 || !ui0.bannerHidden || ui0.startRefreshH < 38) throw new Error('button layout bad');

    // 1. 撳主選單「🔄 重新整理」→ 頁面 reload 兼帶 _r 參數
    await p.click('#startRefreshBtn');
    await p.waitForFunction(() => location.href.indexOf('_r=') >= 0 && !!window.__MYBUILD, null, { timeout: 15000 });
    console.log('after startRefreshBtn click URL:', p.url().slice(-55));

    // 2. 檢查新版本 → 應彈出綠色橫額 + 🔄 掣發光
    await p.evaluate(() => window.__CHKVER());
    await p.waitForFunction(() => !document.getElementById('verBanner').classList.contains('hide'), null, { timeout: 8000 });
    const glow = await p.evaluate(() => ({
      bannerTxt: document.getElementById('verBanner').textContent.trim(),
      bannerBottom: Math.round(document.getElementById('verBanner').getBoundingClientRect().bottom),
      refreshGlow: document.getElementById('refreshBtn').classList.contains('newVer') || document.getElementById('refreshBtn').classList.contains('newVer') || document.getElementById('refreshBtn').className.includes('newVer')
    }));
    console.log('new version banner shown:', JSON.stringify(glow));
    await p.screenshot({ path: '_ver_banner.png' });

    // 3. 撳橫額本身 → 應重新整理頁面（橫額 reset 隱藏，直至下次再檢查到）
    await p.click('#verBanner');
    await p.waitForFunction(() => location.href.indexOf('_r=') >= 0 && document.getElementById('verBanner').classList.contains('hide') && typeof window.__CHKVER === 'function', null, { timeout: 15000 });
    // 確保重新載入完成後仍能正常入遊戲
    await p.click('#ready');
    await p.waitForFunction(() => window.__G().phase === 'play', null, { timeout: 15000 });

    console.log('errs:', errs.length ? errs : 'none');
    await browser.close();
    if (errs.length) process.exit(1);
  } finally {
    srv.close();
  }
})();
