// 75 улсын 3D хот (бүс бүрийн өөр хэв маяг), туг, тариан талбай, зам
import * as THREE from 'three';
import { W, heightAt, isLand, solidLand, rng } from './world.js';
import { ALL, ALLX, CLANS, EMBLEM } from './countries.js';
import { U } from './terrain.js';

const col = h => new THREE.Color(h);
// ---- суурь хэлбэрүүд (хавтгай сүүдэртэй low-poly) ----
const flat = g => { g = g.index ? g.toNonIndexed() : g; g.computeVertexNormals(); return g; };
const BOX = flat(new THREE.BoxGeometry(1, 1, 1).translate(0, 0.5, 0));
const CYL = {}, CONE = {};
const cyl = s => CYL[s] || (CYL[s] = flat(new THREE.CylinderGeometry(1, 1, 1, s, 1).translate(0, 0.5, 0)));
const cone = s => CONE[s] || (CONE[s] = flat(new THREE.ConeGeometry(1, 1, s, 1).translate(0, 0.5, 0)));
const TCYL = {};
const tcyl = (rt, s) => TCYL[rt + '_' + s] || (TCYL[rt + '_' + s] = flat(new THREE.CylinderGeometry(rt, 1, 1, s, 1).translate(0, 0.5, 0)));
const DOME = flat(new THREE.SphereGeometry(1, 10, 5, 0, Math.PI * 2, 0, Math.PI / 2));
const lathe = (pts, s) => flat(new THREE.LatheGeometry(pts.map(([x, y]) => new THREE.Vector2(x, y)), s));
const ONION = lathe([[0, 0], [0.75, 0.05], [1, 0.35], [0.85, 0.7], [0.4, 1.0], [0.12, 1.25], [0.05, 1.55], [0, 1.6]], 8);
const BELL = lathe([[0, 0], [1, 0], [1, 0.12], [0.85, 0.2], [0.8, 0.55], [0.6, 0.85], [0.3, 1.0], [0.18, 1.08], [0.18, 1.3], [0.1, 1.9], [0, 2.3]], 10);
const SHIKH = lathe([[0, 0], [1, 0], [1, 0.25], [0.95, 0.55], [0.8, 0.85], [0.55, 1.1], [0.3, 1.25], [0.38, 1.3], [0.2, 1.38], [0, 1.5]], 8);
const PRANG = lathe([[0, 0], [1, 0], [1, 0.3], [0.85, 0.35], [0.85, 0.6], [0.7, 0.65], [0.7, 0.85], [0.5, 0.9], [0.45, 1.1], [0.25, 1.2], [0, 1.5]], 8);
const FROOF = lathe([[1.25, -0.05], [1.05, 0.08], [0.78, 0.3], [0.45, 0.62], [0.06, 1], [0, 1]], 4).rotateY(Math.PI / 4);
const ROOF = (() => { // ширээ дээвэр (гурвалжин призм), өргөн 1, өндөр 1, урт 1
  const g = new THREE.BufferGeometry();
  const v = [-.5, 0, -.5, .5, 0, -.5, 0, 1, -.5, -.5, 0, .5, 0, 1, .5, .5, 0, .5,
    -.5, 0, -.5, 0, 1, -.5, 0, 1, .5, -.5, 0, -.5, 0, 1, .5, -.5, 0, .5,
    .5, 0, -.5, .5, 0, .5, 0, 1, .5, .5, 0, -.5, 0, 1, .5, 0, 1, -.5];
  g.setAttribute('position', new THREE.Float32BufferAttribute(v, 3)); return flat(g);
})();

const _m = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(), _s = new THREE.Vector3(), _p = new THREE.Vector3(), _n3 = new THREE.Matrix3(), _v = new THREE.Vector3();
class Builder {
  constructor(M) { this.M = M; this.P = []; this.N = []; this.C = []; this.G = []; this.A = []; this.top = 0; this.flags = []; this.smoke = []; this.lights = []; this.k = 0;
    this.ty = M.elements[13]; this.sc = Math.hypot(M.elements[0], M.elements[1], M.elements[2]); }
  add(g, c, x, y, z, sx, sy, sz, ry = 0, glow = 0, rx = 0, rz = 0) {
    _e.set(rx, ry, rz); _q.setFromEuler(_e); _m.compose(_p.set(x, y, z), _q, _s.set(sx, sy, sz)).premultiply(this.M);
    _n3.getNormalMatrix(_m);
    const P = g.attributes.position.array, N = g.attributes.normal.array, c0 = c.isColor ? c : col(c);
    // хэсэг бүрийн өнгө бага зэрэг өөр (нэг өнгийн биш, бодит харагдана)
    const j = Math.sin(++this.k * 12.9898 + this.ty) * 43758.5453, jit = 0.92 + 0.16 * (j - Math.floor(j)), cc = glow ? c0 : { r: c0.r * jit, g: c0.g * jit, b: c0.b * jit };
    for (let i = 0; i < P.length; i += 3) {
      _v.set(P[i], P[i + 1], P[i + 2]).applyMatrix4(_m); this.P.push(_v.x, _v.y, _v.z); if (_v.y > this.top) this.top = _v.y;
      this.A.push((_v.y - this.ty) / this.sc);
      _v.set(N[i], N[i + 1], N[i + 2]).applyMatrix3(_n3).normalize(); this.N.push(_v.x, _v.y, _v.z);
      this.C.push(cc.r, cc.g, cc.b); this.G.push(glow);
    }
  }
  wp(x, y, z) { return new THREE.Vector3(x, y, z).applyMatrix4(this.M); }
  flag(x, y, z, pole = 7, poleCol = '#5a4632') { this.add(cyl(5), poleCol, x, y, z, 0.35, pole, 0.35); this.flags.push(this.wp(x, y + pole - 0.2, z)); }
  win(x, y, z, ry = 0, w = 1, h = 1.4) { this.add(BOX, '#3a2a18', x, y, z, w, h, 0.25, ry, 1); this.lights.push(this.wp(x, y + h / 2, z)); }
  geom() {
    const g = new THREE.BufferGeometry();
    g.setAttribute('position', new THREE.Float32BufferAttribute(this.P, 3));
    g.setAttribute('normal', new THREE.Float32BufferAttribute(this.N, 3));
    g.setAttribute('color', new THREE.Float32BufferAttribute(this.C, 3));
    g.setAttribute('glow', new THREE.Float32BufferAttribute(this.G, 1));
    g.setAttribute('ao', new THREE.Float32BufferAttribute(this.A, 1));
    g.computeBoundingSphere(); return g;
  }
}

// ---------- нийтлэг хэсгүүд ----------
function wallRing(b, R, n, h, wc, tower, gateA = Math.PI / 2) {
  const pts = [];
  for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + Math.PI / n; pts.push([Math.cos(a) * R, Math.sin(a) * R]); }
  for (let i = 0; i < n; i++) {
    const [x0, z0] = pts[i], [x1, z1] = pts[(i + 1) % n], mx = (x0 + x1) / 2, mz = (z0 + z1) / 2, L = Math.hypot(x1 - x0, z1 - z0), ry = -Math.atan2(z1 - z0, x1 - x0);
    const am = Math.atan2(mz, mx); const isGate = Math.abs(((am - gateA + Math.PI * 3) % (Math.PI * 2)) - Math.PI) < Math.PI / n * 0.9;
    if (isGate) {
      const gx = (x1 - x0) / L, gz = (z1 - z0) / L, seg = (L - 7) / 2;
      b.add(BOX, wc, x0 + gx * seg / 2, 0, z0 + gz * seg / 2, seg, h, 2.2, ry); b.add(BOX, wc, x1 - gx * seg / 2, 0, z1 - gz * seg / 2, seg, h, 2.2, ry);
      b.add(BOX, wc, mx, h * 0.75, mz, 7.5, h * 0.55, 3, ry); b.add(BOX, '#2a1e14', mx, 0, mz, 4, h * 0.7, 3.2, ry);
    } else b.add(BOX, wc, mx, 0, mz, L, h, 2.2, ry);
    // шүдлэг
    const k = Math.floor(L / 3.2);
    for (let j = 0; j < k; j++) { const t = (j + 0.5) / k; b.add(BOX, wc, x0 + (x1 - x0) * t, h, z0 + (z1 - z0) * t, 1.4, 1.1, 2.4, ry); }
  }
  pts.forEach(([x, z]) => tower(x, z));
  return pts;
}
function scatter(r, n, rMin, rMax, avoid = []) {
  const out = []; let tries = 0;
  while (out.length < n && tries++ < n * 30) {
    const a = r() * Math.PI * 2, d = rMin + Math.sqrt(r()) * (rMax - rMin), x = Math.cos(a) * d, z = Math.sin(a) * d;
    if (avoid.some(([ax, az, ar]) => Math.hypot(x - ax, z - az) < ar)) continue;
    if (out.some(([ox, oz]) => Math.hypot(x - ox, z - oz) < 5.2)) continue;
    out.push([x, z, r() * Math.PI]);
  }
  return out;
}
function house(b, r, x, z, ry, wall, roof, w = 4 + r() * 2.5, d = 3.5 + r() * 2, h = 3 + r() * 2.2, rh = 2.2) {
  const sn = Math.sin(ry), cs = Math.cos(ry), fx = (u, v) => x + cs * u + sn * v, fz = (u, v) => z - sn * u + cs * v;
  b.add(BOX, shade('#8a8174', 1), x, 0, z, w + 0.3, 0.6, d + 0.3, ry);                     // чулуун суурь
  b.add(BOX, wall, x, 0.5, z, w, h - 0.5, d, ry); b.add(ROOF, roof, x, h, z, d + 0.8, rh, w + 0.8, ry + Math.PI / 2);
  b.add(BOX, shade('#5a3e28', 1), x, h - 0.25, z, w + 0.2, 0.3, d + 0.2, ry);              // дээврийн ирмэг
  b.add(BOX, '#4a3322', fx(-w * 0.2, d / 2 + 0.05), 0.5, fz(-w * 0.2, d / 2 + 0.05), 1.0, 1.9, 0.2, ry); // хаалга
  if (r() < 0.75) b.win(fx(w * 0.22, d / 2 + 0.1), h * 0.42, fz(w * 0.22, d / 2 + 0.1), ry, 0.8, 0.9);
  if (r() < 0.5) b.win(fx(0, -d / 2 - 0.1), h * 0.42, fz(0, -d / 2 - 0.1), ry, 0.8, 0.9);
  if (r() < 0.55) { const u = w * (r() - 0.5) * 0.6; b.add(BOX, '#6e6458', fx(u, -d * 0.15), h + rh * 0.35, fz(u, -d * 0.15), 0.7, rh * 0.9, 0.7, ry); }  // яндан
}
function flatHouse(b, r, x, z, ry, wall, w = 4 + r() * 3, d = 4 + r() * 3, h = 2.8 + r() * 2.5) {
  const sn = Math.sin(ry), cs = Math.cos(ry), fx = (u, v) => x + cs * u + sn * v, fz = (u, v) => z - sn * u + cs * v;
  b.add(BOX, '#3a2a1c', fx(0, d / 2 + 0.05), 0, fz(0, d / 2 + 0.05), 1.0, 1.9, 0.2, ry);       // хаалга
  for (const u of [-w / 2 + 0.3, w / 2 - 0.3]) b.add(BOX, shade(wall, 0.85), fx(u, 0), h + 0.4, fz(u, 0), 0.4, 0.6, d + 0.3, ry); // хашлага
  if (r() < 0.35) b.add(cyl(6), '#a0623a', fx(w * 0.25, -d * 0.2), h + 0.45, fz(w * 0.25, -d * 0.2), 0.45, 0.9, 0.45);           // ваар
  b.add(BOX, shade(wall, 0.9), x, h, z, w + 0.3, 0.45, d + 0.3, ry);
  if (r() < 0.6) b.win(x + Math.sin(ry) * (d / 2 + 0.1), h * 0.35, z + Math.cos(ry) * (d / 2 + 0.1), ry, 0.9, 1.3);
}
function shade(h, k) { const c = col(h); c.multiplyScalar(k); return c; }
function ger(b, x, z, s = 1, roofCol = '#f1ece0', wall = '#f4efe4', door = '#c0502a') {
  b.add(cyl(10), wall, x, 0, z, 3 * s, 2.3 * s, 3 * s); b.add(cone(10), roofCol, x, 2.3 * s, z, 3.25 * s, 1.6 * s, 3.25 * s);
  b.add(BOX, door, x, 0, z + 2.95 * s, 1.1 * s, 1.7 * s, 0.25, 0, 1);
  b.add(cyl(6), '#8a6a42', x, 3.7 * s, z, 0.5 * s, 0.3 * s, 0.5 * s);
  b.smoke.push(b.wp(x, 4.2 * s, z)); b.lights.push(b.wp(x, 1.2 * s, z + 3 * s));
}
function palm(b, r, x, z) {
  const h = 7 + r() * 4; b.add(tcyl(0.7, 5), '#7a5c3a', x, 0, z, 0.45, h, 0.45, 0, 0, (r() - 0.5) * 0.2);
  for (let i = 0; i < 6; i++) b.add(cone(3), '#3f7a2c', x, h - 0.6, z, 0.9, 4.2, 0.5, i * 1.05, 0, 1.25, 0);
}
function poplar(b, r, x, z) { const h = 8 + r() * 5; b.add(cyl(5), '#6a4e30', x, 0, z, 0.35, 2, 0.35); b.add(cone(6), r() < 0.5 ? '#4f7a32' : '#5e8a3a', x, 1.6, z, 1.3, h, 1.3); }
function pagoda(b, x, z, tiers, s, wall, roof) {
  let y = 0;
  for (let i = 0; i < tiers; i++) {
    const k = 1 - i * 0.12; b.add(cyl(8), wall, x, y, z, 2.6 * s * k, 3.2 * s, 2.6 * s * k, Math.PI / 8);
    b.add(FROOF, roof, x, y + 3.0 * s, z, 3.6 * s * k, 1.5 * s, 3.6 * s * k); y += 3.7 * s;
  }
  b.add(cyl(5), '#c9a227', x, y, z, 0.25 * s, 3.5 * s, 0.25 * s);
}
function hall(b, x, z, w, d, h, wall, roof, plat = '#d8d2c4', ry = 0, two = false) {
  b.add(BOX, plat, x, 0, z, w + 4, 1.6, d + 4, ry);
  b.add(BOX, wall, x, 1.6, z, w, h, d, ry);
  b.add(FROOF, roof, x, 1.6 + h - 0.3, z, w * 0.78, h * 0.75, d * 0.78, ry, 0, 0, 0);
  if (two) { b.add(BOX, wall, x, 1.6 + h * 1.5, z, w * 0.6, h * 0.55, d * 0.6, ry); b.add(FROOF, roof, x, 1.6 + h * 2.0, z, w * 0.5, h * 0.55, d * 0.5, ry); }
  for (let i = -1; i <= 1; i++) b.win(x + i * w * 0.28, 2.2, z + d / 2 + 0.1, ry, 1.1, 1.6);
}
function minaret(b, x, z, h, c, top = '#d9c9a3') {
  b.add(cyl(8), c, x, 0, z, 1.1, h, 1.1); b.add(cyl(8), shade(c, 0.85), x, h * 0.72, z, 1.6, 0.6, 1.6);
  b.add(cyl(8), c, x, h, z, 0.8, 2, 0.8); b.add(cone(8), top, x, h + 2, z, 0.9, 2.4, 0.9); b.lights.push(b.wp(x, h * 0.75, z));
}
function stupa(b, x, z, s, c, gold = '#d4a533') { b.add(cyl(10), c, x, 0, z, 2.6 * s, 1.2 * s, 2.6 * s); b.add(BELL, c, x, 1.2 * s, z, 2 * s, 2.2 * s, 2 * s); b.add(cone(6), gold, x, 5.8 * s, z, 0.35 * s, 2.4 * s, 0.35 * s); }

