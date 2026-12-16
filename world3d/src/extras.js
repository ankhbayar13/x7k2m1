// Нэмэлт амьдрал: далайн амьтад, Ям өртөө, худалдааны зам, нөөцийн цэг, эрдэнэсийн авдар, цаг агаар, дайрах арми
import * as THREE from 'three';
import { W, heightAt, solidLand, colAt, vegAt, rng } from './world.js';
import { U } from './terrain.js';
import { merge, M, Path, pointsMat } from './life.js';

const TAU = Math.PI * 2;
const DBG = {};
const lam = (o = {}) => new THREE.MeshLambertMaterial({ vertexColors: true, ...o });

// ---------------- газар / далайн зай (нүдээр) ----------------
let DL = null, DS = null; // DL: далайн нүдэнд хамгийн ойр газар хүртэл, DS: газрын нүдэнд далай хүртэл
function dists() {
  if (DL) return;
  const w = W.HW, h = W.HH, n = w * h, H = W.H;
  const bfs = isSrc => {
    const D = new Uint8Array(n).fill(255), q = new Int32Array(n); let a = 0, b = 0;
    for (let k = 0; k < n; k++) if (isSrc(H[k])) { D[k] = 0; q[b++] = k; }
    while (a < b) { const k = q[a++], i = k % w, j = (k / w) | 0, d = D[k] + 1; if (d > 60) continue;
      for (let dj = -1; dj <= 1; dj++) for (let di = -1; di <= 1; di++) { const u = i + di, v = j + dj; if (u < 0 || v < 0 || u >= w || v >= h) continue; const m = v * w + u; if (D[m] > d) { D[m] = d; q[b++] = m; } } }
    return D;
  };
  DL = bfs(v => v >= 0.3); DS = bfs(v => v < 0.3);
}
const cellOf = (x, z) => { const i = Math.round((x - W.X0) / W.cell), j = Math.round((z - W.Y0) / W.cellZ); return (i < 0 || j < 0 || i >= W.HW || j >= W.HH) ? -1 : j * W.HW + i; };
const landDist = (x, z) => { const k = cellOf(x, z); return k < 0 ? 0 : DL[k]; }; // далай дээр: газар хүртэл хэдэн нүд
const seaDist = (x, z) => { const k = cellOf(x, z); return k < 0 ? 0 : DS[k]; };   // газар дээр: далай хүртэл хэдэн нүд
const rndPt = r => [W.X0 + 150 + r() * (W.X1 - W.X0 - 300), W.Y0 + 150 + r() * (W.Y1 - W.Y0 - 300)];

// ---------------- зам хайх (A*) ----------------
function makeGrid(f, avoid) {
  const gw = Math.ceil(W.HW / f), gh = Math.ceil(W.HH / f), n = gw * gh, land = new Uint8Array(n), cost = new Float32Array(n);
  for (let j = 0; j < gh; j++) for (let i = 0; i < gw; i++) {
    const k = Math.min(j * f, W.HH - 1) * W.HW + Math.min(i * f, W.HW - 1), g = j * gw + i;
    land[g] = W.H[k] >= 0.6 ? 1 : 0;
    const ds = DS[k]; cost[g] = land[g] ? 1 + (ds < 2 ? 5 : ds < 4 ? 1.2 : 0) : 5;
  }
  const cs = W.cell * f, csz = W.cellZ * f;
  for (const [x, z, R] of avoid || []) { const ci = Math.round((x - W.X0) / cs), cj = Math.round((z - W.Y0) / csz), rr = Math.ceil(R / cs);
    for (let j = cj - rr; j <= cj + rr; j++) for (let i = ci - rr; i <= ci + rr; i++) if (i >= 0 && j >= 0 && i < gw && j < gh && Math.hypot(i - ci, j - cj) <= R / cs) cost[j * gw + i] += 4; }
  return { f, gw, gh, n, land, cost, cs, csz, g: new Float32Array(n), from: new Int32Array(n), seen: new Uint32Array(n), stamp: 0, heap: new Int32Array(n * 8), hf: new Float32Array(n * 8) };
}
function aStar(G, x0, z0, x1, z1, allowSea) {
  const { gw, gh, land, cost, cs, csz, g, from, seen } = G;
  const to = (x, z) => [THREE.MathUtils.clamp(Math.round((x - W.X0) / cs), 0, gw - 1), THREE.MathUtils.clamp(Math.round((z - W.Y0) / csz), 0, gh - 1)];
  const near = (i, j) => { if (land[j * gw + i]) return j * gw + i; for (let r = 1; r < 6; r++) for (let dj = -r; dj <= r; dj++) for (let di = -r; di <= r; di++) { const u = i + di, v = j + dj; if (u >= 0 && v >= 0 && u < gw && v < gh && land[v * gw + u]) return v * gw + u; } return j * gw + i; };
  const [si, sj] = to(x0, z0), [ei, ej] = to(x1, z1), s = near(si, sj), e = near(ei, ej), ex = e % gw, ey = (e / gw) | 0;
  const st = ++G.stamp, heap = G.heap, hf = G.hf; let hn = 0;
  const push = (k, f) => { let i = hn++; while (i > 0) { const p = (i - 1) >> 1; if (hf[p] <= f) break; heap[i] = heap[p]; hf[i] = hf[p]; i = p; } heap[i] = k; hf[i] = f; };
  const pop = () => { const top = heap[0], lk = heap[--hn], lf = hf[hn]; let i = 0;
    while (true) { let c = 2 * i + 1; if (c >= hn) break; if (c + 1 < hn && hf[c + 1] < hf[c]) c++; if (hf[c] >= lf) break; heap[i] = heap[c]; hf[i] = hf[c]; i = c; }
    heap[i] = lk; hf[i] = lf; return top; };
  const hu = k => Math.hypot(k % gw - ex, ((k / gw) | 0) - ey);
  seen[s] = st; g[s] = 0; from[s] = -1; push(s, hu(s));
  let found = false, iter = 0;
  while (hn > 0 && iter++ < G.n * 3) {
    const k = pop(); if (k === e) { found = true; break; }
    const i = k % gw, j = (k / gw) | 0;
    for (let dj = -1; dj <= 1; dj++) for (let di = -1; di <= 1; di++) {
      if (!di && !dj) continue; const u = i + di, v = j + dj; if (u < 0 || v < 0 || u >= gw || v >= gh) continue;
      const m = v * gw + u; if (!land[m] && !allowSea) continue;
      const ng = g[k] + (di && dj ? 1.414 : 1) * (cost[m] + cost[k]) * 0.5;
      if (seen[m] !== st || ng < g[m] - 1e-4) { seen[m] = st; g[m] = ng; from[m] = k; push(m, ng + hu(m)); }
    }
  }
  if (!found) return null;
  const pts = []; for (let k = e; k >= 0; k = from[k]) pts.push([W.X0 + (k % gw) * cs, W.Y0 + ((k / gw) | 0) * csz]);
  pts.reverse(); pts[0] = [x0, z0]; pts[pts.length - 1] = [x1, z1];
  return pts;
}
function smooth(pts, it = 2) {
  let p = pts;
  for (let n = 0; n < it; n++) { const q = [p[0]]; for (let i = 0; i < p.length - 1; i++) { const a = p[i], b = p[i + 1]; q.push([a[0] * 0.75 + b[0] * 0.25, a[1] * 0.75 + b[1] * 0.25], [a[0] * 0.25 + b[0] * 0.75, a[1] * 0.25 + b[1] * 0.75]); } q.push(p[p.length - 1]); p = q; }
  return p;
}
function resample(pts, step) {
  const out = [pts[0]]; let carry = 0;
  for (let i = 1; i < pts.length; i++) { const a = pts[i - 1], b = pts[i], L = Math.hypot(b[0] - a[0], b[1] - a[1]); let d = step - carry;
    while (d <= L) { const t = d / L; out.push([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]); d += step; } carry = L - (d - step); }
  const last = pts[pts.length - 1]; if (Math.hypot(out[out.length - 1][0] - last[0], out[out.length - 1][1] - last[1]) > step * 0.3) out.push(last);
  return out;
}
const plen = p => { let L = 0; for (let i = 1; i < p.length; i++) L += Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1]); return L; };
function trim(p, r0, r1) { // эхлэл, төгсгөлөөс r0, r1 зайтай цэгүүдийг хасна
  const a = p[0], b = p[p.length - 1];
  return p.filter(q => Math.hypot(q[0] - a[0], q[1] - a[1]) > r0 && Math.hypot(q[0] - b[0], q[1] - b[1]) > r1);
}
class Track { // эхнээс төгсгөл рүү явах зам
  constructor(p) { this.p = p; this.c = [0]; for (let i = 1; i < p.length; i++) this.c.push(this.c[i - 1] + Math.hypot(p[i][0] - p[i - 1][0], p[i][1] - p[i - 1][1])); this.L = this.c[this.c.length - 1]; }
  at(s) {
    s = THREE.MathUtils.clamp(s, 0, this.L); let lo = 1, hi = this.c.length - 1;
    while (lo < hi) { const m = (lo + hi) >> 1; if (this.c[m] < s) lo = m + 1; else hi = m; }
    const a = this.p[lo - 1], b = this.p[lo], t = (s - this.c[lo - 1]) / Math.max(this.c[lo] - this.c[lo - 1], 1e-6);
    return [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, Math.atan2(-(b[1] - a[1]), b[0] - a[0])];
  }
}

