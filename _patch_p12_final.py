# -*- coding: utf-8 -*-
"""Clean Patch 12 generator: Patch 11 backup (src3d.tpl.bak_p12pre) -> src3d.tpl
- Revert selection / select-all / orders / guest snapshot selection to pre-Patch10 (5695248) single-squad + merge-all model.
- Ground purple summon ring (no screen HUD), summon sound cues kept.
- Devil never blocked by tiny soldiers/walls, yields crowd, pure march on ground drag, responsive speed.
- Subtle dusk tint instead of pitch-black sky.
"""
import pathlib

base = pathlib.Path(__file__).parent / 'src3d.tpl.bak_p12pre'
outp = pathlib.Path(__file__).parent / 'src3d.tpl'
s = base.read_text(encoding='utf-8')

def span(text, a, b, repl, label):
    i = text.find(a)
    assert i >= 0, 'start missing: ' + label
    j = text.find(b, i + len(a))
    assert j >= 0, 'end missing: ' + label
    return text[:i] + repl + text[j:]

# 1. Remove screen summon HUD CSS & DOM cleanly
s = span(s, '  #summonHud{', '  #orderBar.show{opacity:1}', '', 'hud css')
assert '#summonHud' not in s and 'shPulse' not in s
old_hud_html = '    <div id="summonHud"><svg viewBox="0 0 48 48"><circle class="shBg" cx="24" cy="24" r="19"/><circle id="shArc" cx="24" cy="24" r="19"/></svg><b id="shTxt">0s</b></div>\n'
assert old_hud_html in s
s = s.replace(old_hud_html, '', 1)
assert 'id="summonHud"' not in s

# Rule 2 text matches reverted select-all
old_rule2 = '<div class="rule"><span class="ri">2</span><div><b>★全選只選唔郁</b>　先揀晒自己兵，再撳／拖目的地指揮；揀 <b>▦整齊／➤箭嘴／◯圓形</b> 排陣</div></div>'
assert old_rule2 in s
s = s.replace(old_rule2, '<div class="rule"><span class="ri">2</span><div><b>★全選集結</b>　一撳將全部兵集合做一隊並選中，再撳／拖目的地出軍；揀 <b>▦整齊／➤箭嘴／◯圓形</b> 排陣</div></div>', 1)

# 2. Variables & ring declarations
s = s.replace('let selectedGid = null, multiSel = false;   //  目前選中嘅己方兵團 id / 是否全選多隊',
              'let selectedGid = null;   //  目前選中嘅己方兵團 id（全選合併後都係單一隊）', 1)
assert 'multiSel' not in s.split('function selectSquad')[0].split('let selectedGid')[1]
old_decl = 'let playerRing, targetRing, devilZoneRing, devilFill = null, nextGid = 1;'
assert old_decl in s
s = s.replace(old_decl, 'let playerRing, targetRing, devilZoneRing, devilFill = null, devilArcRing = null, devilSecSprite = null, devilSecCv = null, devilSecTex = null, devilSecLastTxt = "", nextGid = 1;', 1)

# 3. Selection functions -> pre-Patch10 single selectedGid
new_sel = '''function selectSquad(gid){
  selectedGid = gid;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    g.sel = (g.kind === 'player' && !g.dead && g.id === gid) ? g.owner : -1;
    g.selected = (g.sel === mySlot);
  }
  updateSqChip(); updatePill();
}
function selectedSquad(){
  if (!cities[mySlot] || !cities[mySlot].alive) return null;
  for (let i = 0; i < groups.length; i++){
    if (groups[i].id === selectedGid && !groups[i].dead && groups[i].kind === 'player' && groups[i].owner === mySlot) return groups[i];
  }
  return null;
}
function selectedGroups(){
  const g = selectedSquad();
  return g ? [g] : [];
}
function updateSqChip(){
  const g = selectedSquad(), el = $('sqChip');
  if (!g){ el.classList.remove('show'); return; }
  const n = Math.round(totalCounts(g.counts));
  const f = FORMS.find(function(x){ return x.id === g.form; }) || FORMS[0];
  let t1 = 0, t2 = 0;
  for (let i = 0; i < g.entities.length; i++){
    const e = g.entities[i]; if (!e.alive) continue;
    if ((e.tier || 0) >= 2) t2++; else if ((e.tier || 0) >= 1) t1++;
  }
  const tierTxt = (t1 || t2) ? (' ·' + (t1 ? '★' + t1 : '') + (t2 ? '★★' + t2 : '')) : '';
  el.textContent = f.icon + ' ' + n + tierTxt;
  el.classList.add('show');
}
'''
s = span(s, 'function selectSquad(gid){', 'function mergePlayerEntities(', new_sel, 'sel funcs')