// ---------- хэв маяг бүр ----------
const S = {};
S.euro = (b, r, c) => {
  const stone = ['#bdb5a5', '#c9bfa8', '#a9a291'][Math.floor(r() * 3)], roof = r() < 0.5 ? '#4b5b78' : '#9e4630';
  const tower = (x, z) => { b.add(cyl(8), stone, x, 0, z, 3.2, 15, 3.2); b.add(cone(8), roof, x, 15, z, 3.8, 7, 3.8); b.lights.push(b.wp(x, 9, z)); };
  wallRing(b, 40, 8, 10, stone, tower);
  // гол цайз
  b.add(BOX, shade(stone, 0.95), -6, 0, -8, 16, 24, 15);
  for (const [dx, dz] of [[-8, -8], [8, -8], [-8, 7], [8, 7]]) { b.add(cyl(8), stone, -6 + dx, 0, -8 + dz, 2.6, 30, 2.6); b.add(cone(8), roof, -6 + dx, 30, -8 + dz, 3.1, 8, 3.1); }
  for (let i = 0; i < 5; i++) b.add(BOX, stone, -13 + i * 3.5, 24, -0.6, 1.4, 1.2, 1.4);
  for (let i = -1; i <= 1; i++) { b.win(-6 + i * 4.5, 14, -0.4, 0, 1.2, 2.2); b.win(-6 + i * 4.5, 7, -0.4, 0, 1.2, 2.2); }
  b.flag(-6, 24, -8, 12);
  // сүм
  b.add(BOX, '#d8cfbd', 16, 0, 6, 8, 11, 20); b.add(ROOF, roof, 16, 11, 6, 8.6, 5, 20.4);
  b.add(BOX, '#d8cfbd', 16, 0, 18, 6, 22, 6); b.add(cone(4), roof, 16, 22, 18, 4.6, 12, 4.6, Math.PI / 4);
  b.win(16, 4, 21.1, 0, 1.6, 3.5);
  for (const [x, z, ry] of scatter(r, 26, 10, 36, [[-6, -8, 16], [16, 10, 13]])) house(b, r, x, z, ry, r() < 0.5 ? '#efe4cc' : '#e6d6b4', r() < 0.7 ? '#a6492f' : '#5e4636');
};
S.nordic = (b, r, c) => {
  const wood = '#6e4e30', turf = '#5f7d3c';
  const tower = (x, z) => { b.add(BOX, wood, x, 0, z, 5, 12, 5); b.add(cone(4), '#3e3328', x, 12, z, 4.2, 6, 4.2, Math.PI / 4); };
  wallRing(b, 38, 9, 6.5, '#7a5a38', tower);
  // модон сүм (давхар дээвэртэй)
  let y = 0; for (let i = 0; i < 4; i++) { const k = 1 - i * 0.2; b.add(BOX, '#5a3c22', 0, y, -6, 10 * k, 5, 10 * k); b.add(cone(4), '#2e241c', 0, y + 5, -6, 8.5 * k, 4, 8.5 * k, Math.PI / 4); y += 6; }
  b.add(cone(4), '#2e241c', 0, y, -6, 1.8, 6, 1.8, Math.PI / 4); b.flag(0, y + 5, -6, 6);
  b.win(0, 2, -0.9, 0, 1.4, 2.4);
  for (const [x, z, ry] of scatter(r, 14, 12, 34, [[0, -6, 12]])) {
    const L = 12 + r() * 6; b.add(BOX, '#7a5634', x, 0, z, 5, 3.2, L, ry); b.add(ROOF, r() < 0.6 ? turf : '#4a3a2a', x, 3.2, z, 6, 3.4, L + 0.6, ry);
    b.smoke.push(b.wp(x, 6.2, z)); b.lights.push(b.wp(x, 1.5, z));
  }
};
S.rus = (b, r, c) => {
  const log = '#8a5f36', tent = '#3f6e52';
  const tower = (x, z) => { b.add(BOX, log, x, 0, z, 5.5, 14, 5.5, Math.PI / 4); b.add(cone(4), tent, x, 14, z, 4.6, 9, 4.6); b.add(cone(4), '#d7b14a', x, 22.5, z, 0.5, 2, 0.5); };
  wallRing(b, 41, 7, 8, log, tower);
  // цагаан чулуун сүм + сонгино бөмбөгөр
  b.add(BOX, '#f2eee4', 0, 0, -6, 16, 14, 16); b.add(BOX, '#f2eee4', 0, 0, -6, 22, 9, 8); b.add(BOX, '#f2eee4', 0, 0, -6, 8, 9, 22);
  const dome = (x, z, s, cc) => { b.add(cyl(10), '#f2eee4', x, 14, z, 2.4 * s, 5 * s, 2.4 * s); b.add(ONION, cc, x, 14 + 5 * s, z, 2.6 * s, 4.2 * s, 2.6 * s); b.add(cyl(4), '#d7b14a', x, 14 + 5 * s + 6.6 * s, z, 0.2, 2.5, 0.2); };
  dome(0, -6, 1.5, '#e0b545'); for (const [dx, dz] of [[-5, -5], [5, -5], [-5, 5], [5, 5]]) dome(dx, -6 + dz, 0.85, c.c.toLowerCase() === '#f1c40f' ? '#3a7bc8' : '#3d7a58');
  for (let i = -1; i <= 1; i++) b.win(i * 4, 4, 2.2, 0, 1.2, 3);
  b.flag(9, 0, -16, 18);
  for (const [x, z, ry] of scatter(r, 24, 14, 37, [[0, -6, 16]])) { house(b, r, x, z, ry, '#9a6a3c', '#5a4430', 4 + r() * 2, 4 + r(), 3.5, 2.6); b.smoke.push(b.wp(x, 6.5, z)); }
};
S.byz = (b, r, c) => {
  const st = '#cdb68b', roof = '#a85a3a';
  const tower = (x, z) => { b.add(BOX, st, x, 0, z, 6, 15, 6); for (const [dx, dz] of [[-2, -2], [2, -2], [-2, 2], [2, 2]]) b.add(BOX, st, x + dx, 15, z + dz, 1.4, 1.3, 1.4); };
  wallRing(b, 41, 8, 10, st, tower);
  // загалмай хэлбэртэй бөмбөгөр сүм
  b.add(BOX, '#e2d3b2', 0, 0, -6, 24, 10, 9); b.add(BOX, '#e2d3b2', 0, 0, -6, 9, 10, 24);
  b.add(ROOF, roof, 0, 10, -6, 9.4, 3, 24.6, Math.PI / 2); b.add(ROOF, roof, 0, 10, -6, 9.4, 3, 24.6);
  b.add(cyl(12), '#e2d3b2', 0, 10, -6, 5, 6, 5); b.add(DOME, '#8c9aa0', 0, 16, -6, 5.2, 5, 5.2); b.add(cyl(4), '#d7b14a', 0, 21, -6, 0.25, 3, 0.25);
  for (const [dx, dz] of [[-7, -7], [7, -7], [-7, 5], [7, 5]]) { b.add(cyl(8), '#e2d3b2', dx, 10, -6 + dz, 2, 3, 2); b.add(DOME, '#8c9aa0', dx, 13, -6 + dz, 2.1, 2, 2.1); }
  b.win(0, 3, 6.1, 0, 1.6, 3.2);
  b.flag(-14, 0, -18, 17);
  for (const [x, z, ry] of scatter(r, 26, 14, 37, [[0, -6, 15]])) {
    const w = 4 + r() * 2.5, d = 4 + r() * 2, h = 3 + r() * 2.5; b.add(BOX, r() < 0.5 ? '#ead9b8' : '#dcc49a', x, 0, z, w, h, d, ry);
    b.add(cone(4), roof, x, h, z, Math.max(w, d) * 0.78, 1.6, Math.max(w, d) * 0.78, ry + Math.PI / 4);
    if (r() < 0.5) b.win(x + Math.sin(ry) * (d / 2 + 0.1), 1, z + Math.cos(ry) * (d / 2 + 0.1), ry);
  }
};
S.islam = (b, r, c) => {
  const mud = ['#d6b27e', '#dcc095', '#c9a46e'][Math.floor(r() * 3)], domeC = r() < 0.6 ? '#2f9fa3' : '#3f78b0';
  const tower = (x, z) => { b.add(cyl(10), mud, x, 0, z, 3.6, 13, 3.6); for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; b.add(BOX, mud, x + Math.cos(a) * 3, 13, z + Math.sin(a) * 3, 1.2, 1.1, 1.2, a); } };
  wallRing(b, 42, 8, 9, mud, tower);
  // их мечит
  b.add(BOX, '#efe3c8', 0, 0, -6, 24, 10, 20); b.add(cyl(14), '#efe3c8', 0, 10, -6, 6.5, 3, 6.5); b.add(DOME, domeC, 0, 13, -6, 7, 8.5, 7);
  b.add(cyl(4), '#d4a533', 0, 21.4, -6, 0.25, 3, 0.25);
  b.add(BOX, shade(domeC, 0.7), 0, 0, 4.1, 8, 9, 0.5, 0, 1); b.add(BOX, '#efe3c8', 0, 8.5, 4, 10, 3, 0.8);
  minaret(b, -14, 2, 26, '#e8d8b6', domeC); minaret(b, 14, 2, 26, '#e8d8b6', domeC);
  for (const [dx, dz] of [[-8, -13], [8, -13]]) { b.add(cyl(10), '#efe3c8', dx, 10, dz, 3, 2, 3); b.add(DOME, domeC, dx, 12, dz, 3.2, 3.5, 3.2); }
  b.flag(0, 10, -15, 8);
  for (const [x, z, ry] of scatter(r, 30, 14, 39, [[0, -6, 16], [-14, 2, 4], [14, 2, 4]])) {
    flatHouse(b, r, x, z, ry, r() < 0.5 ? '#e6d2ac' : mud);
    if (r() < 0.12) b.add(DOME, '#e6d2ac', x, 5, z, 1.8, 1.8, 1.8);
  }
  for (const [x, z] of scatter(r, 6, 42, 52)) palm(b, r, x, z);
};
S.alamut = (b, r, c) => {
  // хадан ууланд байгаа цайз
  const st = '#b7a98d', y = 0;
  b.add(BOX, st, 0, y, -2, 26, 8, 14); b.add(BOX, st, 0, y, -2, 12, 16, 10);
  for (const [dx, dz] of [[-13, -9], [13, -9], [-13, 5], [13, 5]]) { b.add(cyl(8), st, dx, y, -2 + dz, 2.6, 12, 2.6); for (let i = 0; i < 6; i++) { const a = i / 6 * 6.28; b.add(BOX, st, dx + Math.cos(a) * 2.2, y + 12, -2 + dz + Math.sin(a) * 2.2, 1, 1, 1); } }
  for (let i = -1; i <= 1; i++) b.win(i * 4, y + 3, 5.1, 0, 1, 1.8);
  b.flag(0, y + 16, -2, 8);
  for (const [x, z, ry] of scatter(r, 10, 30, 44)) flatHouse(b, r, x, z, ry, '#cdb58e');
};
S.sahel = (b, r, c) => {
  const mud = c.n === 'Нуби' ? '#b9875a' : '#a8703f';
  // Жэннэ маягийн шавар мечит
  b.add(tcyl(0.88, 4), mud, 0, 0, -6, 17, 11, 17, Math.PI / 4);
  for (const [dx, dz] of [[-7, 5], [0, 5.5], [7, 5]]) {
    b.add(tcyl(0.6, 4), mud, dx, 0, -6 + dz, 3, 17, 3, Math.PI / 4); b.add(cone(4), mud, dx, 17, -6 + dz, 1.6, 2.5, 1.6, Math.PI / 4);
    for (let k = 0; k < 4; k++) b.add(BOX, '#d8c2a0', dx, 3 + k * 3.5, -6 + dz + 2.2, 0.3, 0.3, 2.4);
  }
  for (let i = 0; i < 12; i++) b.add(BOX, '#d8c2a0', -8 + i * 1.45, 6 + (i % 2) * 2, -6 + 8.6, 0.3, 0.3, 2);
  if (c.n === 'Нуби') { b.add(BOX, '#d9c3a0', 16, 0, -12, 8, 8, 12); b.add(DOME, '#d9c3a0', 16, 8, -12, 3.5, 3, 3.5); b.add(BOX, '#6b4a2e', 16, 11, -12, 0.5, 4, 0.5); b.add(BOX, '#6b4a2e', 16, 13, -12, 2.5, 0.5, 0.5); }
  b.flag(-12, 0, -14, 14);
  // дугуй байшингууд, сүрэл дээвэр
  for (const [x, z] of scatter(r, 34, 15, 44, [[0, -6, 14], [16, -12, 8]])) {
    const s = 0.9 + r() * 0.5; b.add(cyl(8), mud, x, 0, z, 2.5 * s, 2.6 * s, 2.5 * s); b.add(cone(8), '#c9a460', x, 2.6 * s, z, 3 * s, 2.8 * s, 3 * s);
    if (r() < 0.3) { b.smoke.push(b.wp(x, 5.5 * s, z)); b.lights.push(b.wp(x, 1.3, z + 2.5)); }
  }
  for (let i = 0; i < 20; i++) { const a = i / 20 * Math.PI * 2; b.add(BOX, mud, Math.cos(a) * 46, 0, Math.sin(a) * 46, 15, 4, 1.5, -a + Math.PI / 2); }
  for (const [x, z] of scatter(r, 5, 48, 56)) palm(b, r, x, z);
};
S.india = (b, r, c) => {
  const sand = '#c98b58', red = '#b5603d';
  const tower = (x, z) => { b.add(BOX, red, x, 0, z, 6, 13, 6, Math.PI / 4); b.add(cyl(8), red, x, 13, z, 2.6, 2.5, 2.6); b.add(DOME, '#d2a070', x, 15.5, z, 2.7, 2.4, 2.7); };
  wallRing(b, 42, 8, 9, red, tower);
  // шихара сүм
  b.add(BOX, '#d8a774', 0, 0, -8, 22, 3, 22);
  b.add(SHIKH, sand, 0, 3, -10, 7, 26, 7, Math.PI / 8); b.add(cyl(10), '#d4a533', 0, 41, -10, 1.5, 1, 1.5);
  b.add(SHIKH, sand, 0, 3, -1, 5, 13, 5, Math.PI / 8);
  for (const [dx, dz] of [[-8, -16], [8, -16], [-8, -3], [8, -3]]) b.add(SHIKH, '#d39a66', dx, 3, dz, 2.6, 10, 2.6, Math.PI / 8);
  b.win(0, 4, 4.5, 0, 1.6, 3);
  b.add(BOX, '#2f8fa0', 18, 0.15, 14, 12, 0.3, 12); b.add(BOX, '#d8a774', 18, 0, 14, 14, 0.25, 14);
  b.flag(-16, 0, -16, 16);
  for (const [x, z, ry] of scatter(r, 26, 14, 39, [[0, -8, 15], [18, 14, 9]])) flatHouse(b, r, x, z, ry, r() < 0.5 ? '#f0e4cc' : '#e3b98a');
  for (const [x, z] of scatter(r, 8, 44, 56)) palm(b, r, x, z);
};
S.tibet = (b, r, c) => {
  const y = 0; b.add(tcyl(0.9, 4), '#f2efe8', 0, y, -10, 18, 14, 13, Math.PI / 4); b.add(BOX, '#8b2424', 0, y + 14, -10, 20, 2.2, 14);
  b.add(BOX, '#f2efe8', 0, y + 16.2, -10, 10, 6, 8); b.add(BOX, '#8b2424', 0, y + 22, -10, 11, 1.5, 9); b.add(FROOF, '#d4a533', 0, y + 23.5, -10, 5, 3, 4);
  for (let i = -2; i <= 2; i++) b.win(i * 3, y + 6, -0.9 + 0, 0, 0.9, 1.6);
  b.flag(8, y + 16, -12, 8);
  stupa(b, 18, 14, 1.4, '#f4f1ea'); stupa(b, -18, 16, 1.1, '#f4f1ea');
  for (const [x, z, ry] of scatter(r, 18, 18, 42, [[0, -8, 22], [18, 14, 6], [-18, 16, 5]])) { flatHouse(b, r, x, z, ry, '#efe9dc', 4, 4, 3.5); b.add(BOX, '#8b2424', x, 3.6, z, 4.4, 0.6, 4.4, ry); }
};
S.seasia = (b, r, c) => {
  if (c.n === 'Паган') {
    for (const [x, z] of scatter(r, 14, 0, 44)) stupa(b, x, z, 0.8 + r() * 0.9, r() < 0.7 ? '#b0603e' : '#efe6d4', '#d4a533');
    stupa(b, 0, -6, 3.0, '#e9dfc6', '#d4a533'); b.flag(10, 0, -14, 14);
  } else {
    const st = c.n === 'Чампа' ? '#a8553a' : '#9e8f72';
    let y = 0; for (let i = 0; i < 3; i++) { const k = 1 - i * 0.22; b.add(BOX, st, 0, y, -8, 34 * k, 4.5, 34 * k); y += 4.5; }
    b.add(PRANG, shade(st, 1.08), 0, y, -8, 5, 22, 5, Math.PI / 8);
    for (const [dx, dz] of [[-9, -9], [9, -9], [-9, 9], [9, 9]]) b.add(PRANG, st, dx, y - 4.5, -8 + dz, 3.2, 15, 3.2, Math.PI / 8);
    b.add(BOX, '#2f8fa0', 0, 0.12, 22, 40, 0.3, 7); b.add(BOX, st, 0, 0, 16, 5, 1.2, 14);
    b.flag(22, 0, -20, 15);
  }
  for (const [x, z, ry] of scatter(r, 20, 26, 48, [[0, -8, 22]])) {
    b.add(BOX, '#6a4a2c', x, 0, z, 4, 1.6, 4, ry); b.add(BOX, '#9c7448', x, 1.6, z, 4.5, 2.4, 4.5, ry); b.add(ROOF, '#c9a460', x, 4, z, 5.2, 3, 5.4, ry);
    if (r() < 0.4) b.smoke.push(b.wp(x, 7, z));
  }
  for (const [x, z] of scatter(r, 10, 40, 58)) palm(b, r, x, z);
};
S.china = (b, r, c) => {
  const imperial = c.n === 'Алтан улс', korea = c.n === 'Корё';
  const brick = '#8c867c', roof = imperial ? '#d8a42a' : korea ? '#3f6f73' : '#3d4654', wall = korea ? '#7c3a2a' : '#a8322a';
  // тэгш өнцөгт хэрэм, хаалганы цамхаг
  const R = 42; for (const [x, z, w, d] of [[0, -R, 2 * R, 2.4], [0, R, 2 * R, 2.4], [-R, 0, 2.4, 2 * R], [R, 0, 2.4, 2 * R]]) b.add(BOX, brick, x, 0, z, w, 10, d);
  for (const [x, z, ry] of [[0, R, 0], [0, -R, 0], [R, 0, Math.PI / 2], [-R, 0, Math.PI / 2]]) { b.add(BOX, wall, x, 10, z, 10, 4.5, 4.5, ry); b.add(FROOF, roof, x, 14.3, z, 8, 3.5, 4.5, ry); b.add(BOX, '#2a1e14', x, 0, z, 4.5, 7, 3, ry); }
  for (const [x, z] of [[-R, -R], [R, -R], [-R, R], [R, R]]) { b.add(BOX, brick, x, 0, z, 6, 13, 6); b.add(FROOF, roof, x, 13, z, 5, 3, 5); }
  // ордон
  hall(b, 0, -14, 22, 12, 8, wall, roof, '#e4dfd2', 0, true);
  hall(b, 0, 4, 14, 8, 6, wall, roof, '#e4dfd2');
  pagoda(b, 26, -24, imperial ? 9 : 7, 1, '#d9cdb5', roof);
  b.flag(-12, 1.6, -4, 14);
  for (const [x, z, ry0] of scatter(r, 26, 14, 39, [[0, -14, 16], [0, 4, 10], [26, -24, 7]])) {
    const ry = Math.round(ry0 / (Math.PI / 2)) * Math.PI / 2, w = 5 + r() * 2.5, d = 4 + r() * 2, h = 3 + r() * 1.5;
    b.add(BOX, r() < 0.5 ? '#d8d0c0' : '#c4b8a2', x, 0, z, w, h, d, ry); b.add(FROOF, roof, x, h - 0.2, z, w * 0.72, 2.2, d * 0.75, ry);
    if (r() < 0.5) b.win(x + Math.sin(ry) * (d / 2 + 0.1), 1, z + Math.cos(ry) * (d / 2 + 0.1), ry);
    if (r() < 0.25) b.smoke.push(b.wp(x, h + 2.5, z));
  }
};
S.japan = (b, r, c) => {
  // чулуун суурь + цагаан цамхаг + хар дээвэр
  b.add(tcyl(0.8, 4), '#8e8a80', 0, 0, -8, 16, 8, 16, Math.PI / 4);
  let y = 8; for (let i = 0; i < 3; i++) { const k = 1 - i * 0.24; b.add(BOX, '#f4f2ec', 0, y, -8, 15 * k, 6, 12 * k); b.add(FROOF, '#3a3f48', 0, y + 5.6, -8, 13 * k, 3.2, 10.5 * k); y += 7.5; }
  for (let i = -1; i <= 1; i++) b.win(i * 3.5, 10, -1.9, 0, 1, 1.6);
  b.flag(0, y, -8, 6);
  pagoda(b, 24, -18, 5, 1.05, '#c9472d', '#3a3f48');
  hall(b, -22, -12, 16, 11, 6, '#9a5a34', '#3a3f48', '#d8d2c4');
  b.add(BOX, '#c9372d', -4, 0, 30, 1, 10, 1); b.add(BOX, '#c9372d', 4, 0, 30, 1, 10, 1); b.add(BOX, '#c9372d', 0, 9.2, 30, 12, 1, 1.2); b.add(BOX, '#2a2a2a', 0, 10.2, 30, 13.5, 0.8, 1.4); b.add(BOX, '#c9372d', 0, 7.4, 30, 9, 0.6, 0.8);
  for (const [x, z, ry0] of scatter(r, 24, 16, 42, [[0, -8, 13], [24, -18, 6], [-22, -12, 12], [0, 30, 7]])) {
    const ry = Math.round(ry0 / (Math.PI / 2)) * Math.PI / 2, w = 4.5 + r() * 2, d = 4 + r() * 2;
    b.add(BOX, '#8a6040', x, 0, z, w, 3.4, d, ry); b.add(FROOF, '#3a3f48', x, 3.2, z, w * 0.72, 2, d * 0.75, ry);
    if (r() < 0.3) b.smoke.push(b.wp(x, 5.5, z));
  }
};
S.oasis = (b, r, c) => {
  const mud = '#c8a77a';
  for (let i = 0; i < 4; i++) { const a = i * Math.PI / 2; b.add(BOX, mud, Math.cos(a) * 38, 0, Math.sin(a) * 38, 76, 8, 3, -a + Math.PI / 2); }
  for (const [x, z] of [[-38, -38], [38, -38], [-38, 38], [38, 38]]) b.add(tcyl(0.75, 4), mud, x, 0, z, 5, 12, 5, Math.PI / 4);
  stupa(b, 0, -8, 2.4, '#e0cba6'); stupa(b, -16, -18, 1.3, '#d9c09a'); b.add(BOX, '#b9935f', 14, 0, -16, 14, 8, 10); b.add(FROOF, '#7a5a3a', 14, 7.8, -16, 11, 3, 8);
  b.flag(14, 8, -16, 8);
  for (const [x, z, ry] of scatter(r, 22, 14, 34, [[0, -8, 10], [14, -16, 10], [-16, -18, 5]])) flatHouse(b, r, x, z, ry, r() < 0.5 ? '#dcc39b' : mud);
  for (const [x, z] of scatter(r, 16, 42, 58)) poplar(b, r, x, z);
};
S.khitan = (b, r, c) => {
  hall(b, 0, -12, 18, 11, 7, '#9a3a2a', '#3d4654', '#d8d2c4', 0, true); pagoda(b, 18, -22, 7, 0.95, '#d8cfbf', '#3d4654');
  b.flag(-10, 1.6, -4, 14);
  for (let i = 0; i < 18; i++) { const a = i / 18 * Math.PI * 2 + 0.2, d = 24 + (i % 3) * 7; ger(b, Math.cos(a) * d, Math.sin(a) * d + 4, 1 + (i % 2) * 0.2); }
  for (let i = 0; i < 26; i++) { const a = i / 26 * Math.PI * 2; b.add(BOX, '#7a5a38', Math.cos(a) * 46, 0, Math.sin(a) * 46, 11, 3, 1, -a + Math.PI / 2); }
};
S.forest = (b, r, c) => {
  for (const [x, z] of scatter(r, 16, 4, 34)) { const s = 0.9 + r() * 0.4; b.add(cone(8), '#8c6a48', x, 0, z, 3.2 * s, 7 * s, 3.2 * s); b.add(cone(8), '#4a3626', x, 6 * s, z, 0.8, 2.2, 0.8); b.smoke.push(b.wp(x, 7.5 * s, z)); b.lights.push(b.wp(x, 1.2, z + 2.5)); }
  for (const [x, z, ry] of scatter(r, 5, 10, 30)) { for (const [dx, dz] of [[-1.5, -1.5], [1.5, -1.5], [-1.5, 1.5], [1.5, 1.5]]) b.add(BOX, '#5a3e26', x + dx, 0, z + dz, 0.5, 3, 0.5); b.add(BOX, '#7a5634', x, 3, z, 4, 2.6, 4, ry); b.add(ROOF, '#4a3a2a', x, 5.6, z, 4.6, 2, 4.6, ry); }
  b.flag(0, 0, 0, 13, '#4a3626');
};
S.steppe = (b, r, c) => {
  const n = 14 + Math.round(Math.min(c.p || 2000, 16000) / 1600);
  const k = c.mn ? 0.85 : 1;
  ger(b, 0, -6, 2.0 * k, '#f4f0e6', '#f6f2e8', '#b8902a');
  b.flag(-7, 0, -12, 13);
  for (let i = 0; i < 5; i++) { const x = -12 + i * 6; b.add(cyl(5), '#5a4632', x, 0, 8, 0.3, 6, 0.3); b.add(cone(6), i % 2 ? '#222' : '#f2efe6', x, 5, 8, 0.8, 2.6, 0.8, Math.PI); }
  const pts = scatter(r, n, 14, 40 * k, [[0, -6, 10]]);
  for (const [x, z] of pts) ger(b, x, z, 0.9 + r() * 0.3);
  // мод хашаа, тэрэг
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2, R = 47 * k; b.add(BOX, '#7a5a38', Math.cos(a) * R, 0.8, Math.sin(a) * R, 0.35, 0.35, 18.5 * k, -a); b.add(BOX, '#6a4e30', Math.cos(a) * R, 0, Math.sin(a) * R, 0.4, 1.6, 0.4); }
  for (let i = 0; i < 4; i++) { const x = 22 * k + i * 4, z = 26 * k; b.add(BOX, '#7a5634', x, 1.2, z, 2.6, 1.4, 4); b.add(cyl(8), '#4a3626', x - 1.4, 0, z, 1.1, 0.3, 1.1, 0, 0, 0, Math.PI / 2); b.add(cyl(8), '#4a3626', x + 1.4, 0, z, 1.1, 0.3, 1.1, 0, 0, 0, Math.PI / 2); }
};
S.home = (b, r, c) => {
  // Их хааны өргөө (тэрэг дээрх алтан ордон гэр)
  b.add(BOX, '#6a4a2c', 0, 0, -8, 30, 2.4, 24);
  for (const dx of [-13, -5, 5, 13]) for (const dz of [-12, 4]) b.add(cyl(10), '#3a2a1a', dx, 1.2, -8 + dz, 1.6, 0.8, 1.6, 0, 0, 0, Math.PI / 2);
  b.add(cyl(16), '#f6f1e4', 0, 2.4, -8, 11, 7, 11); b.add(cone(16), '#e3b33a', 0, 9.4, -8, 12, 7, 12); b.add(cyl(10), '#c9902a', 0, 16, -8, 1.6, 1.2, 1.6);
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; b.add(BOX, '#c9372d', Math.cos(a) * 11.05, 2.4, -8 + Math.sin(a) * 11.05, 0.6, 7, 0.4, -a); }
  b.add(BOX, '#b8902a', 0, 2.4, 3.05, 3.2, 5, 0.4, 0, 1); b.lights.push(b.wp(0, 5, 4)); b.smoke.push(b.wp(0, 17.5, -8));
  // есөн хөлт цагаан туг
  for (let i = 0; i < 9; i++) { const a = Math.PI * (0.15 + i * 0.0875), x = Math.cos(a) * 26, z = 8 + Math.sin(a) * 10; b.add(cyl(5), '#e8e2d2', x, 0, z, 0.35, 10, 0.35); b.add(cone(8), '#f8f6f0', x, 8.2, z, 1.2, 3.6, 1.2, Math.PI); b.add(cone(6), '#d4a533', x, 10, z, 0.4, 1.8, 0.4); }
  b.flag(-20, 0, -20, 18); b.flag(20, 0, -20, 18);
  for (let ring = 0; ring < 3; ring++) {
    const R = 34 + ring * 12, n = 16 + ring * 6;
    for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + ring * 0.3; if (Math.sin(a) > 0.55 && ring === 0) continue; ger(b, Math.cos(a) * R, Math.sin(a) * R - 4, 0.95 + (i % 3) * 0.12); }
  }
  for (let i = 0; i < 32; i++) { const a = i / 32 * Math.PI * 2, R = 74; b.add(BOX, '#7a5a38', Math.cos(a) * R, 0.8, Math.sin(a) * R, 0.35, 0.35, 14.6, -a); b.add(BOX, '#6a4e30', Math.cos(a) * R, 0, Math.sin(a) * R, 0.4, 1.6, 0.4); }
};

