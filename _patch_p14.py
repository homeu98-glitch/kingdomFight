import pathlib

d = pathlib.Path(__file__).parent
src = (d / 'src3d.tpl.bak_pre_p14').read_text(encoding='utf-8')

def rep(old, new, cnt=1):
    global src
    n = src.count(old)
    assert n == cnt, 'expected %d got %d for: %s' % (cnt, n, old[:90])
    src = src.replace(old, new)

# 1) multiKey helpers + applyFormation multi-aware + squad fields
rep('''function applyFormation(g, form){
  if (!g || g.dead || g.kind !== 'player') return;
  g.form = form;''',
'''function layoutMultiGroups(mk, formOverride){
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
  g.form = form;''')

rep("sel: -1, selected: false, homeRally: !!isHome",
    "sel: -1, selected: false, homeRally: !!isHome, multiKey: null, multiForm: null")

# 2) addSoldierToSquad: new unit starts with moveDone=false so it walks to its slot
rep('''  applyFormation(g, g.form);   /* 每次加人都重排整隊陣位，杜絕新舊方陣槽位重疊互相推撞 */
  return e;''',
'''  e.moveDone = false;
  applyFormation(g, g.form);   /* 每次加人都重排整隊（或全選聯合大陣）陣位，杜絕槽位重疊 */
  return e;''')

# 3) evolution: keep existing slots, only move units whose slot actually moved; respect multiKey
rep('''    e.group = g; e.x = z.x; e.z = z.z; e.gx = z.x; e.gz = z.z;
    e.offx = z.x - g.x; e.offz = z.z - g.z;
    e.mesh.position.set(e.x, GROUND, e.z);
    g.entities.push(e);
    applyFormation(g, g.form);
    for (let k = 0; k < g.entities.length; k++) if (g.entities[k].alive){ g.entities[k].moveDone = false; }
    g.arrived = false;''',
'''    e.group = g; e.x = z.x; e.z = z.z; e.gx = z.x; e.gz = z.z;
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
    g.arrived = false;''')

# 4) issueSquadOrder leaves multiKey; issueMultiOrder uses persistent multiKey + layoutMultiGroups
rep('''function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;''',
'''function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  clearMultiKeyOf(g);''')

rep('''  const all = [];
  for (let gi = 0; gi < gs.length; gi++){
    const g = gs[gi];
    for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive) all.push(g.entities[i]);
  }
  if (!all.length) return false;
  const form = myFormOf(gs[0].owner);
  const offs = all.map(function(e, i){ return formationOffset(i, form, all.length); });
  let mx = 0, mz = 0;
  for (let i = 0; i < offs.length; i++){ mx += offs[i].x; mz += offs[i].z; }
  mx /= offs.length; mz /= offs.length;''',
'''  const all = [];
  for (let gi = 0; gi < gs.length; gi++){
    const g = gs[gi];
    for (let i = 0; i < g.entities.length; i++) if (g.entities[i].alive) all.push(g.entities[i]);
  }
  if (!all.length) return false;
  const form = myFormOf(gs[0].owner);''')

rep('''  for (let gi = 0; gi < gs.length; gi++){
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
  }''',
'''  const mk = gs[0].multiKey || ('mk' + (nextMultiSeq++));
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
    for (let i = 0; i < g.entities.length; i++){ const e = g.entities[i]; e.target = null; e.atk = 0; }
  }
  layoutMultiGroups(mk, form);
  for (let i = 0; i < all.length; i++) all[i].moveDone = false;''')

rep('/* ================= 玩家手動指揮 ================= */',
    '/* ================= 玩家手動指揮 ================= */\nlet nextMultiSeq = 1;')