// ---------------- загварууд ----------------
const horseParts = (c = '#6b4426', mane = '#2a1c12') => [
  [new THREE.BoxGeometry(2.6, 1.1, 0.9), c, M(0, 1.75)],
  [new THREE.BoxGeometry(0.5, 1.2, 0.45), c, M(1.45, 2.4, 0, 1, 1, 1, 0, 0, -0.55)],
  [new THREE.BoxGeometry(0.9, 0.45, 0.42), c, M(2.0, 2.8, 0, 1, 1, 1, 0, 0, -0.3)],
  ...[[-1, -0.3], [-1, 0.3], [1, -0.3], [1, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.25, 1.3, 0.25), c, M(x, 0.65, z)]),
  [new THREE.BoxGeometry(0.2, 1.0, 0.2), mane, M(-1.45, 1.6, 0, 1, 1, 1, 0, 0, 0.35)],
];
const riderParts = (deel = '#2c5aa0', hat = '#8a1f1f') => [
  [new THREE.BoxGeometry(0.75, 1.3, 0.7), deel, M(0, 2.95)],
  [new THREE.BoxGeometry(0.3, 0.9, 0.95), deel, M(0, 2.2)],
  [new THREE.IcosahedronGeometry(0.33, 0), '#d9a77c', M(0.05, 3.85)],
  [new THREE.ConeGeometry(0.42, 0.55, 6), hat, M(0.05, 4.2)],
];
function boatGeo(sail = '#efe6d0') {
  return merge([
    [new THREE.BoxGeometry(9, 1.6, 3), '#5a3c22', M(0, 0.4)],
    [new THREE.ConeGeometry(1.5, 3.2, 4), '#5a3c22', M(5.6, 0.4, 0, 1, 1, 1.0, 0, Math.PI / 4, -Math.PI / 2)],
    [new THREE.CylinderGeometry(0.16, 0.2, 9, 5), '#3e2a18', M(0.6, 5.2)],
    [new THREE.BoxGeometry(0.15, 5.4, 5.2), sail, M(0.9, 5.8, 0, 1, 1, 1, 0, 0.25, 0)],
  ]);
}
function inst(geo, mat, n, scene, shadow = true) {
  const im = new THREE.InstancedMesh(geo, mat, Math.max(n, 1)); im.count = n; im.frustumCulled = false;
  im.castShadow = shadow; im.receiveShadow = shadow; scene.add(im); return im;
}
const _m4 = new THREE.Matrix4(), _q = new THREE.Quaternion(), _e = new THREE.Euler(0, 0, 0, 'YXZ'), _p = new THREE.Vector3(), _s = new THREE.Vector3();
const setI = (im, i, x, y, z, ry, sc, rz = 0, rx = 0) => { _e.set(rx, ry, rz, 'YZX'); _q.setFromEuler(_e); _m4.compose(_p.set(x, y, z), _q, _s.set(sc, sc, sc)); im.setMatrixAt(i, _m4); };
const hideI = (im, i) => { _m4.makeScale(0, 0, 0); im.setMatrixAt(i, _m4); };

// сүрэг (шувуу, загас): шэйдэрээр эргэлдэнэ
function flockMesh(scene, list, kind) {
  const geo = new THREE.BufferGeometry();
  if (kind === 'fish') { // бие + сүүл, хэвтээ
    geo.setAttribute('position', new THREE.Float32BufferAttribute([0.9, 0, 0, -0.5, 0, 0.32, -0.5, 0, -0.32, -0.45, 0, 0, -1.1, 0, 0.35, -1.1, 0, -0.35], 3));
    geo.setAttribute('aTip', new THREE.Float32BufferAttribute([0, 0, 0, 0, 1, 1], 1));
  } else {
    geo.setAttribute('position', new THREE.Float32BufferAttribute([0, 0, 0.9, 0, 0, -0.7, 1.6, 0, -0.2, 0, 0, 0.9, -1.6, 0, -0.2, 0, 0, -0.7, 0, 0, 0.9, 0, -0.15, -0.7, 0, 0.12, -0.1], 3));
    geo.setAttribute('aTip', new THREE.Float32BufferAttribute([0, 0, 1, 0, 1, 0, 0, 0, 0], 1));
  }
  const g = new THREE.InstancedBufferGeometry(); g.attributes.position = geo.attributes.position; g.setAttribute('aTip', geo.attributes.aTip);
  const C = [], P = []; for (const [x, y, z, R, sp, ph, sz] of list) { C.push(x, y, z); P.push(R, sp, ph, sz); }
  g.setAttribute('aC', new THREE.InstancedBufferAttribute(new Float32Array(C), 3));
  g.setAttribute('aP', new THREE.InstancedBufferAttribute(new Float32Array(P), 4));
  g.instanceCount = list.length;
  const fish = kind === 'fish';
  const mat = new THREE.ShaderMaterial({
    side: THREE.DoubleSide, fog: true, uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
    vertexShader: `#include <common>
#include <fog_pars_vertex>
attribute vec3 aC; attribute vec4 aP; attribute float aTip; uniform float uTime;
void main(){
  float a = aP.z + uTime*aP.y;
  float rr = aP.x * (${fish ? '0.65 + 0.35*sin(uTime*0.6 + aP.z*5.0)' : '1.0'});
  vec3 c = aC + vec3(cos(a)*rr, ${fish ? '0.0' : 'sin(uTime*0.8 + aP.z*3.0)*2.5'}, sin(a)*rr);
  vec3 fw = normalize(vec3(-sin(a), 0.0, cos(a)) * sign(aP.y));
  vec3 rt = normalize(cross(fw, vec3(0,1,0)));
  vec3 p = position * aP.w;
  ${fish ? 'p.z += aTip * sin(uTime*9.0 + aP.z*7.0) * 0.25 * aP.w; vec3 w = c + fw*p.x - rt*p.z;'
    : 'p.y += aTip * sin(uTime*7.0 + aP.z*13.0) * 1.0 * aP.w; vec3 w = c + rt*p.x + vec3(0,1,0)*p.y + fw*p.z;'}
  vec4 mvPosition = viewMatrix * vec4(w,1.0); gl_Position = projectionMatrix * mvPosition;
  #include <fog_vertex>
}`,
    fragmentShader: `#include <common>
#include <fog_pars_fragment>
uniform float uNight;
void main(){ gl_FragColor = vec4(mix(${fish ? 'vec3(0.16,0.24,0.28)' : 'vec3(0.96,0.96,0.94)'}, vec3(0.12,0.14,0.18), uNight*0.7), 1.0);
#include <fog_fragment>
}`,
  });
  mat.uniforms.uTime = U.uTime; mat.uniforms.uNight = U.uNight;
  const m = new THREE.Mesh(g, mat); m.frustumCulled = false; scene.add(m); return m;
}

