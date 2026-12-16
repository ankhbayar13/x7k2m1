// Амьд байдал: мод, үүл, шувуу, утаа, адуу мал, хөлөг онгоц, тэмээн жин, шөнийн гэрэл
import * as THREE from 'three';
import { W, heightAt, isLand, solidLand, vegAt, colAt, rng } from './world.js';
import { U } from './terrain.js';
import { WU } from './water.js';

const col = h => new THREE.Color(h);
export function merge(parts) { // [[geo, color, matrix]]
  const P = [], N = [], C = [], v = new THREE.Vector3(), n3 = new THREE.Matrix3();
  for (const [g0, c, m] of parts) {
    const g = g0.index ? g0.toNonIndexed() : g0; g.computeVertexNormals();
    const p = g.attributes.position.array, nn = g.attributes.normal.array, cc = col(c); n3.getNormalMatrix(m);
    for (let i = 0; i < p.length; i += 3) {
      v.set(p[i], p[i + 1], p[i + 2]).applyMatrix4(m); P.push(v.x, v.y, v.z);
      v.set(nn[i], nn[i + 1], nn[i + 2]).applyMatrix3(n3).normalize(); N.push(v.x, v.y, v.z); C.push(cc.r, cc.g, cc.b);
    }
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('normal', new THREE.Float32BufferAttribute(N, 3)); g.setAttribute('color', new THREE.Float32BufferAttribute(C, 3));
  return g;
}
export const M = (x = 0, y = 0, z = 0, sx = 1, sy = 1, sz = 1, rx = 0, ry = 0, rz = 0) => new THREE.Matrix4().compose(new THREE.Vector3(x, y, z), new THREE.Quaternion().setFromEuler(new THREE.Euler(rx, ry, rz)), new THREE.Vector3(sx, sy, sz));
const fixHeight = g => { g.computeBoundingSphere(); return g; };

// ------------- салхинд найгах материал -------------
function swayMat(amount, key) {
  const m = new THREE.MeshLambertMaterial({ vertexColors: true });
  m.onBeforeCompile = sh => {
    sh.uniforms.uTime = U.uTime; sh.uniforms.uWin = U.uWin; sh.uniforms.uAut = U.uAut;
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', '#include <common>\nuniform float uWin, uAut; varying float vSz;')
      .replace('#include <color_fragment>', `#include <color_fragment>
{ float leaf = smoothstep(0.015, 0.08, diffuseColor.g - diffuseColor.r), lat = smoothstep(4600.0, 3000.0, vSz);
  vec3 au = mix(vec3(0.55, 0.3, 0.05), vec3(0.62, 0.12, 0.04), fract(vSz*0.013)) ;
  diffuseColor.rgb = mix(diffuseColor.rgb, au, uAut * leaf * (0.35 + 0.5*lat));
  diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.8, 0.85, 0.9), uWin * lat * (0.25 + 0.45*leaf)); } // өвөл: мод цастай`);
    sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nuniform float uTime; varying float vSz;')
      .replace('#include <begin_vertex>', `#include <begin_vertex>
vSz = modelMatrix[3].z;
#ifdef USE_INSTANCING
 vSz = instanceMatrix[3].z;
 float ph = instanceMatrix[3].x*0.07 + instanceMatrix[3].z*0.05;
 float k = max(position.y, 0.0); k *= k * ${amount.toFixed(4)};
 transformed.x += sin(uTime*1.7 + ph) * k; transformed.z += cos(uTime*1.3 + ph*1.3) * k*0.6;
#endif`);
  };
  m.customProgramCacheKey = () => key + 's'; return m;
}

// ------------- мод -------------
function treeGeos() {
  const trunk = c => new THREE.CylinderGeometry(0.22, 0.32, 1, 4, 1, true).translate(0, 0.5, 0);
  const con = merge([
    [trunk(), '#5b4330', M(0, 0, 0, 1, 2.2, 1)],
    [new THREE.ConeGeometry(1.9, 4.2, 6, 1, true).translate(0, 2.1, 0), '#2f5a34', M(0, 1.6)],
    [new THREE.ConeGeometry(1.25, 3.6, 6, 1, true).translate(0, 1.8, 0), '#3a6b3e', M(0, 4.0)],
  ]);
  const dec = merge([
    [trunk(), '#6a4e34', M(0, 0, 0, 1.1, 2.6, 1.1)],
    [new THREE.IcosahedronGeometry(1.9, 0), '#4f7d37', M(0, 4.0, 0, 1.15, 1, 1.15)],
    [new THREE.OctahedronGeometry(1.3, 0), '#5c8a3d', M(0.9, 4.8, 0.4)],
  ]);
  const pp = [[new THREE.CylinderGeometry(0.2, 0.3, 1, 5).translate(0, 0.5, 0), '#7a5c3a', M(0, 0, 0, 1, 7, 1, 0, 0, 0.12)]];
  for (let i = 0; i < 5; i++) pp.push([new THREE.ConeGeometry(0.45, 3.8, 3).translate(0, 1.9, 0), i % 2 ? '#3f7a2c' : '#4c8a34', M(0.84, 6.9, 0, 1, 1, 0.5, 0, i * 1.26, -1.25)]);
  const palm = merge(pp);
  const bush = merge([
    [new THREE.IcosahedronGeometry(1, 0), '#ffffff', M(0, 0.7, 0, 1.3, 0.85, 1.2)],
    [new THREE.IcosahedronGeometry(0.8, 0), '#e8eee0', M(0.9, 0.55, 0.3, 1, 0.8, 1)],
    [new THREE.IcosahedronGeometry(0.7, 0), '#f4f8ee', M(-0.6, 0.5, 0.7, 1, 0.8, 1)],
  ]);
  const tp = [];
  for (let i = 0; i < 6; i++) { // өвсний бут: нимгэн навчнууд
    const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute([-0.09, 0, 0, 0.09, 0, 0, 0, 1, 0.12], 3));
    tp.push([g, i % 2 ? '#ffffff' : '#dfe8cf', M(Math.cos(i * 2.1) * 0.25, 0, Math.sin(i * 2.1) * 0.25, 1, 0.7 + (i % 3) * 0.25, 1, (i % 3 - 1) * 0.35, i * 1.05, (i % 2 - 0.5) * 0.5)]);
  }
  const tuft = merge(tp);
  { const n = tuft.attributes.normal.array; for (let i = 0; i < n.length; i += 3) { n[i] *= 0.3; n[i + 1] = 1; n[i + 2] *= 0.3; } } // дээрээс гэрэлтэнэ
  for (const g of [con, dec, palm, bush, tuft]) fixHeight(g);
  return { con, dec, palm, bush, tuft };
}