# 4. orderBar: keep attack target & active devil timer; drop summon text line (ground ring shows it now)
old_ob_full = '''  if (!txt && phase === 'play' && d.done && d.active){
    txt = '👑 魔皇 ' + Math.ceil(d.life) + 's' + (d.owner === mySlot ? ' · 可指揮' : ' · ' + dispName(d.owner));
    cls = 'dev';
  } else if (!txt && phase === 'play' && !d.done && d.holdT >= 1){
    txt = '👑 召喚圈 ' + Math.floor(d.holdT) + '/' + DEVIL_HOLD_NEED + 's' + (d.holder === mySlot ? ' · 守住!' : '');
    cls = 'dev';
  }'''
new_ob_full = '''  if (!txt && phase === 'play' && d.done && d.active){
    txt = '👑 魔皇 ' + Math.ceil(d.life) + 's' + (d.owner === mySlot ? ' · 可指揮' : ' · ' + dispName(d.owner));
    cls = 'dev';
  }'''
assert old_ob_full in s
s = s.replace(old_ob_full, new_ob_full, 1)

# 5. Ground summon purple ring visuals + syncSummonUi (no screen HUD)
new_ui = '''function updateDevilSecSprite(txt, show){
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
'''
s = span(s, 'function syncSummonUi(){', '/* 有人企入召喚圈', new_ui, 'syncSummonUi')

old_wvb = '''  if (devilZoneRing){
    const holdFrac = devilState.done ? 0 : Math.min(1, devilState.holdT / DEVIL_HOLD_NEED);
    const zc = devilState.holder >= 0 ? (HEX[devilState.holder] || 0xb56bff) : 0xb56bff;
    devilZoneRing.material.opacity = (devilState.done ? 0.10 : 0.26 + holdFrac * 0.5) * (phase === 'play' ? 1 : 0.4);
    devilZoneRing.material.color.setHex(0xb56bff);
    if (devilFill){
      devilFill.material.color.setHex(zc);
      devilFill.visible = phase === 'play' && holdFrac > 0.005;
      if (holdFrac > 0.005){
        const rr = Math.max(0.02, (DEVIL_ZONE_R - 0.14) * holdFrac);
        devilFill.scale.set(rr, rr, 1);
        devilFill.material.opacity = (0.34 + 0.16 * Math.sin(performance.now() / 240)) * (0.5 + 0.5 * holdFrac);
      }
    }
  }
'''
assert old_wvb in s
s = s.replace(old_wvb, '', 1)

old_fill_c = '''devilFill = new THREE.Mesh(
  new THREE.CircleGeometry(1, 48),
  new THREE.MeshBasicMaterial({ color: 0xb56bff, transparent: true, opacity: 0.34, side: THREE.DoubleSide, depthWrite: false, blending: THREE.AdditiveBlending })
);
devilFill.rotation.x = -Math.PI / 2; devilFill.position.y = 0.041; devilFill.visible = false; scene.add(devilFill);'''
new_fill_c = '''devilFill = new THREE.Mesh(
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
devilSecSprite.position.set(0, 2.5, 0); devilSecSprite.scale.set(3.0, 1.5, 1); devilSecSprite.visible = false; scene.add(devilSecSprite);'''
assert old_fill_c in s
s = s.replace(old_fill_c, new_fill_c, 1)

# 6. handleMapTap / pointerdown / endPtr -> pre-Patch10 + wallDrag
new_tap = '''function handleMapTap(clientX, clientY){
  if (phase !== 'play' || !cities[mySlot].alive) return;
  const p = screenToGround(clientX, clientY);
  if (!p) return;
  if (aimSpell){ castSpellAt(p.x, p.z); return; }
  if (aimTower){ tryBuildTowerAt(p.x, p.z); return; }
  if (aimWall){ say('🧱 按住拖出方向'); return; }
  const sel = selectedSquad();
  if (sel){
    const enemy = findTapEnemy(p.x, p.z);
    netCmd({ c: 'order', gid: sel.id, x: p.x, z: p.z, explicit: enemy || null });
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

'''
s = span(s, 'function handleMapTap(clientX, clientY){', "cv.addEventListener('contextmenu'", new_tap, 'handleMapTap')