// ---------------- 1. далайн амьтад ----------------
function buildSea(scene) {
  dists();
  const r = rng(303);
  const seaRing = (x, z, R, lim) => { for (let k = 0; k < 10; k++) { const a = k / 10 * TAU; if (heightAt(x + Math.cos(a) * R, z + Math.sin(a) * R) > lim) return false; } return heightAt(x, z) < lim; };
  // халим: эргээс хол гүн далайд
  const whales = [];
  for (let k = 0; k < 30000 && whales.length < 44; k++) {
    const [x, z] = rndPt(r); if (landDist(x, z) < 16 || heightAt(x, z) > -15 || !seaRing(x, z, 110, -10)) continue;
    if (whales.some(w => Math.hypot(w.x - x, w.z - z) < 650)) continue;
    whales.push({ x, z, R: 50 + r() * 40, a0: r() * TAU, w: (r() < 0.5 ? 1 : -1) * (0.05 + r() * 0.03), off: r(), per: 18 + r() * 6, sc: 2.2 + r() * 0.6 });
  }
  const whaleGeo = merge([
    [new THREE.SphereGeometry(1, 10, 7), '#34465a', M(0, 0, 0, 6.5, 1.9, 2.3)],
    [new THREE.SphereGeometry(1, 10, 7), '#a9b4bc', M(0.6, -0.7, 0, 5.4, 1.1, 1.8)],
    [new THREE.ConeGeometry(1.5, 5, 6), '#34465a', M(-7.6, 0.1, 0, 1, 1, 0.7, 0, 0, Math.PI / 2)],
    [new THREE.BoxGeometry(1.4, 0.25, 6.4), '#2b3a4c', M(-10.2, 0.2)],
    [new THREE.ConeGeometry(0.5, 1.4, 4), '#2b3a4c', M(-2.5, 1.9, 0, 1, 1, 0.4, 0, 0, 0.5)],
    [new THREE.BoxGeometry(2.2, 0.2, 1.0), '#2b3a4c', M(1.8, -0.9, 1.9, 1, 1, 1, 0.5, 0.3, 0)],
    [new THREE.BoxGeometry(2.2, 0.2, 1.0), '#2b3a4c', M(1.8, -0.9, -1.9, 1, 1, 1, -0.5, -0.3, 0)],
  ]);
  DBG.whales = whales.slice(0, 4).map(w => [Math.round(w.x), Math.round(w.z)]); DBG.nw = whales.length;
  const wIm = inst(whaleGeo, lam(), whales.length, scene);
  const spout = inst(new THREE.ConeGeometry(1.1, 7, 8, 1, true).rotateX(Math.PI).translate(0, 3.5, 0),
    new THREE.MeshBasicMaterial({ color: 0xf4f8ff, transparent: true, opacity: 0.6, depthWrite: false }), whales.length, scene, false);
  spout.renderOrder = 4;
  // дельфин: эргийн ойролцоо
  const pods = [];
  for (let k = 0; k < 40000 && pods.length < 36; k++) {
    const [x, z] = rndPt(r); const ld = landDist(x, z); if (ld < 3 || ld > 12 || heightAt(x, z) > -3 || !seaRing(x, z, 46, -1.2)) continue;
    if (pods.some(p => Math.hypot(p.x - x, p.z - z) < 500)) continue;
    pods.push({ x, z, R: 34 + r() * 10, a0: r() * TAU, w: (r() < 0.5 ? 1 : -1) * (0.22 + r() * 0.1), off: r(), n: 4 + Math.floor(r() * 3) });
  }
  const dol = []; pods.forEach(p => { for (let i = 0; i < p.n; i++) dol.push([p, i, (r() - 0.5) * 7, r()]); });
  const dolGeo = merge([
    [new THREE.SphereGeometry(1, 9, 6), '#6f8393', M(0, 0, 0, 2.3, 0.62, 0.66)],
    [new THREE.SphereGeometry(1, 9, 6), '#d3dde3', M(0.2, -0.22, 0, 1.9, 0.42, 0.5)],
    [new THREE.ConeGeometry(0.24, 0.9, 5), '#6f8393', M(2.55, -0.05, 0, 1, 1, 1, 0, 0, -Math.PI / 2)],
    [new THREE.ConeGeometry(0.4, 0.9, 4), '#5c6f7e', M(-0.2, 0.75, 0, 1, 1, 0.3, 0, 0, 0.6)],
    [new THREE.BoxGeometry(0.5, 0.12, 1.6), '#5c6f7e', M(-2.4, 0.05)],
  ]);
  DBG.pods = pods.slice(0, 4).map(w => [Math.round(w.x), Math.round(w.z)]); DBG.np = pods.length;
  const dIm = inst(dolGeo, lam(), dol.length, scene);
  // загасны сүрэг: гүехэн ус
  const fish = [];
  for (let k = 0; k < 40000 && fish.length < 70 * 12; k++) {
    const [x, z] = rndPt(r); const h = heightAt(x, z), ld = landDist(x, z); if (ld < 1 || ld > 4 || h > -1.2 || h < -7 || !seaRing(x, z, 14, -0.8)) continue;
    if (fish.length && fish.some((f, i) => i % 12 === 0 && Math.hypot(f[0] - x, f[2] - z) < 220)) continue;
    const sp = (r() < 0.5 ? 1 : -1) * (0.5 + r() * 0.3), ph = r() * TAU;
    for (let i = 0; i < 12; i++) fish.push([x + (r() - 0.5) * 5, -Math.min(0.7, -h * 0.3), z + (r() - 0.5) * 5, 9 + r() * 6, sp * (0.9 + r() * 0.2), ph + (r() - 0.5) * 0.9, 1.9 + r() * 0.6]);
  }
  DBG.fish = [0, 12, 24].filter(i => fish[i]).map(i => [Math.round(fish[i][0]), Math.round(fish[i][2])]); DBG.nf = fish.length / 12;
  const fishM = flockMesh(scene, fish, 'fish');
  // цахлай: эргийн дээгүүр
  const gulls = [];
  for (let k = 0; k < 30000 && gulls.length < 50 * 4; k++) {
    const [x, z] = rndPt(r); const ld = landDist(x, z); if (ld < 1 || ld > 5) continue;
    if (gulls.length && gulls.some((g, i) => i % 4 === 0 && Math.hypot(g[0] - x, g[2] - z) < 350)) continue;
    const sp = (r() < 0.5 ? 1 : -1) * (0.35 + r() * 0.15), ph = r() * TAU, h = 16 + r() * 14, R = 22 + r() * 20;
    for (let i = 0; i < 4; i++) gulls.push([x, h + (r() - 0.5) * 5, z, R + (r() - 0.5) * 8, sp, ph + i * 0.5 + r() * 0.3, 1.5 + r() * 0.3]);
  }
  const gullM = flockMesh(scene, gulls, 'bird');

  const ss = (a, b, x) => { const t = THREE.MathUtils.clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
  return {
    update(t, d) {
      const vis = d < 2600; wIm.visible = spout.visible = dIm.visible = vis; fishM.visible = d < 1300; gullM.visible = d < 1500;
      if (!vis) return;
      whales.forEach((w, i) => {
        const a = w.a0 + t * w.w, x = w.x + Math.cos(a) * w.R, z = w.z + Math.sin(a) * w.R, head = Math.atan2(-Math.cos(a) * Math.sign(w.w), -Math.sin(a) * Math.sign(w.w));
        const ph = ((t / w.per + w.off) % 1 + 1) % 1;
        const dive = ph < 0.6 ? 0 : ph < 0.74 ? ss(0.6, 0.74, ph) : ph < 0.9 ? 1 : 1 - ss(0.9, 1.0, ph);
        const pitch = ph > 0.6 && ph < 0.74 ? -Math.sin(Math.PI * (ph - 0.6) / 0.14) * 0.75 : ph > 0.9 ? Math.sin(Math.PI * (ph - 0.9) / 0.1) * 0.25 : 0;
        const y = -0.45 * w.sc - dive * 12 + Math.sin(t * 0.8 + i) * 0.2;
        setI(wIm, i, x, y, z, head, w.sc, pitch);
        if (i === 0) DBG.w0 = [x, y, z, ph];
        const sp = (ph > 0.04 && ph < 0.2 ? Math.sin(Math.PI * (ph - 0.04) / 0.16) : 0) + (ph > 0.3 && ph < 0.44 ? Math.sin(Math.PI * (ph - 0.3) / 0.14) : 0);
        if (sp > 0.02) { const hx = x + Math.cos(head) * 4.5 * w.sc, hz = z - Math.sin(head) * 4.5 * w.sc; _q.identity(); _m4.compose(_p.set(hx, 0.6, hz), _q, _s.set((0.6 + sp * 0.6) * w.sc * 0.8, sp * 1.4 * w.sc, (0.6 + sp * 0.6) * w.sc * 0.8)); spout.setMatrixAt(i, _m4); }
        else hideI(spout, i);
      });
      wIm.instanceMatrix.needsUpdate = true; spout.instanceMatrix.needsUpdate = true;
      dol.forEach(([p, i, lat, k], n) => {
        const a = p.a0 + t * p.w - i * 0.09, R = p.R + lat, x = p.x + Math.cos(a) * R, z = p.z + Math.sin(a) * R, head = Math.atan2(-Math.cos(a) * Math.sign(p.w), -Math.sin(a) * Math.sign(p.w));
        const j = ((t * 0.42 + p.off + i * 0.11 + k * 0.05) % 1 + 1) % 1;
        let y = -0.25, pitch = Math.sin(t * 2 + i) * 0.08;
        if (j < 0.3) { const s = j / 0.3; y = Math.sin(Math.PI * s) * 3.4 - 0.5; pitch = Math.cos(Math.PI * s) * 0.85; }
        setI(dIm, n, x, y * 1.6, z, head, 2.1, pitch);
        if (n === 0) DBG.d0 = [x, y, z];
      });
      dIm.instanceMatrix.needsUpdate = true;
    },
  };
}

// ---------------- 4. худалдааны зам, Ям өртөө, жингийн цуваа ----------------
function buildRoads(scene, cities, game) {
  dists();
  const towns = cities.list.filter(o => !o.c.kind);
  const G = makeGrid(4, towns.map(o => [o.c.x, o.c.y, 90]));
  const pairs = new Set(), roads = [];
  for (const a of towns) {
    const nb = towns.filter(b => b !== a).map(b => [b, Math.hypot(b.c.x - a.c.x, b.c.y - a.c.y)]).filter(([, d]) => d < 2700).sort((p, q) => p[1] - q[1]).slice(0, 2);
    for (const [b, d] of nb) {
      const key = a.c.id < b.c.id ? a.c.id + '_' + b.c.id : b.c.id + '_' + a.c.id; if (pairs.has(key)) continue; pairs.add(key);
      const raw = aStar(G, a.c.x, a.c.y, b.c.x, b.c.y, false); if (!raw) continue;
      let p = resample(smooth(raw, 3), 9); if (plen(p) > d * 1.9) continue;
      p = trim(p, 70 * a.sc, 70 * b.sc); if (p.length < 8) continue;
      if (p.some(q => heightAt(q[0], q[1]) < 0.35)) continue; // далайгаар гарахгүй
      roads.push(p);
    }
  }
  // замын тор (газрын дээр)
  const P = [], C = [], I = [], cA = new THREE.Color('#9c7446'), cB = new THREE.Color('#c49a62'), HW = 2.0;
  for (const p of roads) {
    const base = P.length / 3;
    p.forEach((q, i) => {
      const a = p[Math.max(i - 1, 0)], b = p[Math.min(i + 1, p.length - 1)], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz) || 1, nx = -dz / L, nz = dx / L;
      for (const s of [-1, -0.4, 0.4, 1]) { const x = q[0] + nx * HW * s, z = q[1] + nz * HW * s; P.push(x, Math.max(heightAt(x, z), 0.4) + 0.22, z); const c = Math.abs(s) > 0.5 ? cA : cB; C.push(c.r, c.g, c.b); }
      if (i) { const v = base + i * 4; for (let k = 0; k < 3; k++) { const a0 = v - 4 + k, b0 = v + k; I.push(a0, a0 + 1, b0, a0 + 1, b0 + 1, b0); } }
    });
  }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3)); g.setIndex(I); g.computeVertexNormals();
  const roadMesh = new THREE.Mesh(g, lam({ polygonOffset: true, polygonOffsetFactor: -3, polygonOffsetUnits: -3 })); roadMesh.receiveShadow = true; scene.add(roadMesh);
  // Ям өртөө
  const yam = merge([
    [new THREE.CylinderGeometry(3, 3, 2.4, 10), '#f2ece0', M(0, 1.2)],
    [new THREE.ConeGeometry(3.3, 1.7, 10), '#e2d6bd', M(0, 3.25)],
    [new THREE.CylinderGeometry(0.45, 0.45, 0.4, 8), '#8a5a3a', M(0, 4.2)],
    [new THREE.BoxGeometry(0.15, 1.6, 0.9), '#8a3a2a', M(2.95, 0.8)],
    [new THREE.CylinderGeometry(0.15, 0.15, 1.6, 5), '#5a3c22', M(-1, 0.8, 5)], [new THREE.CylinderGeometry(0.15, 0.15, 1.6, 5), '#5a3c22', M(4, 0.8, 5)],
    [new THREE.BoxGeometry(5.2, 0.18, 0.18), '#5a3c22', M(1.5, 1.4, 5)],
    ...horseParts('#7a4a26').map(([gg, c, m]) => [gg, c, new THREE.Matrix4().multiplyMatrices(M(0.5, 0, 6.4, 0.9, 0.9, 0.9, 0, 0.2, 0), m)]),
    [new THREE.CylinderGeometry(0.12, 0.12, 9, 5), '#5a3c22', M(-3.6, 4.5, -2)],
    [new THREE.BoxGeometry(2.4, 1.5, 0.08), '#2f6fd6', M(-2.35, 8.1, -2)],
  ]);
  const st = [];
  for (const p of game ? [] : roads) { // тоглоомд Ям өртөө тоглоомын өөрийнх (бодит) тул хуурмагийг тавихгүй
    const tr = new Track(p);
    for (let s = 320; s < tr.L - 250; s += 680) { const [x, z, ang] = tr.at(s), nx = Math.sin(ang), nz = Math.cos(ang);
      const px = x + nx * 11, pz = z + nz * 11; if (!solidLand(px, pz)) continue; st.push([px, heightAt(px, pz) - 0.1, pz, ang]); }
  }
  DBG.rp = roads.slice(0, 3).map(p => p[p.length >> 1].map(Math.round));
  DBG.roads = roads.length; DBG.yam = st.slice(0, 3).map(q => [Math.round(q[0]), Math.round(q[2])]); DBG.ny = st.length;
  const yIm = inst(yam, lam(), st.length, scene); st.forEach(([x, y, z, a], i) => setI(yIm, i, x, y, z, a, 1.25));
  // жин: морьтон + ачаатай 2 морь
  const leadGeo = merge([...horseParts('#5a3a20'), ...riderParts('#7a5a2a', '#3a2a1a')]);
  const packGeo = merge([...horseParts('#8a6038'), [new THREE.BoxGeometry(1.4, 0.8, 1.5), '#c8b089', M(-0.2, 2.6)], [new THREE.BoxGeometry(1.0, 0.5, 1.1), '#8a3a2a', M(-0.2, 3.2)]]);
  const trav = roads.map((p, i) => ({ tr: new Track(p), sp: 6 + (i % 4), off: i * 977.3 }));
  const lIm = inst(leadGeo, lam(), trav.length, scene), pIm = inst(packGeo, lam(), trav.length * 2, scene);
  return {
    roads,
    update(t, d) {
      roadMesh.visible = d < 6000; yIm.visible = d < 2600;
      const vis = d < 2200; lIm.visible = pIm.visible = vis; if (!vis) return;
      trav.forEach(({ tr, sp, off }, i) => {
        const m = ((off + t * sp) % (2 * tr.L) + 2 * tr.L) % (2 * tr.L), back = m > tr.L, s = back ? 2 * tr.L - m : m, dir = back ? -1 : 1;
        for (let k = 0; k < 3; k++) {
          const [x, z, a] = tr.at(s - dir * k * 5.5), ang = back ? a + Math.PI : a, bob = Math.abs(Math.sin(t * 4 + k + i)) * 0.15;
          const y = Math.max(heightAt(x, z), 0.4) + bob;
          if (k === 0) setI(lIm, i, x, y, z, ang, 1.15); else setI(pIm, i * 2 + k - 1, x, y, z, ang, 1.05);
        }
      });
      lIm.instanceMatrix.needsUpdate = true; pIm.instanceMatrix.needsUpdate = true;
    },
  };
}

