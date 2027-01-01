const { chromium } = require('playwright-core');
(async () => {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  const page = await browser.newPage({ viewport: { width: 420, height: 820 } });
  const errs = [];
  page.on('pageerror', e => errs.push('PAGEERROR: ' + String(e).slice(0, 500)));
  await page.goto('file:///C:/Users/Administrator/WorkBuddy/2027-01-01-00-36-50/prototype/index.html');
  await page.waitForTimeout(2000);
  await page.click('#ready');
  await page.waitForTimeout(1500);
  await page.screenshot({ path: '_shot_start.png' });
  // 連續出兵：撳劍士卡 x3
  const cards = await page.$$('.card');
  for (let i = 0; i < 3; i++){ if (cards[0]) await cards[0].click(); await page.waitForTimeout(1200); }
  await page.waitForTimeout(3000);
  await page.screenshot({ path: '_shot_spawn.png' });
  console.log('errors:', errs.length ? errs.join('\n') : 'none');
  await browser.close();
})().catch(e => { console.log('FAIL', e); process.exit(1); });
