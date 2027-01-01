<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no,viewport-fit=cover">
<title>王國大亂鬥 3D · 分兵陣型＋多人同步 v13</title>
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
    position:absolute;left:10px;top:42px;z-index:5;border-radius:14px;padding:6px 7px 7px;
    background:linear-gradient(180deg,rgba(68,38,8,.96),rgba(34,18,6,.96));border:2px solid #ffd166;
    box-shadow:0 0 0 2px rgba(255,160,20,.35),0 0 22px rgba(255,196,40,.75),0 5px 0 rgba(20,10,0,.5);
  }
  #ultBox.ultHide{display:none}
  #stage.has-ult #ticker{top:186px}
  #stage.has-ult #sqChip{top:228px}
  #ultBox:not(.ultHide){animation:ultPop .32s cubic-bezier(.2,1.6,.4,1),ultGlow .65s ease-in-out .32s infinite alternate}
  .ultTtl{font-size:11px;font-weight:900;color:#ffe27a;text-align:center;margin-bottom:5px;letter-spacing:.5px;text-shadow:0 1px 0 #2a1600}
  .ultBtns{display:flex;gap:6px}
  .ultBtn{
    width:86px;min-height:50px;border-radius:11px;border:2px solid #2a1606;padding:4px 3px;cursor:pointer;
    font-family:inherit;font-size:14px;font-weight:900;color:#3a1c00;display:flex;flex-direction:column;align-items:center;justify-content:center;line-height:1.2;
    background:linear-gradient(180deg,#fff08a,#f5a623);box-shadow:0 3px 0 #1a0c04,inset 0 2px 0 rgba(255,255,255,.6);
  }
  #ultGuard{background:linear-gradient(180deg,#c8f0ff,#4aa8ff);color:#082544}
  .ultBtn small{font-size:9.5px;font-weight:800;opacity:.85;margin-top:1px}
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
  #skills{position:absolute;right:9px;bottom:50px;z-index:3;display:flex;flex-direction:column;align-items:flex-end;gap:9px}
  .sk{
    position:relative;width:52px;height:52px;border-radius:50%;border:3px solid #1a120c;padding:0;cursor:pointer;
    font-size:24px;color:#fff;background:radial-gradient(circle at 38% 28%,#e6c4ff,#7a3fd6);
    box-shadow:0 4px 0 #1a120c,inset 0 2px 0 rgba(255,255,255,.45);display:grid;place-items:center;
    transition:transform .07s,filter .15s;
  }
  .sk#skMagic.on{filter:brightness(1.2);box-shadow:0 4px 0 #1a120c,0 0 14px rgba(210,160,255,.7)}
  #magicMenu{
    position:absolute;right:0;bottom:62px;width:214px;display:flex;flex-direction:column;gap:5px;z-index:4;
    background:linear-gradient(180deg,rgba(44,32,60,.97),rgba(22,16,34,.97));
    border:2.5px solid #1a120c;border-radius:16px;padding:9px;box-shadow:0 8px 22px rgba(0,0,0,.45);
  }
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
    position:absolute;left:10px;right:10px;top:66px;z-index:2;
    background:rgba(14,20,32,.82);border:2px solid rgba(0,0,0,.35);border-radius:12px;
    padding:6px 11px;font-size:12px;font-weight:700;color:#eaf1ff;line-height:1.4;opacity:0;transform:translateY(-6px);
    transition:opacity .25s,transform .25s;pointer-events:none;box-shadow:0 2px 0 rgba(0,0,0,.25);
  }
  #ticker.show{opacity:1;transform:none}
  #ticker b{color:#ffd166}

  #pill{
    position:absolute;left:50%;bottom:10px;z-index:2;transform:translateX(-50%);
    background:rgba(14,20,32,.82);border:2px solid rgba(0,0,0,.35);color:#dbe6fb;box-shadow:0 2px 0 rgba(0,0,0,.25);
    padding:5px 12px;border-radius:999px;font-size:11.5px;font-weight:800;white-space:nowrap;pointer-events:none;
  }
  #pill b{color:#ffd166}
  #alert{
    position:absolute;left:50%;bottom:44px;z-index:2;transform:translate(-50%,10px);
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
  .card.dis{filter:grayscale(.5) brightness(.74)}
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
  .rk .m{width:20px;height:20px;border-radius:50%;display:grid;place-items:center;font-size:11px;font-weight:900;background:#33415f;color:#cfe0ff;border:2px solid #0c111c}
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
  </header>

  <main id="stage">
    <canvas id="cv"></canvas>
    <div id="labels"></div>
    <div id="selbox"></div>
    <div id="eliteWrap"><div id="eliteBar"><i></i></div><div id="eliteTxt">精英充能 0/12</div></div>
    <div id="sqChip">兵團 0 兵 · 撳目的地指揮</div>
    <div id="netTag"></div>
    <button id="netLeaveBtn" title="斷開多人連線，轉回單機">🔌 斷線</button>
    <div id="ticker"></div>
    <div id="pill">★全選 → 撳／拖去目的地指揮 · 單指移圖 · 雙指縮放</div>
    <div id="alert"></div>
    <div id="cmdBar">
      <button class="tool" id="bAll" title="全選所有兵 · 長按召集返主城">★ 全選</button>
      <button class="tool" id="bSplit" title="將選中兵團分隊">✂ 分兵</button>
      <button class="tool" id="bForm" title="切換陣型：突擊 / 方陣 / 散兵">⚔ 突擊</button>
    </div>
    <div id="skills">
      <button class="sk" id="skMagic" title="魔法">✨</button>
      <div id="magicMenu" class="hide">
        <div class="menuTtl">🔮 魔法 <small>用金幣施法 · 1.2 秒詠唱</small></div>
        <button class="actBtn" data-sp="fire"><span>🔥 火球</span><i>10💰 · 燒4秒</i></button>
        <button class="actBtn" data-sp="ice"><span>🧊 冰凍</span><i>8💰 · 冰4秒</i></button>
        <button class="actBtn" data-sp="bolt"><span>⚡ 雷電</span><i>12💰 · 即時爆傷</i></button>
      </div>
    </div>
    <div id="ultBox" class="ultHide">
      <div class="ultTtl">🔥 大招就緒 · 二選一</div>
      <div class="ultBtns">
        <button class="ultBtn" id="ultSprint" title="急行令：3.5 秒全軍加速 50%＋攻速提升">⚡ 急行令<small>3.5秒全軍加速</small></button>
        <button class="ultBtn" id="ultGuard" title="護城：4 秒全城減傷＋即時回血">🛡 護城<small>4秒減傷＋回血</small></button>
      </div>
    </div>
    <div id="evoFlash"></div>
  </main>

  <footer>
    <div class="cards">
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
      </button>
    </div>
  </footer>

  <div id="start" class="ovl">
    <div class="sheet">
      <div class="ttl2">王國大亂鬥</div>
      <div class="sub">3 分鐘 · 手動控兵 · 分兵陣型 · 多人同房</div>
      <div class="netrow"><span>你嘅名</span><input id="nameIn" maxlength="8" placeholder="玩家" autocomplete="off"></div>
      <div id="lobby" class="hide"><div id="lobbyCd"></div><div id="lobbySub">新玩家加入會重新倒數 10 秒</div><div id="lobbyNames"></div></div>
      <div class="btnrow">
        <button id="share">🔗 分享連結</button>
        <button id="autoBtn">🎲 自動配對</button>
      </div>
      <div class="rules">
        <div class="rule"><span class="ri">1</span><div><b>自動出兵</b>　三種兵會<b>自己喺主城外定時生成</b>（開頭約 2 秒一隻，中段 1.5 秒，最後 1 分鐘 1 秒），每人最多 <b>150 隻</b>；你只需要專心<b>控兵</b>！</div></div>
        <div class="rule"><span class="ri">2</span><div><b>一撳成團／分兵</b>　<b>★全選</b> 拉晒成一團（長按召集返城）；選中兵團撳 <b>✂分兵</b> 按兵種拆做 3 隊，分頭包抄</div></div>
        <div class="rule"><span class="ri">3</span><div><b>⬆ 金幣升級</b>　<b>殺 1 隻兵 +1 金、佔 1 座城 +10 金</b>；撳<b>底部三張大按鈕</b>即刻買該兵種升級（攻擊／防禦／速度，每項 Lv1–5）</div></div>
        <div class="rule"><span class="ri">4</span><div><b>⚡ 賽亞人進化</b>　同一兵團入面同款兵滿 <b>20 隻</b>會自動 1.5 秒金光變身合成 1 隻<b>高級大兵</b>；再儲滿 <b>5 隻高級大兵</b>合成 1 隻<b>終極神兵</b>！</div></div>
        <div class="rule"><span class="ri">5</span><div><b>🔥 大招與魔法</b>　殺滿 <b>40 隻敵兵</b>左上角閃出大招，<b>⚡急行令／🛡護城二選一</b>（附號角聲）；右側 <b>✨</b> 用<b>金幣</b>放火球／冰凍／雷電（法術只傷敵兵，唔會扣城堡血）</div></div>
        <div class="rule"><span class="ri">6</span><div><b>指揮與陣型</b>　撳兵團再<b>撳目的地／敵城</b>；<b>⚔</b> 掣切換突擊／方陣／散兵；克制劍&gt;弓&gt;槍&gt;劍</div></div>
        <div class="rule"><span class="ri">7</span><div><b>多人同房</b>　輸入同一房號（或開網址加 <b>?room=房號</b>）即可 6–10 人即時同步；未坐滿由 AI 補位。主城 50 血、城堡 22 血</div></div>
      </div>
      <div class="netrow"><span>多人房號</span><input id="roomIn" maxlength="8" placeholder="留空＝單機" autocomplete="off"><button id="netJoin">連線</button></div>
      <div class="netrow srow"><span>Supabase</span><input id="sbUrl" placeholder="https://xxx.supabase.co" autocomplete="off"><input id="sbKey" placeholder="anon key" autocomplete="off"><button id="sbSave">存</button></div>
      <div id="netStat"></div>
      <button id="ready">準備開戰</button>
    </div>
  </div>

  <div id="count" class="ovl hide"><div id="countTxt">3</div></div>

  <div id="over" class="ovl hide">
    <div class="res">
      <div class="tag" id="ovTag">時間到</div>
      <h2 id="ovTitle">你贏咗！</h2>
      <div class="why" id="ovWhy"></div>
      <div class="rank" id="ovRank"></div>
      <div id="ovStats"></div>
      <button id="again">再嚟一局（原班人馬）</button>
      <button id="againMatch">🔌 斷線 · 自動配對新對手</button>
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
  { id: 'rush',   icon: '⚔', name: '突擊', desc: '移速＋15%' },
  { id: 'shield', icon: '🛡', name: '方陣', desc: '減傷 15%' },
  { id: 'spread', icon: '🏹', name: '散兵', desc: '弓兵攻速＋25%' }
];
const PROD = { sword: 0.455, arch: 0.455, pike: 0.455 };  /* 每種兵基準 2 秒一隻；分段加速見 update() 內 spawnMult */
const RATE_SUM = PROD.sword + PROD.arch + PROD.pike;
const T = {
  sword:  { name:'劍士', icon:'⚔', short:'劍', hp:22, dmg:10, range:0.54, spd:1.05, cd:0.75, ranged:false, beats:'arch' },
  arch:   { name:'弓兵', icon:'🏹', short:'弓', hp:16, dmg:7,  range:2.30, spd:0.70, cd:1.00, ranged:true,  beats:'pike' },
  pike:   { name:'槍兵', icon:'🔱', short:'槍', hp:28, dmg:9,  range:0.62, spd:0.80, cd:0.85, ranged:false, beats:'sword' },
  militia:{ name:'民兵', icon:'🛡', short:'民', hp:24, dmg:8,  range:0.54, spd:0.70, cd:0.80, ranged:false, beats:null }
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
  fire: { name: '火球', icon: '🔥', cost: 10, dps: 28, dur: 4.0, radius: 2.9, cast: 1.2, color: 0xff5228 },
  ice:  { name: '冰凍', icon: '🧊', cost: 8,  radius: 2.9, freeze: 4.0, dur: 4.0, cast: 1.2, color: 0x9fdcff },
  bolt: { name: '雷電', icon: '⚡', cost: 12, dmg: 95, radius: 2.7, cast: 1.2, color: 0xfff2a8 }
};
const SPELLKEYS = ['fire', 'ice', 'bolt'];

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
    capture: function(){ tone(523,523,0.12,'triangle',0.2,0); tone(659,659,0.12,'triangle',0.2,0.1); tone(784,784,0.2,'triangle',0.22,0.2); },
    win: function(){ [523,659,784,1046].forEach(function(f,i){ tone(f,f,0.18,'triangle',0.22,i*0.11); }); },
    lose: function(){ [420,340,260,180].forEach(function(f,i){ tone(f,f*0.9,0.2,'sawtooth',0.14,i*0.13); }); },
    taunt: function(){ tone(280, 620, 0.14, 'square', 0.14); },
    select: function(){ tone(740, 990, 0.05, 'triangle', 0.10); },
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
scene.background = new THREE.Color(0xbfe9f9);
scene.fog = new THREE.Fog(0xbfe9f9, 60, 170);
const camera = new THREE.PerspectiveCamera(48, 1, 0.1, 240);
scene.add(new THREE.HemisphereLight(0xffffff, 0x86c9a0, 0.66));
const sun = new THREE.DirectionalLight(0xffffff, 0.46);
sun.position.set(5, 11, 6);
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