class Trees {
  constructor(scene, cities) {
    const G = treeGeos(); this.T = 360; this.cache = new Map(); this.key = '';
    this.caps = [12000, 12000, 6000, 12000, 16000];
    this.meshes = ['con', 'dec', 'palm', 'bush', 'tuft'].map((k, i) => {
      const cap = this.caps[i], mt = swayMat([0.003, 0.003, 0.0016, 0.004, 0.05][i], 'tree' + i);
      if (i === 4) mt.side = THREE.DoubleSide;
      const im = new THREE.InstancedMesh(G[k], mt, cap);
      im.count = 0; im.castShadow = i < 4; im.receiveShadow = true; im.frustumCulled = false;
      im.instanceColor = new THREE.InstancedBufferAttribute(new Float32Array(cap * 3), 3);
      scene.add(im); return im;
    });
    this.avoid = cities.list.map(o => [o.c.x, o.c.y, (['steppe', 'home', 'forest', 'khitan', 'alamut', 'tibet'].includes(o.c.style) ? 70 : 145) * o.sc]);
  }
  tile(ti, tj) {
    const k = ti + '_' + tj; if (this.cache.has(k)) return this.cache.get(k);
    const r = rng(ti * 7919 + tj * 104729 + 3), T = this.T, g = 6.2, out = [[], [], [], [], []];
    const av = this.avoid.filter(([x, z, R]) => x > ti * T - R && x < (ti + 1) * T + R && z > tj * T - R && z < (tj + 1) * T + R);
    for (let a = 0; a < T; a += g) for (let b = 0; b < T; b += g) {
      const x = ti * T + a + r() * g, z = tj * T + b + r() * g;
      if (x < W.X0 || x > W.X1 || z < W.Y0 || z > W.Y1) continue;
      const v = vegAt(x, z), tot = v[0] + v[1] + v[2];
      // ойн дунд нүх, цоорхой
      const clump = 0.55 + 0.45 * Math.sin(x * 0.021 + Math.sin(z * 0.017) * 2) * Math.sin(z * 0.019 + x * 0.004);
      if (r() > tot * 1.15 * clump) { // мод биш бол: бут, өвс
        const cc = colAt(x, z), gr = cc[1] - cc[0], sand = cc[0] - cc[1];
        const pb = gr > 0.04 ? 0.09 : sand > 0.06 ? 0.012 : 0.05, pt = gr > 0.04 ? 0.5 : sand > 0.06 ? 0.03 : 0.3;
        const q = r(); if (q > pb + pt) continue;
        const h = heightAt(x, z); if (h < 1.4 || !isLand(x, z) || !solidLand(x, z)) continue;
        if (av.some(([cx, cz, R]) => (x - cx) ** 2 + (z - cz) ** 2 < R * R)) continue;
        const t = q < pb ? 3 : 4, n = t === 4 ? 2 + Math.floor(r() * 3) : 1;
        for (let k = 0; k < n; k++) out[t].push(x + (r() - 0.5) * 5, h - 0.1, z + (r() - 0.5) * 5, t === 3 ? 0.9 + r() * 1.0 : 1.7 + r() * 1.4, r() * 6.28, r());
        continue;
      }
      const h = heightAt(x, z); if (h < 1.2 || h > 215) continue;
      if (z < -1150 && r() < Math.min((-1150 - z) / 300, 1) * 0.8) continue; // цастай хойд нутагт мод цөөн
      if (Math.abs(heightAt(x + 5, z) - h) > 3.6 || Math.abs(heightAt(x, z + 5) - h) > 3.6) continue;
      if (!isLand(x, z) || !solidLand(x, z)) continue;
      if (av.some(([cx, cz, R]) => (x - cx) ** 2 + (z - cz) ** 2 < R * R)) continue;
      let p = r() * tot, t = 0; if (p > v[0]) t = p > v[0] + v[1] ? 2 : 1;
      const s = (t === 2 ? 1.0 : 0.85) + r() * 0.6;
      out[t].push(x, h - 0.2, z, s, r() * 6.28, r());
    }
    const res = out.map(a => new Float32Array(a)); this.cache.set(k, res);
    if (this.cache.size > 260) this.cache.delete(this.cache.keys().next().value);
    return res;
  }
  update(ctl) {
    const on = ctl.dist < 1250; this.meshes.forEach((m, i) => { m.visible = on && (i < 3 || ctl.dist < (i === 4 ? 420 : 800)); m.castShadow = i < 4 && ctl.dist < 760; }); if (!on) return;
    const T = this.T, R = Math.min(ctl.dist * 0.95 + 260, 1400), cx = ctl.t.x, cz = ctl.t.z;
    const key = Math.round(cx / (T / 2)) + ',' + Math.round(cz / (T / 2)) + ',' + Math.round(R / 250);
    if (key === this.key) return; this.key = key;
    const tiles = [];
    for (let ti = Math.floor((cx - R) / T); ti <= Math.floor((cx + R) / T); ti++) for (let tj = Math.floor((cz - R) / T); tj <= Math.floor((cz + R) / T); tj++) {
      const d = Math.hypot((ti + 0.5) * T - cx, (tj + 0.5) * T - cz); if (d < R + T * 0.7) tiles.push([d, ti, tj]);
    }
    tiles.sort((a, b) => a[0] - b[0]);
    const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), s = new THREE.Vector3(), p = new THREE.Vector3(), up = new THREE.Vector3(0, 1, 0), c = new THREE.Color();
    const n = [0, 0, 0, 0, 0];
    const tint = [['#2b4f2f', '#3d6b3c', '#2f5e3e', '#24452a'], ['#4c7a34', '#6f8f3a', '#8f9a3c', '#a98a3a', '#5f8a40', '#3f6e2e'], ['#4c8a34', '#5e9a3c'],
      ['#4a6e2e', '#5d7d34', '#6b7a3a', '#3f6430', '#7a7440'], ['#6f9440', '#87a24a', '#9aa451', '#7d9a3e', '#a8a058']];
    for (const [d, ti, tj] of tiles) {
      const data = this.tile(ti, tj), thin = d < 450 ? 1 : d < 800 ? 2 : 4;
      for (let t = 0; t < 5; t++) {
        if (t === 4 && d > 330) continue; if (t === 3 && d > 700) continue;
        const A = data[t], im = this.meshes[t];
        for (let i = 0; i < A.length; i += 6 * thin) {
          if (n[t] >= this.caps[t]) break;
          q.setFromAxisAngle(up, A[i + 4]); const sc = A[i + 3] * (thin > 1 ? 1 + (thin - 1) * 0.25 : 1);
          m4.compose(p.set(A[i], A[i + 1], A[i + 2]), q, s.set(sc, sc * (0.9 + A[i + 5] * 0.3), sc)); im.setMatrixAt(n[t], m4);
          const tl = tint[t]; c.set(tl[Math.floor(A[i + 5] * tl.length) % tl.length]); c.multiplyScalar(1.6 + A[i + 5] * 0.5);
          im.instanceColor.setXYZ(n[t], c.r, c.g, c.b); n[t]++;
        }
      }
    }
    this.meshes.forEach((im, t) => { im.count = n[t]; im.instanceMatrix.needsUpdate = true; im.instanceColor.needsUpdate = true; });
  }
}