# 5) Wall helpers + tryMove same-faction pass-through + wall escape + slideMove wider detours + separateEntities wall guard
rep('''function tryMove(e, nx, nz){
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
  if (!e.devil && typeof walls !== 'undefined'){
    for (let wi = 0; wi < walls.length; wi++){
      const w = walls[wi];
      if (w.hp <= 0) continue;
      const dx = nx - w.x, dz = nz - w.z;
      const cs = Math.cos(w.rot || 0), sn = Math.sin(w.rot || 0);
      const lx = dx * cs - dz * sn, lz = dx * sn + dz * cs;   /* 同 mesh 嘅 rotation.y 方向一致 */
      if (Math.abs(lx) < 0.85 && Math.abs(lz) < 0.42) return false;
    }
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
}''',
'''function inWallBox(x, z, w){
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
  /* 魔皇體型巨大：小兵同城牆都擋唔住佢，否則落地俾召喚圈嘅兵圍住就行唔郁 */
  if (!e.devil){
    neighbors(nx, nz, _nb);
    for (let i = 0; i < _nb.length; i++){
      const o = _nb[i];
      if (o === e || !o.alive) continue;
      /* 同一玩家（同 faction）嘅兵唔硬性互擋：多隊全選一齊出城／轉向唔會喺城堡門口互頂死，重疊交俾軟性推開 */
      if (o.faction === e.faction) continue;
      const dx = nx - o.x, dz = nz - o.z;
      if (dx * dx + dz * dz < MOVE_MIN * MOVE_MIN) return false;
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
}''')

# detour / wall-following when marching to slot — judged by ACTUAL net displacement, not micro-step success
rep('''  const arriveTol = explicitMove ? 0.28 : 0.18;
  if (d > arriveTol){
    const mv = Math.min(d, spd * dt);
    const ok = slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
    e.face = Math.atan2(dx, dz);
    e.moving = ok ? 1 : 0;
    if (!ok && explicitMove && d < 1.1){ e.moveDone = true; e.moving = 0; }   /* 陣位俾同伴佔咗就企定，唔再無限互推 */''',
'''  const arriveTol = explicitMove ? 0.28 : 0.18;
  if (d > arriveTol){
    const step = Math.min(d, spd * dt), ux = dx / d, uz = dz / d;
    let ok = false;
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
    if (!ok && explicitMove && d < 1.1){ e.moveDone = true; e.moving = 0; }   /* 陣位俾同伴佔咗就企定，唔再無限互推 */''')

# spawnPlayerSoldier: never split squads merely because selected — home rally squad keeps accumulating until it leaves rally point
rep("""function spawnPlayerSoldier(slot, typeKey, elite){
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
  addSoldierToSquad(g, typeKey, elite);""",
"""function spawnPlayerSoldier(slot, typeKey, elite){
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
  addSoldierToSquad(g, typeKey, elite);""")

# Want-merge (select-all gathers and merges into ONE squad once units meet)
rep("homeRally: !!isHome, multiKey: null, multiForm: null",
    "homeRally: !!isHome, multiKey: null, multiForm: null, wantMerge: false")

rep("""      g.entities = g.entities.filter(function(e){ return !alive.includes(e); });
      if (!g.entities.length){""",
"""      g.entities = g.entities.filter(function(e){ return !alive.includes(e); });
      g.multiKey = null; g.wantMerge = false;
      if (!g.entities.length){""")

rep("""function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  clearMultiKeyOf(g);""",
"""function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  clearMultiKeyOf(g);
  g.wantMerge = false;""")

rep("""    case 'all': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const ids = [];
      for (let i = 0; i < groups.length; i++){
        const g = groups[i];
        if (g.kind === 'player' && !g.dead && g.owner === slot && g.entities.length){ g.sel = slot; ids.push(g.id); }
      }
      if (!ids.length){ if (slot === mySlot) Snd.deny(); return false; }
      if (slot === mySlot){ Snd.select(); say('★ <b>全選 ' + ids.length + ' 隊兵團</b>：撳目的地全部一齊去！'); }
      return true;""",
"""    case 'all': {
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
      return true;""")

rep("""function updateGroups(dt){
  const list = groups.slice();""",
"""let wantMergeAcc = 0;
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
          if (b && b !== a && !b.dead && Math.hypot(b.x - a.x, b.z - a.z) < 4.8) grp.push(b);
        }
        if (grp.length >= 2){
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
            const dGoal = Math.hypot(dest.x - a.x, dest.z - a.z);
            if (dGoal > 2.5){
              ng.order = { type: 'move', x: dest.x, z: dest.z };
              ng.orderPoint = { x: dest.x, z: dest.z };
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
    for (let i = 0; i < aliveGs.length; i++) aliveGs[i].sel = slot;
    if (slot === mySlot && ids.length) selectMultiGroups(ids);
  }
}
function updateGroups(dt){
  updateWantMerges(dt);
  const list = groups.slice();""")

rep("""    const valid = [];
    for (let i = 0; i < selGids.length; i++){
      const fg = findGroup(selGids[i]);
      if (fg && !fg.dead && fg.kind === 'player' && fg.owner === mySlot) valid.push(fg.id);
    }""",
"""    const valid = [];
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
    }""")