new_pd = '''cv.addEventListener('pointerdown', function(e){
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
    const curSel = selectedSquad();
    if (squad && (!curSel || squad.id === curSel.id)){
      selectSquad(squad.id);
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false };
      drag = null;
    } else if (squad){
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false, keepSelOnTap: true };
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

'''
s = span(s, "cv.addEventListener('pointerdown', function(e){", "cv.addEventListener('pointermove', function(e){", new_pd, 'pointerdown')

new_end = '''function endPtr(e){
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
      netCmd({ c: 'order', gid: cd.gid, x: pt.x, z: pt.z, explicit: null });
      if (cd.keepSelOnTap) selectSquad(cd.gid);
      updatePill();
    } else {
      /* 單撳：無論落點喺空地定兵團半徑圓內，都指揮目前已選隊伍去嗰點（撳敵人則打佢） */
      handleMapTap(p.x, p.y);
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
cv.addEventListener('pointercancel', function(e){
  if (!ptrs.has(e.pointerId)) return;
  ptrs.delete(e.pointerId);
  if (ptrs.size < 2) pinch = null;
  if (ptrs.size === 0){ cmdDrag = null; drag = null; wallDrag = null; hideWallPreview(); }
});

'''
s = span(s, 'function endPtr(e){', "cv.addEventListener('wheel'", new_end, 'endPtr')

# 7. runCmd case 'all' & orderMulti & netCmd
old_all = '''    case 'all': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const n = selectAllGroups(slot);
      if (!n){ if (slot === mySlot) Snd.deny(); return false; }
      if (slot === mySlot) Snd.select();
      return true;
    }'''
new_all = '''    case 'all': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const list = allMyEntities(slot);
      if (!list.length){ if (slot === mySlot) Snd.deny(); return false; }
      const g = gatherPlayerEntities(list, null, false, myFormOf(slot));
      if (g && slot === mySlot) say('★ <b>全選 ' + Math.round(totalCounts(g.counts)) + ' 兵</b>：撳目的地指揮！');
      return !!g;
    }'''
assert old_all in s
s = s.replace(old_all, new_all, 1)
s = span(s, "    case 'orderMulti': {", "    case 'rally': {", '', 'orderMulti cmd')
old_ng = "if (c && (c.c === 'order' || c.c === 'orderMulti' || c.c === 'all'"
assert old_ng in s
s = s.replace(old_ng, "if (c && (c.c === 'order' || c.c === 'all'", 1)
old_gall = "    if (c && c.c === 'all') selectAllGroups(mySlot);   /* 自己嘅選擇即時本地生效 */"
assert old_gall in s
s = s.replace(old_gall, "    if (c && c.c === 'all') Snd.select();   /* 即時音效；合併由房主做，快照帶返新隊 id */", 1)

# 8. applySnapshot selection: pre-Patch10 + local guest single pick sticky if host has none
old_prev = '''  /* 揀兵係本地狀態：快照唔可以蓋走自己嘅選擇（之前 guest 每次收快照都被清空 → 揀唔中又拉唔到） */
  const prevOwnSel = {};
  for (let i = 0; i < groups.length; i++){
    const pg = groups[i];
    if (!pg.dead && pg.kind === 'player' && pg.owner === mySlot && pg.sel === mySlot) prevOwnSel[pg.id] = true;
  }
'''
assert old_prev in s
s = s.replace(old_prev, '  let snapHasMySel = false;\n', 1)
old_newg = "            labelEl: null, single: null, dead: false, ambush: 0, sel: -1, selected: false, homeRally: !!a[12] };"
assert old_newg in s
s = s.replace(old_newg, "            labelEl: null, single: null, dead: false, ambush: 0, sel: a[11], selected: a[11] === mySlot, homeRally: !!a[12] };", 1)
old_gsel = '''    if (g.kind === 'player' && g.owner === mySlot) g.sel = prevOwnSel[g.id] ? mySlot : -1;
    else g.sel = -1;
    g.selected = g.sel === mySlot;
    g.homeRally = !!a[12]; g.arrived = !!a[13];
  }
  const selCount = groups.filter(function(g){ return !g.dead && g.sel === mySlot && g.kind === 'player'; }).length;
  multiSel = selCount > 1;
  selectedGid = multiSel ? -1 : (selCount === 1 ? groups.find(function(g){ return !g.dead && g.sel === mySlot; }).id : null);
  updateSqChip();'''