// ------------- үүл -------------
function cloudTex() {
  const cv = document.createElement('canvas'); cv.width = cv.height = 128; const g = cv.getContext('2d');
  const r = rng(11);
  for (let i = 0; i < 26; i++) {
    const x = 30 + r() * 68, y = 38 + r() * 56, rad = 14 + r() * 22;
    const gr = g.createRadialGradient(x, y - rad * 0.3, rad * 0.1, x, y, rad);
    gr.addColorStop(0, 'rgba(255,255,255,0.55)'); gr.addColorStop(0.6, 'rgba(235,238,245,0.32)'); gr.addColorStop(1, 'rgba(200,210,225,0)');
    g.fillStyle = gr; g.beginPath(); g.arc(x, y, rad, 0, 7); g.fill();
  }
  const t = new THREE.CanvasTexture(cv); t.colorSpace = THREE.SRGBColorSpace; return t;
}
function buildClouds(scene) {
  const r = rng(77), base = new THREE.PlaneGeometry(1, 1);
  const g = new THREE.InstancedBufferGeometry(); g.index = base.index; g.attributes.position = base.attributes.position; g.attributes.uv = base.attributes.uv;
  const P = [], S = [];
  for (let k = 0; k < 150; k++) {
    const cx = W.X0 + r() * (W.X1 - W.X0), cz = W.Y0 + r() * (W.Y1 - W.Y0), cy = 330 + r() * 160, big = 0.7 + r() * 0.9, n = 5 + Math.floor(r() * 6);
    for (let i = 0; i < n; i++) { P.push(cx + (r() - 0.5) * 260 * big, cy + (r() - 0.3) * 40, cz + (r() - 0.5) * 140 * big); S.push((110 + r() * 130) * big, r()); }
  }
  g.setAttribute('aPos', new THREE.InstancedBufferAttribute(new Float32Array(P), 3));
  g.setAttribute('aS', new THREE.InstancedBufferAttribute(new Float32Array(S), 2));
  g.instanceCount = P.length / 3;
  const mat = new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, fog: true,
    uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, { uTex: { value: cloudTex() }, uOp: { value: 1 } }]),
    vertexShader: `#include <common>
#include <fog_pars_vertex>
attribute vec3 aPos; attribute vec2 aS; uniform float uTime; varying vec2 vUv; varying float vA; varying float vH;
void main(){
  vec3 w = aPos; float span = ${(W.X1 - W.X0 + 2000).toFixed(1)};
  w.x = mod(w.x + uTime*6.0 - ${(W.X0 - 1000).toFixed(1)}, span) + ${(W.X0 - 1000).toFixed(1)};
  vec4 mv = viewMatrix * vec4(w, 1.0);
  float d = -mv.z;
  vA = smoothstep(60.0, 420.0, d) * smoothstep(0.0, 0.08, min(w.x - ${(W.X0 - 1000).toFixed(1)}, ${(W.X1 + 1000).toFixed(1)} - w.x)/span);
  float rot = aS.y*6.28; vec2 p = position.xy; p = vec2(p.x*cos(rot)-p.y*sin(rot), p.x*sin(rot)+p.y*cos(rot));
  mv.xy += p * aS.x * vec2(1.0, 0.62);
  vUv = uv; vH = position.y + 0.5;
  vec4 mvPosition = mv; gl_Position = projectionMatrix * mv;
  #include <fog_vertex>
}`,
    fragmentShader: `#include <common>
#include <fog_pars_fragment>
uniform sampler2D uTex; uniform float uOp; uniform vec3 uSunCol, uSkyCol; uniform float uNight; varying vec2 vUv; varying float vA; varying float vH;
void main(){
  vec4 t = texture2D(uTex, vUv);
  vec3 lit = mix(uSkyCol*0.75, uSunCol*0.6 + vec3(0.55), 0.35 + vH*0.6);
  lit = mix(lit, vec3(0.12,0.14,0.22), uNight*0.75);
  gl_FragColor = vec4(lit * (0.75 + t.r*0.35), t.a * vA * uOp);
  if (gl_FragColor.a < 0.01) discard;
  #include <fog_fragment>
}`,
  });
  mat.uniforms.uTime = U.uTime; mat.uniforms.uNight = U.uNight; mat.uniforms.uSunCol = WU.uSunCol; mat.uniforms.uSkyCol = WU.uSkyCol;
  const m = new THREE.Mesh(g, mat); m.frustumCulled = false; m.renderOrder = 10; scene.add(m);
  return { mesh: m, mat };
}