/* ================= 競技場地面（canvas 貼圖：棋盤草地 + 泥路 + 塔前廣場） ================= */
let ARENA = 2 * R + 24;
function makeArenaTexture(){
  const S = 2048, c = document.createElement('canvas');
  c.width = S; c.height = S;
  const g = c.getContext('2d');
  const P = S / ARENA;
  const px = function(x){ return S / 2 + x * P; };
  const N = 16, ts = S / N;
  for (let i = 0; i < N; i++){
    for (let j = 0; j < N; j++){
      g.fillStyle = ((i + j) % 2 === 0) ? '#84d057' : '#79c64d';
      g.fillRect(i * ts, j * ts, ts, ts);
    }
  }
  for (let k = 0; k < (IS_MOBILE ? 380 : 900); k++){
    g.fillStyle = Math.random() < 0.5 ? 'rgba(255,255,255,0.05)' : 'rgba(25,80,25,0.07)';
    g.fillRect(Math.random() * S, Math.random() * S, 3 + Math.random() * 5, 2 + Math.random() * 3);
  }
  g.lineCap = 'round'; g.lineJoin = 'round';
  function road(fn, width){
    g.strokeStyle = '#b58a4e'; g.lineWidth = width * P + 12; fn(); g.stroke();
    g.strokeStyle = '#dab46d'; g.lineWidth = width * P; fn(); g.stroke();
  }
  const innerR = (N === 10 ? 2.55 : 2.20) * DIST;
  road(function(){ g.beginPath(); g.arc(S / 2, S / 2, innerR * P, 0, Math.PI * 2); }, 0.46 * SC);
  road(function(){ g.beginPath(); g.arc(S / 2, S / 2, R * P, 0, Math.PI * 2); }, 0.52 * SC);
  LAY.forEach(function(pt){
    const a = Math.atan2(pt[1], pt[0]);
    road(function(){
      g.beginPath();
      g.moveTo(px(Math.cos(a) * 0.35 * SC), px(Math.sin(a) * 0.35 * SC));
      g.lineTo(px(pt[0]), px(pt[1]));
    }, 0.42 * SC);
  });
  NLAY.forEach(function(pt){
    const a = Math.atan2(pt[1], pt[0]);
    road(function(){
      g.beginPath();
      g.moveTo(px(Math.cos(a) * 0.35 * SC), px(Math.sin(a) * 0.35 * SC));
      g.lineTo(px(pt[0]), px(pt[1]));
    }, 0.34 * SC);
  });
  LAY.concat(NLAY).forEach(function(pt, i){
    const rr = (i < N ? 1.0 : 0.82) * SC;
    g.fillStyle = '#b58a4e'; g.beginPath(); g.arc(px(pt[0]), px(pt[1]), rr * P, 0, Math.PI * 2); g.fill();
    g.fillStyle = '#dab46d'; g.beginPath(); g.arc(px(pt[0]), px(pt[1]), rr * 0.88 * P, 0, Math.PI * 2); g.fill();
    g.fillStyle = '#c9a55e'; g.beginPath(); g.arc(px(pt[0]), px(pt[1]), rr * 0.64 * P, 0, Math.PI * 2); g.fill();
  });
  const tex = new THREE.CanvasTexture(c);
  tex.anisotropy = IS_MOBILE ? 1 : Math.min(4, renderer.capabilities.getMaxAnisotropy());
  return tex;
}

function makeDecorGeo(){
  const P = [];
  const cnt = N === 10 ? 20 : 14;
  for (let i = 0; i < cnt; i++){
    const a = Math.PI / 2 + (i + 0.35) * Math.PI * 2 / cnt;
    const rr = R + 1.35 + (i % 3) * 0.32;
    const x = Math.cos(a) * rr, z = Math.sin(a) * rr;
    const sc = (0.9 + (i % 3) * 0.14) * 1.5;
    P.push({ geo: new THREE.CylinderGeometry(0.05, 0.07, 0.26, 6), color: 0x8a6a44, m: M(x, 0.13 * sc, z, 0, 0, 0, sc) });
    P.push({ geo: new THREE.ConeGeometry(0.25, 0.4, 8), color: 0x3f9b5c, m: M(x, 0.42 * sc, z, 0, i, 0, sc) });
    P.push({ geo: new THREE.ConeGeometry(0.18, 0.3, 8), color: 0x54b872, m: M(x, 0.64 * sc, z, 0, i, 0, sc) });
    const a2 = a + Math.PI / cnt;
    const rr2 = R + 1.15 + (i % 2) * 0.4;
    const x2 = Math.cos(a2) * rr2, z2 = Math.sin(a2) * rr2;
    P.push({ geo: new THREE.IcosahedronGeometry(0.18, 0), color: 0x9b9d94, m: M(x2, 0.1 * sc, z2, 0.3 + i, i, 0.2, sc) });
  }
  return mergeParts(P);
}