new_gsel = '''    g.sel = a[11]; g.selected = a[11] === mySlot; g.homeRally = !!a[12]; g.arrived = !!a[13];
    if (a[11] === mySlot && g.kind === 'player' && g.owner === mySlot){ selectedGid = g.id; snapHasMySel = true; }
  }'''
assert old_gsel in s
s = s.replace(old_gsel, new_gsel, 1)
old_filter = '''  groups = groups.filter(function(g){ return !g.dead; });
  const gById = {};'''
new_filter = '''  groups = groups.filter(function(g){ return !g.dead; });
  /* guest 本地單隊揀咗、房主快照又未標選中其他隊 → 保留本地 selectedGid（唔俾快照洗掉） */
  if (!snapHasMySel && selectedGid !== null){
    const fg = findGroup(selectedGid);
    if (fg && !fg.dead && fg.kind === 'player' && fg.owner === mySlot){
      for (let i = 0; i < groups.length; i++) groups[i].sel = (groups[i] === fg) ? mySlot : -1;
      fg.selected = true;
    } else selectedGid = null;
  } else if (selectedGid !== null && !findGroup(selectedGid)) selectedGid = null;
  updateSqChip();
  const gById = {};'''
assert old_filter in s
s = s.replace(old_filter, new_filter, 1)

# 9. Devil movement: never hard-blocked by soldiers/walls; crowd yields to devil; ground orders pure march
old_trymove = '''function tryMove(e, nx, nz){
  neighbors(nx, nz, _nb);
  for (let i = 0; i < _nb.length; i++){
    const o = _nb[i];
    if (o === e || !o.alive) continue;
    if (e.group && o.group === e.group) continue;   /* 同隊兵唔硬性互擋：轉陣／排隊形唔會卡死，重疊由軟性推開處理 */
    const dx = nx - o.x, dz = nz - o.z;
    if (dx * dx + dz * dz < MOVE_MIN * MOVE_MIN) return false;
  }
  if (typeof walls !== 'undefined'){'''
new_trymove = '''function tryMove(e, nx, nz){
  /* 魔皇體型巨大：小兵同城牆都擋唔住佢，否則落地俾召喚圈嘅兵圍住就行唔郁 */
  if (!e.devil){
    neighbors(nx, nz, _nb);
    for (let i = 0; i < _nb.length; i++){
      const o = _nb[i];
      if (o === e || !o.alive) continue;
      if (e.group && o.group === e.group) continue;   /* 同隊兵唔硬性互擋：轉陣／排隊形唔會卡死，重疊由軟性推開處理 */
      const dx = nx - o.x, dz = nz - o.z;
      if (dx * dx + dz * dz < MOVE_MIN * MOVE_MIN) return false;
    }
  }
  if (!e.devil && typeof walls !== 'undefined'){'''
assert old_trymove in s
s = s.replace(old_trymove, new_trymove, 1)

old_sep = '''          const d2 = dx * dx + dz * dz;
          if (d2 >= MIN2) continue;
          let d = Math.sqrt(d2);
          if (d < 0.0001){ dx = 0.03; dz = 0.02; d = 0.036; }
          const push = (MIN - d) * 0.6;
          const ux = dx / d, uz = dz / d;
          a.x -= ux * push; a.z -= uz * push;
          b.x += ux * push; b.z += uz * push;'''
new_sep = '''          const minD = (a.devil || b.devil) ? 1.05 : MIN;
          const d2 = dx * dx + dz * dz;
          if (d2 >= minD * minD) continue;
          let d = Math.sqrt(d2);
          if (d < 0.0001){ dx = 0.03; dz = 0.02; d = 0.036; }
          const push = (minD - d) * 0.6;
          const ux = dx / d, uz = dz / d;
          if (a.devil && !b.devil){ b.x += ux * push * 2.2; b.z += uz * push * 2.2; }
          else if (b.devil && !a.devil){ a.x -= ux * push * 2.2; a.z -= uz * push * 2.2; }
          else { a.x -= ux * push; a.z -= uz * push; b.x += ux * push; b.z += uz * push; }'''
