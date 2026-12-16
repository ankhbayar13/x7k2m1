// Эзэлсэн нутаг (таны өнгөөр будагдана) ба жижиг газрын зураг (minimap)
import * as THREE from 'three';
import { W, heightAt, countryAt } from './world.js';
import { U } from './terrain.js';
import { VIEW, toStage } from './controls.js';

// ---------------- эзэлсэн нутаг ----------------
// ids зураг (улсын дугаар + 1) -> эзэлсэн бол 255 гэсэн маск текстур
export function buildOwned(startIds) {
  const I = W.ids, w = I.w, h = I.h, data = new Uint8Array(w * h);
  const tex = new THREE.DataTexture(data, w, h, THREE.RedFormat, THREE.UnsignedByteType);
  tex.magFilter = THREE.LinearFilter; tex.minFilter = THREE.LinearFilter; tex.generateMipmaps = false;
  tex.wrapS = tex.wrapT = THREE.ClampToEdgeWrapping;
  U.uOwn.value = tex;
  const set = new Set(startIds), subs = [];
  function paint() {
    for (let j = 0; j < h; j++) {
      const row = (h - 1 - j) * w; // DataTexture: 0-р мөр = урд (доод) тал
      for (let i = 0; i < w; i++) data[row + i] = set.has(I.d[(j * w + i) * 4] - 1) ? 255 : 0;
    }
    tex.needsUpdate = true; subs.forEach(f => f());
  }
  paint();
  return {
    has: id => set.has(id), list: () => [...set],
    add(id) { if (id < 0 || set.has(id)) return false; set.add(id); paint(); return true; },
    setAll(ids) { const n = new Set(ids); if (n.size === set.size && [...n].every(i => set.has(i))) return; set.clear(); n.forEach(i => set.add(i)); paint(); },
    onChange(f) { subs.push(f); },
  };
}