// ---------- клан: өнгөт туг, сүлд, гэр хороо ----------
S.clan = (b, r, c) => {
  const cc = c.c;
  // төв өргөө: цагаан гэр, кланы өнгөтэй бүс, тооно
  b.add(cyl(14), '#f6f2e8', 0, 0, 0, 7, 4.6, 7); b.add(cone(14), '#f1ece0', 0, 4.6, 0, 7.6, 3.4, 7.6);
  b.add(cyl(14), cc, 0, 3.2, 0, 7.08, 0.8, 7.08); b.add(cyl(14), cc, 0, 5.4, 0, 6.3, 0.5, 6.3);
  b.add(BOX, '#b8902a', 0, 0, 6.95, 2, 3.2, 0.3, 0, 1); b.lights.push(b.wp(0, 2, 7.4)); b.smoke.push(b.wp(0, 8.4, 0));
  // том туг + есөн сүлд (кланы өнгийн үзүүртэй)
  b.flag(0, 0, -14, 20);
  for (let i = 0; i < 7; i++) { const a = Math.PI * (0.2 + i * 0.1), x = Math.cos(a) * 15, z = 13 + Math.sin(a) * 4;
    b.add(cyl(5), '#e8e2d2', x, 0, z, 0.3, 8.5, 0.3); b.add(cone(8), cc, x, 7, z, 1.0, 3.0, 1.0, Math.PI); b.add(cone(6), '#d4a533', x, 8.5, z, 0.35, 1.5, 0.35); }
  // гэр хороо
  const n = 12;
  for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + 0.2; if (Math.sin(a) > 0.75) continue; const R = 25 + (i % 2) * 6;
    ger(b, Math.cos(a) * R, Math.sin(a) * R, 0.9 + (i % 3) * 0.1, i % 3 ? '#f1ece0' : cc); }
  // морины уяа, хашаа
  for (let i = 0; i < 3; i++) { const x = -8 + i * 8; b.add(cyl(5), '#5a4632', x - 3, 0, 22, 0.25, 2, 0.25); b.add(cyl(5), '#5a4632', x + 3, 0, 22, 0.25, 2, 0.25); b.add(BOX, '#7a5a38', x, 1.7, 22, 6.2, 0.3, 0.3); }
  for (let i = 0; i < 20; i++) { const a = i / 20 * Math.PI * 2, R = 40; b.add(BOX, '#7a5a38', Math.cos(a) * R, 0.8, Math.sin(a) * R, 0.35, 0.35, 12.6, -a); b.add(BOX, '#6a4e30', Math.cos(a) * R, 0, Math.sin(a) * R, 0.4, 1.6, 0.4); }
};
// ---------- дээрэмчдийн бааз: хурц гадсан хашаа, бараан майхан, гал, хар туг ----------
S.camp = (b, r, c) => {
  const lv = c.lv || 1, R = 15 + lv * 2.2;
  // гадсан хашаа (урд талдаа хаалгатай)
  const nS = Math.round(R * 2.2);
  for (let i = 0; i < nS; i++) { const a = i / nS * Math.PI * 2; if (Math.abs(a - Math.PI / 2) < 0.22) continue;
    const h = 3.6 + r() * 1.2, x = Math.cos(a) * R, z = Math.sin(a) * R, tilt = 0.18;
    b.add(cyl(5), '#5e4630', x, 0, z, 0.45, h, 0.45, 0, 0, Math.sin(a) * tilt, -Math.cos(a) * tilt);
    b.add(cone(5), '#7a5c3c', x + Math.cos(a) * tilt * h, h, z + Math.sin(a) * tilt * h, 0.45, 1.1, 0.45, 0, 0, Math.sin(a) * tilt, -Math.cos(a) * tilt); }
  for (const s of [-1, 1]) { b.add(cyl(5), '#4a3626', s * 3.2, 0, R, 0.55, 6.5, 0.55); b.add(cone(6), '#e8e0cc', s * 3.2, 6.5, R, 0.6, 1.0, 0.6); }
  b.add(BOX, '#4a3626', 0, 5.6, R, 7.2, 0.5, 0.5);
  // бараан майхнууд
  const nt = 3 + lv;
  for (let i = 0; i < nt; i++) { const a = i / nt * Math.PI * 2 + 0.6 + r() * 0.3, d = R * 0.58; if (Math.abs(a % (Math.PI * 2) - Math.PI / 2) < 0.35) continue;
    const x = Math.cos(a) * d, z = Math.sin(a) * d, s = 0.85 + r() * 0.35, tc = ['#4e4032', '#3e3328', '#5a4a36', '#6a5038'][i % 4];
    b.add(cone(6), tc, x, 0, z, 3.4 * s, 4.6 * s, 3.4 * s, r() * 3); b.add(cyl(4), '#2a1e14', x, 4.2 * s, z, 0.15, 1.6 * s, 0.15);
    b.add(BOX, '#7a2a1e', x + Math.cos(a) * -2.4 * s, 0, z + Math.sin(a) * -2.4 * s, 1.2 * s, 1.5 * s, 0.2, -a + Math.PI / 2); }
  // төв гал: чулуун цагираг, түлээ, гэрэлтэх гал
  for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2; b.add(BOX, '#6b6660', Math.cos(a) * 2, 0, Math.sin(a) * 2, 0.9, 0.6, 0.9, a); }
  b.add(cyl(5), '#3a2a1a', 0, 0.3, 0, 0.25, 2.6, 0.25, 0, 0, 1.1); b.add(cyl(5), '#3a2a1a', 0, 0.3, 0, 0.25, 2.6, 0.25, 0, 0, -1.1);
  b.add(cone(6), '#ff8a2a', 0, 0.2, 0, 1.1, 2.4, 1.1, 0, 1); b.add(cone(5), '#ffd24a', 0, 0.2, 0, 0.6, 1.6, 0.6, 0.5, 1);
  b.smoke.push(b.wp(0, 3.5, 0)); b.lights.push(b.wp(0, 1.5, 0)); b.lights.push(b.wp(0, 1.2, 1.5));
  // зэвсгийн тавиур, олзны хайрцаг
  b.add(BOX, '#5a4028', -5, 1.6, 5, 4, 0.3, 0.3); for (let k = 0; k < 4; k++) b.add(cyl(4), '#8a8a8a', -6.5 + k, 0, 5.2, 0.1, 3.2, 0.1, 0, 0, 0.15);
  b.add(BOX, '#6a4a28', 5, 0, 4, 2, 1.3, 1.3, 0.4); b.add(BOX, '#c9a030', 5, 1.3, 4, 2.1, 0.2, 1.4, 0.4, 1);
  // харуулын цамхаг (Lv3+)
  if (lv >= 3) { const tx = -R * 0.55, tz = -R * 0.55;
    for (const [dx, dz] of [[-1.4, -1.4], [1.4, -1.4], [-1.4, 1.4], [1.4, 1.4]]) b.add(cyl(4), '#4a3626', tx + dx, 0, tz + dz, 0.25, 9, 0.25);
    b.add(BOX, '#6a4e30', tx, 9, tz, 4.2, 0.5, 4.2); b.add(BOX, '#5a4028', tx, 9.5, tz, 4.2, 1.1, 0.3); b.add(cone(4), '#3e3328', tx, 10.8, tz, 3.3, 2.6, 3.3, Math.PI / 4); }
  // хар туг
  b.flag(R * 0.45, 0, -R * 0.4, 10 + lv * 1.5, '#2a1e14');
};