// ---------------- 3. нөөцийн цэг, эрдэнэсийн авдар ----------------
function buildLoot(scene, cities, roads, game, more = []) {
  const r = rng(808), avoid = cities.list.map(o => [o.c.x, o.c.y, o.c.kind ? 120 : 200 * o.sc]).concat(more);
  const RH = new Set(); for (const p of roads) for (const q of p) RH.add(Math.floor(q[0] / 40) + ',' + Math.floor(q[1] / 40));
  const nearRoad = (x, z) => { const i = Math.floor(x / 40), j = Math.floor(z / 40); for (let dj = -1; dj <= 1; dj++) for (let di = -1; di <= 1; di++) if (RH.has((i + di) + ',' + (j + dj))) return true; return false; };
  const free = (x, z, R) => solidLand(x, z) && heightAt(x, z) > 1.2 && seaDist(x, z) > 4 && !avoid.some(([cx, cz, rr]) => (x - cx) ** 2 + (z - cz) ** 2 < (rr + R) ** 2) && !nearRoad(x, z);
  const isSand = (x, z) => { const c = colAt(x, z); return c[0] > 0.55 && c[0] - c[2] > 0.17 && c[1] < c[0]; };
  const T = { wood: [], stone: [], gold: [], food: [] }, chests = [], used = [];
  for (let k = 0; k < 40000 && used.length < (game ? 0 : 170); k++) {
    const [x, z] = rndPt(r); if (!free(x, z, 30) || used.some(([ux, uz]) => (ux - x) ** 2 + (uz - z) ** 2 < 260 * 260)) continue;
    const sand = isSand(x, z), north = z < W.Y0 + 900;
    const ty = sand ? (r() < 0.6 ? 'gold' : 'stone') : north ? (r() < 0.5 ? 'stone' : 'wood') : ['wood', 'food', 'stone', 'gold', 'wood', 'food'][Math.floor(r() * 6)];
    used.push([x, z]); T[ty].push([x, heightAt(x, z) - 0.15, z, r() * TAU, 2.2 + r() * 0.5]);
  }
  for (let k = 0; k < 40000 && chests.length < (game ? 0 : 48); k++) {
    const [x, z] = rndPt(r); if (!free(x, z, 20) || used.some(([ux, uz]) => (ux - x) ** 2 + (uz - z) ** 2 < 200 * 200)) continue;
    used.push([x, z]); chests.push([x, heightAt(x, z) - 0.05, z, r() * TAU, 3.0]);
  }
  const log = (x, y, z, ry, l = 5) => [new THREE.CylinderGeometry(0.55, 0.55, l, 7), '#7a5230', M(x, y, z, 1, 1, 1, Math.PI / 2, ry, 0)];
  const geos = {
    wood: merge([log(0, 0.55, -1.1, 0), log(0, 0.55, 0, 0), log(0, 0.55, 1.1, 0), log(0, 1.45, -0.55, 0), log(0, 1.45, 0.55, 0), log(0, 2.3, 0, 0),
      [new THREE.CylinderGeometry(0.9, 1.0, 1.0, 8), '#8a6038', M(4.2, 0.5, 1.5)], [new THREE.CylinderGeometry(0.85, 0.85, 0.06, 8), '#d6b27a', M(4.2, 1.02, 1.5)],
      [new THREE.BoxGeometry(0.12, 1.6, 0.12), '#4a3220', M(4.2, 1.6, 1.5, 1, 1, 1, 0, 0, 0.4)], [new THREE.BoxGeometry(0.6, 0.4, 0.08), '#9aa0a6', M(3.9, 2.3, 1.5)]]),
    stone: merge([[new THREE.DodecahedronGeometry(1.6, 0), '#8d8f93', M(0, 1.0, 0, 1.2, 0.9, 1)], [new THREE.DodecahedronGeometry(1.2, 0), '#7c7e83', M(2.0, 0.7, 1.2)],
      [new THREE.DodecahedronGeometry(1.0, 0), '#9a9b9e', M(-1.8, 0.6, 1.0)], [new THREE.BoxGeometry(1.4, 0.9, 0.9), '#b5b3ab', M(1.4, 0.45, -1.8)],
      [new THREE.BoxGeometry(1.4, 0.9, 0.9), '#aaa79e', M(-0.4, 0.45, -2.2, 1, 1, 1, 0, 0.4, 0)], [new THREE.BoxGeometry(1.4, 0.9, 0.9), '#b5b3ab', M(0.6, 1.35, -2.0, 1, 1, 1, 0, 0.2, 0)]]),
    gold: merge([[new THREE.DodecahedronGeometry(1.8, 0), '#5b5247', M(0, 1.1, 0, 1.3, 1, 1.1)], [new THREE.DodecahedronGeometry(1.1, 0), '#6a6055', M(2.2, 0.7, 0.8)],
      ...[[0.6, 2.4, 0.9], [-0.9, 2.0, -0.6], [1.9, 1.5, 0.1], [0.2, 1.8, -1.4], [2.6, 0.5, 1.9], [-1.6, 0.4, 1.6]].map(([x, y, z]) => [new THREE.OctahedronGeometry(0.7, 0), '#ffd23a', M(x, y, z)]),
      [new THREE.BoxGeometry(1.6, 0.6, 1.0), '#6e4a2a', M(-2.4, 0.5, 1.0)], [new THREE.OctahedronGeometry(0.3, 0), '#f2c230', M(-2.4, 0.95, 1.0)], [new THREE.OctahedronGeometry(0.3, 0), '#f2c230', M(-2.0, 0.95, 0.8)]]),
    food: merge([[new THREE.CylinderGeometry(1.6, 1.8, 1.6, 9), '#d9b54a', M(0, 0.8)], [new THREE.ConeGeometry(1.7, 1.8, 9), '#e2c25a', M(0, 2.5)],
      [new THREE.CylinderGeometry(1.2, 1.4, 1.2, 9), '#cfaa40', M(3.4, 0.6, 1.0)], [new THREE.ConeGeometry(1.3, 1.4, 9), '#ddbc52', M(3.4, 1.9, 1.0)],
      ...[-2.5, -1, 0.5, 2, 3.5].map(x => [new THREE.BoxGeometry(0.15, 1.1, 0.15), '#6e4a2a', M(x, 0.55, -2.6)]), [new THREE.BoxGeometry(6.2, 0.12, 0.12), '#6e4a2a', M(0.5, 0.85, -2.6)]]),
  };
  const meshes = Object.keys(T).map(k => { const im = inst(geos[k], lam(k === 'gold' ? { emissive: new THREE.Color(0x3a2800) } : {}), T[k].length, scene); T[k].forEach(([x, y, z, ry, sc], i) => setI(im, i, x, y, z, ry, sc)); return im; });
  const chestGeo = merge([
    [new THREE.BoxGeometry(2.6, 1.3, 1.7), '#7a4a22', M(0, 0.65)],
    [new THREE.BoxGeometry(2.7, 0.18, 1.8), '#e8b830', M(0, 1.25)], [new THREE.BoxGeometry(0.2, 1.32, 1.76), '#e8b830', M(-0.9, 0.65)], [new THREE.BoxGeometry(0.2, 1.32, 1.76), '#e8b830', M(0.9, 0.65)],
    [new THREE.SphereGeometry(1, 8, 5), '#ffd34a', M(0, 1.3, 0, 1.15, 0.45, 0.7)],
    [new THREE.BoxGeometry(2.6, 0.35, 1.7), '#8a5428', M(0, 1.9, -1.15, 1, 1, 1, -1.1, 0, 0)], [new THREE.BoxGeometry(2.7, 0.1, 0.25), '#e8b830', M(0, 2.5, -1.35, 1, 1, 1, -1.1, 0, 0)],
    [new THREE.BoxGeometry(0.3, 0.35, 0.1), '#e8b830', M(0, 0.95, 0.88)],
  ]);
  DBG.chests = chests.slice(0, 3).map(q => [Math.round(q[0]), Math.round(q[2])]); DBG.res = Object.fromEntries(Object.entries(T).map(([k, v]) => [k, v.slice(0, 2).map(q => [Math.round(q[0]), Math.round(q[2])])]));
  const cIm = inst(chestGeo, lam({ emissive: new THREE.Color(0x1a1000) }), chests.length, scene); chests.forEach(([x, y, z, ry, sc], i) => setI(cIm, i, x, y, z, ry, sc));
  // авдрын гялалзах оч
  const SP = [], SD = []; chests.forEach(([x, y, z]) => { for (let i = 0; i < 5; i++) { SP.push(x + (r() - 0.5) * 8, y + 4.5 + r() * 5, z + (r() - 0.5) * 6); SD.push(r(), 0.8 + r() * 0.6, r() * TAU, 0); } });
  const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.Float32BufferAttribute(SP, 3)); sg.setAttribute('aD', new THREE.Float32BufferAttribute(SD, 4));
  const spark = new THREE.Points(sg, pointsMat(`float a = exp(-d*5.0) * vA; gl_FragColor = vec4(vec3(1.0,0.85,0.35)*a*1.8, a);`,
    `vec3 w = position + vec3(0.0, sin(uTime*1.3 + aD.z)*0.6, 0.0); float tw = max(sin(uTime*(2.0+aD.x*3.0) + aD.z), 0.0); float size = 6.5*aD.y*(0.3 + tw); vA = tw;`, THREE.AdditiveBlending));
  spark.frustumCulled = false; spark.renderOrder = 9; scene.add(spark);
  return { free, used, isSand, update(t, d) { const v = d < 2000; meshes.forEach(m => m.visible = v); cIm.visible = v; spark.visible = d < 1400; } };
}