// ------------- шувуу (сүрэг тойрон нисэх, далавч дэвэх) -------------
function buildBirds(scene, cities) {
  const r = rng(5);
  const wing = new THREE.BufferGeometry();
  // бие + 2 далавч (далавчны үзүүр uv.x=1)
  wing.setAttribute('position', new THREE.Float32BufferAttribute([0, 0, 0.9, 0, 0, -0.7, 1.6, 0, -0.2, 0, 0, 0.9, -1.6, 0, -0.2, 0, 0, -0.7, 0, 0, 0.9, 0, -0.15, -0.7, 0, 0.12, -0.1], 3));
  wing.setAttribute('aTip', new THREE.Float32BufferAttribute([0, 0, 1, 0, 1, 0, 0, 0, 0], 1));
  const g = new THREE.InstancedBufferGeometry(); g.attributes.position = wing.attributes.position; g.setAttribute('aTip', wing.attributes.aTip);
  const C = [], Pm = [];
  const centers = [];
  cities.list.forEach((o, i) => { if (i % 2 === 0) centers.push([o.c.x + (r() - 0.5) * 200, o.c.y + (r() - 0.5) * 200]); });
  for (const lk of W.lakes.slice(0, 20)) { /* нуурын төв */ }
  for (let k = 0; k < 40; k++) { const x = W.X0 + r() * (W.X1 - W.X0), z = W.Y0 + r() * (W.Y1 - W.Y0); if (isLand(x, z)) centers.push([x, z]); }
  for (const [x, z] of centers) {
    const h = Math.max(heightAt(x, z), 0) + 45 + r() * 50, eagle = r() < 0.25, n = eagle ? 1 + Math.floor(r() * 2) : 8 + Math.floor(r() * 10);
    const R = eagle ? 60 + r() * 50 : 40 + r() * 60, sp = (eagle ? 0.12 : 0.3) * (r() < 0.5 ? 1 : -1), ph0 = r() * 6.28;
    for (let i = 0; i < n; i++) { C.push(x, h + (r() - 0.5) * 10, z); Pm.push(R + (r() - 0.5) * 14, sp, ph0 + (eagle ? i * 3 : (r() - 0.5) * 0.35), eagle ? 3.2 : 1.1 + r() * 0.3); }
  }
  g.setAttribute('aC', new THREE.InstancedBufferAttribute(new Float32Array(C), 3));
  g.setAttribute('aP', new THREE.InstancedBufferAttribute(new Float32Array(Pm), 4));
  g.instanceCount = C.length / 3;
  const mat = new THREE.ShaderMaterial({
    side: THREE.DoubleSide, fog: true, uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
    vertexShader: `#include <common>
#include <fog_pars_vertex>
attribute vec3 aC; attribute vec4 aP; attribute float aTip; uniform float uTime;
void main(){
  float a = aP.z + uTime*aP.y; float big = step(2.0, aP.w);
  vec3 c = aC + vec3(cos(a)*aP.x, sin(uTime*0.7 + aP.z*3.0)*4.0, sin(a)*aP.x);
  vec3 fw = normalize(vec3(-sin(a), 0.0, cos(a)) * sign(aP.y));
  vec3 rt = normalize(cross(fw, vec3(0,1,0)));
  vec3 p = position * aP.w;
  float fl = sin(uTime*(big > 0.5 ? 2.0 : 11.0) + aP.z*13.0) * (big > 0.5 ? 0.25 : 1.0);
  p.y += aTip * fl * 1.1 * aP.w;
  vec3 w = c + rt*p.x + vec3(0,1,0)*p.y + fw*p.z + vec3(0, -0.25*abs(p.x)*big, 0);
  vec4 mvPosition = viewMatrix * vec4(w,1.0); gl_Position = projectionMatrix * mvPosition;
  #include <fog_vertex>
}`,
    fragmentShader: `#include <common>
#include <fog_pars_fragment>
uniform float uNight;
void main(){ gl_FragColor = vec4(mix(vec3(0.13,0.11,0.1), vec3(0.02), uNight), 1.0);
#include <fog_fragment>
}`,
  });
  mat.uniforms.uTime = U.uTime; mat.uniforms.uNight = U.uNight;
  const m = new THREE.Mesh(g, mat); m.frustumCulled = false; scene.add(m); return m;
}