// ---------- тоглогчийн хот: түвшнээс хамаарч томорно ----------
// Lv 1-9: цөөн гэр · Lv 10-24: хашаа/хэрэм, цамхаг · Lv 25+: их ордон, чулуун хэрэм
S.player = (b, r, c) => {
  const lv = c.lv || 1, T = lv >= 25 ? 3 : lv >= 10 ? 2 : 1;
  const post = (x, z, h = 6) => { b.add(cyl(5), '#5a4632', x, 0, z, 0.25, h, 0.25); };
  if (T === 1) {
    ger(b, 0, -2, 1.25 + lv * 0.03, '#f4f0e6', '#f6f2e8', '#c0502a');
    b.flag(-5, 0, -7, 8 + lv * 0.4);
    const n = 2 + Math.floor(lv * 0.7);
    for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + 0.6, R = 11 + (i % 2) * 4; ger(b, Math.cos(a) * R, Math.sin(a) * R - 1, 0.8 + r() * 0.2); }
    for (let i = 0; i < 3; i++) post(-3 + i * 2.2, 7, 2.2);
    if (lv >= 5) for (let i = 0; i < 10; i++) { const a = i / 10 * Math.PI * 2, R = 22; b.add(BOX, '#7a5a38', Math.cos(a) * R, 0.7, Math.sin(a) * R, 0.3, 0.3, 13.6, -a); b.add(BOX, '#6a4e30', Math.cos(a) * R, 0, Math.sin(a) * R, 0.35, 1.4, 0.35); }
    b.smoke.push(b.wp(0, 3.6 + lv * 0.08, -2));
    return;
  }
  if (T === 2) {
    const stone = lv >= 18, R = 26 + (lv - 10) * 0.7;
    const wc = stone ? '#b9ad95' : '#7a5634', h = stone ? 7 : 5.5;
    const tower = stone
      ? (x, z) => { b.add(cyl(8), wc, x, 0, z, 2.6, 11, 2.6); b.add(cone(8), '#9e4630', x, 11, z, 3.1, 5, 3.1); b.lights.push(b.wp(x, 7, z)); }
      : (x, z) => { for (const [dx, dz] of [[-1.2, -1.2], [1.2, -1.2], [-1.2, 1.2], [1.2, 1.2]]) b.add(cyl(4), '#4a3626', x + dx, 0, z + dz, 0.25, 8, 0.25);
          b.add(BOX, '#6a4e30', x, 8, z, 3.8, 0.5, 3.8); b.add(cone(4), '#3e3328', x, 9.6, z, 3, 2.4, 3, Math.PI / 4); };
    wallRing(b, R, stone ? 8 : 7, h, wc, tower);
    // голын их гэр, туг
    b.add(BOX, '#8a6a44', 0, 0, -4, 16, 1.2, 14);
    ger(b, 0, -4, 1.7 + (lv - 10) * 0.03, '#f4f0e6', '#f6f2e8', '#b8902a');
    b.flag(-8, 1.2, -9, 12 + (lv - 10) * 0.3); b.flag(8, 1.2, -9, 12 + (lv - 10) * 0.3);
    const n = 6 + Math.floor((lv - 10) * 0.6);
    for (const [x, z] of scatter(r, n, 11, R - 6, [[0, -4, 11]])) ger(b, x, z, 0.85 + r() * 0.25);
    if (stone) { b.add(BOX, '#d8cfbd', 13, 0, 8, 7, 6, 9); b.add(ROOF, '#9e4630', 13, 6, 8, 7.6, 3, 9.4); b.win(13, 2.5, 12.6, 0, 1.2, 2); }
    b.smoke.push(b.wp(0, 8, -4));
    return;
  }
  // T3: их ордон
  const R = 46 + Math.min(lv - 25, 25) * 0.6, big = lv >= 40;
  const tower = (x, z) => { b.add(cyl(8), '#c9bfa8', x, 0, z, 3.6, 16, 3.6); b.add(cone(8), '#c9902a', x, 16, z, 4.2, 7, 4.2); b.lights.push(b.wp(x, 10, z)); b.flag(x, 23, z, 4); };
  wallRing(b, R, 10, 10, '#c9bfa8', tower);
  // ордны тавцан, алтан ордон гэр
  b.add(BOX, '#b9ad95', 0, 0, -8, 34, 2.2, 28); b.add(BOX, '#a79b82', 0, 2.2, -8, 26, 1.6, 22);
  b.add(cyl(16), '#f6f1e4', 0, 3.8, -8, 10, 7, 10); b.add(cone(16), '#e3b33a', 0, 10.8, -8, 11, 7, 11); b.add(cyl(10), '#c9902a', 0, 17.6, -8, 1.5, 1.2, 1.5);
  for (let i = 0; i < 16; i++) { const a = i / 16 * Math.PI * 2; b.add(BOX, '#c9372d', Math.cos(a) * 10.05, 3.8, -8 + Math.sin(a) * 10.05, 0.6, 7, 0.4, -a); }
  b.add(BOX, '#b8902a', 0, 3.8, 2.05, 3, 5, 0.4, 0, 1); b.lights.push(b.wp(0, 6.5, 3)); b.smoke.push(b.wp(0, 19, -8));
  // хоёр талын танхим
  for (const sx of [-1, 1]) { hall(b, sx * 22, -6, 10, 16, 7, '#d8cfbd', '#9e4630'); }
  b.flag(-12, 2.2, 6, 16); b.flag(12, 2.2, 6, 16);
  // есөн хөлт туг
  for (let i = 0; i < 9; i++) { const x = -12 + i * 3, z = 12; b.add(cyl(5), '#e8e2d2', x, 0, z, 0.3, 8, 0.3); b.add(cone(8), '#f8f6f0', x, 6.6, z, 1, 3, 1, Math.PI); }
  const n = 14 + Math.floor((lv - 25) * 0.8);
  for (const [x, z] of scatter(r, n, 24, R - 7, [[0, -8, 26], [-22, -6, 12], [22, -6, 12], [0, 12, 10]])) ger(b, x, z, 0.9 + r() * 0.25);
  if (big) for (let i = 0; i < 18; i++) { const a = i / 18 * Math.PI * 2 + 0.17; if (Math.sin(a) > 0.8) continue; ger(b, Math.cos(a) * (R + 12), Math.sin(a) * (R + 12), 0.9 + (i % 3) * 0.1); }
};