# test-only autoSpawn toggle hook
rep('''if (c.home && c.alive && humanSlots[c.id]) autoSpawnFromCity(c.id, c);''',
    '''if (c.home && c.alive && humanSlots[c.id] && !window.__noAutoSpawn) autoSpawnFromCity(c.id, c);''')
rep('''window.__WALLS = function(){''',
    '''window.__AUTO = function(on){ window.__noAutoSpawn = (on === false); };\nwindow.__WALLS = function(){''')

# separateEntities: never push units into walls
rep('''          if (a.devil && !b.devil){ b.x += ux * push * 2.6; b.z += uz * push * 2.6; }
          else if (b.devil && !a.devil){ a.x -= ux * push * 2.6; a.z -= uz * push * 2.6; }
          else { a.x -= ux * push; a.z -= uz * push; b.x += ux * push; b.z += uz * push; }''',
'''          const nax = a.x - ux * (a.devil ? 0 : push), naz = a.z - uz * (a.devil ? 0 : push);
          const nbx = b.x + ux * (b.devil ? 0 : push), nbz = b.z + uz * (b.devil ? 0 : push);
          if (!a.devil) pushEntitySafe(a, nax, naz); else pushEntitySafe(a, a.x, a.z);
          if (!b.devil) pushEntitySafe(b, nbx, nbz);''')

rep('''function separateEntities(){''',
'''function pushEntitySafe(e, nx, nz){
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
function separateEntities(){''')

# 6) updatePlayerEntity: move order = march to slot & hold formation; no endless chasing beyond walls; honest moving flag
rep('''  const explicitMove = (g.order && g.order.type === 'move' && !e.moveDone);
  let td = e.target ? Math.hypot(e.target.x - e.x, e.target.z - e.z) : Infinity;
  const dropDist = explicitMove ? Math.max(ERANGE, 1.5) : dlim * 1.4;
  if (e.target && (!e.target.alive || (e.target.invisT || 0) > 0 || td > dropDist)) e.target = null;
  if (!explicitMove && e.target && td > ERANGE){
    const nt = nearestHostile(e, dlim);
    if (nt && nt !== e.target){ e.target = nt; td = Math.hypot(nt.x - e.x, nt.z - e.z); }
  }
  if (!e.target) e.target = nearestHostile(e, explicitMove ? ERANGE * 0.92 : dlim);''',
'''  const isPlayerMoveOrder = !!(g.order && g.order.type === 'move');
  const explicitMove = (isPlayerMoveOrder && !e.moveDone);
  let td = e.target ? Math.hypot(e.target.x - e.x, e.target.z - e.z) : Infinity;
  /* 玩家行軍／駐守令：只打自己射程內嘅敵人，唔追射程外目標 → 到咗目的地就企得穩，唔會散開追敵卡喺城牆／人牆後 */
  const dropDist = isPlayerMoveOrder ? (ERANGE * 1.15) : dlim * 1.4;
  if (e.target && (!e.target.alive || (e.target.invisT || 0) > 0 || td > dropDist)) e.target = null;
  if (!isPlayerMoveOrder && e.target && td > ERANGE){
    const nt = nearestHostile(e, dlim);
    if (nt && nt !== e.target){ e.target = nt; td = Math.hypot(nt.x - e.x, nt.z - e.z); }
  }
  if (!e.target) e.target = nearestHostile(e, isPlayerMoveOrder ? ERANGE * 0.96 : dlim);''')

rep('''      if (!explicitMove) return;
    } else if (explicitMove){
      e.target = null;
    } else {
      const mv = Math.min(d - ERANGE * 0.92, spd * dt);
      slideMove(e, e.x + dx / d * mv, e.z + dz / d * mv);
      e.face = Math.atan2(dx, dz);
      e.moving = 1;
      return;
    }''',
'''      if (!explicitMove) return;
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
    }''')

# remove coin detour for player move orders (keep formation tight); non-move idle keeps small coin pickup
rep('''  if (!explicitMove && coins.length){
    const nc = nearestLandedCoin(e.x, e.z, 2.4);
    if (nc){ txc = nc.x; tzc = nc.z; }
  }''',
'''  if (!isPlayerMoveOrder && coins.length){
    const nc = nearestLandedCoin(e.x, e.z, 1.6);
    if (nc && Math.hypot(nc.x - op.x, nc.z - op.z) < 2.2){ txc = nc.x; tzc = nc.z; }
  }''')

