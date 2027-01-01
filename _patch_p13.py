import pathlib, shutil

p = pathlib.Path('src3d.tpl')
base = pathlib.Path('src3d.tpl.bak_pre_p13_diag').read_text(encoding='utf-8')
s = base

def rep(old, new, cnt=1):
    global s
    assert old in s, 'NOT FOUND: ' + old[:90]
    s = s.replace(old, new, cnt)

def rep_block(start_marker, end_marker, new_text):
    global s
    i = s.index(start_marker)
    j = s.index(end_marker, i) + len(end_marker)
    s = s[:i] + new_text + s[j:]

# Backup once
pathlib.Path('src3d.tpl.bak_p13_pre').write_text(base, encoding='utf-8')

# 1. Selection state: selectedGid + selGids (multi-group selection without merging)
rep("let selectedGid = null;   //  目前選中嘅己方兵團 id（全選合併後都係單一隊）",
    "let selectedGid = null, selGids = [];   // 己方已選兵團：selectedGid 為主隊，selGids 為全部已選 id（全選＝多隊都選中）")

old_sel = """function selectSquad(gid){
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
}"""

new_sel = """function applyLocalSel(ids){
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
}"""
rep(old_sel, new_sel)

# 2. addSoldierToSquad: recompute clean centered formation offsets after every addition (no duplicate slots)
rep("""  e.x = g.x + off.x; e.z = g.z + off.z;
  e.mesh.position.set(e.x, GROUND, e.z);
  g.entities.push(e);
  return e;""",
"""  e.x = g.x + off.x; e.z = g.z + off.z;
  e.mesh.position.set(e.x, GROUND, e.z);
  g.entities.push(e);
  applyFormation(g, g.form);   /* 每次加人都重排整隊陣位，杜絕新舊方陣槽位重疊互相推撞 */
  return e;""")

# 3. Evolution completion: re-apply formation & reset moveDone so remaining units + new big unit get clean slots
rep("""    g.entities.push(e);
    recomputeCounts(g);
    const f = { kind: 'evoDone',""",
"""    g.entities.push(e);
    applyFormation(g, g.form);
    for (let k = 0; k < g.entities.length; k++) if (g.entities[k].alive){ g.entities[k].moveDone = false; }
    g.arrived = false;
    recomputeCounts(g);
    const f = { kind: 'evoDone',""")

# 4. issueSquadOrder: instant response (clear atk lock) + combined multi-order to ONE same destination point
rep("""  g.state = 'march'; g.arrived = false;
  applyFormation(g, g.form);
  for (let i = 0; i < g.entities.length; i++){ g.entities[i].target = null; g.entities[i].moveDone = false; }
  if (g.owner === mySlot) Snd.go();
  return true;
}""",
"""  g.state = 'march'; g.arrived = false;
  applyFormation(g, g.form);
  for (let i = 0; i < g.entities.length; i++){ const e = g.entities[i]; e.target = null; e.moveDone = false; e.atk = 0; }
  if (g.owner === mySlot) Snd.go();
  return true;
}
/* 全選多隊落同一個目的地：全部兵團嘅兵合起來排同一套唔重疊陣位（中心就係目標點 wx,wz），
   每隊 orderPoint 一樣係 (wx,wz)，所以成班人全部一齊去同一點，而且唔會爭位頂死 */
function issueMultiOrder(gs, wx, wz, explicit){
  gs = gs.filter(function(g){ return g && !g.dead && g.kind === 'player'; });
  if (!gs.length) return false;
  if (gs.length === 1) return issueSquadOrder(gs[0], wx, wz, explicit);
  const all = [];
  for (let gi = 0; gi < gs.length; gi++){
    const g = gs[gi];
    for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive) all.push(g.entities[i]);
  }
  if (!all.length) return false;
  const form = myFormOf(gs[0].owner);
  const offs = all.map(function(e, i){ return formationOffset(i, form, all.length); });
  let mx = 0, mz = 0;
  for (let i = 0; i < offs.length; i++){ mx += offs[i].x; mz += offs[i].z; }
  mx /= offs.length; mz /= offs.length;
  let t = explicit;
  if (!t){
    let hasDevil = false;
    for (let i = 0; i < all.length; i++) if (all[i].devil) hasDevil = true;
    t = hasDevil ? null : snapOrderTarget(wx, wz, gs[0].owner);
  }
  let opx = wx, opz = wz;
  for (let gi = 0; gi < gs.length; gi++){
    const g = gs[gi];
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
  }
  for (let i = 0; i < all.length; i++){
    const e = all[i];
    e.offx = offs[i].x - mx; e.offz = offs[i].z - mz;
    e.target = null; e.moveDone = false; e.atk = 0;
  }
  orderFocus = (t && targetPoint(t)) ? { target: t, until: performance.now() + 6000 } : null;
  ringFx(opx, opz, t ? 0xff5b6e : 0xffe066, 1.6, 0.35);
  if (gs[0].owner === mySlot) Snd.go();
  return true;
}""")