const grassBase = new THREE.Mesh(new THREE.PlaneGeometry(160, 160), new THREE.MeshBasicMaterial({ color: 0x75c54c }));
grassBase.rotation.x = -Math.PI / 2; grassBase.position.y = -0.05; scene.add(grassBase);
const arenaMesh = new THREE.Mesh(new THREE.PlaneGeometry(ARENA, ARENA), new THREE.MeshBasicMaterial({ map: makeArenaTexture() }));
arenaMesh.rotation.x = -Math.PI / 2; arenaMesh.position.y = 0; scene.add(arenaMesh);
let decorMesh = new THREE.Mesh(makeDecorGeo(), unitMat);
scene.add(decorMesh);
let arenaCacheKey = '';
const arenaTexCache = {}, decorGeoCache = {};
function rebuildArena(){
  const key = N + '_' + R;
  ARENA = 2 * R + 24;
  /* 入房／ guests 收到的房間更新會多次 init：2048Canvas + 裝飾幾何只生成一次，唔好每次卡住 */
  if (key === arenaCacheKey) return;
  arenaCacheKey = key;
  arenaMesh.geometry.dispose();
  arenaMesh.geometry = new THREE.PlaneGeometry(ARENA, ARENA);
  if (!arenaTexCache[key]) arenaTexCache[key] = makeArenaTexture();
  arenaMesh.material.map = arenaTexCache[key];
  arenaMesh.material.needsUpdate = true;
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

/* 天空雲（跟地圖 ×3 放大散開，高空俯視先有雲海效果） */
const clouds = [];
(function(){
  const CMF = R / 10.2;                   /* 地圖放大倍數 */
  /* 手機用不透明白雲：慳去透明排序 + 全屏 alpha blend（微信 WebView 最大 fill-rate 瓶頸） */
  const cm = new THREE.MeshBasicMaterial({ color: IS_MOBILE ? 0xf7fcff : 0xffffff, transparent: !IS_MOBILE, opacity: IS_MOBILE ? 1 : 0.92, fog: false });
  const sg = new THREE.SphereGeometry(1, IS_MOBILE ? 7 : 8, IS_MOBILE ? 5 : 6);
  const parts = IS_MOBILE ? [[0,0,0,0.95],[0.82,0.08,0.05,0.68],[-0.78,0.04,-0.08,0.62]]
                          : [[0,0,0,0.95],[0.82,0.08,0.05,0.68],[-0.78,0.04,-0.08,0.62],[0.3,-0.1,0.2,0.55]];
  for (let i = 0; i < (IS_MOBILE ? 4 : 9); i++){
    const g = new THREE.Group();
    parts.forEach(function(p){
      const m = new THREE.Mesh(sg, cm); m.position.set(p[0], p[1], p[2]); m.scale.setScalar(p[3]); g.add(m);
    });
    g.scale.setScalar(0.8 * CMF);
    g.position.set((-14 + i * (IS_MOBILE ? 9.3 : 3.6) + Math.random() * 2) * CMF, 7.2 + Math.random() * 1.4, (-14 + Math.random() * 28) * CMF);
    scene.add(g);
    clouds.push({ g: g, v: 0.05 + Math.random() * 0.05 });
  }
})();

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
  const W = home ? 0.7 : 0.58;
  const H = home ? 0.62 : 0.5;
  P.push({ geo: new THREE.BoxGeometry(W + 0.06, 0.19, W + 0.06), color: 0xffffff, m: M(0, 0.44, 0) });
  P.push({ geo: new THREE.ConeGeometry(W * 0.8, 0.36, 4), color: 0xffffff, m: M(0, 0.1 + H + 0.25, 0, 0, Math.PI / 4, 0) });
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
const shadowGeo = new THREE.CircleGeometry(0.66, 22);
const shadowMat = new THREE.MeshBasicMaterial({ color: 0x102a1c, transparent: true, opacity: 0.22, depthWrite: false });
const TOWER = { home: { stone: towerStoneGeo(true), color: towerColorGeo(true) }, castle: { stone: towerStoneGeo(false), color: towerColorGeo(false) } };

/* ================= 世界狀態 ================= */
let cities = [], groups = [], entities = [], arrows = [], sparks = [];
let elapsed = 0, timeLeft = ROUND;
let running = false, over = false;
let phase = 'ready';               // ready | count | play | end
let countT = 0, countShown = '';
let stats = { spawns: 0, holds: 0, kills: 0, captures: 0 };
let playerRing, targetRing, nextGid = 1;
let tickerTimer = 0, alertTimer = 0;
let cw = 0, ch = 0;
let curTarget = null;
let lastPill = '';
let selectedGid = null;             //  目前選中嘅己方兵團 id
let cmdDrag = null, drag = null, pinch = null;
let hitShake = 0;
let mySlot = 0;                     //  多人房間分配嘅玩家槽位（單機固定 0）
let humanSlots = { 0: true };       //  由真人操控嘅槽位（其餘交 AI）
let netRole = 'offline';            //  offline | host | guest
let roomCode = '';
let nextEid = 1;                    //  兵仔穩定 id（同步用）
const SKs = [], elites = [], golds = [], upgrades = [], pStats = [], deaths = [];
function pStatsOf(slot){
  if (!pStats[slot]) pStats[slot] = { spawns: 0, kills: 0, captures: 0, holds: 0 };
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
function realName(i){ return netNames[i] || (i === mySlot && myName ? myName : '') || fallbackName(i); }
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
  if (!roomCode || phase !== 'ready'){ box.classList.add('hide'); return; }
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
  const wrap = new THREE.Group(); wrap.scale.setScalar(1.14); tower.add(wrap);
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
  if (tier >= 1){
    /* 高級／終極兵專屬金環光環（唔使描邊都一眼認到） */
    const fr = new THREE.Mesh(footRingGeo, goldRingMat);
    fr.rotation.x = -Math.PI / 2; fr.position.y = 0.03;
    mesh.add(fr); mesh.userData.tierParts.push(fr);
    const h1 = new THREE.Mesh(haloGeo, goldSolidMat);
    h1.rotation.x = Math.PI / 2; h1.position.set(0, 1.12, 0);
    mesh.add(h1); mesh.userData.tierParts.push(h1);
    if (tier >= 2){
      const cr = new THREE.Mesh(crownMeshGeo, flatVC);
      cr.position.set(0, 1.18, 0); cr.scale.setScalar(0.85);
      mesh.add(cr); mesh.userData.tierParts.push(cr);
      const h2 = new THREE.Mesh(haloGeo, goldSolidMat);
      h2.rotation.x = Math.PI / 2; h2.scale.setScalar(1.35); h2.position.set(0, 1.28, 0);
      mesh.add(h2); mesh.userData.tierParts.push(h2);
    }
  }
}
function makeEntity(typeKey, faction, troops, elite, giant, tier){
  tier = tier || (giant ? 2 : 0);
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
  const BS = US * TIER_SCALE[tier] * (elite && tier === 0 ? 1.24 : 1);
  mesh.userData.baseScale = BS;
  mesh.position.set(0, GROUND, 0);
  mesh.scale.setScalar(BS);
  scene.add(mesh);
  const UM = upgMult(faction, typeKey);
  const hp0 = troops * T0.hp * UM.hp * TIER_HP[tier] * (elite && tier === 0 ? 1.35 : 1);
  const e = {
    eid: nextEid++, mesh: mesh, type: typeKey, faction: faction, group: null, elite: !!elite, giant: tier === 2, tier: tier, frozen: 0, upg: UM,
    troops: troops, hp: hp0, maxHp: hp0,
    x: 0, z: 0, gx: 0, gz: 0, cd: Math.random() * 0.4, target: null, alive: true, dieT: 0,
    ph: Math.random() * 6.28, atk: 0, face: 0, moving: 0, offx: 0, offz: 0, pop: 0, hitT: 0
  };
  if (tier >= 1) decorateTierMesh(e);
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
  if (byFaction >= 0 && byFaction !== e.faction){
    const tier = e.tier || 0;
    addGold(byFaction, tier >= 1 ? TIER_GOLD[tier] : GOLD_KILL * e.troops);
    /* 大招共用能量：殺 40 隻普通兵充滿（大兵按比例但設上限，防一次爆回） */
    const u = ultOf(byFaction);
    if (u.charge < ULT_NEED){
      u.charge = Math.min(ULT_NEED, u.charge + (tier === 2 ? 12 : tier === 1 ? 5 : (e.elite ? 2 : 1)));
      if (u.charge >= ULT_NEED && byFaction === mySlot){
        Snd.eliteReady();
        say('🔥 <b>大招就緒</b>！左上角揀 <b>⚡急行令</b> 或 <b>🛡護城</b>（二選一）');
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
          say('⚡ <b>精英充能完成</b>：下一張卡出皇冠精英！');
        }
      }
    }
  }
}

function formDef(e){
  return e && e.group && e.group.kind === 'player' && e.group.form === 'shield' ? 0.85 : 1;
}
function hitEntity(att, tgt){
  if (!tgt || !tgt.alive) return;
  let mult = counterMult(att.type, tgt.type) * formDef(tgt);
  if (att.group && att.group.ambush){
    mult *= 1.35; att.group.ambush = 0;
    ringFx(att.x, att.z, 0xffe066, 1.0, 0.28);
  }
  const tier = att.tier || 0;
  const dmg = T[att.type].dmg * att.troops * mult * TIER_DMG[tier] * (att.upg ? att.upg.dmg : 1) / defMult(tgt);
  tgt.hp -= dmg;
  tgt.hitT = 0.20;
  sparkBurst(tgt.x, 0.52 + tier * 0.25, tgt.z, tier >= 1 ? 0xffd166 : (mult >= 1.3 ? 0xff8f6b : 0xffe066), tier >= 1 ? 14 : 8);
  if (att.faction === mySlot || tgt.faction === mySlot || mult >= 1.3 || tier >= 1)
    dmgPop(tgt.x, tgt.z, dmg, mult >= 1.3 ? '#ff9f43' : (att.faction === mySlot ? '#ffe066' : '#ff8080'));
  Snd.hit();
  if (tgt.hp <= 0) killEntity(tgt, att.faction);
  /* 終極大兵近戰附帶震地群體傷害（目標周圍 1.8 範圍濺射 45%） */
  if (tier >= 2 && tgt.hp >= 0){
    ringFx(tgt.x, tgt.z, 0xffd166, 2.4, 0.32);
    for (let i = 0; i < entities.length; i++){
      const o = entities[i];
      if (!o.alive || o === tgt || o.faction === att.faction) continue;
      if (Math.hypot(o.x - tgt.x, o.z - tgt.z) <= 1.8){
        o.hp -= dmg * 0.45; o.hitT = 0.2;
        if (o.hp <= 0) killEntity(o, att.faction);
      }
    }
  }
}