// ---------- тугны атлас ----------
function flagAtlas() {
  const cw = 128, ch = 80, cols = 8, rows = Math.ceil(ALLX.length / cols);
  const cv = document.createElement('canvas'); cv.width = cw * cols; cv.height = ch * rows; const g = cv.getContext('2d');
  ALLX.forEach((c, i) => {
    const x = (i % cols) * cw, y = Math.floor(i / cols) * ch, cc = c.c || '#d4a017';
    g.fillStyle = cc; g.fillRect(x, y, cw, ch);
    g.fillStyle = 'rgba(0,0,0,.18)'; g.fillRect(x, y + ch - 10, cw, 10);
    g.strokeStyle = '#e9c46a'; g.lineWidth = 4; g.strokeRect(x + 3, y + 3, cw - 6, ch - 6);
    const em = EMBLEM[c.style], cx = x + cw * 0.45, cy = y + ch / 2, light = cc.toLowerCase() === '#ecf0f1' || cc.toLowerCase() === '#f1c40f';
    g.fillStyle = light ? '#8b1e1e' : '#fff6dc'; g.strokeStyle = g.fillStyle; g.lineWidth = 9;
    if (em === 'cross') { g.fillRect(cx - 5, y + 10, 10, ch - 20); g.fillRect(x + 14, cy - 5, cw - 34, 10); }
    else if (em === 'crescent') { g.beginPath(); g.arc(cx, cy, 22, 0, 7); g.fill(); g.fillStyle = cc; g.beginPath(); g.arc(cx + 9, cy - 4, 19, 0, 7); g.fill(); }
    else if (em === 'wheel') { g.lineWidth = 5; g.beginPath(); g.arc(cx, cy, 20, 0, 7); g.stroke(); for (let k = 0; k < 8; k++) { const a = k * Math.PI / 4; g.beginPath(); g.moveTo(cx, cy); g.lineTo(cx + Math.cos(a) * 20, cy + Math.sin(a) * 20); g.stroke(); } }
    else if (em === 'sun') { g.beginPath(); g.arc(cx, cy, 18, 0, 7); g.fill(); g.lineWidth = 3; g.beginPath(); g.arc(cx, cy, 26, 0, 7); g.stroke(); }
    else if (em === 'skull') { g.fillStyle = '#efe6d0'; g.beginPath(); g.arc(cx, cy - 6, 17, 0, 7); g.fill(); g.fillRect(cx - 10, cy + 4, 20, 12); g.fillStyle = cc; g.beginPath(); g.arc(cx - 7, cy - 6, 5, 0, 7); g.arc(cx + 7, cy - 6, 5, 0, 7); g.fill(); for (let k = -1; k <= 1; k++) g.fillRect(cx + k * 6 - 1, cy + 8, 2, 8); g.strokeStyle = '#efe6d0'; g.lineWidth = 5; g.beginPath(); g.moveTo(cx - 30, cy - 26); g.lineTo(cx + 30, cy + 26); g.moveTo(cx + 30, cy - 26); g.lineTo(cx - 30, cy + 26); g.stroke(); g.fillStyle='#efe6d0'; g.beginPath(); g.arc(cx, cy - 6, 17, 0, 7); g.fill(); g.fillStyle = cc; g.beginPath(); g.arc(cx - 7, cy - 6, 5, 0, 7); g.arc(cx + 7, cy - 6, 5, 0, 7); g.fill(); }
    else if (em === 'tree') { g.beginPath(); g.moveTo(cx, y + 10); g.lineTo(cx + 18, cy + 22); g.lineTo(cx - 18, cy + 22); g.fill(); }
    else { // гал, нар сар (соёмбо маягийн энгийн хэлбэр)
      g.beginPath(); g.arc(cx, cy + 10, 11, 0, 7); g.fill(); g.beginPath(); g.arc(cx, cy - 6, 9, Math.PI, 0); g.fill();
      for (let k = -1; k <= 1; k++) { g.beginPath(); g.moveTo(cx + k * 8 - 5, cy - 16); g.lineTo(cx + k * 8, cy - 32 + Math.abs(k) * 4); g.lineTo(cx + k * 8 + 5, cy - 16); g.fill(); }
    }
  });
  const t = new THREE.CanvasTexture(cv); t.colorSpace = THREE.SRGBColorSpace; t.anisotropy = 4;
  return { tex: t, cols, rows };
}