# 5. updatePlayerEntity: windup-only attack lock + settle tolerance & blocked-slot escape
rep("  if ((e.atk || 0) > 0 && !e.devil) return;   /* 出手動作未完唔可以郁（魔皇例外：佢要跟到玩家指令行軍） */",
    "  if (!e.devil && (e.atk || 0) > ATK_HIT_AT) return;   /* 只喺出招前搖定身；收招尾段照行得，唔再成隻兵凍結半秒 */")
rep("""  const arriveTol = explicitMove ? 0.28 : 0.06;
  if (d > arriveTol){
    const mv = Math.min(d, spd * dt);
    slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
    e.face = Math.atan2(dx, dz);
    e.moving = 1;
  } else {""",
"""  const arriveTol = explicitMove ? 0.28 : 0.18;
  if (d > arriveTol){
    const mv = Math.min(d, spd * dt);
    const ok = slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
    e.face = Math.atan2(dx, dz);
    e.moving = ok ? 1 : 0;
    if (!ok && explicitMove && d < 1.1){ e.moveDone = true; e.moving = 0; }   /* 陣位俾同伴佔咗就企定，唔再無限互推 */
  } else {""")

# 6. AI entity movement: attack-lock windup only, full SPEEDM on chase & siege, leash on chase during march, always advance when idle
rep("    if ((e.atk || 0) > 0) return;   /* 出手動作未完唔可以郁 */",
    "    if ((e.atk || 0) > ATK_HIT_AT) return;   /* 只鎖前搖，唔鎖收招 */")

old_ai_block = """    if (e.target){
      const dx = e.target.x - e.x, dz = e.target.z - e.z;
      const d = Math.hypot(dx, dz) || 0.001;
      e.face = Math.atan2(dx, dz);
      if (g.kind === 'march' && d < 1.6) g.state = 'fight';
      if (d > ERANGE){
        const mv = Math.min(d - ERANGE * 0.9, T0.spd * UM.spd * (boost ? 1.5 : 1) * ((e.shrinkT || 0) > 0 ? 0.45 : 1) * dt);
        slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
        e.moving = 1;
      } else if (e.cd <= 0){
        startUnitAttack(e, e.target);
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
        startUnitAttack(e, null);
        attackCity(e, c2);
      }
    } else if (g.kind === 'march' && g.state === 'march'){
      const dx = g.tx + e.offx - e.x, dz = g.tz + e.offz - e.z;
      const d = Math.hypot(dx, dz);
      if (d > 0.05){
        const mv = Math.min(d, T0.spd * UM.spd * SPEEDM * (boost ? 1.5 : 1) * ((e.shrinkT || 0) > 0 ? 0.45 : 1) * dt);
        slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
        e.face = Math.atan2(dx, dz);
        e.moving = 1;
      }
    }"""

new_ai_block = """    const spd = T0.spd * UM.spd * SPEEDM * (boost ? 1.5 : 1) * TIER_SPD[e.tier || 0] * ((e.shrinkT || 0) > 0 ? 0.45 : 1) * ((e.rageT || 0) > 0 ? 1.38 : 1);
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
    }"""
rep(old_ai_block, new_ai_block)

# 7. separateEntities: deadzone + gentler push so settled troops never vibrate
rep("""          const push = (minD - d) * 0.6;
          const ux = dx / d, uz = dz / d;
          if (a.devil && !b.devil){ b.x += ux * push * 2.2; b.z += uz * push * 2.2; }
          else if (b.devil && !a.devil){ a.x -= ux * push * 2.2; a.z -= uz * push * 2.2; }""",
"""          if (minD - d < 0.04 && !a.devil && !b.devil) continue;   /* 微重疊死區：企定咗嘅兵唔再每幀互推震抖 */
          const push = (minD - d) * 0.35;
          const ux = dx / d, uz = dz / d;
          if (a.devil && !b.devil){ b.x += ux * push * 2.6; b.z += uz * push * 2.6; }
          else if (b.devil && !a.devil){ a.x -= ux * push * 2.6; a.z -= uz * push * 2.6; }""")

# 8. updateGroups AI state: engage ratio + calm based on real close combat (not one archer target at 4.6m)
rep("""    let busy = false;
    for (let i = 0; i < g.entities.length; i++){
      if (g.entities[i].alive && g.entities[i].target){ busy = true; break; }
    }
    g.calm = busy ? 0 : g.calm + dt;

    if (g.kind === 'defend'){
      if (g.calm > 1.1) settleDefense(g);
      continue;
    }

    if (g.state === 'fight' && g.calm > 0.45) g.state = 'march';""",
"""    let engaged = 0, aliveNow = 0;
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
    } else if (g.state !== 'fight') g.state = 'fight';""")