function shootArrow(att, tgt){
  let mult = counterMult('arch', tgt.type) * formDef(tgt);
  if (att.group && att.group.ambush){ mult *= 1.35; att.group.ambush = 0; }
  const tier = att.tier || 0;
  const total = T.arch.dmg * att.troops * mult * TIER_DMG[tier] * (att.upg ? att.upg.dmg : 1) / defMult(tgt);
  const nShot = tier >= 2 ? 3 : tier === 1 ? 2 : 1;   /* 大兵齊射多箭（總傷不變，視覺更震撼） */
  for (let s = 0; s < nShot; s++){
    const m = new THREE.Mesh(gArrow, arrowMat);
    m.position.set(att.x, 0.55 + tier * 0.2, att.z);
    scene.add(m);
    const dur = Math.max(0.16, Math.hypot(tgt.x - att.x, tgt.z - att.z) / 4.2) + s * 0.03;
    arrows.push({ m: m, x0: att.x + (s - (nShot - 1) / 2) * 0.16, z0: att.z, tgt: tgt, t: 0, dur: dur, dmg: total / nShot, faction: att.faction });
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
      if (tg && tg.alive){
        const dmg = a.dmg * formDef(tg);
        tg.hp -= dmg;
        tg.hitT = 0.20;
        sparkBurst(tg.x, 0.52, tg.z, 0xffffff, 5);
        if (a.faction === mySlot || tg.faction === mySlot) dmgPop(tg.x, tg.z, dmg, a.faction === mySlot ? '#ffe066' : '#ff8080');
        if (tg.hp <= 0) killEntity(tg, a.faction);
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
      const off = formationOffset(idx, 'rush', 99);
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

/* ---- 玩家手動兵團 + 分兵／陣型 ---- */
function formationOffset(i, form, total){
  if (i === 0) return { x: 0, z: 0 };
  if (form === 'shield'){
    const side = Math.max(2, Math.ceil(Math.sqrt(total || 9)));
    const row = Math.floor(i / side), col = i % side;
    return { x: (col - (side - 1) / 2) * 0.52, z: (row - (side - 1) / 2) * 0.52 };
  }
  if (form === 'spread'){
    const r = 0.55 + Math.sqrt(i) * 0.40;
    const a = (i % 2 ? 1 : -1) * Math.ceil(i / 2) * 0.30;
    return { x: Math.sin(a) * r * 1.35, z: -Math.cos(a) * r * 0.62 };
  }
  // rush：箭頭楔形，前排窄、後排闊
  const row = Math.floor((Math.sqrt(8 * i + 1) - 1) / 2);
  const idx = i - (row * (row + 1)) / 2;
  return { x: (idx - row / 2) * 0.52, z: -row * 0.52 };
}
function applyFormation(g, form){
  if (!g || g.dead || g.kind !== 'player') return;
  g.form = form;
  const n = g.entities.length;
  for (let i = 0; i < n; i++){
    const e = g.entities[i];
    if (!e.alive) continue;
    const off = formationOffset(i, form, n);
    e.offx = off.x; e.offz = off.z;
  }
}
function createPlayerSquad(x, z, isHome, slot, form){
  const g = {
    id: nextGid++, owner: slot === undefined ? mySlot : slot, kind: 'player', counts: {}, entities: [], state: 'idle',
    calm: 0, arrived: true, x: x, z: z, tx: x, tz: z, target: null,
    order: { type: 'move', x: x, z: z }, orderPoint: { x: x, z: z },
    labelEl: null, single: null, dead: false, ambush: 0, form: form || 'rush',
    sel: -1, selected: false, homeRally: !!isHome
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
  if (g && (Math.hypot(g.x - rp.x, g.z - rp.z) > 2.6 || g.sel === slot ||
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
        if (!e.alive || e.voided || e.faction !== g.owner || busy[e.eid] || e.evoing) continue;
        if ((e.tier || 0) === 0) t0.push(e); else if (e.tier === 1) t1.push(e);
      }
      if (t1.length >= EVO_T2_NEED){
        const pick5 = t1.slice(0, EVO_T2_NEED);
        startEvoJob(g, k, 2, pick5);
        pick5.forEach(function(e){ busy[e.eid] = true; });
      }
      if (t0.length >= EVO_T1_NEED){
        const pick20 = t0.slice(0, EVO_T1_NEED);
        startEvoJob(g, k, 1, pick20);
        pick20.forEach(function(e){ busy[e.eid] = true; });
      }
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
    g.entities.push(e);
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
function impactFx(id, k, x, z, slot, dur){
  if (impactSeen[id]) return;
  impactSeen[id] = true;
  playFx({ kind: 'impact', id: id, k: k, x: x, z: z, slot: slot, dur: dur });
  if (Object.keys(impactSeen).length > 80) delete impactSeen[Object.keys(impactSeen)[0]];
}
function beginSpell(slot, k, x, z){
  const sp = SPELLS[k];
  if (!sp) return false;
  const zone = { id: nextZoneId++, slot: slot, k: k, x: x, z: z, t: 0, cast: sp.cast, dur: sp.dur || 0, fired: false, tick: 0 };
  spellZones.push(zone);
  clientZones[zone.id] = true;
  playFx({ kind: 'cast', id: zone.id, k: k, x: x, z: z, slot: slot, radius: sp.radius, cast: sp.cast });
  broadcastEv({ k: 'fx', f: { kind: 'cast', id: zone.id, k: k, x: x, z: z, slot: slot, radius: sp.radius, cast: sp.cast } });
  if (slot === mySlot){
    Snd.cast();
    say(sp.icon + ' <b>' + sp.name + '</b> 詠唱中（' + sp.cast + ' 秒）… 快啲避開紅圈！');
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
function resolveSpell(z){
  const sp = SPELLS[z.k];
  z.fired = true;
  if (z.k === 'fire'){
    spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dps * 0.25);
  } else if (z.k === 'ice'){
    for (let i = 0; i < entities.length; i++){
      const e = entities[i];
      if (!e.alive || e.faction === z.slot) continue;
      if (Math.hypot(e.x - z.x, e.z - z.z) <= sp.radius){ e.frozen = sp.freeze; e.target = null; }
    }
    spellAreaDamage(z.slot, z.k, z.x, z.z, 12);
  } else {
    spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dmg);
    hitShake = Math.min(0.32, hitShake + 0.22);
  }
  impactFx(z.id, z.k, z.x, z.z, z.slot, z.dur);
  broadcastEv({ k: 'fx', f: { kind: 'impact', id: z.id, k: z.k, x: z.x, z: z.z, slot: z.slot, radius: sp.radius, dur: z.dur } });
}
function updateSpellZones(dt){
  for (let i = spellZones.length - 1; i >= 0; i--){
    const z = spellZones[i];
    z.t += dt;
    const sp = SPELLS[z.k];
    if (z.t < z.cast) continue;
    if (!z.fired) resolveSpell(z);
    if (z.k === 'fire' && z.t < z.cast + z.dur){
      z.tick += dt;
      if (z.tick >= 0.25){
        z.tick -= 0.25;
        spellAreaDamage(z.slot, z.k, z.x, z.z, sp.dps * 0.25);
        sparkBurst(z.x + (Math.random() - 0.5) * sp.radius, 0.5, z.z + (Math.random() - 0.5) * sp.radius, 0xff8f4a, 4);
      }
    } else if (z.k === 'ice' && z.t < z.cast + z.dur){
      z.tick += dt;
      if (z.tick >= 0.4){
        z.tick -= 0.4;
        for (let j = 0; j < entities.length; j++){
          const e = entities[j];
          if (e.alive && e.faction !== z.slot && Math.hypot(e.x - z.x, e.z - z.z) <= sp.radius){
            e.frozen = Math.max(e.frozen, 1.0); e.target = null;
          }
        }
      }
    }
    if (z.t >= z.cast + Math.max(z.dur, 0.9)) spellZones.splice(i, 1);
  }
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
      say('⚡ <b>超級變身中！</b>' + (f.tier === 1 ? EVO_T1_NEED + ' 隻小兵' : EVO_T2_NEED + ' 隻高級兵') + '聚氣 1.5 秒 → <b>' + TIER_NAME[f.k][f.tier] + '</b>');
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
    if (f.slot === mySlot) say((f.tier === 2 ? '🔥🔥 <b>超進化完成</b>：' : '⚡ <b>進化完成</b>：') + TIER_NAME[f.k][f.tier] + ' 登場！');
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
  const sp = SPELLS[f.k];
  if (!sp) return;
  const R = f.radius || sp.radius;

  if (f.kind === 'cast'){
    /* 詠唱預警：地面紅／藍／黃圈由外向內收，睇到倒數先有得避 */
    const col = f.k === 'fire' ? 0xff3b1f : (f.k === 'ice' ? 0x66ccff : 0xffe066);
    const disc = fxMesh(new THREE.CircleGeometry(R, 32), col, 0.18, f.x, GROUND + 0.05, f.z);
    disc.rotation.x = -Math.PI / 2;
    const edge = fxMesh(new THREE.RingGeometry(R * 0.94, R, 36), col, 0.95, f.x, GROUND + 0.07, f.z);
    edge.rotation.x = -Math.PI / 2;
    const fill = fxMesh(new THREE.CircleGeometry(R * 0.94, 32), col, 0.28, f.x, GROUND + 0.06, f.z);
    fill.rotation.x = -Math.PI / 2;
    spellFx.push({ t: 0, dur: f.cast || 1.2, kind: 'warn', meshes: [disc, edge, fill], r: R });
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
  } else {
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
function selectSquad(gid){
  selectedGid = gid;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    g.sel = (g.kind === 'player' && !g.dead && g.id === gid) ? g.owner : -1;
  }
  updateSqChip();
}
function selectedSquad(){
  for (let i = 0; i < groups.length; i++){
    if (groups[i].id === selectedGid && !groups[i].dead && groups[i].kind === 'player' && groups[i].owner === mySlot) return groups[i];
  }
  return null;
}
function updateSqChip(){
  const g = selectedSquad();
  const el = $('sqChip');
  if (!g){ el.classList.remove('show'); return; }
  const n = Math.round(totalCounts(g.counts));
  const f = FORMS.find(function(x){ return x.id === g.form; }) || FORMS[0];
  el.textContent = f.icon + ' ' + n + ' 兵 · ' + f.name + '（' + f.desc + '）· 撳目的地指揮';
  el.classList.add('show');
}
function mergePlayerEntities(list, pos, isHome, form){
  const alive = list.filter(function(e){ return e && e.alive && e.group && e.group.kind === 'player'; });
  if (!alive.length) return null;
  const slot = alive[0].faction;
  const f = form || (alive[0].group ? alive[0].group.form : 'rush');
  const used = {};
  for (let i = 0; i < alive.length; i++) used[alive[i].group.id] = true;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (used[g.id]){
      g.entities = g.entities.filter(function(e){ return !alive.includes(e); });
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
    const off = formationOffset(i, f, alive.length);
    e.offx = off.x; e.offz = off.z;
    e.target = null;
    g.entities.push(e);
  }
  g.order = { type: 'move', x: pos.x, z: pos.z };
  g.orderPoint = { x: pos.x, z: pos.z };
  g.arrived = false;
  recomputeCounts(g);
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
  if (selectedGid === g.id) selectSquad(null);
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
      if (!o.alive || o.faction === e.faction) continue;
      const dx = o.x - e.x, dz = o.z - e.z;
      const d2 = dx * dx + dz * dz;
      if (d2 < bd){ bd = d2; best = o; }
    }
  }
  return best;
}

/* ================= 玩家手動指揮 ================= */
function snapOrderTarget(wx, wz){
  let best = null, bd = 1.55 * SC;
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (!cityTargetable(c)) continue;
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
  const t = explicit || snapOrderTarget(wx, wz);
  const rp = rallyOf(g.owner);
  if (t){
    const pt = targetPoint(t);
    if (!pt) return false;
    g.order = { type: 'attack', target: t };
    g.target = t;
    g.orderPoint = pt;
    g.homeRally = false;
    ringFx(pt.x, pt.z, 0xff5b6e, 1.8, 0.4);
  } else {
    g.order = { type: 'move', x: wx, z: wz };
    g.target = null;
    g.orderPoint = { x: wx, z: wz };
    if (Math.hypot(wx - rp.x, wz - rp.z) > 2.6) g.homeRally = false;
    ringFx(wx, wz, 0xffe066, 1.4, 0.35);
  }
  g.state = 'march'; g.arrived = false;
  for (let i = 0; i < g.entities.length; i++) g.entities[i].target = null;
  if (g.owner === mySlot) Snd.go();
  return true;
}
function updatePlayerEntity(dt, e){
  const g = e.group, T0 = T[e.type];
  if (!g || g.dead){ killEntity(e, null); return; }
  if (e.frozen > 0){ e.frozen -= dt; e.moving = 0; if (e.cd > 0) e.cd -= dt * 0.25; if (Math.random() < dt * 1.5) spark(e.x, 0.6, e.z, 0x9fdcff); return; }
  const sk = skOf(g.owner);
  const boost = sk.sprint.active > 0;
  const formSpd = g.form === 'rush' ? 1.15 : 1;
  const formCd = (g.form === 'spread' && T0.ranged) ? 0.8 : 1;
  const UM = e.upg || upgMult(g.owner, e.type);
  const ERANGE = T0.range + UM.range;
  const spd = T0.spd * UM.spd * SPEEDM * formSpd * (boost ? 1.5 : 1) * TIER_SPD[e.tier || 0];
  if (e.cd > 0) e.cd -= dt * (boost ? 1.3 : 1) / formCd;
  if (e.atk > 0) e.atk = Math.max(0, e.atk - dt * 3.2);
  e.moving = 0;
  const op = g.orderPoint || { x: g.x, z: g.z };
  const rp = rallyOf(g.owner);

  // 打架自動：敵人入咗攻擊範圍就站定自動攻擊，唔會自己走位追擊
  let td = e.target ? Math.hypot(e.target.x - e.x, e.target.z - e.z) : Infinity;
  if (e.target && (!e.target.alive || td > DETECT_PLAYER * 1.4)) e.target = null;
  /* 目標超出射程就重新索最近嘅敵人（唔會黏住遠目標而打唔到近身嗰個） */
  if (e.target && td > ERANGE){
    const nt = nearestHostile(e, DETECT_PLAYER);
    if (nt && nt !== e.target){ e.target = nt; td = Math.hypot(nt.x - e.x, nt.z - e.z); }
  }
  if (!e.target) e.target = nearestHostile(e, DETECT_PLAYER);
  if (e.target){
    const t = e.target, dx = t.x - e.x, dz = t.z - e.z, d = Math.hypot(dx, dz) || 0.001;
    e.face = Math.atan2(dx, dz);
    if (d <= ERANGE){
      if (e.cd <= 0){
        e.cd = T0.cd / (UM.atkSpd || 1); e.atk = 1;
        if (T0.ranged) shootArrow(e, t); else hitEntity(e, t);
      }
      return;
    }
    /* AoE 式自動排位：敵人喺交戰圈內（1.75）就自動行入攻擊距離開打
       —— 前排打緊、後排沿人牆滑行補位，前排死咗後排即刻補上 */
    const mv = Math.min(d - ERANGE * 0.92, spd * dt);
    slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
    e.moving = 1;
    return;
  }

  // 進攻令：行去指定敵城／敵軍，到步自動攻城
  if (g.order.type === 'attack' && g.target){
    let tx, tz, city = null;
    if (g.target.type === 'city'){
      city = cities[g.target.id];
      if (!city || (city.home && !city.alive) || city.owner === g.owner){
        g.order = { type: 'move', x: g.x, z: g.z }; g.orderPoint = { x: g.x, z: g.z }; g.target = null;
        return;
      }
      tx = city.x; tz = city.z;
    } else {
      const tg = findGroup(g.target.id);
      if (!tg || tg.dead || tg.owner === g.owner){
        g.order = { type: 'move', x: g.x, z: g.z }; g.orderPoint = { x: g.x, z: g.z }; g.target = null;
        return;
      }
      tx = tg.x; tz = tg.z;
    }
    const dx = tx - e.x, dz = tz - e.z, d = Math.hypot(dx, dz) || 0.001;
    e.face = Math.atan2(dx, dz);
    const reach = city ? Math.max(1.18, ERANGE * 0.9) : DETECT_PLAYER * 0.88;
    if (d > reach){
      const mv = Math.min(d - reach, spd * dt);
      slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
      e.moving = 1;
    } else if (city && e.cd <= 0){
      e.cd = T0.cd; e.atk = 1;
      attackCity(e, city);
    }
    return;
  }

  // 移動／原地待命：跟住兵團陣型行到指令點（移動撞牆：唔會疊入其他人）
  const dx = op.x + e.offx - e.x, dz = op.z + e.offz - e.z, d = Math.hypot(dx, dz);
  if (d > 0.06){
    const mv = Math.min(d, spd * dt);
    slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
    e.face = Math.atan2(dx, dz);
    e.moving = 1;
  } else if (!g.arrived){
    g.arrived = true;
    if (g.homeRally && Math.hypot(g.x - rp.x, g.z - rp.z) < 1.6) g.state = 'idle';
  }
}

/* ================= 目標 ================= */
function cityTargetable(c){
  if (!c) return false;
  if (c.home && !c.alive) return false;
  return c.owner !== mySlot;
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

function updatePill(){
  if (aimSpell) return;   /* 瞄準魔法時 pill 由 updateAimPill 管，唔好覆蓋 */
  let txt = '★全選 → <b>撳目的地／敵城</b>指揮 · 單指移圖 · 雙指縮放';
  if (selectedSquad()) txt = '已選兵團 · <b>撳目的地</b>直接去／<b>按住拖</b>睇住條線 · ✂分兵 ⚔陣型';
  if (txt !== lastPill){ pillEl.innerHTML = txt; lastPill = txt; }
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
    const off = formationOffset(g.entities.length, 'rush', 99);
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
    say('<b style="color:' + CSS[owner] + '">' + dispName(owner) + '</b> 推 ' + n + ' ' + T[typeKey].name + ' 打 <b>' + tn + '</b>');
  }
  return true;
}

/* ================= 移動 / 戰鬥 ================= */
function updateEntities(dt){
  rebuildGrid();
  for (let i = 0; i < entities.length; i++){
    const e = entities[i];
    if (!e.alive) continue;
    const T0 = T[e.type];
    const g = e.group;
    if (!g || g.dead){ killEntity(e, null); continue; }
    if (e.frozen > 0){ e.frozen -= dt; e.moving = 0; if (e.cd > 0) e.cd -= dt * 0.25; if (Math.random() < dt * 1.5) spark(e.x, 0.6, e.z, 0x9fdcff); continue; }
    if (e.evoing){
      /* 變身蓄力 1.5 秒：向中心聚攏、自轉聚氣，暫停移動與攻擊 */
      e.x += (e.evoCx - e.x) * Math.min(1, dt * 5.5);
      e.z += (e.evoCz - e.z) * Math.min(1, dt * 5.5);
      e.gx = e.x; e.gz = e.z; e.moving = 0; e.atk = 0; e.face += dt * 7.5;
      continue;
    }
    if (g.kind === 'player'){ updatePlayerEntity(dt, e); continue; }

    if (e.target && !e.target.alive) e.target = null;
    if (!e.target || Math.hypot(e.target.x - e.x, e.target.z - e.z) > DETECT * 1.25){
      e.target = nearestHostile(e);
    }
    const boost = skOf(e.faction).sprint.active > 0;
    const UM = e.upg || upgMult(e.faction, e.type);
    const ERANGE = T0.range + UM.range;
    if (e.cd > 0) e.cd -= dt * (boost ? 1.3 : 1);
    if (e.atk > 0) e.atk = Math.max(0, e.atk - dt * 3.2);
    e.moving = 0;

    if (e.target){
      const dx = e.target.x - e.x, dz = e.target.z - e.z;
      const d = Math.hypot(dx, dz) || 0.001;
      e.face = Math.atan2(dx, dz);
      if (g.kind === 'march' && d < 1.6) g.state = 'fight';
      if (d > ERANGE){
        const mv = Math.min(d - ERANGE * 0.9, T0.spd * UM.spd * (boost ? 1.5 : 1) * dt);
        slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
        e.moving = 1;
      } else if (e.cd <= 0){
        e.cd = T0.cd / (UM.atkSpd || 1); e.atk = 1;
        if (T0.ranged) shootArrow(e, e.target);
        else hitEntity(e, e.target);
      }
    } else if (g.kind === 'march' && g.arrived && g.target.type === 'city' && enemyCityOf(e.faction, cities[g.target.id])){
      const c2 = cities[g.target.id];
      const dx = c2.x - e.x, dz = c2.z - e.z;
      const d = Math.hypot(dx, dz) || 0.001;
      e.face = Math.atan2(dx, dz);
      if (d > 0.95){
        const mv = Math.min(d - 0.95, T0.spd * UM.spd * (boost ? 1.5 : 1) * dt);
        slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
        e.moving = 1;
      } else if (e.cd <= 0){
        e.cd = T0.cd; e.atk = 1;
        attackCity(e, c2);
      }
    } else if (g.kind === 'march' && g.state === 'march'){
      const dx = g.tx + e.offx - e.x, dz = g.tz + e.offz - e.z;
      const d = Math.hypot(dx, dz);
      if (d > 0.05){
        const mv = Math.min(d, T0.spd * UM.spd * SPEEDM * (boost ? 1.5 : 1) * dt);
        slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
        e.face = Math.atan2(dx, dz);
        e.moving = 1;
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
function tryMove(e, nx, nz){
  neighbors(nx, nz, _nb);
  for (let i = 0; i < _nb.length; i++){
    const o = _nb[i];
    if (o === e || !o.alive) continue;
    const dx = nx - o.x, dz = nz - o.z;
    if (dx * dx + dz * dz < MOVE_MIN * MOVE_MIN) return false;
  }
  e.x = nx; e.z = nz;
  return true;
}
function slideMove(e, nx, nz){
  if (tryMove(e, nx, nz)) return true;
  if (tryMove(e, nx, e.z)) return true;   /* 沿 x 滑 */
  if (tryMove(e, e.x, nz)) return true;   /* 沿 z 滑 */
  /* 切線繞行：沿人牆兩側斜入，令後排可以旋轉補位（AoE 式） */
  const dx = nx - e.x, dz = nz - e.z, l = Math.hypot(dx, dz) || 1;
  const tx = -dz / l, tz = dx / l;
  if (tryMove(e, e.x + dx * 0.55 + tx * 0.45, e.z + dz * 0.55 + tz * 0.45)) return true;
  if (tryMove(e, e.x + dx * 0.55 - tx * 0.45, e.z + dz * 0.55 - tz * 0.45)) return true;
  return false;                            /* 完全被擋：排隊等 */
}

/* 兵與兵之間互相推開，唔會疊埋一舊（每隻兵獨立 collider） */
function separateEntities(){
  const MIN = 0.5, MIN2 = MIN * MIN;
  const n = entities.length;
  if (n < 2) return;
  /* 空間網格 O(N) 分離；兵多時自動減迭代，避免 O(N²) 卡死 */
  const ITER = n > 320 ? 1 : n > 140 ? 2 : 3;
  for (let it = 0; it < ITER; it++){
    rebuildGrid();
    for (let i = 0; i < n; i++){
      const a = entities[i];
      if (!a.alive) continue;
      const cx = Math.floor(a.x / CELL), cz = Math.floor(a.z / CELL);
      for (let ox = -1; ox <= 1; ox++) for (let oz = -1; oz <= 1; oz++){
        const arr = grid.get(gridKey(cx + ox, cz + oz));
        if (!arr) continue;
        for (let k = 0; k < arr.length; k++){
          const b = arr[k];
          if (b.gi <= a.gi || !b.alive) continue;
          let dx = b.x - a.x, dz = b.z - a.z;
          const d2 = dx * dx + dz * dz;
          if (d2 >= MIN2) continue;
          let d = Math.sqrt(d2);
          if (d < 0.0001){ dx = 0.03; dz = 0.02; d = 0.036; }
          const push = (MIN - d) * 0.6;
          const ux = dx / d, uz = dz / d;
          a.x -= ux * push; a.z -= uz * push;
          b.x += ux * push; b.z += uz * push;
        }
      }
    }
  }
}

function updateGroups(dt){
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
      if (e.alive){ sx += e.x; sz += e.z; n++; }
    }
    g.x = sx / n; g.z = sz / n;

    if (g.kind === 'player'){
      if (selectedGid === g.id) updateSqChip();
      continue;
    }

    let busy = false;
    for (let i = 0; i < g.entities.length; i++){
      if (g.entities[i].alive && g.entities[i].target){ busy = true; break; }
    }
    g.calm = busy ? 0 : g.calm + dt;

    if (g.kind === 'defend'){
      if (g.calm > 1.1) settleDefense(g);
      continue;
    }

    if (g.state === 'fight' && g.calm > 0.45) g.state = 'march';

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
  if (!city) return false;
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
  let dmg = T[e.type].dmg * e.troops * CITY_DMG * TIER_DMG[e.tier || 0] * (e.upg ? e.upg.dmg : 1);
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
      say('<b>你</b> 守住咗一波攻勢');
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
    addGold(winner.owner, GOLD_CITY);
    pStatsOf(winner.owner).captures++;
    if (winner.owner === mySlot) popAtIdx(city.id, '+' + GOLD_CITY + '💰', '#ffd166');
    paintCity(city);
    popAtIdx(city.id, prev === -1 ? '★ 佔領' : '⚑ 搶到', CSS[winner.owner]);
    Snd.capture();
      if (winner.owner === mySlot && prev !== mySlot) stats.captures++;
      const tgt = prev === -1 ? '中立城' : (dispName(prev) + ' 嘅城堡');
      say('<b style="color:' + CSS[winner.owner] + '">' + dispName(winner.owner) + '</b> 佔領咗 ' + tgt + '，嗰度會幫佢產兵');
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
    if (killer >= 0) addGold(killer, GOLD_KINGDOM);
    if (killer === mySlot) popAtIdx(city.id, '+' + GOLD_KINGDOM + '💰', '#ffd166');
    Snd.cityFall();
    const killMsg = '<b style="color:' + CSS[killer >= 0 ? killer : 0] + '">' + (killer >= 0 ? escNm(realName(killer)) : '敵軍') + '</b> 滅咗 <b style="color:' + CSS[victim] + '">' + escNm(realName(victim)) + '</b> 嘅國！';
    say(killMsg);
    if (netRole === 'host') broadcastEv({ k: 'say', msg: killMsg });
    /* 多人連線：單一玩家滅國唔會令全房即刻結算！只有單機玩家自己陣亡先即時結算 */
    if (netRole === 'offline' && victim === mySlot) endGame('dead', killer);
  }
}

/* ================= AI ================= */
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
      say('⚠ <b>兵力已達 ' + MAX_PLAYER_UNITS + ' 隻上限</b>　合成巨人或放魔法可騰出位置');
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
      if (slot === mySlot){ Snd.eliteReady(); say('👑 <b>皇冠精英出場</b>：佢已經加入城外兵團'); }
    }
    spawnPlayerSoldier(slot, key, useElite);
  }
}

function update(dt, now){
  elapsed += dt;
  timeLeft -= dt;

  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (c.owner < 0) continue;
    if (c.home && !c.alive) continue;
    const k = c.rate;
    /* 生成節奏分段：頭 1 分鐘 2 秒一隻 → 中段 1.5 秒 → 最後 1 分鐘 1 秒 */
    const sm = elapsed < 60 ? 1 : elapsed < 120 ? 1.3333 : 2;
    c.pool.sword = (c.pool.sword || 0) + PROD.sword * k * dt * sm;
    c.pool.arch  = (c.pool.arch  || 0) + PROD.arch  * k * dt * sm;
    c.pool.pike  = (c.pool.pike  || 0) + PROD.pike  * k * dt * sm;
    /* 自動出兵：玩家主城儲夠 1 隻就自動喺城外生成（AI 由 aiStep 出兵） */
    if (c.home && c.alive && humanSlots[c.id]) autoSpawnFromCity(c.id, c);
  }

  aiStep(dt);
  if (DEMO) demoStep();
  updateEntities(dt);
  separateEntities();
  updateGroups(dt);
  updateArrows(dt);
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
  if (hudAcc >= 0.3){ hudAcc = 0; if (aimSpell) updateAimPill(); }
  /* HUD DOM 更新交俾 loop 以 10Hz 節流，唔好每幀寫 DOM */

  // 剩一國 → 全局勝利結算（無論剩低嘅係邊個 slot，winner 由該 slot 決定，唔會亂判 everyone 輸）
  checkMyElimination();
  let aliveN = 0, last = -1;
  for (let i = 0; i < N; i++) if (cities[i].alive){ aliveN++; last = i; }
  if (aliveN === 1 && !over){
    endGame('last', last);
    return;
  }
  if (timeLeft <= 0 && !over) endGame('time', -1);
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

    if (e.atk > 0){
      // 揮擊：蓄力 → 斬 → 收勢（加大幅度令「打緊人」一目了然）
      const k = 1 - e.atk;
      const sw = Math.sin(Math.PI * k);
      yaw = e.face + (k - 0.35) * 2.1 * sw;
      dx += Math.sin(e.face) * e.atk * 0.50;
      dz += Math.cos(e.face) * e.atk * 0.50;
      dy += e.atk * 0.14;
      sx *= 1 + 0.30 * sw;
      sy *= 1 + 0.14 * sw;
      pitch += 0.36 * sw;
    }

    if (e.hitT > 0){
      const h = e.hitT / 0.20;
      sx *= 1 + 0.34 * h;
      sy *= 1 - 0.26 * h;
    }

    e.mesh.position.set(e.x + dx, GROUND + dy, e.z + dz);
    e.mesh.rotation.set(pitch, yaw, roll);
    const BS = e.mesh.userData.baseScale || US;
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
const selRing = new THREE.Mesh(
  new THREE.RingGeometry(0.92, 1.04, 44),
  new THREE.MeshBasicMaterial({ color: 0xffe066, transparent: true, opacity: 0.92, side: THREE.DoubleSide, depthWrite: false })
);
selRing.rotation.x = -Math.PI / 2; selRing.position.y = 0.075; selRing.visible = false; scene.add(selRing);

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
    if (!e.alive || e.atk < 0.22 || T[e.type].ranged) continue;
    const s = getSlash(n++);
    s.visible = true;
    const k = (1 - e.atk) / 0.78;
    s.position.set(e.x + Math.sin(e.face) * 0.30, 0.62 + e.atk * 0.08, e.z + Math.cos(e.face) * 0.30);
    s.rotation.set(-Math.PI / 2, e.face - Math.PI / 2, 0);
    s.scale.setScalar(US * (0.90 + Math.sin(Math.min(1, k) * Math.PI) * 0.75));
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
  let n = 0;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.kind !== 'player' || g.dead || g.sel !== mySlot) continue;
    for (let j = 0; j < g.entities.length; j++){
      const e = g.entities[j];
      if (!e.alive || n >= 40) continue;
      const m = getRangeRing(n++);
      m.visible = true;
      m.position.x = e.x; m.position.z = e.z;
      const r = T[e.type].range;
      m.scale.set(r, r, 1);
      /* 弓兵金黃、近戰白 */
      m.material.color.setHex(T[e.type].ranged ? 0xffe066 : 0xffffff);
      m.material.opacity = T[e.type].ranged ? 0.38 : 0.28;
    }
  }
  for (let i = n; i < rangePool.length; i++) rangePool[i].visible = false;
}

function updateVisuals(dt, now){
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
    const show = tot >= (g.kind === 'player' ? 2 : 3) && !g.dead;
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

  if (selG && !selG.dead){
    let rad = 0.9;
    for (let i = 0; i < selG.entities.length; i++){
      const e = selG.entities[i];
      if (e.alive) rad = Math.max(rad, Math.hypot(e.x - selG.x, e.z - selG.z) + 0.42);
    }
    const pulse = 1 + Math.sin(now / 190) * 0.035;
    selRing.visible = true;
    selRing.position.set(selG.x, 0.075, selG.z);
    selRing.scale.set(rad * pulse, rad * pulse, 1);
  } else selRing.visible = false;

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
    const p = project(c.x, 1.86, c.z);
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

  for (let i = 0; i < clouds.length; i++){
    const c = clouds[i];
    c.g.position.x += c.v * dt * (R / 10.2);
    if (c.g.position.x > 13 * (R / 10.2)) c.g.position.x = -13 * (R / 10.2);
  }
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
  const p = project(c.x, 2.06, c.z);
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

function say(msg){
  tickerEl.innerHTML = msg;
  tickerEl.classList.remove('show');
  void tickerEl.offsetWidth;
  tickerEl.classList.add('show');
  tickerTimer = 3.0;
}
function alertMe(msg){
  alertEl.textContent = msg;
  alertEl.classList.add('show');
  alertTimer = 2.4;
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
  $('eliteTxt').textContent = (el.ready ? '👑 皇冠精英就緒' : '精英 ' + Math.floor(el.charge) + '/' + ELITE_MAX) + ' · ' + (canUlt ? '🔥大招已就緒！' : ultTxt);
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
    if (slot === mySlot) say('🛡 <b>護城大招啟動</b>：4 秒全城減傷 60% ＋ 即時回血（急行令需重新儲能）');
  } else {
    ringFx(cities[slot].x, cities[slot].z, 0xffe066, 2.6, 0.5);
    if (slot === mySlot) say('⚡ <b>急行令啟動</b>：3.5 秒全軍加速 50%、攻速提升（護城需重新儲能）');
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
  const prod = '+' + (RATE_SUM * myRate()).toFixed(1) + '/s · ' + fps + 'fps';
  const pe = $('prod'); if (pe.textContent !== prod) pe.textContent = prod;
  const gtxt = String(Math.floor(goldOf(mySlot)));
  if ($('goldTxt').textContent !== gtxt) $('goldTxt').textContent = gtxt;
  const t = Math.max(0, Math.ceil(timeLeft));
  const tt = String(Math.floor(t / 60)).padStart(2, '0') + ':' + String(t % 60).padStart(2, '0');
  const te = $('timer'); if (te.textContent !== tt) te.textContent = tt;
}
function updateCards(){
  const can = phase === 'play' && cities[mySlot] && cities[mySlot].alive;
  const gold = Math.floor(goldOf(mySlot));
  document.querySelectorAll('.card').forEach(function(btn){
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
    say('💀 <b>你已出局</b>，被 ' + escNm(d.k >= 0 ? realName(d.k) : '敵軍') + ' 攻陷 — 可以繼續觀戰，冠軍誕生時睇最終排名');
  }
}
function computeEndInfo(reason, winnerSlot, killerArg){
  let winSlot = (typeof winnerSlot === 'number' && winnerSlot >= 0 && cities[winnerSlot]) ? winnerSlot : -1;
  if (reason === 'time' || winSlot < 0){
    /* 時間到：喺仲生存嘅國家入面揀兵力最多（同分揀低 slot） */
    let bestT = -1;
    for (let i = 0; i < N; i++){
      if (!cities[i] || !cities[i].alive) continue;
      const t = kingdomTotal(i);
      if (t > bestT + 1e-6){ bestT = t; winSlot = i; }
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
function renderEndScreen(){
  if (!endInfo) return;
  phase = 'end'; running = false; over = true;
  endInfo = endInfo || {};
  stage.classList.remove('danger');
  const info = endInfo;
  const wSlot = (typeof info.winner === 'number' && info.winner >= 0 && info.winner < N) ? info.winner : info.killer;
  const amWinner = (info.reason !== 'dead') && wSlot === mySlot;
  const myTroops = Math.floor(kingdomTotal(mySlot));
  let win = amWinner, title = win ? '你贏咗！' : '你輸咗', tag = '', why = '';
  const wName = wSlot >= 0 ? realName(wSlot) : '無人';
  if (info.reason === 'last'){
    tag = win ? '滅國勝利' : ('冠軍 · ' + wName);
    if (win) why = '其他國家全部被消滅，場上剩返你一個！';
    else if (deaths[mySlot]) why = '你嘅主城被 ' + (deaths[mySlot].k >= 0 ? realName(deaths[mySlot].k) : '敵軍') + ' 攻陷咗（第 ' + deaths[mySlot].sec + ' 秒）· 最終由 ' + wName + ' 勝出';
    else why = wName + ' 消滅咗其他所有國家，成為最後一國';
  } else if (info.reason === 'dead'){
    tag = '出局';
    const d = deaths[mySlot] || { k: info.killer, sec: info.at || Math.max(1, Math.round(ROUND - timeLeft)) };
    why = '你嘅主城被 ' + (d.k >= 0 ? realName(d.k) : '敵軍') + ' 攻陷咗（第 ' + d.sec + ' 秒）';
  } else {
    tag = '時間到 · 比兵力';
    if (win) why = '3 分鐘到：你 ' + myTroops + ' 兵，全場最多';
    else {
      const topTroops = wSlot >= 0 ? Math.floor(kingdomTotal(wSlot)) : 0;
      why = '3 分鐘到：' + wName + ' 有 ' + topTroops + ' 兵最多，你 ' + myTroops + ' 兵';
    }
  }
  $('ovTag').textContent = tag;
  const tEl = $('ovTitle');
  tEl.textContent = title;
  tEl.className = win ? 'win' : 'lose';
  $('ovWhy').textContent = why;
  /* 全員排名：生存者按兵力排前，已滅國按存活到第幾秒排後（越遲死越高名） */
  const rank = [];
  for (let i = 0; i < N; i++) if (cities[i]) rank.push({ owner: i, troops: kingdomTotal(i), alive: cities[i].alive, sec: deaths[i] ? deaths[i].sec : 0 });
  rank.sort(function(a, b){
    if (a.alive !== b.alive) return a.alive ? -1 : 1;
    if (a.alive) return b.troops - a.troops;
    return b.sec - a.sec;
  });
  $('ovRank').innerHTML = rank.map(function(r, i){
    const nm = escNm(realName(r.owner)) + (r.owner === mySlot ? '（你）' : '');
    return '<div class="rk' + (i === 0 ? ' top1' : '') + (r.owner === mySlot ? ' me' : '') + '">' +
      '<span class="m">' + (i + 1) + '</span>' +
      '<span class="n" style="color:' + CSS[r.owner] + '">' + nm + '</span>' +
      '<span class="t">' + (r.alive ? '' : '☠ ') + Math.floor(r.troops) + ' 兵</span></div>';
  }).join('');
  const ps = pStatsOf(mySlot);
  $('ovStats').innerHTML = [
    ['出兵數', netRole === 'offline' ? stats.spawns : ps.spawns],
    ['守住波數', netRole === 'offline' ? stats.holds : ps.holds],
    ['殲滅敵兵', Math.round(netRole === 'offline' ? stats.kills : ps.kills)],
    ['佔領城堡', netRole === 'offline' ? stats.captures : ps.captures]
  ].map(function(r){ return '<div class="stat"><span>' + r[0] + '</span><b>' + r[1] + '</b></div>'; }).join('');
  $('over').classList.remove('hide');
  if (myDeadNotified === false || phase === 'end') myDeadNotified = true;
  if (win) Snd.win(); else Snd.lose();
}

/* ================= 初始化 / 流程 ================= */
function clearWorld(){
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
  cities.forEach(paintCity);

  elapsed = 0; timeLeft = ROUND; over = false; running = false;
  phase = 'ready'; countT = 0; countShown = '';
  curTarget = null; lastPill = ''; demoNext = 1.0; demoOrderNext = 3.0;
  selectedGid = null; cmdDrag = null; drag = null; pinch = null; hitShake = 0;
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
    let rad = 0.85;
    for (let j = 0; j < g.entities.length; j++){
      const e = g.entities[j];
      if (!e.alive) continue;
      const p = project(e.x, 0.45, e.z);
      const d = Math.hypot(p.x - px, p.y - py);
      if (d < Math.max(22, 26 * cam.zoom * 0.5) && d < bd){ bd = d; best = g; }
      rad = Math.max(rad, Math.hypot(e.x - g.x, e.z - g.z) + 0.35);
    }
    const pc = project(g.x, 0.45, g.z), pr = project(g.x + rad, 0.45, g.z);
    const rpx = Math.max(30, Math.abs(pr.x - pc.x)), dc = Math.hypot(pc.x - px, pc.y - py);
    if (dc < rpx && dc * 1.25 < bd){ bd = dc * 1.25; best = g; }
  }
  return best;
}
function findTapEnemy(wx, wz){
  let best = null, bd = 1.65 * SC;
  for (let i = 0; i < cities.length; i++){
    const c = cities[i];
    if (!cityTargetable(c)) continue;
    const d = Math.hypot(c.x - wx, c.z - wz);
    if (d < bd){ bd = d; best = { type: 'city', id: c.id }; }
  }
  if (best) return best;
  bd = 1.35 * SC;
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
  const sel = selectedSquad();
  if (sel){
    const enemy = findTapEnemy(p.x, p.z);
    netCmd({ c: 'order', gid: sel.id, x: p.x, z: p.z, explicit: enemy || null });
    updatePill();
    return;
  }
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
    const l = localXY(e.clientX, e.clientY);
    const squad = (phase === 'play' && e.button !== 2) ? pickPlayerSquad(l.x, l.y) : null;
    if (squad){
      selectSquad(squad.id);
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false };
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
  if (cmdDrag){
    const cd = cmdDrag; cmdDrag = null;
    const pt = screenToGround(p.x, p.y);
    if (pt && Math.hypot(p.x - cd.sx, p.y - cd.sy) > 8){
      netCmd({ c: 'order', gid: cd.gid, x: pt.x, z: pt.z, explicit: null });
      updatePill();
    }
    return;
  }
  if (drag){
    const isTap = !drag.moved && (performance.now() - drag.t) < 500;
    drag = null;
    if (isTap) handleMapTap(p.x, p.y);
  }
}
cv.addEventListener('pointerup', endPtr);
cv.addEventListener('pointercancel', endPtr);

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
    say('💰 金幣不足：<b>' + T[k].name + ' ' + UPG_STATS.find(function(x){ return x.id === nx.s; }).name + ' Lv' + (nx.lv + 1) + '</b> 要 ' + nx.cost + ' 金（你有 ' + Math.floor(goldOf(mySlot)) + '）');
    return false;
  }
  const ok = netCmd({ c: 'buy', k: k, s: nx.s });
  if (ok){
    const btn = document.querySelector('.card[data-t="' + k + '"]');
    if (btn){ btn.classList.remove('hit'); void btn.offsetWidth; btn.classList.add('hit'); }
    if (netRole === 'guest') Snd.upgrade();
  }
  return ok;
}
document.querySelectorAll('.card').forEach(function(btn){
  const k = btn.dataset.t;
  btn.addEventListener('pointerdown', function(e){
    e.preventDefault();
    Snd.ensure();
    if (phase !== 'play') return;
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

/* ================= 動作選單：一個 ✨ 掣收埋魔法 + 技能 ================= */
let aimSpell = null, hudAcc = 0;
const magicMenu = $('magicMenu');
magicMenu.querySelectorAll('[data-sp]').forEach(function(b){
  b.addEventListener('click', function(ev){
    ev.stopPropagation();
    Snd.ensure(); Snd.click();
    aimSpell = b.dataset.sp;
    magicMenu.classList.add('hide');
    updateAimPill();
  });
});
$('skMagic').addEventListener('click', function(ev){
  ev.stopPropagation();
  Snd.ensure();
  if (phase !== 'play'){ Snd.deny(); return; }
  if (aimSpell){ aimSpell = null; magicMenu.classList.add('hide'); updateAimPill(); return; }
  const open = magicMenu.classList.toggle('hide');
  $('skMagic').classList.toggle('on', !open);
  Snd.click();
});
magicMenu.addEventListener('click', function(ev){ ev.stopPropagation(); });
document.addEventListener('pointerdown', function(ev){
  if (!magicMenu.classList.contains('hide') && !$('skMagic').contains(ev.target) && !magicMenu.contains(ev.target)){
    magicMenu.classList.add('hide'); $('skMagic').classList.remove('on');
  }
});
function updateAimPill(){
  if (aimSpell){
    const sp = SPELLS[aimSpell];
    pillEl.innerHTML = sp.icon + ' <b>' + sp.name + '</b>：撳地圖揀落點（' + sp.cost + '💰 · ' + sp.cast + ' 秒詠唱）· 再撳 ✨ 取消';
  } else updatePill();
}
function castSpellAt(wx, wz){
  const k = aimSpell;
  aimSpell = null; updateAimPill();
  netCmd({ c: 'spell', k: k, x: wx, z: wz, slot: mySlot });
}

let rallyTimer = null, rallyDid = false;
$('bAll').addEventListener('pointerdown', function(){
  rallyDid = false; clearTimeout(rallyTimer);
  rallyTimer = setTimeout(function(){
    rallyTimer = null; rallyDid = true;
    Snd.ensure(); Snd.rally();
    netCmd({ c: 'rally', slot: mySlot });
  }, 520);
});
['pointerup','pointerleave','pointercancel'].forEach(function(ev){
  $('bAll').addEventListener(ev, function(){ clearTimeout(rallyTimer); rallyTimer = null; });
});
$('bAll').addEventListener('click', function(){
  if (rallyDid){ rallyDid = false; return; }
  Snd.ensure();
  if (phase !== 'play') return;
  netCmd({ c: 'all', slot: mySlot });
});
$('bSplit').addEventListener('click', function(){
  Snd.ensure();
  if (phase !== 'play') return;
  netCmd({ c: 'split', gid: selectedGid, slot: mySlot });
});
let myForm = 'rush';
function syncFormBtn(){
  const f = FORMS.find(function(x){ return x.id === myForm; }) || FORMS[0];
  $('bForm').textContent = f.icon + ' ' + f.name;
  $('bForm').title = '切換陣型：' + FORMS.map(function(x){ return x.icon + x.name + '(' + x.desc + ')'; }).join(' / ');
  $('bForm').classList.toggle('on', myForm !== 'rush');
}
syncFormBtn();
$('bForm').addEventListener('click', function(){
  Snd.ensure(); Snd.formSwitch();
  myForm = FORMS[(FORMS.findIndex(function(x){ return x.id === myForm; }) + 1) % FORMS.length].id;
  syncFormBtn();
  netCmd({ c: 'form', form: myForm, gid: selectedGid, slot: mySlot });
  const f = FORMS.find(function(x){ return x.id === myForm; });
  say(f.icon + ' <b>' + f.name + '</b>：' + f.desc + '（選中兵團即時生效，之後出兵跟呢個陣）');
});
$('again').addEventListener('click', function(){
  Snd.ensure(); saveName();
  if (netRole === 'offline'){ init(); startLobbyIfNeeded(); updateLobby(); return; }
  netCmd({ c: 'start' });
  if (netRole === 'guest') say('已請求再嚟一局，等房主重開…');
});

/* ================= 多人同步：房間指令 / 快照 / 網絡 ================= */
const formBySlot = {};
function myFormOf(slot){ return formBySlot[slot] || 'rush'; }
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
        say('⬆ <b>' + T[c.k].icon + T[c.k].name + ' · ' + st.name + ' Lv' + (lv + 1) + '</b>（' + st.desc + '）');
      } else say('<b style="color:' + CSS[slot] + '">' + dispName(slot) + '</b> 升級咗 ' + T[c.k].name + ' 嘅' + st.name);
      ringFx(cty.x, cty.z, 0xffd166, 2.8, 0.5);
      broadcastEv({ k: 'fx', f: { kind: 'upgrade', x: cty.x, z: cty.z, slot: slot, k: c.k } });
      return true;
    }
    case 'evoForce': {   /* 測試／診斷用：強制即刻開始一批進化 */
      if (phase !== 'play' || !cities[slot] || !cities[slot].alive) return false;
      return forceEvoForTest(slot, c.k, c.tier || 1);
    }
    case 'spell': {
      if (phase !== 'play' || !cty || !cty.alive) return false;
      const sp = SPELLS[c.k];
      if (!sp || typeof c.x !== 'number' || typeof c.z !== 'number') return false;
      const now = performance.now();
      if (!c.force && now < (lastSpellCd[slot] || 0)){ if (slot === mySlot){ Snd.deny(); say('⏳ 法術冷卻中，請稍等'); } return false; }
      if (!c.force && goldOf(slot) < sp.cost){
        if (slot === mySlot){ Snd.deny(); say('💰 金幣不足：' + sp.icon + ' ' + sp.name + ' 要 ' + sp.cost + ' 金（你有 ' + Math.floor(goldOf(slot)) + '）'); }
        return false;
      }
      addGold(slot, -sp.cost);
      lastSpellCd[slot] = now + 5500;
      return beginSpell(slot, c.k, c.x, c.z);
    }
    case 'order': {
      const g = findGroup(c.gid);
      if (!g || g.dead || g.kind !== 'player' || g.owner !== slot) return false;
      return issueSquadOrder(g, c.x, c.z, c.explicit || null);
    }
    case 'all': {
      const list = allMyEntities(slot);
      if (!list.length){ if (slot === mySlot) Snd.deny(); return false; }
      const g = gatherPlayerEntities(list, null, false, myFormOf(slot));
      if (g && slot === mySlot) say('★ <b>全選 ' + Math.round(totalCounts(g.counts)) + ' 兵</b>：撳目的地指揮！');
      return !!g;
    }
    case 'rally': {
      const list = allMyEntities(slot);
      if (!list.length){ if (slot === mySlot) Snd.deny(); return false; }
      gatherPlayerEntities(list, rallyOf(slot), true, myFormOf(slot));
      if (slot === mySlot){ Snd.rally(); say('⚑ <b>全軍集結</b>返主城！'); }
      return true;
    }
    case 'split': {
      const g = findGroup(c.gid) || (function(){
        for (let i = 0; i < groups.length; i++) if (groups[i].kind === 'player' && groups[i].owner === slot && groups[i].sel === slot && !groups[i].dead) return groups[i];
        return null;
      })();
      if (!g || g.owner !== slot) return false;
      let out = splitSquad(g, true);
      if (!out.length) out = splitSquad(g, false);
      if (out.length && slot === mySlot){
        const parts = out.map(function(x){ return Math.round(totalCounts(x.counts)) + '兵'; }).join(' / ');
        say('✂ <b>分咗 ' + out.length + ' 隊</b>：' + parts + ' · 逐隊撳目的地指揮');
      } else if (slot === mySlot) Snd.deny();
      return out.length > 0;
    }
    case 'form': {
      formBySlot[slot] = c.form;
      let g = c.gid ? findGroup(c.gid) : null;
      if (g && g.owner === slot) applyFormation(g, c.form);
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
  /* Supabase 無伺服器轉發：guest 必須自己帶 from/mySlot，否則房主會當成自己嘅指令 */
  if (netRole === 'guest'){ Net.send({ t: 'cmd', c: c, from: mySlot, cid: Net.cid() }); return true; }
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
      ((e.elite ? 1 : 0) | ((e.tier || 0) << 1)) + ',' + (e.group ? e.group.id : -1) + ',' +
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
  for (let i = 0; i < spellZones.length; i++){
    const z = spellZones[i];
    sp.push([z.id, z.slot, z.k, +z.x.toFixed(2), +z.z.toFixed(2), +z.t.toFixed(2), +z.cast.toFixed(2), +z.dur.toFixed(2)]);
  }
  const nm = [];
  for (let i = 0; i < N; i++) nm.push(netNames[i] || (i === mySlot && myName ? myName : '') || '');
  const ps = [], ul = [];
  for (let i = 0; i < N; i++){ const p = pStatsOf(i); ps.push([p.spawns, p.kills, p.captures, p.holds]); ul.push(ultOf(i).charge); }
  return { p: phase, e: +elapsed.toFixed(2), tl: +timeLeft.toFixed(2), c: cs, g: gs, u: up.join(';'), sk: sk, el: el,
           gd: gd, ug: ug, sp: sp, cd: countShown, end: endInfo, st: [stats.spawns, stats.holds, stats.kills, stats.captures],
           nm: nm, ps: ps, ul: ul, dd: deaths.map(function(d){ return d ? [d.k, d.sec] : 0; }), hs: Object.keys(humanSlots).map(Number) };
}

function applySnapshot(s){
  if (!s) return;
  const prevPhase = phase;
  window.__snapStage = 'head';
  phase = s.p; elapsed = s.e || 0; timeLeft = s.tl || 0; endInfo = s.end || null;
  window.__snapStage = 'sk';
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
  if (Array.isArray(s.ps)) for (let i = 0; i < s.ps.length; i++){ if (s.ps[i]) pStats[i] = { spawns: s.ps[i][0], kills: s.ps[i][1], captures: s.ps[i][2], holds: s.ps[i][3] }; }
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
    c.owner = a[1]; c.hp = a[2]; c.pool.sword = a[3]; c.pool.arch = a[4]; c.pool.pike = a[5]; c.alive = !!a[6];
    if (ownerChanged) paintCity(c);
  }

  const gmap = {};
  window.__snapStage = 'gmap';
  for (let i = 0; i < groups.length; i++) gmap[groups[i].id] = groups[i];
  const keepG = {};
  for (let i = 0; i < s.g.length; i++){
    const a = s.g[i]; keepG[a[0]] = true;
    let g = gmap[a[0]];
    if (!g){
      g = { id: a[0], owner: a[1], kind: a[2], form: a[3] || 'rush', counts: {}, entities: [], state: 'march',
            calm: 0, arrived: !!a[13], x: a[4], z: a[5], gx: a[4], gz: a[5], tx: a[4], tz: a[5], target: a[7] ? { type: a[7], id: a[8] } : null,
            order: { type: a[6] || 'move', x: a[9], z: a[10] }, orderPoint: { x: a[9], z: a[10] },
            labelEl: null, single: null, dead: false, ambush: 0, sel: a[11], selected: a[11] === mySlot, homeRally: !!a[12] };
      makeGroupLabel(g);
      groups.push(g);
    }
    g.owner = a[1]; g.kind = a[2]; g.form = a[3] || 'rush';
    /* 只更新目標座標，實際 x/z 由 updateVisuals 平滑追上去（guest 唔會 10Hz 跳格） */
    g.gx = a[4]; g.gz = a[5];
    g.order = { type: a[6] || 'move', x: a[9], z: a[10] };
    g.target = a[7] ? { type: a[7], id: a[8] } : null;
    g.orderPoint = { x: a[9], z: a[10] };
    g.sel = a[11]; g.selected = a[11] === mySlot; g.homeRally = !!a[12]; g.arrived = !!a[13];
    if (a[11] === mySlot) selectedGid = g.id;
  }
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (!keepG[g.id]){
      g.dead = true; g.entities = [];
      if (g.labelEl && g.labelEl.parentNode) g.labelEl.parentNode.removeChild(g.labelEl);
    }
  }
  groups = groups.filter(function(g){ return !g.dead; });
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
      e = makeEntity(CTYPE[a[1]] || a[1], +a[2], TIER_TROOPS[nTier] || 1, nElite, nTier === 2, nTier);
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

  if (s.p === 'play'){
    $('start').classList.add('hide'); $('count').classList.add('hide'); $('over').classList.add('hide');
  } else if (s.p === 'count'){
    over = false; myDeadNotified = false;
    $('start').classList.add('hide'); $('over').classList.add('hide'); $('count').classList.remove('hide');
    if (s.cd){ countShown = s.cd; $('countTxt').textContent = s.cd; }
  } else if (s.p === 'ready'){
    over = false; myDeadNotified = false; endInfo = s.end || null;
    $('over').classList.add('hide'); $('count').classList.add('hide');
    if (netRole === 'offline' || netRole === 'host') $('start').classList.remove('hide');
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
      setStat('房 ' + roomCode + ' · ' + (m.host ? '你係房主' : '你係玩家 ' + mySlot) + ' · ' + Object.keys(humanSlots).length + '/' + chosenPlayers + ' 人' + (m.host ? '' : '（等房主開戰）'));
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
      if (netRole === 'host') setStat('房 ' + roomCode + ' · 房主 · ' + Object.keys(humanSlots).length + '/' + chosenPlayers + ' 人');
      else setStat('房 ' + roomCode + ' · 玩家 ' + mySlot + ' · ' + Object.keys(humanSlots).length + '/' + chosenPlayers + ' 人');
    } else if (m.t === 'lobby'){
      lobbyT = m.cd || 0;
      if (netRole === 'guest') applyAssign(m.asg, m.names);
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
        if (m.p === 'ready'){ if (typeof m.cd === 'number') lobbyT = m.cd; renderLobby(lobbyT); }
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
        setStat('房 ' + roomCode + '（Supabase）· 你係玩家 ' + mySlot + ' · ' + Object.keys(humanSlots).length + '/' + chosenPlayers + ' 人');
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
      else if (m.k === 'fx'){ try {
        const f = m.f;
        if (f.kind === 'cast'){
          if (!clientZones[f.id]){ clientZones[f.id] = true; playFx(f); }
        } else if (f.kind === 'impact') impactFx(f.id, f.k, f.x, f.z, f.slot, f.dur);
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
      old.slice().sort(function(a, b){ return a[1] - b[1]; }).forEach(function(p){ if (p[0] !== myCid) put(p[0], p[1]); });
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
      ' · ' + Object.keys(humanSlots).length + '/' + chosenPlayers + ' 人' + (netRole === 'host' ? '' : '（等房主開戰）'));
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
      .on('presence', { event: 'leave' }, function(){ if (!alive()) return; supaSync(); supaAnnounce(false); })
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
    ws.onopen = function(){ send({ t: 'join', room: roomCode }); };
    ws.onmessage = function(ev){ let m; try { m = JSON.parse(ev.data); } catch (e) { return; } onMsg(m); };
    ws.onclose = function(){
      if (netRole === 'offline') return;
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
  let autoCh = null, autoOn = false, autoT0 = 0, autoRoom = '', autoPair = null, autoPairT = 0, autoHostBeat = 0, autoJoined = false;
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
    autoT0 = performance.now(); autoHostBeat = 0; autoPairT = 0;
    $('autoBtn').textContent = '配對中…（再撳取消）';
    setStat('自動配對中… 20 秒內有人撳就一齊開戰');
    if (!sb) sb = window.supabase.createClient(SBCFG.url, SBCFG.key, { realtime: { params: { eventsPerSecond: 20 } } });
    autoCh = sb.channel('kfd_auto', { config: { broadcast: { self: false }, presence: { key: myCid } } });
    autoCh
      .on('broadcast', { event: 'pair' }, function(m){
        if (m && m.payload && m.payload.room){
          if (!autoPair || (m.payload.ts || 0) < (autoPair.ts || 0)){ autoPair = m.payload; autoPairT = performance.now(); }
        }
      })
      .on('presence', { event: 'sync' }, autoSync)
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
      /* 我係最早：即刻開房並持續廣播 pair */
      if (!autoRoom){
        autoRoom = 'M' + Math.random().toString(36).slice(2, 6).toUpperCase();
        if (!autoJoined){ autoJoined = true; connect(autoRoom); }
      }
      const now = performance.now();
      if (!autoHostBeat || now - autoHostBeat > 1500){
        autoHostBeat = now;
        autoCh.send({ type: 'broadcast', event: 'pair', payload: { room: autoRoom, ts: Date.now(), cid: myCid } });
      }
    }
  }
  function autoTick(now){
    if (!autoOn) return;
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
    const wasOn = netRole !== 'offline';
    stopAuto(); rtcClose();
    if (chan){ try { sb.removeChannel(chan); } catch (e) {} chan = null; }
    if (ws){ try { ws.close(); } catch (e) {} ws = null; }
    netRole = 'offline'; mySlot = -1; humanSlots = {}; lobbyT = 0;
    slotOwners = {}; lastTrackSig = ''; cidSlots = {}; assignPairs = null;
    for (const k in nameByCid) delete nameByCid[k];
    roomCode = '';
    updateNetTag(); updateLobby();
    if (wasOn){ init(); $('start').classList.remove('hide'); }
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
$('netLeaveBtn').addEventListener('click', function(){
  Snd.ensure(); Snd.click();
  Net.leave();
  stripRoomFromUrl();
  setStat('已斷線，轉回單機（可再撳連線）');
});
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
    if (now - __domLast >= 100){ __domLast = now; syncHud(); updateCards(); updatePill(); }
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