function cityMaterial() {
  const m = new THREE.MeshLambertMaterial({ vertexColors: true });
  m.onBeforeCompile = sh => {
    sh.uniforms.uNight = U.uNight; sh.uniforms.uTime = U.uTime; sh.uniforms.uWin = U.uWin;
    sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nattribute float glow; attribute float ao; varying float vGlow; varying float vAo; varying float vUp; varying float vZ;')
      .replace('#include <begin_vertex>', '#include <begin_vertex>\nvGlow = glow; vAo = ao; vUp = objectNormal.y; vZ = position.z;');
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', '#include <common>\nvarying float vGlow; varying float vAo; varying float vUp; varying float vZ; uniform float uNight, uTime, uWin;')
      .replace('#include <color_fragment>', '#include <color_fragment>\n diffuseColor.rgb *= mix(0.58, 1.0, smoothstep(0.0, 2.6, vAo)) * (0.96 + 0.04*smoothstep(4.0, 20.0, vAo)); // газартай ойр хэсэг бараан (AO)\n diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.86, 0.9, 0.95), uWin * smoothstep(4600.0, 3000.0, vZ) * smoothstep(0.35, 0.8, vUp) * (1.0 - vGlow) * 0.85); // өвөл: дээвэр цастай')
      .replace('#include <emissivemap_fragment>', '#include <emissivemap_fragment>\ntotalEmissiveRadiance += vGlow * uNight * vec3(1.0, 0.62, 0.25) * (2.4 + 0.4*sin(uTime*7.0 + gl_FragCoord.x*0.05));');
  };
  m.customProgramCacheKey = () => 'city3';
  return m;
}

function flagMesh(spots, atlas) {
  const geo = new THREE.PlaneGeometry(1, 1, 10, 4).translate(0.5, 0, 0);
  const mat = new THREE.MeshLambertMaterial({ map: atlas.tex, side: THREE.DoubleSide });
  mat.onBeforeCompile = sh => {
    sh.uniforms.uTime = U.uTime; sh.uniforms.uCell = { value: new THREE.Vector2(1 / atlas.cols, 1 / atlas.rows) };
    sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nuniform float uTime; uniform vec2 uCell; attribute vec2 aCell; attribute float aPh;')
      .replace('#include <uv_vertex>', '#include <uv_vertex>\nvMapUv = (aCell + uv) * uCell; vMapUv.y = 1.0 - (aCell.y + 1.0 - uv.y) * uCell.y;')
      .replace('#include <begin_vertex>', `#include <begin_vertex>
float ph = uTime*5.0 + aPh; float wx = position.x;
transformed.z += sin(wx*5.5 - ph) * 0.12 * wx + sin(wx*11.0 - ph*1.7)*0.03*wx;
transformed.y -= wx*wx*0.06;`);
  };
  const im = new THREE.InstancedMesh(geo, mat, spots.length);
  const aCell = new Float32Array(spots.length * 2), aPh = new Float32Array(spots.length);
  const m = new THREE.Matrix4(), q = new THREE.Quaternion(), s = new THREE.Vector3();
  spots.forEach((f, i) => {
    q.setFromEuler(new THREE.Euler(0, 0.35 + Math.sin(i * 3.1) * 0.3, 0)); s.set(9 * f.s, 5.6 * f.s, 9 * f.s);
    m.compose(f.p.clone().add(new THREE.Vector3(0, -2.8 * f.s, 0)), q, s); im.setMatrixAt(i, m);
    aCell[i * 2] = f.id % atlas.cols; aCell[i * 2 + 1] = Math.floor(f.id / atlas.cols); aPh[i] = i * 1.7;
  });
  geo.setAttribute('aCell', new THREE.InstancedBufferAttribute(aCell, 2)); geo.setAttribute('aPh', new THREE.InstancedBufferAttribute(aPh, 1));
  im.castShadow = true; im.frustumCulled = false;
  return im;
}

// ---------- тариан талбай ----------
const FARM = { euro: ['#c9b25a', '#8aa04a', '#a3763f', '#b9a65e', '#77964a'], rus: ['#b9a65e', '#8aa04a', '#94693e'], byz: ['#c9b25a', '#a89a50', '#8f6a3c'],
  islam: ['#8aa04a', '#a7b45a', '#9c7a4a'], india: ['#8aa04a', '#b8b35c', '#6f9a48'], china: ['#5f9a6a', '#7fae5a', '#b8b35c'], seasia: ['#6f9a4a', '#88a850', '#7a9a58'],
  japan: ['#5f9a6a', '#7fae5a'], nordic: ['#8aa04a', '#9c8a4a'], oasis: ['#7fa64e', '#b8b35c'], sahel: ['#b8a560', '#9c8a4a'] };
function fields(cs) {
  const P = [], C = [], N = [];
  for (const c of cs) {
    const pal = FARM[c.style]; if (!pal) continue;
    const r = rng(c.id * 77 + 5), yaw0 = r() * 0.8;
    for (let k = 0; k < 46; k++) {
      const a = r() * Math.PI * 2, d = 62 + r() * 75, cx = c.x + Math.cos(a) * d, cz = c.y + Math.sin(a) * d;
      if (!isLand(cx, cz)) continue;
      const h0 = heightAt(cx, cz); if (Math.abs(heightAt(cx + 8, cz) - h0) > 4 || Math.abs(heightAt(cx, cz + 8) - h0) > 4) continue;
      const w = 10 + r() * 12, l = 8 + r() * 10, ry = Math.round(a / (Math.PI / 2)) * Math.PI / 2 + yaw0, cr = Math.cos(ry), sr = Math.sin(ry), cc = col(pal[Math.floor(r() * pal.length)]);
      const n = 4, pts = [];
      for (let j = 0; j <= n; j++) for (let i = 0; i <= n; i++) {
        const u = (i / n - 0.5) * w, v = (j / n - 0.5) * l, x = cx + u * cr - v * sr, z = cz + u * sr + v * cr;
        pts.push([x, heightAt(x, z) + 0.35, z]);
      }
      for (let j = 0; j < n; j++) for (let i = 0; i < n; i++) {
        const A = pts[j * (n + 1) + i], B = pts[j * (n + 1) + i + 1], Cc = pts[(j + 1) * (n + 1) + i], D = pts[(j + 1) * (n + 1) + i + 1];
        const stripe = ((i % 2) ? 0.86 : 1.0) * 0.72;
        for (const p of [A, Cc, B, B, Cc, D]) { P.push(...p); N.push(0, 1, 0); C.push(cc.r * stripe, cc.g * stripe, cc.b * stripe); }
      }
    }
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(N, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3));
  g.computeVertexNormals();
  const m = new THREE.Mesh(g, new THREE.MeshLambertMaterial({ vertexColors: true, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -1 }));
  m.receiveShadow = true; return m;
}
// ---------- шороон зам (ойрын хотуудыг холбоно) ----------
function roads(cs) {
  const P = [], I = [], C = []; const done = new Set(); const cc = col('#b08a55'); // шороон зам
  for (const a of cs) {
    const near = cs.filter(b => b !== a).map(b => [b, Math.hypot(b.x - a.x, b.y - a.y)]).sort((p, q) => p[1] - q[1]).slice(0, 2);
    for (const [b, d] of near) {
      const key = Math.min(a.id, b.id) + '_' + Math.max(a.id, b.id); if (done.has(key) || d > 1100) continue;
      const n = Math.ceil(d / 12), pts = []; let ok = true;
      const nx = -(b.y - a.y) / d, nz = (b.x - a.x) / d;
      for (let i = 0; i <= n; i++) {
        const t = i / n, w = Math.sin(t * Math.PI) * d * 0.06 * Math.sin(a.id + b.id);
        const x = a.x + (b.x - a.x) * t + nx * w, z = a.y + (b.y - a.y) * t + nz * w;
        if (!isLand(x, z) || heightAt(x, z) > 160) { ok = false; break; }
        pts.push([x, z]);
      }
      if (!ok) continue; done.add(key);
      const base = P.length / 3;
      pts.forEach(([x, z], i) => {
        const p0 = pts[Math.max(i - 1, 0)], p1 = pts[Math.min(i + 1, pts.length - 1)], dx = p1[0] - p0[0], dz = p1[1] - p0[1], L = Math.hypot(dx, dz) || 1;
        const ox = -dz / L * 1.7, oz = dx / L * 1.7;
        P.push(x + ox, heightAt(x + ox, z + oz) + 0.45, z + oz, x - ox, heightAt(x - ox, z - oz) + 0.45, z - oz);
        C.push(cc.r, cc.g, cc.b, cc.r, cc.g, cc.b);
        if (i) { const v = base + i * 2; I.push(v - 2, v - 1, v, v, v - 1, v + 1); }
      });
    }
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3)); g.setIndex(I); g.computeVertexNormals();
  const m = new THREE.Mesh(g, new THREE.MeshLambertMaterial({ vertexColors: true, polygonOffset: true, polygonOffsetFactor: -1, polygonOffsetUnits: -1 }));
  m.receiveShadow = true; return m;
}