// ---------------- 5. цаг агаар: хойд нутагт цас, цөлд шороон шуурга ----------------
function buildWeather(scene) {
  const r = rng(515);
  // цас: камерын эргэн тойронд (дэлхийд бэхлэгдсэн) бөөмс
  const N = 2600, B = new THREE.Vector3(1500, 220, 1500), D = [], P = [];
  for (let i = 0; i < N; i++) { P.push(0, 0, 0); D.push(r(), r(), r(), r()); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('aD', new THREE.Float32BufferAttribute(D, 4));
  const snowMat = pointsMat(`float a = (1.0 - d) * vA; gl_FragColor = vec4(vec3(0.98,0.99,1.0), a);`,
    `vec3 B = vec3(${B.x.toFixed(1)}, ${B.y.toFixed(1)}, ${B.z.toFixed(1)});
  vec3 q = aD.xyz * B + vec3(uTime*4.0 + sin(uTime*0.6 + aD.w*20.0)*5.0, -uTime*(7.0 + aD.w*6.0), uTime*1.5);
  vec3 lo = uC - B*0.5; lo.y = 0.0;
  vec3 w = lo + mod(q - lo, B);
  float north = smoothstep(${(W.Y0 + 1050).toFixed(1)}, ${(W.Y0 + 750).toFixed(1)}, w.z);
  float size = 4.0 + aD.w*3.0; vA = north * smoothstep(0.0, 25.0, w.y) * smoothstep(B.y, B.y - 40.0, w.y);`, THREE.NormalBlending);
  snowMat.uniforms.uC = { value: new THREE.Vector3() };
  snowMat.vertexShader = snowMat.vertexShader.replace('uniform float uTime,', 'uniform vec3 uC; uniform float uTime,');
  const snow = new THREE.Points(g, snowMat); snow.frustumCulled = false; snow.renderOrder = 10; scene.add(snow);
  // шороон шуурга: цөлийн хэдэн газарт
  const isSand = (x, z) => { const c = colAt(x, z); return c[0] > 0.6 && c[0] - c[2] > 0.2 && c[1] < c[0] * 0.95; };
  const centers = [];
  for (let k = 0; k < 20000 && centers.length < 7; k++) {
    const [x, z] = rndPt(r); if (!solidLand(x, z) || !isSand(x, z) || z < W.Y0 + 1100) continue;
    let s = 0; for (let i = 0; i < 12; i++) { const a = i / 12 * TAU; if (isSand(x + Math.cos(a) * 250, z + Math.sin(a) * 250)) s++; } if (s < 10) continue;
    if (centers.some(([cx, cz]) => Math.hypot(cx - x, cz - z) < 1600)) continue;
    centers.push([x, z, r() * TAU]);
  }
  DBG.storms = centers.map(c => [Math.round(c[0]), Math.round(c[1])]);
  const DP = [], DD = [], DC = [];
  for (const [x, z, a] of centers) for (let i = 0; i < 360; i++) { DP.push(0, 0, 0); DC.push(x, z, a, r()); DD.push(Math.sqrt(r()), r(), r(), r()); }
  const dg = new THREE.BufferGeometry(); dg.setAttribute('position', new THREE.Float32BufferAttribute(DP, 3)); dg.setAttribute('aD', new THREE.Float32BufferAttribute(DD, 4)); dg.setAttribute('aS', new THREE.Float32BufferAttribute(DC, 4));
  const dustMat = pointsMat(`float a = (1.0 - d) * (1.0 - d) * vA; gl_FragColor = vec4(mix(vec3(0.80,0.63,0.40), vec3(0.22,0.18,0.14), uNight*0.8), a*0.42);`,
    `vec2 wd = vec2(cos(aS.z), sin(aS.z));
  vec2 c = aS.xy + wd * sin(uTime*0.03 + aS.w*6.28) * 420.0;
  float ang = aD.y*6.2832 + uTime*(0.35 - aD.x*0.2);
  float rr = aD.x * 300.0;
  vec3 w = vec3(c.x + cos(ang)*rr + wd.x*aD.z*60.0, 3.0 + aD.z*55.0*(1.1 - aD.x*0.7) + sin(uTime + aD.w*9.0)*2.0, c.y + sin(ang)*rr*0.8 + wd.y*aD.z*60.0);
  float size = 80.0 + aD.w*90.0; vA = 0.55 + 0.45*sin(uTime*0.5 + aD.w*12.0);`, THREE.NormalBlending);
  dustMat.vertexShader = dustMat.vertexShader.replace('attribute vec4 aD;', 'attribute vec4 aD; attribute vec4 aS;');
  const dust = new THREE.Points(dg, dustMat); dust.frustumCulled = false; dust.renderOrder = 10; scene.add(dust);
  return {
    update(t, d, ctl) {
      snowMat.uniforms.uC.value.set(ctl.t.x, 0, ctl.t.z);
      snow.visible = d < 2400 && ctl.t.z < W.Y0 + 1500; dust.visible = d < 4800 && centers.length > 0;
    },
  };
}

// ---------------- 2. дайрах арми ----------------
export function buildArmy(scene) {
  dists();
  let G = null;
  const riders = 24, ROW = 3;
  const riderGeo = merge([...horseParts('#5e3a1e'), ...riderParts('#2c5aa0', '#8a1f1f'),
    [new THREE.CylinderGeometry(0.07, 0.07, 6, 4), '#5a3c22', M(0.5, 4.2, 0.45, 1, 1, 1, 0, 0, -0.25)], [new THREE.ConeGeometry(0.16, 0.6, 4), '#c9ccd0', M(1.25, 7.1, 0.45, 1, 1, 1, 0, 0, -0.25)]]);
  const flagGeo = merge([...horseParts('#d8d0c0'), ...riderParts('#2c5aa0', '#8a1f1f'),
    [new THREE.CylinderGeometry(0.1, 0.1, 9, 5), '#5a3c22', M(-0.2, 7.2, 0.5)], [new THREE.BoxGeometry(2.8, 1.9, 0.08), '#c8102e', M(-1.65, 10.6, 0.5)], [new THREE.BoxGeometry(0.5, 0.9, 0.09), '#ffd770', M(-0.75, 10.6, 0.5)]]);
  const rIm = inst(riderGeo, lam(), riders, scene), fIm = inst(flagGeo, lam(), 1, scene), bIm = inst(boatGeo('#c8102e'), lam(), 3, scene);
  // замын тасархай шугам (камерын зайнаас хамаарч өргөн)
  const lineMat = new THREE.ShaderMaterial({
    side: THREE.DoubleSide, transparent: true, depthWrite: false, depthTest: false, uniforms: { uTime: U.uTime, uW: { value: 2 }, uProg: { value: 0 } },
    vertexShader: `attribute float aS; attribute float side; attribute vec2 aN; uniform float uW; varying float vS;
void main(){ vS = aS; vec3 p = position + vec3(aN.x, 0.0, aN.y) * side * uW; gl_Position = projectionMatrix * viewMatrix * vec4(p, 1.0); }`,
    fragmentShader: `uniform float uTime, uW, uProg; varying float vS;
void main(){ if (vS < uProg) discard; float k = fract(vS/(uW*7.0) - uTime*0.8); if (k > 0.55) discard; gl_FragColor = vec4(0.92,0.22,0.16,0.92); }`,
  });
  const line = new THREE.Mesh(new THREE.BufferGeometry(), lineMat); line.frustumCulled = false; line.renderOrder = 6; line.visible = false; scene.add(line);
  // тулааны тоос
  const PP = [], PD = [], r = rng(61); for (let i = 0; i < 60; i++) { PP.push(0, 0, 0); PD.push(r(), 0.8 + r() * 0.5, r() * TAU, r()); }
  const pg = new THREE.BufferGeometry(); pg.setAttribute('position', new THREE.Float32BufferAttribute(PP, 3)); pg.setAttribute('aD', new THREE.Float32BufferAttribute(PD, 4));
  const puffMat = pointsMat(`float a = (1.0 - d) * vA; gl_FragColor = vec4(0.72,0.62,0.48, a*0.5);`,
    `float t = fract(aD.x + uTime*0.25*aD.y); vec3 w = uC + vec3(cos(aD.z)*(8.0 + t*22.0), 1.0 + t*14.0, sin(aD.z)*(8.0 + t*22.0)); float size = 6.0 + t*18.0; vA = uOn * smoothstep(0.0, 0.1, t) * (1.0 - t);`, THREE.NormalBlending);
  puffMat.uniforms.uC = { value: new THREE.Vector3() }; puffMat.uniforms.uOn = { value: 0 };
  puffMat.vertexShader = puffMat.vertexShader.replace('uniform float uTime,', 'uniform vec3 uC; uniform float uOn; uniform float uTime,');
  const puff = new THREE.Points(pg, puffMat); puff.frustumCulled = false; puff.renderOrder = 9; puff.visible = false; scene.add(puff);
  const hideAll = () => { for (let i = 0; i < riders; i++) hideI(rIm, i); hideI(fIm, 0); for (let i = 0; i < 3; i++) hideI(bIm, i); rIm.instanceMatrix.needsUpdate = fIm.instanceMatrix.needsUpdate = bIm.instanceMatrix.needsUpdate = true; };
  hideAll();
  let A = null;
  const api = {
    active: () => !!A, head: new THREE.Vector3(),
    start(x0, z0, target, sc) {
      if (!G) G = makeGrid(2);
      const raw = aStar(G, x0, z0, target.x, target.y, true); if (!raw) return false;
      let p = resample(smooth(raw, 3), 6); p = trim(p, 60, 55 * sc); if (p.length < 3) p = [[x0, z0], [target.x, target.y]];
      const tr = new Track(p), dur = THREE.MathUtils.clamp(tr.L / 110, 10, 32);
      // шугам
      const pos = [], an = [], sd = [], as = [], idx = [];
      p.forEach((q, i) => { const a = p[Math.max(i - 1, 0)], b = p[Math.min(i + 1, p.length - 1)], dx = b[0] - a[0], dz = b[1] - a[1], L = Math.hypot(dx, dz) || 1, y = Math.max(heightAt(q[0], q[1]), 0) + 0.9;
        for (const s of [-1, 1]) { pos.push(q[0], y, q[1]); an.push(-dz / L, dx / L); sd.push(s); as.push(tr.c[i]); }
        if (i) { const v = i * 2; idx.push(v - 2, v, v - 1, v - 1, v, v + 1); } });
      const lg = new THREE.BufferGeometry(); lg.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); lg.setAttribute('aN', new THREE.Float32BufferAttribute(an, 2));
      lg.setAttribute('side', new THREE.Float32BufferAttribute(sd, 1)); lg.setAttribute('aS', new THREE.Float32BufferAttribute(as, 1)); lg.setIndex(idx);
      line.geometry.dispose(); line.geometry = lg; line.visible = true;
      A = { tr, dur, t: 0, target, done: false, end: 0 };
      return true;
    },
    update(dt, d) {
      lineMat.uniforms.uW.value = THREE.MathUtils.clamp(d * 0.0055, 2.2, 30);
      if (!A) return null;
      A.t += dt; const { tr } = A, sp = tr.L / A.dur, head = Math.min(A.t * sp, tr.L);
      lineMat.uniforms.uProg.value = head;
      let ev = null;
      const fade = A.done ? THREE.MathUtils.clamp(1 - (A.t - A.end - 5) / 1.5, 0, 1) : 1;
      const boats = [];
      for (let i = 0; i <= riders; i++) {
        const row = Math.floor((i + ROW - 1) / ROW), col = i === 0 ? 1 : (i - 1) % ROW;
        const s = Math.max(head - row * 9, 0);
        let [x, z, a] = tr.at(s); const nx = Math.sin(a), nz = Math.cos(a), lat = (col - 1) * 4.8;
        x += nx * lat; z += nz * lat;
        if (A.done) { const k = i * 2.39996; x += Math.cos(k) * (6 + (i % 5) * 4.5); z += Math.sin(k) * (6 + (i % 5) * 4.5); }
        const h = heightAt(x, z), sea = h < 0.3, bob = A.done ? Math.abs(Math.sin(A.t * 9 + i)) * 0.4 : Math.abs(Math.sin(A.t * 11 + i * 1.7)) * 0.35;
        const im = i === 0 ? fIm : rIm, ii = i === 0 ? 0 : i - 1;
        if (sea || fade <= 0) { hideI(im, ii); if (sea && fade > 0 && row % 3 === 0 && boats.length < 3) boats.push([x - nx * lat, z - nz * lat, a]); }
        else setI(im, ii, x, Math.max(h, 0.4) + bob, z, a, 2.0 * fade);
      }
      for (let b = 0; b < 3; b++) { if (b < boats.length) { const [x, z, a] = boats[b]; setI(bIm, b, x, Math.sin(A.t * 1.6 + b) * 0.25, z, a, 2.2); } else hideI(bIm, b); }
      rIm.instanceMatrix.needsUpdate = fIm.instanceMatrix.needsUpdate = bIm.instanceMatrix.needsUpdate = true;
      const [hx, hz] = tr.at(head); api.head.set(hx, Math.max(heightAt(hx, hz), 0), hz);
      if (!A.done && head >= tr.L - 0.01) { A.done = true; A.end = A.t; ev = 'arrive'; puff.visible = true; puffMat.uniforms.uC.value.copy(api.head); line.visible = false; }
      puffMat.uniforms.uOn.value = A.done ? THREE.MathUtils.clamp(1 - (A.t - A.end - 4) / 2, 0, 1) : 0;
      if (A.done && A.t - A.end > 7) { A = null; puff.visible = false; hideAll(); ev = 'end'; }
      return ev;
    },
  };
  return api;
}

