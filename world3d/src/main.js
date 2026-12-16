// Тал нутгийн хаан — Дэлхийн 3D газрын зураг (демо)
import * as THREE from 'three';
import { W, loadWorld, heightAt, countryAt } from './world.js';
import { Terrain, U } from './terrain.js';
import { buildWater } from './water.js';
import { Sky } from './sky.js';
import { MapControls, VIEW, toStage } from './controls.js';
import { ALL, ALLX, HOME, TY, fmt, playerTier, TIER_NAME, applyGame } from './countries.js';
import { setupGame } from './game.js';
import { buildCities } from './cities.js';
import { buildExtras, buildArmy } from './extras.js';
import { buildLife } from './life.js';
import { buildOwned, buildMinimap, buildSeasons, SEASONS } from './hud.js';

const $ = id => document.getElementById(id);
const stage = $('stage');
const Q = new URLSearchParams(location.search);
const bar = $('bar').firstElementChild, prog = v => { bar.style.width = Math.round(v * 100) + '%'; };
const tick = () => new Promise(r => requestAnimationFrame(() => r()));
// Тоглоомд суулгасан горим: тоглоомын index.html дотор iframe-ээр нээгдэнэ (world3d/bridge.js)
const GAME = Q.has('game');
const B = GAME ? (() => { try { return window.parent !== window ? window.parent.W3D : null; } catch (e) { return null; } })() : null;
if (GAME) document.body.classList.add('game');

function layout() {
  const iw = innerWidth, ih = innerHeight;
  VIEW.rot = !GAME && ih > iw && !Q.has('portrait'); // тоглоомд хэвтээ болгохыг тоглоом өөрөө хийнэ
  VIEW.w = VIEW.rot ? ih : iw; VIEW.h = VIEW.rot ? iw : ih;
  Object.assign(stage.style, VIEW.rot
    ? { width: VIEW.w + 'px', height: VIEW.h + 'px', left: iw + 'px', top: '0px', transformOrigin: '0 0', transform: 'rotate(90deg)' }
    : { width: iw + 'px', height: ih + 'px', left: '0px', top: '0px', transform: 'none' });
}