# 7) bAll: remove 520ms long-press rally merge trap
rep('''let rallyTimer = null, rallyDid = false;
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
  Snd.ensure();''',
'''$('bAll').addEventListener('click', function(){
  Snd.ensure();''')

# 8) case 'rally': never merge squads — move ALL own squads to rally area as one non-overlapping formation
rep('''    case 'rally': {
      if (!cty || !cty.alive){ if (slot === mySlot) Snd.deny(); return false; }
      const list = allMyEntities(slot);
      if (!list.length){ if (slot === mySlot) Snd.deny(); return false; }
      gatherPlayerEntities(list, rallyOf(slot), true, myFormOf(slot));
      if (slot === mySlot){ Snd.rally(); say('⚑ <b>全軍集結</b>'); }
      return true;
    }''',
'''    case 'rally': {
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
    }''')

# 8.5) dedicated wall-box escape step at top of updatePlayerEntity (guarantees never stuck inside wall box)
rep("""  if (!e.devil && (e.atk || 0) > ATK_HIT_AT) return;   /* 只喺出招前搖定身；收招尾段照行得，唔再成隻兵凍結半秒 */""",
"""  if (!e.devil && (e.atk || 0) > ATK_HIT_AT) return;   /* 只喺出招前搖定身；收招尾段照行得，唔再成隻兵凍結半秒 */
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
  }""")

# 9) auto-match channel isolated from old online Patch 11 so local new build never joins old host
rep("autoCh = sb.channel('kfd_auto', { config: { broadcast: { self: false }, presence: { key: myCid } } });",
    "autoCh = sb.channel('kfd_auto_p14', { config: { broadcast: { self: false }, presence: { key: myCid } } });")

rep("window.__WALLS = function(){", "window.__TELEPORT = function(eid, x, z){ for (let i = 0; i < entities.length; i++) if (entities[i].eid === eid){ entities[i].x = x; entities[i].z = z; entities[i].moveDone = false; return true; } return false; };\nwindow.__WALLS = function(){")

# update bAll title tooltip (remove long-press advertise)
rep('title="全選所有兵 · 長按召集返主城"', 'title="全選所有兵團（唔合併），再撳目的地一齊去"')

# temporary probe hook for diagnosing tryMove rejection reasons
rep("window.__TELEPORT = function(eid, x, z){", """window.__PROBE4 = function(eid){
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
window.__TELEPORT = function(eid, x, z){""")


# merge radius widened to 7.2m: squads settled around one wide formation still count as met up
rep("if (b && b !== a && !b.dead && Math.hypot(b.x - a.x, b.z - a.z) < 4.8) grp.push(b);",
    "if (b && b !== a && !b.dead && Math.hypot(b.x - a.x, b.z - a.z) < 7.2) grp.push(b);")

# player move order = go to that ground point; attack ONLY when explicitly tapping enemy/city (no secondary snapOrderTarget hijack)
rep("  const t = explicit || (hasDevil ? null : snapOrderTarget(wx, wz, g.owner));",
    "  const t = explicit || null;   /* 撳地就係去嗰點，唔再被附近敵軍強行轉做攻擊令 */")
rep("""  if (!t){
    let hasDevil = false;
    for (let i = 0; i < all.length; i++) if (all[i].devil) hasDevil = true;
    t = hasDevil ? null : snapOrderTarget(wx, wz, gs[0].owner);
  }""",
"""  /* 全選多隊同樣：只有明確撳中敵人／敵城（explicit）先攻擊，唔好擅自轉目標 */""")

# test-only evolution pause hook
rep("function updateEvos(dt){\n  evoScanAcc += dt;", "function updateEvos(dt){\n  if (window.__noEvo) return;\n  evoScanAcc += dt;")
rep("window.__AUTO = function(on){", "window.__EVO = function(on){ window.__noEvo = (on === false); };\nwindow.__AUTO = function(on){")