// ---------------- 7. тал нутгийн мал сүрэг: адуу, хонь бэлчинэ, малчин морьтой ----------------
function buildSteppeHerds(scene, loot) {
  const r = rng(4711), herds = [], sites = [];
  const open = (x, z) => [[0, 0], [30, 0], [-30, 0], [0, 30], [0, -30]].every(([a, b]) => { const v = vegAt(x + a, z + b); return v[0] + v[1] + v[2] < 0.1; }); // ойгүй задгай тал
  const green = (x, z) => { const c = colAt(x, z); return c[1] > c[0] + 0.01 && c[1] > c[2] && !loot.isSand(x, z) && open(x, z); };
  const ok = (x, z) => loot.free(x, z, 45) && green(x, z) && z > W.Y0 + 700 && !sites.some(([a, b]) => (a - x) ** 2 + (b - z) ** 2 < 170 * 170) && !loot.used.some(([a, b]) => (a - x) ** 2 + (b - z) ** 2 < 60 * 60);
  // тал нутагт (Монгол, Казах, Орос) олон, бусад ногоон газар цөөн
  for (let k = 0; k < 30000 && sites.length < 46; k++) { const x = -600 + r() * 4600, z = 400 + r() * 3600; if (ok(x, z)) sites.push([x, z]); }
  for (let k = 0; k < 30000 && sites.length < 70; k++) { const [x, z] = rndPt(r); if (ok(x, z)) sites.push([x, z]); }
  const H = [], S = [], R = [];
  for (const [hx, hz] of sites) {
    const kind = r() < 0.55 ? 'h' : 's', n = (kind === 'h' ? 7 : 10) + Math.floor(r() * 8), y = Math.max(heightAt(hx, hz), 0.5) - 0.1;
    const h = { x: hx, z: hz, y, ph: r() * TAU, list: [], rider: -1, kind };
    for (let i = 0; i < n; i++) { const a = r() * TAU, d = Math.sqrt(r()) * (kind === 'h' ? 13 : 10);
      const A = kind === 'h' ? H : S; h.list.push([A, A.length, Math.cos(a) * d, Math.sin(a) * d, r() * TAU, 0.08 + r() * 0.1, 2 + r() * 3]); A.push(r()); }
    if (r() < 0.65) { h.rider = R.length; R.push(r()); }
    herds.push(h);
  }
  const horseG = merge([
    [new THREE.BoxGeometry(2.6, 1.1, 0.9), '#ffffff', M(0, 1.75)],
    [new THREE.BoxGeometry(0.5, 1.2, 0.45), '#ffffff', M(1.45, 2.4, 0, 1, 1, 1, 0, 0, -0.55)],
    [new THREE.BoxGeometry(0.9, 0.45, 0.42), '#ffffff', M(2.0, 2.8, 0, 1, 1, 1, 0, 0, -0.3)],
    ...[[-1, -0.3], [-1, 0.3], [1, -0.3], [1, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.25, 1.3, 0.25), '#ffffff', M(x, 0.65, z)]),
    [new THREE.BoxGeometry(0.2, 1.0, 0.2), '#202020', M(-1.45, 1.6, 0, 1, 1, 1, 0, 0, 0.35)],
  ]);
  const sheepG = merge([
    [new THREE.OctahedronGeometry(0.8, 0), '#ffffff', M(0, 1.0, 0, 1.3, 0.85, 0.9)],
    [new THREE.BoxGeometry(0.5, 0.45, 0.4), '#3a3028', M(1.0, 1.15)],
    ...[[-0.5, -0.3], [-0.5, 0.3], [0.5, -0.3], [0.5, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.16, 0.6, 0.16), '#3a3028', M(x, 0.3, z)]),
  ]);
  const riderG = merge([
    [new THREE.BoxGeometry(2.6, 1.1, 0.9), '#6b4426', M(0, 1.75)],
    [new THREE.BoxGeometry(0.5, 1.2, 0.45), '#6b4426', M(1.45, 2.4, 0, 1, 1, 1, 0, 0, -0.55)],
    [new THREE.BoxGeometry(0.9, 0.45, 0.42), '#6b4426', M(2.0, 2.8, 0, 1, 1, 1, 0, 0, -0.3)],
    ...[[-1, -0.3], [-1, 0.3], [1, -0.3], [1, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.25, 1.3, 0.25), '#5a381e', M(x, 0.65, z)]),
    [new THREE.BoxGeometry(0.2, 1.0, 0.2), '#202020', M(-1.45, 1.6, 0, 1, 1, 1, 0, 0, 0.35)],
    [new THREE.BoxGeometry(0.75, 1.3, 0.7), '#2f5d9c', M(-0.1, 2.9)],
    [new THREE.BoxGeometry(0.45, 0.45, 0.45), '#d9a77a', M(-0.1, 3.8)],
    [new THREE.ConeGeometry(0.42, 0.55, 6), '#c9372d', M(-0.1, 4.25)],
    [new THREE.CylinderGeometry(0.05, 0.05, 3.2, 4), '#5a4632', M(0.5, 3.6, 0.45, 1, 1, 1, 0, 0, -0.5)], // уурга
  ]);
  const bob = () => { const m = lam(); m.onBeforeCompile = sh => {
      sh.uniforms.uTime = U.uTime;
      sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nuniform float uTime;')
        .replace('#include <begin_vertex>', `#include <begin_vertex>
float ph = instanceMatrix[3].y*7.0 + float(gl_InstanceID)*1.7;
transformed.y -= max(position.x - 0.6, 0.0) * (0.5 + 0.5*sin(uTime*0.9 + ph)) * 0.9;`); };
    m.customProgramCacheKey = () => 'herd2'; return m; };
  const mk = (geo, list, pal, sc, mat) => { const im = new THREE.InstancedMesh(geo, mat, Math.max(list.length, 1)); im.count = list.length;
    const c = new THREE.Color(); list.forEach((k, i) => { c.set(pal[Math.floor(k * pal.length)]); im.setColorAt(i, c); });
    im.castShadow = true; im.receiveShadow = true; im.frustumCulled = false; im.userData.sc = sc; scene.add(im); return im; };
  const hIm = mk(horseG, H, ['#6b4426', '#3a2a1c', '#8a5a30', '#d8d0c0', '#2a2220', '#a0703c', '#b08a5a'], 1.0, bob());
  const sIm = mk(sheepG, S, ['#f1ece0', '#e8e0cc', '#f6f2e8', '#f1ece0', '#3a3028', '#8a6a4a'], 1.0, bob());
  const rIm = mk(riderG, R, ['#ffffff'], 1.05, lam());
  const m4 = new THREE.Matrix4(), sv = new THREE.Vector3();
  const set = (im, i, x, y, z, ry) => { const s = im.userData.sc; m4.makeRotationY(ry); m4.scale(sv.set(s, s, s)); m4.setPosition(x, y, z); im.setMatrixAt(i, m4); };
  const place = (h, t) => {
    const cx = h.x + Math.sin(t * 0.021 + h.ph) * 28, cz = h.z + Math.cos(t * 0.017 + h.ph * 1.3) * 28; // сүрэг аажим нүүнэ
    for (const [A, i, ox, oz, ph, w, a] of h.list) {
      const tt = t * w + ph, x = cx + ox + Math.sin(tt) * a, z = cz + oz + Math.cos(tt * 0.8) * a * 0.8;
      const vx = Math.cos(tt) * a * w + Math.cos(t * 0.021 + h.ph) * 28 * 0.021, vz = -Math.sin(tt * 0.8) * a * 0.64 * w - Math.sin(t * 0.017 + h.ph * 1.3) * 28 * 0.017;
      set(A === H ? hIm : sIm, i, x, h.y, z, -Math.atan2(vz, vx));
    }
    if (h.rider >= 0) { const a = t * 0.045 + h.ph, Rr = h.kind === 'h' ? 21 : 17; set(rIm, h.rider, cx + Math.cos(a) * Rr, h.y, cz + Math.sin(a) * Rr, -Math.atan2(Math.cos(a), -Math.sin(a))); }
  };
  herds.forEach(h => place(h, 0));
  [hIm, sIm, rIm].forEach(im => im.instanceMatrix.needsUpdate = true);
  DBG.herds = herds.length; DBG.herd0 = sites.slice(0, 6);
  return {
    sites,
    update(t, d, ctl) {
      const v = d < 1300; hIm.visible = sIm.visible = rIm.visible = v; if (!v) return;
      const R2 = (d * 1.6 + 250) ** 2;
      for (const h of herds) if ((h.x - ctl.t.x) ** 2 + (h.z - ctl.t.z) ** 2 < R2) place(h, t);
      hIm.instanceMatrix.needsUpdate = true; sIm.instanceMatrix.needsUpdate = true; rIm.instanceMatrix.needsUpdate = true;
    },
  };
}

export function buildExtras(scene, cities, game = false, more = []) { // game: тоглоомд нөөц, авдар, Ям нь тоглоомын бодит өгөгдлөөс
  const T0 = performance.now();
  const sea = buildSea(scene); const T1 = performance.now();
  const roads = buildRoads(scene, cities, game); const T2 = performance.now();
  const loot = buildLoot(scene, cities, roads.roads, game, more); const T3 = performance.now();
  const herds = buildSteppeHerds(scene, loot);
  const weather = buildWeather(scene); const T4 = performance.now();
  window.__ext = { ms: [T1 - T0, T2 - T1, T3 - T2, T4 - T3].map(v => Math.round(v)), dbg: DBG };
  let t = 0;
  return {
    update(dt, camera, ctl) {
      t += dt; const d = ctl.dist;
      sea.update(t, d); roads.update(t, d); loot.update(t, d); weather.update(t, d, ctl); herds.update(t, d, ctl);
    },
  };
}