// ---------- кланы бүс: газар дээр нь өнгөт хүрээ + бүдэг дэвсгэр ----------
function clanZones(cl) {
  const P = [], C = [], A = [], I = [], R = 235, n = 96;
  for (const k of cl) {
    if (k.my) continue; // миний кланы том хүрээг зурахгүй (Миний нутаг дээр зөвхөн сум)
    const cc = col(k.c), base = P.length / 3;
    // төв
    P.push(k.zx, Math.max(heightAt(k.zx, k.zy), 0) + 0.6, k.zy); C.push(cc.r, cc.g, cc.b); A.push(0.12);
    for (let i = 0; i <= n; i++) {
      const a = i / n * Math.PI * 2;
      for (const [rr, al] of [[R - 26, 0.14], [R - 5, 0.35], [R, 1], [R + 4, 1], [R + 9, 0]]) {
        const x = k.zx + Math.cos(a) * rr, z = k.zy + Math.sin(a) * rr;
        P.push(x, Math.max(heightAt(x, z), 0) + 0.7, z); C.push(cc.r, cc.g, cc.b); A.push(al);
      }
    }
    const row = 5, at = (i, j) => base + 1 + i * row + j;
    for (let i = 0; i < n; i++) {
      I.push(base, at(i, 0), at(i + 1, 0));
      for (let j = 0; j < row - 1; j++) I.push(at(i, j), at(i, j + 1), at(i + 1, j + 1), at(i, j), at(i + 1, j + 1), at(i + 1, j));
    }
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3)); g.setAttribute('aA', new THREE.Float32BufferAttribute(A, 1)); g.setIndex(I);
  const m = new THREE.ShaderMaterial({ transparent: true, depthWrite: false, side: THREE.DoubleSide, polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -2,
    uniforms: { opacity: { value: 0.8 } },
    vertexShader: 'attribute vec3 color; attribute float aA; varying vec3 vC; varying float vA; void main(){ vC = color; vA = aA; gl_Position = projectionMatrix * modelViewMatrix * vec4(position,1.0); }',
    fragmentShader: 'uniform float opacity; varying vec3 vC; varying float vA; void main(){ gl_FragColor = vec4(vC, vA*opacity); }' });
  const mesh = new THREE.Mesh(g, m); mesh.renderOrder = 2; mesh.frustumCulled = false; return mesh;
}

// ---------- хотын захын суурин: байшин, захын лангуу, өвсний овоо, худаг, тэрэг ----------
const SUB = {
  euro: ['p', ['#efe4cc', '#e6d6b4', '#d9cbb0'], ['#a6492f', '#5e4636', '#8d3e2a']], nordic: ['p', ['#8a5a3a', '#7a4e32', '#9a6a48'], ['#4a5a3a', '#5a4a3a']],
  rus: ['p', ['#8a6a48', '#9a7a52'], ['#6a5a48', '#4e6a5a']], forest: ['p', ['#7a5a3c', '#8a6646'], ['#4e5a3a', '#5e4a36']],
  china: ['p', ['#d8cfbd', '#c9bba3'], ['#3d4654', '#4a3c34']], japan: ['p', ['#d8cfbd', '#9a5a34'], ['#3a3f48', '#4a4038']], khitan: ['p', ['#c9bba3', '#9a6a48'], ['#3d4654']],
  seasia: ['p', ['#b08a5a', '#a07a4a'], ['#8a6a3a', '#6a5a3a']],
  byz: ['f', ['#e6dccb', '#d9ccb2']], islam: ['f', ['#d8c29a', '#e0cfaa', '#cdb48a']], alamut: ['f', ['#b9a07a', '#a8916c']], sahel: ['f', ['#b8875a', '#a8784c']],
  india: ['f', ['#e0c9a0', '#d9b88a', '#e8d6b4']], oasis: ['f', ['#d0b488', '#c4a67a']], tibet: ['f', ['#f0ebe0', '#e4dccb']],
};
const AWN = ['#b8402c', '#d6a12a', '#3a6aa8', '#e8e0cc', '#5a8a3a', '#8a3a6a'];
function outskirts(b, r, c) {
  const st = SUB[c.style]; if (!st) return;
  const n = 9 + Math.floor(r() * 7);
  for (let i = 0; i < n; i++) {
    const a = r() * Math.PI * 2, d = 47 + r() * 12, x = Math.cos(a) * d, z = Math.sin(a) * d, ry = -a + Math.PI / 2 + (r() - 0.5) * 0.4;
    if (Math.abs(a - Math.PI / 2) < 0.35) continue; // хаалганы зам чөлөөтэй
    const wall = st[1][Math.floor(r() * st[1].length)];
    if (st[0] === 'p') house(b, r, x, z, ry, wall, st[2][Math.floor(r() * st[2].length)], 3.5 + r() * 2, 3 + r() * 1.5, 2.6 + r() * 1.2);
    else { b.add(BOX, wall, x, 0, z, 4 + r() * 2, 2.6 + r() * 1.6, 4 + r() * 2, ry); flatHouse(b, r, x, z, ry, wall, 4.5, 4.5, 3); }
    if (r() < 0.5) { const hx = x + Math.cos(a) * 6, hz = z + Math.sin(a) * 6; b.add(cyl(8), '#c9a85a', hx, 0, hz, 1.4, 1.4, 1.4); b.add(cone(8), '#d4b466', hx, 1.4, hz, 1.5, 1.4, 1.5); } // өвсний овоо
  }
  // захын лангуунууд (хаалганы өмнө)
  for (let i = 0; i < 6; i++) {
    const x = (i - 2.5) * 4.2 + (r() - 0.5), z = 48 + (i % 2) * 5, aw = AWN[Math.floor(r() * AWN.length)];
    b.add(BOX, '#7a5a3a', x, 0, z, 2.8, 1.0, 2.0); b.add(BOX, '#6a4a2e', x, 0, z - 0.9, 0.2, 2.4, 0.2); b.add(BOX, '#6a4a2e', x, 0, z + 0.9, 0.2, 2.4, 0.2);
    b.add(BOX, aw, x, 2.3, z, 3.2, 0.18, 2.6, 0, 0, 0, 0.18);                                // бүтээлэг
    b.add(BOX, ['#c9a14a', '#8a3a2a', '#6a8a3a'][i % 3], x, 1.0, z, 2.2, 0.35, 1.4);           // бараа
  }
  // худаг, тэрэг
  b.add(cyl(8), '#8a8174', 12, 0, 56, 1.4, 1.1, 1.4); b.add(BOX, '#5a3e28', 12, 1.1, 56, 0.25, 2.2, 0.25); b.add(ROOF, '#6a4a2e', 12, 3.2, 56, 2.2, 0.9, 2.6);
  const cx = -14, cz = 55; b.add(BOX, '#7a5a3a', cx, 0.9, cz, 2.0, 0.9, 3.2, 0.4); b.add(cyl(8), '#4a3322', cx + 1.1, 0.9, cz - 0.6, 0.9, 0.25, 0.9, 0.4, 0, 0, Math.PI / 2); b.add(cyl(8), '#4a3322', cx - 1.1, 0.9, cz + 0.2, 0.9, 0.25, 0.9, 0.4, 0, 0, Math.PI / 2);
}

// ---------- гадна их хэрэм: том цамхагтай, шүдлэгтэй цайз (шинэ хэв маяг) ----------
const OUTER = {
  euro: ['#6f6c68', '#4a4f5c', 'cone', '#3c4a6a'], nordic: ['#6a6660', '#5a4030', 'cone', '#4a2e22'], rus: ['#8a8378', '#6a7a5a', 'cone', '#2f6a4a'],
  byz: ['#b8aa8c', '#8a7f6a', 'cren'], islam: ['#c4a676', '#a8885a', 'cren'], india: ['#b0634a', '#8a4a38', 'cren'],
  china: ['#7a746a', '#5a5048', 'roof', '#3a4a5a'], japan: ['#d8d2c4', '#5a5550', 'roof', '#3a3a40'], seasia: ['#a89878', '#7a6a50', 'cone', '#8a5a3a'],
  sahel: ['#b8875a', '#9a6c44', 'cren'],
};
function outerWall(b, r, c) {
  const st = OUTER[c.style]; if (!st) return;
  const [wc, tc, top, rc] = st, R = 74, n = 14, h = 11, gateA = Math.PI / 2;
  const land = (x, z) => { const p = b.wp(x, 0, z); return heightAt(p.x, p.z) > 0.6; };
  const pts = []; for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + Math.PI / n; pts.push([Math.cos(a) * R, Math.sin(a) * R]); }
  for (let i = 0; i < n; i++) {
    const [x0, z0] = pts[i], [x1, z1] = pts[(i + 1) % n], mx = (x0 + x1) / 2, mz = (z0 + z1) / 2, L = Math.hypot(x1 - x0, z1 - z0), ry = -Math.atan2(z1 - z0, x1 - x0);
    if (!land(x0, z0) || !land(x1, z1) || !land(mx, mz)) continue;
    const am = Math.atan2(mz, mx), isGate = Math.abs(((am - gateA + Math.PI * 3) % (Math.PI * 2)) - Math.PI) < Math.PI / n * 0.9;
    const gx = (x1 - x0) / L, gz = (z1 - z0) / L;
    if (isGate) {
      const seg = (L - 12) / 2;
      b.add(BOX, wc, x0 + gx * seg / 2, 0, z0 + gz * seg / 2, seg, h, 3.2, ry); b.add(BOX, wc, x1 - gx * seg / 2, 0, z1 - gz * seg / 2, seg, h, 3.2, ry);
      // хаалганы байшин: 2 цамхаг + дээд гүүр
      for (const s of [-1, 1]) { const tx = mx + gx * s * 6.5, tz = mz + gz * s * 6.5; b.add(BOX, tc, tx, 0, tz, 5, h + 5, 5.5, ry); b.add(BOX, tc, tx, h + 5, tz, 5.6, 1.2, 6.1, ry); }
      b.add(BOX, wc, mx, h * 0.62, mz, 8.5, h * 0.55, 4, ry); b.add(BOX, '#2a1e14', mx, 0, mz, 6, h * 0.62, 4.2, ry);
      b.flag(mx + gx * 6.5, h + 6.2, mz + gz * 6.5, 5);
    } else b.add(BOX, wc, mx, 0, mz, L, h, 3.2, ry);
    b.add(BOX, shade(wc, 0.82), mx, h - 0.2, mz, L, 0.5, 3.6, ry); // хэрмийн дээд зам
    const k = Math.floor(L / 4.2);
    for (let j = 0; j < k; j++) { const t = (j + 0.5) / k; if (isGate && Math.abs(t - 0.5) < 0.3) continue; b.add(BOX, wc, x0 + (x1 - x0) * t, h + 0.3, z0 + (z1 - z0) * t, 1.8, 1.4, 3.6, ry); }
  }
  // том дугуй цамхагууд
  for (const [x, z] of pts) {
    if (!land(x, z)) continue;
    const th = h + 6 + r() * 3;
    b.add(cyl(10), tc, x, 0, z, 5, th, 5);
    b.add(cyl(10), shade(tc, 0.85), x, th - 0.3, z, 5.6, 0.8, 5.6);
    if (top === 'cone') b.add(cone(10), rc, x, th + 0.5, z, 5.8, 7 + r() * 2, 5.8);
    else if (top === 'roof') { b.add(cone(4), rc, x, th + 0.5, z, 6.2, 3.2, 6.2, Math.PI / 4); b.add(cone(4), rc, x, th + 3.4, z, 4, 2.6, 4, Math.PI / 4); }
    else for (let q = 0; q < 8; q++) { const a = q / 8 * Math.PI * 2; b.add(BOX, tc, x + Math.cos(a) * 4.8, th + 0.5, z + Math.sin(a) * 4.8, 1.6, 1.5, 1.6, -a); }
    b.win(x + 5.05, th * 0.62, z, Math.PI / 2, 0.9, 1.6);
  }
}


