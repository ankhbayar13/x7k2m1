// Тоглоомд суулгасан горим (?game=1): өгөгдөл, дарах үйлдэл, камер бүгд тоглоомын (index.html) дэлхийн газрын зурагтай холбогдоно.
// Тоглоомын логик (wmTap, wmSheet, wmSend, тулаан) огт өөрчлөгдөхгүй: 3D нь зөвхөн дүрслэл. Холбоос: parent.W3D (world3d/bridge.js).
import * as THREE from 'three';
import { heightAt } from './world.js';
import { VIEW } from './controls.js';
import { fmt } from './countries.js';
import { addPlayerBase } from './cities.js';

const RT = { wood: ['🌲', 'Модны хаш'], meat: ['🦌', 'Ан агнуур'], gold: ['🪙', 'Алтны уурхай'], grain: ['🌾', 'Тариан талбай'] };
const TAN = 2 * Math.tan(21 * Math.PI / 180); // камерын fov 42°
const mmss = s => { s = Math.max(0, Math.round(s)); return Math.floor(s / 60) + ':' + String(s % 60).padStart(2, '0'); };

export function setupGame({ B, G, camera, ctl, cities, scene, groundAt }) {
  const root = document.getElementById('labels');
  const L = new Map(); // түлхүүр -> шошго
  const PB = new Map(); // тоглогчийн нутгийн 3D бүтэц
  const cityOf = {};
  for (const o of cities.list) { const c = o.c; if (c.kind === 'clan') cityOf['clan:' + c.ci] = o; else if (c.gid != null) cityOf[c.gid] = o; }
  const v3 = new THREE.Vector3();
  let sel = null;
  const home0 = { x: G.C.x, y: G.C.y };

  function mk(key) {
    const d = document.createElement('div'); d.className = 'lb'; d.style.display = 'none';
    const n = document.createElement('div'); n.className = 'n';
    const ic = document.createElement('span'), tx = document.createElement('span'); n.append(ic, tx);
    const p = document.createElement('div'); p.className = 'p';
    d.append(n, p); root.appendChild(d);
    const o = { key, d, ic, tx, p, pos: new THREE.Vector3(), vis: false, t0: null, t1: null, t2: null, cls: null, col: null, pri: 0, far: 1e9 };
    L.set(key, o); return o;
  }
  function set(o, ic, t1, t2, cls, col) {
    if (o.t0 !== ic) { o.ic.textContent = ic ? ic + ' ' : ''; o.t0 = ic; }
    if (o.col !== col) { o.ic.style.color = col || ''; o.col = col; }
    if (o.t1 !== t1) { o.tx.textContent = t1; o.t1 = t1; }
    if (o.t2 !== t2) { o.p.textContent = t2; o.p.style.display = t2 ? '' : 'none'; o.t2 = t2; }
    if (o.cls !== cls) { o.d.className = 'lb ' + cls; o.cls = cls; }
  }
  const lift = (x, y, k) => Math.max(heightAt(x, y), 0) + k;

  // ---- аян дайны зам (цуваа) ----
  const mg = new THREE.Group(); scene.add(mg);
  const MV = new Map();
  function march(m) {
    let o = MV.get(m.id);
    if (!o) {
      const g = new THREE.BufferGeometry().setFromPoints([new THREE.Vector3(), new THREE.Vector3()]);
      const atk = m.k !== 'gather' && m.k !== 'visit';
      const line = new THREE.Line(g, new THREE.LineDashedMaterial({ color: atk ? 0xff6a40 : 0xffd770, dashSize: 26, gapSize: 16, transparent: true, opacity: 0.9, depthTest: false }));
      line.renderOrder = 6; line.frustumCulled = false; mg.add(line);
      o = { line, lb: mk('m:' + m.id), atk }; MV.set(m.id, o);
    }
    o.m = m;
    const a = new THREE.Vector3(m.fx, lift(m.fx, m.fy, 10), m.fy), b = new THREE.Vector3(m.tx, lift(m.tx, m.ty, 10), m.ty);
    o.line.geometry.setFromPoints([a, b]); o.line.computeLineDistances();
    const left = m.k === 'gather' ? 2 * m.d + 20 - (Date.now() - m.t0) / 1000 : m.d - (Date.now() - m.t0) / 1000;
    set(o.lb, o.atk ? '⚔' : '🐎', '', left > 0 ? mmss(left) : '', 'march', '');
    o.lb.pri = 2e9; o.lb.far = 1e9; o.lb.kind = 'march';
  }
  function marchPos() {
    const now = Date.now();
    for (const o of MV.values()) {
      const m = o.m, el = (now - m.t0) / 1000; let p;
      if (m.k === 'gather' && el > m.d + 20) p = 1 - Math.min(1, (el - m.d - 20) / m.d); else p = Math.min(1, el / Math.max(1, m.d));
      const x = m.fx + (m.tx - m.fx) * p, y = m.fy + (m.ty - m.fy) * p;
      o.lb.pos.set(x, lift(x, y, 14), y);
    }
  }

  // ---- тоглоомын өгөгдлөөс шошго шинэчлэх ----
  function sync(D) {
    if (Math.hypot(D.C.x - home0.x, D.C.y - home0.y) > 60) { location.reload(); return; } // нутаг нүүсэн
    const seen = new Set();
    sel = D.sel;
    for (const q of D.clans) {
      const k = 'clan:' + q.i; seen.add(k); const o = L.get(k) || mk(k), city = cityOf[k];
      o.kind = 'clan'; o.ci = q.i; o.ex = q.hx; o.ey = q.hy; o.pri = 4000; o.far = 5200;
      o.pos.set(q.hx, (city ? city.top : lift(q.hx, q.hy, 30)) + 6, q.hy);
      set(o, '⚑', q.n, q.my ? 'Миний клан' : 'Клан', 'clan', q.c);
    }
    for (const e of D.ents) {
      const k = 'e:' + e.id; seen.add(k); const o = L.get(k) || mk(k), city = cityOf[e.id];
      o.kind = e.t; o.gid = e.id; o.ex = e.x; o.ey = e.y;
      const low = e.t === 'node' || e.t === 'chest' || e.t === 'yam';
      o.pos.set(e.x, (city ? city.top : lift(e.x, e.y, low ? 10 : 26)) + 6, e.y);
      const cd = e.cd ? ' · ⏳' + mmss(e.cd) : '';
      let ic = '', t1 = '', t2 = '', cls = '', col = '';
      if (e.t === 'city') { ic = '🏠'; t1 = 'Миний нутаг'; cls = 'home'; o.pri = 1e9; o.far = 1e9; }
      else if (e.t === 'kingdom') { t1 = e.n; t2 = '⚔ ' + fmt(e.p) + cd; o.pri = e.p; o.far = 1e9; }
      else if (e.t === 'camp') { ic = '☠'; t1 = e.hq && e.n ? e.n : 'Дээрэмчид'; t2 = 'Lv ' + e.lv + ' · ⚔ ' + fmt(e.p) + cd; cls = 'camp'; o.pri = e.hq ? 5e5 : e.lv; o.far = e.hq ? 1e9 : 2300; }
      else if (e.t === 'node') { const r = RT[e.rt] || ['⛏', 'Нөөц']; ic = r[0]; t1 = r[1]; t2 = 'Lv ' + e.lv + cd; cls = 'node'; o.pri = e.lv * 0.01; o.far = 1500; }
      else if (e.t === 'chest') { ic = '💎'; t1 = e.nm || 'Эрдэнэс'; cls = 'chest'; o.pri = 0.5; o.far = 2600; }
      else if (e.t === 'yam') { ic = '🐎'; t1 = e.n || 'Ям'; cls = 'yam'; o.pri = 0.3; o.far = 1800; }
      else { ic = e.nf ? '⛺' : '⚔'; t1 = e.n || 'Дайсан'; t2 = e.p ? '⚔ ' + fmt(e.p) + cd : ''; cls = 'foe'; col = e.c; o.pri = 3000; o.far = e.cwb ? 1e9 : 3200; }
      if (sel != null && String(sel) === String(e.id)) cls += ' sel';
      set(o, ic, t1, t2, cls, col);
    }
    const pseen = new Set();
    for (const e of D.pls || []) {
      const k = 'p:' + e.id; seen.add(k); pseen.add(k); const o = L.get(k) || mk(k);
      const sig = (e.df || []).join('.'), old = PB.get(k);
      if (!old || old.sig !== sig) { if (old && old.m) { scene.remove(old.m); old.m.geometry.dispose(); } PB.set(k, { m: addPlayerBase(scene, e.x, e.y, e.c, e.id, e.df), sig }); }
      o.kind = 'pl'; o.gid = null; o.ex = e.x; o.ey = e.y; o.pri = e.p * 0.001; o.far = 2400;
      o.pos.set(e.x, lift(e.x, e.y, 18) + 6, e.y);
      set(o, '', e.n, '⚔ ' + fmt(e.p), 'pl', e.c);
    }
    for (const [k, m] of PB) if (!pseen.has(k)) { if (m && m.m) { scene.remove(m.m); m.m.geometry.dispose(); } PB.delete(k); }
    const ms = new Set();
    for (const m of D.marches || []) { ms.add(m.id); seen.add('m:' + m.id); march(m); }
    for (const [id, o] of MV) if (!ms.has(id)) { mg.remove(o.line); o.line.geometry.dispose(); o.line.material.dispose(); MV.delete(id); }
    for (const [k, o] of L) if (!seen.has(k)) { o.d.remove(); L.delete(k); }
  }
  function pull() { try { sync(B.data()); } catch (e) { console.error('w3d sync', e); } }

  // ---- шошгыг дэлгэцэнд байрлуулах ----
  function labels() {
    marchPos();
    const placed = [];
    const order = [...L.values()].sort((a, b) => b.pri - a.pri);
    for (const o of order) {
      v3.copy(o.pos).project(camera);
      const camD = camera.position.distanceTo(o.pos), isSel = o.cls && o.cls.includes(' sel');
      let show = v3.z < 1 && Math.abs(v3.x) < 1.1 && Math.abs(v3.y) < 1.15;
      if (show && !isSel && camD > o.far) show = false;
      const sx = (v3.x * 0.5 + 0.5) * VIEW.w, sy = (-v3.y * 0.5 + 0.5) * VIEW.h;
      const s = THREE.MathUtils.clamp(1400 / camD, 0.62, 1.2) * (o.kind === 'city' ? 1.1 : o.kind === 'node' || o.kind === 'yam' || o.kind === 'chest' ? 0.85 : 1);
      if (show && o.kind !== 'march') {
        const w = (o.kind === 'node' ? 90 : 120) * s, h = 32 * s;
        for (const p of placed) if (Math.abs(p.x - sx) < (p.w + w) / 2 && Math.abs(p.y - sy) < (p.h + h) / 2) { show = isSel || o.kind === 'city'; break; }
        if (show) placed.push({ x: sx, y: sy, w, h });
      }
      if (show !== o.vis) { o.d.style.display = show ? 'block' : 'none'; o.vis = show; }
      if (show) o.d.style.transform = `translate(${sx.toFixed(1)}px,${sy.toFixed(1)}px) translate(-50%,-100%) scale(${s.toFixed(3)})`;
    }
  }

  // ---- камер <-> тоглоомын газрын зургийн харагдац (WMV) ----
  let lastW = null;
  const distOf = z => THREE.MathUtils.clamp(VIEW.h / (z * TAN), ctl.minD, ctl.maxD);
  function fromGame(V, fly) {
    const cx = V.x + V.cw / V.z / 2, cy = V.y + V.ch / V.z / 2, d = distOf(V.z);
    if (fly && (Math.hypot(cx - ctl.t.x, cy - ctl.t.z) > 600 || Math.abs(Math.log(d / ctl.dist)) > 0.7)) ctl.flyTo(cx, cy, d, { dur: 0.9 });
    else { ctl.anim = null; ctl.vel.set(0, 0); ctl.t.x = cx; ctl.t.z = cy; ctl.dist = d; }
  }
  function viewSync() {
    const V = B.view(); if (!V || !V.cw || !V.z) return;
    if (!lastW) fromGame(V, false);
    else if (Math.abs(V.x - lastW.x) > 0.5 || Math.abs(V.y - lastW.y) > 0.5 || Math.abs(V.z / lastW.z - 1) > 1e-3) fromGame(V, true);
    lastW = B.setView(ctl.t.x, ctl.t.z, 1 / ctl.scale()) || null;
  }

  // ---- дарах: тоглоомын өөрийн wmTap руу ----
  function onTap(sx, sy) {
    let best = null, bd = 1e9;
    for (const o of L.values()) {
      if (!o.vis || o.kind === 'march') continue; v3.copy(o.pos).project(camera);
      const x = (v3.x * 0.5 + 0.5) * VIEW.w, y = (-v3.y * 0.5 + 0.5) * VIEW.h;
      const d = Math.hypot(x - sx, y - (sy - 10)); if (d < bd) { bd = d; best = o; }
    }
    try {
      if (best && bd < 50) {
        if (best.kind === 'pl') { /* тоглогч: одоохондоо дарах үйлдэлгүй */ } else if (best.kind === 'clan') B.tapClan(best.ci); else B.tapEnt(best.gid);
        if (best.kind !== 'clan' && best.kind !== 'pl') ctl.flyTo(best.ex, best.ey + 20, ctl.dist, { dur: 0.7 }); // томруулахгүй, зөвхөн тийш нь шилжинэ
      } else {
        const g = groundAt(sx, sy);
        B.tapGround(g ? g.x : 1e7, g ? g.z : 1e7);
      }
    } catch (e) { console.error('w3d tap', e); }
    setTimeout(pull, 60);
  }

  pull();
  setInterval(pull, 1000);
  return { onTap, update() { viewSync(); labels(); } };
}