// ------------- цэг бөөмс (утаа, гэрэл) -------------
export const PSCALE = { value: 500 };
export function pointsMat(frag, extraV, blending) {
  const mat = new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, blending, fog: true,
    uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, { uScale: { value: 500 } }]),
    vertexShader: `#include <common>
#include <fog_pars_vertex>
attribute vec4 aD; uniform float uTime, uScale, uNight; varying float vA; varying float vT;
void main(){ ${extraV}
  vec4 mvPosition = viewMatrix * vec4(w,1.0); gl_Position = projectionMatrix * mvPosition;
  gl_PointSize = clamp(size * uScale / -mvPosition.z, 0.0, 120.0);
  #include <fog_vertex>
}`,
    fragmentShader: `#include <common>
#include <fog_pars_fragment>
uniform float uNight; varying float vA; varying float vT;
void main(){ vec2 q = gl_PointCoord*2.0-1.0; float d = dot(q,q); if (d > 1.0) discard; ${frag}
#include <fog_fragment>
}`,
  });
  mat.uniforms.uTime = U.uTime; mat.uniforms.uNight = U.uNight; mat.uniforms.uScale = PSCALE; return mat;
}
function buildSmoke(scene, src) {
  const P = [], D = [], r = rng(9), K = 6;
  for (const s of src) for (let i = 0; i < K; i++) { P.push(s.x, s.y, s.z); D.push(i / K, 0.8 + r() * 0.4, r() * 6.28, r()); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('aD', new THREE.Float32BufferAttribute(D, 4));
  const mat = pointsMat(`float a = (1.0 - d) * vA; gl_FragColor = vec4(mix(vec3(0.78,0.77,0.75), vec3(0.25,0.26,0.3), uNight*0.8), a*0.42);`,
    `float t = fract(aD.x + uTime*0.06*aD.y); vT = t;
  vec3 w = position + vec3(t*t*16.0 + sin(t*6.0+aD.z)*1.5, t*22.0, t*t*6.0 + cos(t*5.0+aD.z)*1.5);
  float size = 2.0 + t*9.0; vA = smoothstep(0.0, 0.12, t) * (1.0 - t);`, THREE.NormalBlending);
  const m = new THREE.Points(g, mat); m.frustumCulled = false; m.renderOrder = 8; scene.add(m); return m;
}
function buildLights(scene, src) {
  const P = [], D = [], r = rng(4);
  for (const s of src) { P.push(s.x, s.y, s.z); D.push(r(), 0.7 + r() * 0.6, r() * 6.28, 0); }
  const g = new THREE.BufferGeometry(); g.setAttribute('position', new THREE.Float32BufferAttribute(P, 3)); g.setAttribute('aD', new THREE.Float32BufferAttribute(D, 4));
  const mat = pointsMat(`float a = exp(-d*4.0) * vA; gl_FragColor = vec4(vec3(1.0,0.7,0.35)*a*1.6, a);`,
    `vec3 w = position; float size = 7.0*aD.y; vA = uNight * (0.75 + 0.25*sin(uTime*(3.0+aD.x*4.0) + aD.z));`, THREE.AdditiveBlending);
  const m = new THREE.Points(g, mat); m.frustumCulled = false; m.renderOrder = 9; scene.add(m); return m;
}

// ------------- адуу, хонь -------------
function buildHerds(scene, cities) {
  const horse = merge([
    [new THREE.BoxGeometry(2.6, 1.1, 0.9), '#ffffff', M(0, 1.75)],
    [new THREE.BoxGeometry(0.5, 1.2, 0.45), '#ffffff', M(1.45, 2.4, 0, 1, 1, 1, 0, 0, -0.55)],
    [new THREE.BoxGeometry(0.9, 0.45, 0.42), '#ffffff', M(2.0, 2.8, 0, 1, 1, 1, 0, 0, -0.3)],
    ...[[-1, -0.3], [-1, 0.3], [1, -0.3], [1, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.25, 1.3, 0.25), '#ffffff', M(x, 0.65, z)]),
    [new THREE.BoxGeometry(0.2, 1.0, 0.2), '#202020', M(-1.45, 1.6, 0, 1, 1, 1, 0, 0, 0.35)],
  ]);
  const sheep = merge([
    [new THREE.OctahedronGeometry(0.8, 0), '#ffffff', M(0, 1.0, 0, 1.3, 0.85, 0.9)],
    [new THREE.BoxGeometry(0.5, 0.45, 0.4), '#3a3028', M(1.0, 1.15)],
    ...[[-0.5, -0.3], [-0.5, 0.3], [0.5, -0.3], [0.5, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.16, 0.6, 0.16), '#3a3028', M(x, 0.3, z)]),
  ]);
  const r = rng(21), H = [], S = [];
  for (const o of cities.list) {
    const st = o.c.style; if (!['steppe', 'home', 'khitan', 'oasis', 'tibet', 'forest', 'rus', 'nordic', 'islam'].includes(st)) continue;
    const many = st === 'steppe' || st === 'home' || st === 'khitan';
    const groups = many ? 3 : 1;
    for (let gI = 0; gI < groups; gI++) {
      const a = r() * 6.28, d = (st === 'home' ? 105 : 62) + r() * 45, gx = o.c.x + Math.cos(a) * d, gz = o.c.y + Math.sin(a) * d;
      if (!isLand(gx, gz) || !solidLand(gx, gz)) continue;
      const isSheep = r() < 0.45, n = (many ? 10 : 5) + Math.floor(r() * 10);
      for (let i = 0; i < n; i++) {
        const x = gx + (r() - 0.5) * 30, z = gz + (r() - 0.5) * 30; if (!isLand(x, z) || !solidLand(x, z)) continue;
        (isSheep ? S : H).push([x, heightAt(x, z), z, r() * 6.28, r()]);
      }
    }
  }
  const mk = (geo, list, pal, sc) => {
    const mat = new THREE.MeshLambertMaterial({ vertexColors: true });
    mat.onBeforeCompile = sh => {
      sh.uniforms.uTime = U.uTime;
      sh.vertexShader = sh.vertexShader.replace('#include <common>', '#include <common>\nuniform float uTime;')
        .replace('#include <begin_vertex>', `#include <begin_vertex>
float ph = instanceMatrix[3].x*0.31 + instanceMatrix[3].z*0.17;
transformed.y -= max(position.x - 0.6, 0.0) * (0.5 + 0.5*sin(uTime*0.9 + ph)) * 0.9;`);
    };
    mat.customProgramCacheKey = () => 'herd';
    const im = new THREE.InstancedMesh(geo, mat, Math.max(list.length, 1)); im.count = list.length;
    const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0), c = new THREE.Color();
    list.forEach(([x, y, z, ry, k], i) => { q.setFromAxisAngle(up, ry); m4.compose(new THREE.Vector3(x, y - 0.1, z), q, new THREE.Vector3(sc, sc, sc)); im.setMatrixAt(i, m4); c.set(pal[Math.floor(k * pal.length)]); im.setColorAt(i, c); });
    im.castShadow = true; im.receiveShadow = true; im.frustumCulled = false; scene.add(im); return im;
  };
  return [mk(horse, H, ['#6b4426', '#3a2a1c', '#8a5a30', '#d8d0c0', '#2a2220', '#a0703c'], 0.95), mk(sheep, S, ['#f1ece0', '#e8e0cc', '#f6f2e8', '#3a3028'], 0.95)];
}