// ---------- Тоглоомд: миний нутаг өөрийн хамгаалалтын түвшнээр (df), бусад тоглогч өөрийн түвшнээр (lv) ----------
// ---------- тоглогчийн нутаг (миний нутаг ч адил): төв гэр, гэр хороо, дөрвөлжин хэрэм ----------
// df = [цамхаг, хэрэм, цайз] түвшин 0..5. Хэрэм: 0 мод хашаа, 1-2 модон хашлага, 3-4 чулуун хэрэм, 5 бэхлэгдсэн чулуун хэрэм.
function sqWall(b, H, wl, tl) {
  const stone = wl >= 3, pal = wl >= 1 && wl <= 2;
  const h = wl === 0 ? 1.7 : wl <= 2 ? 4.2 : wl === 3 ? 5.5 : wl === 4 ? 6.5 : 8;
  const th = stone ? (wl >= 5 ? 3.2 : 2.4) : pal ? 1.1 : 0.7;
  const col = stone ? (wl >= 5 ? '#b0aa9c' : '#a39d90') : pal ? '#6a4a2c' : '#7a5a38';
  const G = 5; // хаалганы хагас өргөн (+z тал)
  const seg = (x0, z0, x1, z1) => {
    const mx = (x0 + x1) / 2, mz = (z0 + z1) / 2, L = Math.hypot(x1 - x0, z1 - z0), ry = -Math.atan2(z1 - z0, x1 - x0);
    b.add(BOX, col, mx, 0, mz, L, h, th, ry);
    const k = Math.max(1, Math.floor(L / 3.2));
    for (let j = 0; j < k; j++) {
      const f = (j + 0.5) / k, x = x0 + (x1 - x0) * f, z = z0 + (z1 - z0) * f;
      if (stone) b.add(BOX, col, x, h, z, 1.4, 1.1, th + 0.3, ry);
      else if (pal) b.add(cone(5), '#5a3e22', x, h, z, 1.1, 1.8, 1.1);
      else b.add(BOX, '#6a4e30', x, 0, z, 0.45, 2.3, 0.45);
    }
  };
  seg(-H, -H, H, -H); seg(-H, -H, -H, H); seg(H, -H, H, H);
  seg(-H, H, -G, H); seg(G, H, H, H);
  const gh = Math.max(h, 3.4);
  b.add(BOX, '#3a2a18', -G, 0, H, 0.9, gh + 0.6, 0.9); b.add(BOX, '#3a2a18', G, 0, H, 0.9, gh + 0.6, 0.9); b.add(BOX, '#3a2a18', 0, gh, H, 2 * G + 0.9, 0.7, 0.9);
  // булангийн цамхаг (түвшин өндөр байх тусам олон, өндөр)
  const cs = [[-H, -H], [H, -H], [-H, H], [H, H]], n = Math.min(4, tl);
  for (let i = 0; i < n; i++) {
    const [x, z] = cs[i], th2 = 7 + tl * 2.2, tst = wl >= 3 || tl >= 3;
    b.add(cyl(10), tst ? '#a39d90' : '#8a6a42', x, 0, z, 3.4, th2, 3.4);
    b.add(cyl(10), tst ? '#8d877b' : '#6a4a2c', x, th2, z, 4.2, 0.8, 4.2);
    b.add(cone(10), '#9c3b2a', x, th2 + 0.8, z, 4.4, 3.6, 4.4);
  }
}
S.homeDf = (b, r, c) => {
  const cc = c.c || '#d4a533', df = c.df || [0, 0, 0], tl = df[0] | 0, wl = df[1] | 0, fl = df[2] | 0;
  // кланы төв барилгатай адил: төв гэр (өнгөт бүс), том туг, есөн сүлд, гэр хороо, морины уяа
  b.add(cyl(14), '#f6f2e8', 0, 0, 0, 7, 4.6, 7); b.add(cone(14), '#f1ece0', 0, 4.6, 0, 7.6, 3.4, 7.6);
  b.add(cyl(14), cc, 0, 3.2, 0, 7.08, 0.8, 7.08); b.add(cyl(14), cc, 0, 5.4, 0, 6.3, 0.5, 6.3);
  b.add(BOX, '#b8902a', 0, 0, 6.95, 2, 3.2, 0.3, 0, 1); b.lights.push(b.wp(0, 2, 7.4)); b.smoke.push(b.wp(0, 8.4, 0));
  b.flag(0, 0, -14, 20);
  for (let i = 0; i < 7; i++) { const a = Math.PI * (0.2 + i * 0.1), x = Math.cos(a) * 15, z = 13 + Math.sin(a) * 4;
    b.add(cyl(5), '#e8e2d2', x, 0, z, 0.3, 8.5, 0.3); b.add(cone(8), cc, x, 7, z, 1.0, 3.0, 1.0, Math.PI); b.add(cone(6), '#d4a533', x, 8.5, z, 0.35, 1.5, 0.35); }
  const n = 12;
  for (let i = 0; i < n; i++) { const a = i / n * Math.PI * 2 + 0.2; if (Math.sin(a) > 0.75) continue; const R = 25 + (i % 2) * 6;
    ger(b, Math.cos(a) * R, Math.sin(a) * R, 0.9 + (i % 3) * 0.1, i % 3 ? '#f1ece0' : cc); }
  for (let i = 0; i < 3; i++) { const x = -8 + i * 8; b.add(cyl(5), '#5a4632', x - 3, 0, 22, 0.25, 2, 0.25); b.add(cyl(5), '#5a4632', x + 3, 0, 22, 0.25, 2, 0.25); b.add(BOX, '#7a5a38', x, 1.7, 22, 6.2, 0.3, 0.3); }
  // цайз (түвшин): төвийн ард чулуун цамхагт өргөө
  if (fl >= 1) {
    const w = 9 + fl * 1.2, hh = 7 + fl * 3.2, kz = -29;
    b.add(BOX, '#b5ae9f', 0, 0, kz, w, hh, w); b.add(BOX, '#a39d90', 0, hh, kz, w + 1.6, 1.2, w + 1.6);
    for (let i = 0; i < 4; i++) { const sx = i % 2 ? 1 : -1, sz = i < 2 ? 1 : -1; b.add(BOX, '#a39d90', sx * (w / 2 + 0.2), hh + 1.2, kz + sz * (w / 2 + 0.2), 1.6, 1.4, 1.6); }
    if (fl >= 3) b.add(cone(4), '#9c3b2a', 0, hh + 1.2, kz, w * 0.8, 4 + fl, w * 0.8, Math.PI / 4);
    b.add(BOX, '#3a2a18', 0, 0, kz + w / 2, 2.6, 4, 0.3, 0, 1);
  }
  sqWall(b, 42, wl, tl);
};
let CMAT = null;
export function addPlayerBase(scene, x, y, colStr, seed, lv) {
  if (!CMAT || heightAt(x, y) < 0.6) return null;
  let h = 7; for (let i = 0; i < seed.length; i++) h = (h * 31 + seed.charCodeAt(i)) >>> 0;
  lv = Math.max(1, lv | 0);
  const r = rng(h), gy = Math.max(heightAt(x, y), 0.5) - 0.3, sc = 0.8 + Math.min(lv, 50) * 0.005;
  const M = new THREE.Matrix4().compose(new THREE.Vector3(x, gy, y), new THREE.Quaternion().setFromEuler(new THREE.Euler(0, (r() - 0.5) * 0.5, 0)), new THREE.Vector3(sc, sc, sc));
  const b = new Builder(M); S.player(b, r, { c: colStr, lv });
  const mesh = new THREE.Mesh(b.geom(), CMAT); mesh.castShadow = true; mesh.receiveShadow = true; mesh.matrixAutoUpdate = false; scene.add(mesh); return mesh;
}

// тоглогчийн хотыг кланых нь ойролцоо, бусад хот, баазаас зайтай, хуурай газар дээр тавина
function placePlayers() {
  const others = ALLX.filter(c => c.kind !== 'player');
  for (const c of ALLX) {
    if (c.kind !== 'player' || c._placed) continue;
    const x0 = c.x, z0 = c.y, need = 75 + c.lv * 1.6;
    for (let k = 0; k < 400; k++) {
      const a = k * 2.39996, d = Math.sqrt(k) * 22, x = x0 + Math.cos(a) * d, z = z0 + Math.sin(a) * d;
      if (!isLand(x, z) || heightAt(x, z) < 1 || !solidLand(x, z)) continue;
      const ok = others.every(o => Math.hypot(o.x - x, o.y - z) > need + (o.home ? 100 : o.kind ? 45 : 95)) && ALLX.every(o => o === c || o.kind !== 'player' || !o._placed || Math.hypot(o.x - x, o.y - z) > need + 120);
      if (ok) { c.x = x; c.y = z; break; }
    }
    c._placed = true;
  }
}

export function buildCities(scene) {
  const mat = cityMaterial(), byId = {}, spots = [], smoke = [], lights = [], list = [];
  CMAT = mat;
  placePlayers();
  for (const c of ALLX) {
    const r = rng(c.id * 9973 + 17);
    const sc = c.kind === 'player' ? 0.8 + Math.min(c.lv, 50) * 0.005 : c.kind === 'clan' ? 0.95 : c.kind === 'camp' ? 0.8 + (c.lv || 1) * 0.06 : c.home ? (c.style === 'homeDf' ? 0.6 : 1.15) : c.mn ? 0.78 : THREE.MathUtils.clamp(0.8 + Math.sqrt((c.p || 8000) / 28000) * 0.4, 0.82, 1.2);
    const gy = Math.max(heightAt(c.x, c.y), 0.5) - 0.3;
    const yaw = (r() - 0.5) * 0.5;
    const M = new THREE.Matrix4().compose(new THREE.Vector3(c.x, gy, c.y), new THREE.Quaternion().setFromEuler(new THREE.Euler(0, yaw, 0)), new THREE.Vector3(sc, sc, sc));
    const b = new Builder(M);
    (S[c.style] || S.steppe)(b, r, c);
    if (!c.kind && !c.mn && c.style !== 'homeDf') outskirts(b, r, c);
    if (!c.kind && !c.mn && c.style !== 'homeDf') outerWall(b, r, c);
    const mesh = new THREE.Mesh(b.geom(), mat); mesh.castShadow = true; mesh.receiveShadow = true; mesh.matrixAutoUpdate = false;
    scene.add(mesh);
    b.flags.forEach(p => spots.push({ p, id: c.id, s: sc * (c.home ? 1.3 : 1) }));
    smoke.push(...b.smoke); lights.push(...b.lights);
    byId[c.id] = { c, mesh, top: b.top, view: c.kind === 'camp' ? 95 : c.kind === 'clan' ? 140 : c.kind === 'player' ? 90 + c.lv * 2 : 150 * sc + (c.style === 'alamut' || c.style === 'tibet' ? 40 : 0), sc };
    list.push(byId[c.id]);
  }
  const atlas = flagAtlas(); scene.add(flagMesh(spots, atlas));
  const fl = new THREE.Group(), rd = roads(ALL.filter(c => !c.home && !c.skip)); scene.add(rd); // тариан талбайг хассан (хэрэглэгчийн хүсэлтээр)
  const zones = clanZones(CLANS); scene.add(zones);
  return {
    byId, list, smoke, lights,
    update(dt, camera, dist) { rd.visible = dist < 2600; fl.visible = dist < 3500; zones.material.uniforms.opacity.value = THREE.MathUtils.clamp((dist - 150) / 500, 0.25, 0.85); },
  };
}