# Host-authoritative guard: while a squad is in select-all gather-merge state (wantMerge), ANY move order aimed at it
# must be applied to ALL wantMerge squads of that owner — prevents partial-squad orders splitting the merge group.
rep("""    case 'order': {
      if (!cty || !cty.alive) return false;
      const g = findGroup(c.gid);
      if (!g || g.dead || g.kind !== 'player' || g.owner !== slot) return false;
      return issueSquadOrder(g, c.x, c.z, c.explicit || null);""",
"""    case 'order': {
      if (!cty || !cty.alive) return false;
      const g = findGroup(c.gid);
      if (!g || g.dead || g.kind !== 'player' || g.owner !== slot) return false;
      if (g.wantMerge){
        const allW = [];
        for (let i = 0; i < groups.length; i++){ const w = groups[i]; if (w.kind === 'player' && !w.dead && w.owner === slot && w.wantMerge) allW.push(w); }
        if (allW.length > 1){ issueMultiOrder(allW, c.x, c.z, c.explicit || null); for (let i = 0; i < allW.length; i++) allW[i].wantMerge = true; return true; }
      }
      return issueSquadOrder(g, c.x, c.z, c.explicit || null);""")

# updateWantMerges: keep g.sel consistent — only currently gathering squads keep sel=slot, other own squads cleared
rep("""    const ids = aliveGs.map(function(g){ return g.id; });
    const slot = aliveGs[0] ? aliveGs[0].owner : -1;
    for (let i = 0; i < aliveGs.length; i++) aliveGs[i].sel = slot;""",
"""    const ids = aliveGs.map(function(g){ return g.id; });
    const slot = aliveGs[0] ? aliveGs[0].owner : -1;
    if (slot >= 0) for (let i = 0; i < groups.length; i++){ const og = groups[i]; if (og.owner === slot && og.kind === 'player') og.sel = (og.wantMerge || aliveGs.indexOf(og) >= 0) ? slot : -1; }""")

# Authoritative wantMerge protection at the lowest command layer (covers order, orderMulti, single->multi fallback):
# While squads are gathering to merge, no order aimed at one/some of them may split off a subset or cancel gather on the rest.
rep('title="全選所有兵團（唔合併），再撳目的地一齊去"', 'title="全選所有兵：行到一齊自動合成一隊"')

rep("""function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  clearMultiKeyOf(g);
  g.wantMerge = false;""",
"""function issueSquadOrder(g, wx, wz, explicit){
  if (!g || g.dead || g.kind !== 'player') return false;
  if (g.wantMerge){
    const allW = wantMergeSquadsOf(g.owner);
    if (allW.length > 1){ const ok = issueMultiOrder(allW, wx, wz, explicit); for (let i = 0; i < allW.length; i++) allW[i].wantMerge = true; return ok; }
  }
  clearMultiKeyOf(g);
  g.wantMerge = false;""")

rep("""function issueMultiOrder(gs, wx, wz, explicit){
  gs = gs.filter(function(g){ return g && !g.dead && g.kind === 'player'; });
  if (!gs.length) return false;
  if (gs.length === 1) return issueSquadOrder(gs[0], wx, wz, explicit);""",
"""function wantMergeSquadsOf(owner){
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
  }""")

rep("""  orderFocus = (t && targetPoint(t)) ? { target: t, until: performance.now() + 6000 } : null;
  ringFx(opx, opz, t ? 0xff5b6e : 0xffe066, 1.6, 0.35);
  if (gs[0].owner === mySlot) Snd.go();
  return true;
}""",
"""  if (wmOwner >= 0) for (let i = 0; i < gs.length; i++) gs[i].wantMerge = true;
  orderFocus = (t && targetPoint(t)) ? { target: t, until: performance.now() + 6000 } : null;
  ringFx(opx, opz, t ? 0xff5b6e : 0xffe066, 1.6, 0.35);
  if (gs[0].owner === mySlot) Snd.go();
  return true;
}""")

rep("""      for (let i = 0; i < ids.length; i++){
        const g = findGroup(ids[i]);
        if (g && !g.dead && g.kind === 'player' && g.owner === slot) gs.push(g);
      }
      return issueMultiOrder(gs, c.x, c.z, c.explicit || null);""",
"""      for (let i = 0; i < ids.length; i++){
        const g = findGroup(ids[i]);
        if (g && !g.dead && g.kind === 'player' && g.owner === slot && gs.indexOf(g) < 0) gs.push(g);
      }
      /* 全選聚合期間：guest 手上可能仲係舊 gid（部分隊已喺房主合併），補齊所有 wantMerge 隊一齊行 */
      const allW = wantMergeSquadsOf(slot);
      if (allW.length){ for (let i = 0; i < allW.length; i++) if (gs.indexOf(allW[i]) < 0) gs.push(allW[i]); }
      const ok = issueMultiOrder(gs, c.x, c.z, c.explicit || null);
      if (allW.length) for (let i = 0; i < allW.length; i++) allW[i].wantMerge = true;
      return ok;""")