// ---------------- жижиг зураг ----------------
export function buildMinimap(stage, ctl, camera, owned, home, getArmy, onJump, game = false) {
  const CW = game ? 132 : 168, CH = Math.round(CW * (W.Y1 - W.Y0) / (W.X1 - W.X0)), R = 2;
  const st = document.createElement('style');
  st.textContent = (game ? `#mini{position:absolute;right:8px;top:8px;` : `#top{left:188px !important}
#mini{position:absolute;left:10px;top:8px;`) + `width:${CW}px;height:${CH}px;border-radius:10px;border:1.5px solid rgba(255,215,112,.75);
background:#1b2a3a;box-shadow:0 3px 12px #0008;z-index:5;overflow:hidden;touch-action:none}
#mini canvas{display:block;width:100%;height:100%}`;
  document.head.appendChild(st);
  const box = document.createElement('div'); box.id = 'mini';
  const cv = document.createElement('canvas'); cv.width = CW * R; cv.height = CH * R; box.appendChild(cv);
  stage.appendChild(box);
  const g = cv.getContext('2d');
  const base = document.createElement('canvas'); base.width = cv.width; base.height = cv.height;
  const bg = base.getContext('2d');
  const toW = (u, v) => [W.X0 + (u / cv.width) * (W.X1 - W.X0), W.Y0 + (v / cv.height) * (W.Y1 - W.Y0)];
  const toM = (x, z) => [(x - W.X0) / (W.X1 - W.X0) * cv.width, (z - W.Y0) / (W.Y1 - W.Y0) * cv.height];
  // газар/далай, хил, эзэлсэн нутаг
  const n = cv.width * cv.height, id = new Int16Array(n), sea = new Uint8Array(n), col = new Uint8ClampedArray(n * 3);
  for (let v = 0; v < cv.height; v++) for (let u = 0; u < cv.width; u++) {
    const k = v * cv.width + u, [x, z] = toW(u + 0.5, v + 0.5), hh = heightAt(x, z);
    id[k] = countryAt(x, z); sea[k] = hh < 0.3 ? 1 : 0;
    if (sea[k]) { const t = Math.min(1, -hh / 40); col[k * 3] = 70 - 30 * t; col[k * 3 + 1] = 150 - 50 * t; col[k * 3 + 2] = 190 - 40 * t; }
    else { const ci = Math.min(W.col.w - 1, Math.max(0, Math.round((x - W.X0) / (W.X1 - W.X0) * (W.col.w - 1)))), cj = Math.min(W.col.h - 1, Math.max(0, Math.round((z - W.Y0) / (W.Y1 - W.Y0) * (W.col.h - 1)))), q = (cj * W.col.w + ci) * 4;
      col[k * 3] = W.col.d[q] * 1.08; col[k * 3 + 1] = W.col.d[q + 1] * 1.1; col[k * 3 + 2] = W.col.d[q + 2] * 0.95; }
  }
  function drawBase() {
    const img = bg.createImageData(cv.width, cv.height), D = img.data;
    for (let v = 0; v < cv.height; v++) for (let u = 0; u < cv.width; u++) {
      const k = v * cv.width + u; let r = col[k * 3], gg = col[k * 3 + 1], b = col[k * 3 + 2];
      if (!sea[k]) {
        const own = id[k] >= 0 && owned.has(id[k]);
        if (own) { r = r * 0.35 + 255 * 0.65; gg = gg * 0.35 + 200 * 0.65; b = b * 0.35 + 60 * 0.65; }
        const e = (u + 1 < cv.width && id[k + 1] !== id[k] && !sea[k + 1]) || (v + 1 < cv.height && id[k + cv.width] !== id[k] && !sea[k + cv.width]);
        if (e) { r *= 0.62; gg *= 0.58; b *= 0.55; }
      }
      D[k * 4] = r; D[k * 4 + 1] = gg; D[k * 4 + 2] = b; D[k * 4 + 3] = 255;
    }
    bg.putImageData(img, 0, 0);
  }
  drawBase(); owned.onChange(drawBase);
  // харж буй хэсгийг газар дээр (y=0) тусгана
  const ray = new THREE.Raycaster(), pl = new THREE.Plane(new THREE.Vector3(0, 1, 0), 0), hit = new THREE.Vector3(), nd = new THREE.Vector2();
  function corner(sx, sy) {
    nd.set(sx, sy); ray.setFromCamera(nd, camera);
    if (!ray.ray.intersectPlane(pl, hit)) { ray.ray.at(ctl.dist * 6, hit); }
    return toM(hit.x, hit.z);
  }
  let acc = 1;
  function update(dt) {
    acc += dt; if (acc < 0.1) return; acc = 0;
    g.drawImage(base, 0, 0);
    const P = [corner(-1, -1), corner(1, -1), corner(1, 1), corner(-1, 1)];
    g.beginPath(); P.forEach(([x, y], i) => i ? g.lineTo(x, y) : g.moveTo(x, y)); g.closePath();
    g.fillStyle = 'rgba(255,255,255,.16)'; g.fill(); g.lineWidth = 2 * R; g.strokeStyle = '#fff6d8'; g.stroke();
    const [hx, hy] = toM(home.x, home.y);
    g.beginPath(); g.arc(hx, hy, 3.2 * R, 0, Math.PI * 2); g.fillStyle = '#ffd770'; g.fill(); g.lineWidth = 1.2 * R; g.strokeStyle = '#3a2412'; g.stroke();
    const a = getArmy(); if (a) { const [ax, ay] = toM(a.x, a.z); g.beginPath(); g.arc(ax, ay, 2.6 * R, 0, Math.PI * 2); g.fillStyle = '#e8372a'; g.fill(); g.strokeStyle = '#fff'; g.lineWidth = R; g.stroke(); }
  }
  // дарж/чирч тийшээ очно
  let down = false;
  const jump = (e, first) => {
    const p = toStage(e.clientX, e.clientY), r = box.getBoundingClientRect(), o = toStage(r.left, r.top), o2 = toStage(r.right, r.bottom);
    const left = Math.min(o.x, o2.x), top = Math.min(o.y, o2.y);
    const u = (p.x - left) / CW, v = (p.y - top) / CH;
    onJump(W.X0 + u * (W.X1 - W.X0), W.Y0 + v * (W.Y1 - W.Y0), first);
  };
  box.addEventListener('pointerdown', e => { e.stopPropagation(); e.preventDefault(); down = true; box.setPointerCapture?.(e.pointerId); jump(e, true); });
  box.addEventListener('pointermove', e => { if (down) { e.stopPropagation(); jump(e, false); } });
  const up = e => { down = false; e.stopPropagation(); };
  box.addEventListener('pointerup', up); box.addEventListener('pointercancel', up);
  return { update, el: box };
}

// ---- улирал: зун → намар → өвөл → хавар, цаг явахад аажмаар солигдоно (шэйдэрийн 3 тоо л өөрчлөгдөнө, хөнгөн) ----
export const SEASONS = [
  { n: 'Зун', ic: '🌿', v: [0, 0, 0] }, { n: 'Намар', ic: '🍂', v: [1, 0, 0] },
  { n: 'Өвөл', ic: '❄️', v: [0.2, 1, 0] }, { n: 'Хавар', ic: '🌸', v: [0, 0, 1] }];
export function buildSeasons(start, onChange, len = 45) {
  let idx = start, t = 0;
  const cur = SEASONS[idx].v.slice();
  const apply = () => { U.uAut.value = cur[0]; U.uWin.value = cur[1]; U.uSpr.value = cur[2]; };
  apply();
  return {
    get idx() { return idx; },
    next() { idx = (idx + 1) % 4; t = 0; onChange(SEASONS[idx]); },
    update(dt) {
      t += dt; if (t > len) this.next();
      const tg = SEASONS[idx].v, k = Math.min(1, dt / 7);
      for (let i = 0; i < 3; i++) cur[i] += Math.sign(tg[i] - cur[i]) * Math.min(Math.abs(tg[i] - cur[i]), k);
      apply();
    },
  };
}