// ------------- зам дагаж хөдлөх (хөлөг, тэмээ) -------------
export class Path {
  constructor(flat) {
    this.p = []; for (let i = 0; i < flat.length; i += 2) this.p.push([flat[i], flat[i + 1]]);
    const a = this.p[0], b = this.p[this.p.length - 1]; this.loop = Math.hypot(a[0] - b[0], a[1] - b[1]) < 700;
    if (this.loop) this.p.push([a[0], a[1]]);
    this.c = [0]; for (let i = 1; i < this.p.length; i++) this.c.push(this.c[i - 1] + Math.hypot(this.p[i][0] - this.p[i - 1][0], this.p[i][1] - this.p[i - 1][1]));
    this.L = this.c[this.c.length - 1];
  }
  at(s) { // байрлал, чиглэл
    let d = this.loop ? ((s % this.L) + this.L) % this.L : (() => { const m = ((s % (2 * this.L)) + 2 * this.L) % (2 * this.L); return m; })();
    let back = false; if (!this.loop && d > this.L) { d = 2 * this.L - d; back = true; }
    let i = 1; while (i < this.c.length - 1 && this.c[i] < d) i++;
    const a = this.p[i - 1], b = this.p[i], t = (d - this.c[i - 1]) / Math.max(this.c[i] - this.c[i - 1], 1e-6);
    const x = a[0] + (b[0] - a[0]) * t, z = a[1] + (b[1] - a[1]) * t; let dx = b[0] - a[0], dz = b[1] - a[1]; if (back) { dx = -dx; dz = -dz; }
    return [x, z, Math.atan2(-dz, dx)];
  }
}
function buildShips(scene) {
  const ship = merge([
    [new THREE.BoxGeometry(9, 1.6, 3), '#5a3c22', M(0, 0.4)],
    [new THREE.ConeGeometry(1.5, 3.2, 4), '#5a3c22', M(5.6, 0.4, 0, 1, 1, 1.0, 0, Math.PI / 4, -Math.PI / 2)],
    [new THREE.BoxGeometry(2.4, 1.4, 2.8), '#6e4a2a', M(-3.6, 1.6)],
    [new THREE.CylinderGeometry(0.16, 0.2, 9, 5), '#3e2a18', M(0.6, 5.2)],
    [new THREE.BoxGeometry(0.15, 5.4, 5.2), '#efe6d0', M(0.9, 5.8, 0, 1, 1, 1, 0, 0.25, 0)],
    [new THREE.BoxGeometry(0.15, 0.9, 1.4), '#b03a2e', M(0.6, 10.0, 0.7)],
  ]);
  const routes = (W.sea || []).map(f => new Path(f)), list = [];
  routes.forEach((rt, i) => { const n = Math.max(1, Math.round(rt.L / 2200)); for (let k = 0; k < n; k++) list.push([rt, rt.L * k / n + i * 371, 14 + (i % 3) * 3]); });
  const im = new THREE.InstancedMesh(ship, new THREE.MeshLambertMaterial({ vertexColors: true }), Math.max(list.length, 1));
  im.castShadow = true; im.frustumCulled = false; scene.add(im);
  const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), p = new THREE.Vector3(), s = new THREE.Vector3(1.4, 1.4, 1.4);
  return { im, update(t) {
    list.forEach(([rt, off, sp], i) => {
      const [x, z, ang] = rt.at(off + t * sp); e.set(Math.sin(t * 1.3 + i) * 0.05, ang, Math.sin(t * 0.9 + i * 2) * 0.03); q.setFromEuler(e);
      m4.compose(p.set(x, Math.sin(t * 1.6 + i) * 0.25, z), q, s); im.setMatrixAt(i, m4);
    });
    im.instanceMatrix.needsUpdate = true;
  } };
}
function buildCaravans(scene) {
  const camel = merge([
    [new THREE.BoxGeometry(2.6, 1.2, 1.0), '#c9a36a', M(0, 2.3)],
    [new THREE.IcosahedronGeometry(0.6, 0), '#b8925a', M(-0.4, 3.0, 0, 1, 0.9, 0.9)],
    [new THREE.IcosahedronGeometry(0.55, 0), '#b8925a', M(0.6, 3.0, 0, 1, 0.9, 0.9)],
    [new THREE.BoxGeometry(0.4, 1.6, 0.4), '#c9a36a', M(1.5, 3.0, 0, 1, 1, 1, 0, 0, -0.5)],
    [new THREE.BoxGeometry(0.9, 0.4, 0.4), '#c9a36a', M(2.1, 3.7)],
    ...[[-1, -0.3], [-1, 0.3], [1, -0.3], [1, 0.3]].map(([x, z]) => [new THREE.BoxGeometry(0.25, 1.8, 0.25), '#b8925a', M(x, 0.9, z)]),
    [new THREE.BoxGeometry(1.0, 0.7, 1.5), '#8a3a2a', M(-0.4, 3.3)],
  ]);
  const routes = (W.caravan || []).map(f => new Path(f)), list = [];
  routes.forEach((rt, i) => { for (let c = 0; c < 3; c++) for (let k = 0; k < 7; k++) list.push([rt, rt.L * c / 3 + i * 900 - k * 5.5]); });
  const im = new THREE.InstancedMesh(camel, new THREE.MeshLambertMaterial({ vertexColors: true }), Math.max(list.length, 1));
  im.castShadow = true; im.frustumCulled = false; scene.add(im);
  const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), e = new THREE.Euler(), p = new THREE.Vector3(), s = new THREE.Vector3(1.1, 1.1, 1.1);
  return { im, update(t) {
    list.forEach(([rt, off], i) => {
      const [x, z, ang] = rt.at(off + t * 5); e.set(0, ang, Math.sin(t * 3 + i) * 0.03); q.setFromEuler(e);
      m4.compose(p.set(x, Math.max(heightAt(x, z), 0.4) + Math.abs(Math.sin(t * 3 + i)) * 0.15, z), q, s); im.setMatrixAt(i, m4);
    });
    im.instanceMatrix.needsUpdate = true;
  } };
}