# 9. Selection rings pool bigger for select-all
rep("for (let i = 0; i < 8; i++){\n  const r = new THREE.Mesh(selRingGeo, selRingMat);",
    "for (let i = 0; i < 24; i++){\n  const r = new THREE.Mesh(selRingGeo, selRingMat);")

# 10. pickPlayerSquad = tight hit on actual soldiers only (no big centroid circle swallowing ground taps)
rep_block("function pickPlayerSquad(px, py){", "\n  return best;\n}",
"""function pickPlayerSquad(px, py){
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
}""")

# 11. handleMapTap: order all selected groups to the tapped point (orderMulti -> same destination)
rep("""  const sel = selectedSquad();
  if (sel){
    const enemy = findTapEnemy(p.x, p.z);
    netCmd({ c: 'order', gid: sel.id, x: p.x, z: p.z, explicit: enemy || null });
    updatePill(); updateOrderBar();
    return;
  }""",
"""  const sels = selectedGroups();
  if (sels.length){
    const enemy = findTapEnemy(p.x, p.z);
    netCmd({ c: sels.length > 1 ? 'orderMulti' : 'order', gid: sels[0].id,
             gids: sels.map(function(g){ return g.id; }), x: p.x, z: p.z, explicit: enemy || null });
    updatePill(); updateOrderBar();
    return;
  }""")

# 12. pointerdown & endPtr: tap soldier = select only (never issues move order on release); drag = order drop point; tap ground = command selected
rep("""    const squad = (phase === 'play' && e.button !== 2) ? pickPlayerSquad(l.x, l.y) : null;
    const curSel = selectedSquad();
    if (squad && (!curSel || squad.id === curSel.id)){
      selectSquad(squad.id);
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false };
      drag = null;
    } else if (squad){
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false, keepSelOnTap: true };
      drag = null;
    } else {""",
"""    const squad = (phase === 'play' && e.button !== 2) ? pickPlayerSquad(l.x, l.y) : null;
    if (squad){
      const inMulti = selGids.length > 1 && selGids.indexOf(squad.id) >= 0;
      if (!inMulti) selectSquad(squad.id);
      cmdDrag = { gid: squad.id, wx: squad.x, wz: squad.z, sx: e.clientX, sy: e.clientY, pt: null, moved: false, keepMulti: inMulti };
      drag = null;
    } else {""")

rep("""  if (cmdDrag){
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
  }""",
"""  if (cmdDrag){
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
  }""")

# 13. bAll click: select all own groups (no merge) immediately on both host & guest
rep("""$('bAll').addEventListener('click', function(){
  if (rallyDid){ rallyDid = false; return; }
  Snd.ensure();
  if (phase !== 'play') return;
  netCmd({ c: 'all', slot: mySlot });
});""",
"""$('bAll').addEventListener('click', function(){
  if (rallyDid){ rallyDid = false; return; }
  Snd.ensure();
  if (phase !== 'play') return;
  const ids = ownSelectedIds();
  if (ids.length) selectMultiGroups(ids);
  netCmd({ c: 'all', slot: mySlot });
});""")

# 14. bForm: apply formation to selected groups (multi) or single
rep("netCmd({ c: 'form', form: myForm, gid: selectedGid, slot: mySlot });",
    "netCmd({ c: 'form', form: myForm, gid: selectedGid, gids: selGids.slice(), slot: mySlot });")

# 15. runCmd cases: orderMulti unified same point, all selects groups (host marks g.sel=slot), form multi
rep_block("    case 'all': {", "    case 'rally': {",
"""    case 'all': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const ids = [];
      for (let i = 0; i < groups.length; i++){
        const g = groups[i];
        if (g.kind === 'player' && !g.dead && g.owner === slot && g.entities.length){ g.sel = slot; ids.push(g.id); }
      }
      if (!ids.length){ if (slot === mySlot) Snd.deny(); return false; }
      if (slot === mySlot){ Snd.select(); say('★ <b>全選 ' + ids.length + ' 隊兵團</b>：撳目的地全部一齊去！'); }
      return true;
    }
    case 'orderMulti': {
      if (!cty || !cty.alive) return false;
      const ids = Array.isArray(c.gids) ? c.gids : [];
      const gs = [];
      for (let i = 0; i < ids.length; i++){
        const g = findGroup(ids[i]);
        if (g && !g.dead && g.kind === 'player' && g.owner === slot) gs.push(g);
      }
      return issueMultiOrder(gs, c.x, c.z, c.explicit || null);
    }
    case 'rally': {""")