# Never let a later merge overwrite a newer player destination with an older gather-center orderPoint:
# stamp every issued order with timestamp, and merged squad always inherits the most recent goal among all merged squads.
rep("""    if (Math.hypot(wx - rp.x, wz - rp.z) > 2.6) g.homeRally = false;
    ringFx(wx, wz, 0xffe066, 1.4, 0.35);
  }
  g.state = 'march'; g.arrived = false;""",
"""    if (Math.hypot(wx - rp.x, wz - rp.z) > 2.6) g.homeRally = false;
    ringFx(wx, wz, 0xffe066, 1.4, 0.35);
  }
  g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };
  g.state = 'march'; g.arrived = false;""")

rep("""    g.state = 'march'; g.arrived = false;
    for (let i = 0; i < g.entities.length; i++){ const e = g.entities[i]; e.target = null; e.atk = 0; }
  }""",
"""    g.state = 'march'; g.arrived = false;
    g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };
    for (let i = 0; i < g.entities.length; i++){ const e = g.entities[i]; e.target = null; e.atk = 0; }
  }""")

rep("""        if (grp.length >= 2){
          const alive = [];""",
"""        if (grp.length >= 2){
          let bestGoal = null;
          for (let k = 0; k < grp.length; k++){ const lg = grp[k].lastGoal; if (lg && (!bestGoal || lg.t > bestGoal.t)) bestGoal = lg; }
          const alive = [];""")

rep("""            ng.multiKey = null; ng.wantMerge = true; ng.homeRally = false;
            const dGoal = Math.hypot(dest.x - a.x, dest.z - a.z);
            if (dGoal > 2.5){
              ng.order = { type: 'move', x: dest.x, z: dest.z };
              ng.orderPoint = { x: dest.x, z: dest.z };
              ng.arrived = false;
              for (let m = 0; m < ng.entities.length; m++) ng.entities[m].moveDone = false;
            }""",
"""            ng.multiKey = null; ng.wantMerge = true; ng.homeRally = false;
            const gx = bestGoal ? bestGoal.x : dest.x, gz = bestGoal ? bestGoal.z : dest.z;
            ng.lastGoal = bestGoal || { x: gx, z: gz, type: 'move', target: null, t: performance.now() };
            const dGoal = Math.hypot(gx - ng.x, gz - ng.z);
            ng.orderPoint = { x: gx, z: gz };
            if (bestGoal && bestGoal.type === 'attack' && bestGoal.target){ ng.order = { type: 'attack', target: bestGoal.target }; ng.target = bestGoal.target; }
            else { ng.order = { type: 'move', x: gx, z: gz }; ng.target = null; }
            if (dGoal > 1.5){
              ng.arrived = false;
              for (let m = 0; m < ng.entities.length; m++) ng.entities[m].moveDone = false;
            }""")

# Fix A: when an attack target becomes invalid, continue marching to the ground point the player originally tapped
# (never park at current centroid, which froze gathering squads at scattered positions forever).
rep("""  g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };
  g.state = 'march'; g.arrived = false;""",
"""  g.groundGoal = { x: wx, z: wz };
  g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };
  g.state = 'march'; g.arrived = false;""")

rep("""    g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };""",
"""    g.groundGoal = { x: wx, z: wz };
    g.lastGoal = { x: g.orderPoint.x, z: g.orderPoint.z, type: g.order.type, target: g.target || null, t: performance.now() };""")

rep("""  if (g.order.type === 'attack' && g.target){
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
    }""",
"""  if (g.order.type === 'attack' && g.target){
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
    }""")

# Fix B: cancel avoid tangent when it points away from target slot (prevents orbiting away from a reachable slot)
rep("""    if ((e.avoidT || 0) > 0){
      /* 沿固定世界方向向量繞行""",
"""    if ((e.avoidT || 0) > 0 && (ux * (e.avoidVX || 1) + uz * (e.avoidVZ || 0)) < -0.15) e.avoidT = 0;
    if ((e.avoidT || 0) > 0){
      /* 沿固定世界方向向量繞行""")