assert old_sep in s
s = s.replace(old_sep, new_sep, 1)
assert 'DEVIL_SPD = 1.5,' in s
s = s.replace('DEVIL_SPD = 1.5,', 'DEVIL_SPD = 1.85,', 1)

old_iss = '''function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  const t = explicit || snapOrderTarget(wx, wz, g.owner);'''
new_iss = '''function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  let hasDevil = false;
  for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive && g.entities[i].devil) hasDevil = true;
  const t = explicit || (hasDevil ? null : snapOrderTarget(wx, wz, g.owner));'''
assert old_iss in s
s = s.replace(old_iss, new_iss, 1)

# 10. Subtle dark sky
old_sky_css = '#demonSky{position:absolute;inset:0;pointer-events:none;opacity:0;background:radial-gradient(circle at 50% 42%, rgba(150,58,224,.30) 0%, rgba(44,14,88,.78) 26%, rgba(8,3,20,.95) 62%, rgba(2,1,6,.985) 100%)}'
assert old_sky_css in s
s = s.replace(old_sky_css, '#demonSky{position:absolute;inset:0;pointer-events:none;opacity:0;background:radial-gradient(circle at 50% 42%, rgba(168,85,255,.14) 0%, rgba(78,34,138,.22) 40%, rgba(32,12,68,.36) 100%)}', 1)
old_sky_fn = '''  if (ov) ov.style.opacity = (skyDark * 0.95).toFixed(3);
  if (skyDark > 0){
    skyApplied = true;
    scene.background.copy(SKY_DAY_C).lerp(SKY_DARK_C, skyDark);
    scene.fog.color.copy(SKY_DAY_C).lerp(SKY_DARK_C, skyDark);
    scene.fog.near = 170 - 96 * skyDark;
    scene.fog.far = 320 - 150 * skyDark;
    hemiLight.intensity = 0.82 - 0.62 * skyDark;
    sun.intensity = 0.52 - 0.43 * skyDark;'''
new_sky_fn = '''  if (ov) ov.style.opacity = (skyDark * 0.62).toFixed(3);
  if (skyDark > 0){
    skyApplied = true;
    scene.background.copy(SKY_DAY_C).lerp(SKY_DARK_C, skyDark * 0.34);
    scene.fog.color.copy(scene.background);
    scene.fog.near = 170 - 18 * skyDark;
    scene.fog.far = 320 - 25 * skyDark;
    hemiLight.intensity = 0.82 - 0.20 * skyDark;
    sun.intensity = 0.52 - 0.12 * skyDark;'''
assert old_sky_fn in s
s = s.replace(old_sky_fn, new_sky_fn, 1)

# 11. Test / debug hooks
old_sky_hook = 'window.__SKYDARK = function(){ return { dark: +skyDark.toFixed(3),'
assert old_sky_hook in s
s = s.replace(old_sky_hook, '''window.__CNT = function(slot){ return countFactionUnits(slot === undefined ? mySlot : slot); };
window.__SELINFO = function(){ const s = selectedSquad(); return { selectedGid: selectedGid, selIds: groups.filter(function(g){ return !g.dead && g.sel === mySlot; }).map(function(g){ return g.id; }), squad: s ? { id: s.id, x: s.x, z: s.z, n: s.entities.length, ox: s.orderPoint && s.orderPoint.x, oz: s.orderPoint && s.orderPoint.z, otype: s.order && s.order.type } : null }; };
window.__DEVILRING = function(){ return { hudExists: !!document.getElementById('summonHud'), arcVis: !!(devilArcRing && devilArcRing.visible), arcDraw: devilArcRing ? devilArcRing.geometry.drawRange.count : -1, arcY: devilArcRing ? devilArcRing.position.y : -1, fillVis: devilFill.visible, fillScale: +devilFill.scale.x.toFixed(3), secVis: !!(devilSecSprite && devilSecSprite.visible), secTxt: devilSecLastTxt }; };
window.__SKYDARK = function(){ return { hemi: +hemiLight.intensity.toFixed(3), sun: +sun.intensity.toFixed(3), dark: +skyDark.toFixed(3),''', 1)

assert 'multiSel' not in s and 'selectAllGroups' not in s and 'orderMulti' not in s
assert '//__THREE_MODULE__' in s and '//__SUPA_UMD__' in s and 'content="__BUILD_ID__"' in s
outp.write_text(s, encoding='utf-8')
print('Clean Patch 12 template written, chars =', len(s))
