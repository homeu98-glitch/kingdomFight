<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover">
<meta name="kfd-build" content="__BUILD_ID__">
<script async src="https://cdn.jsdelivr.net/npm/@tencent-ai/workbuddy-analytics@latest/lib/analytics.global.js"></script>
<title>王國大亂鬥 3D · 排兵陣型＋多人同步 v13</title>
<style>
  :root{ --pink:#ff4d8d; --gold:#ffd166; --ink:#ffffff; --muted:#b8c6e0; --dark:#141a26; }
  *{box-sizing:border-box;-webkit-tap-highlight-color:transparent}
  html,body{margin:0;height:100%}
  body{
    background:#cfe0ea;display:flex;align-items:center;justify-content:center;
    font-family:-apple-system,BlinkMacSystemFont,"PingFang TC","Microsoft JhengHei","Noto Sans TC",sans-serif;
    color:var(--ink);overflow:hidden;
  }
  #phone{
    position:relative;width:min(394px,100vw);height:min(844px,100vh);max-height:100vh;background:#0b1120;border-radius:30px;
    overflow:hidden;overflow:clip; /* clip：唔俾 scrollIntoView 把版面捲走（小屏按開始掣會位移） */
    display:flex;flex-direction:column;flex:none;
    box-shadow:0 30px 70px rgba(20,30,60,.35),0 0 0 8px #0b1120,0 0 0 9px #2a3550;
  }
  @media (max-width:440px){
    body{background:#0b1120}
    #phone{width:100vw;height:100dvh;max-height:none;border-radius:0;box-shadow:none}
  }

  /* ===== 頂欄（Clash Royale 木石金邊風） ===== */
  header{
    display:flex;align-items:center;gap:3px;padding:5px 5px;min-height:44px;flex:none;
    background:linear-gradient(180deg,#4a3627,#241a15);border-bottom:3px solid #120c09;
    box-shadow:inset 0 1px 0 rgba(255,216,130,.35);z-index:3;
  }
  .ttl{
    font-size:clamp(11px,3.3vw,14px);font-weight:900;letter-spacing:.2px;color:#ffde7a;
    -webkit-text-stroke:2px #2a1406;paint-order:stroke fill;text-shadow:0 2px 0 #2a1406;white-space:nowrap;flex:none;
  }
  .hud-mid{flex:1;display:flex;align-items:baseline;justify-content:center;gap:2px;min-width:0;overflow:hidden}
  .hud-mid .lbl{font-size:9px;color:#e5cfae;letter-spacing:.5px;font-weight:800;white-space:nowrap}
  .hud-mid .big{font-size:clamp(17px,5.2vw,21px);font-weight:900;color:#fff;text-shadow:0 2px 0 #120c09;font-variant-numeric:tabular-nums}
  .capLbl{font-size:clamp(9px,2.6vw,11px);font-weight:800;color:#e5cfae;font-variant-numeric:tabular-nums}
  .capLbl.full{color:#ff9aa2}
  .rate{font-size:clamp(8px,2.5vw,10px);font-weight:800;color:#8df0b0;text-shadow:0 1px 0 rgba(0,0,0,.5);white-space:nowrap}
  .chip{
    background:linear-gradient(180deg,#2a3448,#161e2c);border:2px solid #120c09;border-radius:9px;padding:2px 5px;
    box-shadow:inset 0 1px 0 rgba(255,255,255,.14);font-size:clamp(9px,2.9vw,12px);font-weight:900;color:#fff;
    font-variant-numeric:tabular-nums;white-space:nowrap;flex:none;
  }
  #timer::before{content:"";display:none}
  #timer.dm{background:linear-gradient(180deg,#a82424,#531010);border-color:#ff6b6b;color:#fff;animation:dmPulse .8s ease-in-out infinite alternate}
  @keyframes dmPulse{from{box-shadow:inset 0 1px 0 rgba(255,255,255,.14)}to{box-shadow:0 0 14px rgba(255,80,80,.9)}}
  #stage.dm-mode::after{content:"";position:absolute;inset:0;pointer-events:none;z-index:2;box-shadow:inset 0 0 58px rgba(220,40,40,.24)}
  .rbtn{
    width:clamp(26px,8vw,30px);height:clamp(26px,8vw,30px);border-radius:8px;border:2px solid #120c09;
    background:linear-gradient(180deg,#586880,#2c384c);color:#fff;
    font-size:clamp(12px,3.6vw,14px);cursor:pointer;padding:0;flex:none;box-shadow:0 2px 0 #120c09;display:grid;place-items:center;
  }
  .rbtn:active{transform:translateY(2px);box-shadow:none}
  @media (max-width:360px){
    header{gap:3px;padding:5px 6px}
    .hud-mid .lbl{display:none}
    .tool{padding:0 5px;min-width:32px;height:34px;font-size:10px}
    #cmdBar{left:5px;gap:3px}
  }

  /* ===== 舞台 ===== */
  #stage{position:relative;flex:1;min-height:0;background:#7ec850;overflow:hidden}
  canvas{display:block;width:100%;height:100%;touch-action:none}

  #labels{position:absolute;inset:0;pointer-events:none;overflow:hidden;z-index:1}
  .clabel{position:absolute;left:0;top:0;text-align:center;will-change:transform;white-space:nowrap}
  .clabel .cnum{
    font-size:16px;font-weight:900;line-height:1;color:#fff;
    -webkit-text-stroke:2.5px #16202e;paint-order:stroke fill;font-variant-numeric:tabular-nums;
  }
  .chp{width:48px;height:6px;margin:3px auto 0;border-radius:3px;background:rgba(10,16,26,.72);overflow:hidden;box-shadow:0 0 0 1.5px #16202e}
  .chp i{display:block;height:100%;width:100%;background:#5ee08a;border-radius:2px}
  .clabel .cname{font-size:10px;font-weight:900;margin-top:2px;color:#fff;-webkit-text-stroke:2px #16202e;paint-order:stroke fill;letter-spacing:.4px}
  .clabel.me .cnum{color:#ffe066;font-size:18px}
  .clabel.me .cname{color:#ffe066}
  .clabel.dead{opacity:.55;filter:grayscale(1)}
  #cv{transition:filter .8s ease}
  #demonSky{position:absolute;inset:0;pointer-events:none;opacity:0;background:radial-gradient(circle at 50% 42%, rgba(168,85,255,.14) 0%, rgba(78,34,138,.22) 40%, rgba(32,12,68,.36) 100%)}
  body.dead-view #cv{filter:grayscale(1) brightness(.84)}
  body.dead-view #handFooter, body.dead-view #cmdBar, body.dead-view #skills, body.dead-view #ultBox, body.dead-view #superUltBtn{filter:grayscale(1) brightness(.82);pointer-events:none !important;opacity:.62}
  #deadOverlayBar{position:absolute;left:50%;top:36px;transform:translateX(-50%);z-index:6;background:rgba(18,22,32,.9);border:2px solid rgba(255,255,255,.28);color:#eef3fc;border-radius:999px;padding:6px 15px;font-size:12.5px;font-weight:900;white-space:nowrap;box-shadow:0 4px 16px rgba(0,0,0,.35);display:none;pointer-events:none}
  body.dead-view #deadOverlayBar{display:block}
  #labels.dense .clabel .cnum{font-size:13.5px;-webkit-text-stroke:2px #16202e}
  #labels.dense .clabel.me .cnum{font-size:15px}
  #labels.dense .clabel .cname{font-size:9px;-webkit-text-stroke:1.5px #16202e}
  #labels.dense .chp{width:40px;height:5px;margin-top:2px}
  .clabel.tgt .cnum{color:#ffd166}
  .alabel{
    position:absolute;left:0;top:0;will-change:transform;pointer-events:none;
    background:rgba(12,18,30,.82);color:#fff;font-size:10.5px;font-weight:900;
    padding:1px 6px;border-radius:999px;line-height:1.55;white-space:nowrap;border:2px solid rgba(255,255,255,.3);
  }
  .alabel.sel{background:#ffe066;color:#3a2200;border-color:#3a2200;box-shadow:0 2px 0 rgba(0,0,0,.35);font-size:12px}
  .pop{
    position:absolute;left:0;top:0;font-weight:900;font-size:16px;white-space:nowrap;
    -webkit-text-stroke:2px #16202e;paint-order:stroke fill;
    animation:popA .85s ease-out forwards;pointer-events:none;
  }
  @keyframes popA{
    0%{opacity:0;transform:translate(-50%,-50%) scale(.7)}
    18%{opacity:1;transform:translate(-50%,-60%) scale(1.15)}
    100%{opacity:0;transform:translate(-50%,-170%) scale(1)}
  }

  /* 精英兵充能條 */
  #eliteWrap{
    position:absolute;left:10px;right:10px;top:7px;z-index:2;pointer-events:none;
    opacity:0;transition:opacity .2s;
  }
  #eliteWrap.show{opacity:1}
  #eliteBar{
    height:7px;border-radius:99px;background:rgba(10,16,26,.75);border:1.5px solid #16202e;overflow:hidden;
  }
  #eliteBar i{display:block;height:100%;width:0;background:linear-gradient(90deg,#ffd166,#ff9f43);transition:width .2s}
  #eliteWrap.ready #eliteBar i{width:100% !important;animation:eliteGlow .6s ease-in-out infinite alternate}
  #eliteTxt{
    display:inline-block;font-size:10px;font-weight:900;color:#ffe066;
    background:rgba(14,20,32,.86);border:1.5px solid #16202e;border-radius:999px;padding:1px 7px;
    text-shadow:0 1.5px 0 #16202e;margin-top:3px;letter-spacing:.4px;
  }
  /* 左上角大招（殺滿 40 兵先閃現，急行令／護城二選一） */
  #ultBox{
    position:absolute;left:10px;top:42px;z-index:5;border-radius:11px;padding:4px;
    background:linear-gradient(180deg,rgba(68,38,8,.96),rgba(34,18,6,.96));border:2px solid #ffd166;
    box-shadow:0 3px 0 rgba(20,10,0,.5);
  }
  #ultBox.ultHide{display:none}
  #stage.has-ult #ticker{top:102px}
  #stage.has-ult #sqChip{top:140px}
  #ultBox:not(.ultHide){animation:ultPop .32s cubic-bezier(.2,1.6,.4,1)}
  .ultTtl{display:none}
  .ultBtns{display:flex;gap:4px}
  .ultBtn{
    width:64px;min-height:34px;border-radius:9px;border:2px solid #2a1606;padding:3px;cursor:pointer;
    font-family:inherit;font-size:12px;font-weight:900;color:#3a1c00;display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:1.1;
    background:linear-gradient(180deg,#fff08a,#f5a623);box-shadow:0 2px 0 #1a0c04;
  }
  #ultGuard{background:linear-gradient(180deg,#c8f0ff,#4aa8ff);color:#082544}
  .ultBtn small{display:none}
  .ultBtn:active{transform:translateY(2px);box-shadow:0 1px 0 #1a0c04}
  #evoFlash{
    position:absolute;inset:0;z-index:6;pointer-events:none;opacity:0;
    background:radial-gradient(circle,rgba(255,252,225,.92),rgba(255,206,68,.42) 58%,rgba(255,180,0,0) 100%);
  }
  @keyframes ultPop{0%{transform:scale(.3) translateX(-40px);opacity:0}100%{transform:scale(1) translateX(0);opacity:1}}
  @keyframes ultGlow{from{box-shadow:0 0 0 2px rgba(255,160,20,.25),0 0 14px rgba(255,196,40,.5),0 5px 0 rgba(20,10,0,.5)}to{box-shadow:0 0 0 3px rgba(255,220,100,.7),0 0 30px rgba(255,210,60,.95),0 5px 0 rgba(20,10,0,.5)}}
  @keyframes eliteGlow{from{filter:brightness(1)}to{filter:brightness(1.65)}}

  /* 金幣牌（純顯示，唔係掣） */
  .goldChip{
    cursor:default;background:linear-gradient(180deg,#ffe27a,#d9931e);color:#3a2200;border-color:#2a1606;
    box-shadow:0 2px 0 #2a1606,inset 0 1px 0 rgba(255,255,255,.5);padding:2px 6px;min-height:28px;font-size:11px;
  }
  .goldChip:active{transform:translateY(2px);box-shadow:none}
  .goldChip.on{filter:brightness(1.15);box-shadow:0 0 10px #ffd166}

  /* 單一動作掣 + 整合選單 */
  #skills{position:absolute;right:9px;bottom:54px;z-index:3;display:flex;flex-direction:column;align-items:flex-end;gap:16px}
  .sk{
    position:relative;width:52px;height:52px;border-radius:50%;border:3px solid #1a120c;padding:0;cursor:pointer;
    font-size:24px;color:#fff;background:radial-gradient(circle at 38% 28%,#e6c4ff,#7a3fd6);
    box-shadow:0 4px 0 #1a120c,inset 0 2px 0 rgba(255,255,255,.45);display:grid;place-items:center;
    transition:transform .07s,filter .15s;
  }
  .sk{flex:none !important;width:52px !important;height:52px !important;min-height:52px !important;border-radius:50% !important;display:flex !important;align-items:center;justify-content:center;position:relative;line-height:1}
  @media (max-width:430px){ .hud-mid .lbl{display:none} .hud-mid .rate{display:none} .ttl{font-size:11px} }
  .actBtn.off{filter:grayscale(1) brightness(.6)}
  .sk.off{filter:grayscale(1) brightness(.55) !important;opacity:.85}
  .tool.dis{filter:grayscale(1) brightness(.58);opacity:.72}
  .ultBtn.off{filter:grayscale(1) brightness(.58)}
  #skTower{font-size:24px;background:linear-gradient(180deg,#f4c58b,#b9722c)}
  #skTower.on{filter:brightness(1.2);box-shadow:0 4px 0 #1a120c,0 0 14px rgba(255,196,80,.85)}
  #towerCostTag{position:absolute;bottom:-7px;left:50%;transform:translateX(-50%);font-size:9px;font-weight:900;
    background:rgba(14,18,28,.92);color:#ffd166;border-radius:7px;padding:0 4px;line-height:14px;white-space:nowrap;pointer-events:none}
  #skWall{font-size:23px;background:linear-gradient(180deg,#cfd6e0,#7a8699)}
  #skWall.on{filter:brightness(1.2);box-shadow:0 4px 0 #1a120c,0 0 14px rgba(210,225,255,.85)}
  #wallCostTag{position:absolute;bottom:-7px;left:50%;transform:translateX(-50%);font-size:9px;font-weight:900;
    background:rgba(14,18,28,.92);color:#dbe6fb;border-radius:7px;padding:0 4px;line-height:14px;white-space:nowrap;pointer-events:none}
  #towerPanel .deckBox{max-width:340px}
  #towerStats{display:grid;grid-template-columns:1fr 1fr;gap:6px;margin-top:10px}
  #towerStats div{background:rgba(255,255,255,.07);border-radius:9px;padding:7px 9px;font-size:12px;font-weight:800;color:#e7eefc}
  #towerStats b{color:#ffd166}
  #towerUpgBtn{margin-top:11px !important;padding:11px 0 !important;font-size:14px !important;
    background:linear-gradient(180deg,#ffe27a,#e59f24) !important;color:#332000 !important}
  #towerUpgBtn.dis{filter:grayscale(1) brightness(.58)}
  #skills{margin-top:0}

  /* ===== Clash Royale 法術卡手牌 ===== */
  footer#handFooter{padding:4px 7px calc(6px + env(safe-area-inset-bottom,0px));background:linear-gradient(180deg,#3b2d22,#1c140e)}
  #elixirRow{display:flex;align-items:center;gap:6px;margin-bottom:5px;height:15px;padding:0 2px}
  #elixirDrop{font-size:11px;line-height:1}
  #elixirTrack{flex:1;height:9px;border-radius:999px;background:rgba(0,0,0,.45);border:1.5px solid #0c0805;overflow:hidden}
  #elixirFill{display:block;height:100%;width:0%;background:linear-gradient(90deg,#d9971e,#ffe27a);border-radius:999px;transition:width .15s}
  #elixirNum{font-size:11px;font-weight:900;color:#ffe27a;min-width:20px;text-align:right;font-variant-numeric:tabular-nums}
  #nextPeek{font-size:10.5px;font-weight:800;color:#ffe9b8;white-space:nowrap;margin-left:4px}
  #spellHand{display:flex;gap:clamp(5px,1.8vw,8px);align-items:stretch}
  .card.scard{
    flex:1;min-width:0;height:clamp(86px,12.6vh,104px);border-radius:12px;border:3px solid #cbd5e1;cursor:grab;touch-action:none;
    font-family:inherit;user-select:none;-webkit-user-select:none;padding:0;position:relative;overflow:hidden;
    background:linear-gradient(180deg,#4b5c76,#283347);box-shadow:0 4px 0 #120c09, inset 0 1px 0 rgba(255,255,255,.3);
    transition:transform .08s,filter .12s,box-shadow .12s;
  }
  .scard.r0{background:linear-gradient(180deg,#7e8fa8,#46536a);border-color:#d3dceb}
  .scard.r1{background:linear-gradient(180deg,#c98732,#6e3e12);border-color:#ffb45e}
  .scard.r2{background:linear-gradient(180deg,#8c4fd1,#472078);border-color:#dca6ff}
  .scard.r3{background:linear-gradient(180deg,#d7a427,#7c4f08);border-color:#ffe873;box-shadow:0 4px 0 #120c09,0 0 12px rgba(255,220,80,.45)}
  .scard .art{position:absolute;left:4px;right:4px;top:5px;bottom:24px;border-radius:9px;display:grid;place-items:center;
    background:radial-gradient(circle at 50% 36%,rgba(255,248,210,.92),rgba(255,214,120,.35) 65%,rgba(40,25,10,.15));border:1.5px solid rgba(255,240,200,.7)}
  .scard .art b{font-size:clamp(28px,8vw,36px);line-height:1;filter:drop-shadow(0 3px 0 rgba(40,20,10,.35));font-weight:400}
  .scard .nm{position:absolute;left:0;right:0;bottom:4px;text-align:center;font-size:clamp(10.5px,3vw,12.5px);font-weight:900;color:#fff;letter-spacing:.5px;line-height:1.2;-webkit-text-stroke:2.5px #1d1206;paint-order:stroke fill;white-space:nowrap}
  .scard .costGem{position:absolute;top:-1px;left:-1px;z-index:3;min-width:26px;text-align:center;font-size:14px;font-weight:900;color:#fff;
    background:radial-gradient(circle at 38% 28%,#f58af0,#a828c4);border:2px solid #ffe3a0;border-radius:12px;padding:1px 5px;line-height:1.25;box-shadow:0 2px 0 #2a0d2e}
  .scard .rarTag{position:absolute;top:4px;right:3px;font-size:8px;font-weight:900;color:#fff;text-shadow:0 1px 2px rgba(0,0,0,.8);opacity:.95}
  .scard .stars{position:absolute;bottom:20px;left:0;right:0;text-align:center;font-size:8px;color:#ffe066;text-shadow:0 1px 2px #000;letter-spacing:-.5px;pointer-events:none}
  .scard.dis{filter:grayscale(1) brightness(.55) contrast(.92)}
  .scard.dis .costGem{background:linear-gradient(180deg,#7b8494,#454d5c);border-color:#9aa4b5;color:#eef2f7;box-shadow:0 2px 0 rgba(0,0,0,.4)}
  .scard.down,.scard.dragSrc{transform:translateY(4px);opacity:.55}
  .scard.aiming{box-shadow:0 0 0 3px #ffe066,0 4px 0 #120c09;transform:translateY(-3px)}
  .scard.cyclePop{animation:cardHit .25s ease-out}
  .scard .cdMask{position:absolute;inset:0;z-index:4;display:none;place-items:center;background:rgba(8,12,24,.68);color:#fff;font-size:19px;font-weight:900;text-shadow:0 2px 0 #000}
  .scard.onCd .cdMask{display:grid}

  /* 由卡片拖出嘅浮空卡同提示 */
  #cardGhost{position:fixed;z-index:90;pointer-events:none;display:none;width:78px;height:96px;border-radius:12px;border:3px solid #ffe066;
    background:linear-gradient(180deg,#5c4a76,#2c2140);box-shadow:0 10px 24px rgba(0,0,0,.55),0 0 18px rgba(255,224,102,.5);text-align:center}
  #cardGhost .gCost{position:absolute;top:-2px;left:-2px;min-width:24px;padding:1px 4px;border-radius:10px;font-size:13px;font-weight:900;color:#fff;background:#b832d4;border:2px solid #ffe3a0}
  #cardGhost .gIcon{display:block;font-size:38px;margin-top:14px;line-height:1.1}
  #cardGhost .gNm{display:block;font-size:11px;font-weight:900;color:#fff;margin-top:3px;text-shadow:0 2px 0 #000}

  /* 牌庫 & 兵種升級彈層 */
  #towerPanel{z-index:14;background:rgba(6,10,20,.82)}
  /* 升級唔好全屏遮擋：細細個浮動條，只顯示三個按鈕 */
  #upgPanel{position:absolute;left:50%;bottom:190px;transform:translateX(-50%);z-index:14;padding:6px 8px;border-radius:14px;
    border:2px solid #ffd166;background:rgba(10,16,28,.94);box-shadow:0 6px 22px rgba(0,0,0,.6);max-width:94%}
  #upgPanel .deckBox{padding:0;background:none}
  #upgPanel .deckHead{font-size:12px}
  #upgPanel .deckHead .deckCloseBtn{width:28px !important;height:28px;min-height:28px !important;font-size:14px !important}
  #upgPanel .deckSub,#upgPanel #upgStatInfo{display:none !important}
  #upgPanel #upgGold{font-size:11px;margin-top:2px}
  #upgPanel #upgCards{gap:6px;margin-top:4px}
  #upgPanel #upgCards .card{flex:none;width:70px;height:60px;border-width:2px}
  #upgPanel #upgCards .card .art{bottom:16px;top:3px;left:3px;right:3px}
  #upgPanel #upgCards .card .art svg{width:32px;height:32px}
  #upgPanel #upgCards .card .nm{font-size:10px;bottom:2px;-webkit-text-stroke:1px #241408}
  #upgPanel #upgCards .card .ct,#upgPanel #upgCards .card .price{font-size:9px;padding:0 3px}
  .deckBox{padding:14px 13px 14px}
  .deckHead{display:flex;align-items:center;justify-content:space-between;gap:8px;font-size:18px;font-weight:900;color:#ffe066}
  .deckCloseBtn{width:38px !important;height:38px;min-height:38px !important;margin-top:0 !important;padding:0 !important;border-radius:10px !important;
    font-size:17px !important;background:linear-gradient(180deg,#ef6b6b,#a62a2a) !important;color:#fff !important;box-shadow:0 3px 0 #4a1010 !important}
  .deckSub{font-size:11.5px;color:#d5e0f5;margin-top:6px;line-height:1.45}
  #deckSlots{display:flex;gap:6px;margin-top:9px}
  #deckSlots button{flex:1;min-width:0;margin-top:0 !important;width:auto !important;padding:5px 2px !important;font-size:10.5px !important;min-height:46px;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;border-radius:11px !important;
    background:linear-gradient(180deg,#3a4d72,#22304d) !important;color:#fff !important;box-shadow:0 3px 0 #0c1322 !important;letter-spacing:0 !important}
  #deckSlots button.on{background:linear-gradient(180deg,#ffe27a,#f5a623) !important;color:#3a2200 !important;box-shadow:0 0 0 3px #fff,0 3px 0 #a86a00 !important}
  .rarLegend{display:flex;flex-wrap:wrap;gap:7px;margin:9px 0 8px;font-size:10px;font-weight:800;color:#e3ecfb}
  .rarLegend span{border-radius:999px;padding:2px 8px;background:rgba(0,0,0,.3);border:1.5px solid rgba(255,255,255,.25)}
  #deckGrid{display:grid;grid-template-columns:repeat(3,1fr);gap:8px}
  .libCard{position:relative;margin-top:0 !important;width:100% !important;padding:6px 4px 7px !important;border-radius:12px !important;border:2.5px solid #cbd5e1 !important;
    background:linear-gradient(180deg,#4b5c76,#283347) !important;color:#fff !important;box-shadow:0 3px 0 #0c0805 !important;letter-spacing:0 !important;min-height:108px}
  .libCard.r0{border-color:#d3dceb !important}.libCard.r1{border-color:#ffb45e !important;background:linear-gradient(180deg,#b87b2c,#5e3611) !important}
  .libCard.r2{border-color:#dca6ff !important;background:linear-gradient(180deg,#8245c9,#411b6e) !important}
  .libCard.r3{border-color:#ffe873 !important;background:linear-gradient(180deg,#d7a427,#7c4f08) !important}
  .libCard .lcTop{display:flex;justify-content:space-between;align-items:center;gap:3px;font-size:10px;font-weight:900;white-space:nowrap}
  .libCard .lcGem{background:#b832d4;border-radius:8px;padding:1px 6px;border:1.5px solid #ffe3a0;color:#fff}
  .libCard .lcIcon{font-size:31px;display:block;line-height:1.15;margin-top:2px}
  .libCard .lcNm{font-size:12.5px;font-weight:900;display:block;margin-top:1px}
  .libCard .lcStars{font-size:9px;color:#ffe066;display:block}
  .libCard .lcDesc{font-size:9.5px;font-weight:700;color:#f1e8d8;display:block;line-height:1.25;margin-top:3px;letter-spacing:0}
  .libCard.inHand{box-shadow:0 0 0 3px #5ef29b,0 3px 0 #0c0805 !important}

  /* 兵種升級卡（舊 SVG 卡面原封搬入彈層） */
  #upgGold{text-align:center;font-size:13px;font-weight:900;color:#ffd166;margin-top:7px}
  #upgCards{display:flex;gap:8px;margin-top:11px}
  #upgCards .card{position:relative;flex:1;height:118px;border-radius:12px;border:3px solid #1a120c;overflow:hidden;cursor:pointer;
    font-family:inherit;user-select:none;padding:0 !important;margin-top:0 !important;width:auto !important;letter-spacing:0 !important;
    background:linear-gradient(180deg,#8b6239,#4a321e);box-shadow:0 4px 0 #120c09}
  #upgCards .card .art{position:absolute;left:4px;right:4px;top:4px;bottom:24px;border-radius:8px;display:grid;place-items:center;border:2px solid #e8c98d}
  #upgCards .card[data-t="sword"] .art{background:radial-gradient(circle at 50% 30%,#ffe2a0,#e8953c 70%,#b85a20)}
  #upgCards .card[data-t="arch"] .art{background:radial-gradient(circle at 50% 30%,#d6f3ff,#68b8f0 70%,#2c71bd)}
  #upgCards .card[data-t="pike"] .art{background:radial-gradient(circle at 50% 30%,#e2f9b4,#83cf5e 70%,#3d8f36)}
  #upgCards .card .art svg{width:54px;height:54px}
  #upgCards .card .nm{position:absolute;left:0;right:0;bottom:4px;text-align:center;font-size:12px;font-weight:900;color:#fff;-webkit-text-stroke:2px #241408;paint-order:stroke fill}
  #upgCards .card .ct{position:absolute;top:5px;left:5px;font-size:11px;font-weight:900;color:#fff;background:#3b4a63;border-radius:999px;padding:0 5px}
  #upgCards .card .price{position:absolute;top:5px;right:5px;font-size:10.5px;font-weight:900;color:#3a2400;background:#ffe27a;border-radius:999px;padding:0 5px}
  #upgCards .card .bar{position:absolute;left:0;right:0;bottom:0;height:4px;background:rgba(0,0,0,.5)}
  #upgCards .card .bar i{display:block;height:100%;background:#ffd166}

  /* 超級大招按鈕（左上角獨立閃光掣） */
  #superUltBtn{
    position:absolute;left:10px;top:44px;z-index:6;border-radius:11px;border:2px solid #fff08a;cursor:pointer;
    padding:4px 8px;font-family:inherit;color:#fff;text-align:left;display:flex;align-items:center;gap:4px;
    background:linear-gradient(135deg,#ff5a8a,#8a4bff,#2cc8ff);box-shadow:0 0 14px rgba(255,210,90,.85),0 3px 0 rgba(20,10,0,.5);
    animation:ultPop .32s cubic-bezier(.2,1.6,.4,1);
  }
  #superUltBtn .suIcon{font-size:18px;line-height:1}
  #superUltBtn b{display:block;font-size:12px;font-weight:900;color:#fff;text-shadow:0 1px 0 #000}
  #superUltBtn small{display:none}
  #stage.has-sult #ultBox{top:84px}
  #stage.has-sult #ticker{top:132px}
  #stage.has-sult #sqChip{top:168px}
  #stage.has-sult.has-ult #ticker{top:132px}
  #stage.has-sult.has-ult #sqChip{top:168px}

  /* 怪趣事件橫額 + 墨魚汁遮擋 */
  #weirdBanner{position:absolute;left:50%;top:110px;transform:translateX(-50%) scale(.85);z-index:5;pointer-events:none;
    display:flex;align-items:center;gap:7px;padding:4px 10px;border-radius:14px;border:2px solid #fff;
    background:linear-gradient(135deg,#7c3aed,#db2777,#f59e0b);color:#fff;box-shadow:0 4px 0 rgba(30,5,50,.45),0 0 20px rgba(255,190,80,.55);
    opacity:0;transition:opacity .22s,transform .22s;max-width:92%;white-space:nowrap}
  #weirdBanner.show{opacity:1;transform:translateX(-50%) scale(1);animation:wbBounce 1s ease-in-out infinite}
  @keyframes wbBounce{0%,100%{transform:translateX(-50%) scale(1)}50%{transform:translateX(-50%) scale(1.04)}}
  #weirdBanner .wbIc{font-size:19px;line-height:1;filter:drop-shadow(0 2px 0 rgba(0,0,0,.35))}
  #weirdBanner .wbT{font-size:12px;font-weight:900;text-shadow:0 1px 2px rgba(0,0,0,.6);line-height:1.15}
  #weirdBanner .wbS{display:none}
  #inkOverlay{position:fixed;inset:0;z-index:38;background:rgba(8,6,14,.72);overflow:hidden;touch-action:none;user-select:none;-webkit-user-select:none}
  .inkBlot{position:absolute;width:64%;padding-top:64%;border-radius:50%;cursor:pointer;touch-action:manipulation;
    background:radial-gradient(circle at 45% 45%, #0b0912 0%, #171126 55%, #22183a 72%, rgba(24,16,40,0) 73%);
    transition:transform .28s ease,opacity .28s ease;animation:inkSpl 0.42s cubic-bezier(.2,1.4,.4,1) both}
  .inkBlot::before,.inkBlot::after{content:'';position:absolute;border-radius:50%;background:#100c1b}
  .inkBlot::before{width:36%;height:36%;left:-14%;top:28%}
  .inkBlot::after{width:28%;height:28%;right:-12%;bottom:18%}
  .inkBlot.wiped{transform:scale(0) rotate(90deg) !important;opacity:0;pointer-events:none}
  @keyframes inkSpl{0%{transform:scale(.05);opacity:0}100%{transform:scale(1);opacity:1}}
  #inkTip{position:absolute;left:50%;top:47%;transform:translate(-50%,-50%);z-index:2;pointer-events:none;text-align:center;
    background:rgba(124,58,237,.92);border:3px solid #fff;border-radius:18px;padding:12px 16px;color:#fff;font-weight:900;font-size:16px;box-shadow:0 4px 0 rgba(0,0,0,.4);white-space:nowrap}
  #inkTip small{display:block;font-size:12px;color:#e9d5ff;margin-top:4px;font-weight:800}

  /* 大廳內斷線掣 */
  #lobbyLeaveBtn{margin-top:8px !important;min-height:38px !important;padding:7px 0 !important;font-size:13px !important;letter-spacing:1px !important;
    background:linear-gradient(180deg,#ff7a7a,#c92a2a) !important;color:#fff !important;border-radius:11px !important;box-shadow:0 3px 0 #6b1111 !important}

  /* 結算：勝者資訊卡 + 皇冠 + 旋轉光環 + 彩帶雨 */
  #over.winShow{background:rgba(6,10,20,.58)}
  #over{overflow:hidden}
  #overRays{position:fixed;left:-50%;top:-50%;width:200%;height:200%;pointer-events:none;z-index:0;
    background:repeating-conic-gradient(from 0deg, rgba(255,220,90,.16) 0deg 10deg, rgba(255,220,90,0) 10deg 22deg);
    -webkit-mask-image:radial-gradient(circle at 50% 50%, rgba(0,0,0,.9) 0%, rgba(0,0,0,.35) 42%, transparent 68%);
    mask-image:radial-gradient(circle at 50% 50%, rgba(0,0,0,.9) 0%, rgba(0,0,0,.35) 42%, transparent 68%);
    animation:raysSpin 18s linear infinite}
  @keyframes raysSpin{from{transform:rotate(0deg)}to{transform:rotate(360deg)}}
  #over .res{position:relative;z-index:2}
  #ovCrown{font-size:62px;line-height:1;margin:2px auto 4px;filter:drop-shadow(0 0 18px rgba(255,210,60,.95)) drop-shadow(0 4px 0 #3a2200);text-align:center;
    animation:crownIn .55s cubic-bezier(.2,1.5,.4,1),crownFloat 2.2s ease-in-out .55s infinite}
  @keyframes crownIn{0%{transform:scale(.05) translateY(-40px);opacity:0}65%{transform:scale(1.28) translateY(0) rotate(8deg);opacity:1}100%{transform:scale(1) rotate(0)}}
  @keyframes crownFloat{0%,100%{transform:translateY(0) rotate(-4deg)}50%{transform:translateY(-7px) rotate(4deg)}}
  #ovRank{max-height:23vh;overflow-y:auto;-webkit-overflow-scrolling:touch;padding-right:3px}
  #over .res{padding-top:12px;padding-bottom:12px}
  #over .res h2{margin:4px 0;font-size:25px}
  #over .res button{margin-top:7px !important;padding:9px 0 !important;font-size:13.5px !important;min-height:42px}
  #ovStats{display:grid !important;grid-template-columns:1fr 1fr;gap:2px 14px;margin:5px 0 2px}
  #ovStats .stat{padding:3px 0 !important;font-size:11.5px !important;border-bottom:none !important}
  #ovWinnerBox{margin:6px 0 7px;padding:7px 10px;border-radius:14px;background:linear-gradient(180deg,rgba(92,64,14,.85),rgba(50,34,8,.85));border:2px solid #ffd166;text-align:left;box-shadow:0 0 16px rgba(255,209,102,.28)}
  #ovWinnerBox .wTitle{font-size:13px;font-weight:900;color:#ffe27a}
  #ovWinnerBox .wLine{font-size:13px;font-weight:900;color:#fff;margin-top:4px}
  #ovWinnerBox .wLine b{color:#ffe066;font-size:15px}
  #ovWinnerBox .wDest{font-size:11px;color:#e8d9b0;margin-top:4px;line-height:1.5}
  .dstChip{display:inline-block;padding:1px 7px;margin:2px 3px 0 0;border-radius:999px;border:2px solid #fff;background:rgba(0,0,0,.35);color:#fff;font-weight:800;font-size:10.5px}
  .rkMid{flex:1;min-width:0;display:flex;flex-direction:column;align-items:flex-start;text-align:left;gap:2px}
  .rkSub{font-size:10px;color:#c4d2ec;line-height:1.25;max-width:100%;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
  #over .rk{justify-content:space-between}
  #over .rk .t{font-size:12px;font-weight:900;color:#ffe066;white-space:nowrap;margin-left:auto}
  #confettiLayer{position:fixed;inset:0;pointer-events:none;z-index:45;overflow:hidden}
  .cf{position:absolute;top:-24px;width:9px;height:14px;border-radius:2px;display:block;animation-name:cfFall;animation-timing-function:linear;animation-fill-mode:forwards}
  @keyframes cfFall{0%{transform:translate3d(0,-4vh,0) rotate(0deg);opacity:1}88%{opacity:1}100%{transform:translate3d(var(--dx,30px),108vh,0) rotate(760deg);opacity:0}}

  #magicMenu{
    position:absolute;right:0;bottom:62px;width:214px;display:flex;flex-direction:column;gap:5px;z-index:4;
    background:linear-gradient(180deg,rgba(44,32,60,.97),rgba(22,16,34,.97));
    border:2.5px solid #1a120c;border-radius:16px;padding:9px;box-shadow:0 8px 22px rgba(0,0,0,.45);
  }
  .hide{display:none !important}
  #magicMenu.hide{display:none}
  .menuTtl{font-size:11px;font-weight:900;color:#ffe27a;letter-spacing:.6px;padding:0 2px 2px;display:flex;align-items:baseline;gap:6px}
  .menuTtl small{font-size:9px;font-weight:600;color:#cbb8e8}
  #magicMenu button{
    position:relative;display:flex;align-items:center;justify-content:space-between;gap:6px;min-height:42px;padding:7px 10px;
    border-radius:11px;border:2px solid #1a120c;background:linear-gradient(180deg,#5c4a76,#342747);color:#fff;
    font-family:inherit;font-size:13px;font-weight:800;cursor:pointer;box-shadow:0 2px 0 #120c09;white-space:nowrap;
  }
  #magicMenu button:active{transform:translateY(2px);box-shadow:0 0 0 #120c09}
  #magicMenu button.cool{filter:grayscale(.7) brightness(.65)}
  #magicMenu button.on{box-shadow:0 0 0 2px #ffe27a}
  #magicMenu button i{font-style:normal;font-size:10px;font-weight:700;color:#ffd166}
  #magicMenu .cd{
    position:absolute;inset:0;border-radius:9px;display:grid;place-items:center;pointer-events:none;
    background:rgba(8,12,20,.72);font-size:14px;font-weight:900;color:#fff;
  }
  #magicMenu .cd:empty{display:none}

  /* 兵種升級面板 */
  #shopPanel{
    position:absolute;inset:0;z-index:9;display:grid;place-items:center;
    background:rgba(10,8,14,.62);backdrop-filter:blur(2px);
  }
  #shopPanel.hide{display:none}
  .shopBox{
    width:min(94%,360px);max-height:86%;overflow:auto;border-radius:18px;border:3px solid #1a120c;
    background:linear-gradient(180deg,#4a3627,#241a15);box-shadow:0 12px 34px rgba(0,0,0,.6),inset 0 1px 0 rgba(255,216,130,.4);
    padding:11px;color:#fff;
  }
  .shopHead{display:flex;align-items:center;justify-content:space-between;gap:8px;font-size:16px;font-weight:900;color:#ffe27a}
  .shopGold{font-size:13px;color:#ffd166;background:rgba(0,0,0,.35);border-radius:999px;padding:3px 9px}
  .shopHead button{width:34px;height:34px;border-radius:10px;border:2px solid #1a120c;background:#5c3a30;color:#fff;font-size:15px;font-weight:900;cursor:pointer}
  .shopTip{font-size:10.5px;color:#e5cfae;margin:7px 0 9px;line-height:1.4}
  .shopRow{background:rgba(14,10,8,.45);border:2px solid #120c09;border-radius:13px;padding:8px;margin-bottom:8px}
  .shopRow.focus{border-color:#ffd166;box-shadow:0 0 0 2px rgba(255,209,102,.45),0 0 14px rgba(255,209,102,.35)}
  .shopRowTtl{font-size:13px;font-weight:900;color:#ffde7a;margin-bottom:6px;display:flex;justify-content:space-between}
  .shopRowTtl small{font-size:10px;color:#c9b79a;font-weight:700}
  .shopStats{display:flex;gap:6px}
  .upBtn{
    flex:1;min-width:0;min-height:46px;border-radius:10px;border:2px solid #120c09;cursor:pointer;
    background:linear-gradient(180deg,#ffe27a,#e09a22);color:#3a2200;font-family:inherit;font-weight:900;
    display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:1.25;padding:3px 2px;
    box-shadow:0 2px 0 #120c09;
  }
  .upBtn span{font-size:11px;white-space:nowrap}
  .upBtn i{font-style:normal;font-size:10px;color:#5a3a08}
  .upBtn:active{transform:translateY(2px);box-shadow:none}
  .upBtn.max,.upBtn.dis{background:linear-gradient(180deg,#5c6878,#334052);color:#c9d4e2;box-shadow:0 2px 0 #120c09}
  .upBtn.dis i{color:#ffb3b3}
  #mergeBar{display:flex;gap:8px;justify-content:center;flex-wrap:wrap;padding:0 0 6px}
  #mergeBar:empty{display:none}
  .mbtn{
    font-family:inherit;font-size:13px;font-weight:700;padding:7px 14px;border-radius:999px;border:2px solid #ffd166;
    background:linear-gradient(180deg,#7a5a1e,#4a3410);color:#ffe9a8;cursor:pointer;box-shadow:0 3px 0 #120c09;
    animation:mbPulse .9s ease-in-out infinite alternate;
  }
  .mbtn:active{transform:translateY(2px);box-shadow:0 1px 0 #120c09}
  @keyframes mbPulse{from{filter:brightness(.92)}to{filter:brightness(1.25)}}
  .sk:active{transform:translateY(3px);box-shadow:0 1px 0 #1a120c}
  .sk.on{animation:skOn .6s ease-in-out infinite alternate}
  @keyframes skOn{from{box-shadow:0 4px 0 #1a120c,0 0 0 0 rgba(255,210,90,.65)}to{box-shadow:0 4px 0 #1a120c,0 0 14px 5px rgba(255,210,90,.55)}}
  .sk.cool{filter:grayscale(.8) brightness(.62)}
  .sk .cd{
    position:absolute;inset:0;border-radius:50%;display:grid;place-items:center;pointer-events:none;
    background:rgba(8,12,20,.62);font-size:14px;font-weight:900;color:#fff;font-variant-numeric:tabular-nums;
  }
  .sk .cd:empty{display:none}

  /* 框選方框 + 控兵工具列 */
  #selbox{
    position:absolute;left:0;top:0;z-index:4;pointer-events:none;display:none;
    border:2.5px solid #ffe066;background:rgba(255,224,102,.17);
    box-shadow:0 0 0 1px rgba(20,16,10,.6),inset 0 0 12px rgba(255,224,102,.2);border-radius:4px;
  }
  #cmdBar{
    position:absolute;left:8px;bottom:50px;z-index:3;display:flex;gap:5px;align-items:center;
  }
  .tool{
    height:38px;min-width:38px;padding:0 8px;border-radius:11px;border:2.5px solid #1a120c;cursor:pointer;
    font-family:inherit;font-size:11.5px;font-weight:900;color:#fff;background:linear-gradient(180deg,#526580,#28364d);
    box-shadow:0 3px 0 #1a120c,inset 0 1px 0 rgba(255,255,255,.28);display:grid;place-items:center;white-space:nowrap;
  }
  .tool:active{transform:translateY(2px);box-shadow:0 1px 0 #1a120c}
  .tool.on{background:linear-gradient(180deg,#ffe27a,#f0a520);color:#3a2200;box-shadow:0 3px 0 #a86a00,inset 0 1px 0 rgba(255,255,255,.5)}
  #sqChip{
    position:absolute;left:50%;top:36px;transform:translateX(-50%);z-index:2;pointer-events:none;
    background:linear-gradient(180deg,rgba(255,226,122,.95),rgba(240,165,32,.95));
    border:2px solid #3a2200;color:#3a2200;border-radius:999px;padding:3px 11px;
    font-size:11.5px;font-weight:900;white-space:nowrap;box-shadow:0 2px 0 rgba(0,0,0,.3);
    opacity:0;transition:opacity .18s;
  }
  #sqChip.show{opacity:1}
  #netTag{
    position:absolute;right:9px;top:7px;z-index:2;pointer-events:none;display:none;
    background:rgba(14,20,32,.85);border:2px solid #ffe066;color:#ffe066;border-radius:999px;
    padding:2px 8px;font-size:10px;font-weight:900;letter-spacing:.4px;
  }
  #netTag.show{display:block}
  #netLeaveBtn{
    position:absolute;right:9px;top:33px;z-index:3;display:none;
    background:rgba(60,20,26,.92);border:2px solid #ff7b8a;color:#ffd9de;border-radius:999px;
    padding:4px 10px;min-height:30px;font-size:11px;font-weight:900;letter-spacing:.4px;
  }
  #netLeaveBtn.show{display:block}
  .netrow{display:flex;gap:6px;align-items:center;margin-top:12px;font-size:11.5px;font-weight:800;color:#d5e0f5;white-space:nowrap}
  .netrow.srow{margin-top:7px}
  .netrow.srow span{font-size:10.5px;color:#8fa3c8}
  .netrow.srow input{
    flex:1;min-width:0;height:29px;border-radius:8px;border:2px solid #0c111c;background:#101724;color:#cfe0ff;
    font-family:inherit;font-size:10px;font-weight:700;letter-spacing:0;padding:0 6px;
  }
  .netrow.srow button{
    margin-top:0;width:auto;padding:0 10px;height:29px;font-size:10.5px;letter-spacing:1px;border-radius:8px;
    background:linear-gradient(180deg,#48b881,#1e7a4f);color:#fff;box-shadow:0 3px 0 #12432a;
  }
  .netrow input{
    flex:1;min-width:0;height:34px;border-radius:9px;border:2px solid #0c111c;background:#121a2a;color:#fff;
    font-family:inherit;font-size:13px;font-weight:900;letter-spacing:2px;text-transform:uppercase;padding:0 9px;
  }
  .sheet .netrow button{
    margin-top:0;width:auto;flex:none;padding:0 12px;height:34px;font-size:12px;letter-spacing:1px;border-radius:9px;
    background:linear-gradient(180deg,#5a90ff,#2b5fd6);color:#fff;box-shadow:0 3px 0 #16337e;
  }
  .sheet .netrow button:active{transform:translateY(2px);box-shadow:0 1px 0 #16337e}
  #netStat{font-size:11px;color:#8df0b0;text-align:center;min-height:15px;margin-top:5px;font-weight:800}
  #lobby{margin-top:10px;padding:8px 10px;border-radius:12px;background:rgba(20,30,52,.75);border:2px solid #0c111c;text-align:center}
  #lobbyCd{font-size:16px;font-weight:900;color:#ffe27a;letter-spacing:.5px}
  #lobbyNames{display:flex;flex-wrap:wrap;gap:5px;justify-content:center;margin-top:6px}
  #lobbyNames .chip{
    font-size:11px;font-weight:800;color:#eaf1ff;padding:3px 9px;border-radius:999px;
    background:#26334b;border:2px solid #0c111c;
  }
  .btnrow{display:flex;gap:8px;margin-top:10px}
  .btnrow button{
    flex:1;padding:10px 0;border-radius:11px;border:3px solid #0c111c;cursor:pointer;font-family:inherit;
    font-size:13px;font-weight:900;color:#b8c6e0;background:#26334b;box-shadow:0 3px 0 #0c111c;
  }
  .btnrow button:active{transform:translateY(2px);box-shadow:0 1px 0 #16337e}
  #share{background:linear-gradient(180deg,#7ee2a8,#2f9e5f);color:#07240f;box-shadow:0 3px 0 #14522c}
  #autoBtn{background:linear-gradient(180deg,#9db9ff,#4a6fe3);color:#0c1b46;box-shadow:0 3px 0 #16337e}

  #ticker{
    position:absolute;left:50%;top:62px;z-index:3;
    max-width:min(82%,320px);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;
    background:rgba(14,20,32,.80);border:2px solid rgba(0,0,0,.35);border-radius:999px;
    padding:3px 10px;font-size:10.5px;font-weight:800;color:#eaf1ff;line-height:1.25;opacity:0;transform:translate(-50%,-6px);
    transition:opacity .25s,transform .25s;pointer-events:none;box-shadow:0 2px 0 rgba(0,0,0,.25);
  }
  #ticker.show{opacity:1;transform:translate(-50%,0)}
  #ticker b{color:#ffd166}

  #pill{
    position:absolute;left:50%;bottom:10px;z-index:2;transform:translateX(-50%);
    background:rgba(14,20,32,.78);border:2px solid rgba(0,0,0,.35);color:#dbe6fb;box-shadow:0 2px 0 rgba(0,0,0,.25);
    padding:4px 10px;border-radius:999px;font-size:10.5px;font-weight:800;white-space:nowrap;pointer-events:none;
  }
  #orderBar{
    position:absolute;left:50%;bottom:40px;z-index:4;transform:translateX(-50%);
    background:rgba(24,18,36,.88);border:2px solid rgba(255,209,102,.55);color:#fff3d1;
    padding:4px 11px;border-radius:999px;font-size:11px;font-weight:900;white-space:nowrap;
    pointer-events:none;opacity:0;transition:opacity .18s;max-width:88%;overflow:hidden;text-overflow:ellipsis;
  }
  #orderBar.show{opacity:1}
  #orderBar.atk{background:rgba(60,14,24,.90);border-color:#ff6b7a;color:#ffe3e6}
  #orderBar.dev{background:rgba(40,12,60,.92);border-color:#b56bff;color:#f1dcff}
  #pill b{color:#ffd166}
  #alert{
    position:absolute;left:50%;bottom:96px;z-index:4;transform:translate(-50%,10px);
    background:linear-gradient(180deg,#ff6b6b,#c92a2a);border:2px solid #6b1111;color:#fff;padding:6px 14px;border-radius:999px;
    font-size:12.5px;font-weight:900;opacity:0;transition:opacity .2s,transform .2s;pointer-events:none;white-space:nowrap;
    box-shadow:0 3px 0 #6b1111;
  }
  #alert.show{opacity:1;transform:translate(-50%,0)}
  #stage.danger::after{
    content:"";position:absolute;inset:0;pointer-events:none;z-index:2;
    box-shadow:inset 0 0 0 4px rgba(255,60,70,.85),inset 0 0 70px rgba(255,50,60,.28);
    animation:pulse .9s ease-in-out infinite;
  }
  @keyframes pulse{0%,100%{opacity:.4}50%{opacity:1}}

  /* ===== 底部卡牌欄（Clash Royale 卡框風） ===== */
  footer{
    background:linear-gradient(180deg,#56402d,#281d15);border-top:3px solid #120c09;z-index:3;flex:none;
    padding:8px 8px calc(10px + env(safe-area-inset-bottom,0px));
    box-shadow:0 -6px 16px rgba(0,0,0,.28),inset 0 2px 0 rgba(255,216,130,.3);
  }
  .cards{display:flex;gap:clamp(5px,2vw,8px)}
  .card{
    position:relative;flex:1;height:clamp(88px,13vh,106px);border-radius:12px;border:3px solid #1a120c;overflow:hidden;cursor:pointer;
    font-family:inherit;user-select:none;padding:0;
    background:linear-gradient(180deg,#8b6239,#4a321e);
    box-shadow:0 4px 0 #120c09, inset 0 2px 0 rgba(255,220,150,.45);
    transition:transform .06s,box-shadow .06s,filter .1s;
  }
  .card .art{
    position:absolute;left:4px;right:4px;top:4px;bottom:22px;border-radius:8px;overflow:hidden;
    display:grid;place-items:center;border:2px solid #e8c98d;box-shadow:inset 0 0 14px rgba(0,0,0,.22);
  }
  .card[data-t="sword"] .art{background:radial-gradient(circle at 50% 30%,#ffe2a0,#e8953c 70%,#b85a20)}
  .card[data-t="arch"]  .art{background:radial-gradient(circle at 50% 30%,#d6f3ff,#68b8f0 70%,#2c71bd)}
  .card[data-t="pike"]  .art{background:radial-gradient(circle at 50% 30%,#e2f9b4,#83cf5e 70%,#3d8f36)}
  .card .art svg{width:clamp(44px,13.5vw,60px);height:clamp(44px,13.5vw,60px);display:block;filter:drop-shadow(0 3px 0 rgba(40,20,10,.35))}
  .card .nm{
    position:absolute;left:0;right:0;bottom:3px;text-align:center;
    font-size:clamp(11px,3.3vw,13px);font-weight:900;letter-spacing:1px;color:#fff;line-height:1.2;
    -webkit-text-stroke:2.5px #241408;paint-order:stroke fill;
  }
  .card .ct{
    position:absolute;top:5px;left:5px;z-index:2;min-width:27px;text-align:center;font-size:clamp(11px,3.4vw,13px);font-weight:900;color:#fff;
    background:radial-gradient(circle at 40% 28%,#f07de0,#b43ec7);border:2px solid #ffe3a0;border-radius:999px;padding:0 5px;line-height:1.45;
    box-shadow:0 2px 0 #2a0d2e;font-variant-numeric:tabular-nums;
  }
  .card .price{
    position:absolute;top:5px;right:5px;z-index:2;text-align:center;font-size:clamp(10px,3.1vw,12px);font-weight:900;color:#3a2400;
    background:linear-gradient(180deg,#ffe27a,#ffb21f);border:2px solid #ffefc0;border-radius:999px;padding:0 6px;line-height:1.5;
    box-shadow:0 2px 0 #7a4a00;font-variant-numeric:tabular-nums;white-space:nowrap;
  }
  .card.max .price{background:linear-gradient(180deg,#c8d4e4,#8494ab);color:#1f2a3a;border-color:#e4edf9;box-shadow:0 2px 0 #3a4658}
  .card.down{transform:translateY(3px);filter:brightness(1.12)}
  .card .bar{position:absolute;left:4px;right:4px;bottom:0;height:6px;background:rgba(16,10,6,.72);border-radius:0 0 6px 6px;overflow:hidden}
  .card .bar i{display:block;height:100%;width:0;background:linear-gradient(90deg,#ffd166,#ff8ad8);transition:width .25s}
  .card .bar.ok i{background:linear-gradient(90deg,#8df0a8,#ffd166)}
  .card:active{transform:translateY(4px);box-shadow:0 0 0 #120c09, inset 0 2px 0 rgba(255,220,150,.4)}
  .card.hit{animation:cardHit .16s ease-out}
  @keyframes cardHit{0%{filter:brightness(1.55)}100%{filter:none}}
  .card.dis{filter:grayscale(1) brightness(.55) contrast(.92)}
  .card.dis .ct{background:#5a657a;border-color:#8a94a8}

  /* ===== 彈層 ===== */
  .ovl{
    position:absolute;inset:0;display:flex;align-items:center;justify-content:center;
    background:rgba(6,10,20,.8);-webkit-backdrop-filter:blur(5px);backdrop-filter:blur(5px);
    padding:20px;z-index:7;transition:opacity .25s;
    overflow-y:auto;-webkit-overflow-scrolling:touch;   /* 細屏時成個彈層可以捲，掣唔會跌出畫面 */
  }
  .ovl > .sheet,.ovl > .res{margin:auto;flex:none}
  .ovl.hide{opacity:0;pointer-events:none}
  .sheet,.res{
    width:100%;background:linear-gradient(180deg,#22304a,#151e30);border:3px solid #0c111c;border-radius:20px;
    padding:18px 16px 16px;box-shadow:0 8px 0 rgba(0,0,0,.35), inset 0 2px 0 rgba(255,255,255,.08);
  }
  .sheet .ttl2{
    font-size:26px;font-weight:900;letter-spacing:2px;text-align:center;color:#ff5a97;
    -webkit-text-stroke:2.5px #2a0a18;paint-order:stroke fill;text-shadow:0 3px 0 #2a0a18;
  }
  .sheet .sub{font-size:11px;color:#a9b6cf;text-align:center;margin-top:6px;letter-spacing:1px;font-weight:700}
  .rules{margin:14px 0 4px;display:flex;flex-direction:column;gap:9px}
  .rule{display:flex;gap:9px;align-items:flex-start;font-size:12px;line-height:1.5;color:#d5e0f5}
  .rule .ri{
    flex:none;width:20px;height:20px;border-radius:6px;background:#ffd166;color:#2a1b00;
    font-size:12px;font-weight:900;display:grid;place-items:center;margin-top:1px;border:2px solid #0c111c;
  }
  .rule b{color:#fff}
  .picks{display:flex;gap:8px;margin:12px 0 2px}
  .pick{
    flex:1;padding:9px 0;border-radius:11px;border:3px solid #0c111c;cursor:pointer;font-family:inherit;
    font-size:13.5px;font-weight:900;color:#b8c6e0;background:#26334b;box-shadow:0 3px 0 #0c111c;
  }
  .pick.on{background:linear-gradient(180deg,#ffe27a,#ffb21f);color:#3a2200;box-shadow:0 3px 0 #a86a00}
  .sheet button,.res button{
    margin-top:14px;width:100%;padding:14px 0;border-radius:14px;border:3px solid #0c111c;cursor:pointer;font-family:inherit;
    font-size:16px;font-weight:900;letter-spacing:2px;color:#3a2200;
    background:linear-gradient(180deg,#ffe27a,#ffb21f);box-shadow:0 5px 0 #a86a00, inset 0 2px 0 rgba(255,255,255,.55);
  }
  .sheet button:active,.res button:active{transform:translateY(4px);box-shadow:0 1px 0 #a86a00}

  #count{background:rgba(6,10,20,.3);-webkit-backdrop-filter:none;backdrop-filter:none}
  #countTxt{
    font-size:100px;font-weight:900;color:#ffe066;letter-spacing:2px;
    -webkit-text-stroke:5px #2a0a18;paint-order:stroke fill;text-shadow:0 8px 0 rgba(42,10,24,.55);
  }
  #countTxt.pulse{animation:cnt .45s ease-out}
  @keyframes cnt{0%{transform:scale(1.6);opacity:0}30%{opacity:1}100%{transform:scale(1);opacity:1}}

  .res .tag{font-size:11px;color:#a9b6cf;letter-spacing:1.5px;font-weight:800}
  .res h2{margin:5px 0 4px;font-size:28px;font-weight:900;letter-spacing:1px}
  .res h2.win{color:#7ee6a8;-webkit-text-stroke:2.5px #0c2a18;paint-order:stroke fill}
  .res h2.lose{color:#ff8f8f;-webkit-text-stroke:2.5px #2a0a0a;paint-order:stroke fill}
  .res .why{font-size:12.5px;color:#d5e0f5;line-height:1.5;margin-bottom:10px}
  .rank{display:flex;flex-direction:column;gap:5px;margin:8px 0 12px}
  .rk{display:flex;align-items:center;gap:8px;font-size:12.5px;color:#e3ecfb;background:rgba(255,255,255,.06);border-radius:10px;padding:6px 10px}
  .rk .m{flex:none;width:24px;height:24px;border-radius:50%;display:grid;place-items:center;font-size:12px;font-weight:900;background:#33415f;color:#cfe0ff;border:2px solid #0c111c}
  .rk.top1 .m{background:#ffd166;color:#3a2a00}
  .rk.me{outline:2px solid rgba(255,224,102,.75)}
  .rk .n{flex:1;font-weight:800}
  .rk .t{font-variant-numeric:tabular-nums;font-weight:800}
  .stat{display:flex;justify-content:space-between;align-items:center;padding:7px 0;border-bottom:1px dashed #2f3d58;font-size:13px}
  .stat span:first-child{color:var(--muted)}
  .stat b{font-variant-numeric:tabular-nums}
  .res button{color:#fff;background:linear-gradient(180deg,#5a90ff,#2b5fd6);box-shadow:0 5px 0 #16337e, inset 0 2px 0 rgba(255,255,255,.35)}
  .res button:active{box-shadow:0 1px 0 #16337e}
  .res #againMatch{margin-top:10px;padding:12px 0;font-size:15px;letter-spacing:1.5px;background:linear-gradient(180deg,#ff8b6b,#d93f2b);box-shadow:0 5px 0 #7a1d12, inset 0 2px 0 rgba(255,255,255,.3)}
  .res #againMatch:active{box-shadow:0 1px 0 #7a1d12}
  #lobbySub{margin-top:4px;font-size:10.5px;font-weight:700;color:#9fb4de}
  #lobbyCd.bump{animation:lobbyBump .45s ease-out}
  @keyframes lobbyBump{0%{transform:scale(1.28);color:#7dffb0}100%{transform:scale(1);color:#ffe27a}}
  /* 重新整理 / 新版本提醒 */
  #refreshBtn{background:linear-gradient(180deg,#3fc8ff,#1b72c8)}
  #refreshBtn.newVer{background:linear-gradient(180deg,#6bffb8,#14a85b);animation:verBtnPulse .8s ease-in-out infinite alternate}
  #startRefreshBtn{margin-top:8px !important;padding:9px 0 !important;min-height:40px;font-size:13px !important;letter-spacing:1px !important;
    color:#d8e8ff !important;background:linear-gradient(180deg,#2d3d5c,#1c2940) !important;box-shadow:0 3px 0 #0c111c !important}
  #verBanner{
    position:absolute;left:12px;right:12px;top:52px;z-index:30;min-height:46px;border-radius:14px;cursor:pointer;
    display:flex;align-items:center;justify-content:center;gap:8px;padding:8px 12px;text-align:center;
    font-size:14px;font-weight:900;letter-spacing:.5px;color:#122406;line-height:1.3;
    background:linear-gradient(180deg,#a4ff7a,#3fd36b);border:3px solid #0c3316;
    box-shadow:0 0 0 3px rgba(120,255,150,.35),0 6px 20px rgba(0,0,0,.45);
    animation:verBannerGlow 1.1s ease-in-out infinite alternate;
  }
  #verBanner.hide{display:none}
  @keyframes verBannerGlow{from{box-shadow:0 0 0 2px rgba(120,255,150,.25),0 6px 16px rgba(0,0,0,.4)}to{box-shadow:0 0 0 6px rgba(150,255,180,.55),0 8px 26px rgba(0,0,0,.5)}}
</style>
</head>
<body>
<div id="phone">
  <header>
    <div class="ttl">王國大亂鬥</div>
    <div class="hud-mid">
      <span class="lbl">兵力</span>
      <span class="big" id="myTroops">13</span><span class="capLbl" id="capLbl">/150</span>
      <span class="rate" id="prod">+1.4/秒</span>
    </div>
    <div class="chip goldChip" id="goldChip" title="金幣：殺敵／佔城獲得，用嚟撳底部三張卡升級同放魔法">💰 <span id="goldTxt">0</span></div>
    <div class="chip" id="timer">03:00</div>
    <button class="rbtn" id="taunt" title="挑釁">😂</button>
    <button class="rbtn" id="snd" title="聲音">🔊</button>
    <button class="rbtn" id="refreshBtn" title="重新整理載入最新版本">🔄</button>
  </header>

  <main id="stage">
    <canvas id="cv"></canvas>
    <div id="demonSky"></div>
    <div id="labels"></div>
    <div id="selbox"></div>
    <div id="eliteWrap"><div id="eliteBar"><i></i></div><div id="eliteTxt">精英充能 0/12</div></div>
    <div id="sqChip">兵團 0 兵 · 撳目的地指揮</div>
    <div id="deadOverlayBar">💀 你已陣亡 · 灰階觀戰中</div>
    <div id="netTag"></div>
    <button id="netLeaveBtn" title="斷開多人連線，轉回單機">🔌 斷線</button>
    <div id="ticker"></div>
    <div id="pill">★全選 → 撳／拖去目的地指揮 · 單指移圖 · 雙指縮放</div>
    <div id="alert"></div>
    <div id="cmdBar">
      <button class="tool" id="bAll" title="全選所有兵：行到一齊自動合成一隊">★ 全選</button>
      <button class="tool" id="bForm" title="切換排兵：整齊 / 箭嘴 / 圓形">▦ 整齊</button>
    </div>
    <div id="skills">
      <button class="sk" id="skTower" title="建防衛箭塔（只可起喺自己城堡範圍內，可升級）">🗼<small id="towerCostTag">20💰</small></button>
      <button class="sk" id="skWall" title="建城牆：擋住敵兵，可起喺自己城堡範圍內">🧱<small id="wallCostTag">8💰</small></button>
      <button class="sk" id="skUpg" title="兵種升級"><span>⬆</span><small style="position:absolute;bottom:-10px;left:50%;transform:translateX(-50%);font-size:9px;font-weight:900;background:rgba(14,18,28,.92);color:#ffe27a;border-radius:7px;padding:0 4px;line-height:14px;white-space:nowrap;pointer-events:none">升級</small></button>
      <div id="magicMenu" class="hide"></div>
    </div>
    <button id="superUltBtn" class="hide" type="button"><span class="suIcon">❄️</span><span><b>超級大招</b><small>只傷敵人 · 撳我發動！</small></span></button>
    <div id="ultBox" class="ultHide">
      <div class="ultTtl">🔥 大招就緒 · 二選一</div>
      <div class="ultBtns">
        <button class="ultBtn" id="ultSprint" title="急行令：3.5 秒全軍加速 50%＋攻速提升">⚡ 急行令<small>3.5秒全軍加速</small></button>
        <button class="ultBtn" id="ultGuard" title="護城：4 秒全城減傷＋即時回血">🛡 護城<small>4秒減傷＋回血</small></button>
      </div>
    </div>
    <div id="evoFlash"></div>
    <div id="weirdBanner"></div>
    <div id="orderBar"></div>
  </main>
  <div id="inkOverlay" class="hide"><div id="inkTip">🦑 被墨魚汁遮住咗！<small>快啲用手撳墨汁抹乾淨佢！</small></div></div>

  <footer id="handFooter">
    <div id="elixirRow"><span id="elixirDrop">💰</span><div id="elixirTrack"><i id="elixirFill"></i></div><b id="elixirNum">0</b><span id="nextPeek">下張</span></div>
    <div class="cards" id="spellHand"></div>
  </footer>

  <div id="start" class="ovl">
    <div class="sheet">
      <div class="ttl2">王國大亂鬥</div>
      <div class="sub">3 分鐘 · 控兵 · 多人同房</div>
      <div class="netrow"><span>你嘅名</span><input id="nameIn" maxlength="8" placeholder="玩家" autocomplete="off"></div>
      <div id="lobby" class="hide"><div id="lobbyCd"></div><div id="lobbySub">純真人對戰（冇電腦 AI）· 新玩家加入會重新倒數 10 秒</div><div id="lobbyNames"></div><button id="lobbyLeaveBtn" type="button">🔌 斷線離開房間</button></div>
      <div class="btnrow">
        <button id="share">🔗 分享連結</button>
        <button id="autoBtn">🎲 自動配對</button>
      </div>
      <button id="startRefreshBtn" type="button">🔄 重新整理（載入最新版本）</button>
      <div class="rules">
        <div class="rule"><span class="ri">1</span><div><b>自動出兵</b>　三種兵會<b>自己喺主城外定時生成</b>（開頭約 2 秒一隻，中段 1.5 秒，最後 1 分鐘 1 秒），每人最多 <b>150 隻</b>；你只需要專心<b>控兵</b>！</div></div>
        <div class="rule"><span class="ri">2</span><div><b>★全選指揮</b>　一撳揀晒全部兵團，撳地全部一齊去同一點；撳單隊兵仔＝單選嗰隊；▦整齊／➤箭嘴／◯圓形排陣</div></div>
        <div class="rule"><span class="ri">3</span><div><b>💰 執幣建塔升級</b>　小兵陣亡會<b>爆金幣落地</b>，兵行過去就執到（任何人嘅兵都執得！），佔城再爆 <b>5 個金幣</b>！右側 <b>🗼</b> 建箭塔、<b>⬆</b> 升級兵種</div></div>
        <div class="rule"><span class="ri">4</span><div><b>⚡ 賽亞人進化</b>　同一兵團入面同款兵滿 <b>20 隻</b>會自動 1.5 秒金光變身合成 1 隻<b>高級大兵</b>；再儲滿 <b>5 隻高級大兵</b>合成 1 隻<b>終極神兵</b>！</div></div>
        <div class="rule"><span class="ri">5</span><div><b>🃏 拖卡法術＋超級大招</b>　底部 <b>4 張法術卡直接拖落場地</b>（用完自動隨機補新卡）；<b>每 1 分鐘</b>隨機 1 人抽中全圖超級大招，<b>只影響別人</b>！</div></div>
        <div class="rule"><span class="ri">6</span><div><b>👑 中央魔皇召喚</b>　兵企喺中央召喚圈會慢慢填滿，填滿 <b>30 秒</b>（期間冇死兵）魔皇由天而降、天變黑，可用 <b>遠程法術</b>，指揮 <b>60 秒</b>（一局一次）。3 分鐘後 <b>DEATH MATCH</b>：唔再生兵、速度 ×2</div></div>
        <div class="rule"><span class="ri">7</span><div><b>🛸 怪事連連・計分</b>　隨機 UFO 吸人傳送、殭屍咬兵、隕石雨、龍捲風、暴走小黃雞生金蛋！<b>時間到未分勝負就比殺敵數</b>（法術同塔都唔傷城堡血）</div></div>
      </div>
      <div class="netrow"><span>多人房號</span><input id="roomIn" maxlength="8" placeholder="留空＝單機" autocomplete="off"><button id="netJoin">連線</button></div>
      <div class="netrow srow hide"><span>Supabase</span><input id="sbUrl" placeholder="https://xxx.supabase.co" autocomplete="off"><input id="sbKey" placeholder="anon key" autocomplete="off"><button id="sbSave">存</button></div>
      <div id="netStat"></div>
      <button id="ready">準備開戰</button>
    </div>
  </div>

  <div id="verBanner" class="hide" role="button">✨ 有新版本推出！撳呢度重新整理更新</div>

  <div id="count" class="ovl hide"><div id="countTxt">3</div></div>

  <div id="over" class="ovl hide">
    <div id="overRays" class="hide"></div>
    <div class="res">
      <div id="ovCrown" class="hide">👑</div>
      <div class="tag" id="ovTag">時間到</div>
      <h2 id="ovTitle">你贏咗！</h2>
      <div class="why" id="ovWhy"></div>
      <div id="ovWinnerBox" class="hide"></div>
      <div class="rank" id="ovRank"></div>
      <div id="ovStats"></div>
      <button id="again">再嚟一局（原班人馬）</button>
      <button id="againMatch">🔌 離開本房 · 自動配對新對手</button>
      <button id="overLeave" type="button" style="background:linear-gradient(180deg,#c8d4e4,#8b9bb4);color:#182234;box-shadow:0 4px 0 #4b5568">🏠 完全斷線 · 返回主選單</button>
    </div>
  </div>

  <div id="towerPanel" class="ovl hide">
    <div class="sheet deckBox">
      <div class="deckHead"><span>🗼 箭塔</span><button class="deckCloseBtn" id="towerClose" type="button">✕</button></div>
      <div class="deckSub" id="towerLvTxt">Lv1 防衛箭塔</div>
      <div id="towerStats"></div>
      <button id="towerUpgBtn" type="button">⬆ 升級</button>
    </div>
  </div>

  <div id="upgPanel" class="hide">
    <div class="deckBox">
      <div class="deckHead"><span>⬆</span><button class="deckCloseBtn" id="upgClose" type="button">✕</button></div>
      <div id="upgGold">💰 0</div>
      <div id="upgStatInfo" style="text-align:center;font-size:11.5px;color:#cfe0ff;line-height:1.5"></div>
      <div class="cards" id="upgCards">
<button class="card" data-t="sword">
        <span class="art"><svg viewBox="0 0 64 64">
          <g stroke="#2a1a12" stroke-width="2.6" stroke-linejoin="round">
            <path d="M17 57h30l-3-13H20z" fill="#e05845"/>
            <path d="M20 44h24v-8H20z" fill="#b93d35"/>
            <circle cx="32" cy="30" r="15" fill="#ffdcb8"/>
            <path d="M16 29c0-11 7-17 16-17s16 6 16 17l-4-3H20z" fill="#d7e2ef"/>
            <path d="M30 12c0-6 4-8 6-9-1 4 1 5 4 6-4 1-5 4-5 7z" fill="#ffd166"/>
            <path d="M22 29h20v5H22z" fill="#66758c"/>
            <circle cx="26" cy="32" r="3.4" fill="#fff"/><circle cx="38" cy="32" r="3.4" fill="#fff"/>
            <circle cx="26.5" cy="32.5" r="1.7" fill="#221c26" stroke="none"/><circle cx="38.5" cy="32.5" r="1.7" fill="#221c26" stroke="none"/>
            <path d="M23 26l6 2M41 26l-6 2" stroke="#2a1a12" stroke-width="2.4"/>
            <path d="M28 39h8l-4 3z" fill="#9a5a48"/>
            <circle cx="14" cy="49" r="10" fill="#c98a3c"/><circle cx="14" cy="49" r="6" fill="#f2c25c"/><circle cx="14" cy="49" r="2.4" fill="#fff1c2"/>
            <path d="M48 20l5-10 4 3-5 10z" fill="#f2f6fc"/><path d="M45 30l10-5" stroke="#e6a93c" stroke-width="4"/>
          </g>
        </svg></span>
        <span class="nm">劍士</span>
        <span class="ct">Lv1</span>
        <span class="price">20💰</span>
        <span class="bar"><i></i></span>
      </button>
<button class="card" data-t="arch">
        <span class="art"><svg viewBox="0 0 64 64">
          <g stroke="#2a1a12" stroke-width="2.6" stroke-linejoin="round">
            <path d="M19 57h26l-2-13H21z" fill="#3f8fd8"/>
            <circle cx="32" cy="30" r="14" fill="#ffdcb8"/>
            <path d="M15 33c0-14 7-22 17-22s17 8 17 22l-5-5H20z" fill="#2f9e5b"/>
            <path d="M38 13l9-7-3 10z" fill="#ffd166"/>
            <circle cx="26" cy="32" r="3.4" fill="#fff"/><circle cx="38" cy="32" r="3.4" fill="#fff"/>
            <circle cx="26.5" cy="32.5" r="1.7" fill="#221c26" stroke="none"/><circle cx="38.5" cy="32.5" r="1.7" fill="#221c26" stroke="none"/>
            <path d="M23 26l6 2M41 26l-6 2" stroke="#2a1a12" stroke-width="2.4"/>
            <path d="M28 39h8l-4 3z" fill="#9a5a48"/>
            <path d="M50 13c-9 10-9 28 0 38" fill="none" stroke="#8a5a3c" stroke-width="4.5"/>
            <path d="M50 13v38" stroke="#efe5cf" stroke-width="1.8"/>
            <path d="M46 32h13" stroke="#c9a55e" stroke-width="3"/>
            <path d="M13 24l-3 16" stroke="#8a5a3c" stroke-width="5"/>
            <path d="M9 20l-3 5 5 1z" fill="#ffd166"/>
          </g>
        </svg></span>
        <span class="nm">弓兵</span>
        <span class="ct">Lv1</span>
        <span class="price">20💰</span>
        <span class="bar"><i></i></span>
      </button>
<button class="card" data-t="pike">
        <span class="art"><svg viewBox="0 0 64 64">
          <g stroke="#2a1a12" stroke-width="2.6" stroke-linejoin="round">
            <path d="M19 57h26l-2-13H21z" fill="#46a86b"/>
            <circle cx="32" cy="30" r="14" fill="#ffdcb8"/>
            <path d="M16 30c0-11 7-17 16-17s16 6 16 17l-3-3H19z" fill="#9fb2c4"/>
            <path d="M30 13c2-6 6-7 9-8-2 4 0 6 3 7-4 1-6 3-6 6z" fill="#e0564a"/>
            <circle cx="26" cy="32" r="3.4" fill="#fff"/><circle cx="38" cy="32" r="3.4" fill="#fff"/>
            <circle cx="26.5" cy="32.5" r="1.7" fill="#221c26" stroke="none"/><circle cx="38.5" cy="32.5" r="1.7" fill="#221c26" stroke="none"/>
            <path d="M23 26l6 2M41 26l-6 2" stroke="#2a1a12" stroke-width="2.4"/>
            <path d="M28 39h8l-4 3z" fill="#9a5a48"/>
            <path d="M50 59L50 10" stroke="#a98a5a" stroke-width="4"/>
            <path d="M50 3l5 8-5 4-5-4z" fill="#e8eef7"/>
            <path d="M50 16l9 4-9 5z" fill="#ffd166"/>
          </g>
        </svg></span>
        <span class="nm">槍兵</span>
        <span class="ct">Lv1</span>
        <span class="price">20💰</span>
        <span class="bar"><i></i></span>
      </button></div>
    </div>
  </div>
</div>

<script>
/* 手機診斷：任何 JS 錯誤直接顯示喺畫面頂（紅色橫條，可撳關閉） */
(function(){
  var box = null;
  function showErr(msg){
    try {
      if (!box){
        box = document.createElement('div');
        box.style.cssText = 'position:fixed;top:0;left:0;right:0;z-index:99999;background:#b00020;color:#fff;font:11px/1.35 monospace;padding:6px 8px;max-height:42%;overflow:auto;word-break:break-all;white-space:pre-wrap;';
        box.onclick = function(){ if (box) { box.parentNode.removeChild(box); box = null; } };
        (document.body || document.documentElement).appendChild(box);
      }
      box.textContent = '⚠ ' + msg + '\n（撳一下呢個紅色橫條可以關閉）';
    } catch (e) {}
  }
  window.showErrOverlay = showErr;
  window.addEventListener('error', function(e){
    showErr((e.message || 'error') + ' @ ' + (e.filename || '') + ':' + (e.lineno || '?'));
  });
  window.addEventListener('unhandledrejection', function(e){
    showErr('promise: ' + (e.reason && (e.reason.stack || e.reason.message) || String(e.reason)));
  });
})();
</script>
<script>//__SUPA_UMD__</script>
<script type="module">
/* Three.js r149 ES module：以 Blob URL 動態 import，保留單檔 + file:// 可直開 */
const __THREE_SRC__ = //__THREE_MODULE__;
const THREE = await import(URL.createObjectURL(new Blob([__THREE_SRC__], { type: 'text/javascript' })));
(function(){
'use strict';
const $ = id => document.getElementById(id);
const stage = $('stage'), labelsEl = $('labels'), tickerEl = $('ticker'), alertEl = $('alert'), pillEl = $('pill');
const cv = $('cv');

/* ================= 資料：6 / 10 國等距Ring + 中立城堡 ================= */
const NAMES = ['你','阿明','阿Jen','細強','阿May','大頭文','肥仔強','阿婆','加盟主','小美女'];
const HEX   = [0xff5b6e,0x4dabf7,0xffd43b,0x69db7c,0xda77f2,0x38d9a9,0xff922b,0x74c0fc,0xf783ac,0xa9e34b];
const CSS   = ['#ff5b6e','#4dabf7','#ffd43b','#69db7c','#da77f2','#38d9a9','#ff922b','#74c0fc','#f783ac','#a9e34b'];
const GRAY  = 0x9aa7bb;

const DIST = 6.0;                       // 城距 ×3：拉開城市距離，行軍先有操作空間
let N = 10, R = 10.20, FIT_HALF_W = 12.50, LAY = [], NLAY = [], SC = DIST;
function buildLayout(n){
  N = n;
  R = (n === 10 ? 5.10 : 3.90) * DIST;
  /* 預設視野維持返 v19 手感（絕對單位），唔跟地圖 ×3 放大 — 想睇遠啲用雙指縮放 */
  FIT_HALF_W = (n === 10 ? 6.25 : 4.62) * 2.0;
  SC = 2.0;                               /* 地面元素／tap 半徑保持兵團尺度 */
  LAY = []; NLAY = [];
  for (let i = 0; i < n; i++){
    const a = Math.PI / 2 + i * Math.PI * 2 / n;
    LAY.push([+(Math.cos(a) * R).toFixed(3), +(Math.sin(a) * R).toFixed(3)]);
  }
  const nc = n === 10 ? 5 : 4;
  const nr = (n === 10 ? 2.55 : 2.20) * DIST;
  for (let i = 0; i < nc; i++){
    const a = Math.PI / 2 + (i + 0.5) * Math.PI * 2 / nc;
    NLAY.push([+(Math.cos(a) * nr).toFixed(3), +(Math.sin(a) * nr).toFixed(3)]);
  }
}
buildLayout(10);

/* 易贏節奏：玩家產兵快、攻城痛、守軍出得少；AI 稍慢 */
const ROUND = 180, SPEEDM = 2.15;
const GROUND = 0.02, DETECT = 2.6, DETECT_PLAYER = 2.30, COUNTER = 1.5, SQUAD = 5, MAXENT = 8, US = 1.85;
/* 兵數無上限：玩法改咗，按住卡 0.1 秒連發出兵 */
const HP_KINGDOM = 50, HP_NEUTRAL = 22, SALLY_MAX = 6, CITY_DMG = 0.72, HP_REGEN = 0.6;
const PLAYER_RATE = 1.10, AI_RATE = 1.02, NEUT_RATE = 0.55;
const FORMS = [
  { id: 'line',   icon: '▦', name: '整齊', desc: '整齊排列' },
  { id: 'wedge',  icon: '➤', name: '箭嘴', desc: '箭嘴形狀' },
  { id: 'circle', icon: '◯', name: '圓形', desc: '圓形包围' }
];
const PROD = { sword: 0.455, arch: 0.455, pike: 0.455 };  /* 每種兵基準 2 秒一隻；分段加速見 update() 內 spawnMult */
const RATE_SUM = PROD.sword + PROD.arch + PROD.pike;
const T = {
  sword:  { name:'劍士', icon:'⚔', short:'劍', hp:22, dmg:10, range:0.54, spd:1.05, cd:0.95, ranged:false, beats:'arch' },
  arch:   { name:'弓兵', icon:'🏹', short:'弓', hp:16, dmg:7,  range:4.60, spd:0.70, cd:1.25, ranged:true,  beats:'pike' },
  pike:   { name:'槍兵', icon:'🔱', short:'槍', hp:28, dmg:9,  range:0.62, spd:0.80, cd:1.08, ranged:false, beats:'sword' },
  militia:{ name:'民兵', icon:'🛡', short:'民', hp:24, dmg:8,  range:0.54, spd:0.70, cd:1.00, ranged:false, beats:null }
};
const TYPEKEYS = ['sword','arch','pike'];

/* ================= 兵力上限 / 金幣 / 兵種升級 ================= */
const MAX_PLAYER_UNITS = 150;             /* 每人一局最多 150 隻存活兵 */
const GOLD_KILL = 1;                      /* 每殺 1 隻敵兵得 1 金 */
const GOLD_CITY = 10;                     /* 攻陷 1 座中立／敵城得 10 金 */
const GOLD_KINGDOM = 20;                  /* 滅國額外 20 金 */
const UPG_MAX = 5;                        /* 每項 Lv1～Lv5 */
const UPG_COST = [0, 20, 35, 55, 80];     /* 升到 Lv2..5 嘅價錢 */
const UPG_STATS = [
  { id:'atk', icon:'⚔', name:'攻擊', desc:'傷害 +22%/級' },
  { id:'def', icon:'🛡', name:'防禦', desc:'減傷 +18%／血量 +15% 每級' },
  { id:'spd', icon:'👟', name:'速度', desc:'移速 +12%／攻速 +6% 每級' }
];
const UPG_STAT_IDS = ['atk','def','spd'];

/* ================= 階段進化：20 小兵→高級大兵；5 大兵→終極大兵（1.5 秒變身） ================= */
const EVO_T1_NEED = 20, EVO_T2_NEED = 5, EVO_DUR = 1.5;
const TIER_TROOPS = [1, 20, 100];         /* 計傷／權重 */
const TIER_HP = [1, 1.3, 1.5];            /* 高級血量倍率（20*1.3=26倍、100*1.5=150倍） */
const TIER_DMG = [1, 1.15, 1.35];         /* 高級攻擊倍率 */
const TIER_SPD = [1, 0.96, 0.88];         /* 大兵行軍速度 */
const TIER_SCALE = [1, 1.68, 2.8];        /* 體型倍率 */
const TIER_GOLD = [1, 8, 25];             /* 擊殺獎金（金幣） */
const TIER_NAME = {
  sword: ['劍士', '聖光劍士', '無雙劍神'],
  arch:  ['弓兵', '神射手', '射日弓神'],
  pike:  ['槍兵', '龍槍衛', '戰龍槍神']
};
const ULT_NEED = 40;                      /* 急行令／護城共用 40 殺能量（二選一） */
const ults = [];
function ultOf(slot){ if (!ults[slot]) ults[slot] = { charge: 0 }; return ults[slot]; }
const SPELLS = {
  fire: { name: '火球', icon: '🔥', cost: 10, dps: 28, dur: 4.0, radius: 2.9, cast: 1.2, color: 0xff5228, rar: 1, stars: 3, desc: '火圈燒4秒持續傷敵兵' },
  ice:  { name: '冰凍', icon: '🧊', cost: 8,  radius: 2.9, freeze: 4.0, dur: 4.0, cast: 1.2, color: 0x9fdcff, rar: 0, stars: 2, desc: '冰住敵兵4秒唔准郁' },
  bolt: { name: '雷電', icon: '⚡', cost: 12, dmg: 95, radius: 2.7, cast: 1.2, color: 0xfff2a8, rar: 1, stars: 3, desc: '一擊95雷擊重傷敵兵' },
  poison: { name: '毒液池', icon: '🧪', cost: 9, radius: 3.1, dps: 16, dur: 6.0, cast: 1.0, color: 0x6ee04a, rar: 0, stars: 2, desc: '綠毒池6秒慢慢毒敵兵' },
  heal:   { name: '治療雨', icon: '💚', cost: 10, radius: 3.3, dur: 0.8, cast: 0.8, color: 0x5ef29b, rar: 0, stars: 2, desc: '己方兵即回40%最大血量' },
  invis:  { name: '隱身術', icon: '👻', cost: 9, radius: 3.3, dur: 0.8, cast: 0.8, color: 0xcfe6ff, rar: 0, stars: 2, desc: '己方兵隱身6秒敵人唔識打' },
  rage:   { name: '狂暴術', icon: '🦁', cost: 11, radius: 3.2, dur: 0.8, cast: 0.8, color: 0xff7043, rar: 1, stars: 3, desc: '己方兵7秒攻速+50%移速+38%' },
  arrows: { name: '箭雨', icon: '🏹', cost: 12, radius: 4.0, dur: 1.2, cast: 1.0, color: 0xffd28a, rar: 1, stars: 3, desc: '大範圍3波箭雨掃射敵兵' },
  tornadoS: { name: '龍捲風', icon: '🌪️', cost: 14, radius: 3.3, dur: 4.5, cast: 1.0, color: 0xb8e6ff, rar: 2, stars: 4, desc: '旋轉4.5秒捲起拋散敵兵' },
  chain:  { name: '連鎖電', icon: '🔗', cost: 15, radius: 4.8, dur: 0.6, cast: 0.9, color: 0xfff27a, rar: 2, stars: 4, desc: '閃電連劈最多20個敵兵' },
  meteorS:{ name: '隕石天降', icon: '☄️', cost: 18, radius: 3.8, dur: 1.4, cast: 1.6, color: 0xff6a2a, rar: 3, stars: 5, desc: '巨隕石72重擊＋殘火燃燒' },
  blackhole: { name: '黑洞引力', icon: '🕳️', cost: 20, radius: 4.8, dur: 4.0, cast: 1.0, color: 0x9b5cff, rar: 2, stars: 5, desc: '4秒將周圍敵兵吸埋一舊' },
  earthquake: { name: '大地震', icon: '🌋', cost: 22, radius: 5.2, dur: 1.4, cast: 1.3, color: 0xffb84d, rar: 3, stars: 5, desc: '3波震波重傷兼震飛敵兵' }
};
const SPELLKEYS = ['fire', 'ice', 'bolt'];
const RARITY = [
  { name: '普通', col: '#b8c7dc', bg: 'linear-gradient(180deg,#6d809c,#3b4a63)' },
  { name: '稀有', col: '#ffab4a', bg: 'linear-gradient(180deg,#a8702c,#5c3812)' },
  { name: '史詩', col: '#d38bff', bg: 'linear-gradient(180deg,#7e3fc2,#3e186b)' },
  { name: '傳奇', col: '#ffe066', bg: 'linear-gradient(180deg,#d49b22,#7a4c05)' }
];
/* 13 張法術卡池：底手牌 4 張循環抽牌，牌庫可隨時換卡 */
const CARD_POOL = ['fire', 'ice', 'bolt', 'poison', 'heal', 'rage', 'arrows', 'invis', 'tornadoS', 'chain', 'meteorS', 'blackhole', 'earthquake'];

/* ================= 聲音（WebAudio 合成） ================= */
const Snd = (function(){
  let ac = null, master = null, muted = false, noiseBuf = null, lastHit = 0, lastCard = 0, lastAlarm = 0;
  function ensure(){
    if (!ac){
      const AC = window.AudioContext || window.webkitAudioContext;
      if (!AC) return;
      ac = new AC();
      master = ac.createGain(); master.gain.value = 0.55; master.connect(ac.destination);
      const n = Math.floor(ac.sampleRate * 0.4);
      noiseBuf = ac.createBuffer(1, n, ac.sampleRate);
      const d = noiseBuf.getChannelData(0);
      for (let i = 0; i < n; i++) d[i] = Math.random() * 2 - 1;
    }
    if (ac.state === 'suspended') ac.resume();
  }
  function tone(f0, f1, dur, type, vol, delay){
    if (!ac || muted) return;
    const t0 = ac.currentTime + (delay || 0);
    const o = ac.createOscillator(), g = ac.createGain();
    o.type = type || 'sine';
    o.frequency.setValueAtTime(Math.max(f0, 1), t0);
    if (f1) o.frequency.exponentialRampToValueAtTime(Math.max(f1, 1), t0 + dur);
    g.gain.setValueAtTime(0.0001, t0);
    g.gain.exponentialRampToValueAtTime(Math.max(vol || 0.2, 0.001), t0 + 0.012);
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
    o.connect(g); g.connect(master);
    o.start(t0); o.stop(t0 + dur + 0.03);
  }
  function noise(dur, vol, freq, q, delay){
    if (!ac || muted) return;
    const t0 = ac.currentTime + (delay || 0);
    const s = ac.createBufferSource(); s.buffer = noiseBuf;
    const f = ac.createBiquadFilter(); f.type = 'bandpass'; f.frequency.value = freq; f.Q.value = q || 1;
    const g = ac.createGain();
    g.gain.setValueAtTime(vol || 0.2, t0);
    g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
    s.connect(f); f.connect(g); g.connect(master);
    s.start(t0); s.stop(t0 + dur + 0.02);
  }
  return {
    ensure: ensure,
    ctx: function(){ return ac; },
    out: function(){ return master; },
    toggle: function(){ muted = !muted; if (master) master.gain.value = muted ? 0 : 0.55; return muted; },
    click: function(){ tone(660, 520, 0.06, 'square', 0.1); },
    deny: function(){ tone(210, 150, 0.12, 'square', 0.12); },
    tick: function(){ tone(720, 720, 0.09, 'square', 0.12); },
    go: function(){ tone(520, 780, 0.12, 'triangle', 0.2); tone(780, 1040, 0.2, 'triangle', 0.2, 0.1); },
    card: function(t){
      const nw = performance.now();
      if (nw - lastCard < 90){ lastCard = nw; tone(620 + Math.random() * 240, 920, 0.04, 'triangle', 0.07); return; } /* 連發時輕聲短滴，避免轟耳 */
      lastCard = nw;
      if (t === 'sword'){ tone(520, 760, 0.09, 'triangle', 0.16); noise(0.07, 0.1, 2200, 3); }
      else if (t === 'arch'){ tone(880, 420, 0.1, 'triangle', 0.14); noise(0.06, 0.08, 3200, 4); }
      else { tone(180, 120, 0.14, 'sine', 0.22); noise(0.08, 0.1, 900, 2); }
    },
    drum: function(v){ tone(120, 55, 0.2, 'sine', v || 0.35); noise(0.28, 0.07, 500, 1); },
    alert: function(){ tone(480, 480, 0.18, 'sawtooth', 0.13); tone(360, 330, 0.26, 'sawtooth', 0.13, 0.17); },
    hit: function(){
      if (!ac || muted) return;
      const now = performance.now();
      if (now - lastHit < 80) return;
      lastHit = now;
      noise(0.08, 0.14, 1400 + Math.random() * 900, 2.5);
      tone(680 + Math.random() * 320, 240, 0.07, 'triangle', 0.08);
    },
    arrow: function(){ tone(900, 420, 0.07, 'triangle', 0.07); },
    slash: function(){ noise(0.13, 0.12, 2600, 2); tone(560, 260, 0.10, 'sawtooth', 0.07); },
    boom: function(){ tone(115, 42, 0.30, 'sine', 0.30); noise(0.26, 0.16, 620, 1.4); },
    capture: function(){ tone(523,523,0.12,'triangle',0.2,0); tone(659,659,0.12,'triangle',0.2,0.1); tone(784,784,0.2,'triangle',0.22,0.2); },
    win: function(){ [523,659,784,1046].forEach(function(f,i){ tone(f,f,0.18,'triangle',0.22,i*0.11); }); },
    lose: function(){ [420,340,260,180].forEach(function(f,i){ tone(f,f*0.9,0.2,'sawtooth',0.14,i*0.13); }); },
    taunt: function(){ tone(280, 620, 0.14, 'square', 0.14); },
    select: function(){ tone(740, 990, 0.05, 'triangle', 0.10); },
    summonStart: function(){ [392, 523, 659].forEach(function(f, i){ tone(f, f * 1.02, 0.14, 'triangle', 0.15, i * 0.09); }); noise(0.3, 0.05, 800, 2); },
    summonTick: function(p){ tone(560 + p * 460, 600 + p * 520, 0.08, 'triangle', 0.11); },
    summonReady: function(){ [523, 659, 784, 1046].forEach(function(f, i){ tone(f, f, 0.15, 'triangle', 0.2, i * 0.07); }); noise(0.35, 0.08, 500, 1.5); },
    formSwitch: function(){ tone(500, 320, 0.10, 'sawtooth', 0.10); tone(320, 500, 0.10, 'sawtooth', 0.08, 0.09); },
    eliteReady: function(){ [784, 988, 1319].forEach(function(f, i){ tone(f, f, 0.10, 'triangle', 0.18, i * 0.07); }); },
    cityAlarm: function(){
      const nw = performance.now();
      if (nw - lastAlarm < 2500) return;
      lastAlarm = nw;
      tone(430, 300, 0.28, 'sawtooth', 0.15); tone(300, 430, 0.28, 'sawtooth', 0.13, 0.26);
    },
    cityFall: function(){ tone(160, 40, 0.6, 'sine', 0.4); noise(0.5, 0.25, 300, 1); tone(220, 110, 0.5, 'sawtooth', 0.2, 0.1); },
    merge: function(){ tone(392, 392, 0.14, 'triangle', 0.2); tone(523, 523, 0.14, 'triangle', 0.2, 0.12); tone(659, 659, 0.14, 'triangle', 0.2, 0.24); tone(784, 1046, 0.3, 'triangle', 0.22, 0.36); noise(0.4, 0.2, 400, 1, 0.36); },
    fire: function(){ noise(0.3, 0.18, 900, 1); tone(300, 90, 0.35, 'sawtooth', 0.16); },
    boom: function(){ tone(150, 40, 0.4, 'sine', 0.4); noise(0.35, 0.3, 350, 1); },
    ice: function(){ tone(1200, 1800, 0.12, 'sine', 0.14); tone(1600, 2400, 0.14, 'sine', 0.12, 0.08); noise(0.2, 0.08, 4000, 6); },
    bolt: function(){ noise(0.18, 0.28, 2600, 3); tone(180, 60, 0.25, 'sawtooth', 0.22); },
    rally: function(){ tone(392, 392, 0.12, 'triangle', 0.18); tone(523, 523, 0.16, 'triangle', 0.18, 0.11); tone(659, 659, 0.22, 'triangle', 0.18, 0.24); },
    upgrade: function(){ tone(523, 523, 0.1, 'triangle', 0.18); tone(659, 659, 0.1, 'triangle', 0.18, 0.09); tone(784, 1046, 0.24, 'triangle', 0.22, 0.18); },
    cast: function(){ tone(220, 660, 0.85, 'sine', 0.14); tone(330, 880, 0.8, 'triangle', 0.09, 0.1); },
    /* 號角喇叭「嘟—嘟—嘟—嘟——」：雙振盪器微失諧 + 低通濾波掃頻（銅管音色） */
    horn: function(){
      ensure();
      if (!ac || muted) return;
      function brass(freq, dur, delay, vol, vib){
        const t0 = ac.currentTime + delay;
        const o1 = ac.createOscillator(), o2 = ac.createOscillator();
        o1.type = 'sawtooth'; o2.type = 'square';
        o1.frequency.setValueAtTime(freq * 0.97, t0); o1.frequency.exponentialRampToValueAtTime(freq, t0 + 0.03);
        o2.frequency.setValueAtTime(freq * 1.003, t0);
        if (vib){
          const lfo = ac.createOscillator(), lg = ac.createGain();
          lfo.frequency.value = 5.5; lg.gain.value = freq * 0.012;
          lfo.connect(lg); lg.connect(o1.frequency); lg.connect(o2.frequency);
          lfo.start(t0 + 0.08); lfo.stop(t0 + dur);
        }
        const lp = ac.createBiquadFilter(); lp.type = 'lowpass'; lp.Q.value = 2.2;
        lp.frequency.setValueAtTime(420, t0);
        lp.frequency.exponentialRampToValueAtTime(2600, t0 + 0.045);
        lp.frequency.exponentialRampToValueAtTime(1100, t0 + dur);
        const g = ac.createGain();
        g.gain.setValueAtTime(0.0001, t0);
        g.gain.exponentialRampToValueAtTime(vol, t0 + 0.018);
        g.gain.setValueAtTime(vol * 0.85, t0 + Math.max(0.03, dur - 0.05));
        g.gain.exponentialRampToValueAtTime(0.0001, t0 + dur);
        o1.connect(lp); o2.connect(lp); lp.connect(g); g.connect(master);
        o1.start(t0); o2.start(t0); o1.stop(t0 + dur + 0.02); o2.stop(t0 + dur + 0.02);
      }
      /* 經典騎兵號角節奏：嘟、嘟、嘟、嘟——（C5 C5 E5 G5 C6） */
      brass(523.25, 0.13, 0.00, 0.26, false);
      brass(523.25, 0.13, 0.17, 0.26, false);
      brass(659.25, 0.13, 0.34, 0.27, false);
      brass(783.99, 0.15, 0.51, 0.28, false);
      brass(1046.50, 0.55, 0.70, 0.30, true);
      brass(523.25, 0.55, 0.70, 0.18, true);   /* 底和弦撐住最後長音 */
    },
    evoCharge: function(dur){
      ensure();
      if (!ac || muted) return;
      tone(160, 980, dur || 1.4, 'sawtooth', 0.07);
      tone(240, 1320, dur || 1.4, 'triangle', 0.08, 0.05);
    },
    coin: function(){
      ensure();
      tone(1320, 1760, 0.07, 'sine', 0.12);
      tone(1760, 2093, 0.12, 'triangle', 0.10, 0.05);
    },
    ufo: function(){
      ensure();
      for (let i = 0; i < 6; i++) tone(420 + i * 120, 900 - i * 60, 0.16, 'sine', 0.09, i * 0.12);
    },
    weird: function(){
      ensure();
      tone(300, 900, 0.18, 'sawtooth', 0.1); tone(900, 300, 0.22, 'sawtooth', 0.1, 0.16);
      tone(523, 784, 0.16, 'triangle', 0.14, 0.3);
    },
    fanfare: function(){
      ensure();
      const seq = [523.25, 523.25, 523.25, 659.25, 783.99, 1046.5];
      seq.forEach(function(f, i){ tone(f, f, i === 5 ? 0.65 : 0.14, 'sawtooth', 0.16, i * 0.11); tone(f / 2, f / 2, i === 5 ? 0.65 : 0.14, 'triangle', 0.14, i * 0.11); });
      noise(0.6, 0.12, 2400, 1.4, 0.55);
    },
    evoPop: function(tier){
      ensure();
      noise(0.32, 0.28, 1800, 0.8);
      tone(220, 60, 0.35, 'sine', 0.35);
      const base = tier === 2 ? [523, 659, 784, 1046, 1318] : [440, 554, 659, 880];
      base.forEach(function(f, i){ tone(f, f * 1.02, 0.28, 'triangle', 0.22, i * 0.045); });
    }
  };
})();

/* ================= 背景音樂（WebAudio 合成，4 小節循環：C - Am - F - G） ================= */
const Music = (function(){
  let started = false, timer = null, step = 0, nextT = 0, mg = null;
  const BPM = 126, E = 60 / BPM / 2;
  const roots = [48, 45, 41, 43];
  const mel = [
    [72, 76, 79, 76, 72, 76, 79, 84],
    [69, 72, 76, 72, 69, 72, 76, 81],
    [65, 69, 72, 69, 65, 69, 72, 77],
    [67, 71, 74, 71, 67, 71, 74, 79]
  ];
  function mtof(m){ return 440 * Math.pow(2, (m - 69) / 12); }
  function note(freq, t, dur, type, vol, dest, f1){
    const ac = Snd.ctx();
    const o = ac.createOscillator(), g = ac.createGain();
    o.type = type;
    o.frequency.setValueAtTime(freq, t);
    if (f1) o.frequency.exponentialRampToValueAtTime(f1, t + dur);
    g.gain.setValueAtTime(0.0001, t);
    g.gain.exponentialRampToValueAtTime(vol, t + 0.015);
    g.gain.exponentialRampToValueAtTime(0.0001, t + dur);
    o.connect(g); g.connect(dest);
    o.start(t); o.stop(t + dur + 0.02);
  }
  function playStep(s, t){
    const bar = Math.floor(s / 8) % 4, k = s % 8;
    if (k % 2 === 0) note(mtof(roots[bar] + (k === 4 ? 7 : 0)), t, E * 1.5, 'triangle', 0.5, mg);
    note(mtof(mel[bar][k]), t, E * 0.9, 'triangle', 0.2, mg);
    if (k === 0 || k === 4) note(130, t, 0.13, 'sine', 0.45, mg, 55);
    if (k % 2 === 1) note(5200, t, 0.03, 'square', 0.03, mg);
  }
  return {
    start: function(){
      if (started) return;
      Snd.ensure();
      const ac = Snd.ctx();
      if (!ac) return;
      started = true;
      mg = ac.createGain(); mg.gain.value = 0.2; mg.connect(Snd.out());
      nextT = ac.currentTime + 0.15;
      timer = setInterval(function(){
        const c = Snd.ctx(); if (!c) return;
        const now = c.currentTime;
        if (nextT < now - 0.4) nextT = now + 0.05;
        while (nextT < now + 0.3){
          playStep(step, nextT);
          step = (step + 1) % 32;
          nextT += E;
        }
      }, 100);
    }
  };
})();

/* ================= 3D 基礎 ================= */
const GRAD = (function(){
  const d = new Uint8Array([72, 150, 255]);
  const t = new THREE.DataTexture(d, 3, 1, THREE.RedFormat);
  t.minFilter = t.magFilter = THREE.NearestFilter;
  t.needsUpdate = true;
  return t;
})();
const matCache = {};
function mat(hex){
  if (!matCache[hex]) matCache[hex] = new THREE.MeshToonMaterial({ color: hex, gradientMap: GRAD });
  return matCache[hex];
}
const tintCache = {};
function tintMat(hex){
  if (!tintCache[hex]) tintCache[hex] = new THREE.MeshToonMaterial({ color: hex, vertexColors: true, gradientMap: GRAD });
  return tintCache[hex];
}
const unitMat = new THREE.MeshToonMaterial({ vertexColors: true, gradientMap: GRAD });
const flatCache = {};
function flatTint(hex){
  if (!flatCache[hex]) flatCache[hex] = new THREE.MeshBasicMaterial({ color: hex, vertexColors: true });
  return flatCache[hex];
}
const flatVC = new THREE.MeshBasicMaterial({ vertexColors: true });
const outlineMat = new THREE.MeshBasicMaterial({ color: 0x16212e, side: THREE.BackSide });
function lighten(hex, a){
  const r = (hex >> 16) & 255, g = (hex >> 8) & 255, b = hex & 255;
  const f = function(v){ return Math.round(v + (255 - v) * a); };
  return (f(r) << 16) | (f(g) << 8) | f(b);
}
function shade(hex, k){
  const c = function(v){ return Math.max(0, Math.min(255, Math.round(v * k))); };
  return (c((hex >> 16) & 255) << 16) | (c((hex >> 8) & 255) << 8) | c(hex & 255);
}

/* 把多個幾何體 + 顏色合成一個帶 vertexColors 的 BufferGeometry（一個兵 = 一個 draw call） */
function mergeParts(parts){
  const pos = [], nor = [], col = [];
  const c = new THREE.Color();
  for (let i = 0; i < parts.length; i++){
    const p = parts[i];
    let g = p.geo.index ? p.geo.toNonIndexed() : p.geo.clone();
    if (p.m) g.applyMatrix4(p.m);
    g.computeVertexNormals();
    const pa = g.attributes.position.array, na = g.attributes.normal.array;
    c.setHex(p.color);
    for (let k = 0; k < pa.length; k += 3){
      pos.push(pa[k], pa[k+1], pa[k+2]);
      nor.push(na[k], na[k+1], na[k+2]);
      col.push(c.r, c.g, c.b);
    }
    g.dispose();
  }
  const out = new THREE.BufferGeometry();
  out.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  out.setAttribute('normal', new THREE.Float32BufferAttribute(nor, 3));
  out.setAttribute('color', new THREE.Float32BufferAttribute(col, 3));
  return out;
}
function M(x, y, z, rx, ry, rz, s){
  const q = new THREE.Quaternion().setFromEuler(new THREE.Euler(rx || 0, ry || 0, rz || 0));
  const sc = (s === undefined) ? 1 : s;
  return new THREE.Matrix4().compose(new THREE.Vector3(x || 0, y || 0, z || 0), q, new THREE.Vector3(sc, sc, sc));
}

const IS_MOBILE = /Mobi|Android|iPhone|iPad|Mobile/i.test(navigator.userAgent) || Math.min(window.innerWidth, window.innerHeight) < 700;
/* 畫質回復正常（卡嘅根源係網絡唔係畫質）：保留抗鋸齒，autoQuality 只作極端保命 */
const renderer = new THREE.WebGLRenderer({ canvas: cv, antialias: true, powerPreference: 'high-performance' });
let QUALITY = 2; /* 2=標準 1=省電 0=極速； autoQuality 按實測幀時間自動降級 */
function applyQuality(){
  const cap = IS_MOBILE ? (QUALITY >= 2 ? 1.25 : QUALITY === 1 ? 1.0 : 0.85) : (QUALITY >= 2 ? 1.75 : 1.25);
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, cap));
  if (typeof resize === 'function') resize();
}
renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, IS_MOBILE ? 1.25 : 1.75));
const scene = new THREE.Scene();
scene.background = new THREE.Color(0x2ea8d4);
scene.fog = new THREE.Fog(0x2ea8d4, 170, 320);
const camera = new THREE.PerspectiveCamera(48, 1, 0.1, 300);
const hemiLight = new THREE.HemisphereLight(0xffffff, 0x7cc48a, 0.82);
scene.add(hemiLight);
const sun = new THREE.DirectionalLight(0xfff3da, 0.52);
sun.position.set(6, 12, 7);
scene.add(sun);

/* ---- 鏡頭：手指 pinch 縮放（或用滾輪）、單指任意拖動；冇 +/- 掣 ---- */
const CAM_Y = 11.0, CAM_Z = 9.3;
const ZOOM_MIN = 0.40, ZOOM_MAX = 4.6;
const cam = { x: 0, z: 0, zoom: 1 };
let camYaw = 0;                 /* 每人視角旋轉：自己嘅主城永遠喺畫面正下方中央 */
const CAM_LEN = Math.hypot(CAM_Y, CAM_Z);
const CAM_DY = CAM_Y / CAM_LEN, CAM_DZ = CAM_Z / CAM_LEN;
function clampCam(){
  const L = R + 1.4;
  cam.x = Math.max(-L, Math.min(L, cam.x));
  cam.z = Math.max(-L, Math.min(L, cam.z));
}
function fitDist(){
  const tanV = Math.tan(camera.fov * Math.PI / 360);
  const tanH = tanV * Math.max(0.2, camera.aspect);
  return FIT_HALF_W / tanH;
}
function setCamYaw(){
  const s = mySlot >= 0 ? mySlot : 0;
  camYaw = -(Math.PI * 2 * s / Math.max(1, N));
}
/* 螢幕拖動 (dx 向右、dy 向下) 換算成旋轉後嘅世界位移 */
function panCam(dx, dy, w){
  const cy = Math.cos(camYaw), sy = Math.sin(camYaw);
  cam.x -= (dx * cy + dy * sy * 0.85) * w;
  cam.z -= (-dx * sy + dy * cy * 0.85) * w;
  clampCam(); applyCamera();
}
function applyCamera(){
  const D = fitDist() / cam.zoom;
  const hd = CAM_DZ * D;
  camera.position.set(cam.x + Math.sin(camYaw) * hd, CAM_DY * D, cam.z + Math.cos(camYaw) * hd);
  camera.lookAt(cam.x, 0, cam.z);
  camera.updateMatrixWorld();
  camera.matrixWorldInverse.copy(camera.matrixWorld).invert();
}

/* ================= 競技場地面：海洋王國島（碧海 + 沙灘 + 草原 + 石板路 + 中央魔法陣） ================= */
function islandRadius(){ return R + 4.3; }
let ARENA = 2 * islandRadius();
function makeWaterTexture(){
  const S = 256, c = document.createElement('canvas'); c.width = S; c.height = S;
  const g = c.getContext('2d');
  g.fillStyle = '#2baed8'; g.fillRect(0, 0, S, S);
  for (let i = 0; i < 26; i++){
    g.fillStyle = i % 2 ? 'rgba(110,222,250,0.20)' : 'rgba(18,132,185,0.20)';
    g.beginPath(); g.ellipse(Math.random() * S, Math.random() * S, 12 + Math.random() * 26, 6 + Math.random() * 12, Math.random() * 3, 0, Math.PI * 2); g.fill();
  }
  g.strokeStyle = 'rgba(225,250,255,0.38)'; g.lineWidth = 2; g.lineCap = 'round';
  for (let i = 0; i < 22; i++){
    const x = Math.random() * S, y = Math.random() * S, w = 10 + Math.random() * 16;
    g.beginPath(); g.arc(x, y, w, 0.2, 1.25); g.stroke();
  }
  const t = new THREE.CanvasTexture(c);
  t.wrapS = t.wrapT = THREE.RepeatWrapping; t.repeat.set(14, 14);
  return t;
}
function makeArenaTexture(){
  const S = 2048, c = document.createElement('canvas'); c.width = S; c.height = S;
  const g = c.getContext('2d');
  const IR = islandRadius();
  const P = S / (IR * 2);
  const px = function(x){ return S / 2 + x * P; };
  const pz = function(z){ return S / 2 + z * P; };

  /* 沙灘外圈底（成個圓島先鋪暖沙） */
  g.fillStyle = '#efd49b'; g.fillRect(0, 0, S, S);
  /* 草地圓島：柔和放射漸變（中間明亮嫩綠、外圍深翠） */
  const grassR = R + 2.75;
  const grd = g.createRadialGradient(S / 2, S / 2, grassR * P * 0.1, S / 2, S / 2, grassR * P);
  grd.addColorStop(0, '#8be166'); grd.addColorStop(0.55, '#73cc50'); grd.addColorStop(1, '#59b540');
  g.fillStyle = grd; g.beginPath(); g.arc(S / 2, S / 2, grassR * P, 0, Math.PI * 2); g.fill();

  /* 不規則柔軟草色塊（唔再係硬淨棋盤格） */
  for (let i = 0; i < 85; i++){
    const a = Math.random() * Math.PI * 2, rr = Math.sqrt(Math.random()) * (grassR - 0.6);
    const cx = px(Math.cos(a) * rr), cy = pz(Math.sin(a) * rr);
    g.fillStyle = i % 2 ? 'rgba(160,235,110,0.18)' : 'rgba(55,145,45,0.14)';
    g.beginPath();
    g.ellipse(cx, cy, (0.8 + Math.random() * 1.8) * P, (0.6 + Math.random() * 1.4) * P, Math.random() * 3, 0, Math.PI * 2);
    g.fill();
  }
  /* 細草絲質感 */
  for (let k = 0; k < 7000; k++){
    const a = Math.random() * Math.PI * 2, rr = Math.sqrt(Math.random()) * grassR;
    const x = px(Math.cos(a) * rr), y = pz(Math.sin(a) * rr);
    g.fillStyle = Math.random() < 0.5 ? 'rgba(235,255,185,0.22)' : 'rgba(30,110,30,0.18)';
    g.fillRect(x, y, 2.2, 3.4 + Math.random() * 2);
  }

  /* 沙灘同草地交界：軟深綠草邊 */
  g.strokeStyle = 'rgba(66,140,50,0.55)'; g.lineWidth = 0.24 * P;
  g.beginPath(); g.arc(S / 2, S / 2, grassR * P, 0, Math.PI * 2); g.stroke();

  /* 石板路：淺暖石色＋細石塊紋，取代粗泥蜘蛛網 */
  const innerR = (N === 10 ? 2.55 : 2.20) * DIST;
  function stoneRoad(ptsFn, w){
    g.save(); g.lineCap = 'round'; g.lineJoin = 'round';
    g.strokeStyle = '#a9987c'; g.lineWidth = w * P + 5; ptsFn(); g.stroke();
    g.strokeStyle = '#e3d6bc'; g.lineWidth = w * P; ptsFn(); g.stroke();
    g.restore();
  }
  stoneRoad(function(){ g.beginPath(); g.arc(S / 2, S / 2, R * P, 0, Math.PI * 2); }, 0.46 * SC);
  stoneRoad(function(){ g.beginPath(); g.arc(S / 2, S / 2, innerR * P, 0, Math.PI * 2); }, 0.40 * SC);
  LAY.forEach(function(pt){
    const a = Math.atan2(pt[1], pt[0]);
    stoneRoad(function(){ g.beginPath(); g.moveTo(px(Math.cos(a) * innerR), pz(Math.sin(a) * innerR)); g.lineTo(px(pt[0]), pz(pt[1])); }, 0.38 * SC);
  });
  NLAY.forEach(function(pt){
    const a = Math.atan2(pt[1], pt[0]);
    stoneRoad(function(){ g.beginPath(); g.moveTo(px(pt[0]), pz(pt[1])); g.lineTo(S / 2, S / 2); }, 0.30 * SC);
  });

  /* 石縫紋點（令石板路有立體砌石感） */
  function pebbles(cx, cz, rad, n){
    for (let i = 0; i < n; i++){
      const a = Math.random() * Math.PI * 2, r = Math.sqrt(Math.random()) * rad;
      const x = px(cx + Math.cos(a) * r), y = pz(cz + Math.sin(a) * r);
      g.fillStyle = i % 2 ? 'rgba(130,112,86,0.22)' : 'rgba(255,250,232,0.32)';
      g.beginPath(); g.arc(x, y, (0.035 + Math.random() * 0.045) * P, 0, Math.PI * 2); g.fill();
    }
  }
  for (let i = 0; i < 70; i++){
    const a = i * 6.283 / 70;
    pebbles(Math.cos(a) * R, Math.sin(a) * R, 0.45 * SC, 7);
    pebbles(Math.cos(a) * innerR, Math.sin(a) * innerR, 0.4 * SC, 5);
  }

  /* 野花叢（避開城堡同路徑嘅草地位置隨機撒小花） */
  for (let k = 0; k < 260; k++){
    const a = Math.random() * Math.PI * 2, rr = 3.2 + Math.random() * (grassR - 3.8);
    const wx = Math.cos(a) * rr, wz = Math.sin(a) * rr;
    let nearRoad = Math.abs(rr - R) < 0.9 || Math.abs(rr - innerR) < 0.85;
    for (let j = 0; j < LAY.length && !nearRoad; j++) if (Math.hypot(wx - LAY[j][0], wz - LAY[j][1]) < 2.4) nearRoad = true;
    for (let j = 0; j < NLAY.length && !nearRoad; j++) if (Math.hypot(wx - NLAY[j][0], wz - NLAY[j][1]) < 2.1) nearRoad = true;
    if (nearRoad) continue;
    const cols = ['#fff7b2', '#ffffff', '#ffb3d9', '#ffe066'];
    for (let f = 0; f < 5; f++){
      const fx = px(wx + (Math.random() - 0.5) * 0.55), fy = pz(wz + (Math.random() - 0.5) * 0.55);
      g.fillStyle = cols[(k + f) % cols.length];
      g.beginPath(); g.arc(fx, fy, 0.055 * P, 0, Math.PI * 2); g.fill();
    }
  }

  /* 城堡石廣場底座（圓環石階＋拼花地磚） */
  function drawPlaza(pt, rad, accent){
    g.save();
    g.fillStyle = 'rgba(20,45,25,0.18)'; g.beginPath(); g.arc(px(pt[0]) + 4, pz(pt[1]) + 6, (rad + 0.16) * P, 0, Math.PI * 2); g.fill();
    g.fillStyle = '#b3a48a'; g.beginPath(); g.arc(px(pt[0]), pz(pt[1]), (rad + 0.14) * P, 0, Math.PI * 2); g.fill();
    g.fillStyle = '#e6dcc6'; g.beginPath(); g.arc(px(pt[0]), pz(pt[1]), rad * P, 0, Math.PI * 2); g.fill();
    g.strokeStyle = '#c6b798'; g.lineWidth = 2;
    for (let r = rad * 0.3; r < rad; r += rad * 0.23){ g.beginPath(); g.arc(px(pt[0]), pz(pt[1]), r * P, 0, Math.PI * 2); g.stroke(); }
    for (let i = 0; i < 12; i++){
      const a = i * Math.PI / 6;
      g.beginPath(); g.moveTo(px(pt[0] + Math.cos(a) * rad * 0.3), pz(pt[1] + Math.sin(a) * rad * 0.3));
      g.lineTo(px(pt[0] + Math.cos(a) * rad), pz(pt[1] + Math.sin(a) * rad)); g.stroke();
    }
    g.strokeStyle = accent || '#cbb994'; g.lineWidth = 0.12 * P;
    g.beginPath(); g.arc(px(pt[0]), pz(pt[1]), (rad - 0.05) * P, 0, Math.PI * 2); g.stroke();
    pebbles(pt[0], pt[1], rad * 0.9, 26);
    g.restore();
  }
  LAY.forEach(function(pt){ drawPlaza(pt, 1.85 * (SC / 2), '#e8c66a'); });
  NLAY.forEach(function(pt){ drawPlaza(pt, 1.4 * (SC / 2), '#cfd8e3'); });

  /* 中央魔法陣廣場（金藍羅盤星紋） */
  (function(){
    const cx = S / 2, cy = S / 2, mr = 3.35 * (SC / 2);
    g.fillStyle = '#b3a48a'; g.beginPath(); g.arc(cx, cy, (mr + 0.22) * P, 0, Math.PI * 2); g.fill();
    g.fillStyle = '#efe6d2'; g.beginPath(); g.arc(cx, cy, mr * P, 0, Math.PI * 2); g.fill();
    g.strokeStyle = '#d5b350'; g.lineWidth = 0.18 * P;
    g.beginPath(); g.arc(cx, cy, mr * 0.82 * P, 0, Math.PI * 2); g.stroke();
    g.strokeStyle = '#7aa6c8'; g.lineWidth = 0.12 * P;
    g.beginPath(); g.arc(cx, cy, mr * 0.56 * P, 0, Math.PI * 2); g.stroke();
    for (let i = 0; i < 8; i++){
      const a = i * Math.PI / 4;
      const longR = i % 2 === 0 ? mr * 0.74 : mr * 0.48;
      g.fillStyle = i % 2 === 0 ? '#e8c250' : '#6ea8d8';
      g.beginPath();
      g.moveTo(cx + Math.cos(a) * longR * P, cy + Math.sin(a) * longR * P);
      g.lineTo(cx + Math.cos(a + 0.28) * mr * 0.2 * P, cy + Math.sin(a + 0.28) * mr * 0.2 * P);
      g.lineTo(cx + Math.cos(a - 0.28) * mr * 0.2 * P, cy + Math.sin(a - 0.28) * mr * 0.2 * P);
      g.closePath(); g.fill();
    }
    g.fillStyle = '#d5b350'; g.beginPath(); g.arc(cx, cy, mr * 0.16 * P, 0, Math.PI * 2); g.fill();
    pebbles(0, 0, mr * 0.9, 40);
  })();

  const tex = new THREE.CanvasTexture(c);
  tex.anisotropy = IS_MOBILE ? 1 : Math.min(4, renderer.capabilities.getMaxAnisotropy());
  return tex;
}

function makeDecorGeo(){
  const P = [];
  const IR = islandRadius();
  function tree(x, z, sc, pine){
    const g1 = pine ? 0x2f9455 : 0x43ad4f, g2 = pine ? 0x3fb56c : 0x5cc95f, g3 = pine ? 0x62cf82 : 0x79dc72;
    P.push({ geo: new THREE.CylinderGeometry(0.07, 0.1, 0.36, 6), color: 0x8a5c36, m: M(x, 0.18 * sc, z, 0, 0, 0, sc) });
    if (pine){
      P.push({ geo: new THREE.ConeGeometry(0.44, 0.66, 7), color: g1, m: M(x, 0.56 * sc, z, 0, 0, 0, sc) });
      P.push({ geo: new THREE.ConeGeometry(0.34, 0.56, 7), color: g2, m: M(x, 0.88 * sc, z, 0, 0.4, 0, sc) });
      P.push({ geo: new THREE.ConeGeometry(0.22, 0.42, 7), color: g3, m: M(x, 1.16 * sc, z, 0, 0.8, 0, sc) });
    } else {
      P.push({ geo: new THREE.IcosahedronGeometry(0.38, 1), color: g1, m: M(x, 0.56 * sc, z, 0, 0, 0, sc) });
      P.push({ geo: new THREE.IcosahedronGeometry(0.28, 1), color: g2, m: M(x + 0.16 * sc, 0.72 * sc, z + 0.08 * sc, 0, 0, 0, sc) });
      P.push({ geo: new THREE.IcosahedronGeometry(0.24, 1), color: g3, m: M(x - 0.14 * sc, 0.78 * sc, z - 0.1 * sc, 0, 0, 0, sc) });
    }
  }
  function rock(x, z, sc, col){
    P.push({ geo: new THREE.DodecahedronGeometry(0.28 * sc, 0), color: col || 0x9aa5b2, m: M(x, 0.14 * sc, z, 0.4, x + z, 0.2, 1, 0.72, 1) });
  }
  function crystal(x, z, sc, col){
    P.push({ geo: new THREE.OctahedronGeometry(0.22 * sc, 0), color: col || 0x6fe3ff, m: M(x, 0.3 * sc, z, 0.18, x * 2, 0.2, 1, 1.9, 1) });
  }
  /* 外圍環島森林帶（喺沙灘內側草地邊，絕不遮擋城樓視線） */
  const treeN = N === 10 ? 88 : 68;
  for (let i = 0; i < treeN; i++){
    const a = (i + 0.3 * (i % 3)) * Math.PI * 2 / treeN;
    const band = i % 3;
    const rr = (R + 2.45) + band * 0.52 + Math.sin(i * 7.3) * 0.12;
    tree(Math.cos(a) * rr, Math.sin(a) * rr, 0.85 + (i % 4) * 0.16, i % 2 === 0);
  }
  /* 沙灘石頭同閃閃水晶 */
  for (let i = 0; i < 26; i++){
    const a = (i + 0.5) * Math.PI * 2 / 26;
    const rr = R + 3.35 + (i % 2) * 0.28;
    rock(Math.cos(a) * rr, Math.sin(a) * rr, 0.8 + (i % 3) * 0.25);
    if (i % 3 === 0) crystal(Math.cos(a + 0.05) * (rr + 0.2), Math.sin(a + 0.05) * (rr + 0.2), 0.9, i % 2 ? 0x9b7bff : 0x6fe3ff);
  }
  /* 外海小島礁（幾何合併，1 次 draw call） */
  const islN = 10;
  for (let i = 0; i < islN; i++){
    const a = (i + 0.22) * Math.PI * 2 / islN, rr = IR + 7.5 + (i % 3) * 3.4;
    const ix = Math.cos(a) * rr, iz = Math.sin(a) * rr, isc = 1.1 + (i % 3) * 0.4;
    P.push({ geo: new THREE.CylinderGeometry(1.1 * isc, 1.45 * isc, 0.7, 12), color: 0x8d7354, m: M(ix, -0.12, iz, 0, 0, 0, 1) });
    P.push({ geo: new THREE.CylinderGeometry(1.05 * isc, 1.1 * isc, 0.16, 12), color: 0x63c24b, m: M(ix, 0.26, iz, 0, 0, 0, 1) });
    tree(ix - 0.2 * isc, iz, 0.9 * isc, i % 2 === 0);
    if (i % 2 === 1) tree(ix + 0.35 * isc, iz + 0.2 * isc, 0.7 * isc, true);
  }
  return mergeParts(P);
}

const waterTex = makeWaterTexture();
const grassBase = new THREE.Mesh(new THREE.CircleGeometry(170, 64), new THREE.MeshBasicMaterial({ map: waterTex }));
grassBase.rotation.x = -Math.PI / 2; grassBase.position.y = -0.34; scene.add(grassBase);
/* 島身岩石側壁 + 外圍白色浪花圈 */
const cliffMesh = new THREE.Mesh(new THREE.CylinderGeometry(islandRadius() + 0.04, islandRadius() - 0.3, 0.65, 96),
  new THREE.MeshLambertMaterial({ color: 0x9a7d5a, flatShading: true }));
cliffMesh.position.y = -0.335; scene.add(cliffMesh);
const foamRing = new THREE.Mesh(new THREE.RingGeometry(islandRadius() - 0.05, islandRadius() + 0.36, 96),
  new THREE.MeshBasicMaterial({ color: 0xeafcff, transparent: true, opacity: 0.75, side: THREE.DoubleSide, depthWrite: false }));
foamRing.rotation.x = -Math.PI / 2; foamRing.position.y = -0.31; scene.add(foamRing);

let ARENA_INIT_R = 0;
const arenaMesh = new THREE.Mesh(new THREE.CircleGeometry(islandRadius(), 96), new THREE.MeshBasicMaterial({ map: makeArenaTexture() }));
arenaMesh.rotation.x = -Math.PI / 2; arenaMesh.position.y = 0; scene.add(arenaMesh);
let decorMesh = new THREE.Mesh(makeDecorGeo(), unitMat);
scene.add(decorMesh);
let arenaCacheKey = '';
const arenaTexCache = {}, decorGeoCache = {};
function rebuildArena(){
  const key = N + '_' + R;
  ARENA = 2 * islandRadius();
  if (key === arenaCacheKey) return;
  arenaCacheKey = key;
  arenaMesh.geometry.dispose();
  arenaMesh.geometry = new THREE.CircleGeometry(islandRadius(), 96);
  if (!arenaTexCache[key]) arenaTexCache[key] = makeArenaTexture();
  arenaMesh.material.map = arenaTexCache[key];
  arenaMesh.material.needsUpdate = true;
  scene.remove(cliffMesh); cliffMesh.geometry.dispose();
  cliffMesh.geometry = new THREE.CylinderGeometry(islandRadius() + 0.04, islandRadius() - 0.3, 0.65, 96);
  cliffMesh.position.y = -0.335; scene.add(cliffMesh);
  scene.remove(foamRing); foamRing.geometry.dispose();
  foamRing.geometry = new THREE.RingGeometry(islandRadius() - 0.05, islandRadius() + 0.36, 96);
  foamRing.rotation.x = -Math.PI / 2; foamRing.position.y = -0.31; scene.add(foamRing);
  scene.remove(decorMesh); decorMesh.geometry.dispose();
  if (!decorGeoCache[key]) decorGeoCache[key] = makeDecorGeo();
  decorMesh = new THREE.Mesh(decorGeoCache[key], unitMat);
  scene.add(decorMesh);
}

/* ================= 幾何模板（Clash Royale Q 版：大頭、短手短腳、粗黑外框） ================= */
const gBoot = new THREE.BoxGeometry(0.095, 0.065, 0.135);
const gLeg = new THREE.CylinderGeometry(0.048, 0.055, 0.09, 7);
const gBody = new THREE.CylinderGeometry(0.108, 0.145, 0.19, 10);
const gBelt = new THREE.CylinderGeometry(0.148, 0.148, 0.036, 10);
const gBuckle = new THREE.BoxGeometry(0.06, 0.05, 0.025);
const gArm = new THREE.CylinderGeometry(0.042, 0.046, 0.13, 7);
const gHand = new THREE.SphereGeometry(0.047, 7, 6);
const gPad = new THREE.SphereGeometry(0.07, 8, 6);
const gHead = new THREE.SphereGeometry(0.145, 14, 10);
const gEyeW = new THREE.SphereGeometry(0.038, 8, 6);
const gPupil = new THREE.SphereGeometry(0.019, 7, 5);
const gBrow = new THREE.BoxGeometry(0.06, 0.019, 0.022);
const gNose = new THREE.SphereGeometry(0.023, 6, 5);
const gMouth = new THREE.BoxGeometry(0.052, 0.015, 0.016);
const gHelm = new THREE.SphereGeometry(0.158, 12, 8, 0, Math.PI * 2, 0, Math.PI * 0.58);
const gHelmRim = new THREE.CylinderGeometry(0.162, 0.162, 0.032, 12);
const gVisor = new THREE.BoxGeometry(0.19, 0.032, 0.045);
const gPlume = new THREE.ConeGeometry(0.048, 0.15, 6);
const gShield = new THREE.CylinderGeometry(0.145, 0.145, 0.038, 14);
const gShieldBoss = new THREE.SphereGeometry(0.045, 8, 6);
const gSword = new THREE.BoxGeometry(0.058, 0.34, 0.032);
const gSwordTip = new THREE.ConeGeometry(0.042, 0.095, 4);
const gHilt = new THREE.BoxGeometry(0.15, 0.038, 0.038);
const gBow = new THREE.TorusGeometry(0.16, 0.022, 6, 14, Math.PI * 1.15);
const gQuiver = new THREE.CylinderGeometry(0.045, 0.05, 0.22, 7);
const gPike = new THREE.CylinderGeometry(0.017, 0.017, 0.92, 6);
const gTip = new THREE.ConeGeometry(0.055, 0.16, 6);
const gPennant = new THREE.BoxGeometry(0.09, 0.12, 0.015);
const gHood = new THREE.SphereGeometry(0.16, 12, 8, 0, Math.PI * 2, 0, Math.PI * 0.64);
const gClub = new THREE.BoxGeometry(0.055, 0.26, 0.055);
const gArrow = new THREE.CylinderGeometry(0.042, 0.026, 0.50, 6);
const arrowMat = new THREE.MeshBasicMaterial({ color: 0xffe066 });

const unitGeoCache = {};
const outlineGeoCache = {};
function outlineGeo(typeKey){
  if (outlineGeoCache[typeKey]) return outlineGeoCache[typeKey];
  const P = [];
  P.push({ geo: gHead, color: 0, m: M(0, 0.435, 0, 0, 0, 0, 1.11) });
  P.push({ geo: gBody, color: 0, m: M(0, 0.20, 0, 0, 0, 0, 1.11) });
  P.push({ geo: typeKey === 'arch' ? gHood : gHelm, color: 0, m: M(0, 0.45, 0, 0, 0, 0, 1.11) });
  const geo = mergeParts(P);
  outlineGeoCache[typeKey] = geo;
  return geo;
}
function unitGeo(typeKey, hex){
  const key = typeKey + '_' + hex;
  if (unitGeoCache[key]) return unitGeoCache[key];
  const P = [];
  const skin = 0xffdcba, dark = shade(hex, 0.62), pants = shade(hex, 0.42), pad = lighten(hex, 0.32);
  const ink = 0x2b202b, silver = 0xdce6f2, gold = 0xffce54, leather = 0x8a5a3c;

  // 短靴 + 短腿
  P.push({ geo: gBoot, color: 0x5a3a24, m: M(-0.075, 0.033, 0.02) });
  P.push({ geo: gBoot, color: 0x5a3a24, m: M(0.075, 0.033, 0.02) });
  P.push({ geo: gLeg, color: pants, m: M(-0.075, 0.10, 0, 0, 0, 0.06) });
  P.push({ geo: gLeg, color: pants, m: M(0.075, 0.10, 0, 0, 0, -0.06) });
  // 圓桶身 + 皮帶 + 金扣
  P.push({ geo: gBody, color: hex, m: M(0, 0.205, 0) });
  P.push({ geo: gBelt, color: 0x5a3a24, m: M(0, 0.155, 0) });
  P.push({ geo: gBuckle, color: gold, m: M(0, 0.155, 0.148) });
  // 短手 + 肩甲 + 肉球手
  P.push({ geo: gArm, color: dark, m: M(-0.145, 0.225, 0.02, 0, 0, 0.38) });
  P.push({ geo: gArm, color: dark, m: M(0.145, 0.225, 0.02, 0, 0, -0.38) });
  P.push({ geo: gPad, color: pad, m: M(-0.13, 0.285, 0) });
  P.push({ geo: gPad, color: pad, m: M(0.13, 0.285, 0) });
  P.push({ geo: gHand, color: skin, m: M(-0.185, 0.155, 0.04) });
  P.push({ geo: gHand, color: skin, m: M(0.185, 0.155, 0.04) });
  // 大頭 + 白眼黑瞳 + 粗眉 + 鼻 + 嘴
  P.push({ geo: gHead, color: skin, m: M(0, 0.435, 0) });
  P.push({ geo: gEyeW, color: 0xffffff, m: M(-0.055, 0.445, 0.118) });
  P.push({ geo: gEyeW, color: 0xffffff, m: M(0.055, 0.445, 0.118) });
  P.push({ geo: gPupil, color: ink, m: M(-0.052, 0.442, 0.148) });
  P.push({ geo: gPupil, color: ink, m: M(0.052, 0.442, 0.148) });
  P.push({ geo: gBrow, color: ink, m: M(-0.055, 0.492, 0.13, 0, 0, -0.22) });
  P.push({ geo: gBrow, color: ink, m: M(0.055, 0.492, 0.13, 0, 0, 0.22) });
  P.push({ geo: gNose, color: 0xf0b894, m: M(0, 0.408, 0.145) });
  P.push({ geo: gMouth, color: 0x8c4a3c, m: M(0, 0.368, 0.134) });
  P.push({ geo: new THREE.CircleGeometry(0.17, 12), color: 0x3b5a4d, m: M(0, 0.01, 0, -Math.PI / 2, 0, 0) });

  if (typeKey === 'sword'){
    // 騎士：銀盔 + 金箍 + 盔纓 + 圓盾 + 闊劍
    P.push({ geo: gHelm, color: silver, m: M(0, 0.45, 0) });
    P.push({ geo: gHelmRim, color: gold, m: M(0, 0.455, 0) });
    P.push({ geo: gVisor, color: ink, m: M(0, 0.505, 0.138) });
    P.push({ geo: gPlume, color: 0xe84d4d, m: M(0, 0.63, -0.02, -0.25, 0, 0) });
    P.push({ geo: gShield, color: 0x3a2a1e, m: M(-0.215, 0.22, 0.07, Math.PI / 2, 0, 0.2) });
    P.push({ geo: gShield, color: shade(hex, 0.86), m: M(-0.215, 0.22, 0.092, Math.PI / 2, 0, 0.2, 0.86) });
    P.push({ geo: gShieldBoss, color: gold, m: M(-0.215, 0.22, 0.12) });
    P.push({ geo: gSword, color: silver, m: M(0.215, 0.29, 0.06, 0, 0, -0.25) });
    P.push({ geo: gSwordTip, color: 0xf2f7ff, m: M(0.26, 0.50, 0.06, 0, 0, -0.25) });
    P.push({ geo: gHilt, color: gold, m: M(0.175, 0.13, 0.06, 0, 0, -0.25) });
  } else if (typeKey === 'arch'){
    // 弓兵：尖兜帽 + 羽毛 + 大弓 + 背後箭袋
    P.push({ geo: gHood, color: shade(hex, 0.80), m: M(0, 0.45, 0) });
    P.push({ geo: new THREE.ConeGeometry(0.07, 0.2, 6), color: shade(hex, 0.72), m: M(0, 0.54, -0.12, -0.8, 0, 0) });
    P.push({ geo: gPlume, color: gold, m: M(0.11, 0.60, 0.02, 0, 0, -0.5) });
    P.push({ geo: gBow, color: leather, m: M(0.205, 0.26, 0.10, 0, 0.35, 0) });
    P.push({ geo: new THREE.BoxGeometry(0.012, 0.34, 0.012), color: 0xf1e6cf, m: M(0.225, 0.26, 0.08, 0, 0.35, 0) });
    P.push({ geo: gQuiver, color: 0x6b4229, m: M(-0.08, 0.28, -0.15, 0.22, 0, 0.3) });
    P.push({ geo: new THREE.ConeGeometry(0.022, 0.09, 4), color: gold, m: M(-0.055, 0.42, -0.16) });
    P.push({ geo: new THREE.ConeGeometry(0.022, 0.09, 4), color: 0xff6b6b, m: M(-0.10, 0.41, -0.14) });
  } else if (typeKey === 'pike'){
    // 槍兵：頭盔 + 馬尾纓 + 長槍 + 阵营小旗
    P.push({ geo: gHelm, color: silver, m: M(0, 0.45, 0) });
    P.push({ geo: gHelmRim, color: ink, m: M(0, 0.455, 0) });
    P.push({ geo: gPlume, color: shade(hex, 0.78), m: M(0, 0.62, -0.03, -0.35, 0, 0) });
    P.push({ geo: gPike, color: leather, m: M(0.205, 0.50, 0.05, 0.04, 0, 0) });
    P.push({ geo: gTip, color: silver, m: M(0.215, 1.00, 0.05) });
    P.push({ geo: gPennant, color: hex, m: M(0.265, 0.87, 0.05) });
  } else {
    P.push({ geo: gHelm, color: silver, m: M(0, 0.45, 0) });
    P.push({ geo: gShield, color: leather, m: M(-0.20, 0.21, 0.07, Math.PI / 2, 0, 0.2, 0.85) });
    P.push({ geo: gClub, color: leather, m: M(0.21, 0.27, 0.05, 0, 0, -0.25) });
  }
  const geo = mergeParts(P);
  unitGeoCache[key] = geo;
  return geo;
}

/* 天空雲：只喺外海環繞慢慢公轉，絕不飄入戰場遮住兵仔 */
const clouds = [];
(function(){
  const cm = new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.9, fog: false });
  const sg = new THREE.SphereGeometry(1, IS_MOBILE ? 7 : 9, IS_MOBILE ? 5 : 7);
  const parts = [[0,0,0,1.05],[0.9,0.08,0.05,0.74],[-0.85,0.04,-0.08,0.7],[0.28,-0.08,0.25,0.62],[-0.3,-0.06,0.2,0.58]];
  const cnt = IS_MOBILE ? 8 : 12;
  for (let i = 0; i < cnt; i++){
    const g = new THREE.Group();
    parts.forEach(function(p){
      const m = new THREE.Mesh(sg, cm); m.position.set(p[0], p[1], p[2]); m.scale.setScalar(p[3]); g.add(m);
    });
    const sc = 1.2 + (i % 3) * 0.3;
    g.scale.setScalar(sc);
    scene.add(g);
    clouds.push({ g: g, ang: i * Math.PI * 2 / cnt, rad: 1, off: 6.5 + (i % 3) * 4.5, y: 2.6 + (i % 2) * 1.2, v: 0.018 + (i % 3) * 0.005 });
  }
})();
function updateCloudsOrbit(dt){
  for (let i = 0; i < clouds.length; i++){
    const c = clouds[i];
    c.ang += c.v * dt;
    const rr = islandRadius() + c.off;
    c.g.position.set(Math.cos(c.ang) * rr, c.y, Math.sin(c.ang) * rr);
  }
}

/* ================= 塔樓幾何（Clash 風方塔 + 城垛 + 欄杆 + 金冠） ================= */
function towerStoneGeo(home){
  const P = [];
  const sc = home ? 1 : 0.82;
  const H = home ? 0.62 : 0.5;
  const W = home ? 0.7 : 0.58;
  P.push({ geo: new THREE.BoxGeometry(W + 0.18, 0.1, W + 0.18), color: 0x9aa1a7, m: M(0, 0.05, 0) });
  P.push({ geo: new THREE.BoxGeometry(W, H, W), color: 0xded7c5, m: M(0, 0.1 + H / 2, 0) });
  [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function(c2){
    P.push({ geo: new THREE.BoxGeometry(0.17 * sc, H + 0.1, 0.17 * sc), color: 0xb9b09d, m: M(c2[0] * W / 2, 0.1 + H / 2, c2[1] * W / 2) });
  });
  const topY = 0.1 + H + 0.07;
  for (let i = 0; i < 4; i++){
    const a = i * Math.PI / 2;
    P.push({ geo: new THREE.BoxGeometry((i % 2 === 0 ? 0.2 : W * 0.62) * sc, 0.17, (i % 2 === 0 ? W * 0.62 : 0.2) * sc),
             color: 0xe7e1d1, m: M(Math.cos(a) * W / 2, topY, Math.sin(a) * W / 2) });
  }
  P.push({ geo: new THREE.BoxGeometry(0.2 * sc, 0.25 * sc, 0.05), color: 0x5a4632, m: M(0, 0.24 * sc, W / 2 + 0.004) });
  /* 四角圓錐尖塔城垛（更似真正城堡） */
  [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function(c2, idx){
    const tx = c2[0] * (W / 2 + 0.02), tz = c2[1] * (W / 2 + 0.02);
    P.push({ geo: new THREE.CylinderGeometry(0.12 * sc, 0.14 * sc, H + 0.34 * sc, 8), color: 0xe5decb, m: M(tx, 0.1 + (H + 0.34 * sc) / 2, tz) });
    P.push({ geo: new THREE.CylinderGeometry(0.145 * sc, 0.145 * sc, 0.05, 8), color: 0xc4baa2, m: M(tx, 0.1 + H + 0.34 * sc, tz) });
  });
  for (let i = 0; i < 8; i++){
    const a = i * Math.PI / 4 + Math.PI / 8;
    const rr = (W + 0.34) * 0.86;
    P.push({ geo: new THREE.CylinderGeometry(0.045, 0.05, 0.24, 6), color: 0xb08a55, m: M(Math.cos(a) * rr, 0.12, Math.sin(a) * rr) });
    P.push({ geo: new THREE.SphereGeometry(0.055, 6, 5), color: 0xd8b16a, m: M(Math.cos(a) * rr, 0.27, Math.sin(a) * rr) });
  }
  return mergeParts(P);
}
function towerColorGeo(home){
  const P = [];
  const sc = home ? 1 : 0.82;
  const W = home ? 0.7 : 0.58;
  const H = home ? 0.62 : 0.5;
  P.push({ geo: new THREE.BoxGeometry(W + 0.06, 0.19, W + 0.06), color: 0xffffff, m: M(0, 0.44, 0) });
  P.push({ geo: new THREE.ConeGeometry(W * 0.8, 0.36, 4), color: 0xffffff, m: M(0, 0.1 + H + 0.25, 0, 0, Math.PI / 4, 0) });
  [[-1, -1], [1, -1], [1, 1], [-1, 1]].forEach(function(c2){
    const tx = c2[0] * (W / 2 + 0.02), tz = c2[1] * (W / 2 + 0.02);
    P.push({ geo: new THREE.ConeGeometry(0.17 * sc, 0.34 * sc, 8), color: 0xffffff, m: M(tx, 0.1 + H + 0.34 * sc + 0.17 * sc, tz) });
  });
  /* 屋頂金旗杆 */
  P.push({ geo: new THREE.CylinderGeometry(0.014, 0.014, 0.38, 5), color: 0xffd54a, m: M(0, 0.1 + H + 0.62, 0) });
  return mergeParts(P);
}
const crownMeshGeo = (function(){
  const P = [];
  P.push({ geo: new THREE.CylinderGeometry(0.13, 0.16, 0.09, 8), color: 0xffc63a, m: M(0, 0, 0) });
  for (let i = 0; i < 5; i++){
    const a = i * Math.PI * 2 / 5;
    P.push({ geo: new THREE.ConeGeometry(0.05, 0.15, 5), color: 0xffd75c, m: M(Math.cos(a) * 0.11, 0.11, Math.sin(a) * 0.11) });
  }
  return mergeParts(P);
})();
const shadowGeo = new THREE.CircleGeometry(1.05, 24);
const shadowMat = new THREE.MeshBasicMaterial({ color: 0x102a1c, transparent: true, opacity: 0.22, depthWrite: false });
const TOWER = { home: { stone: towerStoneGeo(true), color: towerColorGeo(true) }, castle: { stone: towerStoneGeo(false), color: towerColorGeo(false) } };

/* ================= 世界狀態 ================= */
let cities = [], groups = [], entities = [], arrows = [], sparks = [];
let elapsed = 0, timeLeft = ROUND, deathMatch = false;   /* 3 分鐘到转入 Death Match：唔再生兵、移速 ×2、打到剩一国 */
/* 中央圓點魔鬼大王：獨佔 30 秒且呢段時間冇死兵 → 生成 60 秒可控 Boss，一局一次 */
const DEVIL_ZONE_R = 3.35, DEVIL_HOLD_NEED = 30, DEVIL_LIFE = 60, DEVIL_FALL_T = 1.7, DEVIL_FALL_H = 17;
const DEVIL_HP = 520, DEVIL_DMG = 72, DEVIL_CITY_DMG = 11, DEVIL_SPD = 1.85, DEVIL_RANGE = 7.6, DEVIL_ROF = 0.9;
const DEVIL_TROOPS = 8, DEVIL_ARMOR = 0.45;
let factionDeaths = [];
let devilState = { done: false, active: false, owner: -1, holder: -1, holdT: 0, life: 0, deathBase: 0, eid: -1 };
let devilFall = 0;    /* >0：魔皇仲喺天上降落（秒） */
let devilBolts = [];  /* 魔皇遠程法術彈 */
let skyDark = 0, skyApplied = false;
const SKY_DAY_C = new THREE.Color(0x2ea8d4), SKY_DARK_C = new THREE.Color(0x0b0618);
let running = false, over = false;
let phase = 'ready';               // ready | count | play | end
let countT = 0, countShown = '';
let stats = { spawns: 0, holds: 0, kills: 0, captures: 0 };
let playerRing, targetRing, devilZoneRing, devilFill = null, devilArcRing = null, devilSecSprite = null, devilSecCv = null, devilSecTex = null, devilSecLastTxt = "", nextGid = 1;
let tickerTimer = 0, alertTimer = 0;
let cw = 0, ch = 0;
let curTarget = null;
let orderFocus = null;   /* { target, until }：最近一次攻擊指令嘅明確目標 */
let lastPill = '';
let selectedGid = null, selGids = [];   // 己方已選兵團：selectedGid 為主隊，selGids 為全部已選 id（全選＝多隊都選中）
let cmdDrag = null, drag = null, pinch = null, wallDrag = null;
let hitShake = 0;
let mySlot = 0;                     //  多人房間分配嘅玩家槽位（單機固定 0）
let humanSlots = { 0: true };       //  由真人操控嘅槽位（其餘交 AI）
let netRole = 'offline';            //  offline | host | guest
let roomCode = '';
let nextEid = 1;                    //  兵仔穩定 id（同步用）
const SKs = [], elites = [], golds = [], upgrades = [], pStats = [], deaths = [];
function pStatsOf(slot){
  if (!pStats[slot]) pStats[slot] = { spawns: 0, kills: 0, captures: 0, holds: 0, destroyed: [] };
  if (!pStats[slot].destroyed) pStats[slot].destroyed = [];
  return pStats[slot];
}
function skOf(slot){
  if (!SKs[slot]) SKs[slot] = { sprint: { cd: 0, max: 16, active: 0 }, guard: { cd: 0, max: 20, active: 0 } };
  return SKs[slot];
}
function eliteOf(slot){
  if (!elites[slot]) elites[slot] = { charge: 0, ready: false };
  return elites[slot];
}
function goldOf(slot){ if (typeof golds[slot] !== 'number') golds[slot] = 0; return golds[slot]; }
function addGold(slot, n){ golds[slot] = goldOf(slot) + n; }
function upgOf(slot){
  if (!upgrades[slot]) upgrades[slot] = { sword: { atk:1, def:1, spd:1 }, arch: { atk:1, def:1, spd:1 }, pike: { atk:1, def:1, spd:1 } };
  const u = upgrades[slot];
  TYPEKEYS.forEach(function(k){ if (!u[k]) u[k] = { atk:1, def:1, spd:1 }; });
  return u;
}
function upgLv(slot, k, stat){ return (upgOf(slot)[k] && upgOf(slot)[k][stat]) || 1; }
function upgCost(slot, k, stat){
  const lv = upgLv(slot, k, stat);
  return lv >= UPG_MAX ? 0 : UPG_COST[lv];
}
function upgMult(slot, k){
  const u = upgOf(slot)[k] || { atk:1, def:1, spd:1 };
  const a = u.atk - 1, d = u.def - 1, s = u.spd - 1;
  return { dmg: 1 + 0.22 * a, def: 1 / (1 + 0.18 * d), hp: 1 + 0.15 * d, spd: 1 + 0.12 * s, atkSpd: 1 + 0.06 * s, range: 0.04 * a };
}
function defMult(e){ return (e && e.upg && e.upg.def) || 1; }
function rallyOf(slot){
  const p = LAY[slot] || LAY[0];
  const a = Math.atan2(p[1], p[0]);
  return { x: Math.cos(a) * (R - 2.1), z: Math.sin(a) * (R - 2.1) };
}
function fallbackName(i){ const n = NAMES[i]; return (n && n !== '你') ? n : ('玩家' + (i + 1)); }
const matchSlotNames = {};
function realName(i){ return netNames[i] || matchSlotNames[i] || (i === mySlot && myName ? myName : '') || fallbackName(i); }
function dispName(i){ return (i === mySlot && humanSlots[mySlot]) ? '你' : realName(i); }
function escNm(s){ return String(s == null ? '' : s).replace(/[<>&"']/g, ''); }
/* ---- Lobby：名／倒數／自動人數 ---- */
let myName = localStorage.getItem('kfd_name') || '';
let myNameTs = Date.now();
const netNames = {}, netNameCid = {};
const LOBBY_CD = 10;
let lobbyT = 0, lobbyLast = 0, lastLobbyCdShown = 0;
const knownCids = {};
function pickN(h){ return h <= 3 ? 6 : 10; }
function saveName(){
  myName = ($('nameIn').value || '').trim().slice(0, 8);
  if (!myName) myName = '玩家' + Math.floor(Math.random() * 90 + 10);
  myNameTs = Math.max(Date.now(), myNameTs + 1);
  if ($('nameIn')) $('nameIn').value = myName;
  localStorage.setItem('kfd_name', myName);
  if (mySlot >= 0){ netNames[mySlot] = myName; netNameCid[mySlot] = ''; }
  return myName;
}
function lobbyNamesArr(){
  const arr = [];
  for (const s in humanSlots){
    const si = +s;
    arr.push({ slot: si, name: si === mySlot ? (myName || realName(si)) : realName(si) });
  }
  return arr;
}
function renderLobby(cd){
  const box = $('lobby'); if (!box) return;
  if (netRole === 'offline' || !roomCode || phase !== 'ready'){ box.classList.add('hide'); return; }
  box.classList.remove('hide');
  const humans = Object.keys(humanSlots).length;
  const cdEl = $('lobbyCd');
  if (cdEl && cd > lastLobbyCdShown){
    cdEl.classList.remove('bump'); void cdEl.offsetWidth; cdEl.classList.add('bump');
  }
  lastLobbyCdShown = cd;
  cdEl.textContent = cd > 0 ? ('⏱ ' + Math.ceil(cd) + ' 秒後自動開戰 · ' + humans + ' 人已加入') : ('✅ ' + humans + ' 人已加入 · 開戰！');
  const el = $('lobbyNames');
  el.innerHTML = lobbyNamesArr().map(function(x){
    return '<span class="chip" style="border-color:' + (CSS[x.slot] || '#0c111c') + '">' + String(x.name || NAMES[x.slot]).replace(/[<>&]/g, '') + '</span>';
  }).join('');
}
function updateLobby(){
  if (netRole === 'host' && phase === 'ready') renderLobby(lobbyT);
  else if (netRole !== 'offline' && phase === 'ready') renderLobby(lobbyT);
  else renderLobby(0);
}
function startLobbyIfNeeded(){
  if (netRole !== 'host' || phase !== 'ready' || !roomCode) return;
  if (lobbyT > 0) return;
  lobbyT = LOBBY_CD; lobbyLast = 0;
  updateLobby();
}
function resetLobbyCountdown(){
  /* 有新玩家加入大廳：重設 10 秒倒數並即刻廣播 */
  if (netRole !== 'host' || phase !== 'ready' || !roomCode) return;
  lobbyT = LOBBY_CD; lobbyLast = performance.now();
  renderLobby(lobbyT);
  Net.lobbyNow();
}
function dispCSS(i){ return CSS[i] || '#ffffff'; }
const ELITE_MAX = 12;
const DEMO = location.search.indexOf('demo') >= 0;

function emptyPool(){ return { sword: 0, arch: 0, pike: 0 }; }
function poolTotal(p){ let s = 0; for (const k in p) s += p[k]; return s; }
function totalCounts(c){ let s = 0; for (const k in c) s += c[k]; return s; }
function addCounts(dst, src){ for (const k in src){ if (src[k] > 0) dst[k] = (dst[k] || 0) + src[k]; } }
function addScaled(dst, src, f){ for (const k in src){ if (src[k] > 0) dst[k] = (dst[k] || 0) + src[k] * f; } }

/* ================= 城市視覺 ================= */
function addCity(c){
  const g = new THREE.Group(); g.position.set(c.x, 0, c.z); scene.add(g);

  const sh = new THREE.Mesh(shadowGeo, shadowMat);
  sh.rotation.x = -Math.PI / 2; sh.position.y = 0.03; g.add(sh);

  const tower = new THREE.Group(); g.add(tower);
  const wrap = new THREE.Group(); wrap.scale.setScalar(c.home ? 1.95 : 1.55); tower.add(wrap);
  const tset = c.home ? TOWER.home : TOWER.castle;
  wrap.add(new THREE.Mesh(tset.stone, unitMat));
  const colorM = new THREE.Mesh(tset.color, flatTint(0xff6b6b)); wrap.add(colorM);
  let crown = null;
  if (c.home){
    crown = new THREE.Mesh(crownMeshGeo, flatVC);
    crown.position.set(0, 1.26, 0);
    crown.scale.setScalar(1.35);
    wrap.add(crown);
  }
  const ring = new THREE.Mesh(
    new THREE.RingGeometry(0.86, 1.0, 32),
    new THREE.MeshBasicMaterial({ color: 0xff4d5e, transparent: true, opacity: 0, side: THREE.DoubleSide, depthWrite: false })
  );
  ring.rotation.x = -Math.PI / 2; ring.position.y = 0.035; ring.visible = false; g.add(ring);

  const el = document.createElement('div'); el.className = 'clabel';
  el.innerHTML = '<div class="cnum"></div><div class="chp"><i></i></div><div class="cname"></div>';
  labelsEl.appendChild(el);

  c.group = g; c.tower = tower; c.colorM = colorM; c.crown = crown; c.ring = ring; c.popT = 0;
  c.labelEl = el; c.tnum = el.querySelector('.cnum'); c.tname = el.querySelector('.cname');
  c.hpBox = el.querySelector('.chp'); c.hpBar = el.querySelector('.chp i'); c.hpW = ''; c.hpCol = '';
  c.lastNum = ''; c.lastName = ''; c.lastCls = '';
  return c;
}

function paintCity(c){
  if (isEmptyHomePlot(c)){
    if (c.group) c.group.visible = false;
    if (c.labelEl) c.labelEl.style.display = 'none';
    return;
  }
  if (c.group) c.group.visible = true;
  if (c.labelEl) c.labelEl.style.display = '';
  const dead = c.home && !c.alive;
  const owner = c.owner;
  const col = dead ? GRAY : (owner >= 0 ? HEX[owner] : GRAY);
  c.colorM.material = flatTint(col);
  if (c.crown) c.crown.visible = !dead;
  if (dead){
    c.tower.scale.set(1, 0.5, 1);
    c.tower.rotation.z = 0.16;
  } else {
    c.tower.scale.set(1, 1, 1);
    c.tower.rotation.z = 0;
  }
}

/* ================= 兵仔（entity） ================= */
const goldRingMat = new THREE.MeshBasicMaterial({ color: 0xffd54a, transparent: true, opacity: 0.85, side: THREE.DoubleSide, depthWrite: false });
const goldSolidMat = new THREE.MeshBasicMaterial({ color: 0xffe066 });
const haloGeo = new THREE.TorusGeometry(0.34, 0.035, 6, 24);
const footRingGeo = new THREE.RingGeometry(0.5, 0.66, 28);
function decorateTierMesh(e){
  const mesh = e.mesh, tier = e.tier || 0;
  if (mesh.userData.tierParts){
    mesh.userData.tierParts.forEach(function(m){ mesh.remove(m); });
  }
  mesh.userData.tierParts = [];
  const add = function(m){ mesh.add(m); mesh.userData.tierParts.push(m); return m; };
  const gold = new THREE.MeshLambertMaterial({ color: 0xffd24a, flatShading: true });
  const silver = new THREE.MeshLambertMaterial({ color: 0xe6eef8, flatShading: true });
  const capeM = new THREE.MeshLambertMaterial({ color: 0xb3243a, flatShading: true, side: THREE.DoubleSide });
  if (tier >= 1){
    /* ★ 二級兵：金腳環 + 肩甲 + 金箍 + 頭頂 1 顆星，一眼認到進化過 */
    const fr = new THREE.Mesh(footRingGeo, goldRingMat);
    fr.rotation.x = -Math.PI / 2; fr.position.y = 0.03; add(fr);
    const h1 = new THREE.Mesh(haloGeo, goldSolidMat);
    h1.rotation.x = Math.PI / 2; h1.position.set(0, 1.12, 0); add(h1);
    for (let s = -1; s <= 1; s += 2){
      const pa = new THREE.Mesh(new THREE.SphereGeometry(0.095, 8, 6), gold);
      pa.scale.set(1.1, 0.7, 1.1); pa.position.set(s * 0.16, 0.30, 0); add(pa);
    }
    const band = new THREE.Mesh(new THREE.CylinderGeometry(0.165, 0.165, 0.055, 10), gold);
    band.position.set(0, 0.49, 0); add(band);
    const star = new THREE.Mesh(new THREE.OctahedronGeometry(0.075, 0), goldSolidMat);
    star.position.set(0, 0.80, 0); add(star);
  }
  if (tier >= 2){
    /* ★★ 終極大兵：金胸甲 + 紅披風 + 大皇冠 + 雙光環 + 2 顆星 */
    const chest = new THREE.Mesh(new THREE.BoxGeometry(0.25, 0.20, 0.20), gold);
    chest.position.set(0, 0.22, 0.02); add(chest);
    const cape = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.42, 0.035), capeM);
    cape.position.set(0, 0.22, -0.18); cape.rotation.x = 0.22; add(cape);
    const sh = new THREE.Mesh(new THREE.SphereGeometry(0.12, 9, 7), silver);
    sh.scale.set(1.1, 0.7, 1.1); sh.position.set(0, 0.36, -0.14); add(sh);
    const cr = new THREE.Mesh(crownMeshGeo, flatVC);
    cr.position.set(0, 0.63, 0); cr.scale.setScalar(0.95); add(cr);
    const h2 = new THREE.Mesh(haloGeo, goldSolidMat);
    h2.rotation.x = Math.PI / 2; h2.scale.setScalar(1.45); h2.position.set(0, 1.28, 0); add(h2);
    for (let s = -1; s <= 1; s += 2){
      const st = new THREE.Mesh(new THREE.OctahedronGeometry(0.075, 0), goldSolidMat);
      st.position.set(s * 0.11, 0.86, 0); add(st);
    }
  }
}
const devilHornMat = new THREE.MeshLambertMaterial({ color: 0x1b0d24, flatShading: true });
const devilEyeMat = new THREE.MeshBasicMaterial({ color: 0xff3b6b });
const devilFlameMat = new THREE.MeshBasicMaterial({ color: 0xb56bff, transparent: true, opacity: 0.65, side: THREE.DoubleSide, depthWrite: false });
function decorateDevilMesh(e){
  const mesh = e.mesh;
  if (mesh.userData.tierParts){
    mesh.userData.tierParts.forEach(function(m){ mesh.remove(m); });
    mesh.userData.tierParts = [];
  }
  const add = function(m){ mesh.add(m); mesh.userData.tierParts.push(m); return m; };
  for (let s = -1; s <= 1; s += 2){
    const horn = new THREE.Mesh(new THREE.ConeGeometry(0.075, 0.30, 6), devilHornMat);
    horn.position.set(s * 0.13, 0.72, 0.02); horn.rotation.z = -s * 0.42; add(horn);
    const eye = new THREE.Mesh(new THREE.SphereGeometry(0.045, 6, 5), devilEyeMat);
    eye.position.set(s * 0.085, 0.55, 0.13); add(eye);
  }
  const aura = new THREE.Mesh(new THREE.TorusGeometry(0.40, 0.055, 6, 24), devilFlameMat);
  aura.rotation.x = Math.PI / 2; aura.position.set(0, 0.92, 0); add(aura);
  const foot = new THREE.Mesh(footRingGeo, devilFlameMat);
  foot.rotation.x = -Math.PI / 2; foot.position.y = 0.03; foot.scale.setScalar(1.25); add(foot);
  const cape = new THREE.Mesh(new THREE.ConeGeometry(0.34, 0.62, 7, 1, true), devilHornMat);
  cape.position.set(0, 0.28, -0.14); cape.rotation.x = 0.24; add(cape);
  /* 魔皇皇冠：三支紫紅尖刺 */
  for (let i = -1; i <= 1; i++){
    const sp = new THREE.Mesh(new THREE.ConeGeometry(0.05, 0.2, 5), devilEyeMat);
    sp.position.set(i * 0.11, 0.82 + (i === 0 ? 0.07 : 0), 0.01); add(sp);
  }
}
function makeEntity(typeKey, faction, troops, elite, giant, tier, devil){
  tier = tier || (giant ? 2 : 0);
  devil = !!devil;
  const hex = faction >= 0 ? HEX[faction] : GRAY;
  const T0 = T[typeKey];
  const geo = unitGeo(typeKey, hex);
  const mesh = new THREE.Group();
  const ol = new THREE.Mesh(outlineGeo(typeKey), outlineMat);
  mesh.add(ol); mesh.userData.outline = ol;
  mesh.add(new THREE.Mesh(geo, unitMat));
  if (elite && tier === 0){
    const cr = new THREE.Mesh(crownMeshGeo, flatVC);
    cr.position.set(0, 0.76, 0); cr.scale.setScalar(0.62);
    mesh.add(cr);
  }
  const BS = devil ? US * 3.15 : US * TIER_SCALE[tier] * (elite && tier === 0 ? 1.24 : 1);
  mesh.userData.baseScale = BS;
  mesh.position.set(0, GROUND, 0);
  mesh.scale.setScalar(BS);
  scene.add(mesh);
  const UM = devil ? { dmg: 1, def: DEVIL_ARMOR, hp: 1, spd: 1, atkSpd: 1, range: 0 } : upgMult(faction, typeKey);
  const troops0 = devil ? DEVIL_TROOPS : troops;
  const hp0 = devil ? DEVIL_HP : troops0 * T0.hp * UM.hp * TIER_HP[tier] * (elite && tier === 0 ? 1.35 : 1);
  const e = {
    eid: nextEid++, mesh: mesh, type: typeKey, faction: faction, group: null, elite: !!elite, giant: tier === 2, tier: tier, frozen: 0, upg: UM,
    devil: devil, troops: troops0, hp: hp0, maxHp: hp0,
    x: 0, z: 0, gx: 0, gz: 0, cd: Math.random() * 0.4, target: null, alive: true, dieT: 0,
    ph: Math.random() * 6.28, atk: 0, face: 0, moving: 0, offx: 0, offz: 0, pop: 0, hitT: 0
  };
  if (tier >= 1) decorateTierMesh(e);
  if (devil) decorateDevilMesh(e);
  entities.push(e);
  return e;
}

function counterMult(a, b){
  if (!b || !T[b]) return 1;
  if (T[a].beats === b) return COUNTER;
  if (T[b].beats === a) return 1 / COUNTER;
  return 1;
}

function killEntity(e, byFaction){
  if (!e.alive) return;
  e.alive = false; e.dieT = 0;
  if (e.faction >= 0) factionDeaths[e.faction] = (factionDeaths[e.faction] || 0) + 1;
  if (e.devil){
    devilState.active = false; devilState.eid = -1; devilState.life = 0;
    devilFall = 0;
    ringFx(e.x, e.z, 0xb56bff, 4.5, 0.7); sparkBurst(e.x, 1.2, e.z, 0xff6bd6, 30);
    say('👑 <b>魔皇消失咗</b>');
  }
  if (netRole !== 'guest' && byFaction !== null && byFaction !== undefined && (e.troops || 0) > 0.01) dropCoinsForEntity(e);
  if (byFaction >= 0 && byFaction !== e.faction){
    const tier = e.tier || 0;
    /* 大招共用能量：殺 40 隻普通兵充滿（大兵按比例但設上限，防一次爆回） */
    const u = ultOf(byFaction);
    if (u.charge < ULT_NEED){
      u.charge = Math.min(ULT_NEED, u.charge + (tier === 2 ? 12 : tier === 1 ? 5 : (e.elite ? 2 : 1)));
      if (u.charge >= ULT_NEED && byFaction === mySlot){
        Snd.eliteReady();
        say('🔥 <b>大招就緒</b>');
      }
    }
    pStatsOf(byFaction).kills += e.troops;
    if (byFaction === mySlot) stats.kills += e.troops;
    const el = eliteOf(byFaction);
    if (!el.ready){
      el.charge += e.troops;
      if (el.charge >= ELITE_MAX){
        el.charge = 0; el.ready = true;
        if (byFaction === mySlot){
          Snd.eliteReady();
          say('👑 <b>精英就緒</b>');
        }
      }
    }
  }
}

function formDef(e){ return 1; }   /* 陣型只決定排兵，唔再加減傷 */
function hitEntity(att, tgt, opt){
  if (!tgt || !tgt.alive) return;
  opt = opt || {};
  let mult = (att.devil ? 1 : counterMult(att.type, tgt.type)) * formDef(tgt);
  if (att.group && att.group.ambush){
    mult *= 1.35; att.group.ambush = 0;
    ringFx(att.x, att.z, 0xffe066, 1.0, 0.28);
  }
  const tier = att.tier || 0;
  const dmg = att.devil ? (DEVIL_DMG * mult / defMult(tgt)) : (T[att.type].dmg * att.troops * mult * TIER_DMG[tier] * (att.upg ? att.upg.dmg : 1) / defMult(tgt));
  tgt.hp -= dmg;
  tgt.hitT = 0.24;
  sparkBurst(tgt.x, 0.52 + tier * 0.25, tgt.z, tier >= 1 ? 0xffd166 : (mult >= 1.3 ? 0xff8f6b : 0xffe066), tier >= 1 ? 14 : 9);
  if (opt.knock !== undefined ? opt.knock > 0 : true){
    pushEntityOut(tgt, tgt.x - att.x, tgt.z - att.z, opt.knock !== undefined ? opt.knock : 0.26);
  }
  if (att.faction === mySlot || tgt.faction === mySlot || mult >= 1.3 || tier >= 1)
    dmgPop(tgt.x, tgt.z, dmg, mult >= 1.3 ? '#ff9f43' : (att.faction === mySlot ? '#ffe066' : '#ff8080'));
  Snd.hit();
  if (tgt.hp <= 0) killEntity(tgt, att.faction);
}

function shootArrow(att, tgt){
  let mult = counterMult('arch', tgt.type) * formDef(tgt);
  if (att.group && att.group.ambush){ mult *= 1.35; att.group.ambush = 0; }
  const tier = att.tier || 0;
  const total = T.arch.dmg * att.troops * mult * TIER_DMG[tier] * (att.upg ? att.upg.dmg : 1) / defMult(tgt);
  const nShot = tier >= 2 ? 3 : tier === 1 ? 2 : 1;   /* 大兵齊射多箭（總傷不變，視覺更震撼） */
  for (let s = 0; s < nShot; s++){
    const m = new THREE.Mesh(gArrow, arrowMat);
    const ox = att.x + (s - (nShot - 1) / 2) * 0.18, oz = att.z + (s - (nShot - 1) / 2) * 0.10;
    m.position.set(ox, 0.55 + tier * 0.2, oz);
    scene.add(m);
    const dur = Math.max(0.16, Math.hypot(tgt.x - att.x, tgt.z - att.z) / 4.2) + s * 0.04;
    const aim = nShot > 1 ? { x: tgt.x + (s - (nShot - 1) / 2) * 0.35, z: tgt.z + (s - (nShot - 1) / 2) * 0.22, alive: true } : tgt;
    arrows.push({ m: m, x0: ox, z0: oz, tgt: aim, realTgt: tgt, t: 0, dur: dur, dmg: total / nShot, faction: att.faction });
  }
  sparkBurst(att.x, 0.55, att.z, 0xffffff, 2);
  Snd.arrow();
}

function updateArrows(dt){
  for (let i = arrows.length - 1; i >= 0; i--){
    const a = arrows[i];
    a.t += dt;
    if (a.t >= a.dur){
      scene.remove(a.m);
      arrows.splice(i, 1);
      const tg = a.tgt;
      const real = a.realTgt && a.realTgt.alive ? a.realTgt : (tg && tg.alive ? tg : null);
      if (real){
        const dmg = a.dmg * formDef(real);
        real.hp -= dmg;
        real.hitT = 0.22;
        sparkBurst(real.x, 0.52, real.z, 0xffffff, 6);
        pushEntityOut(real, real.x - (a.x0 || 0), real.z - (a.z0 || 0), 0.18);
        if (a.faction === mySlot || real.faction === mySlot) dmgPop(real.x, real.z, dmg, a.faction === mySlot ? '#ffe066' : '#ff8080');
        Snd.hit();
        if (real.hp <= 0) killEntity(real, a.faction);
      }
      continue;
    }
    const k = a.t / a.dur;
    const tx = a.tgt ? a.tgt.x : a.x0, tz = a.tgt ? a.tgt.z : a.z0;
    const ax = a.x0 + (tx - a.x0) * k, ay = 0.55 + Math.sin(Math.PI * k) * 0.55, az = a.z0 + (tz - a.z0) * k;
    a.m.position.set(ax, ay, az);
    a.m.rotation.y = Math.atan2(tx - a.x0, tz - a.z0);
    a.m.rotation.x = Math.PI / 2;
    if (Math.random() < 0.65) spark(ax, ay, az, 0xfff3b0);
  }
}

/* ================= 魔皇遠程法術彈 ================= */
const devilOrbGeo = new THREE.SphereGeometry(0.30, 10, 8);
const devilOrbMat = new THREE.MeshBasicMaterial({ color: 0xd98bff });
const devilOrbCoreMat = new THREE.MeshBasicMaterial({ color: 0xfff0ff });
function spawnDevilBoltVisual(x0, z0, tx, tz, faction, tgt){
  const grp = new THREE.Group();
  grp.add(new THREE.Mesh(devilOrbGeo, devilOrbMat));
  const core = new THREE.Mesh(devilOrbGeo, devilOrbCoreMat); core.scale.setScalar(0.45); grp.add(core);
  grp.position.set(x0, GROUND + 1.7, z0);
  scene.add(grp);
  const d = Math.hypot(tx - x0, tz - z0);
  devilBolts.push({ m: grp, x0: x0, z0: z0, tx: tx, tz: tz, t: 0, dur: Math.max(0.24, d / 11), faction: faction, tgt: tgt || null });
  ringFx(x0, z0, 0xb56bff, 1.1, 0.3);
  try { Snd.arrow(); } catch (err) {}
}
function devilCastBolt(e, tgt){
  let tx, tz;
  if (tgt && typeof tgt.x === 'number'){ tx = tgt.x; tz = tgt.z; }
  else { tx = e.x + Math.sin(e.face) * 4.5; tz = e.z + Math.cos(e.face) * 4.5; }
  spawnDevilBoltVisual(e.x, e.z, tx, tz, e.faction, tgt);
  sparkBurst(e.x, 1.4, e.z, 0xc77dff, 6);
}
function updateDevilBolts(dt){
  for (let i = devilBolts.length - 1; i >= 0; i--){
    const b = devilBolts[i];
    b.t += dt;
    const k = Math.min(1, b.t / b.dur);
    const x = b.x0 + (b.tx - b.x0) * k, z = b.z0 + (b.tz - b.z0) * k;
    const y = GROUND + 0.3 + 1.5 * (1 - k) + Math.sin(k * Math.PI) * 1.3;
    b.m.position.set(x, y, z);
    b.m.scale.setScalar(1 + Math.sin(k * Math.PI) * 0.55);
    if (Math.random() < 0.8) spark(x, y, z, 0xc77dff);
    if (k < 1) continue;
    scene.remove(b.m);
    devilBolts.splice(i, 1);
    devilBoltImpact(b);
  }
}
function devilBoltImpact(b){
  const rad = 1.9;
  for (let i = 0; i < entities.length; i++){
    const o = entities[i];
    if (!o.alive || o.faction === b.faction || o.voided || o.devil || (o.invisT || 0) > 0) continue;
    const d = Math.hypot(o.x - b.tx, o.z - b.tz);
    if (d > rad) continue;
    const dm = DEVIL_DMG * (1 - 0.4 * (d / rad)) / defMult(o);
    o.hp -= dm; o.hitT = 0.24;
    pushEntityOut(o, o.x - b.tx, o.z - b.tz, 0.35);
    if (b.faction === mySlot || o.faction === mySlot) dmgPop(o.x, o.z, dm, '#e08cff');
    if (o.hp <= 0) killEntity(o, b.faction);
  }
  ringFx(b.tx, b.tz, 0xb56bff, rad * 1.08, 0.45);
  ringFx(b.tx, b.tz, 0xff5b9e, 1.15, 0.3);
  sparkBurst(b.tx, 0.55, b.tz, 0xc77dff, 18);
  if (Math.hypot(b.tx - cam.x, b.tz - cam.z) < 12) hitShake = Math.max(hitShake, 0.18);
  try { Snd.boom(); } catch (err) {}
  if (netRole === 'host') broadcastEv({ k: 'fx', f: { kind: 'devilBoom', x: b.tx, z: b.tz } });
}

/* ================= 部隊（group） ================= */
function spawnEntities(g, cx, cz, spread, elite){
  let idx = 0;
  const keys = Object.keys(g.counts);
  for (let ki = 0; ki < keys.length; ki++){
    const k = keys[ki];
    const c = g.counts[k];
    if (!(c >= 0.6) || !T[k]) continue;
    const n = Math.max(1, Math.min(MAXENT, Math.ceil(c / SQUAD)));
    const each = c / n;
    for (let i = 0; i < n; i++){
      const e = makeEntity(k, g.owner, each, elite);
      e.group = g;
      const off = formationOffset(idx, 'wedge', 99);
      e.x = cx + off.x; e.z = cz + off.z;
      e.offx = off.x; e.offz = off.z;
      e.mesh.position.set(e.x, GROUND, e.z);
      g.entities.push(e);
      idx++;
    }
  }
}

function makeGroupLabel(g){
  const el = document.createElement('div');
  el.className = 'alabel';
  el.style.borderColor = CSS[g.owner];
  el.style.display = 'none';
  labelsEl.appendChild(el);
  g.labelEl = el; g.lastLabel = ''; g.lastVis = false;
}

function createGroupFrom(city, counts, target, single, elite){
  const g = {
    id: nextGid++, owner: city.owner, kind: 'march', counts: counts, entities: [], state: 'march',
    calm: 0, arrived: false, x: city.x, z: city.z, tx: city.x, tz: city.z, target: target,     labelEl: null,
    single: single || null, dead: false, ambush: target.type === 'group' ? 1 : 0
  };
  spawnEntities(g, city.x, city.z, 0.15, elite);
  makeGroupLabel(g);
  groups.push(g);
  return g;
}
function createMarchGroup(owner, typeKey, n, target, single){
  const counts = {}; counts[typeKey] = n;
  return createGroupFrom(cities[owner], counts, target, single ? typeKey : null);
}

/* ---- 玩家手動兵團 + 排兵陣型 ---- */
const FORM_GAP = 1.12;   /* 兵與兵之間嘅排位距離：要大過模型闊度，先睇得出陣型 */
function formationOffset(i, form, total){
  const G = FORM_GAP;
  if (form === 'line'){
    /* 整齊排列：橫直對齊嘅方陣 */
    const n = Math.max(total || 9, i + 1);
    const side = Math.max(2, Math.ceil(Math.sqrt(n)));
    const row = Math.floor(i / side), col = i % side;
    return { x: (col - (side - 1) / 2) * G, z: (row - (side - 1) / 2) * G };
  }
  if (form === 'circle'){
    /* 圓形：一圈一圈平均分佈（內圈最多 8 個，外面每圈按圓周加人；每圈有幾多就平均分幾多） */
    const nn = Math.max(total || 9, i + 1);
    let ring = 1, start = 0, cap = 8, rem = nn;
    while (i >= start + cap){
      start += cap; rem -= cap; ring++;
      cap = Math.max(8, Math.round((Math.PI * 2 * ring * 1.58) / G));
    }
    const cnt = Math.max(1, Math.min(cap, rem));
    const radius = ring * 1.58;
    const within = i - start, ang = (within / cnt) * Math.PI * 2 - Math.PI / 2;
    return { x: Math.cos(ang) * radius, z: Math.sin(ang) * radius };
  }
  /* wedge：箭嘴形狀，最前 1 隻、後面每排加 1 隻 */
  const row = Math.floor((Math.sqrt(8 * i + 1) - 1) / 2);
  const idx = i - (row * (row + 1)) / 2;
  return { x: (idx - row / 2) * G, z: -(row * G * 0.95) };
}
function layoutMultiGroups(mk, formOverride){
  if (!mk) return false;
  const gs = [];
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (!g.dead && g.kind === 'player' && g.multiKey === mk) gs.push(g);
  }
  if (!gs.length) return false;
  const all = [];
  for (let gi = 0; gi < gs.length; gi++){
    const es = gs[gi].entities;
    for (let i = 0; i < es.length; i++) if (es[i].alive) all.push(es[i]);
  }
  if (!all.length) return false;
  const form = formOverride || gs[0].multiForm || gs[0].form || 'line';
  const offs = all.map(function(e, i){ return formationOffset(i, form, all.length); });
  let mx = 0, mz = 0;
  for (let i = 0; i < offs.length; i++){ mx += offs[i].x; mz += offs[i].z; }
  mx /= all.length; mz /= all.length;
  for (let i = 0; i < all.length; i++){
    const e = all[i], nox = offs[i].x - mx, noz = offs[i].z - mz;
    if (e.offx === undefined || Math.hypot(e.offx - nox, e.offz - noz) > 0.35) e.moveDone = false;
    e.offx = nox; e.offz = noz;
  }
  for (let gi = 0; gi < gs.length; gi++){ gs[gi].form = form; gs[gi].multiForm = form; }
  return true;
}
function clearMultiKeyOf(g){
  if (!g || !g.multiKey) return;
  const mk = g.multiKey;
  g.multiKey = null;
  layoutMultiGroups(mk);
}
function applyFormation(g, form){
  if (!g || g.dead || g.kind !== 'player') return;
  if (g.multiKey){ g.form = form; g.multiForm = form; layoutMultiGroups(g.multiKey, form); return; }
  g.form = form;
  const alive = g.entities.filter(function(e){ return e.alive; });
  const n = alive.length;
  if (!n) return;
  let mx = 0, mz = 0;
  const offs = alive.map(function(e, i){ const o = formationOffset(i, form, n); mx += o.x; mz += o.z; return o; });
  mx /= n; mz /= n;
  for (let i = 0; i < n; i++){
    alive[i].offx = offs[i].x - mx; alive[i].offz = offs[i].z - mz;
  }
}
function createPlayerSquad(x, z, isHome, slot, form){
  const g = {
    id: nextGid++, owner: slot === undefined ? mySlot : slot, kind: 'player', counts: {}, entities: [], state: 'idle',
    calm: 0, arrived: true, x: x, z: z, tx: x, tz: z, target: null,
    order: { type: 'move', x: x, z: z }, orderPoint: { x: x, z: z },
    labelEl: null, single: null, dead: false, ambush: 0, form: form || 'line',
    sel: -1, selected: false, homeRally: !!isHome, multiKey: null, multiForm: null, wantMerge: false
  };
  makeGroupLabel(g);
  groups.push(g);
  return g;
}
function addSoldierToSquad(g, typeKey, elite){
  const e = makeEntity(typeKey, g.owner, elite ? 2.4 : 1, elite);
  e.group = g;
  const off = formationOffset(g.entities.length, g.form, g.entities.length + 1);
  e.offx = off.x; e.offz = off.z;
  e.x = g.x + off.x; e.z = g.z + off.z;
  e.mesh.position.set(e.x, GROUND, e.z);
  g.entities.push(e);
  e.moveDone = false;
  applyFormation(g, g.form);   /* 每次加人都重排整隊（或全選聯合大陣）陣位，杜絕槽位重疊 */
  return e;
}
function homeSquad(slot){
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.kind === 'player' && g.owner === slot && g.homeRally && !g.dead) return g;
  }
  return null;
}
function spawnPlayerSoldier(slot, typeKey, elite){
  const me = cities[slot];
  if (!me || !me.alive) return false;
  const rp = rallyOf(slot);
  let g = homeSquad(slot);
  /* 唔再因為被選中（g.sel === slot）就開新小隊！集結隊留喺城邊穩定接新兵，避免一全選就爆出幾十隊碎隊 */
  if (g && (Math.hypot(g.x - rp.x, g.z - rp.z) > 2.6 ||
            (g.order && g.order.type === 'attack'))){
    g.homeRally = false;
    g = null;
  }
  if (!g) g = createPlayerSquad(rp.x, rp.z, true, slot);
  addSoldierToSquad(g, typeKey, elite);
  pStatsOf(slot).spawns++;
  if (slot === mySlot){ stats.spawns++; Snd.card(typeKey); }
  ringFx(rp.x, rp.z, elite ? 0xffe066 : HEX[slot], elite ? 2.2 : 0.9, 0.28);
  return true;
}

/* ---- 巨人合成：50 隻同款兵（非精英）合一隻巨人 ---- */
function myTypeTroops(slot, k){
  /* 只計普通小兵（高級／終極大兵獨立計算，唔再同小兵池溝埋） */
  let n = 0;
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (e.alive && e.faction === slot && (e.tier || 0) === 0 && !e.elite && e.type === k) n += e.troops;
  }
  return n;
}
function consumeTroops(slot, need, near){
  /* 犧牲士兵（非精英非巨人）：near 有值就近嘅優先被吸走；回傳實際食咗幾多，唔夠返 -1 */
  const list = [];
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (e.alive && e.faction === slot && !e.giant && !e.elite && T[e.type]) list.push(e);
  }
  let tot = 0;
  for (let i = 0; i < list.length; i++) tot += list[i].troops;
  if (tot < need) return -1;
  if (near) list.sort(function(a, b){
    const da = (a.x - near.x) * (a.x - near.x) + (a.z - near.z) * (a.z - near.z);
    const db = (b.x - near.x) * (b.x - near.x) + (b.z - near.z) * (b.z - near.z);
    return da - db;
  });
  let left = need;
  for (let i = 0; i < list.length && left > 0; i++){
    const e = list[i];
    const take = Math.min(e.troops, left);
    e.troops -= take; left -= take;
    if (e.troops <= 0.01){ e.troops = 0; killEntity(e, -1); e.dieT = 0; }
    else { const r = e.troops / (e.troops + take); e.hp *= r; e.maxHp *= r; }
    if (near && Math.random() < 0.5) spark(e.x, 0.7, e.z, 0xbda8ff);
  }
  for (let i = 0; i < list.length; i++){ const e = list[i]; if (e.alive && e.group) recomputeCounts(e.group); }
  return need - left;
}
/* ================= 自動階段進化（房主權威）：同一兵團 20 同款小兵 → 1 高級兵；5 高級兵 → 1 終極兵 ================= */
const evoJobs = [];
let nextEvoId = 1, evoScanAcc = 0;
function startEvoJob(g, k, toTier, list){
  let cx = 0, cz = 0;
  for (let i = 0; i < list.length; i++){ cx += list[i].x; cz += list[i].z; }
  cx /= list.length; cz /= list.length;
  const z = { id: nextEvoId++, slot: g.owner, k: k, toTier: toTier, gid: g.id, ids: list.map(function(e){ return e.eid; }), x: cx, z: cz, t: 0, dur: EVO_DUR };
  evoJobs.push(z);
  for (let i = 0; i < list.length; i++){
    list[i].evoing = z.id; list[i].evoCx = cx; list[i].evoCz = cz;
  }
  const f = { kind: 'evoStart', id: z.id, x: cx, z: cz, k: k, tier: toTier, slot: z.slot, dur: EVO_DUR };
  playFx(f);
  broadcastEv({ k: 'fx', f: f });
}
const EVO_GATHER_DIST = [3.2, 3.6];   /* 必須行到附近呢個距離內先合成，唔可以遠距離直接合體 */
function pickEvoCluster(list, need, maxR){
  if (list.length < need) return null;
  const R2 = maxR * maxR;
  for (let s = 0; s < list.length; s++){
    const seed = list[s], near = [];
    for (let i = 0; i < list.length; i++){
      const dx = list[i].x - seed.x, dz = list[i].z - seed.z, d2 = dx * dx + dz * dz;
      if (d2 <= R2) near.push({ e: list[i], d2: d2 });
    }
    if (near.length < need) continue;
    near.sort(function(a, b){ return a.d2 - b.d2; });
    const pick = near.slice(0, need).map(function(x){ return x.e; });
    let cx = 0, cz = 0;
    for (let i = 0; i < pick.length; i++){ cx += pick[i].x; cz += pick[i].z; }
    cx /= need; cz /= need;
    let ok = true;
    for (let i = 0; i < pick.length; i++){
      const dx = pick[i].x - cx, dz = pick[i].z - cz;
      if (dx * dx + dz * dz > R2){ ok = false; break; }
    }
    if (ok) return pick;
  }
  return null;
}
function scanEvoGroups(){
  const busy = {};
  for (let j = 0; j < evoJobs.length; j++) evoJobs[j].ids.forEach(function(id){ busy[id] = true; });
  for (let gi = 0; gi < groups.length; gi++){
    const g = groups[gi];
    if (g.dead || g.kind !== 'player' || g.owner < 0 || !cities[g.owner] || !cities[g.owner].alive) continue;
    for (let ti = 0; ti < TYPEKEYS.length; ti++){
      const k = TYPEKEYS[ti], t0 = [], t1 = [];
      for (let ei = 0; ei < g.entities.length; ei++){
        const e = g.entities[ei];
        if (!e.alive || e.voided || e.devil || e.faction !== g.owner || busy[e.eid] || e.evoing) continue;
        if ((e.tier || 0) === 0) t0.push(e); else if (e.tier === 1) t1.push(e);
      }
      const pick5 = pickEvoCluster(t1, EVO_T2_NEED, EVO_GATHER_DIST[1]);
      if (pick5){ startEvoJob(g, k, 2, pick5); pick5.forEach(function(e){ busy[e.eid] = true; }); }
      const pick20 = pickEvoCluster(t0, EVO_T1_NEED, EVO_GATHER_DIST[0]);
      if (pick20){ startEvoJob(g, k, 1, pick20); pick20.forEach(function(e){ busy[e.eid] = true; }); }
    }
  }
}
function forceEvoForTest(slot, k, toTier){
  const g = homeSquad(slot) || createPlayerSquad(rallyOf(slot).x, rallyOf(slot).z, true, slot);
  const need = toTier === 2 ? EVO_T2_NEED : EVO_T1_NEED, t = toTier === 2 ? 1 : 0;
  for (let i = 0; i < need; i++){
    const e = makeEntity(k, slot, TIER_TROOPS[t], false, false, t);
    e.group = g;
    const off = formationOffset(g.entities.length, g.form, g.entities.length + 1);
    e.offx = off.x; e.offz = off.z; e.x = g.x + off.x; e.z = g.z + off.z;
    e.mesh.position.set(e.x, GROUND, e.z);
    g.entities.push(e);
  }
  recomputeCounts(g);
  return true;
}
function updateEvos(dt){
  if (window.__noEvo) return;
  evoScanAcc += dt;
  if (evoScanAcc >= 0.25){ evoScanAcc = 0; scanEvoGroups(); }
  for (let i = evoJobs.length - 1; i >= 0; i--){
    const z = evoJobs[i];
    z.t += dt;
    if (Math.random() < dt * 34){
      const a = Math.random() * 6.28, d = 0.3 + Math.random() * (z.toTier === 2 ? 1.8 : 1.2);
      spark(z.x + Math.cos(a) * d, 0.15, z.z + Math.sin(a) * d, z.toTier === 2 ? 0xffae3a : 0xffe066);
    }
    if (z.t < z.dur) continue;
    /* 1.5 秒完成：消耗參與變身嘅單位 → 誕生一隻進化單位 */
    evoJobs.splice(i, 1);
    let g = null;
    for (let j = 0; j < groups.length; j++) if (groups[j].id === z.gid){ g = groups[j]; break; }
    const idSet = {};
    z.ids.forEach(function(id){ idSet[id] = true; });
    for (let j = 0; j < entities.length; j++){
      const e = entities[j];
      if (!idSet[e.eid]) continue;
      e.alive = false; e.voided = true; e.evoing = 0; e.dieT = 99;
      if (e.mesh) scene.remove(e.mesh);
    }
    for (let j = 0; j < entities.length; j++) if (entities[j].voided){ entities.splice(j, 1); j--; }
    if (g && !g.dead) g.entities = g.entities.filter(function(x){ return !idSet[x.eid]; });
    if (!g || g.dead){
      g = homeSquad(z.slot);
      if (!g) g = createPlayerSquad(z.x, z.z, true, z.slot);
    }
    const e = makeEntity(z.k, z.slot, TIER_TROOPS[z.toTier], false, z.toTier === 2, z.toTier);
    e.group = g; e.x = z.x; e.z = z.z; e.gx = z.x; e.gz = z.z;
    e.offx = z.x - g.x; e.offz = z.z - g.z;
    e.mesh.position.set(e.x, GROUND, e.z);
    for (let k = 0; k < g.entities.length; k++){ const u = g.entities[k]; u._preOx = u.offx; u._preOz = u.offz; }
    g.entities.push(e);
    applyFormation(g, g.form);   /* 有 multiKey 時會重排成個聯合大陣，唔會打亂全選隊形 */
    for (let k = 0; k < g.entities.length; k++){
      const u = g.entities[k];
      if (u.alive){
        if (u === e || u._preOx === undefined || Math.hypot(u.offx - u._preOx, u.offz - u._preOz) > 0.35) u.moveDone = false;
        u._preOx = u._preOz = undefined;
      }
    }
    g.arrived = false;
    recomputeCounts(g);
    const f = { kind: 'evoDone', id: z.id, x: z.x, z: z.z, k: z.k, tier: z.toTier, slot: z.slot };
    playFx(f);
    broadcastEv({ k: 'fx', f: f });
  }
}

/* ---- 魔法：1.2 秒詠唱預警（俾人走位）→ 落地持續效果／瞬間爆發（房主權威計傷害） ---- */
const spellZones = [];
const clientZones = {};          /* 已播過預警嘅 zone id，防止 ev + snapshot 重複播 */
const impactSeen = {};
let nextZoneId = 1;
let lastSpellCd = [];
const SPELL_CD = 2.6;            /* 手牌制：全法術共用 2.6 秒短冷卻 */
const spellCdLeft = [];          /* 畫面顯示用剩餘冷卻秒數（房主／客戶端同步） */
function spellDenyFeedback(slot, msg){
  if (slot === mySlot){ Snd.deny(); say(msg); return; }
  if (netRole === 'host') broadcastEv({ k: 'spellDeny', slot: slot, msg: msg });
}
function impactFx(id, k, x, z, slot, dur, pts){
  if (impactSeen[id]) return;
  impactSeen[id] = true;
  playFx({ kind: 'impact', id: id, k: k, x: x, z: z, slot: slot, dur: dur, pts: pts || null });
  if (Object.keys(impactSeen).length > 80) delete impactSeen[Object.keys(impactSeen)[0]];
}
function beginSpell(slot, k, x, z){
  const sp = SPELLS[k];
  if (!sp) return false;
  const zone = { id: nextZoneId++, slot: slot, k: k, x: x, z: z, t: 0, cast: sp.cast, dur: sp.dur || 0, fired: false, tick: 0, wave: 0 };
  spellZones.push(zone);
  clientZones[zone.id] = true;
  playFx({ kind: 'cast', id: zone.id, k: k, x: x, z: z, slot: slot, radius: sp.radius, cast: sp.cast });
  broadcastEv({ k: 'fx', f: { kind: 'cast', id: zone.id, k: k, x: x, z: z, slot: slot, radius: sp.radius, cast: sp.cast } });
  if (slot === mySlot){
    Snd.cast();
    say(sp.icon + ' <b>' + sp.name + '</b>');
  }
  return true;
}
function spellAreaDamage(slot, k, x, z, dmg){
  /* 法術只傷敵方單位，絕不扣城堡血量／佔領城堡（破城只能靠士兵） */
  const sp = SPELLS[k], r2 = sp.radius * sp.radius;
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || e.faction === slot) continue;
    const dx = e.x - x, dz = e.z - z;
    if (dx * dx + dz * dz > r2) continue;
    e.hp -= dmg; e.hitT = 0.25;
    if (e.hp <= 0) killEntity(e, slot);
    else if (dmg >= 10) dmgPop(e.x, e.z, dmg, '#ff8f4a');
  }
}
function forEachEnemyAt(slot, x, z, radius, fn){
  const r2 = radius * radius;
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || e.voided || e.abducted || e.faction === slot) continue;
    const dx = e.x - x, dz = e.z - z;
    if (dx * dx + dz * dz <= r2) fn(e, Math.sqrt(dx * dx + dz * dz), dx, dz);
  }
}
function pushEntityOut(e, dx, dz, dist){
  const d = Math.hypot(dx, dz) || 1;
  let nx = e.x + dx / d * dist, nz = e.z + dz / d * dist;
  const rr = Math.hypot(nx, nz);
  if (rr > R - 0.4){ nx *= (R - 0.4) / rr; nz *= (R - 0.4) / rr; }
  slideMove(e, nx, nz);
  e.gx = e.x; e.gz = e.z;
}
function resolveSpell(z){
  const sp = SPELLS[z.k];
  z.fired = true;
  let chainPts = null;
  if (z.k === 'fire'){
    spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dps * 0.25);
  } else if (z.k === 'ice'){
    forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e){ e.frozen = sp.freeze; e.target = null; });
    spellAreaDamage(z.slot, z.k, z.x, z.z, 12);
  } else if (z.k === 'bolt'){
    spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dmg);
    hitShake = Math.min(0.32, hitShake + 0.22);
  } else if (z.k === 'poison'){
    spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dps * 0.4);
  } else if (z.k === 'heal'){
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (!e.alive || e.faction !== z.slot) continue;
      if (Math.hypot(e.x - z.x, e.z - z.z) <= sp.radius){
        const amt = Math.max(5, Math.round(e.maxHp * 0.40));
        e.hp = Math.min(e.maxHp, e.hp + amt);
      }
    }
    ringFx(z.x, z.z, 0x5ef29b, sp.radius * 1.5, 0.7);
  } else if (z.k === 'rage'){
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (e.alive && e.faction === z.slot && Math.hypot(e.x - z.x, e.z - z.z) <= sp.radius) e.rageT = 7.0;
    }
    ringFx(z.x, z.z, 0xff7043, sp.radius * 1.5, 0.7);
  } else if (z.k === 'invis'){
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (e.alive && e.faction === z.slot && Math.hypot(e.x - z.x, e.z - z.z) <= sp.radius){ e.invisT = 6.0; e.target = null; }
    }
    ringFx(z.x, z.z, 0xcfe6ff, sp.radius * 1.5, 0.7);
  } else if (z.k === 'arrows'){
    spellAreaDamage(z.slot, z.k, z.x, z.z, 14);
  } else if (z.k === 'tornadoS'){
    z.tick = 0.3;
  } else if (z.k === 'chain'){
    const hits = [];
    forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e, d){ hits.push({ e: e, d: d }); });
    hits.sort(function(a, b){ return a.d - b.d; });
    chainPts = [];
    const n = Math.min(20, hits.length);
    for (let i = 0; i < n; i++){
      const e = hits[i].e;
      e.hp -= 34 / defMult(e); e.hitT = 0.25;
      if (e.hp <= 0) killEntity(e, z.slot); else dmgPop(e.x, e.z, 34, '#fff27a');
      chainPts.push([+e.x.toFixed(2), +e.z.toFixed(2)]);
    }
    hitShake = Math.min(0.32, hitShake + 0.18);
  } else if (z.k === 'meteorS'){
    spellAreaDamage(z.slot, z.k, z.x, z.z, 72);
    hitShake = Math.min(0.42, hitShake + 0.34);
  } else if (z.k === 'blackhole'){
    forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e, d, dx, dz){
      if (d > 0.45){ const mv = Math.min(d - 0.35, 0.7); slideMove(e, e.x - dx / d * mv, e.z - dz / d * mv); e.gx = e.x; e.gz = e.z; }
      e.hp -= 3;
      if (e.hp <= 0) killEntity(e, z.slot);
    });
  } else if (z.k === 'earthquake'){
    forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e, d, dx, dz){
      pushEntityOut(e, dx, dz, 2.6);
      e.stunT = Math.max(e.stunT || 0, 1.1); e.target = null;
    });
    spellAreaDamage(z.slot, z.k, z.x, z.z, 48);
    hitShake = Math.min(0.42, hitShake + 0.35);
  }
  impactFx(z.id, z.k, z.x, z.z, z.slot, z.dur, chainPts);
  broadcastEv({ k: 'fx', f: { kind: 'impact', id: z.id, k: z.k, x: z.x, z: z.z, slot: z.slot, radius: sp.radius, dur: z.dur, pts: chainPts } });
}
function updateSpellZones(dt){
  for (let i = spellZones.length - 1; i >= 0; i--){
    const z = spellZones[i];
    z.t += dt;
    const sp = SPELLS[z.k];
    if (z.t < z.cast) continue;
    if (!z.fired) resolveSpell(z);
    if (z.t >= z.cast + Math.max(z.dur, 0.9)) { spellZones.splice(i, 1); continue; }
    z.tick += dt;
    if (z.k === 'fire' && z.t < z.cast + z.dur){
      if (z.tick >= 0.25){
        z.tick = 0;
        spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dps * 0.25);
        sparkBurst(z.x + (Math.random() - 0.5) * sp.radius, 0.5, z.z + (Math.random() - 0.5) * sp.radius, 0xff8f4a, 4);
      }
    } else if (z.k === 'ice' && z.t < z.cast + z.dur){
      if (z.tick >= 0.4){
        z.tick = 0;
        forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e){ e.frozen = Math.max(e.frozen, 1.0); e.target = null; });
      }
    } else if (z.k === 'poison' && z.t < z.cast + z.dur){
      if (z.tick >= 0.4){
        z.tick = 0;
        spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dps * 0.4);
        spark(z.x + (Math.random() - 0.5) * sp.radius * 1.6, 0.4, z.z + (Math.random() - 0.5) * sp.radius * 1.6, 0x6ee04a);
      }
    } else if (z.k === 'arrows' && z.t < z.cast + z.dur){
      if (z.tick >= 0.4){ z.tick = 0; spellAreaDamage(z.slot, z.k, z.x, z.z, 14); }
    } else if (z.k === 'tornadoS' && z.t < z.cast + z.dur){
      if (z.tick >= 0.35){
        z.tick = 0;
        forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e, d){
          const a = Math.atan2(e.z - z.z, e.x - z.x) + 1.15 + (Math.random() - 0.5) * 0.8;
          const nr = Math.min(sp.radius * 1.25, Math.max(0.6, d + (Math.random() - 0.35) * 1.6));
          const nx = z.x + Math.cos(a) * nr, nz = z.z + Math.sin(a) * nr;
          e.x = nx; e.z = nz; e.gx = nx; e.gz = nz; e.target = null; e.moving = 0;
          e.stunT = Math.max(e.stunT || 0, 0.45);
          e.hp -= 5;
          if (e.hp <= 0) killEntity(e, z.slot);
        });
      }
    } else if (z.k === 'blackhole' && z.t < z.cast + z.dur){
      if (z.tick >= 0.2){
        z.tick = 0;
        forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e, d, dx, dz){
          if (d > 0.5){ const mv = Math.min(d - 0.4, 1.25 * 0.2 * 2.5); slideMove(e, e.x - dx / d * mv, e.z - dz / d * mv); e.gx = e.x; e.gz = e.z; }
          e.hp -= 2;
          if (e.hp <= 0) killEntity(e, z.slot);
        });
      }
    } else if (z.k === 'meteorS' && z.t < z.cast + z.dur){
      if (z.tick >= 0.35){
        z.tick = 0;
        spellAreaDamage(z.slot, z.k, z.x, z.z, 8);
        sparkBurst(z.x + (Math.random() - 0.5) * sp.radius, 0.5, z.z + (Math.random() - 0.5) * sp.radius, 0xff6a2a, 6);
      }
    } else if (z.k === 'earthquake' && z.t < z.cast + z.dur){
      if (z.tick >= 0.42){
        z.tick = 0; z.wave = (z.wave || 0) + 1;
        forEachEnemyAt(z.slot, z.x, z.z, sp.radius, function(e, d, dx, dz){
          pushEntityOut(e, dx, dz, 1.5); e.stunT = Math.max(e.stunT || 0, 0.7); e.target = null;
        });
        spellAreaDamage(z.slot, z.k, z.x, z.z, 16);
        if (netRole !== 'guest') broadcastEv({ k: 'fx', f: { kind: 'quakeWave', x: z.x, z: z.z, r: sp.radius } });
        quakeRingFx(z.x, z.z, sp.radius);
      }
    }
  }
}
function quakeRingFx(x, z, R){
  const ring = fxMesh(new THREE.RingGeometry(0.3, 0.55, 40), 0xffd166, 0.92, x, GROUND + 0.12, z);
  ring.rotation.x = -Math.PI / 2;
  spellFx.push({ t: 0, dur: 0.65, kind: 'shockWave', meshes: [ring], r: R });
}

function broadcastEv(o){
  o.t = 'ev';
  try { Net.send(o); } catch (err) {}
}

/* ---- 全端特效（房主本地行 + guests 經 ev 收） ---- */
const spellFx = [];
function fxMesh(geo, color, opacity, x, y, z){
  const m = new THREE.Mesh(geo, new THREE.MeshBasicMaterial({ color: color, transparent: true, opacity: opacity, depthWrite: false, side: THREE.DoubleSide }));
  m.position.set(x, y, z);
  scene.add(m);
  return m;
}
const evoStartSeen = {};
function makeEvoBolt(cx, cz, R){
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(new Float32Array(8 * 3), 3));
  const ln = new THREE.Line(geo, new THREE.LineBasicMaterial({ color: 0xfff6b0, transparent: true, opacity: 0.95 }));
  scene.add(ln);
  updateEvoBolt(ln, cx, cz, R);
  return ln;
}
function updateEvoBolt(ln, cx, cz, R){
  const a = ln.geometry.attributes.position.array;
  const off = Math.random() * 6.28, rr = R * (0.35 + Math.random() * 0.55);
  for (let i = 0; i < 8; i++){
    const k = i / 7, jitter = (i === 0 || i === 7 ? 0.1 : 0.45) * R;
    a[i * 3] = cx + Math.cos(off) * rr + (Math.random() - 0.5) * jitter * 2;
    a[i * 3 + 1] = 0.2 + k * 4.6;
    a[i * 3 + 2] = cz + Math.sin(off) * rr + (Math.random() - 0.5) * jitter * 2;
  }
  ln.geometry.attributes.position.needsUpdate = true;
}
function flashScreen(strong){
  const el = $('evoFlash');
  if (!el) return;
  el.style.transition = 'none'; el.style.opacity = strong ? '0.85' : '0.42';
  requestAnimationFrame(function(){
    requestAnimationFrame(function(){ el.style.transition = 'opacity .42s ease-out'; el.style.opacity = '0'; });
  });
}
function textPopWorld(x, z, text, color, fontSize){
  const p = project(x, 2.9, z);
  const el = document.createElement('div');
  el.className = 'pop';
  el.textContent = text;
  el.style.color = color || '#ffd166';
  el.style.fontSize = (fontSize || 18) + 'px';
  el.style.left = p.x + 'px'; el.style.top = p.y + 'px';
  labelsEl.appendChild(el);
  setTimeout(function(){ if (el.parentNode) el.parentNode.removeChild(el); }, 850);
}
/* 共用「真·漏斗龍捲風」：上窄下闊多層旋風筒 + 3 條螺旋氣流帶 + 地面塵圈 + 飛起碎屑 */
function makeTwisterParts(rad, h){
  rad = rad || 2.3; h = h || 7.2;
  const layers = [], ribbons = [], debris = [], all = [];
  for (let i = 0; i < 9; i++){
    const k = i / 9, k2 = (i + 1) / 9;
    const rBot = rad * (1.08 - k * 0.96) + 0.16, rTop = rad * (1.08 - k2 * 0.96) + 0.16;
    const m = fxMesh(new THREE.CylinderGeometry(rTop, rBot, h / 9 + 0.14, 24, 1, true),
      i % 2 ? 0x5b7fa6 : 0xd6ebfc, 0.42 + k * 0.22, Math.cos(k * 7.2) * 0.28 * (1 - k), h / 18 + i * (h / 9), Math.sin(k * 7.2) * 0.28 * (1 - k));
    m.rotation.z = 0.10;
    layers.push(m); all.push(m);
  }
  for (let b = 0; b < 3; b++){
    const pts = [];
    for (let i = 0; i <= 24; i++){
      const k = i / 24, a = k * Math.PI * 5.2 + b * Math.PI * 2 / 3;
      const rr = rad * (1.04 - k * 0.96) + 0.18;
      pts.push(new THREE.Vector3(Math.cos(a) * rr, 0.18 + k * h, Math.sin(a) * rr));
    }
    const rb = fxMesh(new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts), 36, 0.12, 6, false), b === 0 ? 0xffffff : 0x2d4e70, 0.90, 0, 0, 0);
    ribbons.push(rb); all.push(rb);
  }
  const dust = fxMesh(new THREE.RingGeometry(rad * 0.55, rad * 1.28, 36), 0x7a6448, 0.55, 0, 0.06, 0);
  dust.rotation.x = -Math.PI / 2;
  all.push(dust);
  for (let i = 0; i < 9; i++){
    const a = i * 0.7, rr = rad * (0.55 + (i % 3) * 0.18), yy = 0.25 + (i % 5) * (h / 6);
    const db = fxMesh(new THREE.BoxGeometry(0.14, 0.11, 0.14), i % 2 ? 0x8b6f4e : 0x6c7d8c, 1, Math.cos(a) * rr, yy, Math.sin(a) * rr);
    debris.push({ m: db, a: a, r: rr, y: yy }); all.push(db);
  }
  return { layers: layers, ribbons: ribbons, dust: dust, debris: debris, all: all };
}
function playFx(f){
  if (!f) return;
  if (f.kind === 'evoStart'){
    if (evoStartSeen[f.id]) return;
    evoStartSeen[f.id] = true;
    if (Object.keys(evoStartSeen).length > 60) delete evoStartSeen[Object.keys(evoStartSeen)[0]];
    const R = f.tier === 2 ? 2.15 : 1.5;
    const col = f.tier === 2 ? 0xffa62b : 0xffd54a;
    const disc = fxMesh(new THREE.CircleGeometry(R, 32), col, 0.2, f.x, GROUND + 0.05, f.z); disc.rotation.x = -Math.PI / 2;
    const ring = fxMesh(new THREE.RingGeometry(R * 0.9, R, 40), 0xffe27a, 0.92, f.x, GROUND + 0.08, f.z); ring.rotation.x = -Math.PI / 2;
    const fill = fxMesh(new THREE.CircleGeometry(R * 0.88, 32), 0xffd54a, 0.35, f.x, GROUND + 0.065, f.z); fill.rotation.x = -Math.PI / 2; fill.scale.setScalar(0.06);
    const pil = fxMesh(new THREE.CylinderGeometry(R * 0.48, R * 0.78, 6.5, 20, 1, true), col, 0.24, f.x, 3.25, f.z); pil.material.blending = THREE.AdditiveBlending;
    const core = fxMesh(new THREE.CylinderGeometry(R * 0.16, R * 0.28, 7.5, 14, 1, true), 0xfff6c8, 0.5, f.x, 3.75, f.z); core.material.blending = THREE.AdditiveBlending;
    const halos = [];
    for (let i = 0; i < 3; i++){
      const h = fxMesh(new THREE.TorusGeometry(R * (0.58 + i * 0.14), 0.045, 6, 32), i === 1 ? 0xffffff : 0xffd166, 0.85, f.x, 0.5 + i * 0.65, f.z);
      h.rotation.x = Math.PI / 2; halos.push(h);
    }
    const b1 = makeEvoBolt(f.x, f.z, R), b2 = makeEvoBolt(f.x, f.z, R), b3 = makeEvoBolt(f.x, f.z, R);
    spellFx.push({ t: 0, dur: f.dur || EVO_DUR, kind: 'evoCharge', meshes: [disc, ring, fill, pil, core, halos[0], halos[1], halos[2], b1, b2, b3], r: R, x: f.x, z: f.z, fid: f.id, tier: f.tier, zap: 0 });
    if (f.slot === mySlot){
      Snd.evoCharge(EVO_DUR - 0.05);
      say('⚡ <b>進化中</b>');
    }
    return;
  }
  if (f.kind === 'evoDone'){
    /* 移除對應嘅蓄力特效（就算 evoDone 遲少少到都唔會疊住） */
    for (let i = spellFx.length - 1; i >= 0; i--){
      if (spellFx[i].kind === 'evoCharge' && spellFx[i].fid === f.id){ disposeFxMeshes(spellFx[i]); spellFx.splice(i, 1); }
    }
    const R = f.tier === 2 ? 2.5 : 1.8;
    const fl = fxMesh(new THREE.SphereGeometry(R * 0.62, 16, 12), 0xfff7cc, 0.92, f.x, 1.0, f.z); fl.material.blending = THREE.AdditiveBlending;
    const sr = fxMesh(new THREE.RingGeometry(R * 0.82, R, 40), 0xffd166, 0.95, f.x, GROUND + 0.12, f.z); sr.rotation.x = -Math.PI / 2;
    const col2 = fxMesh(new THREE.CylinderGeometry(R * 0.3, R * 0.45, 9, 16, 1, true), 0xfff4b8, 0.8, f.x, 4.5, f.z); col2.material.blending = THREE.AdditiveBlending;
    const star = fxMesh(new THREE.RingGeometry(R * 0.3, R * 0.52, 6), 0xffffff, 0.95, f.x, 1.3, f.z); star.rotation.x = -Math.PI / 2;
    spellFx.push({ t: 0, dur: 0.55, kind: 'evoBurst', meshes: [fl, sr, col2, star], r: R, x: f.x, z: f.z });
    ringFx(f.x, f.z, 0xffd166, R * 3.4, 0.5);
    ringFx(f.x, f.z, 0xffffff, R * 2.4, 0.36);
    sparkBurst(f.x, 0.9, f.z, 0xffd166, f.tier === 2 ? 42 : 28);
    sparkBurst(f.x, 1.4, f.z, 0xffffff, 18);
    hitShake = Math.min(0.34, hitShake + (f.tier === 2 ? 0.24 : 0.16));
    flashScreen(f.slot === mySlot || f.tier === 2);
    textPopWorld(f.x, f.z, (f.tier === 2 ? '🔥 ' : '⚡ ') + TIER_NAME[f.k][f.tier] + '！', f.tier === 2 ? '#ffb347' : '#ffe066', f.tier === 2 ? 22 : 19);
    Snd.evoPop(f.tier);
    if (f.slot === mySlot) say('⚡ <b>進化完成</b>：' + TIER_NAME[f.k][f.tier]);
    return;
  }
  if (f.kind === 'merge'){
    ringFx(f.x, f.z, 0xffe066, 3.2, 0.55);
    sparkBurst(f.x, 1.0, f.z, 0xffe066, 16);
    Snd.merge();
    return;
  }
  if (f.kind === 'upgrade'){
    ringFx(f.x, f.z, 0xffd166, 2.8, 0.5);
    sparkBurst(f.x, 1.0, f.z, 0xffd166, 14);
    if (f.slot !== mySlot) Snd.upgrade();
    return;
  }
  if (f.kind === 'coinPick'){
    /* 撿起金幣：即時移除該幣、金色星星爆開，屬於自己嘅兵執到先彈 +金 同叮聲 */
    for (let i = coins.length - 1; i >= 0; i--) if (coins[i].id === f.id) removeCoinAt(i);
    sparkBurst(f.x, 0.35, f.z, 0xffd54a, 6);
    if (f.slot === mySlot){ textPopWorld(f.x, f.z, '+' + f.v + '💰', '#ffe066', 14); Snd.coin(); }
    return;
  }
  if (f.kind === 'coinBurst'){
    ringFx(f.x, f.z, 0xffd54a, 3.8, 0.6); sparkBurst(f.x, 1.0, f.z, 0xffd54a, 26);
    textPopWorld(f.x, f.z, '💰 金幣散落一地！', '#ffe066', 15);
    Snd.capture();
    return;
  }
  if (f.kind === 'devilSpawn'){
    devilFall = DEVIL_FALL_T;
    hitShake = Math.max(hitShake, 0.4);
    ringFx(f.x, f.z, 0xb56bff, DEVIL_ZONE_R * 1.5, 0.9); ringFx(f.x, f.z, 0xff5b9e, 3.0, 0.6);
    sparkBurst(f.x, 5.2, f.z, 0xc77dff, 40);
    try { Snd.boom(); Snd.summonReady(); } catch (err) {}
    return;
  }
  if (f.kind === 'devilBoom'){
    /* 魔皇法術落點爆炸（guest 端） */
    ringFx(f.x, f.z, 0xb56bff, 2.05, 0.45); ringFx(f.x, f.z, 0xff5b9e, 1.15, 0.3);
    sparkBurst(f.x, 0.55, f.z, 0xc77dff, 18);
    if (Math.hypot(f.x - cam.x, f.z - cam.z) < 12) hitShake = Math.max(hitShake, 0.18);
    try { Snd.boom(); } catch (err) {}
    return;
  }
  if (f.kind === 'kingdomBoom'){
    const hex = f.hex || 0xffd54a;
    ringFx(f.x, f.z, 0xffd54a, 5.2, 0.8);
    sparkBurst(f.x, 1.2, f.z, 0xffd54a, 30);
    const pts = f.pts || [];
    for (let i = 0; i < pts.length; i++){
      ringFx(pts[i][0], pts[i][1], hex, 2.2, 0.45);
      sparkBurst(pts[i][0], 0.6, pts[i][1], 0xffd54a, 8);
      sparkBurst(pts[i][0], 0.9, pts[i][1], hex, 5);
    }
    const nw = performance.now();
    if (nw - (playFx._kb || 0) > 180){ playFx._kb = nw; Snd.boom(); }
    return;
  }
  if (f.kind === 'meteorBoom'){
    ringFx(f.x, f.z, 0xff6a2a, 3.2, 0.55);
    sparkBurst(f.x, 0.7, f.z, 0xff8f3a, 16);
    sparkBurst(f.x, 1.4, f.z, 0xffd166, 10);
    const nw = performance.now();
    if (nw - (playFx._mb || 0) > 130){ playFx._mb = nw; Snd.boom(); }
    return;
  }
  if (f.kind === 'sultBurst'){
    const colMap = { sFreeze: 0x8be9ff, sThunder: 0xffe066, sShell: 0x4da6ff, sBanana: 0xffe135, sInk: 0xb366ff };
    ringFx(f.x, f.z, colMap[f.sk] || 0xffd166, 5.5, 0.8);
    sparkBurst(f.x, 1.0, f.z, colMap[f.sk] || 0xffd166, 22);
    if (f.sk === 'sFreeze') Snd.ice();
    else if (f.sk === 'sThunder') Snd.bolt();
    else if (f.sk === 'sShell') Snd.boom();
    else Snd.cast();
    return;
  }
  if (f.kind === 'ufoZap'){
    ringFx(f.x, f.z, 0x5ef2e8, 3.4, 0.5);
    sparkBurst(f.x, 1.2, f.z, 0x5ef2e8, 10);
    return;
  }
  if (f.kind === 'zombiePop'){
    ringFx(f.x, f.z, 0x86efac, 2.2, 0.5);
    sparkBurst(f.x, 0.5, f.z, 0x86efac, 8);
    return;
  }
  if (f.kind === 'chickEgg'){
    sparkBurst(f.x, 0.4, f.z, 0xffd54a, 8);
    return;
  }
  if (f.kind === 'towerShot'){
    const pts = [new THREE.Vector3(f.x, 1.15, f.z), new THREE.Vector3(f.tx, 0.55, f.tz)];
    const ln = new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),
      new THREE.LineBasicMaterial({ color: 0xffe27a, transparent: true, opacity: 0.95 }));
    scene.add(ln);
    spellFx.push({ t: 0, dur: 0.18, kind: 'line', mesh: ln });
    spark(f.tx, 0.6, f.tz, 0xffe27a);
    return;
  }
  if (f.kind === 'quakeWave'){ quakeRingFx(f.x, f.z, f.r || 5); return; }
  const sp = SPELLS[f.k];
  if (!sp) return;
  const R = f.radius || sp.radius;

  if (f.kind === 'cast'){
    /* 詠唱預警：地面紅／藍／黃圈由外向內收，睇到倒數先有得避 */
    const colMap = { fire: 0xff3b1f, meteorS: 0xff3b1f, ice: 0x66ccff, poison: 0x6ee04a, heal: 0x5ef29b, rage: 0xff7043, invis: 0xcfe6ff, arrows: 0xffd28a, tornadoS: 0xb8e6ff, chain: 0xfff27a, blackhole: 0x9b5cff, earthquake: 0xffb84d };
    const col = colMap[f.k] || 0xffe066;
    const disc = fxMesh(new THREE.CircleGeometry(R, 32), col, 0.18, f.x, GROUND + 0.05, f.z);
    disc.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.94, R, 36), col, 0.95, f.x, GROUND + 0.07, f.z);
    edge.rotation.x = -Math.PI / 2;
    const fill = fxMesh(new THREE.CircleGeometry(R * 0.94, 32), col, 0.28, f.x, GROUND + 0.06, f.z);
    fill.rotation.x = -Math.PI / 2;
    const wMeshes = [disc, edge, fill];
    if (f.k === 'meteorS'){
      const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(1.05, 0), new THREE.MeshLambertMaterial({ color: 0x6b3d2a, emissive: 0x882200, flatShading: true }));
      scene.add(rock);
      const glow = fxMesh(new THREE.SphereGeometry(1.45, 14, 10), 0xff7a2a, 0.45, f.x + 5, 20, f.z - 5);
      glow.material.blending = THREE.AdditiveBlending;
      spellFx.push({ t: 0, dur: f.cast || 1.6, kind: 'meteorFall', meshes: [rock, glow], sx: f.x + 5, sz: f.z - 5, tx: f.x, tz: f.z });
    }
    spellFx.push({ t: 0, dur: f.cast || 1.2, kind: 'warn', meshes: wMeshes, r: R });
    return;
  }

  if (f.kind !== 'impact') return;
  if (f.k === 'fire'){
    /* 大火圈持續燃燒：地面熔岩盤 + 火柱 + 火花，動態與扣血同步 */
    const ground = fxMesh(new THREE.CircleGeometry(R, 36), 0xff5228, 0.52, f.x, GROUND + 0.06, f.z);
    ground.rotation.x = -Math.PI / 2;
    const core = fxMesh(new THREE.CircleGeometry(R * 0.62, 28), 0xffc857, 0.45, f.x, GROUND + 0.08, f.z);
    core.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.94, R * 1.04, 40), 0xffe066, 0.95, f.x, GROUND + 0.09, f.z);
    edge.rotation.x = -Math.PI / 2;
    const flames = [];
    for (let n = 0; n < 7; n++){
      const a = n * 6.28 / 7, d = R * (0.25 + Math.random() * 0.55);
      const fl = fxMesh(new THREE.ConeGeometry(0.32, 1.6, 7), n % 2 ? 0xff8a3a : 0xffd166, 0.85,
        f.x + Math.cos(a) * d, 0.85, f.z + Math.sin(a) * d);
      flames.push(fl);
    }
    spellFx.push({ t: 0, dur: f.dur || sp.dur, kind: 'fireZone', meshes: [ground, core, edge].concat(flames), r: R, tick: 0 });
    sparkBurst(f.x, 0.7, f.z, 0xff8f4a, 26);
    sparkBurst(f.x, 0.5, f.z, 0xffe066, 14);
    hitShake = Math.min(0.32, hitShake + 0.18);
    Snd.boom(); Snd.fire();
  } else if (f.k === 'ice'){
    const ground = fxMesh(new THREE.CircleGeometry(R, 36), 0x9fdcff, 0.48, f.x, GROUND + 0.06, f.z);
    ground.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.94, R * 1.03, 40), 0xffffff, 0.92, f.x, GROUND + 0.08, f.z);
    edge.rotation.x = -Math.PI / 2;
    const spikes = [];
    for (let n = 0; n < 8; n++){
      const a = n * 6.28 / 8, d = R * (0.2 + Math.random() * 0.6);
      const spk = fxMesh(new THREE.ConeGeometry(0.24, 1.5, 6), 0xd8f4ff, 0.8,
        f.x + Math.cos(a) * d, 0.75, f.z + Math.sin(a) * d);
      spikes.push(spk);
    }
    spellFx.push({ t: 0, dur: f.dur || sp.dur, kind: 'iceZone', meshes: [ground, edge].concat(spikes), r: R });
    for (let i = 0; i < 20; i++) spark(f.x + (Math.random() - 0.5) * R, 0.4 + Math.random() * 1.1, f.z + (Math.random() - 0.5) * R, 0x9fdcff);
    Snd.ice();
  } else if (f.k === 'bolt'){
    const ground = fxMesh(new THREE.CircleGeometry(R, 32), 0xfff2a8, 0.42, f.x, GROUND + 0.06, f.z);
    ground.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.9, R * 1.05, 36), 0xfff2a8, 0.95, f.x, GROUND + 0.08, f.z);
    edge.rotation.x = -Math.PI / 2;
    const bolt = fxMesh(new THREE.CylinderGeometry(0.14, 0.34, 9, 7), 0xfff8c0, 0.95, f.x, 4.6, f.z);
    spellFx.push({ t: 0, dur: 0.75, kind: 'boltZone', meshes: [ground, edge, bolt], r: R });
    for (let n = 0; n < 6; n++){
      const pts = [];
      const bx = f.x + (Math.random() - 0.5) * R * 0.8, bz = f.z + (Math.random() - 0.5) * R * 0.8;
      for (let s = 0; s <= 5; s++){
        pts.push(new THREE.Vector3(
          bx + (s === 5 ? 0 : (Math.random() - 0.5) * 0.8), 8 - s * 1.55,
          bz + (s === 5 ? 0 : (Math.random() - 0.5) * 0.8)));
      }
      const ln = new THREE.Line(new THREE.BufferGeometry().setFromPoints(pts),
        new THREE.LineBasicMaterial({ color: 0xfff2a8, transparent: true, opacity: 0.95 }));
      scene.add(ln);
      spellFx.push({ t: 0, dur: 0.45, kind: 'line', mesh: ln });
    }
    sparkBurst(f.x, 0.8, f.z, 0xfff2a8, 24);
    hitShake = Math.min(0.32, hitShake + 0.2);
    Snd.bolt();
  } else if (f.k === 'poison'){
    const ground = fxMesh(new THREE.CircleGeometry(R, 36), 0x5ad43a, 0.44, f.x, GROUND + 0.06, f.z); ground.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.92, R, 40), 0xb6ff6b, 0.92, f.x, GROUND + 0.08, f.z); edge.rotation.x = -Math.PI / 2;
    const bubbles = [];
    for (let n = 0; n < 6; n++){
      const a = n * 1.05, d = R * 0.55;
      bubbles.push(fxMesh(new THREE.SphereGeometry(0.24 + (n % 3) * 0.08, 10, 8), 0x9dff5a, 0.65, f.x + Math.cos(a) * d, 0.25, f.z + Math.sin(a) * d));
    }
    spellFx.push({ t: 0, dur: f.dur || 6, kind: 'poisonZone', meshes: [ground, edge].concat(bubbles), r: R, x: f.x, z: f.z });
    Snd.fire();
  } else if (f.k === 'heal'){
    const ring = fxMesh(new THREE.RingGeometry(R * 0.82, R, 40), 0x5ef29b, 0.9, f.x, GROUND + 0.08, f.z); ring.rotation.x = -Math.PI / 2;
    const ground = fxMesh(new THREE.CircleGeometry(R, 32), 0x5ef29b, 0.22, f.x, GROUND + 0.05, f.z); ground.rotation.x = -Math.PI / 2;
    const beams = [];
    for (let n = 0; n < 5; n++){
      const a = n * 1.26;
      beams.push(fxMesh(new THREE.CylinderGeometry(0.16, 0.26, 5, 10, 1, true), 0xb8ffd4, 0.65, f.x + Math.cos(a) * R * 0.5, 2.5, f.z + Math.sin(a) * R * 0.5));
    }
    spellFx.push({ t: 0, dur: 1.1, kind: 'buffRise', meshes: [ring, ground].concat(beams), r: R });
    sparkBurst(f.x, 0.5, f.z, 0x5ef29b, 28);
    textPopWorld(f.x, f.z, '💚 +HP！', '#5ef29b', 20);
    Snd.upgrade();
  } else if (f.k === 'rage'){
    const ring = fxMesh(new THREE.RingGeometry(R * 0.82, R, 40), 0xff7043, 0.92, f.x, GROUND + 0.08, f.z); ring.rotation.x = -Math.PI / 2;
    const ground = fxMesh(new THREE.CircleGeometry(R, 32), 0xff7043, 0.2, f.x, GROUND + 0.05, f.z); ground.rotation.x = -Math.PI / 2;
    spellFx.push({ t: 0, dur: 1.0, kind: 'simpleRing', meshes: [ring, ground], r: R });
    textPopWorld(f.x, f.z, '💢 狂暴！', '#ff7043', 21);
    Snd.horn();
  } else if (f.k === 'invis'){
    const ring = fxMesh(new THREE.RingGeometry(R * 0.82, R, 40), 0xcfe6ff, 0.92, f.x, GROUND + 0.08, f.z); ring.rotation.x = -Math.PI / 2;
    spellFx.push({ t: 0, dur: 1.0, kind: 'simpleRing', meshes: [ring], r: R });
    textPopWorld(f.x, f.z, '💨 隱身！', '#e6f4ff', 20);
    Snd.ice();
  } else if (f.k === 'arrows'){
    const pos = [];
    for (let n = 0; n < 42; n++){
      const a = Math.random() * 6.28, d = Math.sqrt(Math.random()) * R * 0.95;
      const ax = f.x + Math.cos(a) * d, az = f.z + Math.sin(a) * d;
      pos.push(ax - 0.5, 7.5, az - 0.5, ax, 0.1, az);
    }
    const geo = new THREE.BufferGeometry();
    geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
    const lines = new THREE.LineSegments(geo, new THREE.LineBasicMaterial({ color: 0xffe0a8, transparent: true, opacity: 0.95 }));
    scene.add(lines);
    const ring = fxMesh(new THREE.RingGeometry(R * 0.95, R, 40), 0xffd28a, 0.85, f.x, GROUND + 0.08, f.z); ring.rotation.x = -Math.PI / 2;
    spellFx.push({ t: 0, dur: 0.85, kind: 'arrowFall', meshes: [lines, ring], r: R });
    Snd.arrow();
  } else if (f.k === 'tornadoS'){
    const tw = makeTwisterParts(R * 0.82, 6.8);
    for (let i = 0; i < tw.all.length; i++){ tw.all[i].position.x += f.x; tw.all[i].position.y += GROUND; tw.all[i].position.z += f.z; }
    spellFx.push({ t: 0, dur: f.dur || 4.5, kind: 'tornadoVortex', meshes: tw.all, twister: tw, r: R, x: f.x, z: f.z });
    Snd.ufo();
  } else if (f.k === 'chain'){
    const pts = f.pts || [];
    const mlist = [];
    let prev = [f.x, 7.5, f.z];
    for (let n = 0; n < pts.length; n++){
      const target = pts[n];
      const lpts = [];
      const sx = prev[0], sy = prev.length === 3 ? prev[1] : 0.8, sz = prev[2];
      const ey = n === 0 ? 0.7 : 0.7;
      for (let s = 0; s <= 4; s++){
        const kk = s / 4;
        lpts.push(new THREE.Vector3(sx + (target[0] - sx) * kk + (s > 0 && s < 4 ? (Math.random() - 0.5) * 0.7 : 0),
          sy + (ey - sy) * kk + (s > 0 && s < 4 ? (Math.random() - 0.5) * 0.6 : 0),
          sz + (target[1] - sz) * kk + (s > 0 && s < 4 ? (Math.random() - 0.5) * 0.7 : 0)));
      }
      const ln = new THREE.Line(new THREE.BufferGeometry().setFromPoints(lpts), new THREE.LineBasicMaterial({ color: 0xfff8b8, transparent: true, opacity: 0.98 }));
      scene.add(ln);
      spellFx.push({ t: 0, dur: 0.55, kind: 'line', mesh: ln });
      sparkBurst(target[0], 0.6, target[1], 0xfff27a, 5);
      prev = [target[0], target[1]];
    }
    const flash = fxMesh(new THREE.SphereGeometry(R * 0.5, 14, 10), 0xfff8c0, 0.35, f.x, 1.2, f.z); flash.material.blending = THREE.AdditiveBlending;
    spellFx.push({ t: 0, dur: 0.35, kind: 'simpleRing', meshes: [flash], r: R });
    flashScreen(false);
    Snd.bolt();
  } else if (f.k === 'meteorS'){
    const crater = fxMesh(new THREE.CircleGeometry(R, 36), 0xff5a1f, 0.55, f.x, GROUND + 0.07, f.z); crater.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.9, R * 1.05, 40), 0xffe066, 0.95, f.x, GROUND + 0.1, f.z); edge.rotation.x = -Math.PI / 2;
    const fireball = fxMesh(new THREE.SphereGeometry(R * 0.55, 16, 12), 0xffc857, 0.88, f.x, 1.2, f.z); fireball.material.blending = THREE.AdditiveBlending;
    const fl1 = fxMesh(new THREE.SphereGeometry(R * 0.62, 12, 10), 0xff7a2a, 0.75, f.x, 1.4, f.z);
    const fl2 = fxMesh(new THREE.SphereGeometry(R * 0.4, 12, 10), 0xffe27a, 0.8, f.x, 1.8, f.z);
    spellFx.push({ t: 0, dur: f.dur || 1.4, kind: 'meteorZone', meshes: [crater, edge, fl1, fl2, fireball], r: R, x: f.x, z: f.z });
    ringFx(f.x, f.z, 0xff8f4a, R * 3.2, 0.6);
    sparkBurst(f.x, 1.0, f.z, 0xff8f4a, 45);
    sparkBurst(f.x, 0.8, f.z, 0xffd166, 25);
    hitShake = Math.min(0.4, hitShake + 0.32);
    Snd.boom(); Snd.fire();
  } else if (f.k === 'blackhole'){
    const core = fxMesh(new THREE.CircleGeometry(1.25, 32), 0x120824, 0.96, f.x, GROUND + 0.12, f.z); core.rotation.x = -Math.PI / 2;
    const halo = fxMesh(new THREE.TorusGeometry(R * 0.55, 0.2, 10, 40), 0x9b5cff, 0.88, f.x, 0.4, f.z); halo.rotation.x = Math.PI / 2;
    const halo2 = fxMesh(new THREE.TorusGeometry(R * 0.85, 0.12, 8, 40), 0xd8a8ff, 0.7, f.x, 0.55, f.z); halo2.rotation.x = Math.PI / 2;
    spellFx.push({ t: 0, dur: f.dur || 4, kind: 'blackholeFx', meshes: [core, halo, halo2], r: R, x: f.x, z: f.z });
    Snd.ufo();
  } else if (f.k === 'earthquake'){
    quakeRingFx(f.x, f.z, R);
    quakeRingFx(f.x, f.z, R * 0.8);
    const ground = fxMesh(new THREE.CircleGeometry(R * 0.85, 32), 0xd9923b, 0.34, f.x, GROUND + 0.05, f.z); ground.rotation.x = -Math.PI / 2;
    spellFx.push({ t: 0, dur: 1.2, kind: 'simpleRing', meshes: [ground], r: R });
    hitShake = Math.min(0.42, hitShake + 0.36);
    Snd.boom();
  }
}
function disposeFxMeshes(f){
  const list = f.meshes || (f.mesh ? [f.mesh] : []);
  for (let i = 0; i < list.length; i++){
    const m = list[i];
    scene.remove(m);
    if (m.geometry) m.geometry.dispose();
    if (m.material) m.material.dispose();
  }
}
function updateSpellFx(dt){
  for (let i = spellFx.length - 1; i >= 0; i--){
    const f = spellFx[i];
    f.t += dt;
    const k = f.t / f.dur;
    if (k >= 1){ disposeFxMeshes(f); spellFx.splice(i, 1); continue; }
    if (f.kind === 'evoCharge'){
      const kk = Math.min(1, k), R = f.r;
      /* 地面進度圈跟 1.5 秒蓄力由 0 脹到滿，越接近完成金環轉得越快 */
      f.meshes[2].scale.setScalar(0.06 + kk * 0.94);
      f.meshes[0].material.opacity = (0.18 + 0.18 * kk) * (0.85 + 0.15 * Math.sin(f.t * 22));
      f.meshes[1].rotation.z = f.t * (3 + kk * 14);
      f.meshes[1].material.opacity = 0.7 + 0.3 * Math.sin(f.t * 28);
      const ps = 0.8 + kk * 0.65 + Math.sin(f.t * 36) * 0.07;
      f.meshes[3].scale.set(ps, 0.7 + kk * 0.5, ps);
      f.meshes[3].material.opacity = 0.2 + kk * 0.25;
      f.meshes[3].rotation.y = f.t * (2 + kk * 8);
      f.meshes[4].scale.set(0.85 + kk * 0.7, 1, 0.85 + kk * 0.7);
      f.meshes[4].material.opacity = 0.4 + kk * 0.4;
      for (let n = 0; n < 3; n++){
        const h = f.meshes[5 + n];
        h.position.y = 0.45 + ((f.t * (1.6 + kk * 2.5) + n * 0.7) % 2.4);
        const sc = 1 + Math.sin(f.t * 12 + n) * 0.14;
        h.scale.set(sc, sc, 1);
      }
      f.zap = (f.zap || 0) + dt;
      if (f.zap >= 0.065){
        f.zap = 0;
        updateEvoBolt(f.meshes[8], f.x, f.z, R);
        updateEvoBolt(f.meshes[9], f.x, f.z, R);
        updateEvoBolt(f.meshes[10], f.x, f.z, R);
      }
      f.meshes[8].material.opacity = f.meshes[9].material.opacity = f.meshes[10].material.opacity = Math.random() > 0.25 ? 0.9 : 0.2;
      if (Math.random() < 0.8) spark(f.x + (Math.random() - 0.5) * R * 1.6, 0.2 + Math.random() * 2.4, f.z + (Math.random() - 0.5) * R * 1.6, Math.random() < 0.5 ? 0xffd166 : 0xfff4b8);
    } else if (f.kind === 'evoBurst'){
      const fade = 1 - k;
      f.meshes[0].scale.setScalar(1 + k * 4.2); f.meshes[0].material.opacity = 0.9 * fade;
      f.meshes[1].scale.setScalar(1 + k * 4.5); f.meshes[1].material.opacity = 0.95 * fade;
      f.meshes[2].scale.set(1 + k * 0.8, 1, 1 + k * 0.8); f.meshes[2].material.opacity = 0.75 * fade;
      f.meshes[3].scale.setScalar(1 + k * 5.5); f.meshes[3].rotation.z = f.t * 8; f.meshes[3].material.opacity = 0.95 * fade;
    } else if (f.kind === 'warn'){
      /* 填充圈由中心脹大，倒數完即刻爆 */
      const fill = f.meshes[2];
      fill.scale.setScalar(0.05 + 0.95 * k);
      f.meshes[1].material.opacity = 0.6 + 0.4 * Math.sin(f.t * 14);
    } else if (f.kind === 'fireZone'){
      const fade = k > 0.8 ? (1 - k) / 0.2 : 1;
      f.meshes[0].material.opacity = 0.5 * fade * (0.85 + 0.15 * Math.sin(f.t * 10));
      f.meshes[1].material.opacity = 0.42 * fade;
      f.meshes[2].material.opacity = 0.9 * fade;
      for (let n = 3; n < f.meshes.length; n++){
        const fl = f.meshes[n];
        fl.scale.y = 0.75 + 0.45 * Math.sin(f.t * 9 + n);
        fl.position.y = 0.85 + 0.18 * Math.sin(f.t * 9 + n);
        fl.material.opacity = 0.85 * fade;
      }
      f.tick = (f.tick || 0) + dt;
      if (f.tick > 0.12 && k < 0.85){
        f.tick = 0;
        spark(f.x + (Math.random() - 0.5) * f.r * 1.5, 0.4 + Math.random() * 0.9, f.z + (Math.random() - 0.5) * f.r * 1.5, Math.random() < 0.5 ? 0xff8f4a : 0xffe066);
      }
    } else if (f.kind === 'iceZone'){
      const fade = k > 0.8 ? (1 - k) / 0.2 : 1;
      f.meshes[0].material.opacity = 0.45 * fade;
      f.meshes[1].material.opacity = 0.9 * fade;
      for (let n = 2; n < f.meshes.length; n++){
        f.meshes[n].material.opacity = 0.8 * fade;
        f.meshes[n].scale.y = 0.9 + 0.15 * Math.sin(f.t * 5 + n);
      }
    } else if (f.kind === 'boltZone'){
      const fade = 1 - k;
      for (let n = 0; n < f.meshes.length; n++) f.meshes[n].material.opacity = (n === 2 ? 0.95 : 0.7) * fade;
      f.meshes[2].scale.x = f.meshes[2].scale.z = 0.6 + Math.random() * 0.9;
    } else if (f.kind === 'meteorFall'){
      const kk = Math.min(1, k);
      const rx = f.sx + (f.tx - f.sx) * kk, rz = f.sz + (f.tz - f.sz) * kk, ry = 20 * (1 - kk * kk) + 0.3;
      f.meshes[0].position.set(rx, ry, rz); f.meshes[0].rotation.x = f.t * 5; f.meshes[0].rotation.z = f.t * 4;
      f.meshes[1].position.set(rx, ry, rz); f.meshes[1].scale.setScalar(1 + (1 - kk) * 0.8);
      if (Math.random() < 0.5) spark(rx, ry, rz, 0xff8a3a);
    } else if (f.kind === 'meteorZone'){
      const fade = k > 0.6 ? (1 - k) / 0.4 : 1;
      f.meshes[0].material.opacity = 0.55 * fade; f.meshes[1].material.opacity = 0.95 * fade;
      f.meshes[2].scale.setScalar(0.8 + Math.sin(f.t * 12) * 0.2); f.meshes[2].material.opacity = 0.7 * fade;
      f.meshes[3].scale.setScalar(0.9 + Math.cos(f.t * 15) * 0.25); f.meshes[3].material.opacity = 0.8 * fade;
      f.meshes[4].scale.setScalar(Math.max(0.05, 1.4 * (1 - k * 2.2)));
      f.meshes[4].material.opacity = Math.max(0, 0.85 * (1 - k * 2.2));
      f.tick = (f.tick || 0) + dt;
      if (f.tick > 0.1 && k < 0.8){ f.tick = 0; spark(f.x + (Math.random() - 0.5) * f.r * 1.5, 0.5 + Math.random(), f.z + (Math.random() - 0.5) * f.r * 1.5, 0xff8f4a); }
    } else if (f.kind === 'poisonZone'){
      const fade = k > 0.82 ? (1 - k) / 0.18 : 1;
      f.meshes[0].material.opacity = 0.44 * fade; f.meshes[1].material.opacity = 0.9 * fade;
      for (let n = 2; n < f.meshes.length; n++){
        f.meshes[n].position.y = 0.2 + 0.15 * Math.sin(f.t * 4 + n * 1.7);
        f.meshes[n].material.opacity = 0.65 * fade;
      }
    } else if (f.kind === 'buffRise'){
      const fade = 1 - k;
      f.meshes[0].material.opacity = 0.9 * fade; f.meshes[1].material.opacity = 0.22 * fade;
      for (let n = 2; n < f.meshes.length; n++){ f.meshes[n].position.y = 1 + k * 4; f.meshes[n].material.opacity = 0.65 * fade; }
    } else if (f.kind === 'simpleRing'){
      for (let n = 0; n < f.meshes.length; n++) f.meshes[n].material.opacity = Math.max(0, 0.88 * (1 - k));
    } else if (f.kind === 'arrowFall'){
      f.meshes[0].position.y = -k * 7.5; f.meshes[0].material.opacity = 0.95 * (1 - k * 0.85);
      f.meshes[1].material.opacity = 0.85 * (1 - k);
    } else if (f.kind === 'tornadoVortex'){
      const tw = f.twister, fade = k > 0.82 ? (1 - k) / 0.18 : 1;
      if (tw){
        for (let n = 0; n < tw.layers.length; n++){
          tw.layers[n].rotation.y = f.t * (7 + n * 0.7);
          tw.layers[n].material.opacity = (0.30 + (n / 9) * 0.20) * fade;
        }
        for (let n = 0; n < tw.ribbons.length; n++){ tw.ribbons[n].rotation.y = -f.t * (5 + n * 1.1); tw.ribbons[n].material.opacity = 0.78 * fade; }
        tw.dust.material.opacity = 0.42 * fade; tw.dust.rotation.z = f.t * 3.2;
        for (let n = 0; n < tw.debris.length; n++){
          const d = tw.debris[n], a = d.a + f.t * (5 - d.y * 0.35);
          d.m.position.set(f.x + Math.cos(a) * d.r, GROUND + d.y + Math.sin(f.t * 4 + n) * 0.16, f.z + Math.sin(a) * d.r);
          d.m.rotation.x += dt * 8; d.m.rotation.y += dt * 6;
          d.m.material.opacity = fade;
        }
      }
    } else if (f.kind === 'blackholeFx'){
      f.meshes[1].rotation.z = f.t * 5; f.meshes[2].rotation.z = -f.t * 8;
      f.meshes[1].scale.setScalar(0.9 + 0.15 * Math.sin(f.t * 8));
      f.meshes[0].material.opacity = 0.96; f.meshes[1].material.opacity = 0.88 * (k > 0.88 ? (1 - k) / 0.12 : 1);
      if (Math.random() < 0.4){
        const a = Math.random() * 6.28, d = f.r * (0.5 + Math.random() * 0.5);
        spark(f.x + Math.cos(a) * d, 0.3 + Math.random() * 0.8, f.z + Math.sin(a) * d, 0xb478ff);
      }
    } else if (f.kind === 'shockWave'){
      f.meshes[0].scale.setScalar(0.4 + k * f.r); f.meshes[0].material.opacity = 0.95 * (1 - k);
    } else if (f.mesh && f.mesh.material) f.mesh.material.opacity = 0.95 * (1 - k);
  }
}
function splitSquad(g, byType){
  if (!g || g.dead || g.kind !== 'player') return [];
  const alive = g.entities.filter(function(e){ return e.alive; });
  if (alive.length < 3) return [];
  const buckets = [];
  if (byType){
    const map = {};
    for (let i = 0; i < alive.length; i++){
      const k = alive[i].type;
      if (!map[k]){ map[k] = []; buckets.push(map[k]); }
      map[k].push(alive[i]);
    }
    if (buckets.length < 2) return [];
  } else {
    const half = Math.ceil(alive.length / 2);
    buckets.push(alive.slice(0, half), alive.slice(half));
  }
  const out = [], spread = buckets.length > 1 ? 1.05 : 0;
  const ang = g.order && g.order.type === 'attack' ? Math.atan2(g.orderPoint.z - g.z, g.orderPoint.x - g.z) : 0;
  const px = -Math.sin(ang), pz = Math.cos(ang);
  for (let b = 0; b < buckets.length; b++){
    const list = buckets[b], off = (b - (buckets.length - 1) / 2) * spread;
    const cx = g.x + px * off, cz = g.z + pz * off;
    const ng = createPlayerSquad(cx, cz, false, g.owner, g.form);
    for (let i = 0; i < list.length; i++){
      const e = list[i];
      e.group = ng; e.target = null;
      const fo = formationOffset(i, ng.form, list.length);
      e.offx = fo.x; e.offz = fo.z;
    }
    ng.entities = list;
    recomputeCounts(ng);
    out.push(ng);
  }
  g.entities = [];
  g.dead = true;
  if (g.labelEl && g.labelEl.parentNode) g.labelEl.parentNode.removeChild(g.labelEl);
  if (selectedGid === g.id) selectSquad(null);
  return out;
}
function applyLocalSel(ids){
  selGids = [];
  const seen = {};
  for (let k = 0; k < ids.length; k++) if (!seen[ids[k]]){ seen[ids[k]] = true; selGids.push(ids[k]); }
  selectedGid = selGids.length ? selGids[0] : null;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.owner === mySlot || g.sel === mySlot){
      const on = g.kind === 'player' && !g.dead && seen[g.id] === true;
      g.sel = on ? mySlot : -1;
      g.selected = on;
    }
  }
  updateSqChip(); updatePill();
}
function selectSquad(gid){ applyLocalSel(gid ? [gid] : []); }
function selectMultiGroups(gids){ applyLocalSel(gids || []); }
function ownSelectedIds(){
  const out = [];
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.kind === 'player' && !g.dead && g.owner === mySlot && g.entities.length) out.push(g.id);
  }
  return out;
}
function selectedSquad(){
  if (!cities[mySlot] || !cities[mySlot].alive) return null;
  for (let i = 0; i < groups.length; i++){
    if (groups[i].id === selectedGid && !groups[i].dead && groups[i].kind === 'player' && groups[i].owner === mySlot) return groups[i];
  }
  return null;
}
function selectedGroups(){
  const out = [];
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (!g.dead && g.kind === 'player' && g.owner === mySlot && selGids.indexOf(g.id) >= 0) out.push(g);
  }
  return out;
}
function updateSqChip(){
  const sels = selectedGroups(), el = $('sqChip');
  if (!sels.length){ el.classList.remove('show'); return; }
  const g = sels[0];
  let n = 0, t1 = 0, t2 = 0;
  for (let si = 0; si < sels.length; si++){
    const gg = sels[si];
    n += Math.round(totalCounts(gg.counts));
    for (let i = 0; i < gg.entities.length; i++){
      const e = gg.entities[i]; if (!e.alive) continue;
      if ((e.tier || 0) >= 2) t2++; else if ((e.tier || 0) >= 1) t1++;
    }
  }
  const f = FORMS.find(function(x){ return x.id === g.form; }) || FORMS[0];
  const tierTxt = (t1 || t2) ? (' ·' + (t1 ? '★' + t1 : '') + (t2 ? '★★' + t2 : '')) : '';
  el.textContent = (sels.length > 1 ? '★' + sels.length + '隊 ' : f.icon + ' ') + n + tierTxt;
  el.classList.add('show');
}
function mergePlayerEntities(list, pos, isHome, form){
  const alive = list.filter(function(e){ return e && e.alive && e.group && e.group.kind === 'player'; });
  if (!alive.length) return null;
  const slot = alive[0].faction;
  const f = form || (alive[0].group ? alive[0].group.form : 'line');
  const used = {};
  for (let i = 0; i < alive.length; i++) used[alive[i].group.id] = true;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (used[g.id]){
      g.entities = g.entities.filter(function(e){ return !alive.includes(e); });
      g.multiKey = null; g.wantMerge = false;
      if (!g.entities.length){
        g.dead = true;
        if (g.labelEl && g.labelEl.parentNode) g.labelEl.parentNode.removeChild(g.labelEl);
      } else recomputeCounts(g);
    }
  }
  const g = createPlayerSquad(pos.x, pos.z, !!isHome, slot, f);
  for (let i = 0; i < alive.length; i++){
    const e = alive[i];
    e.group = g;
    e.moveDone = false;
    e.target = null;
    g.entities.push(e);
  }
  applyFormation(g, f);
  g.order = { type: 'move', x: pos.x, z: pos.z };
  g.orderPoint = { x: pos.x, z: pos.z };
  g.arrived = false;
  recomputeCounts(g);
  g.sel = slot; /* 即使係 guest 觸發全選，都要喺房主快照標記 g.sel=slot 俾 guest 揀返呢隊兵 */
  if (slot === mySlot) selectSquad(g.id);
  ringFx(pos.x, pos.z, 0xffe066, 1.5, 0.35);
  return g;
}
function gatherPlayerEntities(list, dest, isHome, form){
  const alive = list.filter(function(e){ return e && e.alive && e.group && e.group.kind === 'player'; });
  if (!alive.length){ if (mySlot === 0 || netRole === 'offline') Snd.deny(); return null; }
  if (dest === null){
    let sx = 0, sz = 0;
    for (let i = 0; i < alive.length; i++){ sx += alive[i].x; sz += alive[i].z; }
    dest = { x: sx / alive.length, z: sz / alive.length };
  }
  const g = mergePlayerEntities(alive, dest, isHome, form);
  Snd.select();
  return g;
}
function allMyEntities(slot){
  const s = slot === undefined ? mySlot : slot;
  const out = [];
  for (let i = 0; i < entities.length; i++) if (entities[i].alive && entities[i].faction === s && entities[i].group && entities[i].group.kind === 'player') out.push(entities[i]);
  return out;
}

function createDefendGroup(city, pool){
  const g = {
    id: nextGid++, owner: city.owner, kind: 'defend', defCity: city.id,
    counts: pool, entities: [], state: 'defend', calm: 0, arrived: true,
    x: city.x, z: city.z, tx: city.x, tz: city.z, target: { type: 'city', id: city.id },
    labelEl: null, single: null, dead: false
  };
  spawnEntities(g, city.x, city.z, 0.5);
  groups.push(g);
  return g;
}

function removeGroup(g){
  if (g.dead) return;
  if (selGids.indexOf(g.id) >= 0){ applyLocalSel(selGids.filter(function(x){ return x !== g.id; })); }
  else if (selectedGid === g.id) selectSquad(null);
  g.dead = true;
  for (let i = 0; i < g.entities.length; i++){
    const e = g.entities[i];
    if (e.alive) killEntity(e, null);
  }
  if (g.labelEl && g.labelEl.parentNode) g.labelEl.parentNode.removeChild(g.labelEl);
}

function recomputeCounts(g){
  const c = {};
  for (let i = 0; i < g.entities.length; i++){
    const e = g.entities[i];
    if (e.alive) c[e.type] = (c[e.type] || 0) + e.hp / T[e.type].hp;
  }
  g.counts = c;
  return totalCounts(c);
}

/* 索敵用粗網格（CELL_T = DETECT）：只掃周圍 9 格，唔使 O(N²) 全場
   網格由 rebuildGrid() 每幀重建，nearestHostile 只會喺 updateEntities 內被呼叫 */
const CELL_T = 2.6;
const targetGrid = new Map();
const _tnb = [];
function nearestHostile(e, lim){
  const L = lim || DETECT;
  let best = null, bd = L * L;
  const cx = Math.floor(e.x / CELL_T), cz = Math.floor(e.z / CELL_T);
  const span = Math.max(1, Math.ceil(L / CELL_T));
  for (let i = -span; i <= span; i++) for (let j = -span; j <= span; j++){
    const arr = targetGrid.get((cx + i) * 8192 + (cz + j));
    if (!arr) continue;
    for (let k = 0; k < arr.length; k++){
      const o = arr[k];
      if (!o.alive || o.faction === e.faction || (o.invisT || 0) > 0 || o.abducted || o.swirl) continue;
      const dx = o.x - e.x, dz = o.z - e.z;
      const d2 = dx * dx + dz * dz;
      if (d2 < bd){ bd = d2; best = o; }
    }
  }
  return best;
}

/* ================= 玩家手動指揮 ================= */
let nextMultiSeq = 1;
function snapOrderTarget(wx, wz, slot){
  let best = null, bd = 1.55 * SC;
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (!cityTargetable(c, slot)) continue;
    const d = Math.hypot(c.x - wx, c.z - wz);
    if (d < bd){ bd = d; best = { type: 'city', id: c.id }; }
  }
  if (best) return best;
  bd = 1.35 * SC;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.owner < 0 || g.kind === 'defend' || g.kind === 'player') continue;
    const d = Math.hypot(g.x - wx, g.z - wz);
    if (d < bd){ bd = d; best = { type: 'group', id: g.id }; }
  }
  return best;
}
function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  if (g.wantMerge){
    const allW = wantMergeSquadsOf(g.owner);
    if (allW.length > 1){ const ok = issueMultiOrder(allW, wx, wz, explicit); for (let i = 0; i < allW.length; i++) allW[i].wantMerge = true; return ok; }
  }
  clearMultiKeyOf(g);
  g.wantMerge = false;
  let hasDevil = false;
  for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive && g.entities[i].devil) hasDevil = true;
  const t = explicit || null;   /* 撳地就係去嗰點，唔再被附近敵軍強行轉做攻擊令 */
  const rp = rallyOf(g.owner);
  if (t){
    const pt = targetPoint(t);
    if (!pt) return false;
    g.order = { type: 'attack', target: t };
    g.target = t;
    g.orderPoint = pt;
    g.homeRally = false;
    orderFocus = { target: t, until: performance.now() + 6000 };
    ringFx(pt.x, pt.z, 0xff5b6e, 1.8, 0.4);
  } else {
    g.order = { type: 'move', x: wx, z: wz };
    g.target = null;
    g.orderPoint = { x: wx, z: wz };
    orderFocus = null;
    if (Math.hypot(wx - rp.x, wz - rp.z) > 2.6) g.homeRally = false;
    ringFx(wx, wz, 0xffe066, 1.4, 0.35);
  }
  g.groundGoal = { x: wx, z: wz };
  g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };
  g.state = 'march'; g.arrived = false;
  applyFormation(g, g.form);
  for (let i = 0; i < g.entities.length; i++){ const e = g.entities[i]; e.target = null; e.moveDone = false; e.atk = 0; }
  if (g.owner === mySlot) Snd.go();
  return true;
}
/* 全選多隊落同一個目的地：全部兵團嘅兵合起來排同一套唔重疊陣位（中心就係目標點 wx,wz），
   每隊 orderPoint 一樣係 (wx,wz)，所以成班人全部一齊去同一點，而且唔會爭位頂死 */
function wantMergeSquadsOf(owner){
  const out = [];
  for (let i = 0; i < groups.length; i++){ const w = groups[i]; if (w.kind === 'player' && !w.dead && w.owner === owner && w.wantMerge) out.push(w); }
  return out;
}
function issueMultiOrder(gs, wx, wz, explicit){
  gs = gs.filter(function(g){ return g && !g.dead && g.kind === 'player'; });
  if (!gs.length) return false;
  let wmOwner = -1;
  for (let i = 0; i < gs.length; i++) if (gs[i].wantMerge) { wmOwner = gs[i].owner; break; }
  if (wmOwner >= 0){
    const allW = wantMergeSquadsOf(wmOwner);
    for (let i = 0; i < allW.length; i++) if (gs.indexOf(allW[i]) < 0) gs.push(allW[i]);
  }
  if (gs.length === 1){
    if (wmOwner >= 0){ const ok = issueSquadOrder(gs[0], wx, wz, explicit); gs[0].wantMerge = true; return ok; }
    return issueSquadOrder(gs[0], wx, wz, explicit);
  }
  const all = [];
  for (let gi = 0; gi < gs.length; gi++){
    const g = gs[gi];
    for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive) all.push(g.entities[i]);
  }
  if (!all.length) return false;
  const form = myFormOf(gs[0].owner);
  let t = explicit;
  /* 全選多隊同樣：只有明確撳中敵人／敵城（explicit）先攻擊，唔好擅自轉目標 */
  let opx = wx, opz = wz;
  const mk = gs[0].multiKey || ('mk' + (nextMultiSeq++));
  for (let gi = 0; gi < gs.length; gi++){
    const g = gs[gi];
    if (g.multiKey && g.multiKey !== mk){ const oldMk = g.multiKey; g.multiKey = null; layoutMultiGroups(oldMk); }
    g.multiKey = mk; g.multiForm = form;
    if (t && targetPoint(t)){
      g.order = { type: 'attack', target: t }; g.target = t;
      g.orderPoint = targetPoint(t); opx = g.orderPoint.x; opz = g.orderPoint.z;
    } else {
      g.order = { type: 'move', x: wx, z: wz }; g.target = null;
      g.orderPoint = { x: wx, z: wz };
      const rp = rallyOf(g.owner);
      if (Math.hypot(wx - rp.x, wz - rp.z) > 2.6) g.homeRally = false;
    }
    g.state = 'march'; g.arrived = false;
    g.groundGoal = { x: wx, z: wz };
    g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };
    for (let i = 0; i < g.entities.length; i++){ const e = g.entities[i]; e.target = null; e.atk = 0; }
  }
  layoutMultiGroups(mk, form);
  for (let i = 0; i < all.length; i++) all[i].moveDone = false;
  if (wmOwner >= 0) for (let i = 0; i < gs.length; i++) gs[i].wantMerge = true;
  orderFocus = (t && targetPoint(t)) ? { target: t, until: performance.now() + 6000 } : null;
  ringFx(opx, opz, t ? 0xff5b6e : 0xffe066, 1.6, 0.35);
  if (gs[0].owner === mySlot) Snd.go();
  return true;
}
function updatePlayerEntity(dt, e){
  const g = e.group, T0 = T[e.type];
  if (!g || g.dead){ killEntity(e, null); return; }
  if (e.frozen > 0){ e.frozen -= dt; e.moving = 0; if (e.cd > 0) e.cd -= dt * 0.25; if (Math.random() < dt * 1.5) spark(e.x, 0.6, e.z, 0x9fdcff); return; }
  if (e.devil && devilFall > 0){ e.moving = 0; return; }   /* 仲喺天上降落，未落地唔出手 */
  const sk = skOf(g.owner);
  const boost = sk.sprint.active > 0;
  const formSpd = 1, formCd = 1;   /* 陣型只決定排位，唔再加隱性數值 */
  const UM = e.upg || upgMult(g.owner, e.type);
  const ERANGE = e.devil ? DEVIL_RANGE : T0.range + UM.range;
  const dlim = Math.max(DETECT_PLAYER, ERANGE);   /* 弓兵射程 ×2 之後，索敵距離都要跟住加 */
  const dmM = deathMatch ? 2 : 1;   /* Death Match：全軍移速同攻速 ×2 */
  const spd = e.devil ? (DEVIL_SPD * SPEEDM * dmM) : (T0.spd * UM.spd * SPEEDM * formSpd * (boost ? 1.5 : 1) * TIER_SPD[e.tier || 0] * ((e.shrinkT || 0) > 0 ? 0.48 : 1) * ((e.rageT || 0) > 0 ? 1.38 : 1) * dmM);
  const rageM = (e.rageT || 0) > 0 ? 1.5 : 1, shrinkM = (e.shrinkT || 0) > 0 ? 0.45 : 1;
  if (e.cd > 0) e.cd -= dt * (e.devil ? (DEVIL_ROF * dmM) : ((boost ? 1.3 : 1) * rageM / formCd * dmM));
  tickUnitAttack(e, dt);
  e.moving = 0;
  if (!e.devil && (e.atk || 0) > ATK_HIT_AT) return;   /* 只喺出招前搖定身；收招尾段照行得，唔再成隻兵凍結半秒 */
  if (!e.devil && typeof walls !== 'undefined'){
    for (let wi = 0; wi < walls.length; wi++){
      const w = walls[wi];
      if (w.hp <= 0 || w.owner === e.faction || !inWallBox(e.x, e.z, w)) continue;
      const cs = Math.cos(w.rot || 0), sn = Math.sin(w.rot || 0);
      const lx = (e.x - w.x) * cs - (e.z - w.z) * sn, lz = (e.x - w.x) * sn + (e.z - w.z) * cs;
      /* 沿最短出盒方向直接行出牆盒（向外行，唔會穿牆），脫離後即回復正常指令 */
      let stepX = 0, stepZ = 0;
      const step = Math.max(0.07, spd * dt * 1.5);
      if ((0.85 - Math.abs(lx)) < (0.42 - Math.abs(lz))){ const sgn = lx >= 0 ? 1 : -1; stepX = sgn * step * cs; stepZ = -sgn * step * sn; }
      else { const sgn = lz >= 0 ? 1 : -1; stepX = sgn * step * sn; stepZ = sgn * step * cs; }
      e.x += stepX; e.z += stepZ; e.moving = 1; e.moveDone = false;
      return;
    }
  }
  const op = g.orderPoint || { x: g.x, z: g.z };
  const rp = rallyOf(g.owner);

  // 移動令優先：明確「去呢點」指令會一直行去目的地，唔會俾路邊敵人拉走晒！
  // 只有行到終點（g.arrived）或者佢自己行入攻擊範圍先會出手（邊行邊打唔停腳）。
  const isPlayerMoveOrder = !!(g.order && g.order.type === 'move');
  const explicitMove = (isPlayerMoveOrder && !e.moveDone);
  let td = e.target ? Math.hypot(e.target.x - e.x, e.target.z - e.z) : Infinity;
  /* 玩家行軍／駐守令：只打自己射程內嘅敵人，唔追射程外目標 → 到咗目的地就企得穩，唔會散開追敵卡喺城牆／人牆後 */
  const dropDist = isPlayerMoveOrder ? (ERANGE * 1.15) : dlim * 1.4;
  if (e.target && (!e.target.alive || (e.target.invisT || 0) > 0 || td > dropDist)) e.target = null;
  if (!isPlayerMoveOrder && e.target && td > ERANGE){
    const nt = nearestHostile(e, dlim);
    if (nt && nt !== e.target){ e.target = nt; td = Math.hypot(nt.x - e.x, nt.z - e.z); }
  }
  if (!e.target) e.target = nearestHostile(e, isPlayerMoveOrder ? ERANGE * 0.96 : dlim);
  if (e.target){
    const t = e.target, dx = t.x - e.x, dz = t.z - e.z, d = Math.hypot(dx, dz) || 0.001;
    if (d <= ERANGE){
      e.face = Math.atan2(dx, dz);
      if (e.cd <= 0){
        startUnitAttack(e, t);
      }
      if (!explicitMove) return;
    } else if (explicitMove || isPlayerMoveOrder){
      e.target = null;   /* 行軍／駐守令唔追射程外敵人，繼續去槽位 */
    } else {
      const mv = Math.min(Math.max(0.05, d - ERANGE * 0.92), spd * dt);
      const ok = slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
      e.face = Math.atan2(dx, dz);
      e.moving = ok ? 1 : 0;
      if (!ok){ e.blockT = (e.blockT || 0) + dt; if (e.blockT > 0.55){ e.target = null; e.blockT = 0; } }
      else e.blockT = 0;
      return;
    }
  }

  // 進攻令：行去指定敵城／敵軍，到步自動攻城
  if (g.order.type === 'attack' && g.target){
    let tx, tz, city = null;
    if (g.target.type === 'city'){
      city = cities[g.target.id];
      if (!city || (city.home && !city.alive) || city.owner === g.owner){
        const gg = g.groundGoal || { x: g.x, z: g.z }; issueSquadOrder(g, gg.x, gg.z, null); return;
      }
      tx = city.x; tz = city.z;
    } else {
      const tg = findGroup(g.target.id);
      if (!tg || tg.dead || tg.owner === g.owner){
        const gg = g.groundGoal || { x: g.x, z: g.z }; issueSquadOrder(g, gg.x, gg.z, null); return;
      }
      tx = tg.x; tz = tg.z;
    }
    const dx = tx - e.x, dz = tz - e.z, d = Math.hypot(dx, dz) || 0.001;
    e.face = Math.atan2(dx, dz);
    const reach = city ? Math.max(1.18, ERANGE * 0.9) : dlim * 0.88;
    if (d > reach){
      const mv = Math.min(d - reach, spd * dt);
      slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
      e.moving = 1;
    } else if (city && e.cd <= 0){
      if (e.devil){ e.cd = 1 / DEVIL_ROF; attackCity(e, city); }
      else { startUnitAttack(e, null); attackCity(e, city); }
    }
    return;
  }

  // 移動／原地待命：附近有落咗地嘅金幣就順手行過去執（1.6 內見到就撿）
  let txc = op.x + e.offx, tzc = op.z + e.offz;
  if (!isPlayerMoveOrder && coins.length){
    const nc = nearestLandedCoin(e.x, e.z, 1.6);
    if (nc && Math.hypot(nc.x - op.x, nc.z - op.z) < 2.2){ txc = nc.x; tzc = nc.z; }
  }
  const dx = txc - e.x, dz = tzc - e.z, d = Math.hypot(dx, dz);
  const arriveTol = explicitMove ? 0.28 : 0.18;
  if (d > arriveTol){
    const step = Math.min(d, spd * dt), ux = dx / d, uz = dz / d;
    let ok = false;
    if ((e.avoidT || 0) > 0 && (ux * (e.avoidVX || 1) + uz * (e.avoidVZ || 0)) < -0.15) e.avoidT = 0;
    if ((e.avoidT || 0) > 0){
      /* 沿固定世界方向向量繞行（鎖死向量，唔會因偏離目標而向牆轉彎），直到行出障礙物範圍 */
      e.avoidT -= dt;
      const vx = e.avoidVX || 1, vz = e.avoidVZ || 0;
      ok = tryMove(e, e.x + vx * step, e.z + vz * step) || slideMove(e, e.x + vx * step, e.z + vz * step);
      if (!ok) e.avoidT = 0;   /* 固定向量被擋即結束本輪，下一窗口換方向重試 */
    } else {
      ok = slideMove(e, e.x + dx / d * step, e.z + dz / d * step);
    }
    e.face = Math.atan2(dx, dz);
    e.moving = ok ? 1 : 0;
    /* 實際淨位移窗口檢查：0.7 秒內實際淨走動太少（原地徘徊）→ 立即啟動固定方向切線繞行 */
    if (e._navX === undefined){ e._navX = e.x; e._navZ = e.z; e._navT = 0; }
    e._navT += dt;
    if (e._navT >= 0.7){
      const netMove = Math.hypot(e.x - e._navX, e.z - e._navZ);
      if ((e.avoidT || 0) <= 0 && d > 1.2 && netMove < Math.max(0.32, spd * e._navT * 0.3)){
        const sg = (e.avoidSign ? -e.avoidSign : 1);
        e.avoidSign = sg;
        e.avoidVX = -uz * sg; e.avoidVZ = ux * sg; e.avoidT = 3.0;
      }
      e._navX = e.x; e._navZ = e.z; e._navT = 0;
    }
    if (!ok && explicitMove && d < 1.1){ e.moveDone = true; e.moving = 0; }   /* 陣位俾同伴佔咗就企定，唔再無限互推 */
  } else {
    if (explicitMove) e.moveDone = true;
    if (!g.arrived) g.arrived = true;
    if (g.homeRally && Math.hypot(g.x - rp.x, g.z - rp.z) < 1.6) g.state = 'idle';
  }
}

/* ================= 目標 ================= */
function cityTargetable(c, slot){
  const s = (slot === undefined ? mySlot : slot);
  if (!c || isEmptyHomePlot(c)) return false;
  if (c.home && !c.alive) return false;
  return c.owner !== s;
}

function autoTarget(){
  const home = cities[mySlot];
  let best = null, bd = 1e9;
  for (let i = 1; i < cities.length; i++){
    const c = cities[i];
    if (!cityTargetable(c)) continue;
    const d = Math.hypot(c.x - home.x, c.z - home.z);
    if (d < bd){ bd = d; best = c; }
  }
  return best ? { type: 'city', id: best.id } : null;
}

function findGroup(id){
  for (let i = 0; i < groups.length; i++){
    if (groups[i].id === id && !groups[i].dead) return groups[i];
  }
  return null;
}

function resolveTarget(){
  if (!curTarget) return null;
  if (curTarget.type === 'city'){
    if (!cityTargetable(cities[curTarget.id])){ curTarget = null; return null; }
    return curTarget;
  }
  const g = findGroup(curTarget.id);
  if (!g || g.kind !== 'march'){ curTarget = null; return null; }
  return curTarget;
}

function targetLabel(t){
  if (!t) return '';
  if (t.type === 'city'){
    const c = cities[t.id];
    if (!c) return '';
    if (!c.home) return c.name || '中立城';
    return c.owner === mySlot ? '自己主城' : (dispName(c.owner) + '嘅主城');
  }
  const g = findGroup(t.id);
  if (!g || g.dead) return '';
  let k = g.single;
  if (!k){
    let best = 0;
    for (const key in g.counts) if (g.counts[key] > best){ best = g.counts[key]; k = key; }
  }
  return (g.owner === mySlot ? '我方' : dispName(g.owner) + '嘅') + (T[k] ? T[k].name : '部隊');
}
function updateOrderBar(){
  const el = $('orderBar'); if (!el) return;
  let txt = '', cls = '';
  const d = devilState;
  /* 攻擊目標最優先：指揮／攻打城堡時一定要睇到打緊邊個 */
  if (cmdDrag && cmdDrag.pt){
    const preview = snapOrderTarget(cmdDrag.pt.x, cmdDrag.pt.z);
    if (preview){ txt = '⚔ 將會攻打「' + targetLabel(preview) + '」'; cls = 'atk'; }
  }
  if (!txt && orderFocus && performance.now() < orderFocus.until){
    const lb = targetLabel(orderFocus.target);
    if (lb){ txt = '⚔ 正在攻打「' + lb + '」'; cls = 'atk'; }
  }
  if (!txt){
    const sels = selectedGroups();
    for (let i = 0; i < sels.length; i++){
      const lb = targetLabel(sels[i].target);
      if (lb){ txt = '⚔ 攻打「' + lb + '」'; cls = 'atk'; break; }
    }
  }
  if (!txt && phase === 'play' && d.done && d.active){
    txt = '👑 魔皇 ' + Math.ceil(d.life) + 's' + (d.owner === mySlot ? ' · 可指揮' : ' · ' + dispName(d.owner));
    cls = 'dev';
  }
  if (txt !== el._txt){ el.textContent = txt; el._txt = txt; }
  el.className = txt ? ('show ' + cls).trim() : '';
}
function updatePill(){
  if (aimSpell) return;   /* 瞄準魔法時 pill 由 updateAimPill 管，唔好覆蓋 */
  if (typeof aimTower !== 'undefined' && (aimTower || aimWall)) return;
  let txt = '★全選 · 撳目的地指揮';
  const sels = selectedGroups();
  if (sels.length > 1) txt = '已選 ' + sels.length + ' 隊 · 撳目的地全部一齊去';
  else if (sels.length) txt = '撳目的地／敵城指揮 · 拖出陣線';
  if (txt !== lastPill){ pillEl.innerHTML = txt; lastPill = txt; }
  updateOrderBar();
}

/* ================= 出兵 ================= */
function ownerCities(owner){
  const out = [];
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (c.owner === owner && (!c.home || c.alive)) out.push(c);
  }
  return out;
}
function kingdomTotal(owner){
  let s = 0;
  const list = ownerCities(owner);
  for (let i = 0; i < list.length; i++) s += poolTotal(list[i].pool);
  return s;
}
function leaderIdx(){
  let best = -1, max = 0;
  for (let i = 0; i < N; i++){
    if (!cities[i].alive) continue;
    const t = kingdomTotal(i);
    if (t > max){ max = t; best = i; }
  }
  return max >= 20 ? best : -1;
}

function targetPoint(target){
  if (!target) return null;
  if (target.type === 'city'){ const c = cities[target.id]; return c ? { x: c.x, z: c.z } : null; }
  const g = findGroup(target.id);
  return g ? { x: g.x, z: g.z } : null;
}
function pickSource(owner, typeKey, target){
  const tp = targetPoint(target);
  const list = ownerCities(owner);
  let best = null, bd = 1e9;
  for (let i = 0; i < list.length; i++){
    const c = list[i];
    if ((c.pool[typeKey] || 0) < 1) continue;
    const d = tp ? Math.hypot(c.x - tp.x, c.z - tp.z) : 0;
    if (d < bd){ bd = d; best = c; }
  }
  return best;
}

function counterOf(k){
  for (let i = 0; i < TYPEKEYS.length; i++) if (T[TYPEKEYS[i]].beats === k) return TYPEKEYS[i];
  return null;
}
function spawnOne(owner, typeKey, target, elite){
  if (humanSlots[owner]) return spawnPlayerSoldier(owner, typeKey, elite);
  const useElite = false;
  const home = pickSource(owner, typeKey, target);
  if (!home) return false;
  home.pool[typeKey] -= 1;
  let g = null;
  if (target.type === 'city' && !useElite){
    for (let i = 0; i < groups.length; i++){
      const x = groups[i];
      if (x.dead || x.kind !== 'march' || x.owner !== owner || x.single !== typeKey) continue;
      if (x.target.type !== 'city' || x.target.id !== target.id) continue;
      if (Math.hypot(x.x - home.x, x.z - home.z) > 1.7) continue;
      g = x; break;
    }
  }
  if (g){
    const e = makeEntity(typeKey, owner, 1, false);
    e.group = g;
    const off = formationOffset(g.entities.length, 'wedge', 99);
    e.x = home.x + off.x; e.z = home.z + off.z;
    e.offx = off.x; e.offz = off.z;
    e.mesh.position.set(e.x, GROUND, e.z);
    g.entities.push(e);
    g.arrived = false;
  } else {
    const c1 = {}; c1[typeKey] = useElite ? 2.4 : 1;
    g = createGroupFrom(home, c1, target, useElite ? null : typeKey, useElite);
  }
  if (owner === mySlot){
    stats.spawns++;
    Snd.card(typeKey);
    ringFx(home.x, home.z, useElite ? 0xffe066 : HEX[owner], useElite ? 2.0 : 1.2, 0.32);
  } else if (target.type === 'city' && cities[target.id].owner === mySlot){
    const cnt = counterOf(typeKey);
    alertMe(dispName(owner) + ' 派 ' + T[typeKey].name + '攻緊你！' + (cnt ? '用' + T[cnt].name + '克制' : ''));
  }
  return true;
}

function sendWave(owner, typeKey, n, target){
  const home = cities[owner];
  if (!home || !home.alive) return false;
  n = Math.floor(n);
  if (n < 1) return false;
  home.pool[typeKey] = Math.max(0, (home.pool[typeKey] || 0) - n);
  createMarchGroup(owner, typeKey, n, target, false);
  if (owner === mySlot){ stats.spawns += n; Snd.drum(0.4); }
  if (target.type === 'city' && cities[target.id].owner === mySlot && owner !== mySlot){
    alertMe(dispName(owner) + ' 派 ' + n + ' ' + T[typeKey].name + '大軍攻緊你！');
    Snd.alert();
  }
  if (owner >= 0 && Math.random() < 0.45){
    const tn = target.id >= N ? '中立城' : dispName(target.id);
    /* 目標指示交由底部 #orderBar，唔再洗版 */
  }
  return true;
}

/* ================= 移動 / 戰鬥 =================
   打擊感：每次攻擊有「蓄力前搖 → 出手命中 → 收勢」，唔再一碰即扣血；
   ★ 二級兵：旋轉風車斬（周身範圍全打＋震退）；★★ 終極兵：重砸範圍傷害＋衝擊波震開範圍外小兵 */
const ATK_DUR = [0.56, 0.68, 0.86];   /* 各級挥擊總時長（秒） */
const ATK_HIT_AT = 0.60;              /* e.atk 跌到 0.60 先真正命中（即前搖約 40%） */
function startUnitAttack(e, target){
  const T0 = T[e.type], UM = e.upg || upgMult(e.faction, e.type), tier = e.tier || 0;
  e.cd = e.devil ? (1 / DEVIL_ROF) : (T0.cd * (tier === 2 ? 1.22 : tier === 1 ? 1.10 : 1)) / (UM.atkSpd || 1);
  e.atk = 1;
  e.atkDur = ATK_DUR[tier];
  e.atkHit = false;
  e.atkTgt = target;
}
function tickUnitAttack(e, dt){
  if (e.atk <= 0) return;
  e.atk = Math.max(0, e.atk - dt / (e.atkDur || ATK_DUR[0]));
  if (!e.atkHit && e.atk <= ATK_HIT_AT){ e.atkHit = true; resolveUnitAttack(e); }
}
function resolveUnitAttack(e){
  const T0 = T[e.type], tier = e.tier || 0, UM = e.upg || upgMult(e.faction, e.type);
  let tgt = e.atkTgt;
  e.atkTgt = null;
  const reach = e.devil ? DEVIL_RANGE : T0.range + UM.range;
  const acquire = e.devil ? DEVIL_RANGE + 1.2 : Math.max(reach + 0.9, T0.ranged ? T0.range + UM.range + 0.9 : (tier >= 1 ? 2.0 : 1.4));
  if (tgt && (!tgt.alive || Math.hypot(tgt.x - e.x, tgt.z - e.z) > reach + 1.3)) tgt = null;
  if (!tgt) tgt = nearestHostile(e, acquire);
  if (!tgt && !T0.ranged && tier === 0) return;

  if (e.devil){ devilCastBolt(e, tgt); return; }   /* 魔皇：遠程法術彈（唔再係近身重砸） */

  if (tier >= 2){
    /* ★★ 終極大兵：重砸範圍傷害 + 衝擊波把其他小兵震開 */
    const cx = tgt ? tgt.x : e.x + Math.sin(e.face) * 1.2;
    const cz = tgt ? tgt.z : e.z + Math.cos(e.face) * 1.2;
    const base = e.devil ? DEVIL_DMG : T0.dmg * e.troops * TIER_DMG[tier] * (UM.dmg || 1);
    if (tgt) hitEntity(e, tgt, { noSplash: true, knock: 0.9 });
    const rad = 2.55;
    for (let i = 0; i < entities.length; i++){
      const o = entities[i];
      if (!o.alive || o === e || o === tgt || o.faction === e.faction || o.voided || (o.invisT || 0) > 0) continue;
      if (Math.hypot(o.x - cx, o.z - cz) <= rad){
        const dm = e.devil ? (DEVIL_DMG * 0.60 / defMult(o)) : (base * 0.60 * counterMult(e.type, o.type) / defMult(o));
        o.hp -= dm; o.hitT = 0.24;
        pushEntityOut(o, o.x - cx, o.z - cz, 0.75);
        if (o.hp <= 0) killEntity(o, e.faction);
        else if (e.faction === mySlot || o.faction === mySlot) dmgPop(o.x, o.z, dm, '#ffb84d');
      }
    }
    /* 攻击范围以外 2.55–5.2 米嘅「其他小兵」全部俾衝擊波震開（敵我都震，自己唔震） */
    for (let i = 0; i < entities.length; i++){
      const o = entities[i];
      if (!o.alive || o === e || o.voided || o.abducted || o.swirl) continue;
      const d = Math.hypot(o.x - cx, o.z - cz);
      if (d > rad && d < 5.2){
        const k = 1 - (d - rad) / (5.2 - rad);
        pushEntityOut(o, o.x - cx, o.z - cz, 1.1 + k * 1.6);
        o.stunT = Math.max(o.stunT || 0, 0.20 + k * 0.25);
        o.hitT = Math.max(o.hitT || 0, 0.14);
      }
    }
    ringFx(cx, cz, 0xffd166, 5.2, 0.58);
    ringFx(cx, cz, 0xfff3c4, 2.6, 0.34);
    sparkBurst(cx, 0.85, cz, 0xffe066, 22);
    if (Math.hypot(cx - cam.x, cz - cam.z) < 15) hitShake = Math.max(hitShake, 0.34);
    Snd.boom();
    return;
  }
  if (tier >= 1 && !T0.ranged){
    /* ★ 二級兵專屬：旋轉風車斬，四周敵兵一齊打中＋震退 */
    e.spinT = 0.58;
    const rad = 1.85;
    const dmg = T0.dmg * e.troops * TIER_DMG[tier] * (UM.dmg || 1);
    for (let i = 0; i < entities.length; i++){
      const o = entities[i];
      if (!o.alive || o === e || o.faction === e.faction || o.voided || (o.invisT || 0) > 0 || o.abducted || o.swirl) continue;
      const dx = o.x - e.x, dz = o.z - e.z, d = Math.hypot(dx, dz);
      if (d <= rad){
        const dm = dmg * counterMult(e.type, o.type) * 0.82 / defMult(o);
        o.hp -= dm; o.hitT = 0.24;
        pushEntityOut(o, dx, dz, 0.85);
        if (o.hp <= 0) killEntity(o, e.faction);
        else if (e.faction === mySlot || o.faction === mySlot) dmgPop(o.x, o.z, dm, '#ffe066');
      }
    }
    ringFx(e.x, e.z, 0xffd166, rad * 1.06, 0.45);
    sparkBurst(e.x, 0.65, e.z, 0xfff3c4, 14);
    Snd.slash();
    return;
  }
  if (T0.ranged){ if (tgt) shootArrow(e, tgt); return; }
  if (tgt) hitEntity(e, tgt);
}

/* ================= 移動 / 戰鬥 ================= */
function updateEntities(dt){
  rebuildGrid();
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive) continue;
    if (e.abducted || e.swirl){ e.moving = 0; continue; }
    const T0 = T[e.type];
    const g = e.group;
    if (!g || g.dead){ killEntity(e, null); continue; }
    if (e.frozen > 0){ e.frozen -= dt; e.moving = 0; if (e.cd > 0) e.cd -= dt * 0.25; if (Math.random() < dt * 1.5) spark(e.x, 0.6, e.z, 0x9fdcff); continue; }
    /* v27 狀態計時：狂暴／隱身／縮細／香蕉打滑／暈眩 */
    if (e.rageT > 0) e.rageT = Math.max(0, e.rageT - dt);
    if (e.invisT > 0) e.invisT = Math.max(0, e.invisT - dt);
    if (e.shrinkT > 0) e.shrinkT = Math.max(0, e.shrinkT - dt);
    if (e.stunT > 0){
      e.stunT = Math.max(0, e.stunT - dt);
      e.face += dt * 11; e.moving = 0;
      if (Math.random() < dt * 2) spark(e.x, 0.8, e.z, 0xffe066);
      continue;
    }
    if (e.slipT > 0){
      e.slipT = Math.max(0, e.slipT - dt);
      e.face += dt * 11;
      const sa = e.face + Math.sin(e.slipT * 8 + (e.ph || 0)) * 1.4;
      slideMove(e, e.x + Math.sin(sa) * 2.2 * dt, e.z + Math.cos(sa) * 2.2 * dt);
      e.gx = e.x; e.gz = e.z; e.moving = 1;
      continue;
    }
    if (e.evoing){
      /* 變身蓄力 1.5 秒：向中心聚攏、自轉聚氣，暫停移動與攻擊 */
      e.x += (e.evoCx - e.x) * Math.min(1, dt * 5.5);
      e.z += (e.evoCz - e.z) * Math.min(1, dt * 5.5);
      e.gx = e.x; e.gz = e.z; e.moving = 0; e.atk = 0; e.face += dt * 7.5;
      continue;
    }
    if (g.kind === 'player'){ updatePlayerEntity(dt, e); continue; }

    const boost = skOf(e.faction).sprint.active > 0;
    const UM = e.upg || upgMult(e.faction, e.type);
    const ERANGE = e.devil ? DEVIL_RANGE : T0.range + UM.range;
    const dlim = Math.max(DETECT, ERANGE);
    if (e.target && (!e.target.alive || (e.target.invisT || 0) > 0)) e.target = null;
    if (!e.target || Math.hypot(e.target.x - e.x, e.target.z - e.z) > dlim * 1.25){
      e.target = nearestHostile(e, dlim);
    }
    if (e.cd > 0) e.cd -= dt * (boost ? 1.3 : 1);
    tickUnitAttack(e, dt);
    e.moving = 0;
    if ((e.atk || 0) > ATK_HIT_AT){ e.moving = 0; continue; }   /* 只鎖呢隻兵嘅前搖，用 continue 唔好 return 成個 updateEntities */

    const spd = T0.spd * UM.spd * SPEEDM * (boost ? 1.5 : 1) * TIER_SPD[e.tier || 0] * ((e.shrinkT || 0) > 0 ? 0.45 : 1) * ((e.rageT || 0) > 0 ? 1.38 : 1);
    /* 行軍途中唔好俾路邊 4 米外嘅敵人把成隊兵拉走：目標離隊伍太遠就繼續跟大隊行 */
    if (e.target && g.kind === 'march' && !g.arrived && g.state === 'march' && !e.target.city){
      const td2 = Math.hypot(e.target.x - e.x, e.target.z - e.z);
      if (td2 > ERANGE && Math.hypot(e.target.x - g.x, e.target.z - g.z) > 3.2) e.target = null;
    }
    if (e.target){
      const dx = e.target.x - e.x, dz = e.target.z - e.z;
      const d = Math.hypot(dx, dz) || 0.001;
      e.face = Math.atan2(dx, dz);
      if (d > ERANGE){
        const mv = Math.min(d - ERANGE * 0.9, spd * dt);
        if (slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv)) e.moving = 1;
      } else if (e.cd <= 0){
        startUnitAttack(e, e.target);
      }
    } else if (g.kind === 'march' && g.arrived && g.target.type === 'city' && enemyCityOf(e.faction, cities[g.target.id])){
      const c2 = cities[g.target.id];
      const dx = c2.x - e.x, dz = c2.z - e.z;
      const d = Math.hypot(dx, dz) || 0.001;
      e.face = Math.atan2(dx, dz);
      if (d > 0.95){
        const mv = Math.min(d - 0.95, spd * dt);
        if (slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv)) e.moving = 1;
      } else if (e.cd <= 0){
        startUnitAttack(e, null);
        attackCity(e, c2);
      }
    } else if (g.kind === 'march' && !g.arrived){
      const dx = g.tx + (e.offx || 0) - e.x, dz = g.tz + (e.offz || 0) - e.z;
      const d = Math.hypot(dx, dz);
      if (d > 0.25){
        const mv = Math.min(d, spd * dt);
        if (slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv)) e.moving = 1;
        e.face = Math.atan2(dx, dz);
      }
    }
  }
}

/* 每隻兵獨立 collider：空間網格 + 移動撞牆（行軍都唔准踩入他人 collider） */
const MOVE_MIN = 0.5, CELL = 0.6;
const grid = new Map();
function gridKey(cx, cz){ return cx * 8192 + cz; }
function rebuildGrid(){
  grid.clear(); targetGrid.clear();
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    e.gi = i;
    if (!e.alive) continue;
    const k = gridKey(Math.floor(e.x / CELL), Math.floor(e.z / CELL));
    let arr = grid.get(k);
    if (!arr){ arr = []; grid.set(k, arr); }
    arr.push(e);
    const tk = Math.floor(e.x / CELL_T) * 8192 + Math.floor(e.z / CELL_T);
    let tarr = targetGrid.get(tk);
    if (!tarr){ tarr = []; targetGrid.set(tk, tarr); }
    tarr.push(e);
  }
}
const _nb = [];
function neighbors(x, z, out){
  out.length = 0;
  const cx = Math.floor(x / CELL), cz = Math.floor(z / CELL);
  for (let i = -1; i <= 1; i++) for (let j = -1; j <= 1; j++){
    const arr = grid.get(gridKey(cx + i, cz + j));
    if (arr) for (let k = 0; k < arr.length; k++) out.push(arr[k]);
  }
  return out;
}
function inWallBox(x, z, w){
  const dx = x - w.x, dz = z - w.z, cs = Math.cos(w.rot || 0), sn = Math.sin(w.rot || 0);
  const lx = dx * cs - dz * sn, lz = dx * sn + dz * cs;
  return Math.abs(lx) < 0.85 && Math.abs(lz) < 0.42;
}
function wallEscapeOK(e, nx, nz, w){
  /* 若兵已身處城牆碰撞盒內：只放行「遠離盒心」嘅方向，保證行得出牆盒又唔會借機穿牆 */
  const cs = Math.cos(w.rot || 0), sn = Math.sin(w.rot || 0);
  const l0x = (e.x - w.x) * cs - (e.z - w.z) * sn, l0z = (e.x - w.x) * sn + (e.z - w.z) * cs;
  if (Math.abs(l0x) >= 0.85 || Math.abs(l0z) >= 0.42) return false;
  const r0 = Math.max(Math.abs(l0x) / 0.85, Math.abs(l0z) / 0.42);
  const l1x = (nx - w.x) * cs - (nz - w.z) * sn, l1z = (nx - w.x) * sn + (nz - w.z) * cs;
  const r1 = Math.max(Math.abs(l1x) / 0.85, Math.abs(l1z) / 0.42);
  return r1 > r0 + 0.0005;
}
function tryMove(e, nx, nz){
  /* 玩家明確行軍令直接穿過人群（只受敵方城牆阻擋），唔會再俾城門口 NPC 人牆鎖死喺集結點 */
  const passBodies = !!(e.group && e.group.kind === 'player' && e.group.order && e.group.order.type === 'move');
  if (!e.devil && !passBodies){
    neighbors(nx, nz, _nb);
    for (let i = 0; i < _nb.length; i++){
      const o = _nb[i];
      if (o === e || !o.alive) continue;
      if (o.faction === e.faction) continue;
      const dx = nx - o.x, dz = nz - o.z;
      if (dx * dx + dz * dz < 0.09) return false;
    }
  }
  if (!e.devil && typeof walls !== 'undefined'){
    for (let wi = 0; wi < walls.length; wi++){
      const w = walls[wi];
      if (w.hp <= 0) continue;
      if (w.owner === e.faction) continue;   /* 自己起嘅城牆唔擋自己嘅兵（只擋敵人），杜絕自己圍死自己喺城堡邊 */
      if (inWallBox(nx, nz, w) && !wallEscapeOK(e, nx, nz, w)) return false;
    }
  }
  e.x = nx; e.z = nz;
  const rr = Math.hypot(nx, nz);
  if (rr > R - 0.35){ e.x = nx * (R - 0.35) / rr; e.z = nz * (R - 0.35) / rr; }
  return true;
}
function slideMove(e, nx, nz){
  if (tryMove(e, nx, nz)) return true;
  const dx = nx - e.x, dz = nz - e.z, l = Math.hypot(dx, dz);
  if (l < 1e-5) return false;
  const ux = dx / l, uz = dz / l;
  /* 等步長角度偏轉：每個候選步長都係 l，唔會再出現微位移假成功或跨牆大跳 */
  const deg = [24, -24, 46, -46, 70, -70, 90, -90];
  for (let i = 0; i < deg.length; i++){
    const a = deg[i] * Math.PI / 180, ca = Math.cos(a), sa = Math.sin(a);
    if (tryMove(e, e.x + (ux * ca - uz * sa) * l, e.z + (ux * sa + uz * ca) * l)) return true;
  }
  return false;                            /* 完全被擋：由避障繞行接手 */
}

/* 兵與兵之間互相推開，唔會疊埋一舊（每隻兵獨立 collider） */
function pushEntitySafe(e, nx, nz){
  if (typeof walls !== 'undefined'){
    for (let wi = 0; wi < walls.length; wi++){
      const w = walls[wi];
      if (w.hp <= 0) continue;
      if (inWallBox(nx, nz, w) && !inWallBox(e.x, e.z, w)) return;   /* 唔推入城牆 */
    }
  }
  const rr = Math.hypot(nx, nz);
  if (rr > R - 0.35){ nx *= (R - 0.35) / rr; nz *= (R - 0.35) / rr; }
  e.x = nx; e.z = nz;
}
function marchingPrio(u){
  const g = u.group;
  if (!g || u.target) return 0;
  if (g.kind === 'player') return (g.order && g.order.type === 'move' && !u.moveDone) ? 1 : 0;
  if (g.kind === 'march') return (g.state === 'march' && !g.arrived) ? 1 : 0;
  return 0;
}
function separateEntities(){
  const MIN = 0.5;
  const n = entities.length;
  if (n < 2) return;
  const ITER = n > 320 ? 1 : n > 140 ? 2 : 3;
  for (let it = 0; it < ITER; it++){
    rebuildGrid();
    for (let i = 0; i < n; i++){
      const a = entities[i];
      if (!a.alive || a.abducted || a.swirl) continue;
      const cx = Math.floor(a.x / CELL), cz = Math.floor(a.z / CELL);
      for (let ox = -1; ox <= 1; ox++) for (let oz = -1; oz <= 1; oz++){
        const arr = grid.get(gridKey(cx + ox, cz + oz));
        if (!arr) continue;
        for (let k = 0; k < arr.length; k++){
          const b = arr[k];
          if (b.gi <= a.gi || !b.alive || b.abducted || b.swirl) continue;
          const pa = marchingPrio(a), pb = marchingPrio(b);
          if (a.group && b.group === a.group && pa && pb) continue;   /* 同隊行軍途中唔互推，到槽位先排整齊 */
          let dx = b.x - a.x, dz = b.z - a.z;
          const minD = (a.devil || b.devil) ? 1.05 : ((pa !== pb) ? 0.42 : MIN);
          const d2 = dx * dx + dz * dz;
          if (d2 >= minD * minD) continue;
          let d = Math.sqrt(d2);
          if (d < 0.0001){ dx = 0.03; dz = 0.02; d = 0.036; }
          if (minD - d < 0.03 && pa === pb && !a.devil && !b.devil) continue;
          const push = (minD - d) * 0.45;
          const ux = dx / d, uz = dz / d;
          let wa = a.devil ? 0 : push, wb = b.devil ? 0 : push;
          if (pa && !pb) wa = 0;          /* 行軍兵唔俾企定鄰居推返轉頭 */
          else if (pb && !pa) wb = 0;
          const nax = a.x - ux * wa, naz = a.z - uz * wa;
          const nbx = b.x + ux * wb, nbz = b.z + uz * wb;
          if (!a.devil || wa === 0) pushEntitySafe(a, nax, naz);
          if (!b.devil || wb === 0) pushEntitySafe(b, nbx, nbz);
        }
      }
    }
  }
}

let wantMergeAcc = 0;
function updateWantMerges(dt){
  wantMergeAcc += dt;
  if (wantMergeAcc < 0.2) return;
  wantMergeAcc = 0;
  const byOwner = {};
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.kind !== 'player' || !g.wantMerge || g.owner < 0) continue;
    let aliveN = 0;
    for (let j = 0; j < g.entities.length; j++) if (g.entities[j].alive) aliveN++;
    if (!aliveN){ g.wantMerge = false; continue; }
    (byOwner[g.owner] = byOwner[g.owner] || []).push(g);
  }
  for (const key in byOwner){
    const list = byOwner[key];
    if (!list.length) continue;
    let guard = 0;
    while (list.length >= 2 && guard++ < 20){
      let did = false;
      for (let i = 0; i < list.length && !did; i++){
        const a = list[i]; if (!a || a.dead) continue;
        const grp = [a];
        for (let j = 0; j < list.length; j++){
          const b = list[j];
          if (b && b !== a && !b.dead && Math.hypot(b.x - a.x, b.z - a.z) < 7.2) grp.push(b);
        }
        if (grp.length >= 2){
          let bestGoal = null;
          for (let k = 0; k < grp.length; k++){ const lg = grp[k].lastGoal; if (lg && (!bestGoal || lg.t > bestGoal.t)) bestGoal = lg; }
          const alive = [];
          for (let k = 0; k < grp.length; k++) for (let m = 0; m < grp[k].entities.length; m++) if (grp[k].entities[m].alive) alive.push(grp[k].entities[m]);
          const dest = (a.orderPoint && a.order && a.order.type === 'move') ? { x: a.orderPoint.x, z: a.orderPoint.z } : { x: a.x, z: a.z };
          const ng = mergePlayerEntities(alive, { x: a.x, z: a.z }, false, a.form || 'line');
          for (let k = 0; k < grp.length; k++){
            grp[k].dead = true; grp[k].multiKey = null; grp[k].wantMerge = false;
            if (grp[k].labelEl && grp[k].labelEl.parentNode) grp[k].labelEl.parentNode.removeChild(grp[k].labelEl);
            const idx = list.indexOf(grp[k]); if (idx >= 0) list.splice(idx, 1);
          }
          if (ng){
            groups = groups.filter(function(g){ return !g.dead; });
            ng.multiKey = null; ng.wantMerge = true; ng.homeRally = false;
            const gx = bestGoal ? bestGoal.x : dest.x, gz = bestGoal ? bestGoal.z : dest.z;
            ng.lastGoal = bestGoal || { x: gx, z: gz, type: 'move', target: null, t: performance.now() };
            const dGoal = Math.hypot(gx - ng.x, gz - ng.z);
            ng.orderPoint = { x: gx, z: gz };
            if (bestGoal && bestGoal.type === 'attack' && bestGoal.target){ ng.order = { type: 'attack', target: bestGoal.target }; ng.target = bestGoal.target; }
            else { ng.order = { type: 'move', x: gx, z: gz }; ng.target = null; }
            if (dGoal > 1.5){
              ng.arrived = false;
              for (let m = 0; m < ng.entities.length; m++) ng.entities[m].moveDone = false;
            }
            list.push(ng);
            did = true;
          }
        }
      }
      if (!did) break;
    }
    const aliveGs = list.filter(function(g){ return !g.dead; });
    if (aliveGs.length <= 1){
      for (let i = 0; i < aliveGs.length; i++) aliveGs[i].wantMerge = false;
    }
    const ids = aliveGs.map(function(g){ return g.id; });
    const slot = aliveGs[0] ? aliveGs[0].owner : -1;
    if (slot >= 0) for (let i = 0; i < groups.length; i++){ const og = groups[i]; if (og.owner === slot && og.kind === 'player') og.sel = (og.wantMerge || aliveGs.indexOf(og) >= 0) ? slot : -1; }
    if (slot === mySlot && ids.length) selectMultiGroups(ids);
  }
}
let marchMergeAcc = 0;
function mergeNearbyMarchGroups(dt){
  marchMergeAcc += dt;
  if (marchMergeAcc < 0.6) return;
  marchMergeAcc = 0;
  const buckets = {};
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.kind !== 'march' || g.owner < 0 || !g.target || g.state === 'fight') continue;
    let alive = 0;
    for (let j = 0; j < g.entities.length; j++) if (g.entities[j].alive) alive++;
    if (!alive) continue;
    const bk = g.owner + '|' + g.target.type + ':' + g.target.id;
    (buckets[bk] = buckets[bk] || []).push(g);
  }
  let mergedAny = false;
  for (const bk in buckets){
    const list = buckets[bk];
    if (list.length < 2) continue;
    const used = {};
    for (let i = 0; i < list.length; i++){
      if (used[i] || list[i].dead) continue;
      const a = list[i]; used[i] = true;
      const members = [a];
      for (let j = i + 1; j < list.length; j++){
        if (used[j] || list[j].dead) continue;
        const b = list[j];
        if (Math.hypot(b.x - a.x, b.z - a.z) < 4.8){ used[j] = true; members.push(b); }
      }
      if (members.length < 2) continue;
      const aliveAll = [];
      for (let k = 0; k < members.length; k++) for (let m = 0; m < members[k].entities.length; m++) if (members[k].entities[m].alive) aliveAll.push(members[k].entities[m]);
      if (!aliveAll.length) continue;
      a.entities = aliveAll;
      for (let m = 0; m < aliveAll.length; m++) aliveAll[m].group = a;
      for (let k = 1; k < members.length; k++){
        const mg = members[k];
        mg.dead = true; mg.entities = [];
        if (mg.labelEl && mg.labelEl.parentNode) mg.labelEl.parentNode.removeChild(mg.labelEl);
        mergedAny = true;
      }
      const n = aliveAll.length, offs = [];
      let mx = 0, mz = 0;
      for (let m = 0; m < n; m++){ const o = formationOffset(m, 'wedge', n); offs.push(o); mx += o.x; mz += o.z; }
      mx /= n; mz /= n;
      for (let m = 0; m < n; m++){ aliveAll[m].offx = offs[m].x - mx; aliveAll[m].offz = offs[m].z - mz; }
      a.arrived = false; a.state = 'march'; a.calm = 0;
      recomputeCounts(a);
    }
  }
  if (mergedAny) groups = groups.filter(function(g){ return !g.dead; });
}
function updateGroups(dt){
  updateWantMerges(dt);
  mergeNearbyMarchGroups(dt);
  const list = groups.slice();
  for (let gi = 0; gi < list.length; gi++){
    const g = list[gi];
    if (g.dead) continue;
    const tot = recomputeCounts(g);
    if (tot <= 0.05){
      if (g.kind === 'defend'){
        const city = cities[g.defCity];
        removeGroup(g);
        resolveDefenseLost(city);
      } else removeGroup(g);
      continue;
    }
    let sx = 0, sz = 0, n = 0;
    for (let i = 0; i < g.entities.length; i++){
      const e = g.entities[i];
      if (e.alive && !e.abducted && !e.swirl){ sx += e.x; sz += e.z; n++; }
    }
    if (n > 0){ g.x = sx / n; g.z = sz / n; }

    if (g.kind === 'player'){
      let doneN = 0, aliveN = 0;
      for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive){ aliveN++; if (g.entities[i].moveDone) doneN++; }
      g.arrived = !g.order || g.order.type !== 'move' ? true : (aliveN > 0 && doneN >= aliveN * 0.85);
      if (selectedGid === g.id) updateSqChip();
      continue;
    }

    let engaged = 0, aliveNow = 0;
    for (let i = 0; i < g.entities.length; i++){
      const e = g.entities[i];
      if (!e.alive) continue;
      aliveNow++;
      if (e.target){ const r = T[e.type].range + (e.upg ? e.upg.range : 0); if (Math.hypot(e.target.x - e.x, e.target.z - e.z) <= r + 0.4) engaged++; }
    }
    g.calm = engaged > 0 ? 0 : g.calm + dt;

    if (g.kind === 'defend'){
      if (g.calm > 1.1) settleDefense(g);
      continue;
    }

    if (!g.arrived){
      if (g.state !== 'fight' && engaged >= Math.max(2, Math.ceil(aliveNow * 0.25))) g.state = 'fight';
      else if (g.state === 'fight' && g.calm > 0.7) g.state = 'march';
    } else if (g.state !== 'fight') g.state = 'fight';

    let tx, tz, city = null;
    if (g.target.type === 'city'){
      city = cities[g.target.id];
      if (!city){ removeGroup(g); continue; }
      tx = city.x; tz = city.z;
    } else {
      const tg = findGroup(g.target.id);
      if (!tg || tg.kind !== 'march'){
        g.target = { type: 'city', id: g.owner };
        g.arrived = false;
        tx = cities[g.owner].x; tz = cities[g.owner].z;
      } else {
        tx = tg.x; tz = tg.z;
      }
    }
    g.tx = tx; g.tz = tz;

    if (city && Math.hypot(g.x - city.x, g.z - city.z) < 0.95) handleArrival(g, city);
  }
  groups = groups.filter(function(g){ return !g.dead; });
}

function enemyCityOf(owner, city){
  if (!city || isEmptyHomePlot(city)) return false;
  if (city.home && !city.alive) return false;
  return city.owner !== owner;
}

function hasDefend(city){
  for (let i = 0; i < groups.length; i++){
    if (groups[i].kind === 'defend' && groups[i].defCity === city.id && !groups[i].dead) return true;
  }
  return false;
}

/* 守軍只派一部分出城迎戰，其餘留喺城入面 */
function trySally(city){
  if (city.sallyCd > 0) return false;
  if (city.hp <= 0) return false;
  const tot = poolTotal(city.pool);
  if (tot < 1) return false;
  const want = Math.min(tot, SALLY_MAX);
  const keys = Object.keys(city.pool).filter(function(k){ return city.pool[k] > 0.2 && T[k]; });
  if (!keys.length) return false;
  const counts = {};
  for (let i = 0; i < keys.length; i++){
    const k = keys[i];
    const n = Math.min(city.pool[k], want * (city.pool[k] / tot));
    if (n >= 0.3){ counts[k] = n; city.pool[k] -= n; }
  }
  if (!Object.keys(counts).length) return false;
  createDefendGroup(city, counts);
  city.sallyCd = 1.6;
  return true;
}

function handleArrival(g, city){
  if (g.arrived) return;
  g.arrived = true;
  if (city.home && !city.alive){
    if (g.owner >= 0 && cities[g.owner].alive) addCounts(cities[g.owner].pool, g.counts);
    removeGroup(g);
    return;
  }
  if (city.owner === g.owner && g.owner >= 0){
    addCounts(city.pool, g.counts);
    removeGroup(g);
    return;
  }
  g.state = 'fight';
  trySally(city);
}

/* 攻方砍城防：血到 0 就破城 */
function attackCity(e, city){
  if (!city || isEmptyHomePlot(city) || (city.home && !city.alive)) return;
  let dmg = e.devil ? DEVIL_CITY_DMG : (T[e.type].dmg * e.troops * CITY_DMG * TIER_DMG[e.tier || 0] * (e.upg ? e.upg.dmg : 1));
  if (e.devil) spawnDevilBoltVisual(e.x, e.z, city.x, city.z, e.faction, null);
  if (skOf(city.owner).guard.active > 0) dmg *= 0.4;
  city.hp -= dmg;
  city.lastHit = 4.5;
  const ang = Math.random() * 6.28;
  sparkBurst(city.x + Math.cos(ang) * 0.72, 0.72, city.z + Math.sin(ang) * 0.72, 0xffe066, 6);
  dmgPop(city.x, city.z, dmg, '#ff9f43');
  hitShake = Math.min(0.30, hitShake + 0.14);
  Snd.hit();
  if (city.owner === mySlot) Snd.cityAlarm();
  if (city.hp <= 0 && e.group && !e.group.dead){
    city.hp = 0;
    captureCity(city, e.group);
  }
}

function settleDefense(g){
  const c = cities[g.defCity];
  if (!c){ removeGroup(g); return; }
  const aliveNow = c.home ? c.alive : true;
  if (aliveNow && c.owner === g.owner){
    addCounts(c.pool, g.counts);
    pStatsOf(g.owner).holds++;
    if (c.owner === mySlot){
      stats.holds++;
      say('🛡 守住一波');
    }
  }
  removeGroup(g);
}

function resolveDefenseLost(city){
  if (!city) return;
  let best = null, bestTot = 0;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.kind !== 'march' || g.owner < 0) continue;
    if (g.target.type !== 'city' || g.target.id !== city.id) continue;
    if (Math.hypot(g.x - city.x, g.z - city.z) > 2.2) continue;
    const t = totalCounts(g.counts);
    if (t > bestTot){ bestTot = t; best = g; }
  }
  if (best) captureCity(city, best);
}

function captureCity(city, winner){
  const attackers = groups.filter(function(g){
    return !g.dead && g.kind === 'march' && g.target.type === 'city' && g.target.id === city.id &&
      Math.hypot(g.x - city.x, g.z - city.z) < 2.4;
  });
  for (let i = 0; i < attackers.length; i++){
    const g = attackers[i];
    if (g.kind === 'player'){
      if (!city.home){
        g.order = { type: 'move', x: city.x, z: city.z };
        g.orderPoint = { x: city.x, z: city.z };
        g.target = null; g.arrived = false;
      }
      continue;
    }
    if (g.owner >= 0 && cities[g.owner].alive) addScaled(cities[g.owner].pool, g.counts, 0.5);
    removeGroup(g);
  }
  city.popT = 1;
  ringFx(city.x, city.z, 0xffe066, 2.6, 0.65);
  if (!city.home){
    const prev = city.owner;
    if (prev === winner.owner) return;
    city.owner = winner.owner;
    city.pool = emptyPool();
    city.hp = city.maxHp;
    city.sallyCd = 1.0;
    /* 中立城／敵城爆開：掉 5 個金幣落地下（每個 2💰，合共 10💰），等兵仔行過去撿 */
    dropCoinBurstRing(city.x, city.z, 5, GOLD_CITY / 5);
    pStatsOf(winner.owner).captures++;
    if (winner.owner === mySlot) popAtIdx(city.id, '+' + GOLD_CITY + '💰', '#ffd166');
    paintCity(city);
    popAtIdx(city.id, prev === -1 ? '★ 佔領' : '⚑ 搶到', CSS[winner.owner]);
    Snd.capture();
      if (winner.owner === mySlot && prev !== mySlot) stats.captures++;
      const tgt = prev === -1 ? '中立城' : (dispName(prev) + ' 嘅城堡');
      say('🏰 ' + dispName(winner.owner) + ' 佔領 ' + tgt);
  } else {
    if (!city.alive) return;                      /* 防同一幀重複破城：鞭屍唔會再計獎金／再觸發結算 */
    const victim = city.owner;
    const killer = (winner && typeof winner.owner === 'number' && winner.owner >= 0 && winner.owner !== victim) ? winner.owner : -1;
    city.alive = false; city.pool = emptyPool(); city.hp = 0;
    paintCity(city);
    deaths[victim] = { k: killer, sec: Math.max(1, Math.round(ROUND - timeLeft)) };
    // 滅國之後，佢持有嘅城堡全部變返中立
    for (let i = 0; i < cities.length; i++){
      const x = cities[i];
      if (!x.home && x.owner === victim){
        x.owner = -1; x.hp = x.maxHp; x.pool = { militia: 6 }; x.sallyCd = 0.6; x.lastHit = 0;
        paintCity(x);
      }
    }
    popAtIdx(city.id, '☠ 亡國', '#ff9aa2');
    if (killer >= 0){
      addGold(killer, GOLD_KINGDOM);
      const ds = pStatsOf(killer).destroyed;
      if (ds.indexOf(victim) < 0) ds.push(victim);
    }
    for (let ti = towers.length - 1; ti >= 0; ti--) if (towers[ti].owner === victim) removeTowerObjAt(ti, true);
    explodeKingdomUnits(victim);
    if (killer === mySlot) popAtIdx(city.id, '+' + GOLD_KINGDOM + '💰', '#ffd166');
    Snd.cityFall();
    const killMsg = '☠ ' + (killer >= 0 ? escNm(realName(killer)) : '敵軍') + ' 滅 ' + escNm(realName(victim));
    say(killMsg);
    if (netRole === 'host') broadcastEv({ k: 'say', msg: killMsg });
    /* 多人連線：單一玩家滅國唔會令全房即刻結算！只有單機玩家自己陣亡先即時結算 */
    if (netRole === 'offline' && victim === mySlot){
      /* 單機都先展示 2.2 秒爆兵變金幣＋灰階觀戰畫面，再彈結算牌 */
      setTimeout(function(){ if (phase === 'play') endGame('dead', killer); }, 2200);
    }
  }
}

/* ================= AI（只限單機 offline；連機一律純真人） ================= */
let humanAtStart = 1, prevHumanSlotsLive = {};
function noAI(){ return netRole !== 'offline'; }
function isEmptyHomePlot(c){ return !!(c && c.home && c.id < N && noAI() && !humanSlots[c.id]); }
function countHumanKingdoms(){
  let n = 0;
  for (let i = 0; i < N; i++) if (humanSlots[i] && cities[i] && cities[i].alive) n++;
  return n;
}
function applyEmptyHomeVisual(c){
  if (!c || !c.home || c.id >= N) return;
  const hide = isEmptyHomePlot(c);
  if (c.group) c.group.visible = !hide;
  if (c.labelEl) c.labelEl.style.display = hide ? 'none' : '';
}
function syncEmptyHomeVisuals(){
  for (let i = 0; i < N && i < cities.length; i++){
    const c = cities[i];
    if (netRole === 'guest' && phase === 'ready' && c && c.home){
      const wantAlive = !!humanSlots[i];
      if (c.alive !== wantAlive){ c.alive = wantAlive; if (wantAlive){ c.hp = HP_KINGDOM; c.pool = { sword: 6, arch: 5, pike: 3 }; } paintCity(c); }
    }
    applyEmptyHomeVisual(c);
  }
}
function retireLeftKingdom(victim){
  const c = cities[victim];
  if (!c || !c.alive) return;
  c.alive = false; c.hp = 0; c.pool = emptyPool(); c.rate = 0;
  paintCity(c); applyEmptyHomeVisual(c);
  for (let i = 0; i < cities.length; i++){
    const x = cities[i];
    if (!x.home && x.owner === victim){ x.owner = -1; x.hp = x.maxHp; x.pool = { militia: 6 }; x.sallyCd = 0.6; x.lastHit = 0; paintCity(x); }
  }
  for (let ti = towers.length - 1; ti >= 0; ti--) if (towers[ti].owner === victim) removeTowerObjAt(ti, true);
  explodeKingdomUnits(victim);
  deaths[victim] = { k: -1, sec: Math.max(1, Math.round(ROUND - timeLeft)) };
  const nm = escNm(realName(victim));
  const msg = '📴 ' + nm + ' 離線出局';
  say(msg);
  if (netRole === 'host') broadcastEv({ k: 'say', msg: msg });
}
function syncNoAIHost(){
  if (netRole === 'guest' || netRole === 'offline') return;
  for (let i = 0; i < N && i < cities.length; i++){
    const c = cities[i];
    if (!c || !c.home) continue;
    const nowH = !!humanSlots[i];
    if (!nowH){
      if (prevHumanSlotsLive[i] && phase === 'play' && c.alive) retireLeftKingdom(i);
      else if (c.alive){ c.alive = false; c.hp = 0; c.rate = 0; c.pool = emptyPool(); paintCity(c); }
      c.rate = 0;
      applyEmptyHomeVisual(c);
    } else {
      if (phase === 'ready' && !c.alive){ c.alive = true; c.hp = HP_KINGDOM; c.maxHp = HP_KINGDOM; c.pool = { sword: 6, arch: 5, pike: 3 }; c.rate = PLAYER_RATE; paintCity(c); }
      applyEmptyHomeVisual(c);
    }
    prevHumanSlotsLive[i] = nowH;
  }
}

function aiPickTarget(i){
  const lead = leaderIdx();
  const cand = [];
  for (let j = 0; j < cities.length; j++){
    const c = cities[j];
    if (c.owner === i) continue;
    if (c.home){
      if (!c.alive) continue;
      let w = (1 / (poolTotal(c.pool) + 8)) * (j === mySlot ? 1.35 : 1);
      if (j === lead) w *= 1.5;
      cand.push({ id: j, w: w });
    } else {
      cand.push({ id: j, w: c.owner === -1 ? 0.8 : 0.6 });
    }
  }
  if (!cand.length) return null;
  let tw = 0;
  cand.forEach(function(t){ tw += t.w; });
  let r = Math.random() * tw, pick = cand[0];
  for (let k = 0; k < cand.length; k++){
    if (r < cand[k].w){ pick = cand[k]; break; }
    r -= cand[k].w;
  }
  return { type: 'city', id: pick.id };
}

function aiStep(dt){
  if (netRole !== 'offline') return; /* 連機絕對冇 AI 出波 */
  for (let i = 1; i < N; i++){
    const c = cities[i];
    if (!c.alive || humanSlots[i]) continue;
    c.aiTimer -= dt;
    if (c.aiTimer > 0) continue;
    c.aiTimer = 0.95 + Math.random() * 1.0;
    const avail = [];
    for (let k = 0; k < TYPEKEYS.length; k++){
      const key = TYPEKEYS[k];
      if ((c.pool[key] || 0) >= 1) avail.push(key);
    }
    if (!avail.length) continue;
    const tot = poolTotal(c.pool);
    const tgt = aiPickTarget(i);
    if (!tgt) continue;

    if (tot >= 20 && Math.random() < 0.28){
      let tk = avail[0];
      for (let k = 0; k < avail.length; k++) if (c.pool[avail[k]] > c.pool[tk]) tk = avail[k];
      const n = Math.floor(c.pool[tk] * 0.45);
      if (n >= 5){ sendWave(i, tk, n, tgt); continue; }
    }
    const k = avail[Math.floor(Math.random() * avail.length)];
    if (spawnOne(i, k, tgt)) Snd.drum(0.1);
  }
}

/* ================= 每幀更新 ================= */
let demoNext = 1.0, demoOrderNext = 3.0;
function demoStep(){
  if (netRole === 'guest' || !cities[mySlot].alive) return;
  const el = eliteOf(mySlot);
  if (elapsed >= demoNext){
    demoNext = elapsed + 0.96;
    const pool = cities[mySlot].pool;
    const avail = TYPEKEYS.filter(function(k){ return pool[k] >= 1; });
    if (avail.length) spawnPlayerSoldier(mySlot, avail[Math.floor(Math.random() * avail.length)], el.ready && Math.random() < 0.2);
    if (el.ready && Math.random() < 0.15){ el.ready = false; el.charge = 0; }
  }
  if (elapsed >= demoOrderNext){
    demoOrderNext = elapsed + 5.5;
    const list = allMyEntities(mySlot);
    if (list.length >= 6){
      const t = autoTarget();
      if (t){
        const g = gatherPlayerEntities(list, null, false);
        if (g) issueSquadOrder(g, cities[t.id].x, cities[t.id].z, t);
      }
    }
  }
}

/* ---- 自動出兵：主城每次儲夠 1 隻兵就喺城外（集結點）自動生成 ----
   節奏跟產能：頭 1 分鐘每種兵約 2 秒一隻、中段 1.5 秒、最後 1 分鐘 1 秒；
   每人最多 150 隻存活，到頂就停（pool 繼續儲）。玩家只需要控兵。 */
let lastCapMsg = -99, capWarned = false;
function autoSpawnFromCity(slot, c){
  if (countFactionUnits(slot) >= MAX_PLAYER_UNITS){
    if (slot === mySlot && !capWarned){
      capWarned = true;
      say('⚠ 兵力已達上限');
    }
    return;
  }
  for (let i = 0; i < TYPEKEYS.length; i++){
    const key = TYPEKEYS[i];
    if ((c.pool[key] || 0) < 1) continue;
    if (countFactionUnits(slot) >= MAX_PLAYER_UNITS) break;
    c.pool[key] -= 1;
    const el = eliteOf(slot);
    const useElite = el.ready;
    if (useElite){
      el.ready = false; el.charge = 0;
      if (slot === mySlot){ Snd.eliteReady(); say('👑 <b>精英出場</b>'); }
    }
    spawnPlayerSoldier(slot, key, useElite);
  }
}

/* ================= 中央召喚圈：企喺圈入面慢慢填滿 30 秒（期間冇死兵）→ 魔皇由天而降 60 秒（一局一次，房主權威） ================= */
function spawnDevilKing(slot){
  if (devilState.done || !cities[slot] || !cities[slot].alive) return false;
  const cx = 0, cz = 0;   /* 召喚圈永遠喺地圖正中央 */
  const g = createPlayerSquad(cx, cz, false, slot);
  const e = makeEntity('sword', slot, DEVIL_TROOPS, true, true, 2, true);
  e.group = g; e.offx = 0; e.offz = 0; e.x = cx; e.z = cz; e.gx = cx; e.gz = cz;
  e.mesh.position.set(cx, GROUND + DEVIL_FALL_H, cz);   /* 由天上降落 */
  g.entities.push(e); recomputeCounts(g);
  devilState.done = true; devilState.active = true; devilState.owner = slot;
  devilState.life = DEVIL_LIFE; devilState.eid = e.eid; devilState.holdT = DEVIL_HOLD_NEED;
  devilState.holder = slot; devilState.deathBase = factionDeaths[slot] || 0;
  devilFall = DEVIL_FALL_T;   /* 1.7 秒降落，期間唔出手 */
  ringFx(cx, cz, 0xb56bff, DEVIL_ZONE_R * 1.5, 0.9); ringFx(cx, cz, 0xff5b9e, 3.0, 0.6);
  sparkBurst(cx, 5.2, cz, 0xc77dff, 40);
  hitShake = 0.5;
  try { Snd.boom(); Snd.summonReady(); Snd.eliteReady(); } catch (err) {}
  say('👑 <b>魔皇降臨</b>！' + (slot === mySlot ? '你可以指揮 60 秒' : escNm(realName(slot)) + ' 指揮 60 秒'));
  if (netRole === 'host') broadcastEv({ k: 'fx', f: { kind: 'devilSpawn', x: cx, z: cz, slot: slot } });
  if (slot === mySlot) selectSquad(g.id);
  return true;
}
function expireDevil(){
  if (!devilState.active) return;
  let e = null;
  for (let i = 0; i < entities.length; i++) if (entities[i].eid === devilState.eid && entities[i].alive) e = entities[i];
  devilState.active = false; devilState.life = 0; devilState.eid = -1;
  if (e){ ringFx(e.x, e.z, 0xb56bff, 3.6, 0.6); killEntity(e, null); }
  say('👑 <b>魔皇時限到</b>');
}
function devilTick(dt){
  const d = devilState;
  if (d.active){
    if (devilFall > 0) return;   /* 降落中：壽命未開始倒數 */
    d.life -= dt;
    if (d.life <= 0){ expireDevil(); return; }
    return;
  }
  if (d.done) return;
  const occ = {};
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || e.faction < 0 || e.devil || !cities[e.faction] || !cities[e.faction].alive) continue;
    if (e.x * e.x + e.z * e.z <= DEVIL_ZONE_R * DEVIL_ZONE_R) occ[e.faction] = (occ[e.faction] || 0) + 1;
  }
  const keys = Object.keys(occ).map(Number);
  const sole = keys.length === 1 ? keys[0] : -1;
  if (sole < 0){
    /* 冇人／有兩國爭圈：唔再加，圈慢慢消退（唔會一嘢清空） */
    d.holder = -1;
    if (d.holdT > 0) d.holdT = Math.max(0, d.holdT - dt * 0.5);
    return;
  }
  const deathsNow = factionDeaths[sole] || 0;
  if (d.holder !== sole || deathsNow !== d.deathBase){
    /* 換咗國家或者期間死過兵：成個圈重新由 0 填過 */
    d.holder = sole; d.holdT = 0; d.deathBase = deathsNow;
  }
  d.holdT += dt;
  if (d.holdT >= DEVIL_HOLD_NEED) spawnDevilKing(sole);
}
function startDeathMatch(){
  if (deathMatch) return;
  deathMatch = true; timeLeft = 0;
  say('💀 <b>DEATH MATCH</b> · 唔再生兵 · 速度×2');
  alertMe('💀 DEATH MATCH · 唔再生兵 · 速度 ×2');
  syncDeathMatchUi();
}
function syncDeathMatchUi(){
  const te = $('timer'); if (te) te.classList.toggle('dm', deathMatch);
  const st = $('stage'); if (st) st.classList.toggle('dm-mode', deathMatch);
}
function update(dt, now){
  elapsed += dt;
  if (!deathMatch) timeLeft -= dt; else timeLeft = 0;

  syncNoAIHost();
  if (!deathMatch){
    for (let i = 0; i < cities.length; i++){
      const c = cities[i];
      if (c.owner < 0) continue;
      if (c.home && (!c.alive || isEmptyHomePlot(c))) continue;
      const k = c.rate;
      /* 生成節奏分段：頭 1 分鐘 2 秒一隻 → 中段 1.5 秒 → 最後 1 分鐘 1 秒 */
      const sm = elapsed < 60 ? 1 : elapsed < 120 ? 1.3333 : 2;
      c.pool.sword = (c.pool.sword || 0) + PROD.sword * k * dt * sm;
      c.pool.arch  = (c.pool.arch  || 0) + PROD.arch  * k * dt * sm;
      c.pool.pike  = (c.pool.pike  || 0) + PROD.pike  * k * dt * sm;
      /* 自動出兵：玩家主城儲夠 1 隻就自動喺城外生成（AI 由 aiStep 出兵） */
      if (c.home && c.alive && humanSlots[c.id] && !window.__noAutoSpawn) autoSpawnFromCity(c.id, c);
    }
    aiStep(dt);
  }
  if (DEMO) demoStep();
  updateEntities(dt);
  separateEntities();
  updateGroups(dt);
  updateArrows(dt);
  updateDevilBolts(dt);
  updateSparks(dt);
  updateFx(dt);
  updateSpellZones(dt);

  // 圍城：分批派守軍出戰；冇敵人時城防慢慢回血
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (c.home && !c.alive) continue;
    if (c.sallyCd > 0) c.sallyCd = Math.max(0, c.sallyCd - dt);
    const ownerC = c.owner;
    let siege = false;
    for (let k = 0; k < groups.length; k++){
      const g = groups[k];
      if (g.dead || g.kind !== 'march' || !g.arrived) continue;
      if (g.target.type !== 'city' || g.target.id !== c.id) continue;
      if (g.owner !== ownerC){ siege = true; break; }
    }
    if (siege || c.lastHit > 0){
      if (siege){
        c.lastHit = 4.5;
        if (c.sallyCd <= 0 && !hasDefend(c)) trySally(c);
      } else {
        c.lastHit = Math.max(0, c.lastHit - dt);
      }
    } else if (c.hp < c.maxHp){
      c.hp = Math.min(c.maxHp, c.hp + HP_REGEN * dt);
    }
  }

  resolveTarget();
  let incoming = false;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.kind !== 'march' || g.owner < 0 || g.owner === mySlot) continue;
    if (g.target.type !== 'city') continue;
    const tc = cities[g.target.id];
    if (tc && tc.owner === mySlot){ incoming = true; break; }
  }
  stage.classList.toggle('danger', incoming);

  if (tickerTimer > 0 && (tickerTimer -= dt) <= 0) tickerEl.classList.remove('show');
  if (alertTimer > 0 && (alertTimer -= dt) <= 0) alertEl.classList.remove('show');

  updateSkills(dt);
  hudAcc += dt;
  updateEvos(dt);
  updateTowers(dt);
  updateCoinsHost(dt);
  updateSuperUltHost(dt);
  updateWeirdHost(dt);
  devilTick(dt);
  if (hudAcc >= 0.3){ hudAcc = 0; if (aimSpell || aimTower || aimWall) updateAimPill(); }
  /* HUD DOM 更新交俾 loop 以 10Hz 節流，唔好每幀寫 DOM */

  // 剩一國 → 全局勝利結算（無論剩低嘅係邊個 slot，winner 由該 slot 決定，唔會亂判 everyone 輸）
  checkMyElimination();
  let aliveN = 0, last = -1;
  for (let i = 0; i < N; i++) if (cities[i].alive){ aliveN++; last = i; }
  if (aliveN === 1 && !over && (noAI() ? (humanAtStart > 1 || deaths.filter(Boolean).length > 0) : true)){
    endGame('last', last);
    return;
  }
  if (timeLeft <= 0 && !over && !deathMatch) startDeathMatch();
}

/* ================= 視覺 ================= */
let showOutlines = true;
function updateEntityVisuals(dt, now){
  /* 正常兵力保留描邊；超過 220 隻先自動收慳 draw call */
  {
    const want = entities.length < 220;
    if (want !== showOutlines){
      showOutlines = want;
      for (let k = 0; k < entities.length; k++){
        const ol = entities[k].mesh.userData.outline;
        if (ol) ol.visible = want;
      }
    }
  }
  for (let i = entities.length - 1; i >= 0; i--){
    const e = entities[i];
    if (e.voided){ scene.remove(e.mesh); entities.splice(i, 1); continue; }
    if (!e.alive){
      e.dieT += dt;
      const k = Math.min(1, e.dieT / 0.36);
      e.mesh.rotation.x = -1.7 * k;
      e.mesh.rotation.z = 0.3 * k;
      e.mesh.position.y = GROUND + 0.14 * Math.sin(k * Math.PI);
      e.mesh.scale.setScalar(Math.max(0.001, (1 - k * 0.9) * (e.mesh.userData.baseScale || US)));
      if (e.dieT >= 0.38){
        scene.remove(e.mesh);
        entities.splice(i, 1);
      }
      continue;
    }
    if (e.abducted || e.abductOn){ e.mesh.visible = false; continue; }
    if (!e.mesh.visible) e.mesh.visible = true;
    if (netRole === 'guest'){
      const k = 1 - Math.exp(-dt * 16);   /* 幀率無關嘅平滑，跟住 host 快照目標位 */
      e.x += (e.gx - e.x) * k; e.z += (e.gz - e.z) * k;
    }
    if (e.pop < 1) e.pop = Math.min(1, e.pop + dt * 2.4);
    if (e.hitT > 0) e.hitT = Math.max(0, e.hitT - dt);
    const t = now / 1000;
    const walk = Math.sin(t * 11 + e.ph);

    let dx = 0, dy = 0, dz = 0, sx = 1, sy = 1, roll = 0, pitch = 0;
    let yaw = e.face;

    if (e.pop < 1){
      // 部署：由高處旋轉跌落嚟，落地壓扁再彈返
      const p = e.pop;
      if (p < 0.55){
        const k = p / 0.55;
        dy = (1 - k * k) * 0.8;
        yaw = e.face + (1 - k) * 5.2;
      } else {
        const k = (p - 0.55) / 0.45;
        const sq = Math.sin(k * Math.PI);
        sy = 1 - 0.34 * sq;
        sx = 1 + 0.28 * sq;
      }
    } else {
      // 步行：彈跳 + 前傾 + 左右搖（保留體積）
      const hop = e.moving ? Math.abs(walk) * 0.095 : Math.sin(t * 3.2 + e.ph) * 0.014;
      dy = hop;
      pitch = e.moving ? 0.15 : 0;
      roll = e.moving ? walk * 0.17 : 0;
      const sq2 = e.moving ? (1 - 0.11 * Math.abs(walk)) : 1;
      sy = sq2; sx = 1 / Math.sqrt(sq2);
    }

    if ((e.spinT || 0) > 0){
      /* ★ 二級兵旋轉風車斬：自轉兩圈＋金光環 */
      e.spinT = Math.max(0, e.spinT - dt);
      const p = 1 - e.spinT / 0.58;
      yaw = e.face + p * Math.PI * 4;
      dy += 0.10 + Math.sin(p * Math.PI) * 0.12;
      roll = Math.sin(p * Math.PI * 4) * 0.22;
      sx *= 1 + 0.14 * Math.sin(p * Math.PI);
    } else if (e.atk > 0){
      /* 蓄力前搖（e.atk > 0.60）→ 出手命中 → 收勢；唔同兵種姿勢唔同 */
      const k = 1 - e.atk, wind = e.atk > ATK_HIT_AT;
      const sw = Math.sin(Math.min(1, Math.max(0, (k - 0.30) / 0.70)) * Math.PI);
      if (wind){
        const w = (e.atk - ATK_HIT_AT) / (1 - ATK_HIT_AT);
        dx -= Math.sin(e.face) * 0.24 * w;
        dz -= Math.cos(e.face) * 0.24 * w;
        yaw = e.face - 0.52 * w;
        pitch = -0.30 * w;
        sx *= 1 - 0.08 * w;
      } else {
        const lung = (e.tier === 2 ? 0.72 : e.type === 'pike' ? 0.62 : 0.50) * sw;
        dx += Math.sin(e.face) * lung;
        dz += Math.cos(e.face) * lung;
        dy += (e.tier === 2 ? 0.28 * (1 - sw) + 0.06 : 0.12 * sw);
        yaw = e.face + (e.type === 'sword' ? 1.35 : 0.45) * sw;
        pitch += (e.tier === 2 ? 0.72 : e.type === 'pike' ? 0.12 : 0.42) * sw;
        sx *= 1 + 0.24 * sw;
        sy *= 1 + 0.12 * sw;
      }
    }

    if (e.hitT > 0){
      const h = e.hitT / 0.20;
      sx *= 1 + 0.34 * h;
      sy *= 1 - 0.26 * h;
    }

    let shrS = 1;
    if ((e.shrinkT || 0) > 0 || e.shrinkOn){ shrS *= 0.64; if ((e.shrinkT || 0) > 0 || e.shrinkOn) dy += Math.abs(Math.sin(t * 9 + e.ph)) * 0.06; }
    if ((e.invisT || 0) > 0 || e.invisOn){ shrS *= 0.82; }
    if ((e.slipT || 0) > 0 || e.slipOn){ yaw += t * 14; roll += Math.sin(t * 12) * 0.35; }
    if ((e.stunT || 0) > 0 || e.stunOn){ roll += Math.sin(t * 16) * 0.3; }
    if (e.devil){
      if (devilFall > 0){
        const fk = devilFall / DEVIL_FALL_T;
        dy += fk * fk * DEVIL_FALL_H;
        yaw += (1 - fk) * 12;
      }
      dy += 0.14 + Math.sin(t * 2.6) * 0.08;
    }
    e.mesh.position.set(e.x + dx, GROUND + dy + (e.airY || (e.airOn ? 1.7 : 0)), e.z + dz);
    e.mesh.rotation.set(pitch, yaw, roll);
    const BS = (e.mesh.userData.baseScale || US) * shrS;
    e.mesh.scale.set(BS * sx, BS * sy, BS * sx);
  }
}

function project(x, y, z){
  const v = new THREE.Vector3(x, y, z).project(camera);
  return { x: (v.x * 0.5 + 0.5) * cw, y: (-v.y * 0.5 + 0.5) * ch };
}

/* ================= 行軍路線（每隻兵一條地面虛線帶：自己金黃、敵人淡色） ================= */
const pathMesh = new THREE.Mesh(
  new THREE.BufferGeometry(),
  new THREE.MeshBasicMaterial({ vertexColors: true, transparent: true, opacity: 0.9, side: THREE.DoubleSide, depthWrite: false })
);
pathMesh.frustumCulled = false; scene.add(pathMesh);
const pathCol = new THREE.Color();
const PATH_Y = 0.065, DASH = 0.30, GAP = 0.18;

/* 選中兵團圈 + 拉兵指令線／落點圈 */
const selRingGeo = new THREE.RingGeometry(0.92, 1.04, 44);
const selRingMat = new THREE.MeshBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.92, side: THREE.DoubleSide, depthWrite: false });
const selRings = [];
for (let i = 0; i < 24; i++){
  const r = new THREE.Mesh(selRingGeo, selRingMat);
  r.rotation.x = -Math.PI / 2; r.position.y = 0.075; r.visible = false; scene.add(r);
  selRings.push(r);
}
const selRing = selRings[0];

const cmdLine = new THREE.Mesh(
  new THREE.BufferGeometry(),
  new THREE.MeshBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.95, side: THREE.DoubleSide, depthWrite: false })
);
cmdLine.frustumCulled = false; cmdLine.visible = false; scene.add(cmdLine);

const cmdRing = new THREE.Mesh(
  new THREE.RingGeometry(0.78, 0.96, 36),
  new THREE.MeshBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.9, side: THREE.DoubleSide, depthWrite: false })
);
cmdRing.rotation.x = -Math.PI / 2; cmdRing.position.y = 0.082; cmdRing.visible = false; scene.add(cmdRing);

const rallyRing = new THREE.Mesh(
  new THREE.RingGeometry(1.55, 1.68, 40),
  new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.35, side: THREE.DoubleSide, depthWrite: false })
);
rallyRing.rotation.x = -Math.PI / 2; rallyRing.position.y = 0.042; scene.add(rallyRing);
function addRibbon(P, C, x0, z0, x1, z1, w0, w1, c0, c1, y){
  const yy = y === undefined ? PATH_Y : y;
  const dx = x1 - x0, dz = z1 - z0, len = Math.hypot(dx, dz) || 1;
  const nx = -dz / len, nz = dx / len;
  const ax = x0 + nx * w0, az = z0 + nz * w0;
  const bx = x0 - nx * w0, bz = z0 - nz * w0;
  const cx = x1 - nx * w1, cz = z1 - nz * w1;
  const dx2 = x1 + nx * w1, dz2 = z1 + nz * w1;
  P.push(ax, yy, az, bx, yy, bz, cx, yy, cz,
         ax, yy, az, cx, yy, cz, dx2, yy, dz2);
  C.push(c0.r, c0.g, c0.b, c0.r, c0.g, c0.b, c1.r, c1.g, c1.b,
         c0.r, c0.g, c0.b, c1.r, c1.g, c1.b, c1.r, c1.g, c1.b);
}
let pathLast = 0, pathBusy = false;
function updatePaths(now){
  /* 行軍虛線只係視覺提示：最多 12Hz 重建 + 全局 dash 上限，兵多都唔會拖慢幀率 */
  if (pathBusy || now - pathLast < 85) return;
  pathLast = now;
  pathBusy = true;
  const P = [], C = [];
  let dashes = 0;
  const DASH_CAP = entities.length > 240 ? 110 : 220;
  const heavy = entities.length > 240;
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive) continue;
    const g = e.group;
    if (!g || g.dead || (g.kind !== 'march' && g.kind !== 'player')) continue;
    let tx, tz;
    if (e.target && e.target.alive){ tx = e.target.x; tz = e.target.z; }
    else if (g.kind === 'player'){
      if (g.order.type === 'attack' && g.target){
        const pt = targetPoint(g.target); if (!pt) continue;
        tx = pt.x; tz = pt.z;
      } else if (g.orderPoint && !g.arrived){ tx = g.orderPoint.x + e.offx; tz = g.orderPoint.z + e.offz; }
      else continue;
    } else if (g.target.type === 'city'){
      const tc = cities[g.target.id]; if (!tc) continue;
      tx = tc.x; tz = tc.z;
    } else {
      const tg = findGroup(g.target.id); if (!tg) continue;
      tx = tg.x; tz = tg.z;
    }
    const total = Math.hypot(tx - e.x, tz - e.z);
    if (total < 0.55) continue;
    const isMe = e.faction === mySlot;
    if (heavy && !isMe) continue;              /* 大軍時只畫自己嘅行軍線 */
    pathCol.setHex(isMe ? (e.elite ? 0xffffff : 0xfff2b8) : (HEX[e.faction] !== undefined ? HEX[e.faction] : GRAY));
    const c0 = isMe ? { r: 1, g: 1, b: 1 } : { r: pathCol.r, g: pathCol.g, b: pathCol.b };
    const c1 = isMe ? { r: 1, g: 0.82, b: 0.3 } : { r: pathCol.r * 0.22, g: pathCol.g * 0.22, b: pathCol.b * 0.22 };
    const ink = { r: 0.13, g: 0.09, b: 0.07 };
    const w0 = isMe ? 0.042 : 0.024, w1 = isMe ? 0.020 : 0.010;
    const ux = (tx - e.x) / total, uz = (tz - e.z) / total;
    for (let s = 0; s < Math.min(total - 0.25, 5.5) && dashes < DASH_CAP; s += DASH + GAP){
      const s1 = Math.min(s + DASH, Math.min(total - 0.2, 5.7));
      if (s1 <= s) break;
      dashes++;
      const k0 = s / total, k1 = s1 / total;
      const wa0 = w0 * (1 - k0) + w1 * k0, wa1 = w0 * (1 - k1) + w1 * k1;
      const x0 = e.x + ux * s, z0 = e.z + uz * s, x1 = e.x + ux * s1, z1 = e.z + uz * s1;
      if (isMe) addRibbon(P, C, x0, z0, x1, z1, wa0 + 0.016, wa1 + 0.010, ink, ink, PATH_Y - 0.006);
      addRibbon(P, C, x0, z0, x1, z1, wa0, wa1, c0, c1);
    }
  }
  pathMesh.geometry.setAttribute('position', new THREE.Float32BufferAttribute(P, 3));
  pathMesh.geometry.setAttribute('color', new THREE.Float32BufferAttribute(C, 3));
  pathBusy = false;
}

/* 近戰斬擊弧光（每次揮擊畫一道白金色光弧，令打架一眼睇到） */
const slashGeo = new THREE.RingGeometry(0.20, 0.40, 16, 1, -1.0, 2.0);
const slashMats = [0xffffff, 0xffe066, 0xff9f43].map(function(c){
  return new THREE.MeshBasicMaterial({ color: c, transparent: true, opacity: 0.9, side: THREE.DoubleSide, depthWrite: false });
});
const slashPool = [];
function getSlash(i){
  if (!slashPool[i]){
    const m = new THREE.Mesh(slashGeo, slashMats[i % slashMats.length]);
    m.rotation.order = 'YXZ';
    m.visible = false; scene.add(m);
    slashPool[i] = m;
  }
  return slashPool[i];
}
function updateSlashes(){
  let n = 0;
  for (let i = 0; i < entities.length && n < 24; i++){
    const e = entities[i];
    if (!e.alive || e.atk > 0.60 || e.atk < 0.22 || T[e.type].ranged || (e.spinT || 0) > 0) continue;
    const s = getSlash(n++);
    s.visible = true;
    const k = (1 - e.atk) / 0.78;
    s.position.set(e.x + Math.sin(e.face) * 0.34, 0.62 + e.atk * 0.08, e.z + Math.cos(e.face) * 0.34);
    s.rotation.set(-Math.PI / 2, e.face - Math.PI / 2, 0);
    s.scale.setScalar(US * ((e.tier || 0) >= 2 ? 1.55 : 1.0) * (0.90 + Math.sin(Math.min(1, k) * Math.PI) * 0.75));
    s.material.opacity = 0.45 + e.atk * 0.55;
  }
  for (let i = n; i < slashPool.length; i++) slashPool[i].visible = false;
}

/* ================= 攻擊範圍圈：選中兵團每隻兵腳下顯示射程 ================= */
const rangePool = [];
const gRangeRing = new THREE.RingGeometry(0.93, 1.0, 44);
function getRangeRing(i){
  while (rangePool.length <= i){
    const m = new THREE.Mesh(gRangeRing, new THREE.MeshBasicMaterial({
      color: 0xffffff, transparent: true, opacity: 0.30, depthWrite: false, side: THREE.DoubleSide
    }));
    m.rotation.x = -Math.PI / 2;
    m.position.y = 0.045;
    m.visible = false;
    scene.add(m);
    rangePool.push(m);
  }
  return rangePool[i];
}
function updateRangeRings(){
  /* 每隻兵頭上嘅圓圈遮住小兵，全部移除 */
  for (let i = 0; i < rangePool.length; i++) rangePool[i].visible = false;
}

function updateDevilSky(dt){
  const want = (devilState.active && phase === 'play' && !over) ? 1 : 0;
  skyDark += (want - skyDark) * Math.min(1, dt * (want ? 1.7 : 1.4));
  if (skyDark < 0.004) skyDark = 0;
  if (skyDark > 1) skyDark = 1;
  const ov = $('demonSky');
  if (ov) ov.style.opacity = (skyDark * 0.62).toFixed(3);
  if (skyDark > 0){
    skyApplied = true;
    scene.background.copy(SKY_DAY_C).lerp(SKY_DARK_C, skyDark * 0.34);
    scene.fog.color.copy(scene.background);
    scene.fog.near = 170 - 18 * skyDark;
    scene.fog.far = 320 - 25 * skyDark;
    hemiLight.intensity = 0.82 - 0.20 * skyDark;
    sun.intensity = 0.52 - 0.12 * skyDark;
  } else if (skyApplied){
    skyApplied = false;
    scene.background.copy(SKY_DAY_C); scene.fog.color.copy(SKY_DAY_C);
    scene.fog.near = 170; scene.fog.far = 320;
    hemiLight.intensity = 0.82; sun.intensity = 0.52;
  }
}
function updateVisuals(dt, now){
  syncDeadView();
  if (devilFall > 0) devilFall = Math.max(0, devilFall - dt);
  updateDevilSky(dt);
  updateBuildHomeRing();
  if (netRole !== 'offline') syncEmptyHomeVisuals();
  updateTowerVisuals(dt);
  updateCoinVisuals(dt, now);
  updateWeirdVisuals(dt, now);
  updateEntityVisuals(dt, now);
  updateSpellFx(dt);
  updateSlashes();
  updateRangeRings();
  updatePaths(now);

  /* guest 兵團座標平滑跟住 host 快照目標，避免 10Hz 一格一格咁跳 */
  const gk = netRole === 'guest' ? (1 - Math.exp(-dt * 16)) : 1;
  if (netRole === 'guest'){
    for (let i = 0; i < groups.length; i++){
      const g = groups[i];
      if (g.gx !== undefined){ g.x += (g.gx - g.x) * gk; g.z += (g.gz - g.z) * gk; }
    }
  }

  let selG = null;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if ((g.kind !== 'march' && g.kind !== 'player') || !g.labelEl) continue;
    const isSel = g.sel === mySlot;
    if (g.kind === 'player' && isSel) selG = g;
    const tot = Math.round(totalCounts(g.counts));
    const show = false;   /* 兵團頭上數字遮畫面，全部唔再顯示 */
    if (show !== g.lastVis || (g.lastSel !== undefined && g.lastSel !== isSel)){
      g.labelEl.style.display = show ? '' : 'none';
      g.labelEl.className = 'alabel' + (isSel ? ' sel' : '');
      g.labelEl.style.borderColor = isSel ? '#ffe066' : CSS[g.owner];
      g.lastVis = show; g.lastSel = isSel;
    }
    if (!show) continue;
    const icon = g.kind === 'player' ? ((FORMS.find(function(x){ return x.id === g.form; }) || FORMS[0]).icon + ' ') : (T[g.single || 'sword'].short + ' ');
    const txt = icon + tot;
    if (txt !== g.lastLabel){ g.labelEl.textContent = txt; g.lastLabel = txt; }
    const p = project(g.x, 1.2, g.z);
    g.labelEl.style.transform = 'translate(-50%,-50%) translate(' + p.x.toFixed(1) + 'px,' + p.y.toFixed(1) + 'px)';
  }

  let selN = 0;
  for (let gi = 0; gi < groups.length; gi++){
    const g = groups[gi];
    if (g.dead || g.kind !== 'player' || g.sel !== mySlot) continue;
    if (selN >= selRings.length) break;
    let rad = 0.9;
    for (let i = 0; i < g.entities.length; i++){
      const e = g.entities[i];
      if (e.alive) rad = Math.max(rad, Math.hypot(e.x - g.x, e.z - g.z) + 0.42);
    }
    const pulse = 1 + Math.sin(now / 190 + selN * 0.7) * 0.035;
    const r = selRings[selN++];
    r.visible = true;
    r.position.set(g.x, 0.075, g.z);
    r.scale.set(rad * pulse, rad * pulse, 1);
  }
  for (let i = selN; i < selRings.length; i++) selRings[i].visible = false;

  if (cmdDrag && cmdDrag.pt){
    const sx = cmdDrag.wx, sz = cmdDrag.wz, ex = cmdDrag.pt.x, ez = cmdDrag.pt.z;
    const P = [], C = [];
    const attack = !!snapOrderTarget(ex, ez);
    const col = attack ? { r: 1, g: 0.36, b: 0.36 } : { r: 1, g: 0.92, b: 0.45 };
    const ink = { r: 0.12, g: 0.09, b: 0.07 };
    addRibbon(P, C, sx, sz, ex, ez, 0.085, 0.085, ink, ink, 0.076);
    addRibbon(P, C, sx, sz, ex, ez, 0.055, 0.055, col, col, 0.082);
    cmdLine.geometry.setAttribute('position', new THREE.Float32BufferAttribute(P, 3));
    cmdLine.geometry.setAttribute('color', new THREE.Float32BufferAttribute(C, 3));
    cmdLine.material.vertexColors = true;
    cmdLine.material.color.setHex(0xffffff);
    cmdLine.visible = true;
    cmdRing.visible = true;
    cmdRing.position.set(ex, 0.084, ez);
    cmdRing.material.color.setHex(attack ? 0xff5b6e : 0xffe066);
    const s = 1 + Math.sin(now / 130) * 0.08;
    cmdRing.scale.set(s, s, 1);
  } else {
    cmdLine.visible = false; cmdRing.visible = false;
  }

  const tgt = resolveTarget();
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (isEmptyHomePlot(c)){ if (c.labelEl.style.display !== 'none') c.labelEl.style.display = 'none'; continue; }
    else if (c.labelEl.style.display === 'none') c.labelEl.style.display = '';
    const p = project(c.x, c.home ? 2.85 : 2.25, c.z);
    c.labelEl.style.transform = 'translate(-50%,-50%) translate(' + p.x.toFixed(1) + 'px,' + p.y.toFixed(1) + 'px)';
    const dead = c.home && !c.alive;
    const owner = c.owner;
    const num = dead ? '☠' : String(Math.floor(poolTotal(c.pool)));
    if (num !== c.lastNum){ c.tnum.textContent = num; c.lastNum = num; }
    let nm;
    if (dead) nm = (c.home ? realName(c.id) : c.name) + ' 已滅';
    else if (c.home) nm = (owner === mySlot && humanSlots[mySlot]) ? '你' : realName(owner);
    else nm = owner === -1 ? (N === 10 ? '中立' : '中立城') : '★ ' + (owner === mySlot && humanSlots[mySlot] ? '你' : realName(owner));
    if (nm !== c.lastName){ c.tname.textContent = nm; c.lastName = nm; }
    const isTgt = tgt && tgt.type === 'city' && tgt.id === c.id;
    const cls = 'clabel' + (dead ? ' dead' : '') + (owner === mySlot ? ' me' : '') + (isTgt ? ' tgt' : '');
    if (cls !== c.lastCls){ c.labelEl.className = cls; c.lastCls = cls; }

    if (dead){
      if (c.hpBox.style.display !== 'none') c.hpBox.style.display = 'none';
    } else {
      if (c.hpBox.style.display === 'none') c.hpBox.style.display = '';
      const frac = Math.max(0, Math.min(1, c.hp / c.maxHp));
      const w = Math.round(frac * 100) + '%';
      if (c.hpW !== w){ c.hpBar.style.width = w; c.hpW = w; }
      const hc = frac > 0.5 ? '#5ee08a' : (frac > 0.25 ? '#ffd166' : '#ff6b6b');
      if (c.hpCol !== hc){ c.hpBar.style.background = hc; c.hpCol = hc; }
    }

    const inc = groups.some(function(g){
      return g.kind === 'march' && g.target.type === 'city' && g.target.id === c.id && g.owner !== owner;
    });
    c.ring.visible = inc;
    if (inc){
      c.ring.material.color.setHex(owner === mySlot ? 0xff4d5e : 0xffffff);
      c.ring.material.opacity = 0.45 + 0.35 * Math.abs(Math.sin(now / 180));
    }
    // 佔領／攻陷時塔樓彈一下
    if (c.popT > 0){
      c.popT = Math.max(0, c.popT - dt * 2.2);
      const s = 1 + Math.sin(c.popT * Math.PI) * 0.16;
      if (dead) c.tower.scale.set(s, 0.5 * s, s);
      else c.tower.scale.set(s, s, s);
    }
  }

  if (tgt){
    targetRing.visible = true;
    if (tgt.type === 'city'){
      const c = cities[tgt.id];
      targetRing.position.set(c.x, 0.04, c.z);
      targetRing.scale.set(1, 1, 1);
    } else {
      const g = findGroup(tgt.id);
      if (g){ targetRing.position.set(g.x, 0.04, g.z); targetRing.scale.set(0.55, 0.55, 1); }
    }
    targetRing.material.opacity = 0.55 + 0.35 * Math.abs(Math.sin(now / 200));
  } else targetRing.visible = false;

  const rp0 = rallyOf(mySlot);
  rallyRing.visible = phase === 'play' && cities[mySlot] && cities[mySlot].alive;
  rallyRing.position.set(rp0.x, 0.042, rp0.z);
  rallyRing.material.opacity = 0.22 + 0.12 * Math.abs(Math.sin(now / 420));

  const me = cities[mySlot];
  if (me && me.alive){
    playerRing.visible = true;
    playerRing.position.set(me.x, 0.04, me.z);
    const s = 1 + Math.sin(now / 320) * 0.045;
    playerRing.scale.set(s, s, 1);
    playerRing.material.opacity = 0.5 + Math.sin(now / 320) * 0.18;
  } else playerRing.visible = false;

  updateCloudsOrbit(dt);
  if (typeof waterTex !== 'undefined'){ waterTex.offset.x = (now * 0.000012) % 1; waterTex.offset.y = (now * 0.000008) % 1; }
  if (typeof foamRing !== 'undefined') foamRing.material.opacity = 0.62 + 0.2 * Math.sin(now / 480);
}

/* ================= 火花 / 彈字 ================= */
const sparkGeo = new THREE.SphereGeometry(0.055, 5, 4);
const sparkMatY = new THREE.MeshBasicMaterial({ color: 0xffe066 });
const sparkMatW = new THREE.MeshBasicMaterial({ color: 0xffffff });
const sparkMatO = new THREE.MeshBasicMaterial({ color: 0xff8f6b });
function spark(x, y, z, hex){
  if (sparks.length > 72) return;
  const m = new THREE.Mesh(sparkGeo, hex === 0xffffff ? sparkMatW : (hex === 0xff8f6b ? sparkMatO : sparkMatY));
  m.position.set(x, y, z);
  m.scale.setScalar(1.4);
  scene.add(m);
  sparks.push({ m: m, vx: (Math.random() - 0.5) * 3.2, vy: 1.8 + Math.random() * 2.2, vz: (Math.random() - 0.5) * 3.2, life: 0.46 });
}
function sparkBurst(x, y, z, hex, n){
  for (let i = 0; i < (n || 4); i++){
    spark(x + (Math.random() - 0.5) * 0.18, y + (Math.random() - 0.5) * 0.16, z + (Math.random() - 0.5) * 0.18, hex);
  }
}
let popCount = 0;
function dmgPop(x, z, dmg, color){
  if (popCount > 14 || dmg < 0.3) return;
  const p = project(x, 1.0, z);
  const el = document.createElement('div');
  el.className = 'pop';
  el.textContent = '-' + Math.max(1, Math.round(dmg));
  el.style.color = color || '#ffe066';
  el.style.fontSize = '14px';
  el.style.left = p.x + 'px';
  el.style.top = p.y + 'px';
  labelsEl.appendChild(el);
  popCount++;
  setTimeout(function(){ if (el.parentNode) el.parentNode.removeChild(el); popCount--; }, 700);
}
function updateSparks(dt){
  for (let i = sparks.length - 1; i >= 0; i--){
    const s = sparks[i];
    s.life -= dt;
    if (s.life <= 0){ scene.remove(s.m); sparks.splice(i, 1); continue; }
    s.vy -= 7 * dt;
    s.m.position.x += s.vx * dt;
    s.m.position.y += s.vy * dt;
    s.m.position.z += s.vz * dt;
    s.m.scale.setScalar(Math.max(0.05, s.life / 0.42));
  }
}
function popAtIdx(idx, text, color){
  const c = cities[idx];
  if (!c) return;
  const p = project(c.x, 2.85, c.z);
  const el = document.createElement('div');
  el.className = 'pop';
  el.textContent = text;
  el.style.color = color || '#fff';
  el.style.left = p.x + 'px';
  el.style.top = p.y + 'px';
  labelsEl.appendChild(el);
  setTimeout(function(){ if (el.parentNode) el.parentNode.removeChild(el); }, 900);
}

/* ================= 環形特效 ================= */
const fxRings = [];
const fxGeo = new THREE.RingGeometry(0.42, 0.52, 24);
function ringFx(x, z, hex, size, life){
  if (fxRings.length > 14) return;
  const m = new THREE.Mesh(fxRingGeoCopy(), new THREE.MeshBasicMaterial({ color: hex, transparent: true, opacity: 0.85, side: THREE.DoubleSide, depthWrite: false }));
  m.rotation.x = -Math.PI / 2;
  m.position.set(x, GROUND + 0.035, z);
  m.scale.setScalar(0.4);
  scene.add(m);
  fxRings.push({ m: m, t: 0, life: life || 0.45, size: size || 1.6 });
}
function fxRingGeoCopy(){ return fxGeo; }
function updateFx(dt){
  for (let i = fxRings.length - 1; i >= 0; i--){
    const r = fxRings[i];
    r.t += dt;
    const k = Math.min(1, r.t / r.life);
    r.m.scale.setScalar(0.4 + k * r.size);
    r.m.material.opacity = (1 - k) * 0.8;
    if (k >= 1){
      scene.remove(r.m);
      r.m.material.dispose();
      fxRings.splice(i, 1);
    }
  }
}

/* ================= HUD ================= */
function resize(){
  const r = stage.getBoundingClientRect();
  if (!r.width) return;
  cw = r.width; ch = r.height;
  renderer.setSize(cw, ch, false);
  camera.aspect = cw / ch;
  camera.updateProjectionMatrix();
  applyCamera();
}
window.addEventListener('resize', resize);

const SAY_KEEP = /陣亡|出局|離線|滅|佔領|攻陷|DEATH MATCH|魔鬼大王|魔皇|召喚圈|超級大招|大招就緒|升級|上限|斷線|新版本|冠軍|唔可以指揮|已滿級|只可以起|太近|超出地圖|唔起得|離城堡/i;
let lastSayAt = 0;
function say(msg){
  const plain = String(msg || '').replace(/<[^>]*>/g, '').trim();
  if (!plain || !SAY_KEEP.test(plain)) return;   /* 只留最重要提示，唔好洗版遮住畫面 */
  const nw = performance.now();
  if (nw - lastSayAt < 1000) return;
  lastSayAt = nw;
  tickerEl.innerHTML = msg;
  tickerEl.classList.remove('show');
  void tickerEl.offsetWidth;
  tickerEl.classList.add('show');
  tickerTimer = 2.0;
}
function alertMe(msg){
  const nw = performance.now();
  if (nw - (alertMe._last || 0) < 7000) return;
  alertMe._last = nw;
  alertEl.textContent = msg;
  alertEl.classList.add('show');
  alertTimer = 1.6;
}
function myType(k){
  let s = 0;
  const list = ownerCities(mySlot);
  for (let i = 0; i < list.length; i++) s += (list[i].pool[k] || 0);
  return s;
}
function myRate(){
  let r = 0;
  const list = ownerCities(mySlot);
  for (let i = 0; i < list.length; i++) r += list[i].rate;
  return r;
}
/* ================= 防衛箭塔（建築） ================= */
/* ================= 防衛箭塔＋城牆（建築） ================= */
const TOWER_COST = 20, TOWER_MAX = 4;
const TOWER_HOME_RANGE = 8.5;      /* 只可起喺自己城堡呢個半徑內 */
const TOWER_LV = [
  { hp: 135, dmg: 14, range: 5.2, rof: 0.65, cost: 0 },
  { hp: 215, dmg: 23, range: 6.0, rof: 0.55, cost: 25 },
  { hp: 320, dmg: 34, range: 6.8, rof: 0.45, cost: 45 }
];
const WALL_COST = 8, WALL_MAX = 12, WALL_HP = 95;
let towers = [], walls = [], nextTowerId = 1, nextWallId = 1, aimTower = false, aimWall = false, selTowerId = null;

function countTowersOf(owner){ let n = 0; for (let i = 0; i < towers.length; i++) if (towers[i].owner === owner) n++; return n; }
function countWallsOf(owner){ let n = 0; for (let i = 0; i < walls.length; i++) if (walls[i].owner === owner) n++; return n; }
function toastSlot(slot, msg, isDeny){
  if (slot === mySlot){ if (isDeny) Snd.deny(); say(msg); }
  else if (netRole === 'host') broadcastEv({ k: 'toast', slot: slot, msg: msg, deny: !!isDeny });
}
function setAimTower(on){
  aimTower = !!on;
  if (aimTower){ aimWall = false; $('skWall').classList.remove('on'); aimSpell = null; magicMenu.classList.add('hide'); }
  const b = $('skTower'); if (b) b.classList.toggle('on', aimTower);
  updateAimPill();
}
function setAimWall(on){
  aimWall = !!on;
  if (aimWall){ aimTower = false; $('skTower').classList.remove('on'); aimSpell = null; magicMenu.classList.add('hide'); }
  else { wallDrag = null; if (typeof hideWallPreview === 'function') hideWallPreview(); }
  const b = $('skWall'); if (b) b.classList.toggle('on', aimWall);
  updateAimPill();
}
function myHomeCastles(slot){
  const out = [];
  for (let i = 0; i < cities.length; i++) if (cities[i] && cities[i].home && cities[i].alive && cities[i].owner === slot) out.push(cities[i]);
  return out;
}
function distToMyHome(slot, x, z){
  const list = myHomeCastles(slot);
  let best = Infinity;
  for (let i = 0; i < list.length; i++) best = Math.min(best, Math.hypot(x - list[i].x, z - list[i].z));
  return best;
}
function towerPlacementError(slot, x, z){
  if (Math.hypot(x, z) > R + 1.0) return '🗼 超出地圖範圍，請放喺戰場入面';
  if (distToMyHome(slot, x, z) > TOWER_HOME_RANGE) return '🗼 箭塔只可以起喺自己城堡周圍 ' + TOWER_HOME_RANGE + ' 米內';
  if (countTowersOf(slot) >= TOWER_MAX) return '🗼 每人最多起 ' + TOWER_MAX + ' 座箭塔（已滿）';
  for (let i = 0; i < towers.length; i++) if (Math.hypot(x - towers[i].x, z - towers[i].z) < 2.4) return '🗼 同其他箭塔太近，請隔遠少少';
  for (let i = 0; i < walls.length; i++) if (Math.hypot(x - walls[i].x, z - walls[i].z) < 1.5) return '🧱 離城牆太近';
  for (let i = 0; i < cities.length; i++) if (!isEmptyHomePlot(cities[i]) && (cities[i].home || cities[i].alive)) if (Math.hypot(x - cities[i].x, z - cities[i].z) < (cities[i].home ? 3.6 : 2.9)) return '🗼 離城堡太近，請放喺城堡外圍空地';
  return '';
}
function wallPlacementError(slot, x, z){
  if (Math.hypot(x, z) > R + 1.0) return '🧱 超出地圖範圍';
  if (distToMyHome(slot, x, z) > TOWER_HOME_RANGE) return '🧱 城牆只可以起喺自己城堡周圍 ' + TOWER_HOME_RANGE + ' 米內';
  if (countWallsOf(slot) >= WALL_MAX) return '🧱 每人最多起 ' + WALL_MAX + ' 段城牆（已滿）';
  for (let i = 0; i < walls.length; i++) if (Math.hypot(x - walls[i].x, z - walls[i].z) < 1.72) return '🧱 同其他城牆太近';
  for (let i = 0; i < towers.length; i++) if (Math.hypot(x - towers[i].x, z - towers[i].z) < 1.55) return '🧱 離箭塔太近';
  for (let i = 0; i < cities.length; i++) if (!isEmptyHomePlot(cities[i]) && (cities[i].home || cities[i].alive)) if (Math.hypot(x - cities[i].x, z - cities[i].z) < (cities[i].home ? 3.6 : 2.85)) return '🧱 離城堡太近';
  for (let i = 0; i < entities.length; i++){ const e = entities[i]; if (e.alive && Math.hypot(x - e.x, z - e.z) < 0.85) return '🧱 有士兵企喺度，唔起得'; }
  return '';
}
function tryBuildTowerAt(x, z){
  if (phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive){ Snd.deny(); setAimTower(false); say('🏰 要開戰中且主城存活先可以建塔'); return; }
  const near = pickTowerAt(x, z, mySlot);
  if (near){ setAimTower(false); openTowerPanel(near); return; }   /* 撳自己既有塔 = 升級面板 */
  if (goldOf(mySlot) < TOWER_COST){ Snd.deny(); say('💰 金幣不足：建箭塔要 ' + TOWER_COST + '💰'); return; }
  const err = towerPlacementError(mySlot, x, z);
  if (err){ Snd.deny(); say(err); return; }
  setAimTower(false);
  netCmd({ c: 'buildTower', x: x, z: z });
}
function tryBuildWallAt(x, z){
  if (phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive){ Snd.deny(); setAimWall(false); say('🏰 要開戰中且主城存活先可以建城牆'); return; }
  if (goldOf(mySlot) < WALL_COST){ Snd.deny(); say('💰 城牆要 ' + WALL_COST + '💰'); return; }
  const err = wallPlacementError(mySlot, x, z);
  if (err){ Snd.deny(); say(err); return; }
  setAimWall(false);
  netCmd({ c: 'buildWall', x: x, z: z });
}
/* 城牆拉動預覽：按住起點、拖去終點決定城牆方向，放開先起 */
const wallPreview = new THREE.Group();
const wpMat = new THREE.MeshBasicMaterial({ color: 0x5ef28a, transparent: true, opacity: 0.55, depthWrite: false, side: THREE.DoubleSide });
const wpBody = new THREE.Mesh(new THREE.BoxGeometry(1.76, 0.78, 0.44), wpMat); wpBody.position.y = 0.54; wallPreview.add(wpBody);
const wpBase = new THREE.Mesh(new THREE.BoxGeometry(1.76, 0.22, 0.68), wpMat); wpBase.position.y = 0.05; wallPreview.add(wpBase);
wallPreview.visible = false; scene.add(wallPreview);
const wpLine = new THREE.Line(new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]),
  new THREE.LineBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.9 }));
wpLine.visible = false; scene.add(wpLine);
function hideWallPreview(){ wallPreview.visible = false; wpLine.visible = false; }
function updateWallPreview(x1, z1, x2, z2){
  const dx = x2 - x1, dz = z2 - z1, len = Math.hypot(dx, dz);
  if (len < 0.15){ hideWallPreview(); return; }
  const cx = (x1 + x2) / 2, cz = (z1 + z2) / 2;
  wallPreview.position.set(cx, GROUND, cz);
  wallPreview.rotation.y = -Math.atan2(dz, dx);
  const pos = wpLine.geometry.attributes.position;
  pos.setXYZ(0, x1, GROUND + 0.14, z1); pos.setXYZ(1, x2, GROUND + 0.14, z2); pos.needsUpdate = true;
  const err = wallPlacementError(mySlot, cx, cz);
  wpMat.color.setHex(err ? 0xff5a5a : 0x5ef28a);
  wallPreview.visible = true; wpLine.visible = true;
}
function tryBuildWallDrag(x1, z1, x2, z2){
  hideWallPreview();
  if (phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive){ Snd.deny(); setAimWall(false); say('🏰 要開戰中且主城存活先可以建城牆'); return; }
  const dx = x2 - x1, dz = z2 - z1, len = Math.hypot(dx, dz);
  if (len < 0.6){ say('🧱 按住拖出方向'); return; }
  if (goldOf(mySlot) < WALL_COST){ Snd.deny(); say('💰 城牆要 ' + WALL_COST + '💰'); return; }
  const cx = (x1 + x2) / 2, cz = (z1 + z2) / 2;
  const err = wallPlacementError(mySlot, cx, cz);
  if (err){ Snd.deny(); say(err); return; }
  setAimWall(false);
  netCmd({ c: 'buildWall', x: cx, z: cz, rot: -Math.atan2(dz, dx) });
}
function pickTowerAt(x, z, owner){
  let best = null, bd = 1.35;
  for (let i = 0; i < towers.length; i++){
    if (owner !== undefined && towers[i].owner !== owner) continue;
    const d = Math.hypot(x - towers[i].x, z - towers[i].z);
    if (d < bd){ bd = d; best = towers[i]; }
  }
  return best;
}
/* 坐實地上嘅石造箭塔：沉入地面嘅八角地基 + 接觸陰影 + 扶壁 + 城垛 + 陣營旗 + 等級裝飾 */
function makeTowerMesh(t){
  const lv = t.lv || 1, st = TOWER_LV[lv - 1];
  const g = new THREE.Group();
  g.position.set(t.x, GROUND, t.z);
  const col = HEX[t.owner] || 0xffd166;
  const stone = new THREE.MeshLambertMaterial({ color: 0xd9dde4, flatShading: true });
  const stoneDark = new THREE.MeshLambertMaterial({ color: 0x8792a4, flatShading: true });
  const stoneWarm = new THREE.MeshLambertMaterial({ color: 0xbab2a1, flatShading: true });
  const roofM = new THREE.MeshLambertMaterial({ color: col, flatShading: true });
  const goldM = new THREE.MeshLambertMaterial({ color: 0xffd24a, flatShading: true });
  const shadowM = new THREE.MeshBasicMaterial({ color: 0x0e1e16, transparent: true, opacity: 0.34, depthWrite: false });
  function part(geo, mat, x, y, z){ const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); g.add(m); return m; }
  /* 地面接觸陰影（略低於 GROUND，紧贴 arena） */
  const sh = part(new THREE.CircleGeometry(1.62, 28), shadowM, 0, -0.012, 0); sh.rotation.x = -Math.PI / 2;
  /* 沉入地面嘅地基：底部 -0.06 确保唔會浮空 */
  const base = part(new THREE.CylinderGeometry(1.10, 1.30, 0.30, 8), stoneDark, 0, 0.09, 0); base.rotation.y = Math.PI / 8;
  part(new THREE.CylinderGeometry(0.98, 1.06, 0.14, 8), stoneWarm, 0, 0.28, 0);
  /* 四向斜撐扶壁，由地基接去塔身 */
  for (let i = 0; i < 4; i++){
    const a = i * Math.PI / 2 + Math.PI / 4;
    const b = part(new THREE.BoxGeometry(0.22, 0.66, 0.44), stoneWarm, Math.cos(a) * 0.72, 0.46, Math.sin(a) * 0.72);
    b.rotation.y = -a; b.rotation.z = 0.18;
  }
  /* 主塔身 + 石腰帶 */
  const bodyH = 1.22 + (lv - 1) * 0.22;
  part(new THREE.BoxGeometry(1.08, bodyH, 1.08), stone, 0, 0.34 + bodyH / 2, 0);
  part(new THREE.BoxGeometry(1.18, 0.14, 1.18), stoneDark, 0, 0.66, 0);
  /* 窗洞 + 陣營盾牌 */
  part(new THREE.BoxGeometry(0.22, 0.30, 0.04), stoneDark, 0, 1.12, 0.55);
  part(new THREE.BoxGeometry(0.30, 0.34, 0.06), roofM, 0, 0.56, 0.56);
  /* 城垛平台 */
  const py = 0.34 + bodyH;
  part(new THREE.BoxGeometry(1.40, 0.22, 1.40), stoneDark, 0, py + 0.11, 0);
  for (let i = 0; i < 4; i++){
    const a = i * Math.PI / 2;
    const mx = Math.cos(a) * 0.59, mz = Math.sin(a) * 0.59;
    part(new THREE.BoxGeometry(i % 2 === 0 ? 0.22 : 0.66, 0.24, i % 2 === 0 ? 0.66 : 0.22), stone, mx, py + 0.32, mz);
  }
  /* 錐形屋頂 + 旗杆 + 飄旗 */
  const roof = part(new THREE.ConeGeometry(0.86, 0.86 + (lv - 1) * 0.16, 4), roofM, 0, py + 0.72 + (lv - 1) * 0.08, 0);
  roof.rotation.y = Math.PI / 4;
  part(new THREE.CylinderGeometry(0.028, 0.028, 0.70, 6), goldM, 0, py + 1.42 + (lv - 1) * 0.16, 0);
  const flag = part(new THREE.BoxGeometry(0.46, 0.28, 0.04), roofM, 0.24, py + 1.58 + (lv - 1) * 0.16, 0);
  g.userData.flag = flag;
  /* Lv2/Lv3 額外裝備：金箍、尖塔、星標 */
  if (lv >= 2){
    part(new THREE.BoxGeometry(1.16, 0.10, 1.16), goldM, 0, py - 0.05, 0);
    for (let cx = -1; cx <= 1; cx += 2) for (let cz = -1; cz <= 1; cz += 2){
      part(new THREE.ConeGeometry(0.12, 0.30, 6), goldM, cx * 0.58, py + 0.55, cz * 0.58);
    }
  }
  if (lv >= 3){
    part(new THREE.BoxGeometry(1.18, 0.10, 1.18), goldM, 0, 0.34 + bodyH * 0.52, 0);
    const star = part(new THREE.OctahedronGeometry(0.16, 0), goldM, 0, py + 1.96, 0);
    g.userData.star = star;
  }
  /* 等級星標（頭頂） */
  for (let i = 0; i < lv; i++){
    part(new THREE.OctahedronGeometry(0.085, 0), goldM, (i - (lv - 1) / 2) * 0.22, py + 2.02 + (lv === 3 ? 0.12 : 0), 0);
  }
  /* 地面射程圈（等級越高圈越大） */
  const rr = new THREE.Mesh(new THREE.RingGeometry(st.range - 0.09, st.range, 48),
    new THREE.MeshBasicMaterial({ color: col, transparent: true, opacity: 0.13, side: THREE.DoubleSide, depthWrite: false }));
  rr.rotation.x = -Math.PI / 2; rr.position.y = 0.04; g.add(rr);
  /* 頭頂血條 */
  const bg = new THREE.Group(); bg.position.set(0, py + 2.38, 0); g.add(bg);
  const b1 = new THREE.Mesh(new THREE.PlaneGeometry(1.16, 0.17), new THREE.MeshBasicMaterial({ color: 0x141a24, transparent: true, opacity: 0.85 })); bg.add(b1);
  const b2 = new THREE.Mesh(new THREE.PlaneGeometry(1.06, 0.11), new THREE.MeshBasicMaterial({ color: col })); b2.position.z = 0.01; bg.add(b2);
  g.userData.barBg = bg; g.userData.hpFill = b2; g.userData.hpMaxW = 1.06;
  return g;
}
function rebuildTowerMesh(t){
  if (t.mesh){ scene.remove(t.mesh); t.mesh.traverse(function(o){ if (o.geometry) o.geometry.dispose(); if (o.material) o.material.dispose(); }); }
  t.mesh = makeTowerMesh(t); scene.add(t.mesh);
}
function addTowerObj(id, owner, x, z, hp, lv){
  for (let i = 0; i < towers.length; i++) if (towers[i].id === id) return towers[i];
  lv = Math.max(1, Math.min(3, lv || 1));
  const t = { id: id, owner: owner, x: x, z: z, lv: lv, hp: hp, maxHp: TOWER_LV[lv - 1].hp, cd: 0.25, chipT: 0 };
  t.mesh = makeTowerMesh(t); scene.add(t.mesh);
  towers.push(t);
  return t;
}
function removeTowerObjAt(i, fx){
  const tw = towers[i];
  if (tw && tw.mesh){ scene.remove(tw.mesh); tw.mesh.traverse(function(o){ if (o.geometry) o.geometry.dispose(); if (o.material) o.material.dispose(); }); }
  if (tw) towers.splice(i, 1);
  if (fx && tw){ ringFx(tw.x, tw.z, 0xff9f43, 2.4, 0.45); sparkBurst(tw.x, 1.0, tw.z, 0xff9f43, 18); }
}
function clearTowerWorld(){
  for (let i = 0; i < towers.length; i++){
    const m = towers[i] && towers[i].mesh;
    if (m){ scene.remove(m); m.traverse(function(o){ if (o.geometry) o.geometry.dispose(); if (o.material) o.material.dispose(); }); }
  }
  towers = [];
  selTowerId = null;
  const tp = $('towerPanel'); if (tp) tp.classList.add('hide');
}
function updateTowerVisuals(dt){
  for (let i = 0; i < towers.length; i++){
    const t = towers[i]; if (!t.mesh) continue;
    const u = t.mesh.userData;
    if (u.hpFill){ const f = Math.max(0, Math.min(1, t.hp / t.maxHp)); u.hpFill.scale.x = Math.max(0.001, f); u.hpFill.position.x = -(1 - f) * u.hpMaxW / 2; }
    if (u.barBg) u.barBg.quaternion.copy(camera.quaternion);
    if (u.flag) u.flag.scale.x = 0.85 + 0.15 * Math.sin(elapsed * 6 + t.id);
  }
  for (let i = 0; i < walls.length; i++){
    const w = walls[i]; if (!w.mesh) continue;
    const u = w.mesh.userData;
    if (u.hpFill){ const f = Math.max(0, Math.min(1, w.hp / WALL_HP)); u.hpFill.scale.x = Math.max(0.001, f); u.hpFill.position.x = -(1 - f) * u.hpMaxW / 2; }
    if (u.barBg) u.barBg.quaternion.copy(camera.quaternion);
  }
  for (let i = 0; i < walls.length; i++){
    const w = walls[i]; if (!w.mesh) continue;
    const u = w.mesh.userData;
    if (u.hpFill){ const f = Math.max(0, Math.min(1, w.hp / WALL_HP)); u.hpFill.scale.x = Math.max(0.001, f); u.hpFill.position.x = -(1 - f) * u.hpMaxW / 2; }
    if (u.barBg) u.barBg.quaternion.copy(camera.quaternion);
  }
}
function updateTowers(dt){
  for (let i = towers.length - 1; i >= 0; i--){
    const t = towers[i], st = TOWER_LV[(t.lv || 1) - 1];
    /* 1) 自動射擊射程內最近敵兵 */
    t.cd -= dt;
    if (t.cd <= 0){
      let best = null, bestD2 = st.range * st.range;
      for (let j = 0; j < entities.length; j++){
        const e = entities[j];
        if (!e.alive || e.voided || e.faction === t.owner || e.faction < 0 || (e.invisT || 0) > 0) continue;
        const dx = e.x - t.x, dz = e.z - t.z, d2 = dx * dx + dz * dz;
        if (d2 <= bestD2){ bestD2 = d2; best = e; }
      }
      if (best){
        t.cd = st.rof;
        const shots = (t.lv || 1) >= 3 ? 2 : 1;
        for (let q = 0; q < shots; q++){
          const dmg = (st.dmg / shots) / defMult(best);
          best.hp -= dmg; best.hitT = 0.25;
          if (best.hp <= 0) killEntity(best, t.owner);
          else if (t.owner === mySlot || best.faction === mySlot) dmgPop(best.x, best.z, dmg, '#ffe066');
        }
        const shot = { kind: 'towerShot', x: t.x, z: t.z, tx: best.x, tz: best.z };
        playFx(shot);
        if (netRole === 'host') broadcastEv({ k: 'fx', f: shot });
        sparkBurst(best.x, 0.55, best.z, 0xffe066, 3);
      } else t.cd = 0.12;
    }
    /* 2) 敵兵貼近塔身（1.95 內）會圍攻拆塔 */
    let hitSum = 0, nearCnt = 0;
    for (let j = 0; j < entities.length; j++){
      const e = entities[j];
      if (!e.alive || e.voided || e.faction === t.owner || e.faction < 0 || (e.invisT || 0) > 0) continue;
      if (Math.hypot(e.x - t.x, e.z - t.z) <= 1.95){ nearCnt++; hitSum += (e.tier === 2 ? 22 : e.tier === 1 ? 9 : 3.2); }
    }
    t.chipT += dt;
    if (nearCnt > 0 && t.chipT >= 0.9){
      t.chipT = 0;
      const dealt = Math.min(34, Math.max(2, hitSum));
      t.hp -= dealt;
      sparkBurst(t.x + (Math.random() - 0.5), 1.0, t.z + (Math.random() - 0.5), 0xffb36b, 6);
      if (t.owner === mySlot) dmgPop(t.x, t.z, Math.round(dealt), '#ff8080');
    }
    if (t.hp <= 0){
      const deadOwner = t.owner;
      removeTowerFromArray(t, true);
      toastSlot(deadOwner, '🗼 你一座箭塔被敵人拆咗！');
      if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
    }
  }
  /* 城牆受附近敵兵圍攻，擋路但唔會主動攻擊 */
  for (let i = walls.length - 1; i >= 0; i--){
    const w = walls[i];
    w.chipT += dt;
    let hitSum = 0, nearCnt = 0;
    for (let j = 0; j < entities.length; j++){
      const e = entities[j];
      if (!e.alive || e.voided || e.faction === w.owner || e.faction < 0 || e.abducted || e.swirl || (e.invisT || 0) > 0) continue;
      if (Math.hypot(e.x - w.x, e.z - w.z) <= 1.30){ nearCnt++; hitSum += (e.tier === 2 ? 18 : e.tier === 1 ? 7 : 2.4); }
    }
    if (nearCnt > 0 && w.chipT >= 0.9){
      w.chipT = 0;
      const dealt = Math.min(28, Math.max(2, hitSum));
      w.hp -= dealt;
      sparkBurst(w.x + (Math.random() - 0.5) * 0.8, 0.6, w.z + (Math.random() - 0.5) * 0.8, 0xd8c8a8, 5);
      if (w.owner === mySlot) dmgPop(w.x, w.z, Math.round(dealt), '#ffb36b');
    }
    if (w.hp <= 0){
      removeWallObjAt(i, true);
      if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
    }
  }
}
/* ---- 城牆物件 & 快照同步（補齊） ---- */
function makeWallMesh(w){
  const g = new THREE.Group();
  g.position.set(w.x, GROUND, w.z);
  g.rotation.y = w.rot || 0;
  const col = HEX[w.owner] || 0xffd166;
  const stone = new THREE.MeshLambertMaterial({ color: 0xc8ccd4, flatShading: true });
  const dark = new THREE.MeshLambertMaterial({ color: 0x838e9e, flatShading: true });
  const banner = new THREE.MeshLambertMaterial({ color: col, flatShading: true });
  const shadowM = new THREE.MeshBasicMaterial({ color: 0x0e1e16, transparent: true, opacity: 0.30, depthWrite: false });
  function part(geo, mat, x, y, z){ const m = new THREE.Mesh(geo, mat); m.position.set(x, y, z); g.add(m); return m; }
  const sh = part(new THREE.CircleGeometry(1.05, 16), shadowM, 0, -0.012, 0); sh.rotation.x = -Math.PI / 2;
  part(new THREE.BoxGeometry(1.76, 0.22, 0.68), dark, 0, 0.05, 0);
  part(new THREE.BoxGeometry(1.58, 0.78, 0.44), stone, 0, 0.54, 0);
  for (let i = -1; i <= 1; i++) part(new THREE.BoxGeometry(0.36, 0.22, 0.50), dark, i * 0.54, 1.02, 0);
  part(new THREE.BoxGeometry(0.28, 0.26, 0.05), banner, 0, 0.62, 0.24);
  const bg = new THREE.Group(); bg.position.set(0, 1.46, 0); g.add(bg);
  const b1 = new THREE.Mesh(new THREE.PlaneGeometry(1.06, 0.14), new THREE.MeshBasicMaterial({ color: 0x141a24, transparent: true, opacity: 0.85 })); bg.add(b1);
  const b2 = new THREE.Mesh(new THREE.PlaneGeometry(0.98, 0.09), new THREE.MeshBasicMaterial({ color: col })); b2.position.z = 0.01; bg.add(b2);
  g.userData.barBg = bg; g.userData.hpFill = b2; g.userData.hpMaxW = 0.98;
  return g;
}
function addWallObj(id, owner, x, z, hp, rot){
  for (let i = 0; i < walls.length; i++) if (walls[i].id === id) return walls[i];
  const w = { id: id, owner: owner, x: x, z: z, hp: hp, rot: rot || 0, chipT: 0 };
  w.mesh = makeWallMesh(w); scene.add(w.mesh);
  walls.push(w);
  return w;
}
function removeWallObjAt(i, fx){
  const w = walls[i];
  if (w && w.mesh){ scene.remove(w.mesh); w.mesh.traverse(function(o){ if (o.geometry) o.geometry.dispose(); if (o.material) o.material.dispose(); }); }
  if (w) walls.splice(i, 1);
  if (fx && w){ ringFx(w.x, w.z, 0xd8c8a8, 1.8, 0.35); sparkBurst(w.x, 0.6, w.z, 0xc8ccd4, 10); }
}
function clearWallWorld(){
  for (let i = walls.length - 1; i >= 0; i--) removeWallObjAt(i, false);
  walls = [];
}
function removeTowerFromArray(t, fx){
  for (let i = 0; i < towers.length; i++) if (towers[i] === t){ removeTowerObjAt(i, fx); return; }
}
function syncTowersSnapshot(list){
  const keep = {};
  for (let i = 0; i < list.length; i++){
    const a = list[i]; if (!a) continue;
    const id = a[0], owner = a[1], hp = a[2], x = a[3], z = a[4], lv = a[5] || 1;
    keep[id] = true;
    let ex = null;
    for (let k = 0; k < towers.length; k++) if (towers[k].id === id) ex = towers[k];
    if (!ex){
      ex = addTowerObj(id, owner, x, z, hp, lv);
      ex.hp = hp;
      ringFx(x, z, HEX[owner] || 0xffd166, 2.4, 0.45);
      sparkBurst(x, 0.8, z, 0xffe066, 12);
    } else {
      const changed = (ex.lv || 1) !== lv;
      ex.hp = hp;
      if (changed){ ex.lv = lv; ex.maxHp = TOWER_LV[lv - 1].hp; rebuildTowerMesh(ex); ringFx(x, z, 0xffd24a, 3.0, 0.55); sparkBurst(x, 1.6, z, 0xffd24a, 18); }
    }
  }
  for (let i = towers.length - 1; i >= 0; i--) if (!keep[towers[i].id]) removeTowerObjAt(i, true);
  if (selTowerId !== null && !towers.some(function(t){ return t.id === selTowerId; })) closeTowerPanel();
}
function syncWallsSnapshot(list){
  const keep = {};
  for (let i = 0; i < list.length; i++){
    const a = list[i]; if (!a) continue;
    const id = a[0], owner = a[1], hp = a[2], x = a[3], z = a[4], rot = a[5] || 0;
    keep[id] = true;
    let ex = null;
    for (let k = 0; k < walls.length; k++) if (walls[k].id === id) ex = walls[k];
    if (!ex){ ex = addWallObj(id, owner, x, z, hp, rot); ringFx(x, z, 0xd8c8d4, 1.6, 0.35); }
    else ex.hp = hp;
  }
  for (let i = walls.length - 1; i >= 0; i--) if (!keep[walls[i].id]) removeWallObjAt(i, true);
}
function updateSkills(dt){
  for (let i = 0; i < SKs.length; i++){
    if (!SKs[i]) continue;
    for (const k in SKs[i]){
      const s = SKs[i][k];
      if (s.active > 0) s.active = Math.max(0, s.active - dt);
    }
  }
  const sk = skOf(mySlot), el = eliteOf(mySlot), u = ultOf(mySlot);
  const canUlt = phase === 'play' && cities[mySlot] && cities[mySlot].alive && u.charge >= ULT_NEED;
  const ub = $('ultBox');
  if (ub) ub.classList.toggle('ultHide', !canUlt);
  stage.classList.toggle('has-ult', !!canUlt);
  const ew = $('eliteWrap');
  ew.classList.toggle('show', phase === 'play');
  ew.classList.toggle('ready', el.ready);
  $('eliteBar').firstElementChild.style.width = el.ready ? '100%' : (Math.min(100, el.charge / ELITE_MAX * 100).toFixed(1) + '%');
  const ultTxt = '大招 ' + Math.floor(u.charge) + '/' + ULT_NEED;
  $('eliteTxt').textContent = (el.ready ? '👑精英' : '精英' + Math.floor(el.charge) + '/' + ELITE_MAX) + ' · ' + (canUlt ? '🔥大招就緒' : ultTxt);
  for (let i = 0; i < N; i++) if (spellCdLeft[i] > 0) spellCdLeft[i] = Math.max(0, spellCdLeft[i] - dt);
  updateSpellMenuUI();
  updateHandCardsState();
}
function updateSpellMenuUI(){
  const cd = spellCdLeft[mySlot] || 0;
  const ttag = $('towerCostTag');
  if (ttag){
    const tc = countTowersOf(mySlot), tAfford = goldOf(mySlot) >= TOWER_COST && tc < TOWER_MAX && phase === 'play' && cities[mySlot] && cities[mySlot].alive;
    const tTxt = TOWER_COST + '💰·' + tc + '/' + TOWER_MAX;
    if (ttag.textContent !== tTxt) ttag.textContent = tTxt;
    const skT = $('skTower'); if (skT) skT.classList.toggle('off', !tAfford);
    const wc = countWallsOf(mySlot), wAfford = goldOf(mySlot) >= WALL_COST && wc < WALL_MAX && tAfford;
    const wtag = $('wallCostTag'); if (wtag) wtag.textContent = WALL_COST + '💰·' + wc + '/' + WALL_MAX;
    const skW = $('skWall'); if (skW) skW.classList.toggle('off', !wAfford);
    if (selTowerId !== null && !$('towerPanel').classList.contains('hide')){
      const tw = towers.find(function(t){ return t.id === selTowerId; });
      if (tw) openTowerPanel(tw); else closeTowerPanel();
    }
  }
  const g = goldOf(mySlot);
  document.querySelectorAll('#magicMenu [data-sp]').forEach(function(b){
    const k = b.dataset.sp, sp = SPELLS[k]; if (!sp) return;
    if (!b.dataset.base) b.dataset.base = b.querySelector('i').textContent;
    const noCd = cd <= 0.05, noG = g < sp.cost;
    b.classList.toggle('off', !noCd || noG);
    b.querySelector('i').textContent = !noCd ? ('⏳ 冷卻 ' + cd.toFixed(1) + 's') : (noG ? ('差 ' + Math.ceil(sp.cost - g) + '💰（你有 ' + Math.floor(g) + '）') : b.dataset.base);
  });
}
function useSkill(slot, k){
  if (phase !== 'play' || !cities[slot] || !cities[slot].alive) return false;
  if (k !== 'sprint' && k !== 'guard') return false;
  const u = ultOf(slot);
  if (u.charge < ULT_NEED){
    if (slot === mySlot){ Snd.deny(); say('⚔ 要殺滿 <b>' + ULT_NEED + '</b> 隻敵兵先有大招（目前 ' + Math.floor(u.charge) + '/' + ULT_NEED + '）'); }
    return false;
  }
  /* 二選一：用其中一個，另一個即刻冇得用（能量清零重新殺兵儲） */
  u.charge = 0;
  skOf(slot)[k].active = k === 'sprint' ? 3.5 : 4.0;
  if (k === 'guard'){
    for (let i = 0; i < cities.length; i++){
      const c = cities[i];
      if (c.owner === slot && (!c.home || c.alive)){
        c.hp = Math.min(c.maxHp, c.hp + 6);
        ringFx(c.x, c.z, 0x74c0fc, 1.8, 0.45);
      }
    }
    if (slot === mySlot) say('🛡 <b>護城</b>');
  } else {
    ringFx(cities[slot].x, cities[slot].z, 0xffe066, 2.6, 0.5);
    if (slot === mySlot) say('⚡ <b>急行令</b>');
  }
  Snd.horn();   /* 全端聽到號角「嘟嘟嘟嘟」 */
  if (netRole === 'host') broadcastEv({ k: 'sfx', s: 'horn', slot: slot, sk: k });
  return true;
}

const __PR = [];
function syncHud(){
  const me = cities[mySlot];
  if (!me) return;
  const tot = me.alive ? countFactionUnits(mySlot) : 0;
  const el = $('myTroops');
  if (el.textContent !== String(tot)) el.textContent = String(tot);
  const fullCap = tot >= MAX_PLAYER_UNITS;
  if (fullCap !== $('capLbl')._full){ $('capLbl')._full = fullCap; $('capLbl').classList.toggle('full', fullCap); }
  const s = __PR.slice(-30);
  const ag = s.length ? s.reduce((a, b) => a + (b.gap || 16.7), 0) / s.length : 16.7;
  const fps = Math.max(1, Math.min(120, Math.round(1000 / Math.max(8, ag))));
  const prod = deathMatch ? '+0/s' : '+' + (RATE_SUM * myRate()).toFixed(1) + '/s';
  const pe = $('prod'); if (pe.textContent !== prod) pe.textContent = prod;
  const gtxt = String(Math.floor(goldOf(mySlot)));
  if ($('goldTxt').textContent !== gtxt) $('goldTxt').textContent = gtxt;
  const t = Math.max(0, Math.ceil(timeLeft));
  const tt = deathMatch ? '💀DM' : String(Math.floor(t / 60)).padStart(2, '0') + ':' + String(t % 60).padStart(2, '0');
  const te = $('timer'); if (te.textContent !== tt) te.textContent = tt;
  if (te) te.classList.toggle('dm', deathMatch);
}
function updateCards(){
  const can = phase === 'play' && cities[mySlot] && cities[mySlot].alive;
  const gold = Math.floor(goldOf(mySlot));
  document.querySelectorAll('#upgCards .card[data-t]').forEach(function(btn){
    const k = btn.dataset.t;
    const u = upgOf(mySlot)[k];
    const lvl = 1 + (u.atk - 1) + (u.def - 1) + (u.spd - 1);   /* 強化總等級：Lv1（未升）～ Lv13（全滿） */
    const ct = btn.querySelector('.ct');
    const txt = 'Lv' + lvl;
    if (ct.textContent !== txt) ct.textContent = txt;
    const nx = nextUpg(mySlot, k);
    const pr = btn.querySelector('.price');
    const ptxt = nx ? (nx.cost + '💰') : 'MAX';
    if (pr.textContent !== ptxt) pr.textContent = ptxt;
    const afford = !!nx && gold >= nx.cost && can;
    btn.classList.toggle('dis', !afford);
    btn.classList.toggle('max', !nx);
    const barEl = btn.querySelector('.bar'), bar = barEl.querySelector('i');
    const w = nx ? Math.min(100, Math.round(gold / nx.cost * 100)) + '%' : '100%';
    if (bar._w !== w){ bar.style.width = w; bar._w = w; }
    barEl.classList.toggle('ok', afford);
  });
  const skU = $('skUpg');
  if (skU){
    const anyNext = !!(nextUpg(mySlot, 'sword') || nextUpg(mySlot, 'arch') || nextUpg(mySlot, 'pike'));
    skU.classList.toggle('off', !can || !anyNext);
  }
  const bA = $('bAll');
  if (bA) bA.classList.toggle('dis', !can || countFactionUnits(mySlot) === 0);
}

/* ================= 結算 ================= */
let endInfo = null, myDeadNotified = false;
function checkMyElimination(){
  if (netRole === 'offline' || myDeadNotified || phase !== 'play') return;
  const me = cities[mySlot];
  if (me && me.home && !me.alive && deaths[mySlot]){
    myDeadNotified = true;
    const d = deaths[mySlot];
    alertMe('💀 你嘅主城已陷落（第 ' + d.sec + ' 秒）· 繼續觀戰到決出冠軍');
    say('💀 <b>你已出局</b> · 繼續觀戰');
  }
}
/* 陣亡爆兵：死者所有玩家小兵原地炸開，每隻變 1 粒金幣散落地下俾人搶執；全場同步見到爆炸 */
function explodeKingdomUnits(victim){
  if (netRole === 'guest') return 0;
  let n = 0;
  const pts = [];
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || e.faction !== victim) continue;
    if (e.group && e.group.kind === 'defend') continue; /* 已變中立城嘅駐軍留返俾中立城 */
    dropOneCoin(e.x, e.z, GOLD_KILL);
    if (pts.length < 40) pts.push([+e.x.toFixed(2), +e.z.toFixed(2)]);
    e.alive = false; e.dieT = 0.22; e.troops = 0; e.target = null;
    n++;
  }
  const gs = groups.slice();
  for (let i = 0; i < gs.length; i++){
    const g = gs[i];
    if (!g.dead && g.owner === victim && g.kind === 'player') removeGroup(g);
  }
  const me = cities[victim];
  if (me){
    const fx = { kind: 'kingdomBoom', x: me.x, z: me.z, pts: pts, hex: HEX[victim] || 0xffd54a };
    playFx(fx);
    if (netRole === 'host') broadcastEv({ k: 'fx', f: fx });
  }
  if (selectedGid !== null && !findGroup(selectedGid)) selectSquad(null);
  return n;
}
function syncDeadView(){
  const dead = phase === 'play' && cities[mySlot] && !cities[mySlot].alive;
  const was = document.body.classList.contains('dead-view');
  if (was !== dead){
    document.body.classList.toggle('dead-view', !!dead);
    if (!dead) updatePill();
  }
  if (dead){
    $('pill').innerHTML = '💀 灰階觀戰中 · 單指移圖 · 雙指縮放';
    if (selectedGid !== null) selectSquad(null);
    const d = deaths[mySlot], el = $('deadOverlayBar');
    if (el) el.textContent = '💀 你已陣亡（第 ' + (d ? d.sec : Math.round(ROUND - timeLeft)) + ' 秒）· 灰階觀戰中，所有小兵已變金幣';
  }
}
function computeEndInfo(reason, winnerSlot, killerArg){
  let winSlot = (typeof winnerSlot === 'number' && winnerSlot >= 0 && cities[winnerSlot]) ? winnerSlot : -1;
  if (reason === 'time' || winSlot < 0){
    /* 時間到：喺仲生存嘅國家入面比「殺咗幾多兵」（kills），同分再比兵力；全部亡國先 fallback 全部國 */
    let bestK = -1, bestT = -1, anyAlive = false;
    for (let i = 0; i < N; i++) if (cities[i] && cities[i].alive) anyAlive = true;
    for (let i = 0; i < N; i++){
      if (!cities[i]) continue;
      if (anyAlive && !cities[i].alive) continue;
      const k = pStatsOf(i).kills, t = kingdomTotal(i);
      if (k > bestK + 1e-6 || (Math.abs(k - bestK) < 1e-6 && t > bestT + 1e-6)){ bestK = k; bestT = t; winSlot = i; }
    }
  }
  endInfo = {
    reason: reason,
    winner: winSlot,
    killer: killerArg !== undefined ? killerArg : winSlot,
    at: Math.max(1, Math.round(ROUND - timeLeft))
  };
}
/* 房主／單機權威觸發結局；guest 只會由快照收到 endInfo 後 renderEndScreen */
function endGame(reason, winnerSlot, killerArg){
  if (netRole === 'guest'){ if (endInfo) renderEndScreen(); return; }
  if (phase === 'end') return;
  computeEndInfo(reason, winnerSlot, killerArg);
  renderEndScreen();
  if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
}
let endCelebrated = false, confettiToken = 0;
function triggerVictoryCelebration(wSlot, amWin){
  if (endCelebrated) return;
  endCelebrated = true;
  const ov = $('over');
  if (ov) ov.classList.toggle('winShow', true);
  const rays = $('overRays'), cr = $('ovCrown');
  if (rays) rays.classList.remove('hide');
  if (cr) cr.classList.remove('hide');
  try { Snd.win(); Snd.fanfare(); } catch (e) {}
  /* 彩帶雨 */
  try {
    const old = $('confettiLayer'); if (old) old.parentNode.removeChild(old);
    const layer = document.createElement('div'); layer.id = 'confettiLayer';
    const cols = ['#ffd166', '#ff5b6e', '#4ade80', '#38bdf8', '#c084fc', '#ffffff', '#ff9f43'];
    const n = amWin ? 78 : 52;
    for (let i = 0; i < n; i++){
      const el = document.createElement('i'); el.className = 'cf';
      el.style.left = (Math.random() * 100).toFixed(2) + '%';
      el.style.background = cols[i % cols.length];
      el.style.animationDuration = (2.4 + Math.random() * 2.2).toFixed(2) + 's';
      el.style.animationDelay = (Math.random() * 0.9).toFixed(2) + 's';
      el.style.setProperty('--dx', ((Math.random() - 0.5) * 160).toFixed(0) + 'px');
      layer.appendChild(el);
    }
    document.body.appendChild(layer);
    const tok = ++confettiToken;
    setTimeout(function(){ const cur = $('confettiLayer'); if (cur && tok === confettiToken && cur.parentNode) cur.parentNode.removeChild(cur); }, 6200);
  } catch (e) {}
  /* 勝者主城上空放煙花 */
  if (cities[wSlot]){
    const cx = cities[wSlot].x, cz = cities[wSlot].z;
    for (let i = 0; i < 5; i++){
      setTimeout(function(){
        if (phase !== 'end' || !cities[wSlot]) return;
        ringFx(cx, cz, HEX[wSlot] || 0xffd166, 5.5 + i, 0.8);
        sparkBurst(cx + (Math.random() - 0.5) * 4, 2.5, cz + (Math.random() - 0.5) * 4, 0xffd166, 30);
        sparkBurst(cx, 3.5, cz, 0xffffff, 20);
        if (i % 2 === 0) Snd.boom();
      }, i * 420);
    }
  }
}
function renderEndScreen(){
  if (!endInfo) return;
  phase = 'end'; running = false; over = true;
  stage.classList.remove('danger');
  const info = endInfo;
  const wSlot = (typeof info.winner === 'number' && info.winner >= 0 && info.winner < N) ? info.winner : info.killer;
  const amWinner = (info.reason !== 'dead') && wSlot === mySlot;
  let win = amWinner, title = win ? '你贏咗！' : '你輸咗', tag = '', why = '';
  const wName = wSlot >= 0 ? escNm(realName(wSlot)) : '無人';
  const wKills = wSlot >= 0 ? Math.round(pStatsOf(wSlot).kills) : 0;
  const myKills = Math.round(pStatsOf(mySlot).kills);
  if (info.reason === 'last'){
    tag = win ? '滅國勝利' : ('冠軍 · ' + realName(wSlot));
    if (win) why = '你消滅咗其他所有國家，成為最後一國！你殺咗 ' + myKills + ' 名敵兵。';
    else if (deaths[mySlot]) why = '你嘅主城被 ' + (deaths[mySlot].k >= 0 ? realName(deaths[mySlot].k) : '敵軍') + ' 攻陷咗 · 冠軍係 ' + realName(wSlot) + '（佢殺咗 ' + wKills + ' 兵）';
    else why = realName(wSlot) + ' 成為最後一國（殺咗 ' + wKills + ' 名敵兵）；你殺咗 ' + myKills + ' 兵';
  } else if (info.reason === 'dead'){
    tag = '出局';
    const d = deaths[mySlot] || { k: info.killer, sec: info.at || Math.max(1, Math.round(ROUND - timeLeft)) };
    why = '你嘅主城被 ' + (d.k >= 0 ? realName(d.k) : '敵軍') + ' 攻陷咗（第 ' + d.sec + ' 秒）';
  } else {
    tag = '時間到 · 比殺敵數';
    if (win) why = '3 分鐘到：你殺咗 ' + myKills + ' 名敵兵，全場最多！';
    else why = '3 分鐘到：' + realName(wSlot) + ' 殺咗 ' + wKills + ' 兵最多（你殺咗 ' + myKills + ' 兵）';
  }
  $('ovTag').textContent = tag;
  const tEl = $('ovTitle');
  tEl.textContent = title;
  tEl.className = win ? 'win' : 'lose';
  $('ovWhy').textContent = why;

  /* 勝者詳情卡：殺敵數 + 滅咗邊幾個國 */
  if (wSlot >= 0){
    const dest = pStatsOf(wSlot).destroyed || [];
    const chips = dest.length ? dest.map(function(v){
      return '<span class="dstChip" style="border-color:' + (CSS[v] || '#ffffff') + '">👑 ' + escNm(realName(v)) + '</span>';
    }).join('') : '<span style="color:#d8c48e">未有滅國紀錄</span>';
    const wb = $('ovWinnerBox');
    wb.innerHTML = '<div class="wTitle">🏆 勝者：<b style="color:' + CSS[wSlot] + '">' + wName + '</b>' + (wSlot === mySlot ? '（你）' : '') + '</div>' +
      '<div class="wLine">⚔ 殺咗 <b>' + wKills + '</b> 兵 · 💥 滅咗 <b>' + dest.length + '</b> 個國</div>' +
      '<div class="wDest">佢滅咗嘅國家：' + chips + '</div>';
    wb.classList.remove('hide');
  }

  /* 排名：冠軍第 1，其餘優先比殺敵數（同分比滅國數），每行列明殺咗幾多、滅咗邊啲國 */
  const rank = [];
  for (let i = 0; i < N; i++) if (cities[i] && (!noAI() || humanSlots[i] || deaths[i])) rank.push({ owner: i, kills: Math.round(pStatsOf(i).kills), dest: pStatsOf(i).destroyed || [], troops: kingdomTotal(i), alive: cities[i].alive, sec: deaths[i] ? deaths[i].sec : 0 });
  rank.sort(function(a, b){
    if (a.owner === wSlot) return -1;
    if (b.owner === wSlot) return 1;
    if (a.kills !== b.kills) return b.kills - a.kills;
    if (a.dest.length !== b.dest.length) return b.dest.length - a.dest.length;
    if (a.alive !== b.alive) return a.alive ? -1 : 1;
    return b.sec - a.sec;
  });
  $('ovRank').innerHTML = rank.map(function(r, i){
    const nm = escNm(realName(r.owner)) + (r.owner === mySlot ? '（你）' : '');
    const leftMid = !!(deaths[r.owner] && deaths[r.owner].k === -1 && !r.alive);
    const dTxt = leftMid ? '📴 中途離線出局' : (r.dest.length ? ('💥 滅：' + r.dest.map(function(v){ return escNm(realName(v)); }).join('、')) : (r.alive ? '未滅過國' : '☠ 第 ' + r.sec + ' 秒亡國'));
    return '<div class="rk' + (i === 0 ? ' top1' : '') + (r.owner === mySlot ? ' me' : '') + '">' +
      '<span class="m">' + (r.owner === wSlot ? '🏆' : (i + 1)) + '</span>' +
      '<div class="rkMid"><span class="n" style="color:' + CSS[r.owner] + '">' + nm + '</span><span class="rkSub">' + dTxt + '</span></div>' +
      '<span class="t">⚔ ' + r.kills + '</span></div>';
  }).join('');

  const ps = pStatsOf(mySlot);
  $('ovStats').innerHTML = [
    ['出兵數', netRole === 'offline' ? stats.spawns : ps.spawns],
    ['守住波數', netRole === 'offline' ? stats.holds : ps.holds],
    ['殲滅敵兵', myKills],
    ['滅咗國數', (ps.destroyed || []).length]
  ].map(function(r){ return '<div class="stat"><span>' + r[0] + '</span><b>' + r[1] + '</b></div>'; }).join('');
  $('over').classList.remove('hide');
  myDeadNotified = true;
  if (info.reason !== 'dead') triggerVictoryCelebration(wSlot, win);
  else if (!endCelebrated){ endCelebrated = true; Snd.lose(); }
}

function clearWorld(){
  clearTowerWorld();
  clearWallWorld();
  clearAllCoins();
  clearWeirdAll();
  resetSuperUlt();
  endCelebrated = false;
  confettiToken++;
  const cf = $('confettiLayer'); if (cf && cf.parentNode) cf.parentNode.removeChild(cf);
  const wb = $('ovWinnerBox'); if (wb) wb.classList.add('hide');
  const rays = $('overRays'); if (rays) rays.classList.add('hide');
  const cr = $('ovCrown'); if (cr) cr.classList.add('hide');
  const ov = $('over'); if (ov) ov.classList.remove('winShow');
  entities.forEach(function(e){ scene.remove(e.mesh); });
  arrows.forEach(function(a){ scene.remove(a.m); });
  sparks.forEach(function(s){ scene.remove(s.m); });
  groups.forEach(function(g){ if (g.labelEl && g.labelEl.parentNode) g.labelEl.parentNode.removeChild(g.labelEl); });
  cities.forEach(function(c){ scene.remove(c.group); });
  labelsEl.innerHTML = '';
  entities = []; arrows = []; sparks = []; groups = [];
  spellZones.length = 0; evoJobs.length = 0; for (const k in evoStartSeen) delete evoStartSeen[k]; for (const k in clientZones) delete clientZones[k]; for (const k in impactSeen) delete impactSeen[k];
  for (const k in lastSpellCd) delete lastSpellCd[k];
  for (const k in golds) delete golds[k]; for (const k in upgrades) delete upgrades[k]; pStats.length = 0; ults.length = 0;
  const ub0 = $('ultBox'); if (ub0) ub0.classList.add('ultHide');
  spellFx.forEach(disposeFxMeshes); spellFx.length = 0;
  nextEid = 1;
}

/* ================= 金幣掉落地面 + 行過去執（任何人都可以執） ================= */
const COIN_MAX = 240, COIN_PICK_R = 1.15, COIN_LIFE = 28;
let coins = [], nextCoinId = 1, coinGroup = null, coinPickAcc = 0, coinBucket = new Map();
const coinGeo = new THREE.CylinderGeometry(0.24, 0.24, 0.065, 14);
const coinMat = new THREE.MeshLambertMaterial({ color: 0xffd23f, emissive: 0x5a3a00 });
const coinRimGeo = new THREE.TorusGeometry(0.23, 0.03, 5, 14);
const coinRimMat = new THREE.MeshBasicMaterial({ color: 0xffea8a });
const coinShGeo = new THREE.CircleGeometry(0.24, 12);
const coinShMat = new THREE.MeshBasicMaterial({ color: 0x1a3012, transparent: true, opacity: 0.3, depthWrite: false });
function ensureCoinGroup(){ if (!coinGroup){ coinGroup = new THREE.Group(); scene.add(coinGroup); } }
function makeCoinMesh(v){
  ensureCoinGroup();
  const root = new THREE.Group(), spin = new THREE.Group();
  const disc = new THREE.Mesh(coinGeo, coinMat); disc.rotation.x = Math.PI / 2; spin.add(disc);
  const rim = new THREE.Mesh(coinRimGeo, coinRimMat); spin.add(rim);
  spin.position.y = 0.26; root.add(spin);
  const sh = new THREE.Mesh(coinShGeo, coinShMat); sh.rotation.x = -Math.PI / 2; sh.position.y = 0.015; root.add(sh);
  const sc = v >= 5 ? 1.35 : (v >= 3 ? 1.15 : 1);
  root.scale.setScalar(sc);
  root.userData.spin = spin;
  coinGroup.add(root);
  return root;
}
function addCoinObj(x, z, sx, sz, v, dur){
  const c = { id: nextCoinId++, x: x, z: z, sx: sx, sz: sz, v: v, t: 0, dur: dur || 0.58, life: COIN_LIFE, popT: 0, mesh: makeCoinMesh(v) };
  c.mesh.position.set(x, GROUND, z);
  coins.push(c);
  return c;
}
function removeCoinAt(i){
  const c = coins[i]; if (!c) return;
  if (c.mesh && c.mesh.parent) c.mesh.parent.remove(c.mesh);
  coins.splice(i, 1);
}
function clearAllCoins(){ for (let i = coins.length - 1; i >= 0; i--) removeCoinAt(i); }
function dropOneCoin(x, z, v){
  const a = Math.random() * Math.PI * 2, r = 0.35 + Math.random() * 1.05;
  let lx = x + Math.cos(a) * r, lz = z + Math.sin(a) * r;
  const rr = Math.hypot(lx, lz); if (rr > R) { lx *= R / rr; lz *= R / rr; }
  addCoinObj(lx, lz, x, z, Math.max(1, Math.round(v)), 0.52 + Math.random() * 0.22);
}
function dropCoinsForEntity(e){
  if (netRole === 'guest') return;
  const tier = e.tier || 0;
  const total = tier >= 1 ? TIER_GOLD[tier] : Math.max(1, Math.round(GOLD_KILL * (e.troops || 1)));
  sparkBurst(e.x, 0.35, e.z, 0xffd54a, 4);
  if (total <= 2){ dropOneCoin(e.x, e.z, total); return; }
  const nCoins = total >= 15 ? 5 : 3, base = Math.floor(total / nCoins), rem = total - base * nCoins;
  for (let i = 0; i < nCoins; i++) dropOneCoin(e.x, e.z, base + (i < rem ? 1 : 0));
  if (coins.length > COIN_MAX) for (let k = 0; k < coins.length - COIN_MAX; k++) removeCoinAt(0);
}
function dropCoinBurstRing(x, z, count, eachV){
  if (netRole === 'guest') return;
  ringFx(x, z, 0xffd54a, 4.2, 0.65); sparkBurst(x, 1.0, z, 0xffd54a, 34);
  for (let i = 0; i < count; i++){
    const a = i * Math.PI * 2 / count + Math.random() * 0.5;
    const sx = x + Math.cos(a) * 0.4, sz = z + Math.sin(a) * 0.4;
    const rr = 2.0 + Math.random() * 1.2;
    let lx = x + Math.cos(a) * rr, lz = z + Math.sin(a) * rr;
    const r2 = Math.hypot(lx, lz); if (r2 > R) { lx *= R / r2; lz *= R / r2; }
    addCoinObj(lx, lz, sx, sz, eachV, 0.62 + i * 0.04);
  }
  Snd.boom();
  textPopWorld(x, z, '💰 爆咗 ' + count + ' 個金幣落地！', '#ffe066', 16);
  broadcastEv({ k: 'fx', f: { kind: 'coinBurst', x: x, z: z, n: count } });
}
function rebuildCoinBucket(){
  coinBucket = new Map();
  for (let i = 0; i < coins.length; i++){
    const c = coins[i];
    if (c.t < c.dur) continue;
    const k = Math.floor(c.x / 2) * 8192 + Math.floor(c.z / 2);
    let arr = coinBucket.get(k); if (!arr){ arr = []; coinBucket.set(k, arr); }
    arr.push(c);
  }
}
function nearestLandedCoin(x, z, maxD){
  if (!coins.length) return null;
  let best = null, bd = maxD * maxD;
  const cx = Math.floor(x / 2), cz = Math.floor(z / 2);
  for (let ox = -1; ox <= 1; ox++) for (let oz = -1; oz <= 1; oz++){
    const arr = coinBucket.get((cx + ox) * 8192 + (cz + oz));
    if (!arr) continue;
    for (let i = 0; i < arr.length; i++){
      const c = arr[i]; if (c.t < c.dur) continue;
      const dx = c.x - x, dz = c.z - z, d2 = dx * dx + dz * dz;
      if (d2 < bd){ bd = d2; best = c; }
    }
  }
  return best;
}
function updateCoinsHost(dt){
  coinPickAcc += dt;
  for (let i = coins.length - 1; i >= 0; i--){
    const c = coins[i];
    c.t += dt; c.life -= dt;
    if (c.life <= 0){ removeCoinAt(i); continue; }
  }
  if (coinPickAcc >= 0.12){
    coinPickAcc = 0;
    rebuildCoinBucket();
    const picked = {};
    for (let i = coins.length - 1; i >= 0; i--){
      const c = coins[i]; if (c.t < c.dur || picked[c.id]) continue;
      for (let j = 0; j < entities.length; j++){
        const e = entities[j];
        if (!e.alive || e.faction < 0) continue;
        const dx = e.x - c.x, dz = e.z - c.z;
        if (dx * dx + dz * dz <= COIN_PICK_R * COIN_PICK_R){
          picked[c.id] = true;
          addGold(e.faction, c.v);
          const fx = { kind: 'coinPick', id: c.id, x: c.x, z: c.z, v: c.v, slot: e.faction };
          playFx(fx); /* playFx 已經按 id 移除該金幣（host/guest 一樣），唔可以再 removeCoinAt(i) 否則會多刪隔籬粒幣 */
          if (netRole === 'host') broadcastEv({ k: 'fx', f: fx });
          break;
        }
      }
    }
  }
}
function updateCoinVisuals(dt, now){
  if (!coinGroup) return;
  for (let i = 0; i < coins.length; i++){
    const c = coins[i], m = c.mesh; if (!m) continue;
    let px = c.x, pz = c.z, y = GROUND + 0.05;
    if (c.t < c.dur && netRole !== 'guest'){
      const k = Math.min(1, c.t / c.dur);
      px = c.sx + (c.x - c.sx) * k; pz = c.sz + (c.z - c.sz) * k;
      y = GROUND + 0.06 + Math.sin(k * Math.PI) * 1.35;
    } else {
      c.popT = Math.min(0.5, (c.popT || 0) + dt);
      y += Math.sin((c.popT / 0.5) * Math.PI) * 0.75;
      px = c.x; pz = c.z;
    }
    m.position.set(px, y, pz);
    const sp = m.userData.spin;
    if (sp) sp.rotation.y = now * 0.0045 + c.id * 1.7;
    m.visible = c.life > 4 || Math.floor(now / 150) % 2 === 0;
  }
}
function syncCoinsSnapshot(list){
  if (netRole !== 'guest') return;
  const keep = {};
  for (let i = 0; i < list.length; i++){
    const a = list[i]; if (!a) continue;
    const id = a[0], x = a[1] / 10, z = a[2] / 10, v = a[3];
    keep[id] = true;
    let ex = null;
    for (let k = 0; k < coins.length; k++) if (coins[k].id === id) { ex = coins[k]; break; }
    if (!ex){ ex = addCoinObj(x, z, x, z, v, 0); ex.t = 1; ex.life = a[4] || COIN_LIFE; ex.popT = 0; }
    else { ex.x = x; ex.z = z; ex.v = v; ex.life = a[4] || ex.life; }
  }
  for (let i = coins.length - 1; i >= 0; i--) if (!keep[coins[i].id]) removeCoinAt(i);
}

/* ================= 每分鐘超級大招（只影響別人，自己 100% 免疫） ================= */
const SULT_DEF = {
  sFreeze:  { icon: '❄️', name: '極寒風暴', sub: '全圖敵兵凍結 5.5 秒' },
  sThunder: { icon: '⚡', name: '閃電縮細術', sub: '全圖敵兵縮細減速 8 秒' },
  sShell:   { icon: '🐢', name: '藍龜殼轟炸', sub: '10 發追蹤龜殼炸敵兵' },
  sBanana:  { icon: '🍌', name: '香蕉皮大軍', sub: '全圖敵兵打滑 5.5 秒' },
  sInk:     { icon: '🦑', name: '墨魚汁襲擊', sub: '遮住其他玩家畫面 6.5 秒' }
};
const SULT_KEYS = ['sFreeze', 'sThunder', 'sShell', 'sBanana', 'sInk'];
const sult = { nextAt: 60, slot: -1, kind: '', inkUntil: 0, inkBy: -1 };
const sultShellJobs = [];
let inkShownOn = false, inkWipedCount = 0;

function allSayFx(html){ say(html); if (netRole === 'host') broadcastEv({ k: 'say', msg: html }); }
function allFxFx(f){ try { playFx(f); } catch (e) {} if (netRole === 'host') broadcastEv({ k: 'fx', f: f }); }

function resetSuperUlt(){
  sult.nextAt = 60; sult.slot = -1; sult.kind = ''; sult.inkUntil = 0; sult.inkBy = -1;
  sultShellJobs.length = 0;
  inkShownOn = false; inkWipedCount = 0;
  const b = $('superUltBtn'); if (b) b.classList.add('hide');
  if (stage) stage.classList.remove('has-sult');
  const io = $('inkOverlay'); if (io) io.classList.add('hide');
}

function syncSuperUltBtn(){
  const b = $('superUltBtn'); if (!b) return;
  const mine = phase === 'play' && sult.slot >= 0 && sult.slot === mySlot && !!SULT_DEF[sult.kind] && (!cities[mySlot] || cities[mySlot].alive !== false);
  b.classList.toggle('hide', !mine);
  stage.classList.toggle('has-sult', mine);
  if (mine){
    const d = SULT_DEF[sult.kind];
    if (b.dataset.sk !== sult.kind){
      b.dataset.sk = sult.kind;
      b.innerHTML = '<span class="suIcon">' + d.icon + '</span><span><b>超級大招·' + d.name + '</b><small>只傷敵兵 · 撳我發動！</small></span>';
    }
  } else b.dataset.sk = '';
}

$('superUltBtn').addEventListener('click', function(ev){
  ev.stopPropagation();
  Snd.ensure(); Snd.click();
  netCmd({ c: 'sult' });
});

function grantSuperUlt(slot, kind){
  if (slot < 0 || !SULT_DEF[kind]) return false;
  sult.slot = slot; sult.kind = kind;
  syncSuperUltBtn();
  const nm = escNm(realName(slot)), d = SULT_DEF[kind];
  allSayFx('🎁 ' + nm + ' 抽中 ' + d.icon + d.name);
  try { if (slot === mySlot) Snd.fanfare(); else Snd.eliteReady(); } catch (e) {}
  return true;
}

function updateSuperUltHost(dt){
  if (phase !== 'play') return;
  /* 蓝龟壳延迟轰炸队列 */
  for (let i = sultShellJobs.length - 1; i >= 0; i--){
    const j = sultShellJobs[i]; j.t -= dt;
    if (j.t > 0) continue;
    sultShellJobs.splice(i, 1);
    shellExplodeAt(j.x, j.z, j.by);
  }
  if (sult.slot >= 0 && (!cities[sult.slot] || !cities[sult.slot].alive)){
    sult.slot = -1; sult.kind = ''; syncSuperUltBtn();
  }
  if (elapsed >= sult.nextAt){
    sult.nextAt += 60;
    if (sult.slot < 0){
      const cand = [];
      for (const k in humanSlots) if (cities[+k] && cities[+k].alive) cand.push(+k);
      if (!cand.length) for (let i = 0; i < N; i++) if (cities[i] && cities[i].alive) cand.push(i);
      if (cand.length){
        const holder = cand[Math.floor(Math.random() * cand.length)];
        const kind = SULT_KEYS[Math.floor(Math.random() * SULT_KEYS.length)];
        grantSuperUlt(holder, kind);
      }
    }
  }
}

function shellExplodeAt(x, z, by){
  allFxFx({ kind: 'sultBurst', sk: 'sShell', x: x, z: z });
  textPopWorld(x, z, '🐢💥', '#7dd3fc', 18);
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || e.abducted || e.faction === by) continue;
    const d = Math.hypot(e.x - x, e.z - z);
    if (d <= 2.8){
      e.hp -= 62; e.hitT = 0.2;
      if (e.hp <= 0) killEntity(e, by);
      else pushEntityOut(e, e.x - x, e.z - z, 2.4);
    }
  }
}

function castSuperUlt(slot, kind){
  if (sult.slot !== slot || sult.kind !== kind) return false;
  sult.slot = -1; sult.kind = '';
  syncSuperUltBtn();
  const nm = escNm(realName(slot)), d = SULT_DEF[kind];
  allSayFx(d.icon + ' ' + nm + ' 發動 ' + d.name);

  if (kind === 'sFreeze'){
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (!e.alive || e.abducted || e.faction === slot) continue;
      e.frozen = Math.max(e.frozen || 0, 5.5);
    }
    for (let i = 0; i < 9; i++){
      const a = i * 0.698, r = 3 + (i % 3) * 6.5, fx = Math.cos(a) * r, fz = Math.sin(a) * r;
      allFxFx({ kind: 'sultBurst', sk: 'sFreeze', x: fx, z: fz });
    }
    textPopWorld(0, 0, '❄️ 全圖凍結！', '#8be9ff', 22);
  } else if (kind === 'sThunder'){
    let hitN = 0;
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (!e.alive || e.abducted || e.faction === slot) continue;
      e.shrinkT = 8.0; e.stunT = Math.max(e.stunT || 0, 0.8);
      if (hitN < 10 && i % Math.max(1, Math.floor(entities.length / 10)) === 0){
        allFxFx({ kind: 'sultBurst', sk: 'sThunder', x: e.x, z: e.z }); hitN++;
      }
    }
    try { flashScreen(true); } catch (e) {}
    try { Snd.bolt(); } catch (e) {}
  } else if (kind === 'sShell'){
    const foes = [];
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (e.alive && !e.abducted && e.faction !== slot) foes.push(e);
    }
    for (let k = 0; k < 10; k++){
      const tgt = foes.length ? foes[Math.floor(Math.random() * foes.length)] : null;
      const tx = tgt ? tgt.x + (Math.random() - 0.5) * 2.2 : (Math.random() - 0.5) * R;
      const tz = tgt ? tgt.z + (Math.random() - 0.5) * 2.2 : (Math.random() - 0.5) * R;
      sultShellJobs.push({ t: 0.55 + k * 0.3, x: tx, z: tz, by: slot });
    }
    textPopWorld(0, 0, '🐢 藍龜殼出動！', '#7dd3fc', 22);
  } else if (kind === 'sBanana'){
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (!e.alive || e.abducted || e.faction === slot) continue;
      e.slipT = Math.max(e.slipT || 0, 5.5);
    }
    for (let i = 0; i < 8; i++){
      const a = i * 0.785 + 0.3, r = 4 + (i % 3) * 5.5;
      allFxFx({ kind: 'sultBurst', sk: 'sBanana', x: Math.cos(a) * r, z: Math.sin(a) * r });
    }
    textPopWorld(0, 0, '🍌 香蕉皮溜冰場！', '#ffe135', 22);
  } else if (kind === 'sInk'){
    sult.inkUntil = elapsed + 6.5; sult.inkBy = slot;
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (!e.alive || e.abducted || e.faction === slot) continue;
      e.slipT = Math.max(e.slipT || 0, 2.2);
    }
    allFxFx({ kind: 'sultBurst', sk: 'sInk', x: 0, z: 0 });
    textPopWorld(0, 0, '🦑 墨魚汁狂噴！', '#d8b4fe', 22);
  }
  return true;
}

function applySuperUltSnap(a){
  if (!Array.isArray(a)) return;
  const prevSlot = sult.slot, prevKind = sult.kind;
  const ns = (typeof a[0] === 'number') ? a[0] : -1, nk = a[1] || '', ir = +a[2] || 0;
  if (ns >= 0 && (ns !== prevSlot || nk !== prevKind)){
    sult.slot = ns; sult.kind = nk;
    const d = SULT_DEF[nk];
    if (d){
      const msg = (ns === mySlot ? '🎁 <b>你抽中超級大招</b>' : '🎁 超級大獎：' + escNm(realName(ns)) + ' 抽中') + '【' + d.icon + d.name + '】！';
      say(msg);
      try { if (ns === mySlot) Snd.fanfare(); else Snd.eliteReady(); } catch (e) {}
    }
  } else {
    sult.slot = ns; sult.kind = nk;
  }
  sult.inkUntil = ir > 0 ? (elapsed + ir) : 0;
  syncSuperUltBtn();
}

/* 墨魚汁墨點（撳 5 下即刻抹走，或者等時間過） */
(function initInkBlots(){
  const io = $('inkOverlay'); if (!io) return;
  const pos = [[-4, -6], [40, -8], [-8, 32], [42, 34], [16, 12], [4, 60]];
  for (let i = 0; i < pos.length; i++){
    const b = document.createElement('div'); b.className = 'inkBlot';
    b.style.left = pos[i][0] + '%'; b.style.top = pos[i][1] + '%';
    b.style.animationDelay = (i * 0.07) + 's';
    const wipe = function(ev){ ev.stopPropagation(); b.classList.add('wiped'); Snd.click(); };
    b.addEventListener('pointerdown', wipe);
    io.appendChild(b);
  }
})();
function updateInkOverlay(){
  const io = $('inkOverlay'); if (!io) return;
  const active = phase === 'play' && sult.inkUntil > elapsed && sult.inkBy >= 0 && sult.inkBy !== mySlot;
  if (active){
    if (!inkShownOn){
      inkShownOn = true;
      io.querySelectorAll('.inkBlot').forEach(function(b){ b.classList.remove('wiped'); });
      io.classList.remove('hide');
      Snd.weird();
    }
  } else if (inkShownOn){
    inkShownOn = false;
    io.classList.add('hide');
  }
}

/* ================= 5 種怪趣隨機事件 ================= */
const WEIRD_DEF = {
  ufo:     { icon: '🛸', title: 'UFO 吸人傳送！', sub: '吸走嘅兵過幾秒會從另一處掉返嚟（仲可能變強！）' },
  zombie:  { icon: '🧟', title: '殭屍夜襲！', sub: '殭屍見兵就咬！一齊圍剿佢可以爆出金幣！' },
  meteor:  { icon: '☄️', title: '瘋狂隕石雨！', sub: '紅圈快啲閃！爆炸震飛敵我小兵（唔傷城堡）' },
  tornado: { icon: '🌪️', title: '大龍捲風亂吹！', sub: '捲起啲兵拋去遠處，陣型大亂！' },
  chicken: { icon: '🐥', title: '暴走小黃雞！', sub: '小黃雞橫衝直撞嚇人打滑，仲生金蛋俾你執！' }
};
const WEIRD_KEYS = ['ufo', 'zombie', 'meteor', 'tornado', 'chicken'];
const weirdState = { next: 24, bannerKind: '', bannerUntil: 0, lastKind: '', bannerSeq: 0 };
let zombies = [], ufos = [], tornadoes = [], chickens = [], meteors = [];
let nextWeirdId = 1;
const meteorShower = { left: 0, cd: 0 };
const weirdGroup = new THREE.Group(); scene.add(weirdGroup);
const weirdMeshes = new Map();
const weirdGuest = { zb: [], uf: [], wt: [], ck: [], mt: [] };
let lastWeirdBs = 0, ufoReturnedCount = 0;

/* --- 共用 primitive 材質（唔逐個 dispose，整場重用） --- */
const wmMat = {
  ufoBody: new THREE.MeshLambertMaterial({ color: 0xb8c4d6 }),
  ufoRim: new THREE.MeshBasicMaterial({ color: 0x5ef2e8 }),
  ufoDome: new THREE.MeshBasicMaterial({ color: 0x9ff6ff, transparent: true, opacity: 0.45 }),
  ufoBeam: new THREE.MeshBasicMaterial({ color: 0x5ef2e8, transparent: true, opacity: 0.19, side: THREE.DoubleSide, depthWrite: false }),
  zbSkin: new THREE.MeshLambertMaterial({ color: 0x74d168 }),
  zbShirt: new THREE.MeshLambertMaterial({ color: 0x4b6b52 }),
  zbPants: new THREE.MeshLambertMaterial({ color: 0x3b3b58 }),
  zbEye: new THREE.MeshBasicMaterial({ color: 0xff3b3b }),
  torBody: new THREE.MeshBasicMaterial({ color: 0xd8e6f2, transparent: true, opacity: 0.5, side: THREE.DoubleSide, depthWrite: false }),
  torCore: new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.35, side: THREE.DoubleSide, depthWrite: false }),
  ckBody: new THREE.MeshLambertMaterial({ color: 0xffd93b }),
  ckBeak: new THREE.MeshLambertMaterial({ color: 0xff8c1a }),
  ckRed: new THREE.MeshLambertMaterial({ color: 0xff3b3b }),
  dark: new THREE.MeshBasicMaterial({ color: 0x1a1a24 }),
  metWarn: new THREE.MeshBasicMaterial({ color: 0xff4d4d, transparent: true, opacity: 0.85, side: THREE.DoubleSide, depthWrite: false }),
  metFill: new THREE.MeshBasicMaterial({ color: 0xff5a3c, transparent: true, opacity: 0.26, side: THREE.DoubleSide, depthWrite: false }),
  metRock: new THREE.MeshLambertMaterial({ color: 0x6b4f3a, emissive: 0x5a1c00 })
};
const weirdProto = {};
function buildWeirdMesh(kind){
  if (!weirdProto[kind]){
    const g = new THREE.Group();
    if (kind === 'ufo'){
      const body = new THREE.Mesh(new THREE.CylinderGeometry(1.25, 0.78, 0.46, 24), wmMat.ufoBody); g.add(body);
      const rim = new THREE.Mesh(new THREE.TorusGeometry(1.12, 0.11, 8, 28), wmMat.ufoRim); rim.rotation.x = Math.PI / 2; rim.position.y = -0.06; g.add(rim);
      const dome = new THREE.Mesh(new THREE.SphereGeometry(0.72, 18, 12, 0, Math.PI * 2, 0, Math.PI / 2), wmMat.ufoDome); dome.position.y = 0.2; g.add(dome);
      const beam = new THREE.Mesh(new THREE.ConeGeometry(2.9, 6.4, 24, 1, true), wmMat.ufoBeam.clone()); beam.position.y = -3.2; g.add(beam);
      g.position.y = 6.6;
    } else if (kind === 'zombie'){
      const legs = new THREE.Mesh(new THREE.BoxGeometry(0.46, 0.36, 0.34), wmMat.zbPants); legs.position.y = 0.18; g.add(legs);
      const shirt = new THREE.Mesh(new THREE.BoxGeometry(0.56, 0.52, 0.42), wmMat.zbShirt); shirt.position.y = 0.58; g.add(shirt);
      const head = new THREE.Mesh(new THREE.BoxGeometry(0.52, 0.5, 0.5), wmMat.zbSkin); head.position.y = 1.1; g.add(head);
      for (let s = -1; s <= 1; s += 2){
        const eye = new THREE.Mesh(new THREE.BoxGeometry(0.1, 0.1, 0.04), wmMat.zbEye); eye.position.set(s * 0.13, 1.14, 0.26); g.add(eye);
        const arm = new THREE.Mesh(new THREE.BoxGeometry(0.15, 0.15, 0.5), wmMat.zbSkin); arm.position.set(s * 0.36, 0.68, 0.26); g.add(arm);
      }
      g.scale.setScalar(0.95);
    } else if (kind === 'tornado'){
      /* 留空 Group：clone(true) 會 JSON 化 userData，live Mesh 參照要喺實例上先建 */
    } else if (kind === 'chicken'){
      const body = new THREE.Mesh(new THREE.SphereGeometry(0.95, 18, 14), wmMat.ckBody); body.position.y = 0.98; body.scale.set(1, 0.92, 1.08); g.add(body);
      const head = new THREE.Mesh(new THREE.SphereGeometry(0.56, 16, 12), wmMat.ckBody); head.position.set(0, 1.85, 0.58); g.add(head);
      const beak = new THREE.Mesh(new THREE.ConeGeometry(0.2, 0.45, 10), wmMat.ckBeak); beak.rotation.x = Math.PI / 2; beak.position.set(0, 1.8, 1.18); g.add(beak);
      const comb = new THREE.Mesh(new THREE.SphereGeometry(0.2, 8, 8), wmMat.ckRed); comb.position.set(0, 2.42, 0.56); g.add(comb);
      for (let s = -1; s <= 1; s += 2){
        const eye = new THREE.Mesh(new THREE.SphereGeometry(0.1, 8, 8), wmMat.dark); eye.position.set(s * 0.4, 1.98, 0.86); g.add(eye);
        const wing = new THREE.Mesh(new THREE.SphereGeometry(0.42, 10, 8), wmMat.ckBody); wing.scale.set(0.45, 1, 1.2); wing.position.set(s * 0.9, 1.0, 0); g.add(wing);
      }
    } else if (kind === 'meteor'){
      const ring = new THREE.Mesh(new THREE.RingGeometry(0.86, 1, 36), wmMat.metWarn); ring.rotation.x = -Math.PI / 2; ring.position.y = GROUND + 0.1; g.add(ring);
      const fill = new THREE.Mesh(new THREE.CircleGeometry(1, 36), wmMat.metFill.clone()); fill.rotation.x = -Math.PI / 2; fill.position.y = GROUND + 0.09; g.add(fill);
      const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.85, 0), wmMat.metRock); rock.position.y = 10; g.add(rock);
    }
    weirdProto[kind] = g;
  }
  const inst = weirdProto[kind].clone(true);
  if (kind === 'tornado'){
    const tw = makeTwisterParts(2.25, 7.2);
    for (let i = 0; i < tw.all.length; i++) inst.add(tw.all[i]);
    inst.userData.tornadoParts = tw;
  }
  weirdGroup.add(inst);
  return inst;
}

function updateWeirdVisuals(dt, now){
  const used = {};
  const syncOne = function(key, kind, x, y, z, rot, extra){
    used[key] = true;
    let m = weirdMeshes.get(key);
    if (!m){ m = buildWeirdMesh(kind); weirdMeshes.set(key, m); }
    m.position.set(x, y, z);
    if (rot !== undefined) m.rotation.y = rot;
    if (kind === 'ufo'){
      m.rotation.y = now * 0.0016;
      m.position.y = y + Math.sin(now * 0.003 + x) * 0.35;
      if (m.children[3]) m.children[3].material.opacity = 0.16 + 0.08 * Math.sin(now * 0.009);
    } else if (kind === 'zombie'){
      m.position.y = y + Math.abs(Math.sin(now * 0.011 + x * 3)) * 0.12;
      m.rotation.z = Math.sin(now * 0.01 + z) * 0.12;
    } else if (kind === 'tornado'){
      const tw = m.userData.tornadoParts;
      if (tw){
        const tt = now * 0.001;
        for (let i = 0; i < tw.layers.length; i++) tw.layers[i].rotation.y = tt * (7 + i * 0.7);
        for (let i = 0; i < tw.ribbons.length; i++) tw.ribbons[i].rotation.y = -tt * (5 + i * 1.1);
        tw.dust.rotation.z = tt * 3.2;
        for (let i = 0; i < tw.debris.length; i++){
          const d = tw.debris[i], a = d.a + tt * (5 - d.y * 0.35);
          d.m.position.set(Math.cos(a) * d.r, d.y + Math.sin(tt * 4 + i) * 0.16, Math.sin(a) * d.r);
          d.m.rotation.x += dt * 8; d.m.rotation.y += dt * 6;
        }
      }
      m.position.x += Math.sin(now * 0.004 + (extra || 0)) * 0.18;
    } else if (kind === 'chicken'){
      m.position.y = y + Math.abs(Math.sin(now * 0.016 + x)) * 0.28;
    } else if (kind === 'meteor'){
      const prog = Math.max(0, Math.min(1, extra || 0));
      if (m.children[2]){ m.children[2].position.y = 12 * (1 - prog) + 0.4; m.children[2].rotation.x += dt * 6; m.children[2].rotation.z += dt * 5; }
      if (m.children[1]) m.children[1].scale.setScalar(Math.max(0.05, prog) * 2.55);
      if (m.children[0]) m.children[0].scale.setScalar(2.55);
    }
  };

  if (netRole === 'guest'){
    const lk = 1 - Math.exp(-dt * 14);
    for (let i = 0; i < weirdGuest.uf.length; i++){ const u = weirdGuest.uf[i]; u.x += (u.tx - u.x) * lk; u.z += (u.tz - u.z) * lk; syncOne('u' + u.id, 'ufo', u.x, 6.6, u.z); }
    for (let i = 0; i < weirdGuest.zb.length; i++){ const z = weirdGuest.zb[i]; z.x += (z.tx - z.x) * lk; z.z += (z.tz - z.z) * lk; syncOne('z' + z.id, 'zombie', z.x, GROUND, z.z, z.face); }
    for (let i = 0; i < weirdGuest.wt.length; i++){ const t = weirdGuest.wt[i]; t.x += (t.tx - t.x) * lk; t.z += (t.tz - t.z) * lk; syncOne('t' + t.id, 'tornado', t.x, GROUND, t.z, undefined, t.id); }
    for (let i = 0; i < weirdGuest.ck.length; i++){ const c = weirdGuest.ck[i]; c.x += (c.tx - c.x) * lk; c.z += (c.tz - c.z) * lk; syncOne('c' + c.id, 'chicken', c.x, GROUND, c.z, c.rot); }
    for (let i = 0; i < weirdGuest.mt.length; i++){ const m = weirdGuest.mt[i]; m.prog += (m.tprog - m.prog) * 0.35; syncOne('m' + m.id, 'meteor', m.x, GROUND, m.z, undefined, m.prog); }
  } else {
    for (let i = 0; i < ufos.length; i++) syncOne('u' + ufos[i].id, 'ufo', ufos[i].x, 6.6, ufos[i].z);
    for (let i = 0; i < zombies.length; i++) syncOne('z' + zombies[i].id, 'zombie', zombies[i].x, GROUND, zombies[i].z, zombies[i].face);
    for (let i = 0; i < tornadoes.length; i++) syncOne('t' + tornadoes[i].id, 'tornado', tornadoes[i].x, GROUND, tornadoes[i].z, undefined, tornadoes[i].id);
    for (let i = 0; i < chickens.length; i++) syncOne('c' + chickens[i].id, 'chicken', chickens[i].x, GROUND, chickens[i].z, chickens[i].rot);
    for (let i = 0; i < meteors.length; i++) syncOne('m' + meteors[i].id, 'meteor', meteors[i].x, GROUND, meteors[i].z, undefined, meteors[i].t / meteors[i].warn);
  }
  weirdMeshes.forEach(function(m, key){
    if (!used[key]){ weirdGroup.remove(m); weirdMeshes.delete(key); }
  });
}

function clearWeirdAll(){
  zombies = []; ufos = []; tornadoes = []; chickens = []; meteors = [];
  weirdState.bannerKind = ''; weirdState.bannerUntil = 0; weirdState.lastKind = ''; ufoReturnedCount = 0;
  meteorShower.left = 0; meteorShower.cd = 0;
  weirdGuest.zb = []; weirdGuest.uf = []; weirdGuest.wt = []; weirdGuest.ck = []; weirdGuest.mt = [];
  weirdMeshes.forEach(function(m){ weirdGroup.remove(m); });
  weirdMeshes.clear();
  const wb = $('weirdBanner'); if (wb) wb.classList.remove('show');
}

function applyWeirdSnap(we){
  if (!we || typeof we !== 'object') return;
  const mapList = function(arr, oldList, fn){
    const out = [];
    if (Array.isArray(arr)) for (let i = 0; i < arr.length; i++){
      const a = arr[i]; let ex = null;
      for (let k = 0; k < oldList.length; k++) if (oldList[k].id === a[0]){ ex = oldList[k]; break; }
      if (ex){ fn(ex, a); out.push(ex); } else { const o = { id: a[0], x: a[1] / 10, z: a[2] / 10, tx: a[1] / 10, tz: a[2] / 10, prog: 0, tprog: 0 }; fn(o, a); out.push(o); }
    }
    return out;
  };
  weirdGuest.uf = mapList(we.uf, weirdGuest.uf, function(o, a){ o.tx = a[1] / 10; o.tz = a[2] / 10; });
  weirdGuest.zb = mapList(we.zb, weirdGuest.zb, function(o, a){ o.tx = a[1] / 10; o.tz = a[2] / 10; o.hp = a[3]; o.face = a[4]; });
  weirdGuest.wt = mapList(we.wt, weirdGuest.wt, function(o, a){ o.tx = a[1] / 10; o.tz = a[2] / 10; });
  weirdGuest.ck = mapList(we.ck, weirdGuest.ck, function(o, a){ o.tx = a[1] / 10; o.tz = a[2] / 10; o.rot = a[3]; });
  weirdGuest.mt = mapList(we.mt, weirdGuest.mt, function(o, a){ o.x = a[1] / 10; o.z = a[2] / 10; o.tprog = a[3]; });

  weirdState.bannerKind = we.bk || '';
  weirdState.bannerUntil = (we.bt || 0) > 0 ? elapsed + we.bt : 0;
  if (we.bs && we.bs !== lastWeirdBs){
    lastWeirdBs = we.bs;
    try { if (we.bk === 'ufo') Snd.ufo(); else Snd.weird(); } catch (e) {}
  }
}

let summonCueHolder = -1, summonCueSec = 0, summonCueStarts = 0, summonCueTicks = 0;
function updateDevilSecSprite(txt, show){
  if (!devilSecSprite) return;
  devilSecSprite.visible = !!show;
  if (!show || txt === devilSecLastTxt) return;
  devilSecLastTxt = txt;
  const c = devilSecCv, ctx = c.getContext('2d');
  ctx.clearRect(0, 0, c.width, c.height);
  ctx.font = '900 56px sans-serif';
  ctx.textAlign = 'center'; ctx.textBaseline = 'middle';
  ctx.lineWidth = 10; ctx.strokeStyle = 'rgba(28,8,52,0.92)';
  ctx.strokeText(txt, c.width / 2, c.height / 2);
  ctx.fillStyle = '#f3d9ff';
  ctx.fillText(txt, c.width / 2, c.height / 2);
  devilSecTex.needsUpdate = true;
}
function syncSummonUi(){
  const d = devilState;
  const frac = (phase === 'play' && !d.done && !d.active) ? Math.max(0, Math.min(1, d.holdT / DEVIL_HOLD_NEED)) : 0;
  const activeHold = frac > 0.004;
  if (devilZoneRing){
    devilZoneRing.material.color.setHex(0xb56bff);
    devilZoneRing.material.opacity = (phase !== 'play' || d.done) ? 0.10 : (0.30 + frac * 0.45);
  }
  if (devilArcRing){
    devilArcRing.visible = activeHold;
    devilArcRing.geometry.setDrawRange(0, activeHold ? Math.max(1, Math.round(frac * 120)) * 6 : 0);
  }
  if (devilFill){
    devilFill.visible = activeHold;
    if (activeHold){
      const rr = Math.max(0.05, (DEVIL_ZONE_R - 0.5) * frac);
      devilFill.scale.set(rr, rr, 1);
      devilFill.material.opacity = 0.30 + 0.10 * Math.sin(performance.now() / 220);
    }
  }
  updateDevilSecSprite(Math.floor(d.holdT) + 's', activeHold);
}
/* 有人企入召喚圈：全場玩家都聽到提示聲，之後每秒升 key 跳一下 */
function syncSummonCue(){
  const d = devilState;
  if (phase !== 'play' || d.done || d.active || d.holder < 0 || d.holdT < 0.05){
    summonCueHolder = -1; summonCueSec = 0;
    return;
  }
  const sec = Math.floor(d.holdT);
  if (summonCueHolder !== d.holder){
    summonCueHolder = d.holder; summonCueSec = sec; summonCueStarts++;
    try { Snd.summonStart(); } catch (err) {}
    return;
  }
  if (sec > summonCueSec){
    summonCueSec = sec; summonCueTicks++;
    try { Snd.summonTick(Math.min(1, d.holdT / DEVIL_HOLD_NEED)); } catch (err) {}
  } else if (sec < summonCueSec - 1){
    summonCueSec = sec;   /* 圈消退／重置，唔出聲 */
  }
}
window.__SUMMONCUE = function(){ return { start: summonCueStarts, tick: summonCueTicks }; };
function syncWeirdBanner(){
  const wb = $('weirdBanner'); if (!wb) return;
  updateOrderBar();
  const show = phase === 'play' && weirdState.bannerKind && WEIRD_DEF[weirdState.bannerKind] && weirdState.bannerUntil > elapsed;
  wb.classList.toggle('show', !!show);
  if (show && wb.dataset.bk !== weirdState.bannerKind){
    wb.dataset.bk = weirdState.bannerKind;
    const d = WEIRD_DEF[weirdState.bannerKind];
    wb.innerHTML = '<span class="wbIc">' + d.icon + '</span><div><div class="wbT">' + d.title + '</div><div class="wbS">' + d.sub + '</div></div>';
  }
}

function randArenaPos(margin){
  const a = Math.random() * Math.PI * 2, r = Math.random() * (R - (margin || 5));
  return { x: Math.cos(a) * r, z: Math.sin(a) * r };
}

function startWeirdEvent(kind){
  if (!WEIRD_DEF[kind]) return false;
  weirdState.bannerKind = kind;
  weirdState.bannerUntil = elapsed + 4.6;
  weirdState.lastKind = kind;
  weirdState.bannerSeq++;
  syncWeirdBanner();
  try { if (kind === 'ufo') Snd.ufo(); else Snd.weird(); } catch (e) {}

  if (kind === 'ufo'){
    for (let i = 0; i < 2; i++){
      const p = randArenaPos(8), t = randArenaPos(8);
      ufos.push({ id: nextWeirdId++, x: p.x, z: p.z, tx: t.x, tz: t.z, life: 14, cd: 0.7, rt: 0.15 });
    }
  } else if (kind === 'zombie'){
    for (let k = 0; k < 4; k++){
      const p = randArenaPos(7);
      ringFx(p.x, p.z, 0x86efac, 2.8, 0.7);
      for (let j = 0; j < 4; j++){
        const a = Math.random() * 6.28;
        zombies.push({ id: nextWeirdId++, x: p.x + Math.cos(a) * 0.9, z: p.z + Math.sin(a) * 0.9, hp: 62, maxHp: 62, face: a, biteCd: 0.3 + Math.random() * 0.5, life: 24 });
      }
    }
    allSayFx('🧟 <b>殭屍夜襲</b>');
  } else if (kind === 'meteor'){
    meteorShower.left = 9.0; meteorShower.cd = 0.05;
  } else if (kind === 'tornado'){
    for (let i = 0; i < 2; i++){
      const p = randArenaPos(9); let a = Math.random() * 6.28; const pe = entities.filter(function(e){ return e.alive && !e.abducted; }); if (pe.length && Math.random() < 0.85){ const e0 = pe[Math.floor(Math.random()*pe.length)]; a = Math.atan2(e0.z - p.z, e0.x - p.x); } tornadoes.push({ id: nextWeirdId++, x: p.x, z: p.z, vx: Math.cos(a) * 3.8, vz: Math.sin(a) * 3.8, life: 13 });
    }
  } else if (kind === 'chicken'){
    for (let i = 0; i < 3; i++){
      const p = randArenaPos(10), a = Math.random() * 6.28;
      chickens.push({ id: nextWeirdId++, x: p.x, z: p.z, rot: a, life: 14, eggCd: 1.0 + i * 0.6, bumpCd: 0.4, turnCd: 0.8 });
    }
  }
  return true;
}

function updateWeirdHost(dt){
  if (phase !== 'play') return;
  if (elapsed >= weirdState.next){
    weirdState.next = elapsed + 28 + Math.random() * 8;
    const pool = WEIRD_KEYS.filter(function(k){ return k !== weirdState.lastKind; });
    startWeirdEvent(pool[Math.floor(Math.random() * pool.length)]);
  }

  /* 1) UFO 吸人 + 傳送回返 */
  for (let i = ufos.length - 1; i >= 0; i--){
    const u = ufos[i]; u.life -= dt; u.rt -= dt; u.cd -= dt;
    if (u.life <= 0){ allFxFx({ kind: 'ufoZap', x: u.x, z: u.z }); ufos.splice(i, 1); continue; }
    const dx = u.tx - u.x, dz = u.tz - u.z, d = Math.hypot(dx, dz);
    if (d < 1.2 || u.rt <= 0){
      let t = randArenaPos(6);
      if (Math.random() < 0.75){ const pe = []; for (let q = 0; q < entities.length; q++) if (entities[q].alive && !entities[q].abducted) pe.push(entities[q]); if (pe.length){ const e0 = pe[Math.floor(Math.random() * pe.length)]; t = { x: e0.x + (Math.random() - 0.5) * 3, z: e0.z + (Math.random() - 0.5) * 3 }; } }
      u.tx = t.x; u.tz = t.z; u.rt = 2.0 + Math.random() * 1.4;
    }
    else { u.x += dx / d * 6.8 * dt; u.z += dz / d * 6.8 * dt; }
    if (u.cd <= 0){
      u.cd = 1.55;
      let n = 0;
      for (let j = 0; j < entities.length && n < 4; j++){
        const e = entities[j];
        if (!e.alive || e.abducted || e.swirl) continue;
        if (Math.hypot(e.x - u.x, e.z - u.z) <= 3.5){
          e.abducted = true; e.abductT = 5.0 + Math.random() * 1.5; e.target = null; n++;
        }
      }
      if (n){ u.cd = 1.55; allFxFx({ kind: 'ufoZap', x: u.x, z: u.z }); try { Snd.ufo(); } catch (e) {} } else u.cd = 0.32;
    }
  }
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (e.alive && e.abducted){
      e.abductT -= dt;
      if (e.abductT <= 0){
        const p = randArenaPos(5.5);
        e.abducted = false; ufoReturnedCount++; e.x = p.x; e.z = p.z; e.gx = p.x; e.gz = p.z; e.pop = 0.02; e.stunT = 0.55;
        if (Math.random() < 0.3) e.rageT = 6;
        allFxFx({ kind: 'ufoZap', x: p.x, z: p.z });
        if (Math.random() < 0.5) textPopWorld(p.x, p.z, e.rageT > 0 ? '👽 外星強化！' : '🛸 傳送返嚟！', '#7ef9ff', 13);
      }
    }
  }

  /* 2) 殭屍咬兵 + 兵圍剿反擊 */
  for (let i = zombies.length - 1; i >= 0; i--){
    const z = zombies[i];
    z.life -= dt; z.biteCd -= dt;
    if (z.life <= 0){
      sparkBurst(z.x, 0.5, z.z, 0x86efac, 6);
      zombies.splice(i, 1); continue;
    }
    let best = null, bd = 1e9;
    for (let j = 0; j < entities.length; j++){
      const e = entities[j];
      if (!e.alive || e.abducted || e.swirl) continue;
      const dx = e.x - z.x, dz = e.z - z.z, d2 = dx * dx + dz * dz;
      if (d2 < bd){ bd = d2; best = e; }
    }
    if (best){
      const d = Math.sqrt(bd);
      z.face = Math.atan2(best.x - z.x, best.z - z.z);
      if (d > 0.85){
        const mv = Math.min(d - 0.8, 2.6 * dt);
        slideMove(z, z.x + Math.sin(z.face) * mv, z.z + Math.cos(z.face) * mv);
      } else if (z.biteCd <= 0){
        z.biteCd = 0.95;
        best.hp -= 11; best.hitT = 0.2;
        if (Math.random() < 0.35) best.slipT = Math.max(best.slipT || 0, 0.9);
        if (best.hp <= 0) killEntity(best, -1);
      }
      /* 周圍士兵自動圍毆殭屍 */
      if (z.life > 0){
        for (let j = 0; j < entities.length; j++){
          const e = entities[j];
          if (!e.alive || e.abducted || e.swirl || e.frozen > 0) continue;
          if (Math.hypot(e.x - z.x, e.z - z.z) < 1.9){
            z.hp -= T[e.type].dmg * e.troops * (e.upg ? e.upg.dmg : 1) * dt * 0.62;
          }
        }
      }
    }
    if (z.hp <= 0){
      const zx = z.x, zz = z.z;
      zombies.splice(i, 1);
      allFxFx({ kind: 'zombiePop', x: zx, z: zz });
      if (netRole !== 'guest') dropOneCoin(zx, zz, 2);
    }
  }

  /* 3) 隕石雨 */
  if (meteorShower.left > 0){
    meteorShower.left -= dt; meteorShower.cd -= dt;
    if (meteorShower.cd <= 0){
      meteorShower.cd = 0.62;
      const p = randArenaPos(5);
      meteors.push({ id: nextWeirdId++, x: p.x, z: p.z, t: 0, warn: 1.5, rad: 2.55 });
    }
  }
  for (let i = meteors.length - 1; i >= 0; i--){
    const m = meteors[i]; m.t += dt;
    if (m.t < m.warn) continue;
    meteors.splice(i, 1);
    allFxFx({ kind: 'meteorBoom', x: m.x, z: m.z });
    for (let j = 0; j < entities.length; j++){
      const e = entities[j];
      if (!e.alive || e.abducted) continue;
      const d = Math.hypot(e.x - m.x, e.z - m.z);
      if (d <= m.rad){
        e.hp -= 26; e.hitT = 0.2;
        if (e.hp <= 0) killEntity(e, -1);
        else { pushEntityOut(e, e.x - m.x, e.z - m.z, 2.3); e.stunT = Math.max(e.stunT || 0, 0.55); }
      }
    }
  }

  /* 4) 大龍捲風 */
  for (let i = tornadoes.length - 1; i >= 0; i--){
    const t = tornadoes[i]; t.life -= dt;
    if (t.life <= 0){ tornadoes.splice(i, 1); continue; }
    t.x += t.vx * dt; t.z += t.vz * dt;
    const rr = Math.hypot(t.x, t.z);
    if (rr > R - 4.5){ const nx = -t.x / rr, nz = -t.z / rr, dot = t.vx * nx + t.vz * nz; t.vx -= 2 * dot * nx; t.vz -= 2 * dot * nz; t.x *= (R - 4.5) / rr; t.z *= (R - 4.5) / rr; }
    for (let j = 0; j < entities.length; j++){
      const e = entities[j];
      if (!e.alive || e.abducted || e.swirl) continue;
      if (Math.hypot(e.x - t.x, e.z - t.z) < 2.8){
        e.swirl = { t: 1.8 + Math.random() * 0.7, ang: Math.atan2(e.z - t.z, e.x - t.x), r: 1.05 + Math.random() * 0.95, tor: t };
      }
    }
  }
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.swirl) continue;
    const sw = e.swirl; sw.t -= dt;
    if (!e.alive){ e.swirl = null; e.airY = 0; continue; }
    const tor = sw.tor;
    if (sw.t <= 0 || !tor || tornadoes.indexOf(tor) < 0){
      const a = Math.random() * Math.PI * 2, dist = 3.5 + Math.random() * 2.5;
      e.swirl = null; e.airY = 0; e.stunT = Math.max(e.stunT || 0, 0.65);
      pushEntityOut(e, Math.cos(a), Math.sin(a), dist);
      e.gx = e.x; e.gz = e.z; e.pop = 0.08;
      continue;
    }
    sw.ang += dt * 10;
    e.x = tor.x + Math.cos(sw.ang) * sw.r;
    e.z = tor.z + Math.sin(sw.ang) * sw.r;
    e.airY = 1.8 + Math.sin(elapsed * 14 + i) * 0.25;
    e.face += dt * 12;
  }

  /* 5) 暴走小黃雞 */
  for (let i = chickens.length - 1; i >= 0; i--){
    const c = chickens[i];
    c.life -= dt; c.turnCd -= dt; c.eggCd -= dt; c.bumpCd -= dt;
    if (c.life <= 0){ chickens.splice(i, 1); continue; }
    if (c.turnCd <= 0){ c.rot += (Math.random() - 0.5) * 2.6; c.turnCd = 0.6 + Math.random() * 0.8; }
    c.x += Math.sin(c.rot) * 8.2 * dt; c.z += Math.cos(c.rot) * 8.2 * dt;
    const rr = Math.hypot(c.x, c.z);
    if (rr > R - 3.5){
      const inward = Math.atan2(-c.x, -c.z);
      c.rot = inward + (Math.random() - 0.5) * 0.9;
      c.x *= (R - 3.5) / rr; c.z *= (R - 3.5) / rr;
    }
    if (c.eggCd <= 0){
      c.eggCd = 2.7;
      if (netRole !== 'guest'){ dropOneCoin(c.x, c.z, 3); allFxFx({ kind: 'chickEgg', x: c.x, z: c.z }); }
    }
    if (c.bumpCd <= 0){
      let hit = false;
      for (let j = 0; j < entities.length; j++){
        const e = entities[j];
        if (!e.alive || e.abducted || e.swirl) continue;
        if (Math.hypot(e.x - c.x, e.z - c.z) < 1.85){
          e.slipT = Math.max(e.slipT || 0, 2.2); e.stunT = 0; hit = true;
          pushEntityOut(e, e.x - c.x, e.z - c.z, 1.2);
        }
      }
      if (hit){
        c.bumpCd = 0.65;
        ringFx(c.x, c.z, 0xffd93b, 2.6, 0.4);
        textPopWorld(c.x, c.z, '🐥 咕咕咕！', '#ffe066', 14);
        try { Snd.taunt(); } catch (e) {}
      }
    }
  }
}

let chosenPlayers = 10;
function init(){
  endInfo = null; deaths.length = 0; myDeadNotified = false;
  const __t0 = performance.now();
  clearWorld();
  if (netRole === 'offline'){ mySlot = 0; humanSlots = { 0: true }; }
  buildLayout(chosenPlayers);
  rebuildArena();
  labelsEl.classList.toggle('dense', N === 10);
  /* 每人開局都將自己主城放喺畫面下方中央，唔使自己搵 */
  setCamYaw();
  const home = LAY[mySlot >= 0 ? mySlot : 0];
  cam.x = home[0] * 0.62; cam.z = home[1] * 0.62;
  cam.zoom = 0.78;
  clampCam(); applyCamera();
  cities = [];
  NAMES.slice(0, N).forEach(function(name, i){
    const pool = { sword: 6 + (i % 2), arch: 4 + ((i * 2) % 2), pike: 3 + (i % 2) };
    cities.push(addCity({
      id: i, owner: i, home: true, name: name, x: LAY[i][0], z: LAY[i][1],
      pool: pool, rate: AI_RATE, alive: true,
      aiTimer: 1.2 + i * 0.28, hp: HP_KINGDOM, maxHp: HP_KINGDOM, sallyCd: 0, lastHit: 0
    }));
  });
  for (const s in humanSlots){
    if (cities[+s]){ cities[+s].rate = PLAYER_RATE; cities[+s].pool = { sword: 6, arch: 5, pike: 3 }; }
  }
  NLAY.forEach(function(p, k){
    cities.push(addCity({
      id: N + k, owner: -1, home: false, name: '中立城', x: p[0], z: p[1],
      pool: { militia: 7 }, rate: NEUT_RATE, alive: true, aiTimer: 0,
      hp: HP_NEUTRAL, maxHp: HP_NEUTRAL, sallyCd: 0, lastHit: 0
    }));
  });
  if (netRole !== 'offline'){
    for (let i = 0; i < N; i++){
      if (!humanSlots[i] && cities[i]){
        const c = cities[i];
        c.alive = false; c.hp = 0; c.rate = 0; c.pool = emptyPool();
      }
    }
  }
  cities.forEach(function(c){ paintCity(c); applyEmptyHomeVisual(c); });
  humanAtStart = countHumanKingdoms();
  prevHumanSlotsLive = {};
  for (const s in humanSlots) prevHumanSlotsLive[+s] = true;

  elapsed = 0; timeLeft = ROUND; deathMatch = false; over = false; running = false; syncDeathMatchUi();
  phase = 'ready'; countT = 0; countShown = '';
  curTarget = null; lastPill = ''; demoNext = 1.0; demoOrderNext = 3.0;
  selectedGid = null; selGids = []; cmdDrag = null; drag = null; pinch = null; hitShake = 0;
  factionDeaths = []; devilState = { done: false, active: false, owner: -1, holder: -1, holdT: 0, life: 0, deathBase: 0, eid: -1 };
  devilFall = 0; skyDark = 0;
  for (let i = 0; i < devilBolts.length; i++) scene.remove(devilBolts[i].m);
  devilBolts.length = 0;
  orderFocus = null; $('orderBar').className = ''; $('orderBar')._txt = '';
  $('selbox').style.display = 'none';
  updateSqChip();
  SKs.length = 0; elites.length = 0;
  capWarned = false; lastCapMsg = -99;
  stats = { spawns: 0, holds: 0, kills: 0, captures: 0 };
  $('over').classList.add('hide');
  $('count').classList.add('hide');
  $('start').classList.remove('hide');
  stage.classList.remove('danger');
  lastPill = '';
  syncHud(); updateCards(); updatePill();
  window.__lastInitMs = +(performance.now() - __t0).toFixed(1);
}

function startCountdown(){
  $('start').classList.add('hide');
  phase = 'count';
  countT = 3.4; countShown = '';
  $('count').classList.remove('hide');
  $('countTxt').textContent = '3';
}

function tickCountdown(dt){
  countT -= dt;
  let txt;
  if (countT > 2.4) txt = '3';
  else if (countT > 1.4) txt = '2';
  else if (countT > 0.4) txt = '1';
  else txt = '開戰!';
  if (txt !== countShown){
    countShown = txt;
    const el = $('countTxt');
    el.textContent = txt;
    el.classList.remove('pulse');
    void el.offsetWidth;
    el.classList.add('pulse');
    if (txt === '開戰!') Snd.go(); else Snd.tick();
  }
  if (countT <= 0){
    $('count').classList.add('hide');
    phase = 'play'; running = true; over = false;
    humanAtStart = countHumanKingdoms();
    syncNoAIHost();
    if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot() });
  }
}

/* ================= 輸入：簡化為「單指移圖／撳兵團再撳目的地／拖兵團預覽」 ================= */
const ptrs = new Map();

function pxToWorld(){ return (FIT_HALF_W * 2) / (cam.zoom * Math.max(1, cw)); }
function zoomAt(newZoom, midX, midY){
  const z0 = cam.zoom;
  const z1 = Math.max(ZOOM_MIN, Math.min(ZOOM_MAX, newZoom));
  if (z1 === z0) return;
  const w0 = (FIT_HALF_W * 2) / (z0 * Math.max(1, cw)), w1 = (FIT_HALF_W * 2) / (z1 * Math.max(1, cw));
  const ox = midX - cw / 2, oy = midY - ch / 2;
  panCam(-ox, -oy, w0 - w1);
  cam.zoom = z1;
  clampCam(); applyCamera();
}
const raycaster = new THREE.Raycaster();
const groundPlane = new THREE.Plane(new THREE.Vector3(0, 1, 0), 0);
function screenToGround(clientX, clientY){
  const r = cv.getBoundingClientRect();
  const px = clientX - r.left, py = clientY - r.top;
  const nx = (px / r.width) * 2 - 1;
  const ny = -((py / r.height) * 2 - 1);
  raycaster.setFromCamera({ x: nx, y: ny }, camera);
  return raycaster.ray.intersectPlane(groundPlane, new THREE.Vector3());
}
function localXY(clientX, clientY){
  const r = cv.getBoundingClientRect();
  return { x: clientX - r.left, y: clientY - r.top };
}
function pickPlayerSquad(px, py){
  let best = null, bd = 1e9;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.kind !== 'player' || g.owner !== mySlot || g.dead || !g.entities.length) continue;
    for (let j = 0; j < g.entities.length; j++){
      const e = g.entities[j];
      if (!e.alive) continue;
      const p = project(e.x, 0.45, e.z);
      const d = Math.hypot(p.x - px, p.y - py);
      if (e.devil){
        const dr = Math.max(58, 50 * cam.zoom);
        if (d < dr && d * 0.5 < bd){ bd = d * 0.5; best = g; }
      } else {
        const r = Math.max(23, Math.min(30, 26 * cam.zoom));
        if (d < r && d < bd){ bd = d; best = g; }
      }
    }
  }
  return best;
}
function findTapEnemy(wx, wz){
  let best = null, bd = 1.1 * SC;
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (!cityTargetable(c, mySlot)) continue;
    const d = Math.hypot(c.x - wx, c.z - wz);
    if (d < bd){ bd = d; best = { type: 'city', id: c.id }; }
  }
  if (best) return best;
  bd = 0.6 * SC;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.owner < 0 || g.owner === mySlot || g.kind === 'defend') continue;
    const d = Math.hypot(g.x - wx, g.z - wz);
    if (d < bd){ bd = d; best = { type: 'group', id: g.id }; }
  }
  return best;
}
function handleMapTap(clientX, clientY){
  if (phase !== 'play' || !cities[mySlot].alive) return;
  const p = screenToGround(clientX, clientY);
  if (!p) return;
  if (aimSpell){ castSpellAt(p.x, p.z); return; }
  if (aimTower){ tryBuildTowerAt(p.x, p.z); return; }
  if (aimWall){ say('🧱 按住拖出方向'); return; }
  const sels = selectedGroups();
  if (sels.length){
    const enemy = findTapEnemy(p.x, p.z);
    netCmd({ c: sels.length > 1 ? 'orderMulti' : 'order', gid: sels[0].id,
             gids: sels.map(function(g){ return g.id; }), x: p.x, z: p.z, explicit: enemy || null });
    updatePill(); updateOrderBar();
    return;
  }
  const myTower = pickTowerAt(p.x, p.z, mySlot);
  if (myTower){ openTowerPanel(myTower); return; }
  const me = cities[mySlot];
  const rp = rallyOf(mySlot);
  if (Math.hypot(p.x - me.x, p.z - me.z) < 1.7 || Math.hypot(p.x - rp.x, p.z - rp.z) < 1.7){
    netCmd({ c: 'rally', slot: mySlot });
    say('⚑ <b>全軍集結</b>：撳 ★全選 再撳目的地出發！');
    return;
  }
  selectSquad(null);
}

cv.addEventListener('contextmenu', function(e){ e.preventDefault(); });
cv.addEventListener('pointerdown', function(e){
  Snd.ensure();
  ptrs.set(e.pointerId, { x: e.clientX, y: e.clientY });
  try { cv.setPointerCapture(e.pointerId); } catch (err) {}
  const r = cv.getBoundingClientRect();
  if (ptrs.size === 1){
    if (aimWall && phase === 'play'){
      const p0 = screenToGround(e.clientX, e.clientY);
      if (p0){ wallDrag = { sx: p0.x, sz: p0.z }; drag = null; cmdDrag = null; return; }
    }
    const l = localXY(e.clientX, e.clientY);
    const squad = (phase === 'play' && e.button !== 2) ? pickPlayerSquad(l.x, l.y) : null;
    if (squad){
      const inMulti = selGids.length > 1 && selGids.indexOf(squad.id) >= 0;
      if (!inMulti) selectSquad(squad.id);
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false, keepMulti: inMulti };
      drag = null;
    } else {
      drag = { x: e.clientX, y: e.clientY, sx: e.clientX, sy: e.clientY, t: performance.now(), moved: false };
      cmdDrag = null;
    }
  } else if (ptrs.size === 2){
    const a = Array.from(ptrs.values());
    pinch = { d: Math.hypot(a[0].x - a[1].x, a[0].y - a[1].y) || 1, z: cam.zoom,
              mx: (a[0].x + a[1].x) / 2 - r.left, my: (a[0].y + a[1].y) / 2 - r.top };
    cmdDrag = null; drag = null;
  }
});

cv.addEventListener('pointermove', function(e){
  if (!ptrs.has(e.pointerId)) return;
  ptrs.set(e.pointerId, { x: e.clientX, y: e.clientY });
  const r = cv.getBoundingClientRect();
  if (ptrs.size === 2 && pinch){
    const a = Array.from(ptrs.values());
    const d = Math.hypot(a[0].x - a[1].x, a[0].y - a[1].y) || 1;
    const mx = (a[0].x + a[1].x) / 2 - r.left, my = (a[0].y + a[1].y) / 2 - r.top;
    zoomAt(pinch.z * d / pinch.d, mx, my);
    const w = pxToWorld();
    panCam(mx - pinch.mx, my - pinch.my, w);
    pinch.mx = mx; pinch.my = my;
    return;
  }
  if (wallDrag && ptrs.size === 1){
    const p1 = screenToGround(e.clientX, e.clientY);
    if (p1) updateWallPreview(wallDrag.sx, wallDrag.sz, p1.x, p1.z);
    return;
  }
  if (cmdDrag && ptrs.size === 1){
    if (Math.hypot(e.clientX - cmdDrag.sx, e.clientY - cmdDrag.sy) > 8) cmdDrag.moved = true;
    cmdDrag.pt = screenToGround(e.clientX, e.clientY);
    return;
  }
  if (drag && ptrs.size === 1){
    const dx = e.clientX - drag.x, dy = e.clientY - drag.y;
    drag.x = e.clientX; drag.y = e.clientY;
    if (!drag.moved && Math.hypot(e.clientX - drag.sx, e.clientY - drag.sy) > 8) drag.moved = true;
    if (drag.moved) panCam(dx, dy, pxToWorld());
  }
});

function endPtr(e){
  if (!ptrs.has(e.pointerId)) return;
  const p = ptrs.get(e.pointerId);
  ptrs.delete(e.pointerId);
  if (ptrs.size < 2) pinch = null;
  if (ptrs.size > 0) return;
  if (wallDrag){
    const wd = wallDrag; wallDrag = null; hideWallPreview();
    const p1 = screenToGround(p.x, p.y);
    if (p1) tryBuildWallDrag(wd.sx, wd.sz, p1.x, p1.z);
    return;
  }
  if (cmdDrag){
    const cd = cmdDrag; cmdDrag = null;
    const pt = screenToGround(p.x, p.y);
    if (pt && Math.hypot(p.x - cd.sx, p.y - cd.sy) > 8){
      const g0 = findGroup(cd.gid);
      const ids = cd.keepMulti ? selGids.slice() : [cd.gid];
      const enemy = findTapEnemy(pt.x, pt.z);
      if (g0) netCmd({ c: ids.length > 1 ? 'orderMulti' : 'order', gid: cd.gid, gids: ids, x: pt.x, z: pt.z, explicit: enemy || null });
      updatePill();
    }
    /* 單撳兵仔＝選兵（pointerdown 已揀好），絕對唔喺鬆手嗰下偷出多個行軍令 */
    return;
  }
  if (drag){
    const isTap = !drag.moved && (performance.now() - drag.t) < 500;
    drag = null;
    if (isTap) handleMapTap(p.x, p.y);
  }
}
cv.addEventListener('pointerup', endPtr);
cv.addEventListener('pointercancel', function(e){
  if (!ptrs.has(e.pointerId)) return;
  ptrs.delete(e.pointerId);
  if (ptrs.size < 2) pinch = null;
  if (ptrs.size === 0){ cmdDrag = null; drag = null; wallDrag = null; hideWallPreview(); }
});

cv.addEventListener('wheel', function(e){
  e.preventDefault();
  const r = cv.getBoundingClientRect();
  zoomAt(cam.zoom * Math.exp(-e.deltaY * 0.0015), e.clientX - r.left, e.clientY - r.top);
}, { passive: false });

/* ================= 底部三張卡 = 兵種升級（自動出兵之後，玩家只需要控兵＋買升級） ================= */
function countFactionUnits(slot){
  let n = 0;
  for (let i = 0; i < entities.length; i++) if (entities[i].alive && entities[i].faction === slot) n++;
  return n;
}
/* 下一項最值得買嘅升級：揀等級最低嘅屬性（同一級就揀平啲）；全滿回 null */
function nextUpg(slot, k){
  const u = upgOf(slot)[k];
  let best = null;
  for (let i = 0; i < UPG_STAT_IDS.length; i++){
    const s = UPG_STAT_IDS[i], lv = u[s] || 1;
    if (lv >= UPG_MAX) continue;
    const cost = upgCost(slot, k, s);
    if (!best || lv < best.lv || (lv === best.lv && cost < best.cost)) best = { s: s, lv: lv, cost: cost };
  }
  return best;
}
function buyUpgrade(k){
  if (phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive){ Snd.deny(); return false; }
  const nx = nextUpg(mySlot, k);
  if (!nx){ Snd.deny(); say('⭐ <b>' + T[k].name + '</b> 已經全部升到 Lv' + UPG_MAX + ' 滿級'); return false; }
  if (goldOf(mySlot) < nx.cost){
    Snd.deny();
    say('💰 ' + T[k].name + ' ' + UPG_STATS.find(function(x){ return x.id === nx.s; }).name + ' Lv' + (nx.lv + 1) + ' 要 ' + nx.cost + '金');
    return false;
  }
  const ok = netCmd({ c: 'buy', k: k, s: nx.s });
  if (ok){
    const btn = document.querySelector('#upgCards .card[data-t="' + k + '"]');
    if (btn){ btn.classList.remove('hit'); void btn.offsetWidth; btn.classList.add('hit'); }
    if (netRole === 'guest') Snd.upgrade();
  }
  return ok;
}
document.querySelectorAll('#upgCards .card[data-t]').forEach(function(btn){
  const k = btn.dataset.t;
  btn.addEventListener('pointerdown', function(e){
    e.preventDefault();
    e.stopPropagation();
    Snd.ensure();
    if (phase !== 'play'){ Snd.deny(); say('⏳ 開戰中先可以買升級'); return; }
    btn.classList.add('down');
    buyUpgrade(k);
  });
  function release(){ btn.classList.remove('down'); }
  btn.addEventListener('pointerup', release);
  btn.addEventListener('pointercancel', release);
  btn.addEventListener('pointerleave', release);
});

const PN = parseInt((location.search.match(/p=(\d+)/) || [])[1] || '10', 10);
if (PN === 6 || PN === 10) chosenPlayers = PN;
function syncPicks(){
  document.querySelectorAll('.pick').forEach(function(b){
    b.classList.toggle('on', parseInt(b.dataset.n, 10) === chosenPlayers);
  });
}
document.querySelectorAll('.pick').forEach(function(b){
  b.addEventListener('click', function(){
    Snd.ensure(); Snd.click();
    chosenPlayers = parseInt(b.dataset.n, 10);
    syncPicks();
    init();
  });
});
syncPicks();

$('ready').addEventListener('click', function(){
  Snd.ensure();
  Snd.click();
  saveName();
  Music.start();
  if (netRole === 'guest'){ say('等待房主開戰…'); return; }
  netCmd({ c: 'start' });
});

$('taunt').addEventListener('click', function(){
  Snd.ensure();
  if (phase !== 'play') return;
  const faces = ['😂','🔥','👑','😏','🤡','💀'];
  const f = faces[Math.floor(Math.random() * faces.length)];
  popAtIdx(mySlot, f, '#fff');
  Snd.taunt();
  say('<b>你</b>：' + f);
});

$('snd').addEventListener('click', function(){
  Snd.ensure();
  const m = Snd.toggle();
  $('snd').textContent = m ? '🔇' : '🔊';
});

$('ultSprint').addEventListener('click', function(ev){ ev.stopPropagation(); Snd.ensure(); netCmd({ c: 'skill', k: 'sprint' }); });
$('ultGuard').addEventListener('click', function(ev){ ev.stopPropagation(); Snd.ensure(); netCmd({ c: 'skill', k: 'guard' }); });

/* ================= 13 張法術手牌 + Clash Royale 拖卡施法 ================= */
let aimSpell = null, hudAcc = 0;
const magicMenu = $('magicMenu');
let handCards = ['fire', 'ice', 'bolt', 'poison'];
let cardQueue = [];
let cardDrag = null;

function shuffleArr(a){
  for (let i = a.length - 1; i > 0; i--){ const j = Math.floor(Math.random() * (i + 1)), t = a[i]; a[i] = a[j]; a[j] = t; }
  return a;
}
function resetCardHand(){
  handCards = ['fire', 'ice', 'bolt', 'poison'];
  cardQueue = shuffleArr(CARD_POOL.filter(function(k){ return handCards.indexOf(k) < 0; }));
  renderSpellHand(false);
}
function buildCardHTML(k){
  const sp = SPELLS[k], r = RARITY[sp.rar];
  return '<span class="costGem">' + sp.cost + '</span><span class="rarTag">' + r.name + '</span>' +
    '<div class="art"><b>' + sp.icon + '</b></div>' +
    '<span class="stars">' + '★'.repeat(sp.stars) + '</span>' +
    '<span class="nm">' + sp.name + '</span><div class="cdMask"></div>';
}
function renderSpellHand(popIdx){
  const box = $('spellHand'); if (!box) return;
  for (let i = 0; i < 4; i++){
    let b = box.children[i];
    if (!b || b.tagName !== 'BUTTON'){
      b = document.createElement('button'); b.type = 'button'; b.className = 'card scard';
      b.setAttribute('data-idx', i);
      box.appendChild(b);
    }
    b.setAttribute('data-idx', i);
    const k = handCards[i], sp = SPELLS[k];
    if (b.dataset.sp !== k){
      b.dataset.sp = k;
      b.innerHTML = buildCardHTML(k);
      b.className = 'card scard r' + sp.rar;
      if (popIdx === i){ void b.offsetWidth; b.classList.add('cyclePop'); }
    }
    b.title = sp.icon + ' ' + sp.name + '（' + sp.cost + '💰 · ' + RARITY[sp.rar].name + '）— ' + sp.desc + '｜拖落場地施法';
  }
  const nx = cardQueue[0] || CARD_POOL[0];
  const pk = $('nextPeek'); if (pk) pk.textContent = '下張 ' + SPELLS[nx].icon + ' ' + SPELLS[nx].name;
}
function cycleHandKind(k){
  const idx = handCards.indexOf(k);
  if (idx < 0) return;
  /* 用完即係目前 4 張以外隨機抽一張，下面手牌自己會變，唔使手動洗牌 */
  const pool = CARD_POOL.filter(function(x){ return handCards.indexOf(x) < 0; });
  const nx = pool.length ? pool[Math.floor(Math.random() * pool.length)] : CARD_POOL[Math.floor(Math.random() * CARD_POOL.length)];
  handCards[idx] = nx;
  cardQueue = shuffleArr(CARD_POOL.filter(function(x){ return handCards.indexOf(x) < 0; }));
  renderSpellHand(idx);
}
function spellPrecheckLocal(k){
  const sp = SPELLS[k]; if (!sp) return '未知道呢張法術卡';
  const cd = spellCdLeft[mySlot] || 0, g = goldOf(mySlot);
  if (phase !== 'play') return '⏳ 未開戰，暫時放唔到法術';
  if (!cities[mySlot] || !cities[mySlot].alive) return '🏰 你嘅主城已陷落，觀戰中放唔到法術';
  if (cd > 0.05) return '⏳ 法術冷卻中，仲要 ' + cd.toFixed(1) + ' 秒';
  if (g < sp.cost) return '💰 金幣不足：' + sp.icon + ' ' + sp.name + ' 要 ' + sp.cost + '💰（你有 ' + Math.floor(g) + '💰）';
  return '';
}
function updateHandCardsState(){
  const cd = spellCdLeft[mySlot] || 0, g = goldOf(mySlot);
  const box = $('spellHand');
  if (box){
    const btns = box.children;
    for (let i = 0; i < btns.length && i < 4; i++){
      const b = btns[i], k = b.dataset.sp, sp = SPELLS[k]; if (!sp) continue;
      const onCd = cd > 0.05, dis = onCd || g < sp.cost || phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive;
      b.classList.toggle('onCd', onCd);
      b.classList.toggle('dis', dis);
      b.classList.toggle('noG', g < sp.cost);
      b.classList.toggle('aiming', aimSpell === k && !cardDrag);
      const mask = b.querySelector('.cdMask');
      if (mask){ const t = onCd ? cd.toFixed(1) : ''; if (mask.textContent !== t) mask.textContent = t; }
    }
  }
  const ef = $('elixirFill'), en = $('elixirNum');
  if (ef){ const w = Math.min(100, Math.round(g / 25 * 100)) + '%'; if (ef.style.width !== w) ef.style.width = w; }
  if (en){ const t = String(Math.floor(g)); if (en.textContent !== t) en.textContent = t; }
}

/* ---- Clash Royale 由卡片位置直接拖到場地施法 ---- */
const cardGhost = document.createElement('div');
cardGhost.id = 'cardGhost';
document.body.appendChild(cardGhost);
const cardRangeGroup = new THREE.Group();
const cardRangeFill = new THREE.Mesh(new THREE.CircleGeometry(1, 64), new THREE.MeshBasicMaterial({ color: 0x5ef29b, transparent: true, opacity: 0.26, side: THREE.DoubleSide, depthWrite: false, depthTest: false }));
const cardRangeEdge = new THREE.Mesh(new THREE.RingGeometry(0.9, 1, 64), new THREE.MeshBasicMaterial({ color: 0x5ef29b, transparent: true, opacity: 0.95, side: THREE.DoubleSide, depthWrite: false, depthTest: false }));
const cardRangeDot = new THREE.Mesh(new THREE.CircleGeometry(0.07, 24), new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.95, side: THREE.DoubleSide, depthWrite: false, depthTest: false }));
cardRangeFill.rotation.x = -Math.PI / 2; cardRangeEdge.rotation.x = -Math.PI / 2; cardRangeDot.rotation.x = -Math.PI / 2;
cardRangeFill.renderOrder = 998; cardRangeEdge.renderOrder = 999; cardRangeDot.renderOrder = 999;
cardRangeGroup.add(cardRangeFill); cardRangeGroup.add(cardRangeEdge); cardRangeGroup.add(cardRangeDot);
cardRangeGroup.position.y = GROUND + 0.06; cardRangeGroup.visible = false;
scene.add(cardRangeGroup);

$('spellHand').addEventListener('pointerdown', function(ev){
  const b = ev.target.closest ? ev.target.closest('.scard') : null;
  if (!b) return;
  ev.preventDefault(); ev.stopPropagation();
  Snd.ensure();
  if (cardDrag) return;
  cardDrag = { id: ev.pointerId, kind: b.dataset.sp, idx: +b.getAttribute('data-idx'), btn: b, sx: ev.clientX, sy: ev.clientY, active: false, ok: false, wx: 0, wz: 0 };
  b.classList.add('down');
});

function updateCardDragPos(cx, cy, ptype){
  if (!cardDrag) return;
  const lift = ptype === 'touch' ? 128 : 106;
  cardGhost.style.left = Math.max(4, Math.min(window.innerWidth - 84, cx - 39)) + 'px';
  cardGhost.style.top = Math.max(4, cy - lift - 114) + 'px';
  const gp = screenToGround(cx, cy - lift);
  const fTop = $('handFooter').getBoundingClientRect().top;
  const sp = SPELLS[cardDrag.kind];
  if (!gp){ cardRangeGroup.visible = false; cardDrag.ok = false; return; }
  let wx = gp.x, wz = gp.z;
  const rr = Math.hypot(wx, wz);
  if (rr > R){ wx *= R / rr; wz *= R / rr; }
  cardDrag.wx = wx; cardDrag.wz = wz;
  const inZone = cy < fTop - 6 && Math.hypot(wx, wz) <= R + 1.0;
  const err = spellPrecheckLocal(cardDrag.kind);
  cardDrag.ok = inZone && !err;
  cardRangeGroup.visible = true;
  cardRangeGroup.position.set(wx, GROUND + 0.06, wz);
  cardRangeGroup.scale.set(sp.radius, 1, sp.radius);
  const col = cardDrag.ok ? 0x5ef29b : 0xff6b6b;
  cardRangeFill.material.color.setHex(col); cardRangeEdge.material.color.setHex(col);
}
window.addEventListener('pointermove', function(ev){
  if (!cardDrag || ev.pointerId !== cardDrag.id) return;
  if (!cardDrag.active && Math.hypot(ev.clientX - cardDrag.sx, ev.clientY - cardDrag.sy) > 10){
    cardDrag.active = true;
    const k = cardDrag.kind, sp = SPELLS[k];
    cardGhost.innerHTML = '<span class="gCost">' + sp.cost + '</span><span class="gIcon">' + sp.icon + '</span><span class="gNm">' + sp.name + '</span>';
    cardGhost.style.display = 'block';
    cardDrag.btn.classList.add('dragSrc');
    aimSpell = null; updateAimPill();
    if (typeof aimTower !== 'undefined' && aimTower) setAimTower(false);
  }
  if (cardDrag.active) updateCardDragPos(ev.clientX, ev.clientY, ev.pointerType);
}, { passive: true });

function finishCardDrag(ev, cancelled){
  if (!cardDrag || ev.pointerId !== cardDrag.id) return;
  const cd = cardDrag; cardDrag = null;
  cd.btn.classList.remove('down', 'dragSrc');
  cardGhost.style.display = 'none'; cardRangeGroup.visible = false;
  if (cancelled){ updateHandCardsState(); return; }
  if (cd.active){
    if (cd.ok){ playCardDragCast(cd.kind, cd.wx, cd.wz); }
    else {
      const err = spellPrecheckLocal(cd.kind);
      if (err && cd.wx !== 0 || cd.wz !== 0 || err){ Snd.deny(); say(err || '拖到戰場範圍內先放到'); }
    }
  } else {
    const err = spellPrecheckLocal(cd.kind);
    if (err){ Snd.deny(); say(err); return; }
    aimSpell = (aimSpell === cd.kind) ? null : cd.kind;
    if (aimSpell && typeof aimTower !== 'undefined' && aimTower) setAimTower(false);
    updateAimPill();
    Snd.click();
  }
  updateHandCardsState();
}
window.addEventListener('pointerup', function(ev){ finishCardDrag(ev, false); });
window.addEventListener('pointercancel', function(ev){ finishCardDrag(ev, true); });

function playCardDragCast(k, wx, wz){
  const err = spellPrecheckLocal(k);
  if (err){ Snd.deny(); say(err); return false; }
  aimSpell = null;
  netCmd({ c: 'spell', k: k, x: wx, z: wz, slot: mySlot });
  if (netRole === 'guest') Snd.cast();
  cycleHandKind(k);
  updateAimPill();
  return true;
}

function updateAimPill(){
  lastPill = '';
  if (aimSpell){
    const sp = SPELLS[aimSpell];
    pillEl.innerHTML = sp.icon + ' <b>' + sp.name + '</b> · 撳地圖施放';
  } else if (aimTower){
    pillEl.innerHTML = '🗼 城堡範圍內';
  } else if (aimWall){
    pillEl.innerHTML = '🧱 拖出方向';
  } else updatePill();
  updateOrderBar();
}
const buildHomeRing = new THREE.Mesh(new THREE.RingGeometry(TOWER_HOME_RANGE - 0.10, TOWER_HOME_RANGE, 72),
  new THREE.MeshBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.36, side: THREE.DoubleSide, depthWrite: false }));
buildHomeRing.rotation.x = -Math.PI / 2; buildHomeRing.visible = false; scene.add(buildHomeRing);
function updateBuildHomeRing(){
  const on = (aimTower || aimWall) && phase === 'play' && cities[mySlot] && cities[mySlot].alive;
  buildHomeRing.visible = !!on;
  if (on) buildHomeRing.position.set(cities[mySlot].x, GROUND + 0.05, cities[mySlot].z);
}
function openTowerPanel(tw){
  if (!tw) return;
  selTowerId = tw.id;
  const lv = tw.lv || 1, st = TOWER_LV[lv - 1];
  $('towerLvTxt').textContent = 'Lv' + lv + ' 防衛箭塔' + (lv >= 3 ? ' · 滿級' : '');
  const nx = lv < 3 ? TOWER_LV[lv] : null;
  $('towerStats').innerHTML = '<div>血量 <b>' + Math.round(tw.hp) + '/' + tw.maxHp + '</b></div>' +
    '<div>傷害 <b>' + st.dmg + (lv >= 3 ? '×2' : '') + '</b></div>' +
    '<div>射程 <b>' + st.range + ' 米</b></div>' +
    '<div>攻速 <b>' + (1 / st.rof).toFixed(1) + ' 次/秒</b></div>' +
    (nx ? '<div style="grid-column:1/3;color:#ffd166">下一級：血量 ' + nx.hp + ' · 傷害 ' + nx.dmg + ' · 射程 ' + nx.range + '</div>' : '<div style="grid-column:1/3;color:#9ff0b5">✨ 已達最強等級</div>');
  const btn = $('towerUpgBtn');
  const can = phase === 'play' && cities[mySlot] && cities[mySlot].alive && nx && goldOf(mySlot) >= nx.cost;
  btn.textContent = nx ? ('⬆ 升級到 Lv' + (lv + 1) + ' · ' + nx.cost + '💰') : '✨ Lv3 滿級';
  btn.classList.toggle('dis', !can);
  $('towerPanel').classList.remove('hide');
  Snd.click();
}
function closeTowerPanel(){ $('towerPanel').classList.add('hide'); selTowerId = null; }
$('towerClose').addEventListener('click', function(ev){ ev.stopPropagation(); closeTowerPanel(); });
$('towerPanel').addEventListener('click', function(ev){ if (ev.target === $('towerPanel')) closeTowerPanel(); });
$('towerUpgBtn').addEventListener('click', function(ev){
  ev.stopPropagation();
  if (selTowerId === null) return;
  const tw = towers.find(function(t){ return t.id === selTowerId; });
  if (!tw || (tw.lv || 1) >= 3){ Snd.deny(); return; }
  const cost = TOWER_LV[tw.lv || 1].cost;
  if (goldOf(mySlot) < cost){ Snd.deny(); say('💰 升級箭塔要 ' + cost + '💰'); return; }
  netCmd({ c: 'upgTower', id: tw.id });
  if (netRole === 'guest') say('⬆ 已請求升級箭塔');
});
function castSpellAt(wx, wz){
  const k = aimSpell;
  const err = spellPrecheckLocal(k);
  aimSpell = null; updateAimPill();
  if (err){ Snd.deny(); say(err); return false; }
  netCmd({ c: 'spell', k: k, x: wx, z: wz, slot: mySlot });
  if (netRole === 'guest') Snd.cast();
  cycleHandKind(k);
  return true;
}

$('skTower').addEventListener('click', function(ev){
  ev.stopPropagation();
  Snd.ensure();
  if (aimTower){ setAimTower(false); return; }
  if (phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive){ Snd.deny(); say('⏳ 開戰中且主城存活先可以建塔'); return; }
  if (goldOf(mySlot) < TOWER_COST){ Snd.deny(); say('💰 建塔要 ' + TOWER_COST + '💰'); return; }
  if (countTowersOf(mySlot) >= TOWER_MAX){ Snd.deny(); say('🗼 你嘅箭塔已達 ' + TOWER_MAX + ' 座上限！'); return; }
  closeTowerPanel();
  setAimTower(true);
});
$('skWall').addEventListener('click', function(ev){
  ev.stopPropagation();
  Snd.ensure();
  if (aimWall){ setAimWall(false); return; }
  if (phase !== 'play' || !cities[mySlot] || !cities[mySlot].alive){ Snd.deny(); say('⏳ 開戰中且主城存活先可以建城牆'); return; }
  if (goldOf(mySlot) < WALL_COST){ Snd.deny(); say('💰 城牆要 ' + WALL_COST + '💰'); return; }
  if (countWallsOf(mySlot) >= WALL_MAX){ Snd.deny(); say('🧱 城牆已達 ' + WALL_MAX + ' 段上限！'); return; }
  closeTowerPanel();
  setAimWall(true);
});
$('skUpg').addEventListener('click', function(ev){
  ev.stopPropagation(); Snd.ensure(); Snd.click();
  aimSpell = null; updateAimPill();
  $('upgGold').textContent = '💰 你有 ' + Math.floor(goldOf(mySlot)) + ' 金';
  const si = $('upgStatInfo');
  if (si){
    si.innerHTML = TYPEKEYS.map(function(k){
      const m = upgMult(mySlot, k);
      return T[k].icon + ' ' + T[k].name + '：血量 +' + Math.round((m.hp - 1) * 100) + '% · 攻擊 +' + Math.round((m.dmg - 1) * 100) + '% · 攻速 +' + Math.round((m.atkSpd - 1) * 100) + '%';
    }).join('<br>') + '<br><span style="color:#ffd166">★ 合成二級：旋轉風車斬　★★ 終極：重砸＋震開敵兵</span>';
  }
  $('upgPanel').classList.remove('hide');
});
$('upgClose').addEventListener('click', function(ev){ ev.stopPropagation(); $('upgPanel').classList.add('hide'); });
$('upgPanel').addEventListener('click', function(ev){ if (ev.target === $('upgPanel')) $('upgPanel').classList.add('hide'); });
document.addEventListener('keydown', function(ev){
  if (ev.key === 'Escape'){ closeTowerPanel(); $('upgPanel').classList.add('hide'); aimSpell = null; setAimTower(false); setAimWall(false); updateAimPill(); }
});

document.addEventListener('keydown', function(ev){
  if (ev.key === 'Escape'){ closeTowerPanel(); $('upgPanel').classList.add('hide'); aimSpell = null; setAimTower(false); setAimWall(false); updateAimPill(); }
});
resetCardHand();

$('bAll').addEventListener('click', function(){
  Snd.ensure();
  if (phase !== 'play') return;
  const ids = ownSelectedIds();
  if (ids.length) selectMultiGroups(ids);
  netCmd({ c: 'all', slot: mySlot });
});
let myForm = 'line';
function syncFormBtn(){
  const f = FORMS.find(function(x){ return x.id === myForm; }) || FORMS[0];
  $('bForm').textContent = f.icon + ' ' + f.name;
  $('bForm').title = '切換陣型：' + FORMS.map(function(x){ return x.icon + x.name + '(' + x.desc + ')'; }).join(' / ');
  $('bForm').classList.toggle('on', myForm !== 'line');
}
syncFormBtn();
$('bForm').addEventListener('click', function(){
  Snd.ensure(); Snd.formSwitch();
  myForm = FORMS[(FORMS.findIndex(function(x){ return x.id === myForm; }) + 1) % FORMS.length].id;
  syncFormBtn();
  netCmd({ c: 'form', form: myForm, gid: selectedGid, gids: selGids.slice(), slot: mySlot });
  const f = FORMS.find(function(x){ return x.id === myForm; });
  say(f.icon + ' ' + f.name);
});
$('again').addEventListener('click', function(){
  Snd.ensure(); saveName();
  if (netRole === 'offline'){ init(); startLobbyIfNeeded(); updateLobby(); return; }
  netCmd({ c: 'start' });
  if (netRole === 'guest') say('已請求再嚟一局，等房主重開…');
});

/* ================= 多人同步：房間指令 / 快照 / 網絡 ================= */
const formBySlot = {};
function myFormOf(slot){ return formBySlot[slot] || 'line'; }
function setStat(txt){ const el = $('netStat'); if (el) el.textContent = txt; }
function updateNetTag(){
  const el = $('netTag');
  const lv = $('netLeaveBtn');
  if (netRole === 'offline'){ el.classList.remove('show'); if (lv) lv.classList.remove('show'); return; }
  if (lv) lv.classList.add('show');
  const n = Object.keys(humanSlots).length;
  const q = Net.__q();
  const link = q.p2p ? ('⚡P2P ' + (q.rtt || '?') + 'ms') : '☁SERVER';
  el.textContent = '房 ' + roomCode + ' · ' + n + '/' + N + ' 人 · ' + (netRole === 'host' ? '房主' : '玩家' + mySlot) + ' · ' + link;
  el.classList.add('show');
}

/* 房主權威執行所有指令（單機亦行呢條路徑） */
function runCmd(c, from){
  if (!c) return false;
  const slot = from === undefined ? mySlot : from;
  const cty = cities[slot];
  switch (c.c){
    case 'start': {
      const isHostSide = (netRole === 'host' || netRole === 'offline');
      if (!isHostSide) return false;
      if (phase !== 'ready' && phase !== 'end') return false;
      /* 重新開局（ready 或結算後再嚟一局）：房主一方權威重置；end 階段亦接受隊友再開請求 */
      const wasEnd = phase === 'end';
      if (phase === 'ready' && slot !== mySlot) return false;
      lobbyT = 0;
      if (wasEnd) init();
      syncNoAIHost();
      humanAtStart = countHumanKingdoms();
      $('start').classList.add('hide'); $('over').classList.add('hide');
      phase = 'count'; countT = 3.4; countShown = ''; over = false; endInfo = null;
      $('count').classList.remove('hide'); $('countTxt').textContent = '3';
      Snd.ensure(); Music.start();
      if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
      return true;
    }
    case 'spawn': {
      /* 保留俾測試／診斷用：正常玩家兵係 autoSpawnFromCity 自動出 */
      if (phase !== 'play' || !cty || !cty.alive) return false;
      if (!T[c.k]) return false;
      if (countFactionUnits(slot) >= MAX_PLAYER_UNITS){
        if (slot === mySlot){ Snd.deny(); say('⚠ <b>兵力已達 ' + MAX_PLAYER_UNITS + ' 隻上限</b>'); }
        return false;
      }
      const el = eliteOf(slot);
      const useElite = !!c.elite && el.ready;
      if (useElite){ el.ready = false; el.charge = 0; }
      return spawnPlayerSoldier(slot, c.k, useElite);
    }
    case 'buy': {
      if (phase !== 'play' || !cty || !cty.alive) return false;
      if (!TYPEKEYS.includes(c.k) || !UPG_STAT_IDS.includes(c.s)) return false;
      const u = upgOf(slot), st = UPG_STATS.find(function(x){ return x.id === c.s; });
      const lv = u[c.k][c.s] || 1, cost = upgCost(slot, c.k, c.s);
      if (lv >= UPG_MAX || goldOf(slot) < cost){ if (slot === mySlot) Snd.deny(); return false; }
      addGold(slot, -cost);
      u[c.k][c.s] = lv + 1;
      const UM = upgMult(slot, c.k);
      /* 已存在嘅同款兵即時升級（血量按比例提升） */
      for (let i = 0; i < entities.length; i++){
        const e = entities[i];
        if (e.alive && e.faction === slot && e.type === c.k){
          const ratio = UM.hp / (e.upg ? e.upg.hp : 1);
          e.maxHp *= ratio; e.hp *= ratio;
          e.upg = UM;
        }
      }
      if (slot === mySlot){
        Snd.upgrade();
        say('⬆ ' + T[c.k].icon + T[c.k].name + ' ' + st.name + ' Lv' + (lv + 1));
      } else say('<b style="color:' + CSS[slot] + '">' + dispName(slot) + '</b> 升級 ' + T[c.k].name);
      ringFx(cty.x, cty.z, 0xffd166, 2.8, 0.5);
      broadcastEv({ k: 'fx', f: { kind: 'upgrade', x: cty.x, z: cty.z, slot: slot, k: c.k } });
      return true;
    }
    case 'evoForce': {   /* 測試／診斷用：強制即刻開始一批進化 */
      if (phase !== 'play' || !cities[slot] || !cities[slot].alive) return false;
      return forceEvoForTest(slot, c.k, c.tier || 1);
    }
    case 'spell': {
      if (phase !== 'play' || !cty || !cty.alive){
        if (!c.force) spellDenyFeedback(slot, phase !== 'play' ? '⏳ 未開戰，暫時放唔到法術' : '🏰 你嘅主城已陷落，觀戰中唔可以施法');
        return false;
      }
      const sp = SPELLS[c.k];
      if (!sp || typeof c.x !== 'number' || typeof c.z !== 'number') return false;
      const now = performance.now();
      if (!c.force && now < (lastSpellCd[slot] || 0)){
        spellDenyFeedback(slot, '⏳ 法術冷卻中，仲要 ' + Math.max(0.1, ((lastSpellCd[slot] || 0) - now) / 1000).toFixed(1) + ' 秒');
        return false;
      }
      if (!c.force && goldOf(slot) < sp.cost){
        spellDenyFeedback(slot, '💰 金幣不足：' + sp.icon + ' ' + sp.name + ' 要 ' + sp.cost + ' 金（你有 ' + Math.floor(goldOf(slot)) + ' 金）');
        return false;
      }
      addGold(slot, -sp.cost);
      lastSpellCd[slot] = now + SPELL_CD * 1000;
      spellCdLeft[slot] = SPELL_CD;
      return beginSpell(slot, c.k, c.x, c.z);
    }
    case 'sult': {
      if (phase !== 'play') return false;
      if (sult.slot !== slot || !sult.kind) return false;
      return castSuperUlt(slot, sult.kind);
    }
    case 'buildTower': {
      if (phase !== 'play' || !cty || !cty.alive) return false;
      if (typeof c.x !== 'number' || typeof c.z !== 'number' || !isFinite(c.x) || !isFinite(c.z)) return false;
      if (!c.force){
        if (goldOf(slot) < TOWER_COST){ toastSlot(slot, '💰 金幣不足：建箭塔要 ' + TOWER_COST + '💰', true); return false; }
        const pErr = towerPlacementError(slot, c.x, c.z);
        if (pErr){ toastSlot(slot, pErr, true); return false; }
      }
      addGold(slot, -TOWER_COST);
      const tw = addTowerObj(nextTowerId++, slot, c.x, c.z, TOWER_LV[0].hp, 1);
      tw.hp = TOWER_LV[0].hp; tw.cd = 0.25;
      ringFx(tw.x, tw.z, HEX[slot], 3.2, 0.6); sparkBurst(tw.x, 0.8, tw.z, 0xffe066, 20);
      Snd.capture();
      if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
      toastSlot(slot, '🗼 <b>箭塔起好咗！</b>（' + countTowersOf(slot) + '/' + TOWER_MAX + ' 座 · 撳自己箭塔可升級）');
      return true;
    }
    case 'upgTower': {
      if (phase !== 'play' || !cty || !cty.alive) return false;
      let tw = null;
      for (let i = 0; i < towers.length; i++) if (towers[i].id === c.id) tw = towers[i];
      if (!tw || tw.owner !== slot) return false;
      const lv = tw.lv || 1;
      if (lv >= 3){ toastSlot(slot, '🗼 呢座箭塔已經 Lv3 滿級'); return false; }
      const cost = TOWER_LV[lv].cost;
      if (goldOf(slot) < cost){ toastSlot(slot, '💰 升級箭塔要 ' + cost + '💰', true); return false; }
      addGold(slot, -cost);
      tw.lv = lv + 1;
      tw.maxHp = TOWER_LV[lv].hp;
      tw.hp = Math.min(tw.maxHp, tw.hp + (tw.maxHp - TOWER_LV[lv - 1].hp));
      rebuildTowerMesh(tw);
      ringFx(tw.x, tw.z, 0xffd24a, 3.4, 0.6); sparkBurst(tw.x, 1.6, tw.z, 0xffd24a, 22);
      Snd.upgrade();
      if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
      toastSlot(slot, '🗼 <b>箭塔升到 Lv' + tw.lv + '！</b>血量 ' + tw.maxHp + ' · 傷害 ' + TOWER_LV[lv].dmg + ' · 射程 ' + TOWER_LV[lv].range);
      return true;
    }
    case 'buildWall': {
      if (phase !== 'play' || !cty || !cty.alive) return false;
      if (typeof c.x !== 'number' || typeof c.z !== 'number' || !isFinite(c.x) || !isFinite(c.z)) return false;
      if (!c.force){
        if (goldOf(slot) < WALL_COST){ toastSlot(slot, '💰 城牆要 ' + WALL_COST + '💰', true); return false; }
        const pErr = wallPlacementError(slot, c.x, c.z);
        if (pErr){ toastSlot(slot, pErr, true); return false; }
      }
      addGold(slot, -WALL_COST);
      let rot = null;
      if (typeof c.rot === 'number' && isFinite(c.rot)) rot = c.rot;  /* 拖動決定方向 */
      if (rot === null){
        const homes = myHomeCastles(slot);
        if (homes.length){
          let h = homes[0], hd = Infinity;
          for (let i = 0; i < homes.length; i++){ const d = Math.hypot(c.x - homes[i].x, c.z - homes[i].z); if (d < hd){ hd = d; h = homes[i]; } }
          rot = -Math.atan2(c.z - h.z, c.x - h.x);
        } else rot = 0;
      }
      const w = addWallObj(nextWallId++, slot, c.x, c.z, WALL_HP, rot);
      ringFx(w.x, w.z, 0xd8c8d4, 1.6, 0.35); sparkBurst(w.x, 0.5, w.z, 0xd8c8d4, 10);
      Snd.capture();
      if (netRole === 'host') Net.send({ t: 'state', s: buildSnapshot(), n: chosenPlayers });
      toastSlot(slot, '🧱 <b>城牆起好咗！</b>（' + countWallsOf(slot) + '/' + WALL_MAX + ' 段）');
      return true;
    }
    case 'order': {
      if (!cty || !cty.alive) return false;
      const g = findGroup(c.gid);
      if (!g || g.dead || g.kind !== 'player' || g.owner !== slot) return false;
      if (g.wantMerge){
        const allW = [];
        for (let i = 0; i < groups.length; i++){ const w = groups[i]; if (w.kind === 'player' && !w.dead && w.owner === slot && w.wantMerge) allW.push(w); }
        if (allW.length > 1){ issueMultiOrder(allW, c.x, c.z, c.explicit || null); for (let i = 0; i < allW.length; i++) allW[i].wantMerge = true; return true; }
      }
      return issueSquadOrder(g, c.x, c.z, c.explicit || null);
    }
    case 'all': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const ids = [], gs = [];
      for (let i = 0; i < groups.length; i++){
        const g = groups[i];
        if (g.kind === 'player' && !g.dead && g.owner === slot && g.entities.length){ g.sel = slot; ids.push(g.id); gs.push(g); }
      }
      if (!ids.length){ if (slot === mySlot) Snd.deny(); return false; }
      if (gs.length >= 2){
        let sx = 0, sz = 0;
        for (let i = 0; i < gs.length; i++){ sx += gs[i].x; sz += gs[i].z; }
        sx /= gs.length; sz /= gs.length;
        issueMultiOrder(gs, sx, sz, null);
        for (let i = 0; i < gs.length; i++) gs[i].wantMerge = true;
      }
      if (slot === mySlot){ selectMultiGroups(ids); Snd.select(); say('★ <b>全選集合中</b>：兵團行到一齊會自動合成一隊！'); }
      updateWantMerges(1);
      return true;
    }
    case 'orderMulti': {
      if (!cty || !cty.alive) return false;
      const ids = Array.isArray(c.gids) ? c.gids : [];
      const gs = [];
      for (let i = 0; i < ids.length; i++){
        const g = findGroup(ids[i]);
        if (g && !g.dead && g.kind === 'player' && g.owner === slot && gs.indexOf(g) < 0) gs.push(g);
      }
      /* 全選聚合期間：guest 手上可能仲係舊 gid（部分隊已喺房主合併），補齊所有 wantMerge 隊一齊行 */
      const allW = wantMergeSquadsOf(slot);
      if (allW.length){ for (let i = 0; i < allW.length; i++) if (gs.indexOf(allW[i]) < 0) gs.push(allW[i]); }
      const ok = issueMultiOrder(gs, c.x, c.z, c.explicit || null);
      if (allW.length) for (let i = 0; i < allW.length; i++) allW[i].wantMerge = true;
      return ok;
    }
    case 'rally': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const rp = rallyOf(slot), gs = [];
      for (let i = 0; i < groups.length; i++){
        const g = groups[i];
        if (g.kind === 'player' && !g.dead && g.owner === slot && g.entities.length) gs.push(g);
      }
      if (!gs.length){ if (slot === mySlot) Snd.deny(); return false; }
      issueMultiOrder(gs, rp.x, rp.z, null);
      for (let i = 0; i < gs.length; i++) gs[i].homeRally = true;
      if (slot === mySlot){ selectMultiGroups(gs.map(function(g){ return g.id; })); Snd.rally(); say('⚑ <b>全軍集結</b>（兵團保持獨立）'); }
      return true;
    }
    case 'form': {
      if (!cty || !cty.alive) return false;
      formBySlot[slot] = c.form;
      let g = c.gid ? findGroup(c.gid) : null;
      if (Array.isArray(c.gids) && c.gids.length){
        for (let i = 0; i < c.gids.length; i++){ const gg = findGroup(c.gids[i]); if (gg && gg.owner === slot) applyFormation(gg, c.form); }
      }
      else if (g && g.owner === slot) applyFormation(g, c.form);
      else for (let i = 0; i < groups.length; i++){
        const x = groups[i];
        if (x.kind === 'player' && x.owner === slot) applyFormation(x, c.form);
      }
      return true;
    }
    case 'skill':
      return useSkill(slot, c.k);
    case 'taunt':
      if (slot === mySlot){ popAtIdx(slot, c.face, '#fff'); say('<b>你</b>：' + c.face); }
      else say('<b style="color:' + CSS[slot] + '">' + dispName(slot) + '</b>：' + c.face);
      return true;
  }
  return false;
}
function netCmd(c){
  if (c && (c.c === 'order' || c.c === 'orderMulti' || c.c === 'all' || c.c === 'rally' || c.c === 'form') &&
      phase === 'play' && cities[mySlot] && !cities[mySlot].alive){
    Snd.deny(); say('💀 你已陣亡出局，唔可以再指揮士兵');
    return false;
  }
  /* Supabase 無伺服器轉發：guest 必須自己帶 from/mySlot，否則房主會當成自己嘅指令 */
  if (netRole === 'guest'){
    if (c && c.c === 'all') Snd.select();   /* 即時音效；合併由房主做，快照帶返新隊 id */
    Net.send({ t: 'cmd', c: c, from: mySlot, cid: Net.cid() });
    return true;
  }
  return runCmd(c, mySlot);
}

const TYPEC = { sword: 's', arch: 'a', pike: 'p', militia: 'm' };
const CTYPE = { s: 'sword', a: 'arch', p: 'pike', m: 'militia' };
function buildSnapshot(){
  const cs = cities.map(function(c){
    return [c.id, c.owner, +c.hp.toFixed(2), +(c.pool.sword || 0).toFixed(2), +(c.pool.arch || 0).toFixed(2), +(c.pool.pike || 0).toFixed(2), c.alive ? 1 : 0];
  });
  const gs = groups.filter(function(g){ return !g.dead; }).map(function(g){
    return [g.id, g.owner, g.kind, g.form || '', +g.x.toFixed(2), +g.z.toFixed(2),
      g.order ? g.order.type : '', g.target ? g.target.type : '', g.target ? g.target.id : -1,
      +(g.orderPoint ? g.orderPoint.x : g.x).toFixed(2), +(g.orderPoint ? g.orderPoint.z : g.z).toFixed(2),
      g.sel === undefined ? -1 : g.sel, g.homeRally ? 1 : 0, g.arrived ? 1 : 0];
  });
  /* 單位串（瘦身版，每隻 ~9 欄）：eid,type,faction,x,z,hp,flags,group,atk
     flags: 1=elite 2=giant；face／moving 由 guest 用位移自己推導（唔使傳，少 2 欄） */
  const up = [];
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive) continue;
    up.push(e.eid + ',' + (TYPEC[e.type] || 's') + ',' + e.faction + ',' +
      Math.round(e.x * 10) + ',' + Math.round(e.z * 10) + ',' + Math.round(e.hp * 10) + ',' +
      ((e.elite ? 1 : 0) | ((e.tier || 0) << 1) | ((e.shrinkT > 0) ? 8 : 0) | ((e.invisT > 0) ? 16 : 0) | ((e.slipT > 0) ? 32 : 0) | ((e.abducted) ? 64 : 0) | ((e.swirl) ? 128 : 0) | (e.devil ? 256 : 0)) + ',' + (e.group ? e.group.id : -1) + ',' +
      Math.round((e.atk || 0) * 10));
  }
  /* SKs/elites 係稀疏數組（lazy-init）——map 會保留空洞變 null，guest 解析就炸。改用顯式循環 */
  const sk = [], el = [], gd = [], ug = [];
  for (let i = 0; i < N; i++){
    const s0 = skOf(i), e0 = eliteOf(i), u0 = upgOf(i);
    sk.push([s0.sprint.cd, s0.sprint.active, s0.guard.cd, s0.guard.active]);
    el.push([e0.charge, e0.ready ? 1 : 0]);
    gd.push(Math.floor(goldOf(i)));
    ug.push([u0.sword.atk, u0.sword.def, u0.sword.spd, u0.arch.atk, u0.arch.def, u0.arch.spd, u0.pike.atk, u0.pike.def, u0.pike.spd]);
  }
  const sp = [];
  const sc = [];
  for (let i = 0; i < N; i++) sc.push(Math.max(0, ((lastSpellCd[i] || 0) - performance.now()) / 1000));
  for (let i = 0; i < spellZones.length; i++){
    const z = spellZones[i];
    sp.push([z.id, z.slot, z.k, +z.x.toFixed(2), +z.z.toFixed(2), +z.t.toFixed(2), +z.cast.toFixed(2), +z.dur.toFixed(2)]);
  }
  const nm = [];
  for (let i = 0; i < N; i++) nm.push(netNames[i] || (i === mySlot && myName ? myName : '') || '');
  const ps = [], ul = [];
  for (let i = 0; i < N; i++){ const p = pStatsOf(i); ps.push([p.spawns, p.kills, p.captures, p.holds, (p.destroyed || []).join(',')]); ul.push(ultOf(i).charge); }
  const tw = towers.map(function(t){ return [t.id, t.owner, Math.round(t.hp), +t.x.toFixed(2), +t.z.toFixed(2), t.lv || 1]; });
  const wl = walls.map(function(w){ return [w.id, w.owner, Math.round(w.hp), +w.x.toFixed(2), +w.z.toFixed(2), +(w.rot || 0).toFixed(2)]; });
  const cn = coins.map(function(c){ return [c.id, Math.round(c.x * 10), Math.round(c.z * 10), c.v, Math.max(0, Math.round(c.life))]; });
  const su = [sult.slot, sult.kind, +Math.max(0, sult.inkUntil - elapsed).toFixed(1)];
  const we = {
    bk: weirdState.bannerKind, bt: +Math.max(0, weirdState.bannerUntil - elapsed).toFixed(1), bs: weirdState.bannerSeq,
    zb: zombies.map(function(z){ return [z.id, Math.round(z.x * 10), Math.round(z.z * 10), Math.round(z.hp), +z.face.toFixed(2)]; }),
    uf: ufos.map(function(u){ return [u.id, Math.round(u.x * 10), Math.round(u.z * 10)]; }),
    wt: tornadoes.map(function(t){ return [t.id, Math.round(t.x * 10), Math.round(t.z * 10)]; }),
    ck: chickens.map(function(c){ return [c.id, Math.round(c.x * 10), Math.round(c.z * 10), +c.rot.toFixed(2)]; }),
    mt: meteors.map(function(m){ return [m.id, Math.round(m.x * 10), Math.round(m.z * 10), +(m.t / m.warn).toFixed(2)]; })
  };
  return { p: phase, e: +elapsed.toFixed(2), tl: +timeLeft.toFixed(2), c: cs, g: gs, u: up.join(';'), sk: sk, el: el,
           gd: gd, ug: ug, sp: sp, sc: sc, tw: tw, wl: wl, cn: cn, su: su, we: we, cd: countShown, end: endInfo, st: [stats.spawns, stats.holds, stats.kills, stats.captures],
           nm: nm, ps: ps, ul: ul, dd: deaths.map(function(d){ return d ? [d.k, d.sec] : 0; }), hs: Object.keys(humanSlots).map(Number), dm: deathMatch ? 1 : 0,
           dv: [devilState.done ? 1 : 0, devilState.owner, +devilState.holdT.toFixed(2), +Math.max(0, devilState.life).toFixed(2), devilState.holder, devilState.active ? 1 : 0] };
}

function applySnapshot(s){
  if (!s) return;
  const prevPhase = phase;
  window.__snapStage = 'head';
  phase = s.p; elapsed = s.e || 0; timeLeft = s.tl || 0; endInfo = s.end || null;
  deathMatch = !!s.dm; syncDeathMatchUi();
  const prevDevilActive = devilState.active;
  if (Array.isArray(s.dv)){
    devilState.done = !!s.dv[0]; devilState.owner = +s.dv[1] || -1;
    devilState.holdT = +s.dv[2] || 0; devilState.life = +s.dv[3] || 0;
    devilState.holder = +s.dv[4] || -1; devilState.active = !!s.dv[5];
  }
  window.__snapStage = 'sk';
  if (Array.isArray(s.sc)) for (let i = 0; i < s.sc.length; i++) spellCdLeft[i] = s.sc[i];
  for (let i = 0; i < s.sk.length; i++){
    const a = s.sk[i]; skOf(i).sprint.cd = a[0]; skOf(i).sprint.active = a[1];
    skOf(i).guard.cd = a[2]; skOf(i).guard.active = a[3];
  }
  window.__snapStage = 'el';
  for (let i = 0; i < s.el.length; i++){
    eliteOf(i).charge = s.el[i][0]; eliteOf(i).ready = !!s.el[i][1];
  }
  window.__snapStage = 'st';
  if (s.st){ stats.spawns = s.st[0]; stats.holds = s.st[1]; stats.kills = s.st[2]; stats.captures = s.st[3]; }
  if (Array.isArray(s.nm) && Net.noteSnapNames) Net.noteSnapNames(s.nm);
  if (myName && mySlot >= 0) netNames[mySlot] = myName;
  if (netRole === 'guest' && Array.isArray(s.hs) && s.hs.length){ const h = {}; s.hs.forEach(function(x){ h[+x] = true; }); humanSlots = h; }
  if (Array.isArray(s.ps)) for (let i = 0; i < s.ps.length; i++){ if (s.ps[i]) pStats[i] = { spawns: s.ps[i][0], kills: s.ps[i][1], captures: s.ps[i][2], holds: s.ps[i][3], destroyed: s.ps[i][4] ? String(s.ps[i][4]).split(',').map(Number).filter(function(n){ return !isNaN(n); }) : [] }; }
  if (Array.isArray(s.dd)){
    deaths.length = 0;
    for (let i = 0; i < s.dd.length; i++) if (s.dd[i]) deaths[i] = { k: s.dd[i][0], sec: s.dd[i][1] };
  }
  if (Array.isArray(s.gd)) for (let i = 0; i < s.gd.length; i++) golds[i] = s.gd[i];
  if (Array.isArray(s.ul)) for (let i = 0; i < s.ul.length; i++) ultOf(i).charge = s.ul[i] || 0;
  if (Array.isArray(s.ug)) for (let i = 0; i < s.ug.length; i++){
    const u = upgOf(i), a = s.ug[i];
    TYPEKEYS.forEach(function(k, j){ u[k].atk = a[j * 3]; u[k].def = a[j * 3 + 1]; u[k].spd = a[j * 3 + 2]; });
  }
  if (Array.isArray(s.sp)){
    for (let i = 0; i < s.sp.length; i++){
      const a = s.sp[i];
      if (!clientZones[a[0]]){
        clientZones[a[0]] = true;
        playFx({ kind: 'cast', id: a[0], k: a[2], x: a[3], z: a[4], slot: a[1], cast: a[6] });
        if (a[5] >= a[6]) impactFx(a[0], a[2], a[3], a[4], a[1], a[7]);
      }
    }
  }

  window.__snapStage = 'cities';
  for (let i = 0; i < s.c.length; i++){
    const a = s.c[i], c = cities[a[0]];
    if (!c) continue;
    const ownerChanged = c.owner !== a[1];
    const aliveChanged = c.alive !== !!a[6];
    c.owner = a[1]; c.hp = a[2]; c.pool.sword = a[3]; c.pool.arch = a[4]; c.pool.pike = a[5]; c.alive = !!a[6];
    if (ownerChanged || aliveChanged) paintCity(c);
  }
  syncEmptyHomeVisuals();

  window.__snapStage = 'towers';
  if (Array.isArray(s.tw)) syncTowersSnapshot(s.tw);
  if (Array.isArray(s.wl)) syncWallsSnapshot(s.wl);
  if (Array.isArray(s.cn)) syncCoinsSnapshot(s.cn);
  applySuperUltSnap(s.su);
  applyWeirdSnap(s.we);
  if (phase !== 'play' && typeof aimTower !== 'undefined' && aimTower) setAimTower(false);

  const gmap = {};
  window.__snapStage = 'gmap';
  for (let i = 0; i < groups.length; i++) gmap[groups[i].id] = groups[i];
  const keepG = {};
  for (let i = 0; i < s.g.length; i++){
    const a = s.g[i]; keepG[a[0]] = true;
    let g = gmap[a[0]];
    if (!g){
      g = { id: a[0], owner: a[1], kind: a[2], form: a[3] || 'line', counts: {}, entities: [], state: 'march',
            calm: 0, arrived: !!a[13], x: a[4], z: a[5], gx: a[4], gz: a[5], tx: a[4], tz: a[5], target: a[7] ? { type: a[7], id: a[8] } : null,
            order: { type: a[6] || 'move', x: a[9], z: a[10] }, orderPoint: { x: a[9], z: a[10] },
            labelEl: null, single: null, dead: false, ambush: 0, sel: a[11], selected: a[11] === mySlot, homeRally: !!a[12] };
      makeGroupLabel(g);
      groups.push(g);
    }
    g.owner = a[1]; g.kind = a[2]; g.form = a[3] || 'line';
    /* 只更新目標座標，實際 x/z 由 updateVisuals 平滑追上去（guest 唔會 10Hz 跳格） */
    g.gx = a[4]; g.gz = a[5];
    g.order = { type: a[6] || 'move', x: a[9], z: a[10] };
    g.target = a[7] ? { type: a[7], id: a[8] } : null;
    g.orderPoint = { x: a[9], z: a[10] };
    g.sel = a[11]; g.selected = a[11] === mySlot; g.homeRally = !!a[12]; g.arrived = !!a[13];
    /* guest 自己本地選擇為準，下面統一套用 selGids */
  }
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (!keepG[g.id]){
      g.dead = true; g.entities = [];
      if (g.labelEl && g.labelEl.parentNode) g.labelEl.parentNode.removeChild(g.labelEl);
    }
  }
  groups = groups.filter(function(g){ return !g.dead; });
  /* guest 本地選擇權威：只保留仍然存活嘅己方兵團 id，完全唔俾快照嘅 a[11] 洗走或搶改選擇 */
  {
    const valid = [];
    for (let i = 0; i < selGids.length; i++){
      const fg = findGroup(selGids[i]);
      if (fg && !fg.dead && fg.kind === 'player' && fg.owner === mySlot) valid.push(fg.id);
    }
    /* 全選合併會令舊隊 id 消失：若揀中嘅隊有部分因合併消失，改揀快照標記咗 g.sel === mySlot 嘅新合併隊 */
    if (valid.length !== selGids.length){
      const mergedSel = [];
      for (let i = 0; i < groups.length; i++){
        const g = groups[i];
        if (!g.dead && g.kind === 'player' && g.owner === mySlot && g.sel === mySlot) mergedSel.push(g.id);
      }
      if (mergedSel.length) { valid.length = 0; for (let i = 0; i < mergedSel.length; i++) valid.push(mergedSel[i]); }
    }
    for (let i = 0; i < groups.length; i++){
      const g = groups[i];
      if (g.owner === mySlot || g.sel === mySlot){
        const on = g.kind === 'player' && !g.dead && valid.indexOf(g.id) >= 0;
        g.sel = on ? mySlot : -1;
        g.selected = on;
      }
    }
    selGids = valid; selectedGid = valid.length ? valid[0] : null;
  }
  updateSqChip();
  const gById = {};
  for (let i = 0; i < groups.length; i++) gById[groups[i].id] = groups[i];

  const emap = {};
  window.__snapStage = 'emap';
  for (let i = 0; i < entities.length; i++) emap[entities[i].eid] = entities[i];
  const keepE = {};
  const rows = typeof s.u === 'string' ? (s.u ? s.u.split(';') : []) : s.u;
  for (let i = 0; i < rows.length; i++){
    const a = typeof rows[i] === 'string' ? rows[i].split(',') : rows[i];
    const eid = +a[0]; keepE[eid] = true;
    const fl = +a[6] || 0, nElite = !!(fl & 1), nTier = (fl >> 1) & 3;
    let e = emap[eid], isNew = false;
    if (!e){
      isNew = true;
      e = makeEntity(CTYPE[a[1]] || a[1], +a[2], TIER_TROOPS[nTier] || 1, nElite, nTier === 2, nTier, !!(fl & 256));
      e.eid = eid;
    } else if ((e.tier || 0) !== nTier){
      e.tier = nTier; e.giant = nTier === 2; e.troops = TIER_TROOPS[nTier] || 1;
      e.mesh.userData.baseScale = US * TIER_SCALE[nTier] * (e.elite && nTier === 0 ? 1.24 : 1);
      decorateTierMesh(e);
    }
    const nx = +a[3] / 10, nz = +a[4] / 10;
    if (isNew){ e.x = nx; e.z = nz; e.gx = nx; e.gz = nz; e.tx = nx; e.tz = nz; e.tInit = 1; }
    /* face / moving 由位移推導（host 唔使傳，仲順帶令動畫唔會跳） */
    if (e.tInit === undefined){ e.tInit = 1; e.tx = nx; e.tz = nz; }
    const ddx = nx - e.tx, ddz = nz - e.tz;
    if (ddx * ddx + ddz * ddz > 0.004){
      e.face = Math.atan2(ddx, ddz);
      e.moving = 1;
      e.tx = nx; e.tz = nz;
    } else {
      e.moving = 0;
    }
    e.hp = +a[5] / 10; e.maxHp = Math.max(e.maxHp, e.hp);
    e.shrinkOn = !!(fl & 8); e.invisOn = !!(fl & 16); e.slipOn = !!(fl & 32); e.abductOn = !!(fl & 64); e.airOn = !!(fl & 128);
    e.gx = nx; e.gz = nz;
    e.atk = +a[8] / 10;
    const g = gById[+a[7]];
    if (e.group !== g){
      if (e.group) e.group.entities = e.group.entities.filter(function(x){ return x !== e; });
      e.group = g;
      if (g) g.entities.push(e);
    }
  }
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!keepE[e.eid] && e.alive){ e.alive = false; e.dieT = 0.38; }
  }
  window.__snapStage = 'recount';
  for (let i = 0; i < groups.length; i++) recomputeCounts(groups[i]);
  if (netRole === 'guest' && devilState.active && !prevDevilActive && devilState.owner === mySlot){
    /* 自己召喚到魔皇：自動揀中佢，即刻可以指揮 */
    for (let i = 0; i < entities.length; i++){
      const de = entities[i];
      if (de.alive && de.devil && de.group && de.group.owner === mySlot){ selectSquad(de.group.id); break; }
    }
  }

  if (s.p === 'play'){
    $('start').classList.add('hide'); $('count').classList.add('hide'); $('over').classList.add('hide');
  } else if (s.p === 'count'){
    over = false; myDeadNotified = false;
    $('start').classList.add('hide'); $('over').classList.add('hide'); $('count').classList.remove('hide');
    if (s.cd){ countShown = s.cd; $('countTxt').textContent = s.cd; }
  } else if (s.p === 'ready'){
    over = false; myDeadNotified = false; endInfo = s.end || null;
    $('over').classList.add('hide'); $('count').classList.add('hide');
    $('start').classList.remove('hide');
  } else if (s.p === 'end' && (prevPhase !== 'end' || !over || !s.end)){
    $('count').classList.add('hide');
    renderEndScreen();
  }
  if (phase === 'play') checkMyElimination();
  syncHud();
}

const Net = (function(){
  let ws = null, beat = 0;
  let mode = 'ws';                    // 'ws' = 本機 server.js | 'supa' = Supabase Realtime
  let sb = null, chan = null;
  const myCid = 'c' + Math.random().toString(36).slice(2, 9);
  let myTs = 0;                       // 加入時間（房主選舉用，最早＝房主）
  let roomBeat = 0;
  let lastTrackSig = '';
  let slotOwners = {};              /* slot -> cid（房主權威 assignPairs 推導，驗證 guest 指令用） */
  let cidSlots = {};                /* cid -> slot：開戰後鎖死，絕不中途換位 */
  let assignPairs = null;           /* 房主權威名單 [[cid, slot], ...] */
  const nameByCid = {};             /* cid -> { name, ts }：以 cid 存名，唔受 slot 轉換或 presence 亂序影響 */
  function noteName(cid, name, ts){
    const nm = String(name || '').trim().slice(0, 8);
    if (!cid || !nm) return false;
    const t = +ts || 0, cur = nameByCid[cid];
    if (cur && t < cur.ts) return false;
    nameByCid[cid] = { name: nm, ts: t };
    return true;
  }
  function applyCidNames(){
    /* 將 slotOwners 嘅 cid 對應最新名寫入 netNames；若 slot 換咗主人又未有名，清走舊主人個名 */
    for (const s in netNameCid){
      const si = +s;
      if (netNameCid[si] && slotOwners[si] !== netNameCid[si] && !(si === mySlot && myName)){ delete netNames[si]; netNameCid[si] = ''; }
    }
    for (const s in slotOwners){
      const si = +s, cid = slotOwners[s];
      if (cid && nameByCid[cid]){ netNames[si] = nameByCid[cid].name; netNameCid[si] = cid; }
    }
    if (myName && mySlot >= 0){ netNames[mySlot] = myName; netNameCid[mySlot] = myCid; }
    for (let si = 0; si < N; si++) if (netNames[si]) matchSlotNames[si] = netNames[si];
  }
  const SBCFG = { url: '', key: '' };
  const SB_DEF_URL = 'https://ojekjtougpusayvbemmm.supabase.co';
  const SB_DEF_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9qZWtqdG91Z3B1c2F5dmJlbW1tIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTg3MzQ2NTAsImV4cCI6MjExNDMxMDY1MH0.kvQuZueNkTXeAXp9NMiUqPC-5dwC6XP9wHDmSC9YnIc';
  function loadSBCFG(){
    if (localStorage.getItem('kfd_sbOff') === '1'){ SBCFG.url = ''; SBCFG.key = ''; return false; }
    const u = (localStorage.getItem('kfd_sbUrl') || SB_DEF_URL).trim().replace(/\/+$/, '');
    const k = (localStorage.getItem('kfd_sbKey') || SB_DEF_KEY).trim();
    SBCFG.url = u; SBCFG.key = k;
    return !!(u && k);
  }
  const __NS = { s: 0, sb: 0, r: 0, rb: 0, t0: 0, rtt: 0, pingT: 0, syncN: 0, p2p: 0, seq: 0, lastSeq: 0, dup: 0 };
  let hostCid = '';                   /* 房主 cid：guest 只需要向佢送指令 */
  /* ================= WebRTC DataChannel P2P 星形直連（Supabase 只做信令／presence／後備） ================= */
  const pcs = {}, dcs = {}, cmds = {}, iceQ = {};
  const RTC_CONF = { iceServers: [{ urls: 'stun:stun.l.google.com:19302' }] };
  function sig(o){ o.from = myCid; if (chan && chan.state === 'joined') chan.send({ type: 'broadcast', event: 'msg', payload: o }); }
  function rtcCount(){ let n = 0; for (const k in cmds) if (cmds[k] && cmds[k].readyState === 'open') n++; return n; }
  function rtcClose(cid){
    if (cid){
      try { if (dcs[cid]) dcs[cid].close(); } catch (e) {}
      try { if (cmds[cid]) cmds[cid].close(); } catch (e) {}
      try { if (pcs[cid]) pcs[cid].close(); } catch (e) {}
      delete dcs[cid]; delete cmds[cid]; delete pcs[cid]; delete iceQ[cid];
    } else {
      for (const k in pcs) rtcClose(k);
    }
    __NS.p2p = rtcCount();
  }
  function rtcBind(ch, cid, kind){
    if (kind === 'cmd') cmds[cid] = ch; else dcs[cid] = ch;
    ch.onopen = function(){ __NS.p2p = rtcCount(); updateNetTag(); updateLobby(); };
    ch.onclose = ch.onerror = function(){ if (kind === 'cmd') delete cmds[cid]; else delete dcs[cid]; __NS.p2p = rtcCount(); };
    ch.onmessage = function(e){ try { onMsg(JSON.parse(e.data)); } catch (err) {} };
  }
  function rtcStart(isHost, cid, remoteSDP){
    if (!window.RTCPeerConnection || !cid || cid === myCid || !chan || chan.state !== 'joined') return;
    if (pcs[cid]) return;
    try { pcs[cid] = new RTCPeerConnection(RTC_CONF); } catch (e){ return; }
    const pc = pcs[cid]; iceQ[cid] = []; pc._t0 = performance.now();
    pc.onicecandidate = function(e){ if (e.candidate && chan && chan.state === 'joined') sig({ t: 'rtc', k: 'ice', c: e.candidate.toJSON(), to: cid }); };
    pc.ondatachannel = function(e){ rtcBind(e.channel, cid, e.channel.label === 'cmd' ? 'cmd' : 'state'); };
    if (isHost){
      /* 兩條通道：state = 不可靠無序（PR-SCTP：舊快照直接丟，唔重傳唔塞隊，永遠最新）；
         cmd = 可靠有序（指令唔可以跌） */
      rtcBind(pc.createDataChannel('state', { ordered: false, maxRetransmits: 0 }), cid, 'state');
      rtcBind(pc.createDataChannel('cmd', { ordered: true }), cid, 'cmd');
      pc.createOffer().then(function(o){ return pc.setLocalDescription(o); })
        .then(function(){ sig({ t: 'rtc', k: 'offer', s: pc.localDescription.toJSON(), to: cid }); })
        .catch(function(){ rtcClose(cid); });
    } else if (remoteSDP){
      pc.setRemoteDescription(remoteSDP).then(function(){ return pc.createAnswer(); })
        .then(function(a){ return pc.setLocalDescription(a); })
        .then(function(){ sig({ t: 'rtc', k: 'answer', s: pc.localDescription.toJSON(), to: cid }); flushIce(cid); })
        .catch(function(){ rtcClose(cid); });
    }
  }
  function flushIce(cid){
    const pc = pcs[cid], q = iceQ[cid]; if (!pc || !q) return;
    while (q.length){ const c = q.shift(); if (pc.signalingState !== 'closed') pc.addIceCandidate(c).catch(function(){}); }
  }
  function rtcSig(m){
    if (!chan || chan.state !== 'joined' || m.from === myCid || (m.to && m.to !== myCid)) return;
    const cid = m.from, pc = pcs[cid];
    if (m.k === 'offer'){
      rtcClose(cid); rtcStart(false, cid, m.s);
    } else if (m.k === 'answer'){
      if (!pc) return;
      pc.setRemoteDescription(m.s).then(function(){ flushIce(cid); }).catch(function(){ rtcClose(cid); });
    } else if (m.k === 'ice'){
      if (!pc) return;
      if (pc.remoteDescription) pc.addIceCandidate(m.c).catch(function(){});
      else if (iceQ[cid]) iceQ[cid].push(m.c);
    }
  }
  function rtcSyncPeers(retry){
    if (netRole !== 'host') return;
    if (slotOwners) for (const cid in pcs) if (!Object.values(slotOwners).includes(cid)) rtcClose(cid);
    if (!slotOwners) return;
    const now = performance.now();
    for (const s in slotOwners){
      const cid = slotOwners[s];
      if (!cid || cid === myCid) continue;
      if (dcs[cid] && dcs[cid].readyState === 'open') continue;      /* 已連通 */
      if (pcs[cid]){
        /* 連唔通（轉網／NAT 變咗／對方熄過 Wi-Fi）：過 7 秒就推倒重連 */
        if (!retry) continue;
        const t0 = pcs[cid]._t0 || 0;
        if (now - t0 < 7000) continue;
        rtcClose(cid);
      }
      rtcStart(true, cid);
    }
  }
  function send(o){
    const isState = o.t === 'state' || o.t === 'room';
    const map = isState ? dcs : cmds;
    let str = '';
    try { str = JSON.stringify(o); __NS.s++; __NS.sb += str.length; } catch (e) {}
    if (mode === 'supa'){
      /* P2P 直連：快照走不可靠無序 state 通道、指令走可靠 cmd 通→只有房主；guest 指令只送房主 */
      let sent = 0;
      for (const cid in map){
        const ch = map[cid];
        if (ch && ch.readyState === 'open'){
          if (!isState && netRole !== 'host' && hostCid && cid !== hostCid) continue;  /* guest 指令唔好炸畀其他 guest */
          if ((isState || netRole === 'host') && ch.bufferedAmount > 24576) continue;  /* 積壓就丟，唔排隊 */
          try { ch.send(str); sent++; } catch (e){ delete map[cid]; }
        }
      }
      if (netRole === 'host'){
        /* 全部 peer 都已經有 P2P：唔使再經 Supabase 廣播（以前會重複發送 → guest 雙重套用快照） */
        if (sent && slotOwners){
          let need = false;
          for (const s in slotOwners){
            const c = slotOwners[s];
            if (!c || c === myCid) continue;
            if (!(dcs[c] && dcs[c].readyState === 'open')){ need = true; break; }
          }
          if (!need) return;
        } else if (sent && !slotOwners) return;
      } else if (sent) return;
      if (chan && chan.state === 'joined') chan.send({ type: 'broadcast', event: 'msg', payload: o });
    } else if (ws && ws.readyState === 1) ws.send(str || JSON.stringify(o));
  }
  function lobbyTick(now){
    if (netRole !== 'host' || phase !== 'ready' || !roomCode || lobbyT <= 0) return;
    if (!lobbyLast) lobbyLast = now;
    if (now - lobbyLast < 1000) return;
    lobbyLast = now; lobbyT -= 1;
    send({ t: 'lobby', cd: lobbyT, names: lobbyNamesArr(), n: chosenPlayers, asg: assignPairs });
    renderLobby(lobbyT);
    if (lobbyT <= 0){ lobbyT = 0; netCmd({ c: 'start' }); }
  }
  function onMsg(m){
    if (!m || !roomCode) return;
    if (netRole === 'offline' && m.t !== 'rtc' && m.t !== 'welcome') return;
    try { __NS.r++; __NS.rb += JSON.stringify(m).length; } catch (e) {}
    if (m.t === 'rtc'){ rtcSig(m); return; }
    if (m.t === 'ping' && netRole === 'host'){ send({ t: 'pong', id: m.id }); return; }
    if (m.t === 'pong'){ __NS.rtt = Date.now() - __NS.pingT; return; }
    if (m.t === 'welcome'){
      mySlot = m.slot;
      setCamYaw();
      netRole = m.host ? 'host' : 'guest';
      humanSlots = {};
      (m.slots || [0]).forEach(function(s){ humanSlots[s] = true; });
      chosenPlayers = m.n || 10; syncPicks(); init();
      updateNetTag();
      setStat('房 ' + roomCode + ' · ' + (m.host ? '你係房主' : '你係玩家 ' + mySlot) + ' · ' + Object.keys(humanSlots).length + ' 人 · 純真人對戰' + (m.host ? '' : '（等房主開戰）'));
      if (m.state) applySnapshot(m.state);
      if (m.phase && m.phase !== 'ready' && netRole === 'guest') applySnapshot(m.state || buildSnapshot());
      if (mode === 'ws') send({ t: 'hello', slot: mySlot, cid: myCid, name: myName, nts: myNameTs });
      if (netRole === 'host'){ netNames[mySlot] = myName; knownCids[myCid] = 1; startLobbyIfNeeded(); Net.lobbyNow(); }
      updateLobby();
    } else if (m.t === 'peers'){
      const prevHumanN = Object.keys(humanSlots).length;
      humanSlots = {};
      (m.slots || [0]).forEach(function(s){ humanSlots[s] = true; });
      for (const s in humanSlots) if (cities[+s]) cities[+s].rate = PLAYER_RATE;
      updateNetTag();
      if (netRole === 'host'){
        netNames[mySlot] = myName;
        startLobbyIfNeeded(); updateLobby();
        if (Object.keys(humanSlots).length > prevHumanN && lobbyT > 0) resetLobbyCountdown();
      }
      if (netRole === 'host') setStat('房 ' + roomCode + ' · 房主 · ' + Object.keys(humanSlots).length + ' 人 · 純真人對戰');
      else setStat('房 ' + roomCode + ' · 玩家 ' + mySlot + ' · ' + Object.keys(humanSlots).length + ' 人 · 純真人對戰');
    } else if (m.t === 'lobby'){
      lobbyT = m.cd || 0;
      if (netRole === 'guest'){
        applyAssign(m.asg, m.names);
        if (Array.isArray(m.asg) && m.asg.length){ const hh = {}; m.asg.forEach(function(pr){ if (pr && typeof pr[1] === 'number') hh[pr[1]] = true; }); if (Object.keys(hh).length) humanSlots = hh; }
      }
      renderLobby(lobbyT);
    } else if (m.t === 'deny'){
      if (m.to === myCid){ setStat('⚠ ' + (m.msg || '遊戲已開始，入唔到房')); netLeave(); }
    } else if (m.t === 'hello'){
      const nm = String(m.name || '').trim().slice(0, 8);
      if (nm){
        if (m.cid && noteName(m.cid, nm, m.nts)){
          applyCidNames();
        } else if (!m.cid){
          const sl = typeof m.slot === 'number' ? m.slot : -1;
          if (sl >= 0 && sl < 12 && sl !== mySlot) netNames[sl] = nm;
        }
      }
      if (netRole === 'host'){ updateLobby(); supaAnnounce(true); }
      else updateLobby();
    } else if (m.t === 'room'){
      /* Supabase 房主廣播房間狀態（有新玩家／房主遷移時） */
      if (netRole !== 'host'){
        applyAssign(m.asg, m.names);
        if (m.n && m.n !== chosenPlayers){ chosenPlayers = m.n; syncPicks(); init(); }
        else if (!cities.length){ syncPicks(); init(); }
        if (m.s && m.p && m.p !== 'ready'){
          if (m.seq && m.seq <= __NS.lastSeq) __NS.dup++;
          else {
            if (m.seq) __NS.lastSeq = m.seq;
            try { applySnapshot(m.s); } catch (e){ window.__snapErr = String(e) + ' @room'; }
          }
        }
        updateNetTag();
        if (m.p === 'ready'){ if (typeof m.cd === 'number') lobbyT = m.cd; if (Array.isArray(m.asg) && m.asg.length){ const hh = {}; m.asg.forEach(function(pr){ if (pr && typeof pr[1] === 'number') hh[pr[1]] = true; }); humanSlots = hh; } renderLobby(lobbyT); }
      }
    } else if (m.t === 'cmd' && netRole === 'host'){
      /* 以 sender cid 對返權威 slot（唔信 guest 自報 from，防錯位／冒充） */
      let from = -1;
      if (m.cid && cidSlots[m.cid] !== undefined) from = cidSlots[m.cid];
      else if (typeof m.from === 'number' && m.from >= 0 && m.from < N && (!m.cid || !slotOwners[m.from] || slotOwners[m.from] === m.cid)) from = m.from;
      if (from < 0 || !m.c) return;
      runCmd(m.c, from);
    } else if (m.t === 'state' && netRole === 'guest'){
      if (m.asg || m.names) applyAssign(m.asg, m.names);
      /* 對齊國數：host 廣播帶 n（快照城市數含中立會撞數，用 n 先準） */
      if (m.n && m.n !== chosenPlayers){
        chosenPlayers = m.n; syncPicks(); init();
        setStat('房 ' + roomCode + '（Supabase）· 你係玩家 ' + mySlot + ' · ' + Object.keys(humanSlots).length + ' 人 · 純真人對戰');
      }
      else if (!cities.length){ syncPicks(); init(); }
      /* 快照序號去重：P2P + Supabase 雙路重複到達、或者舊封包遲到都唔會覆蓋新狀態 */
      if (m.seq && m.seq <= __NS.lastSeq){ __NS.dup++; }
      else {
        if (m.seq) __NS.lastSeq = m.seq;
        try { applySnapshot(m.s); } catch (e){ window.__snapErr = String(e) + ' @state'; }
      }
    } else if (m.t === 'ev'){
      if (m.k === 'alert') alertMe(m.msg); else if (m.k === 'say') say(m.msg);
      else if (m.k === 'sfx'){ if (m.s === 'horn'){ Snd.horn(); say(m.sk === 'guard' ? '🛡 <b>護城</b> 號角響起！' : '⚡ <b>急行令</b> 號角響起！'); } }
      else if (m.k === 'spellDeny'){ if (m.slot === mySlot){ Snd.deny(); say(m.msg || '法術放唔到'); } }
      else if (m.k === 'toast'){ if (m.slot === mySlot){ if (m.deny) Snd.deny(); say(m.msg || ''); } }
      else if (m.k === 'fx'){ try {
        const f = m.f;
        if (f.kind === 'cast'){
          if (!clientZones[f.id]){ clientZones[f.id] = true; playFx(f); }
        } else if (f.kind === 'impact') impactFx(f.id, f.k, f.x, f.z, f.slot, f.dur, f.pts);
        else playFx(f);
      } catch (e){} }
    } else if (m.t === 'err'){
      setStat('⚠ ' + m.msg);
    }
  }
  /* ---- 房主權威名單同步：pairs = [[cid, slot], ...]，names = [{slot, name}] ---- */
  function applyAssign(pairs, names){
    if (netRole === 'guest' && Array.isArray(pairs) && pairs.length){
      const cMap = {}, used = {};
      pairs.forEach(function(p){
        if (p && typeof p[0] === 'string' && typeof p[1] === 'number' && p[1] >= 0 && p[1] < 12 && used[p[1]] === undefined){
          cMap[p[0]] = p[1]; used[p[1]] = true;
        }
      });
      /* 若房主呢批名單暫時未見到我（presence 未完全收斂），保留自己舊有非零 slot（連 pairs 一齊保留） */
      if (cMap[myCid] === undefined && cidSlots[myCid] !== undefined && cidSlots[myCid] > 0){
        cMap[myCid] = cidSlots[myCid];
        pairs = pairs.concat([[myCid, cidSlots[myCid]]]);
      }
      cidSlots = cMap; assignPairs = pairs;
      slotOwners = {};
      for (const cid in cidSlots) slotOwners[cidSlots[cid]] = cid;
      if (phase === 'ready' || netRole === 'guest'){
        const hh = {}; for (const sl in slotOwners) hh[+sl] = true;
        if (Object.keys(hh).length){ humanSlots = hh; }
      }
      if (Array.isArray(names)){
        names.forEach(function(x){
          if (!x || typeof x.slot !== 'number' || !x.name) return;
          const cid = slotOwners[x.slot];
          if (cid) noteName(cid, x.name, 0); else if (x.slot !== mySlot) netNames[x.slot] = String(x.name).slice(0, 8);
        });
      }
      if (typeof cidSlots[myCid] === 'number' && !(netRole === 'guest' && cidSlots[myCid] === 0) && mySlot !== cidSlots[myCid]){
        mySlot = cidSlots[myCid];
        setCamYaw();
        if (phase === 'ready' && LAY[mySlot]){
          cam.x = LAY[mySlot][0] * 0.62; cam.z = LAY[mySlot][1] * 0.62; clampCam(); applyCamera();
        }
      }
      const hs = {};
      pairs.forEach(function(p){ if (p && typeof p[1] === 'number' && cidSlots[p[0]] === p[1]) hs[p[1]] = true; });
      if (Object.keys(hs).length) humanSlots = hs;
      for (const s in humanSlots) if (cities[+s]) cities[+s].rate = PLAYER_RATE;
      applyCidNames();
    } else if (Array.isArray(names)){
      names.forEach(function(x){ if (x && typeof x.slot === 'number' && x.name && x.slot !== mySlot) netNames[x.slot] = String(x.name).slice(0, 8); });
    }
    if (myName && mySlot >= 0){ netNames[mySlot] = myName; netNameCid[mySlot] = myCid; }
  }
  /* ---- Supabase Realtime：presence 選房主 + 房主權威決定性 slot 分配 ---- */
  const cidLastSeen = {};
  function supaSync(){
    __NS.syncN++;
    if (!chan || !myTs) return;
    const st = chan.presenceState();
    const peers = [], seenCid = {};
    for (const k in st){
      const a = st[k];
      if (a && a.length){
        /* 取 nts（改名版本時間戳）最大嘅 meta，避免 presence 陣列亂序攞到舊名 */
        let best = a[0];
        for (let j = 0; j < a.length; j++){
          const m = a[j]; if (!m) continue;
          if ((+m.nts || 0) >= (+best.nts || 0)) best = m;
          if (m.cid && m.name) noteName(m.cid, m.name, m.nts);
        }
        if (best && best.cid && !seenCid[best.cid]){ seenCid[best.cid] = 1; peers.push(best); }
      }
    }
    if (!peers.length) return;
    peers.sort(function(a, b){ return (a.ts - b.ts) || (a.cid < b.cid ? -1 : 1); });
    const peerSet = {}, nowMs = Date.now();
    peers.forEach(function(p){ if (p.cid){ peerSet[p.cid] = true; cidLastSeen[p.cid] = nowMs; } });
    for (const ck in cidLastSeen) if (nowMs - cidLastSeen[ck] > 60000) delete cidLastSeen[ck];
    const hostP = peers[0];
    hostCid = hostP.cid || '';
    const prevRole = netRole, prevSlot = mySlot;
    netRole = (hostP.cid === myCid) ? 'host' : 'guest';
    if (prevRole === 'host' && netRole === 'guest'){
      /* 之前單獨入房自認房主攞咗 slot 0：轉做 guest 必須清走舊分配，唔好留低同房主撞 0 號 */
      cidSlots = {}; assignPairs = null; mySlot = -1;
    }

    let nextPairs = null;
    if (netRole === 'host'){
      nextPairs = [];
      const usedS = {}, usedC = {};
      function put(cid, s){
        if (!cid || s < 0 || s >= 12 || usedS[s] !== undefined || usedC[cid]) return false;
        nextPairs.push([cid, s]); usedS[s] = true; usedC[cid] = true; return true;
      }
      /* 一旦派過 slot 就鎖住（包括 ready 階段，防 presence 短暫波動縮名單）；房主固定 0，新加入補非零空位 */
      put(myCid, 0);
      const old = Array.isArray(assignPairs) && assignPairs.length ? assignPairs : Object.keys(cidSlots).map(function(c){ return [c, cidSlots[c]]; });
      old.slice().sort(function(a, b){ return a[1] - b[1]; }).forEach(function(p){
        if (p[0] === myCid) return;
        const grace = (phase !== 'ready') && (nowMs - (cidLastSeen[p[0]] || 0) < 6000);
        if (peerSet[p[0]] || grace) put(p[0], p[1]);
      });
      peers.forEach(function(p){
        if (!usedC[p.cid]){ let s = 1; while (s < 12 && usedS[s] !== undefined) s++; put(p.cid, s); }
      });
      assignPairs = nextPairs;
    } else {
      /* guest：只信房主 applyAssign 嘅名單；未收到前喺 ready 階段用同一公式預覽，絕不自己估位寫死 */
      if (Array.isArray(assignPairs) && assignPairs.length){
        nextPairs = assignPairs;
      } else if (phase === 'ready'){
        nextPairs = [[hostP.cid, 0]];
        peers.forEach(function(p){
          if (p.cid === hostP.cid) return;
          let s = 1; while (s < 12 && nextPairs.some(function(x){ return x[1] === s; })) s++;
          nextPairs.push([p.cid, s]);
        });
      } else nextPairs = [];
    }

    /* 由唯一 pairs 同步 cidSlots / slotOwners / humanSlots，所有 slot 都來自名單，絕冇重複或自佔位 */
    cidSlots = {};
    slotOwners = {};
    humanSlots = {};
    nextPairs.forEach(function(pr){
      if (!pr || typeof pr[1] !== 'number' || pr[1] < 0 || pr[1] >= 12 || slotOwners[pr[1]]) return;
      cidSlots[pr[0]] = pr[1]; slotOwners[pr[1]] = pr[0]; humanSlots[pr[1]] = true;
    });
    if (netRole === 'host') mySlot = 0;
    else if (typeof cidSlots[myCid] === 'number') mySlot = cidSlots[myCid];
    else {
      const usedS = { 0: true };
      for (const s in slotOwners) usedS[s] = true;
      let s = 1; while (s < 12 && usedS[s]) s++;
      mySlot = s;
    }
    humanSlots[mySlot] = true;
    if (prevSlot !== mySlot) setCamYaw();
    noteName(myCid, myName, myNameTs);
    applyCidNames();

    /* Supa 模式 guest 冇 welcome→init：cities 未建立前唔可以掂遊戲狀態 */
    if (!cities.length){ syncPicks(); init(); }
    for (const s in humanSlots) if (cities[+s]) cities[+s].rate = PLAYER_RATE;
    if (prevRole !== netRole) rtcClose();
    if (netRole === 'host') rtcSyncPeers();
    if (netRole === 'host' && phase === 'ready'){
      const humans = Object.keys(humanSlots).length;
      const newN = pickN(humans);
      if (newN !== chosenPlayers){ chosenPlayers = newN; syncPicks(); init(); }
    }
    /* 只有狀態真正變化先重新 track，避免 presence 無限循環 */
    const trackSig = [mySlot, netRole, Object.keys(humanSlots).length, chosenPlayers, myName].join('|');
    if (trackSig !== lastTrackSig){
      lastTrackSig = trackSig;
      chan.track({ cid: myCid, ts: myTs, slot: mySlot, n: chosenPlayers, name: myName, nts: myNameTs });
    }
    updateNetTag();
    setStat('房 ' + roomCode + '（Supabase）· ' + (netRole === 'host' ? '你係房主' : '你係玩家 ' + mySlot) +
      ' · ' + Object.keys(humanSlots).length + ' 人 · 純真人對戰' + (netRole === 'host' ? '' : '（等房主開戰）'));
    if (netRole === 'host'){
      let newPeerJoined = false;
      peers.forEach(function(p){
        if (p.cid && p.cid !== myCid && !knownCids[p.cid]){
          if (phase !== 'ready') send({ t: 'deny', to: p.cid, msg: '遊戲已開始，入唔到房' });
          else newPeerJoined = true;
        }
      });
      if (phase === 'ready'){
        if (newPeerJoined) resetLobbyCountdown(); else startLobbyIfNeeded();
      }
      peers.forEach(function(p){ if (p.cid) knownCids[p.cid] = 1; });
      supaAnnounce(prevRole !== 'host' || peers.length > 1);
    }
    updateLobby();
  }
  function supaAnnounce(force){
    if (mode !== 'supa' || netRole !== 'host' || !chan) return;
    const now = performance.now();
    if (!force && now - roomBeat < 1200) return;
    roomBeat = now;
    send({ t: 'room', seq: ++__NS.seq, n: chosenPlayers, p: phase, s: buildSnapshot(), names: lobbyNamesArr(), asg: assignPairs, cd: Math.ceil(lobbyT) });
  }
  let lastRetry = performance.now();
  function connectSupa(reconnect){
    if (!window.supabase){ setStat('⚠ Supabase SDK 未載入'); return false; }
    mode = 'supa';
    if (ws){ try { ws.close(); } catch (e) {} ws = null; }
    if (chan){ try { sb.removeChannel(chan); } catch (e) {} chan = null; }
    if (!sb) sb = window.supabase.createClient(SBCFG.url, SBCFG.key, { realtime: { params: { eventsPerSecond: 20 } } });
    setStat(reconnect ? '⚠ 連線中斷，正在自動重連…' : '連接 Supabase 房 ' + roomCode + '…');
    if (!reconnect){ myTs = Date.now(); netRole = 'offline'; mySlot = -1; humanSlots = {}; }
    chan = sb.channel('kfd_' + roomCode, { config: { broadcast: { self: false }, presence: { key: myCid } } });
    /* 診斷：追蹤邊個代碼離開頻道 */
    window.__kfdTrace = window.__kfdTrace || [];
    const _origUnsub = chan.unsubscribe.bind(chan);
    chan.unsubscribe = function(){
      try { window.__kfdTrace.push('UNSUB@' + (new Error().stack || '').split('\n').slice(1, 4).join(' | ')); } catch (e) {}
      return _origUnsub();
    };
    const chThis = chan;
    const alive = function(){ return chan === chThis && mode === 'supa'; };
    chan
      .on('broadcast', { event: 'msg' }, function(m){ if (alive() && m && m.payload) onMsg(m.payload); })
      .on('presence', { event: 'join' }, function(){ if (!alive()) return; supaSync(); supaAnnounce(false); })
      .on('presence', { event: 'leave' }, function(){ if (!alive()) return; supaSync(); supaAnnounce(true); if (netRole === 'host' && phase === 'ready') lobbyNow(); })
      .on('presence', { event: 'sync' }, function(){ if (alive()) supaSync(); })
      .subscribe(function(status){
        if (!alive()) return;
        if (status === 'SUBSCRIBED'){
          /* 死锁修复：即刻 track 自己 presence，唔係永遠冇 peers、永遠卡「連接中」 */
          chan.track({ cid: myCid, ts: myTs, slot: mySlot >= 0 ? mySlot : -1, n: chosenPlayers, name: myName, nts: myNameTs });
          noteName(myCid, myName, myNameTs);
          send({ t: 'hello', cid: myCid, slot: mySlot, name: myName, nts: myNameTs });
          supaSync();
        }
        else if (status === 'CHANNEL_ERROR' || status === 'TIMED_OUT'){
          setStat('⚠ Supabase 連線失敗：檢查 URL／anon key，同埋專案要啟用 Realtime');
        }
      });
    return true;
  }
  function connect(room, reconnect){
    roomCode = String(room || '').trim().toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8);
    if (!roomCode){ setStat('請輸入房號'); return; }
    saveName();
    if (loadSBCFG()){ connectSupa(!!reconnect); return; }
    /* ---- fallback：本機／relay WebSocket ---- */
    mode = 'ws';
    if (chan){ try { sb.removeChannel(chan); } catch (e) {} chan = null; }
    if (ws){ try { ws.close(); } catch (e) {} }
    const override = new URLSearchParams(location.search).get('ws');
    const proto = location.protocol === 'https:' ? 'wss:' : 'ws:';
    const base = override ? override.replace(/^ws+s?:\/\//, '') : (location.host || 'localhost:8787');
    const url = (override && override.indexOf('://') === 0 ? override.split('?')[0] : proto + '//' + base) + '/?room=' + roomCode + '&n=' + chosenPlayers;
    setStat('連接房間 ' + roomCode + '…');
    try { ws = new WebSocket(url); } catch (e){ setStat('連線失敗：' + e.message); return; }
    const wsThis = ws;
    ws.onopen = function(){ if (ws === wsThis) send({ t: 'join', room: roomCode }); };
    ws.onmessage = function(ev){ if (ws !== wsThis || netRole === 'offline' || !roomCode) return; let m; try { m = JSON.parse(ev.data); } catch (e) { return; } onMsg(m); };
    ws.onclose = function(){
      if (ws !== wsThis || netRole === 'offline') return;
      netRole = 'offline'; mySlot = 0; humanSlots = { 0: true };
      updateNetTag(); setStat('已斷線（轉回單機，可再撳連線）');
      init();
    };
    ws.onerror = function(){
      const isLocal = /^(localhost|127\.0\.0\.1|\[::1\])(:\d+)?$/.test(location.hostname);
      if (!override && !isLocal){
        setStat('⚠ 靜態網址冇同步伺服器。喺下面填 Supabase URL／anon key 用 Realtime，或本機行 node server.js 開 localhost:8787');
      } else if (override){
        setStat('⚠ 連唔到 relay ' + base + '，請確認 relay 已啟動');
      } else {
        setStat('⚠ 連唔到本機同步伺服器：請喺專案目錄行 node server.js（port 8787）');
      }
    };
  }
  /* ---- 自動配對：kfd_auto 頻道，最早撳嘅人開房廣播 pair，其他人跟住入房 ---- */
  let autoCh = null, autoOn = false, autoT0 = 0, autoRoom = '', autoPair = null, autoPairT = 0, autoHostBeat = 0, autoJoined = false, autoPairTs = 0;
  function stopAuto(){
    autoOn = false; autoRoom = ''; autoPair = null; autoJoined = false;
    if (autoCh){ try { sb.removeChannel(autoCh); } catch (e) {} autoCh = null; }
    const b = $('autoBtn'); if (b) b.textContent = '🎲 自動配對';
  }
  function startAuto(){
    if (autoOn){ stopAuto(); setStat('已取消自動配對'); return; }
    if (!window.supabase || !loadSBCFG()){ setStat('⚠ 自動配對需要 Supabase（連線設定未就緒）'); return; }
    saveName();
    autoOn = true; autoRoom = ''; autoPair = null; autoJoined = false;
    autoT0 = performance.now(); autoHostBeat = 0; autoPairT = 0; autoPairTs = Date.now();
    $('autoBtn').textContent = '配對中…（再撳取消）';
    setStat('自動配對中… 20 秒內有人撳就一齊開戰');
    if (!sb) sb = window.supabase.createClient(SBCFG.url, SBCFG.key, { realtime: { params: { eventsPerSecond: 20 } } });
    autoCh = sb.channel('kfd_auto_p14', { config: { broadcast: { self: false }, presence: { key: myCid } } });
    autoCh
      .on('broadcast', { event: 'pair' }, function(m){
        if (!autoOn || !m || !m.payload || !m.payload.room) return;
        if (!autoPair || (m.payload.ts || 0) < (autoPair.ts || 0)){
          if (!autoPair) autoPairT = performance.now();
          autoPair = m.payload;
        }
      })
      .on('presence', { event: 'sync' }, autoSync)
      .on('presence', { event: 'join' }, autoSync)
      .on('presence', { event: 'leave' }, autoSync)
      .subscribe(function(st){
        if (st === 'SUBSCRIBED'){ autoCh.track({ cid: myCid, ts: Date.now(), name: myName }); }
        else if (st === 'CHANNEL_ERROR' || st === 'TIMED_OUT'){ setStat('⚠ 自動配對連線失敗'); stopAuto(); }
      });
  }
  function autoSync(){
    if (!autoOn || !autoCh) return;
    const st = autoCh.presenceState(); const peers = [];
    for (const k in st){ const a = st[k]; if (a && a.length) peers.push(a[a.length - 1]); }
    if (!peers.length) return;
    peers.sort(function(a, b){ return (a.ts - b.ts) || (a.cid < b.cid ? -1 : 1); });
    if (peers[0].cid === myCid && !autoPair){
      /* 我係最早：畀 0.6 秒 presence 收斂避免雙人同時誤開兩間房，然後開房並每 1 秒廣播 pair */
      const now = performance.now();
      if (!autoRoom && now - autoT0 >= 600){
        autoRoom = 'M' + Math.random().toString(36).slice(2, 6).toUpperCase();
        if (!autoJoined){ autoJoined = true; connect(autoRoom); }
      }
      if (autoRoom && (!autoHostBeat || now - autoHostBeat > 1000)){
        autoHostBeat = now;
        autoCh.send({ type: 'broadcast', event: 'pair', payload: { room: autoRoom, ts: autoPairTs, cid: myCid } });
      }
    }
  }
  let lastAutoPoll = 0;
  function autoTick(now){
    if (!autoOn) return;
    if (now - lastAutoPoll > 500){ lastAutoPoll = now; autoSync(); }
    if (autoPair && now - autoPairT > 1200){
      const room = autoPair.room; stopAuto();
      setStat('配對成功 → 房 ' + room);
      connect(room);
      return;
    }
    if (!autoRoom && !autoPair && (now - autoT0) > 20000){
      stopAuto();
      setStat('20 秒內冇人配對。可再試，或撳「分享連結」叫朋友入嚟');
    }
  }
  function netLeave(){
    stopAuto(); rtcClose();
    mode = 'off';                       /* 即刻停咗 Net.tick 入面嘅 4 秒自動重連 */
    if (chan){
      try { chan.untrack(); } catch (e) {}
      try { chan.unsubscribe(); } catch (e) {}
      try { if (sb) sb.removeChannel(chan); } catch (e) {}
      chan = null;
    }
    if (ws){ try { ws.close(); } catch (e) {} ws = null; }
    netRole = 'offline'; mySlot = -1; humanSlots = {}; lobbyT = 0;
    slotOwners = {}; lastTrackSig = ''; cidSlots = {}; assignPairs = null;
    for (const k in nameByCid) delete nameByCid[k];
    for (const k in netNames) delete netNames[k];
    for (const k in netNameCid) delete netNameCid[k];
    for (const k in knownCids) delete knownCids[k];
    roomCode = '';
    try { if ($('lobbyNames')) $('lobbyNames').innerHTML = ''; } catch (e) {}
    over = false; endInfo = null; myDeadNotified = false;
    if ($('over')) $('over').classList.add('hide');
    if ($('count')) $('count').classList.add('hide');
    phase = 'ready';
    init();
    if (netRole === 'offline') mySlot = 0;
    humanSlots = { 0: true };
    if ($('lobby')) $('lobby').classList.add('hide');
    $('start').classList.remove('hide');
    if (typeof stripRoomFromUrl === 'function') stripRoomFromUrl();
    updateNetTag(); updateLobby(); renderLobby(0);
    setStat('🔌 已斷線離開房間（全部連線已切斷）');
  }
  function syncNameNow(){
    noteName(myCid, myName, myNameTs);
    if (mySlot >= 0){ netNames[mySlot] = myName; netNameCid[mySlot] = myCid; }
    if (mode === 'supa'){
      lastTrackSig = '';
      if (chan && chan.state === 'joined' && myTs) chan.track({ cid: myCid, ts: myTs, slot: mySlot, n: chosenPlayers, name: myName, nts: myNameTs });
      send({ t: 'hello', cid: myCid, slot: mySlot, name: myName, nts: myNameTs });
      if (netRole === 'host') supaAnnounce(true);
    } else if (ws && ws.readyState === 1){
      send({ t: 'hello', slot: mySlot, cid: myCid, name: myName, nts: myNameTs });
    }
    applyCidNames();
    updateLobby();
  }
  function noteSnapNames(nm){
    /* 快照名字作後備：只喺未有更新 hello/presence 名時填入（ts=0 唔會覆蓋較新資料） */
    for (let i = 0; i < nm.length && i < N; i++){
      if (!nm[i]) continue;
      const cid = slotOwners[i] || null;
      if (cid) noteName(cid, nm[i], 0); else netNames[i] = String(nm[i]).slice(0, 8);
    }
    applyCidNames();
  }
  function lobbyNow(){
    if (netRole !== 'host' || phase !== 'ready' || !roomCode) return;
    send({ t: 'lobby', cd: Math.ceil(lobbyT), names: lobbyNamesArr(), n: chosenPlayers, asg: assignPairs });
    supaAnnounce(true);
  }
  return { send: send, connect: connect, onMsg: onMsg, startAuto: startAuto, leave: netLeave, syncName: syncNameNow, lobbyNow: lobbyNow, cid: function(){ return myCid; }, noteSnapNames: noteSnapNames,
    SB_DEF_URL: SB_DEF_URL, SB_DEF_KEY: SB_DEF_KEY,
    __q: function(){ return { p2p: rtcCount(), rtt: __NS.rtt }; },
    __dbg: function(){
      const t = Math.max(1, (performance.now() - (__NS.t0 || performance.now())) / 1000);
      return { mode: mode, room: roomCode, chan: chan ? chan.state : null,
        presence: chan ? chan.presenceState() : null,
        ns: { sendPerSec: +( __NS.s / t).toFixed(1), recvPerSec: +(__NS.r / t).toFixed(1),
              sendKBps: +(__NS.sb / t / 1024).toFixed(1), recvKBps: +(__NS.rb / t / 1024).toFixed(1),
              rtt: __NS.rtt, syncN: __NS.syncN, p2p: rtcCount(), seq: __NS.seq, dup: __NS.dup } };
    },
    tick: function(now){
    lobbyTick(now); autoTick(now);
    if (!__NS.t0) __NS.t0 = now;
    if (mode === 'supa' && netRole === 'guest' && chan && chan.state === 'joined' && now - (__NS.pingPerf || 0) > 2000){
      __NS.pingPerf = now; __NS.pingT = Date.now(); send({ t: 'ping', id: __NS.pingT });
    }
    if (autoOn && phase !== 'ready') stopAuto();
    /* 真機 5G 偶爾斷 WebSocket：4 秒後自動重連並保留原本 slot／身份 */
    if (mode === 'supa' && roomCode && chan && chan.state !== 'joined' && now - lastRetry > 4000){
      lastRetry = now; connect(roomCode, true);
    }
    if (mode === 'supa'){
      /* 房主每 3 秒檢查 P2P：有 peer 靜靜斷咗（手機轉網）就自動重新握手，唔會永遠跌落 Supabase 慢速後備 */
      if (netRole === 'host' && now - (__NS.rtcChk || 0) > 3000){ __NS.rtcChk = now; rtcSyncPeers(true); }
      if (netRole === 'host' && (phase === 'play' || phase === 'count')){
        /* 單位串瘦身咗 + guest 有插值：兵多時只輕微放慢；P2P 走不可靠通道零重傳成本 */
        const iv = rtcCount() ? (entities.length > 700 ? 170 : entities.length > 420 ? 140 : entities.length > 260 ? 110 : entities.length > 120 ? 90 : 75)
          : (entities.length > 350 ? 850 : entities.length > 150 ? 560 : entities.length > 50 ? 360 : 240);
        if (now - beat > iv){ beat = now; send({ t: 'state', seq: ++__NS.seq, s: buildSnapshot(), n: chosenPlayers, asg: assignPairs }); }
      }
      return;
    }
    if (netRole === 'host' && phase === 'play'){
      const iv = entities.length > 350 ? 520 : entities.length > 150 ? 340 : entities.length > 50 ? 220 : 120;
      if (now - beat > iv){ beat = now; send({ t: 'state', seq: ++__NS.seq, s: buildSnapshot(), n: chosenPlayers, asg: assignPairs }); }
    }
  }};
})();
window.__NET = Net.__dbg;
window.__SNAP = function(){ try { return buildSnapshot(); } catch (e) { return { __err: String(e) }; } };
window.__COINS = function(){ return coins.map(function(c){ return { id: c.id, x: c.x, z: c.z, v: c.v, t: c.t, dur: c.dur }; }); };
window.__TOWERS = function(){ return towers.map(function(t){ return { id: t.id, owner: t.owner, x: t.x, z: t.z, hp: t.hp }; }); };
window.__HAND = function(){ return { hand: handCards.slice(), queue: cardQueue.slice() }; };
window.__CARDDBG = function(){ return { active: cardDrag ? cardDrag.active : false, ok: cardDrag ? cardDrag.ok : false, vis: cardRangeGroup.visible, x: cardRangeGroup.position.x, y: cardRangeGroup.position.y, z: cardRangeGroup.position.z }; };
window.__SUPER = function(slot, kind){
  if (slot === undefined) return { slot: sult.slot, kind: sult.kind, nextAt: sult.nextAt, elapsed: elapsed, inkRem: Math.max(0, sult.inkUntil - elapsed) };
  if (kind) { grantSuperUlt(slot, kind); return true; }
  return netCmd({ c: 'sult' });
};
window.__WEIRD = function(kind){ return kind ? startWeirdEvent(kind) : { kind: weirdState.bannerKind, zombies: zombies.length, ufos: ufos.length, tornadoes: tornadoes.length, chickens: chickens.length, meteors: meteors.length, abducted: entities.filter(function(e){ return e.alive && e.abducted; }).length, returned: ufoReturnedCount, swirled: entities.filter(function(e){ return e.alive && !!e.swirl; }).length }; };
window.__PSTATS = function(slot){ return pStatsOf(slot === undefined ? 0 : slot); };
window.__SETKILLS = function(slot, k){ pStatsOf(slot).kills = k; };
window.__SETTIME = function(sec){ timeLeft = sec; };
window.__HURT = function(faction, count){ let n = 0; for (let i = 0; i < entities.length; i++){ const e = entities[i]; if (e.alive && e.faction === faction){ e.hp = 0.1; e.troops = Math.max(1, e.troops || 1); killEntity(e, 0); n++; if (n >= (count || 1)) break; } } return n; };
window.__DROPTEST = function(x, z){ dropOneCoin(x, z, 5); };
window.__SPAWNF = function(faction, k, n, x, z){ const g = createPlayerSquad(x, z, false, faction, "line"); for(let i=0;i<(n||4);i++) addSoldierToSquad(g, k||"sword", false); return g.id; };
window.__RUNCMD_FROM = function(c, from){ return runCmd(c, from); };
window.__DEADVIEW = function(){ return { deadClass: document.body.classList.contains('dead-view'), bar: $('deadOverlayBar').textContent, chipShown: $('sqChip').classList.contains('show'), grayFilter: getComputedStyle(cv).filter }; };
window.__AIINFO = function(){
  const homes = [];
  for (let i = 0; i < N && i < cities.length; i++){
    const c = cities[i];
    if (!c || !c.home) continue;
    homes.push({ id: i, alive: c.alive, human: !!humanSlots[i], vis: !!(c.group && c.group.visible), lbl: c.labelEl ? c.labelEl.style.display !== 'none' : false, pool: +(poolTotal(c.pool)).toFixed(1) });
  }
  const marchByOwner = {};
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (!g.dead && g.kind === 'march') marchByOwner[g.owner] = (marchByOwner[g.owner] || 0) + 1;
  }
  return { noAI: noAI(), netRole: netRole, phase: phase, humanSlots: Object.keys(humanSlots).map(Number), homes: homes, aliveHomes: homes.filter(h => h.alive).length, visibleHomeCastles: homes.filter(h => h.vis && h.lbl).length, marchByOwner: marchByOwner };
};
window.__FORCE_HUMAN_SLOT = function(slot, isH){ if (isH) humanSlots[slot] = true; else delete humanSlots[slot]; };
window.__SPAWNTIER = function(faction, tier, n, x, z, typeKey){
  const g = createPlayerSquad(x, z, false, faction, "rush");
  for (let i = 0; i < (n || 1); i++){
    const e = makeEntity(typeKey || "sword", faction, tier >= 2 ? 100 : tier >= 1 ? 20 : 1, false, false, tier);
    e.group = g; e.x = x + (i - (n || 1) / 2) * 0.8; e.z = z;
    e.gx = e.x; e.gz = e.z; e.mesh.position.set(e.x, GROUND, e.z);
    g.entities.push(e);
  }
  return g.id;
};
window.__SAYTEST = function(m){ lastSayAt = 0; say(m); return { text: $('ticker').textContent, show: $('ticker').classList.contains('show') }; };
window.__TWISTER = function(){ const out = []; weirdMeshes.forEach(function(m, k){ if (m.userData.tornadoParts) out.push({ key:k, layers:m.userData.tornadoParts.layers.length, ribbons:m.userData.tornadoParts.ribbons.length, debris:m.userData.tornadoParts.debris.length }); }); return out; };
window.__TYPES = function(){ const out = {}; for (const k in T) out[k] = { cd: T[k].cd, dmg: T[k].dmg, range: T[k].range }; return out; };
window.__TBDBG = function(x, z){ return { err: towerPlacementError(mySlot, x, z), werr: wallPlacementError(mySlot, x, z), home: myHomeCastles(mySlot).map(function(c){return [c.id,c.x,c.z,c.alive,c.home,c.owner];}), gold: goldOf(mySlot), towers: towers.length }; };
window.__BUILD = function(){ return { towers: towers.map(function(t){ return { id:t.id, owner:t.owner, x:t.x, z:t.z, lv:t.lv, hp:t.hp, maxHp:t.maxHp, vis:!!(t.mesh&&t.mesh.visible) }; }),
  walls: walls.map(function(w){ return { id:w.id, owner:w.owner, x:w.x, z:w.z, hp:w.hp, rot:w.rot }; }),
  homeRange: TOWER_HOME_RANGE, aimTower: aimTower, aimWall: aimWall, ringVis: buildHomeRing.visible }; };
window.__W2S = function(wx, wz){ const p = project(wx, 0.05, wz); const r = cv.getBoundingClientRect(); return { x: r.left + p.x, y: r.top + p.y }; };

const QP = new URLSearchParams(location.search);
$('roomIn').value = QP.get('room') || '';
$('nameIn').value = myName;
$('nameIn').addEventListener('input', function(){
  myName = ($('nameIn').value || '').trim().slice(0, 8);
  myNameTs = Math.max(Date.now(), myNameTs + 1);
  if (myName) localStorage.setItem('kfd_name', myName);
  if (mySlot >= 0) netNames[mySlot] = myName || fallbackName(mySlot);
  if (Net.syncName) Net.syncName();
});
(function(){
  const u = (QP.get('supa') || '').trim(), k = (QP.get('sbkey') || '').trim();
  if (u){ localStorage.setItem('kfd_sbUrl', u); localStorage.setItem('kfd_sbKey', k); }
  $('sbUrl').value = localStorage.getItem('kfd_sbUrl') || Net.SB_DEF_URL || '';
  $('sbKey').value = localStorage.getItem('kfd_sbKey') || Net.SB_DEF_KEY || '';
})();
$('sbSave').addEventListener('click', function(){
  Snd.ensure(); Snd.click();
  const u = $('sbUrl').value.trim().replace(/\/+$/, ''), k = $('sbKey').value.trim();
  if (u){ localStorage.setItem('kfd_sbUrl', u); localStorage.setItem('kfd_sbKey', k); localStorage.removeItem('kfd_sbOff'); setStat('已儲存 Supabase 設定 · 連線將用 Realtime'); }
  else { localStorage.removeItem('kfd_sbUrl'); localStorage.removeItem('kfd_sbKey'); localStorage.setItem('kfd_sbOff', '1'); setStat('已清除 Supabase 設定（用本機 WS）'); }
});
function copyText(txt, okMsg){
  const done = function(){ setStat(okMsg); };
  if (navigator.clipboard && navigator.clipboard.writeText){
    navigator.clipboard.writeText(txt).then(done, function(){ fallbackCopy(txt); setStat(okMsg); });
  } else { fallbackCopy(txt); setStat(okMsg); }
}
function fallbackCopy(txt){
  const ta = document.createElement('textarea');
  ta.value = txt; ta.style.position = 'fixed'; ta.style.opacity = '0';
  document.body.appendChild(ta); ta.select();
  try { document.execCommand('copy'); } catch (e) {}
  document.body.removeChild(ta);
}
$('share').addEventListener('click', function(){
  Snd.ensure(); Snd.click();
  saveName();
  let code = roomCode;
  if (!code){
    code = 'R' + Math.random().toString(36).slice(2, 6).toUpperCase();
    $('roomIn').value = code;
    Net.connect(code);
  }
  const base = location.origin && location.origin !== 'null' ? location.origin + location.pathname : location.href.split('?')[0];
  const sc = QP.get('sharecode') || '';
  const link = base + '?room=' + code + (sc ? '&sharecode=' + encodeURIComponent(sc) : '');
  copyText(link, '🔗 已複製連結，傳俾朋友即刻入房：房 ' + code);
});
function stripRoomFromUrl(){
  try {
    if (location.search.indexOf('room=') >= 0 && window.history && history.replaceState){
      const u = new URL(location.href);
      u.searchParams.delete('room');
      history.replaceState(null, '', u.pathname + u.search + u.hash);
    }
  } catch (e) {}
}
function doFullLeave(){
  Snd.ensure(); Snd.click();
  Net.leave();
  stripRoomFromUrl();
  setStat('🔌 已完全斷線，回到單機主選單');
}
$('netLeaveBtn').addEventListener('click', doFullLeave);
$('lobbyLeaveBtn').addEventListener('click', function(ev){ ev.stopPropagation(); doFullLeave(); say('🔌 <b>已斷線</b>'); });
$('overLeave').addEventListener('click', function(ev){ ev.stopPropagation(); doFullLeave(); });
$('againMatch').addEventListener('click', function(){
  Snd.ensure(); Snd.click(); saveName();
  Net.leave();
  stripRoomFromUrl();
  over = false; phase = 'ready';
  $('over').classList.add('hide'); $('count').classList.add('hide');
  $('start').classList.remove('hide');
  renderLobby(0);
  setStat('已斷線離開原房間，自動配對新對手中…');
  setTimeout(function(){
    Net.startAuto();
    setStat('🔌 已斷線 · 自動配對中… 搵到新對手會入新房 10 秒後開戰');
  }, 350);
});
$('autoBtn').addEventListener('click', function(){
  Snd.ensure(); Snd.click();
  Net.startAuto();
});

/* ================= 重新整理掣 + 新版本自動提醒 ================= */
function forceRedirectRefresh(){
  try {
    const u = new URL(location.href);
    u.searchParams.set('_r', String(Date.now())); /* 每次唔同 query 避開快取，保證攞到最新 HTML */
    location.replace(u.toString());
  } catch (e) {
    try { location.reload(); } catch (e2) {}
  }
}
function doRefreshClick(){
  try { Snd.ensure(); Snd.click(); } catch (e) {}
  forceRedirectRefresh();
}
$('refreshBtn').addEventListener('click', doRefreshClick);
$('startRefreshBtn').addEventListener('click', doRefreshClick);
$('verBanner').addEventListener('click', doRefreshClick);

const MY_BUILD = (function(){ const m = document.querySelector('meta[name="kfd-build"]'); return m ? m.content : ''; })();
let lastVerChk = 0, verNotified = false;
function showNewVerBanner(){
  $('verBanner').classList.remove('hide');
  $('refreshBtn').classList.add('newVer');
  if (!verNotified){
    verNotified = true;
    try { say('✨ <b>有新版本</b> · 撳 🔄 更新'); } catch (e) {}
  }
}
function checkNewVersion(force){
  if (location.protocol.indexOf('http') !== 0 || !MY_BUILD || MY_BUILD.length < 8) return;
  const now = Date.now();
  if (!force && (now - lastVerChk < 25000 || document.hidden)) return;
  lastVerChk = now;
  try {
    fetch(location.origin + location.pathname + '?_verchk=' + now, { cache: 'no-store' })
      .then(function(r){ return r.ok ? r.text() : ''; })
      .then(function(txt){
        if (!txt) return;
        const m = txt.match(/name="kfd-build"\s+content="([^"]+)"/);
        if (m && m[1] && m[1] !== MY_BUILD) showNewVerBanner();
      })
      .catch(function(){});
  } catch (e) {}
}
setTimeout(function(){ checkNewVersion(true); }, 8000);
setInterval(function(){ checkNewVersion(false); }, 30000);
document.addEventListener('visibilitychange', function(){ if (!document.hidden) checkNewVersion(false); });
window.__CHKVER = function(){ checkNewVersion(true); };
window.__MYBUILD = MY_BUILD;
$('netJoin').addEventListener('click', function(){
  Snd.ensure(); Snd.click();
  saveName();
  const v = $('roomIn').value.trim().toUpperCase().replace(/[^A-Z0-9]/g, '').slice(0, 8) || 'ROOM1';
  $('roomIn').value = v;
  Net.connect(v);
});
if (QP.get('room')) Net.connect(QP.get('room'));

/* ================= 啟動 ================= */
playerRing = new THREE.Mesh(
  new THREE.RingGeometry(0.88, 1.0, 40),
  new THREE.MeshBasicMaterial({ color: 0xffffff, transparent: true, opacity: 0.8, side: THREE.DoubleSide, depthWrite: false })
);
playerRing.rotation.x = -Math.PI / 2; playerRing.position.y = 0.04; scene.add(playerRing);

targetRing = new THREE.Mesh(
  new THREE.RingGeometry(0.86, 1.0, 40),
  new THREE.MeshBasicMaterial({ color: 0xffd166, transparent: true, opacity: 0.7, side: THREE.DoubleSide, depthWrite: false })
);
targetRing.rotation.x = -Math.PI / 2; targetRing.position.y = 0.04; targetRing.visible = false; scene.add(targetRing);

devilZoneRing = new THREE.Mesh(
  new THREE.RingGeometry(DEVIL_ZONE_R - 0.12, DEVIL_ZONE_R, 64),
  new THREE.MeshBasicMaterial({ color: 0xb56bff, transparent: true, opacity: 0.26, side: THREE.DoubleSide, depthWrite: false })
);
devilZoneRing.rotation.x = -Math.PI / 2; devilZoneRing.position.y = 0.045; scene.add(devilZoneRing);
devilFill = new THREE.Mesh(
  new THREE.CircleGeometry(1, 48),
  new THREE.MeshBasicMaterial({ color: 0x9d4edd, transparent: true, opacity: 0.34, side: THREE.DoubleSide, depthWrite: false, blending: THREE.AdditiveBlending })
);
devilFill.rotation.x = -Math.PI / 2; devilFill.position.y = 0.041; devilFill.visible = false; scene.add(devilFill);
/* 地面紫色進度環：跟住圈入面嘅秒數慢慢生長（畫喺地上，唔係畫面 HUD） */
devilArcRing = new THREE.Mesh(
  new THREE.RingGeometry(DEVIL_ZONE_R - 0.46, DEVIL_ZONE_R - 0.12, 120, 1, Math.PI * 0.5, Math.PI * 2),
  new THREE.MeshBasicMaterial({ color: 0xb56bff, transparent: true, opacity: 0.95, side: THREE.DoubleSide, depthWrite: false })
);
devilArcRing.rotation.x = -Math.PI / 2; devilArcRing.position.y = 0.05; devilArcRing.visible = false;
devilArcRing.geometry.setDrawRange(0, 0); scene.add(devilArcRing);
devilSecCv = document.createElement('canvas'); devilSecCv.width = 256; devilSecCv.height = 128;
devilSecTex = new THREE.CanvasTexture(devilSecCv);
devilSecSprite = new THREE.Sprite(new THREE.SpriteMaterial({ map: devilSecTex, transparent: true, depthWrite: false }));
devilSecSprite.position.set(0, 2.5, 0); devilSecSprite.scale.set(3.0, 1.5, 1); devilSecSprite.visible = false; scene.add(devilSecSprite);

window.__G = function(){ return {
  roomCode: roomCode, lobbyT: lobbyT,
  mySlot: mySlot, netRole: netRole, phase: phase, timeLeft: timeLeft, elapsed: elapsed,
  humanSlots: Object.keys(humanSlots).map(Number), netNames: Object.assign({}, netNames),
  camYaw: camYaw, cam: { x: cam.x, z: cam.z, zoom: cam.zoom },
  cities: cities.map(function(c){ return { id: c.id, owner: c.owner, hp: c.hp, alive: c.alive, x: c.x, z: c.z, pool: { sword: c.pool.sword, arch: c.pool.arch, pike: c.pool.pike } }; }),
  groups: groups.filter(function(g){ return !g.dead; }).map(function(g){ return { id: g.id, owner: g.owner, kind: g.kind, form: g.form, x: g.x, z: g.z, order: g.order, sel: g.sel, n: g.entities.length }; }),
  units: entities.length, stats: { spawns: stats.spawns, kills: stats.kills, holds: stats.holds, captures: stats.captures },
  elite: eliteOf(mySlot), sk: skOf(mySlot)
}; };
window.__CMD = function(c){ return runCmd(Object.assign({ slot: mySlot, force: true }, c)); };
window.__NETCMD = netCmd;
window.__CAP = function(cityId, ownerSlot){ captureCity(cities[cityId], { owner: ownerSlot }); };
window.__END = function(reason, winnerSlot){ endGame(reason, winnerSlot); };
window.__DEATHS = function(){ return deaths.map(function(d){ return d || null; }); };
window.__ULT = function(slot){ return ultOf(slot === undefined ? mySlot : slot).charge; };
window.__SETULT = function(slot, v){ ultOf(slot).charge = v; };
window.__CAMTO = function(x, z, zoom){ cam.x = x; cam.z = z; if (zoom) cam.zoom = zoom; clampCam(); applyCamera(); };
window.__TIERS = function(slot){
  const r = { t0: 0, t1: 0, t2: 0, evoing: 0 };
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || (slot !== undefined && e.faction !== slot)) continue;
    if (e.tier === 1) r.t1++; else if (e.tier === 2) r.t2++; else r.t0++;
    if (e.evoing) r.evoing++;
  }
  return r;
};
window.__TROOPS = myTypeTroops;
window.__GOLD = function(slot, n){ golds[slot] = n; };
window.__EVO = function(on){ window.__noEvo = (on === false); };
window.__AUTO = function(on){ window.__noAutoSpawn = (on === false); };
window.__PROBE4 = function(eid){
  for (let i = 0; i < entities.length; i++) if (entities[i].eid === eid){
    const e = entities[i], out = { x: e.x, z: e.z, faction: e.faction, stun: e.stunT, slip: e.slipT, abduct: !!e.abducted, swirl: !!e.swirl, evoing: !!e.evoing, atk: e.atk };
    for (const [nm, dx, dz] of [['W', -0.06, 0], ['E', 0.06, 0], ['N', 0, -0.06], ['S', 0, 0.06]]){
      const nx = e.x + dx, nz = e.z + dz;
      let wallHit = null, wallEsc = false;
      for (let wi = 0; wi < walls.length; wi++){ const w = walls[wi]; if (w.hp > 0 && inWallBox(nx, nz, w)) { wallHit = { id: w.id, wx: +w.x.toFixed(2), wz: +w.z.toFixed(2), rot: +w.rot.toFixed(2) }; wallEsc = wallEscapeOK(e, nx, nz, w); break; } }
      neighbors(nx, nz, _nb); let enemyBlock = null;
      for (let j = 0; j < _nb.length; j++){ const o = _nb[j]; if (o !== e && o.alive && o.faction !== e.faction && (o.x - nx)*(o.x - nx) + (o.z - nz)*(o.z - nz) < MOVE_MIN*MOVE_MIN) enemyBlock = { eid: o.eid, f: o.faction, x: +o.x.toFixed(2), z: +o.z.toFixed(2) }; }
      out[nm] = { ok: !wallHit && !enemyBlock, wallHit, wallEsc, enemyBlock };
    }
    return out;
  }
  return null;
};
window.__TELEPORT = function(eid, x, z){ for (let i = 0; i < entities.length; i++) if (entities[i].eid === eid){ entities[i].x = x; entities[i].z = z; entities[i].moveDone = false; return true; } return false; };
window.__WALLS = function(){ return walls.map(function(w){ return { id: w.id, owner: w.owner, x: w.x, z: w.z, hp: w.hp, rot: w.rot || 0 }; }); };
window.__CITIES = function(){ return cities.map(function(c){ return { id: c.id, owner: c.owner, x: c.x, z: c.z, home: !!c.home, alive: c.alive }; }); };
window.__UNITDBG = function(eid){ for (let i = 0; i < entities.length; i++) if (entities[i].eid === eid){ const e = entities[i]; return { x: e.x, z: e.z, offx: e.offx, offz: e.offz, md: e.moveDone, avT: e.avoidT, avX: e.avoidVX, avZ: e.avoidVZ, sh: e.shrinkT, st: e.stunT, sl: e.slipT, frz: e.frozen, atk: e.atk, cd: e.cd, gs: e.group && e.group.state, hr: e.group && e.group.homeRally, nV: e._navX, nT: e._navT }; } return null; };
window.__MOVEPROBE = function(slot){
  const s = slot === undefined ? mySlot : slot;
  const out = [];
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive || e.faction !== s || !e.group || e.group.kind !== 'player') continue;
    const g = e.group, op = g.orderPoint || { x: g.x, z: g.z };
    let inWall = false;
    for (let wi = 0; wi < walls.length; wi++){
      const w = walls[wi]; if (w.hp <= 0) continue;
      const dx = e.x - w.x, dz = e.z - w.z, cs = Math.cos(w.rot || 0), sn = Math.sin(w.rot || 0);
      if (Math.abs(dx * cs - dz * sn) < 0.85 && Math.abs(dx * sn + dz * cs) < 0.42) inWall = true;
    }
    let nearOther = 99;
    for (let j = 0; j < entities.length; j++){
      const o = entities[j];
      if (o === e || !o.alive || (o.group && o.group === e.group)) continue;
      nearOther = Math.min(nearOther, Math.hypot(o.x - e.x, o.z - e.z));
    }
    out.push({ eid: e.eid, gid: g.id, k: e.type, tier: e.tier || 0, devil: !!e.devil,
      x: +e.x.toFixed(2), z: +e.z.toFixed(2), opx: +op.x.toFixed(2), opz: +op.z.toFixed(2),
      slotX: +(op.x + e.offx).toFixed(2), slotZ: +(op.z + e.offz).toFixed(2),
      md: !!e.moveDone, otype: g.order ? g.order.type : '', hr: !!g.homeRally,
      st: g.state, arrived: !!g.arrived, tgt: e.target ? (e.target.eid || 'city') : 0,
      inWall: inWall, nearOther: +nearOther.toFixed(2), moving: e.moving || 0 });
  }
  return out;
};
window.__DEVIL = function(){ return Object.assign({}, devilState); };
window.__OFFS = function(gid){ const g = findGroup(gid); if (!g) return null; return { form: g.form, op: g.orderPoint, es: g.entities.filter(function(e){ return e.alive; }).map(function(e){ return { x: +e.x.toFixed(2), z: +e.z.toFixed(2), ox: +e.offx.toFixed(2), oz: +e.offz.toFixed(2), md: !!e.moveDone, gid: e.group ? e.group.id : -1, atk: +(e.atk || 0).toFixed(2), tgt: e.target ? e.target.eid : 0, stun: +(e.stunT || 0).toFixed(2), frz: +(e.frozen || 0).toFixed(2), mov: e.moving }; }) }; };
window.__DEVILBOLTS = function(){ return devilBolts.length; };
window.__DEVILFALL = function(){ return devilFall; };
window.__CNT = function(slot){ return countFactionUnits(slot === undefined ? mySlot : slot); };
window.__SELINFO = function(){ const s = selectedSquad(); return { selectedGid: selectedGid, selGids: selGids.slice(), selIds: groups.filter(function(g){ return !g.dead && g.sel === mySlot; }).map(function(g){ return g.id; }), squad: s ? { id: s.id, x: s.x, z: s.z, n: s.entities.length, ox: s.orderPoint && s.orderPoint.x, oz: s.orderPoint && s.orderPoint.z, otype: s.order && s.order.type } : null }; };
window.__DEVILRING = function(){ return { hudExists: !!document.getElementById('summonHud'), arcVis: !!(devilArcRing && devilArcRing.visible), arcDraw: devilArcRing ? devilArcRing.geometry.drawRange.count : -1, arcY: devilArcRing ? devilArcRing.position.y : -1, fillVis: devilFill.visible, fillScale: +devilFill.scale.x.toFixed(3), secVis: !!(devilSecSprite && devilSecSprite.visible), secTxt: devilSecLastTxt }; };
window.__SKYDARK = function(){ return { hemi: +hemiLight.intensity.toFixed(3), sun: +sun.intensity.toFixed(3), dark: +skyDark.toFixed(3), bg: scene.background.getHexString(), ov: ($('demonSky') || {}).style ? $('demonSky').style.opacity : '', fill: devilFill ? (devilFill.visible ? +devilFill.scale.x.toFixed(2) : 0) : -1 }; };
window.__DEVILDEATHS = function(slot){ return factionDeaths[slot === undefined ? mySlot : slot] || 0; };
window.__DEVILSET = function(o){ Object.assign(devilState, o || {}); };
window.__DEVILSPAWN = function(slot){ return spawnDevilKing(slot === undefined ? mySlot : slot); };
window.__DEVILPOS = function(){ const d = devilState; for (let i = 0; i < entities.length; i++) if (entities[i].devil && entities[i].alive) return { x: entities[i].x, z: entities[i].z, hp: entities[i].hp, faction: entities[i].faction, eid: entities[i].eid, gid: entities[i].group ? entities[i].group.id : -1 }; return null; };
window.__TARGETBAR = function(){ const e = $('orderBar'); return { text: e.textContent, cls: e.className }; };
window.__UPG = function(slot, k){ return upgOf(slot)[k]; };
window.__GIANTS = function(){ return entities.filter(function(e){ return e.giant && e.alive; }).map(function(e){ return { k: e.type, troops: e.troops, hp: Math.round(e.hp) }; }); };
window.__FX = function(){ return spellFx; };
window.__FACTIONS = function(){ const by = {}; for (let i = 0; i < entities.length; i++){ const e = entities[i]; if (e.alive) by[e.faction] = (by[e.faction] || 0) + 1; } return by; };

applyCamera();
init();
resize();

const ZQ = parseFloat((location.search.match(/zoom=([\d.]+)/) || [])[1] || '0');
if (ZQ > 0){ cam.zoom = Math.max(ZOOM_MIN, Math.min(ZOOM_MAX, ZQ)); clampCam(); applyCamera(); }

let lastT = 0;
const WARM = parseInt((location.search.match(/warm=(\d+)/) || [])[1] || '0', 10);
if (WARM > 0){
  $('start').style.display = 'none';
  $('count').style.display = 'none';
  phase = 'play'; running = true;
  for (let i = 0; i < WARM; i++){
    update(1 / 60, i * 16.7);
    updateVisuals(1 / 60, i * 16.7);
  }
}
let __p0 = 0;
function __pmark(k){
  const t = performance.now();
  if (__p0){ const last = __PR[__PR.length - 1]; if (last) last[k] = +(t - __p0).toFixed(2); }
  __p0 = t;
}
window.__PERF = function(){
  const s = __PR.slice(-90);
  function avg(k){ return +(s.reduce((a, b) => a + (b[k] || 0), 0) / Math.max(1, s.length)).toFixed(2); }
  const ri = renderer.info.render;
  return { frames: s.length, update: avg('update'), net: avg('net'), vis: avg('vis'),
    render: avg('render'), total: avg('total'), calls: ri.calls, tris: ri.triangles,
    lines: ri.lines, dpr: renderer.getPixelRatio(), quality: QUALITY, units: entities.length };
};
let __domLast = 0, __qLast = 0, __qGood = 0, __lastFrame = 0;
function autoQuality(now){
  if (!IS_MOBILE || now - __qLast < 2500 || __PR.length < 40) return;
  __qLast = now;
  const s = __PR.slice(-40);
  const af = s.reduce((a, b) => a + (b.gap || 16.7), 0) / s.length;
  if (af > 27 && QUALITY > 0){
    QUALITY--; applyQuality();
    if (QUALITY === 0){ pathMesh.visible = false; for (let i = 0; i < clouds.length; i++) clouds[i].g.visible = false; }
    say('⚡ 已自動切換流暢模式（保持順暢）'); __qGood = 0;
  } else if (af < 18 && QUALITY < 2){
    __qGood += 2500;
    if (__qGood >= 12000){ QUALITY++; applyQuality(); if (QUALITY > 0){ pathMesh.visible = true; for (let i = 0; i < clouds.length; i++) clouds[i].g.visible = true; } __qGood = 0; }
  } else __qGood = 0;
}
function loop(now){
  requestAnimationFrame(loop);
  try {
    const __t0 = performance.now();
    window.__curStage = 'count';
    if (!lastT) lastT = now;
    const dt = Math.min((now - lastT) / 1000, 0.05);
    lastT = now;
    __pmark('gap');
    if (phase === 'count' && netRole !== 'guest') tickCountdown(dt);
    window.__curStage = 'update';
    if (netRole === 'host') syncNoAIHost();
    if (phase === 'play' && netRole !== 'guest') update(dt, now);
    else if (netRole === 'guest'){
      window.__curStage = 'guestSkills'; updateSkills(dt);
    }
    __pmark('update');
    window.__curStage = 'netTick'; Net.tick(now);
    __pmark('net');
    window.__curStage = 'updateVisuals'; updateVisuals(dt, now);
    window.__curStage = 'applyCamera'; applyCamera();
    if (hitShake > 0){
      hitShake = Math.max(0, hitShake - dt * 1.2);
      camera.position.x += (Math.random() - 0.5) * hitShake;
      camera.position.y += (Math.random() - 0.5) * hitShake * 0.6;
    }
    __pmark('vis');
    renderer.render(scene, camera);
    __pmark('render');
    const __tot = +(performance.now() - __t0).toFixed(2);
    __PR.push({ total: __tot, gap: __lastFrame ? +(now - __lastFrame).toFixed(2) : 16.7 });
    __lastFrame = now;
    if (__PR.length > 120) __PR.shift();
    if (now - __domLast >= 100){ __domLast = now; syncHud(); updateCards(); updatePill(); syncSuperUltBtn(); syncWeirdBanner(); syncSummonUi(); syncSummonCue(); updateInkOverlay(); }
    autoQuality(now);
  } catch (err){
    if (!window.__kfdErrShown){
      window.__kfdErrShown = true;
      const txt = ((err && err.stack) || (err && err.message) || String(err)).split('\n').slice(0, 4).join('\n');
      showErrOverlay(txt);
    }
    window.__lastStage = window.__curStage; window.__lastErr = String(err);
    throw err;
  }
}
requestAnimationFrame(loop);

})();
</script>
</body>
</html>