# Fix C (root cause of "first wave fine, later waves frozen & NPCs frozen"):
# AI spawnOne emits 1-unit march groups and never merges them once >1.7m from home city -> hundreds of 1-man
# groups crowd around cities in a permanent shooting pile, and their cross-faction 0.5m hard body collision forms an
# impenetrable ring around the player's rally point. Fix:
# (1) auto-merge nearby same-owner same-target march groups into cohesive squads every 0.6s;
# (2) player explicit move orders pass through unit bodies (only enemy walls/edges block), soft separation handles spacing;
# (3) non-player body hard-block radius reduced from 0.5 to 0.3 so NPC crowds don't gridlock solid.
rep("""function tryMove(e, nx, nz){
  /* 魔皇體型巨大：小兵同城牆都擋唔住佢，否則落地俾召喚圈嘅兵圍住就行唔郁 */
  if (!e.devil){
    neighbors(nx, nz, _nb);
    for (let i = 0; i < _nb.length; i++){
      const o = _nb[i];
      if (o === e || !o.alive) continue;
      /* 同一玩家（同 faction）嘅兵唔硬性互擋：多隊全選一齊出城／轉向唔會喺城堡門口互頂死，重疊交俾軟性推開 */
      if (o.faction === e.faction) continue;
      const dx = nx - o.x, dz = nz - o.z;
      if (dx * dx + dz * dz < MOVE_MIN * MOVE_MIN) return false;
    }
  }""",
"""function tryMove(e, nx, nz){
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
  }""")

rep("""function updateGroups(dt){
  updateWantMerges(dt);""",
"""let marchMergeAcc = 0;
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
  mergeNearbyMarchGroups(dt);""")

# Tighten findTapEnemy radius so tapping ground near an enemy does NOT hijack a move order into chasing that enemy group;
# only a direct tap on an enemy group banner / enemy city orders an attack (matches user rule: 撳地=去嗰點, 撳敵=攻擊).
rep("""function findTapEnemy(wx, wz){
  let best = null, bd = 1.65 * SC;""",
"""function findTapEnemy(wx, wz){
  let best = null, bd = 1.1 * SC;""")
rep("""  if (best) return best;
  bd = 1.35 * SC;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.owner < 0 || g.owner === mySlot || g.kind === 'defend') continue;""",
"""  if (best) return best;
  bd = 0.6 * SC;
  for (let i = 0; i < groups.length; i++){
    const g = groups[i];
    if (g.dead || g.owner < 0 || g.owner === mySlot || g.kind === 'defend') continue;""")

rep("window.__MOVEPROBE = function(slot){",
"""window.__UNITDBG = function(eid){ for (let i = 0; i < entities.length; i++) if (entities[i].eid === eid){ const e = entities[i]; return { x: e.x, z: e.z, offx: e.offx, offz: e.offz, md: e.moveDone, avT: e.avoidT, avX: e.avoidVX, avZ: e.avoidVZ, sh: e.shrinkT, st: e.stunT, sl: e.slipT, frz: e.frozen, atk: e.atk, cd: e.cd, gs: e.group && e.group.state, hr: e.group && e.group.homeRally, nV: e._navX, nT: e._navT }; } return null; };
window.__MOVEPROBE = function(slot){""")
# Fix D (root cause of later batches frozen at rally): symmetric separation push against packed stationary bodies
# cancels each marching unit's tiny per-frame step (equilibrium at d≈0.48m, position frozen for 15+s while moving=1).
# Solution: marching units get separation priority — stationary neighbors get pushed aside to yield way, marcher is NOT pushed back.
_old_sep = src[src.index("function separateEntities(){"):src.index("let wantMergeAcc = 0;")]
_new_sep = """function marchingPrio(u){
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

"""
rep(_old_sep, _new_sep)

# ROOT CAUSE FIX: inside updateEntities loop, NPC attack windup wrote `return` instead of `continue`,
# terminating the whole entity loop early whenever any earlier-index NPC was mid-swing. Later-index units (later waves & NPCs) starved of updates.
rep("    if ((e.atk || 0) > ATK_HIT_AT) return;   /* 只鎖前搖，唔鎖收招 */",
    "    if ((e.atk || 0) > ATK_HIT_AT){ e.moving = 0; continue; }   /* 只鎖呢隻兵嘅前搖，用 continue 唔好 return 成個 updateEntities */")

(d / 'src3d.tpl').write_text(src, encoding='utf-8')
print('Patch 14 applied OK, size =', len(src))