// ------------- хойд цастай нутгийн хөх мөсөн хад (шинэ хэв маяг) -------------
function buildIce(scene, cities) {
  const shard = (h, rad, x, z, tx, tz, col) => [new THREE.ConeGeometry(rad, h, 5).translate(0, h / 2, 0), col, M(x, 0, z, 1, 1, 1, tx, 0, tz)];
  const ice = merge([
    shard(6.5, 1.3, 0, 0, 0.05, -0.08, '#bfe6ff'), shard(4.2, 1.0, 1.4, 0.6, 0.35, -0.3, '#8fd0ff'), shard(3.6, 0.9, -1.2, 0.8, -0.3, 0.25, '#d8f2ff'),
    shard(2.8, 0.8, 0.3, -1.3, 0.3, 0.35, '#7cc4f4'), [new THREE.DodecahedronGeometry(1.6, 0), '#e8f4fa', M(0, 0.4, 0, 1.4, 0.5, 1.2)],
  ]);
  const r = rng(77), L = [], avoid = cities.list.map(o => [o.c.x, o.c.y, 150 * o.sc]);
  for (let k = 0; k < 26000 && L.length < 2600; k++) {
    const x = W.X0 + r() * (W.X1 - W.X0), z = W.Y0 + r() * 900; // хойд зах
    const edge = (z - W.Y0) / 900; if (r() < edge * edge * 1.4 - 0.25) continue; // урагшаа цөөрнө
    if (!solidLand(x, z) || heightAt(x, z) < 1.4) continue;
    if (avoid.some(([cx, cz, R]) => (x - cx) ** 2 + (z - cz) ** 2 < R * R)) continue;
    const n = 1 + Math.floor(r() * 3);
    for (let i = 0; i < n; i++) { const xx = x + (r() - 0.5) * 18, zz = z + (r() - 0.5) * 18; if (!solidLand(xx, zz)) continue; L.push([xx, heightAt(xx, zz) - 0.3, zz, 1.2 + r() * 1.3, r() * 6.28]); }
  }
  const mat = new THREE.MeshLambertMaterial({ vertexColors: true, emissive: new THREE.Color(0x163448) });
  const im = new THREE.InstancedMesh(ice, mat, Math.max(L.length, 1)); im.count = L.length;
  const m4 = new THREE.Matrix4(), q = new THREE.Quaternion(), up = new THREE.Vector3(0, 1, 0), p = new THREE.Vector3(), sv = new THREE.Vector3();
  L.forEach(([x, y, z, sc, ry], i) => { q.setFromAxisAngle(up, ry); m4.compose(p.set(x, y, z), q, sv.set(sc, sc * (0.8 + (i % 5) * 0.12), sc)); im.setMatrixAt(i, m4); });
  im.castShadow = true; im.receiveShadow = true; scene.add(im); im.computeBoundingSphere(); return im;
}

export function buildLife(scene, cities) {
  const trees = new Trees(scene, cities);
  const birds = buildBirds(scene, cities);
  const smoke = buildSmoke(scene, cities.smoke);
  const lights = buildLights(scene, cities.lights);
  const herds = buildHerds(scene, cities);
  const ships = buildShips(scene), cars = buildCaravans(scene);
  const ice = buildIce(scene, cities);
  let t = 0;
  return {
    trees,
    update(dt, camera, ctl) {
      t += dt; const d = ctl.dist;
      trees.update(ctl);
      const canvas = document.querySelector('canvas'); const sc = (canvas ? canvas.height : innerHeight) / (2 * Math.tan(THREE.MathUtils.degToRad(camera.fov) / 2));
      smoke.material.uniforms.uScale.value = sc; lights.material.uniforms.uScale.value = sc;
      smoke.visible = d < 1500; ice.visible = d < 1600; birds.visible = d < 1400; herds.forEach(h => h.visible = d < 900);
      lights.visible = U.uNight.value > 0.05;
      const nearShips = d < 4500; ships.im.visible = nearShips; cars.im.visible = d < 2500;
      if (nearShips) ships.update(t); if (d < 2500) cars.update(t);
    },
  };
}