rep("""      let g = c.gid ? findGroup(c.gid) : null;
      if (g && g.owner === slot) applyFormation(g, c.form);""",
"""      let g = c.gid ? findGroup(c.gid) : null;
      if (Array.isArray(c.gids) && c.gids.length){
        for (let i = 0; i < c.gids.length; i++){ const gg = findGroup(c.gids[i]); if (gg && gg.owner === slot) applyFormation(gg, c.form); }
      }
      else if (g && g.owner === slot) applyFormation(g, c.form);""")

# netCmd allow orderMulti for dead check
rep("if (c && (c.c === 'order' || c.c === 'all' || c.c === 'rally' || c.c === 'form') &&",
    "if (c && (c.c === 'order' || c.c === 'orderMulti' || c.c === 'all' || c.c === 'rally' || c.c === 'form') &&")

# 16. applySnapshot guest selection: local selGids is authoritative for own groups (never wiped or hijacked by host snapshot)
rep("    if (a[11] === mySlot && g.kind === 'player' && g.owner === mySlot){ selectedGid = g.id; snapHasMySel = true; }",
    "    /* guest 自己本地選擇為準，下面統一套用 selGids */")
rep("""  /* guest 本地單隊揀咗、房主快照又未標選中其他隊 → 保留本地 selectedGid（唔俾快照洗掉） */
  if (!snapHasMySel && selectedGid !== null){
    const fg = findGroup(selectedGid);
    if (fg && !fg.dead && fg.kind === 'player' && fg.owner === mySlot){
      for (let i = 0; i < groups.length; i++) groups[i].sel = (groups[i] === fg) ? mySlot : -1;
      fg.selected = true;
    } else selectedGid = null;
  } else if (selectedGid !== null && !findGroup(selectedGid)) selectedGid = null;""",
"""  /* guest 本地選擇權威：只保留仍然存活嘅己方兵團 id，完全唔俾快照嘅 a[11] 洗走或搶改選擇 */
  {
    const valid = [];
    for (let i = 0; i < selGids.length; i++){
      const fg = findGroup(selGids[i]);
      if (fg && !fg.dead && fg.kind === 'player' && fg.owner === mySlot) valid.push(fg.id);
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
  }""")

# init reset selGids
rep("  selectedGid = null; cmdDrag = null; drag = null; pinch = null; hitShake = 0;",
    "  selectedGid = null; selGids = []; cmdDrag = null; drag = null; pinch = null; hitShake = 0;")

# 17. updatePill & rules text
rep("  let txt = '★全選 · 撳目的地指揮';\n  if (selectedSquad()) txt = '撳目的地／敵城指揮 · 拖出陣線';",
    "  let txt = '★全選 · 撳目的地指揮';\n  const sels = selectedGroups();\n  if (sels.length > 1) txt = '已選 ' + sels.length + ' 隊 · 撳目的地全部一齊去';\n  else if (sels.length) txt = '撳目的地／敵城指揮 · 拖出陣線';")
s = s.replace('<div class="rule"><span class="ri">2</span><div><b>★全選集結</b>　一撳將全部兵集合做一隊並選中，再撳／拖目的地出軍；揀 <b>▦整齊／➤箭嘴／◯圓形</b> 排陣</div></div>',
              '<div class="rule"><span class="ri">2</span><div><b>★全選指揮</b>　一撳揀晒全部兵團，撳地全部一齊去同一點；撳單隊兵仔＝單選嗰隊；▦整齊／➤箭嘴／◯圓形排陣</div></div>', 1)

# 18. Keep test hooks informative (add selGids into __SELINFO)
rep("return { selectedGid: selectedGid, selIds: groups.filter(function(g){ return !g.dead && g.sel === mySlot; }).map(function(g){ return g.id; }),",
    "return { selectedGid: selectedGid, selGids: selGids.slice(), selIds: groups.filter(function(g){ return !g.dead && g.sel === mySlot; }).map(function(g){ return g.id; }),")

# removeGroup: only prune the removed group from selection, keep other selected groups selected
rep("  if (selectedGid === g.id) selectSquad(null);\n  g.dead = true;",
    "  if (selGids.indexOf(g.id) >= 0){ applyLocalSel(selGids.filter(function(x){ return x !== g.id; })); }\n  else if (selectedGid === g.id) selectSquad(null);\n  g.dead = true;")

assert 'snapHasMySel' in s  # declared earlier, now unused harmless; clean its declaration
s = s.replace("  let snapHasMySel = false;\n", "")

p.write_text(s, encoding='utf-8')
print('PATCH 13 APPLIED OK, length =', len(s))