let quality = 1;
async function main() {
  if (GAME && !B) throw new Error('тоглоомтой холбогдсонгүй');
  layout();
  const renderer = new THREE.WebGLRenderer({ antialias: true, powerPreference: 'high-performance' });
  const maxPR = Math.min(devicePixelRatio || 1, 2);
  let pr = Q.has('pr') ? +Q.get('pr') : maxPR; renderer.setPixelRatio(pr);
  renderer.setSize(VIEW.w, VIEW.h);
  renderer.toneMapping = THREE.ACESFilmicToneMapping; renderer.toneMappingExposure = 1;
  renderer.shadowMap.enabled = true; renderer.shadowMap.type = THREE.PCFShadowMap;
  stage.insertBefore(renderer.domElement, stage.firstChild);
  renderer.domElement.addEventListener('webglcontextlost', e => { e.preventDefault(); if (B) B.fail('webgl context lost'); });
  const scene = new THREE.Scene();
  const fovFor = () => !GAME && VIEW.h > VIEW.w * 1.2 ? 58 : 42; // босоо дэлгэцэд илүү өргөн харагдана
  const camera = new THREE.PerspectiveCamera(fovFor(), VIEW.w / VIEW.h, 1, 40000);

  await loadWorld('data/', v => prog(v * 0.6), GAME ? '?v=' + encodeURIComponent(Q.get('v') || '1') : ''); await tick();
  const sky = new Sky(scene, renderer);
  const terrain = new Terrain(scene); prog(0.68); await tick();
  buildWater(scene); prog(0.74); await tick();
  let G = null;
  if (GAME) { G = B.data(); applyGame(G); }
  const cities = buildCities(scene); prog(0.88); await tick();
  const life = buildLife(scene, cities); prog(0.97); await tick();
  const extras = buildExtras(scene, cities, GAME, G ? G.ents.map(e => [e.x, e.y, 70]) : []); await tick();
  const army = GAME ? null : buildArmy(scene); // тоглоомд жагсаал тоглоомын өөрийнх (game.js)
  const owned = buildOwned(GAME ? [] : [66, 65]); // демо: Хэрэйд, Мэргид эзлэгдсэн; тоглоомд тоглоомын хадгалсан ялалтаас

  { const pts = ALLX.concat(G ? G.ents : []), xs = pts.map(c => c.x), zs = pts.map(c => c.y), pad = 90; // бүх улс, клан, бааз руу хүрэх хязгаар
    W.reach = { x0: Math.min(...xs) - pad, x1: Math.max(...xs) + pad, z0: Math.min(...zs) - pad, z1: Math.max(...zs) + pad }; }
  const ctl = new MapControls(camera, renderer.domElement);
  ctl.t.set(HOME.x, 0, HOME.y); ctl.dist = 2600;
  if (Q.has('cam')) { const [x, z, d, yaw, tilt] = Q.get('cam').split(',').map(Number); ctl.t.set(x, 0, z); ctl.dist = d; ctl.yaw = (yaw || 0) * Math.PI / 180; ctl.tilt = tilt || 0; }
  if (Q.has('tod')) for (let i = 0; i < +Q.get('tod'); i++) { sky.next(); sky.t = 0.9999; }

  // ---- шошго ----
  const lbRoot = $('labels');
  const labels = GAME ? [] : ALLX.map(c => {
    const d = document.createElement('div'); d.className = 'lb' + (c.home ? ' home' : '') + (c.kind ? ' ' + c.kind : ''); d.style.display = 'none';
    if (c.kind === 'clan') d.innerHTML = `<div class="n"><span style="color:${c.c}">⚑</span> ${c.n}</div><div class="p">Клан</div>`;
    else if (c.kind === 'player') d.innerHTML = `<div class="n"><span style="color:${c.c}">⚑</span> ${c.n}</div><div class="p">Lv ${c.lv} · ⚔ ${fmt(c.p)}</div>`;
    else if (c.kind === 'camp') d.innerHTML = `<div class="n">☠ Дээрэмчид</div><div class="p">Lv ${c.lv} · ⚔ ${fmt(c.p)}</div>`;
    else d.innerHTML = `<div class="n">${c.home ? '🏠 ' : ''}${c.n}</div>` + (c.home ? '' : `<div class="p">⚔ ${fmt(c.p)}</div>`);
    lbRoot.appendChild(d);
    const city = cities.byId[c.id];
    return { c, d, pos: new THREE.Vector3(c.x, (city ? city.top : heightAt(c.x, c.y) + 40) + 6, c.y), vis: false, w: 0, h: 0 };
  });
  const v3 = new THREE.Vector3();
  let sel = -1;
  function updateLabels() {
    const placed = [{ x: 95, y: 44, w: 200, h: 70 }], dist = ctl.dist;
    const pri = c => c.home ? 1e9 : c.kind === 'clan' ? 4000 : c.kind === 'player' ? 3000 + c.lv : c.kind === 'camp' ? c.lv : c.p;
    const order = labels.slice().sort((a, b) => pri(b.c) - pri(a.c));
    for (const L of order) {
      v3.copy(L.pos).project(camera);
      const camD = camera.position.distanceTo(L.pos);
      let show = v3.z < 1 && Math.abs(v3.x) < 1.1 && Math.abs(v3.y) < 1.15;
      if (show && !L.c.home && (v3.x * 0.5 + 0.5) * VIEW.w > VIEW.w - 70) show = false;
      if (show && L.c.id !== sel && (L.c.kind === 'camp' && camD > 2300 || L.c.kind === 'player' && camD > 3200 || L.c.kind === 'clan' && camD > 5200)) show = false;
      const sx = (v3.x * 0.5 + 0.5) * VIEW.w, sy = (-v3.y * 0.5 + 0.5) * VIEW.h;
      const s = THREE.MathUtils.clamp(1400 / camD, 0.62, 1.25) * (L.c.home ? 1.1 : 1);
      if (show) {
        const w = 120 * s, h = 34 * s;
        for (const p of placed) if (Math.abs(p.x - sx) < (p.w + w) / 2 && Math.abs(p.y - sy) < (p.h + h) / 2) { show = L.c.id === sel || L.c.home; break; }
        if (show) placed.push({ x: sx, y: sy, w, h });
      }
      if (show !== L.vis) { L.d.style.display = show ? 'block' : 'none'; L.vis = show; }
      if (show) {
        L.d.style.transform = `translate(${sx.toFixed(1)}px,${sy.toFixed(1)}px) translate(-50%,-100%) scale(${s.toFixed(3)})`;
        const pw = L.d.children[1]; if (pw) pw.style.display = dist < 6000 || L.c.id === sel ? 'block' : 'none';
      }
    }
  }

  // ---- товч ----
  const toast = msg => { const t = $('toast'); t.textContent = msg; t.style.opacity = 1; clearTimeout(t._h); t._h = setTimeout(() => t.style.opacity = 0, 1400); };
  $('zi').onclick = () => { ctl.anim = null; ctl.zoomAt(1 / 1.6); };
  $('zo').onclick = () => { ctl.anim = null; ctl.zoomAt(1.6); };
  $('home').onclick = () => { hidePop(); ctl.flyTo(HOME.x, HOME.y, 420, { yaw: 0.35, tilt: 0 }); };
  $('north').onclick = () => ctl.flyTo(ctl.t.x, ctl.t.z, ctl.dist, { yaw: 0, tilt: 0, dur: 0.8 });
  $('bord').onclick = () => { const on = U.uBorder.value < 0.5; U.uBorder.value = on ? 1 : 0; $('bord').classList.toggle('off', !on); toast(on ? 'Хил: харуулна' : 'Хил: нуусан'); };
  $('tod').onclick = () => { const n = sky.next(); $('tod').textContent = { 'Өдөр': '☀️', 'Үдэш': '🌇', 'Шөнө': '🌙', 'Өглөө': '🌅' }[n]; toast(n); };

  // ---- улирал ----
  const sBtn = document.createElement('button'); sBtn.id = 'season'; sBtn.setAttribute('aria-label', 'Улирал'); $('tod').after(sBtn);
  const sq = Q.get('season'), s0 = Math.max(0, SEASONS.findIndex((x, i) => String(i) === sq || x.n === sq));
  const seasons = buildSeasons(s0, S => { sBtn.textContent = S.ic; toast(S.ic + ' ' + S.n); });
  sBtn.textContent = SEASONS[s0].ic; sBtn.onclick = () => seasons.next();

  // ---- улс сонгох ----
  function showPop(c) {
    sel = c.id; labels.forEach(L => L.d.classList.toggle('sel', L.c.id === sel));
    const el = $('pop');
    if (c.kind === 'clan') {
      el.innerHTML = `<div class="hd"><div class="ic" style="background:${c.c}">⚑</div><div><h3>${c.n} клан</h3>
        <div class="r">Кланы нутаг</div><div class="r">Долоо хоног бүр өөр клантай дайтна</div></div></div>
        <div class="bt"><button class="g" id="pc">Хаах</button></div>`;
    } else if (c.kind === 'player') {
      const T = playerTier(c.lv);
      el.innerHTML = `<div class="hd"><div class="ic" style="background:${c.c}">⚑</div><div><h3>${c.n} · Lv ${c.lv}</h3>
        <div class="r">Тоглогч · ${c.cl} клан</div><div class="r">Хот: <b>${TIER_NAME[T]}</b> · Хүч: <b>${fmt(c.p)}</b></div>
        <div class="r" style="opacity:.8;font-size:12px">Түвшин ахих тусам хот нь томорно</div></div></div>
        <div class="bt"><button id="atk">⚔ Дайрах</button><button class="g" id="pc">Хаах</button></div>`;
    } else if (c.kind === 'camp') {
      el.innerHTML = `<div class="hd"><div class="ic" style="background:#2a1e14">☠</div><div><h3>Дээрэмчдийн бааз · Lv ${c.lv}</h3>
        <div class="r">Дайсны хүч: <b>${fmt(c.p)}</b></div></div></div>
        <div class="bt"><button id="atk">⚔ Дайрах</button><button class="g" id="pc">Хаах</button></div>`;
    } else if (c.home) {
      el.innerHTML = `<div class="hd"><img src="data/kg/mn.webp" alt=""><div><h3>🏠 Миний нутаг</h3><div class="r">Монгол нутгийн төв</div></div></div>
        <div class="bt"><button class="g" id="pc">Хаах</button></div>`;
    } else if (owned.has(c.id)) {
      el.innerHTML = `<div class="hd"><img src="data/kg/${c.kg}.webp" alt=""><div><h3>${c.n}</h3>
        <div class="r" style="color:#ffd770"><b style="color:#ffd770">🏳 Таны эзэлсэн нутаг</b></div><div class="r">Голлох цэрэг: <b>${TY[c.ty] || c.ty}</b></div></div></div>
        <div class="bt"><button class="g" id="pc">Хаах</button></div>`;
    } else {
      el.innerHTML = `<div class="hd"><img src="data/kg/${c.kg}.webp" alt=""><div><h3>${c.n}</h3>
        <div class="r">Хүч: <b>${fmt(c.p)}</b></div><div class="r">Голлох цэрэг: <b>${TY[c.ty] || c.ty}</b></div></div></div>
        <div class="bt"><button id="atk">⚔ Дайрах</button><button class="g" id="pc">Хаах</button></div>`;
    }
    el.style.display = 'block'; $('pc').onclick = hidePop;
    if ($('atk')) $('atk').onclick = () => attack(c);
    const city = cities.byId[c.id];
    ctl.flyTo(c.x, c.y + 20, ctl.dist, { tilt: 0 }); // дарахад томруулахгүй, зөвхөн тийш нь шилжинэ
  }
  // ---- дайрах: Миний нутгаас цэрэг хөдөлнө (демо) ----
  let follow = false;
  const armyLb = document.createElement('div'); armyLb.className = 'lb home'; armyLb.style.display = 'none'; armyLb.innerHTML = '<div class="n">⚔ Миний цэрэг</div>'; lbRoot.appendChild(armyLb);
  function attack(c) {
    const city = cities.byId[c.id];
    if (!army.start(HOME.x, HOME.y, c, city ? city.sc : 1)) { toast('Зам олдсонгүй'); return; }
    hidePop(); toast('⚔ Цэрэг ' + (c.kind === 'camp' ? 'дээрэмчдийн бааз' : c.n) + ' руу хөдөллөө');
    ctl.flyTo(HOME.x, HOME.y, ctl.dist, { tilt: 0 }); follow = true; army.targetName = c.kind === 'camp' ? 'Дээрэмчдийн бааз' : c.n; army.targetId = c.kind ? -1 : c.id;
  }
  renderer.domElement.addEventListener('pointerdown', () => { follow = false; });
  function hidePop() { $('pop').style.display = 'none'; sel = -1; labels.forEach(L => L.d.classList.remove('sel')); }
  const game = GAME ? setupGame({ B, G, camera, ctl, cities, scene, owned, groundAt: (sx, sy) => { const r = new THREE.Raycaster(); r.setFromCamera(new THREE.Vector2(sx / VIEW.w * 2 - 1, -(sy / VIEW.h) * 2 + 1), camera); return raycastTerrain(r.ray); } }) : null;
  if (game) ctl.onTap = game.onTap;
  else ctl.onTap = (sx, sy) => {
    // эхлээд шошго/хот дээр дарсан эсэх
    let best = null, bd = 1e9;
    for (const L of labels) {
      if (!L.vis) continue; v3.copy(L.pos).project(camera);
      const x = (v3.x * 0.5 + 0.5) * VIEW.w, y = (-v3.y * 0.5 + 0.5) * VIEW.h;
      const d = Math.hypot(x - sx, y - (sy - 10)); if (d < bd) { bd = d; best = L.c; }
    }
    if (best && bd < 55) return showPop(best);
    // газар дээр дарвал тэр нутгийн улс
    const ray = new THREE.Raycaster(); ray.setFromCamera(new THREE.Vector2(sx / VIEW.w * 2 - 1, -(sy / VIEW.h) * 2 + 1), camera);
    const hit = raycastTerrain(ray.ray);
    if (hit) { const id = countryAt(hit.x, hit.z); if (id >= 0) return showPop(ALL[id]); }
    hidePop();
  };
  function raycastTerrain(r) {
    const p = new THREE.Vector3(); const step = Math.max(ctl.dist * 0.004, 2);
    for (let t = 0; t < ctl.dist * 4; t += step) {
      r.at(t, p); const h = Math.max(heightAt(p.x, p.z), 0);
      if (p.y <= h) return p;
    }
    return null;
  }

  const mini = buildMinimap(stage, ctl, camera, owned, HOME, () => army && army.active() ? army.head : null,
    (x, z, first) => { follow = false; if (first) ctl.flyTo(x, z, ctl.dist, { tilt: 0, dur: 0.45, hop: 0 }); else { ctl.anim = null; ctl.t.set(x, 0, z); } }, GAME);
  addEventListener('resize', () => { layout(); renderer.setSize(VIEW.w, VIEW.h); camera.aspect = VIEW.w / VIEW.h; camera.fov = fovFor(); camera.updateProjectionMatrix(); });

  // ---- гүйцэтгэл: FPS-ээс хамаарч нягтралыг тааруулна ----
  let acc = 0, frames = 0, lastT = performance.now(), adaptT = 0;
  const fpsEl = $('fps'); if (Q.has('fps')) fpsEl.style.display = 'block';
  $('load').style.display = 'none';
  const clock = new THREE.Clock();
  function frame() {
    const dt = Math.min(clock.getDelta(), 0.1);
    U.uTime.value += dt;
    ctl.update(dt);
    sky.update(dt, camera, ctl.t, ctl.dist, scene);
    terrain.update(camera, quality);
    cities.update(dt, camera, ctl.dist);
    life.update(dt, camera, ctl);
    extras.update(dt, camera, ctl);
    const ev = army ? army.update(dt, ctl.dist) : null;
    if (ev === 'arrive') { follow = false; if (army.targetId >= 0 && owned.add(army.targetId)) toast('🏳 ' + army.targetName + ' таны нутаг боллоо!'); else toast('⚔ Цэрэг ' + army.targetName + '-д хүрлээ!'); }
    mini.update(dt); seasons.update(dt);
    if (army && army.active()) {
      if (follow && !ctl.anim) { const k = 1 - Math.exp(-dt * 2.5); ctl.t.x += (army.head.x - ctl.t.x) * k; ctl.t.z += (army.head.z - ctl.t.z) * k; }
      v3.copy(army.head); v3.y += 16; v3.project(camera);
      const on = v3.z < 1 && Math.abs(v3.x) < 1.05 && Math.abs(v3.y) < 1.05; armyLb.style.display = on ? 'block' : 'none';
      if (on) armyLb.style.transform = `translate(${((v3.x * 0.5 + 0.5) * VIEW.w).toFixed(1)}px,${((-v3.y * 0.5 + 0.5) * VIEW.h).toFixed(1)}px) translate(-50%,-100%)`;
    } else armyLb.style.display = 'none';
    if (game) game.update(); else updateLabels();
    renderer.render(scene, camera);
    const now = performance.now(); acc += now - lastT; lastT = now; frames++;
    if (acc > 1500) {
      const ms = acc / frames; fpsEl.textContent = (1000 / ms).toFixed(0) + ' fps  pr ' + pr.toFixed(2) + ' tris ' + (renderer.info.render.triangles / 1000).toFixed(0) + 'k';
      if (!Q.has('pr') && now - adaptT > 3000) {
        if (ms > 24 && pr > 1) { pr = Math.max(1, pr - 0.25); renderer.setPixelRatio(pr); adaptT = now; }
        else if (ms > 30 && quality > 0.5) { quality = 0.5; adaptT = now; }
        else if (ms < 13 && pr < maxPR) { pr = Math.min(maxPR, pr + 0.25); renderer.setPixelRatio(pr); adaptT = now; }
      }
      acc = 0; frames = 0;
    }
    requestAnimationFrame(frame);
  }
  if (B) B.ready_();
  window.__dbg = { game, G, seasons, owned, mini, cities, ctl, sky, camera, renderer, scene, showPop, ALL, ALLX, attack: id => attack(ALLX.find(c => c.id === id)) };
  requestAnimationFrame(frame);
}
main().catch(e => { console.error(e); $('err').textContent = 'Алдаа: ' + (e.message || e); try { if (B) B.fail(String(e && e.message || e)); } catch (x) {} });
