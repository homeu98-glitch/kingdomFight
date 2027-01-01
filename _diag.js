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
  // 自動出兵：等 6 秒睇下有冇自己喺城外生成
  await page.waitForTimeout(6000);
  console.log('auto units:', JSON.stringify(await page.evaluate(() => window.__FACTIONS())), 'hud:', await page.evaluate(() => document.getElementById('myTroops').textContent));
  // 撳底部劍士卡買升級（金幣 200）
  await page.evaluate(() => window.__GOLD(0, 200));
  const cards = await page.$$('.card');
  for (let i = 0; i < 3; i++){
    const bb = await cards[0].boundingBox();
    await page.mouse.move(bb.x + bb.width / 2, bb.y + bb.height / 2);
    await page.mouse.down(); await page.waitForTimeout(70); await page.mouse.up();
    await page.waitForTimeout(450);
  }
  const up = await page.evaluate(() => window.__UPG(0, 'sword'));
  const cardTxt = await page.evaluate(() => [...document.querySelectorAll('.card')].map(b => b.querySelector('.ct').textContent + '/' + b.querySelector('.price').textContent).join(' | '));
  console.log('after 3 buys:', JSON.stringify(up), 'cards:', cardTxt);
  await page.waitForTimeout(1200);
  await page.screenshot({ path: '_shot_spawn.png' });
  console.log('errors:', errs.length ? errs.join('\n') : 'none');
  await browser.close();
})().catch(e => { console.log('FAIL', e); process.exit(1); });
