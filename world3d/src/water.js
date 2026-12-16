// Далай, нуур, гол мөрөн
import * as THREE from 'three';
import { W, heightAt } from './world.js';
import { NOISE } from './glsl.js';
import { U } from './terrain.js';

export const WU = {
  uSunDir: { value: new THREE.Vector3(0.5, 0.6, 0.4).normalize() },
  uSunCol: { value: new THREE.Color(1, 0.95, 0.85) },
  uSkyCol: { value: new THREE.Color(0.6, 0.75, 0.9) },
  uDeep: { value: new THREE.Color(0x0b3a63) },
  uShallow: { value: new THREE.Color(0x2fa7b0) },
  uAmb: { value: 1 },
};

const COMMON = /* glsl */`
uniform float uTime, uNight, uAmb, uLake; uniform sampler2D uHeight; uniform vec4 uBounds;
uniform vec3 uSunDir, uSunCol, uSkyCol, uDeep, uShallow;
varying vec3 vWPos;
${NOISE}
float wv(vec2 p, float t){
  return vnoise(p*0.045 + t*vec2(0.045,0.028))*1.0 + vnoise(p*0.12 - t*vec2(0.035,0.065))*0.55
       + vnoise(p*0.33 + t*vec2(0.11,-0.05))*0.28 + vnoise(p*0.9 - t*vec2(0.2,0.13))*0.12;
}
vec3 shade(vec3 base, vec3 n, vec3 V, float foam, float specK){
  vec3 L = normalize(uSunDir);
  float fr = 0.02 + 0.98*pow(1.0 - max(dot(n, V), 0.0), 5.0);
  vec3 col = base * (0.35*uAmb + 0.65*max(dot(n, L), 0.0)*uSunCol);
  col = mix(col, uSkyCol, fr*0.55);
  vec3 R = reflect(-V, n);
  col += uSunCol * pow(max(dot(R, L), 0.0), 140.0) * 2.2 * specK;
  col += uSunCol * pow(max(dot(R, L), 0.0), 18.0) * 0.12 * specK;
  col = mix(col, vec3(0.95,0.97,1.0)*(0.45 + 0.55*uSunCol), foam);
  return col;
}`;

function waterMaterial() {
  return new THREE.ShaderMaterial({
    uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
    vertexShader: /* glsl */`
varying vec3 vWPos; attribute float bed; varying float vBed;
#include <fog_pars_vertex>
void main(){ vBed = bed; vec4 wp = modelMatrix * vec4(position,1.0); vWPos = wp.xyz; vec4 mvPosition = viewMatrix * wp; gl_Position = projectionMatrix * mvPosition;
#include <fog_vertex>
}`,
    fragmentShader: /* glsl */`
${COMMON}
#include <fog_pars_fragment>
// чиглэлтэй долгион (Gerstner маягийн): өндөр
float sw(vec2 p, float t){
  return sin(dot(p, vec2(0.016, 0.009)) - t*0.9)*1.0 + sin(dot(p, vec2(-0.011, 0.019)) - t*0.75)*0.8
       + sin(dot(p, vec2(0.031, -0.006)) - t*1.3)*0.45 + sin(dot(p, vec2(0.007, 0.034)) - t*1.1)*0.4;
}
varying float vBed;
void main(){
  vec2 uv = (vWPos.xz - uBounds.xy) / uBounds.zw;
  float inside = step(0.0, uv.x)*step(uv.x, 1.0)*step(0.0, uv.y)*step(uv.y, 1.0);
  float th = vBed; // ёроолын өндөр торын оройгоос (CPU): текстураас хамаарахгүй, утсан дээр алдаа гарахгүй
  float depth = uLake > 0.5 ? 12.0 : vWPos.y - th;
  vec3 V = normalize(cameraPosition - vWPos);
  float camD = length(cameraPosition - vWPos);
  float det = 1.0 - smoothstep(800.0, 6000.0, camD);
  float near = 1.0 - smoothstep(80.0, 700.0, camD);
  vec2 p = vWPos.xz; float t = uTime;
  // том долгион + жижиг долгион
  float e = 1.2, w0 = wv(p, t), s0 = sw(p, t);
  float sx = sw(p + vec2(e, 0.0), t) - s0, sz = sw(p + vec2(0.0, e), t) - s0;
  float swK = 0.9 * smoothstep(0.0, 12.0, depth) * (0.4 + 0.6*det);
  vec3 n = normalize(vec3(-((wv(p + vec2(e,0.0), t) - w0)*2.2*det + sx*swK*1.6)/e, 1.0, -((wv(p + vec2(0.0,e), t) - w0)*2.2*det + sz*swK*1.6)/e));
  if (near > 0.01) { // ойроос: нарийн долгионт гадарга
    float q0 = vnoise(p*1.3 + t*vec2(0.5, 0.3)), qx = vnoise((p + vec2(0.3, 0.0))*1.3 + t*vec2(0.5, 0.3)), qz = vnoise((p + vec2(0.0, 0.3))*1.3 + t*vec2(0.5, 0.3));
    n = normalize(n + vec3(q0 - qx, 0.0, q0 - qz) * 1.4 * near);
  }
  // гүний өнгө: эрэг ойр ногоовтор цэнхэр, гүн хар хөх
  vec3 base = mix(uShallow*1.2, mix(uShallow*0.75, uDeep, 0.55), smoothstep(0.5, 14.0, depth));
  base = mix(base, uDeep, smoothstep(14.0, 60.0, depth));
  base = mix(base, uShallow*1.35 + vec3(0.04, 0.05, 0.02), (1.0 - smoothstep(0.0, 3.5, depth))*0.65);
  // долгионы оройд гэрэл нэвтрэх
  base += uShallow * 0.25 * smoothstep(0.6, 2.0, s0) * smoothstep(4.0, 20.0, depth);
  // эргийн хөөс: эрэг рүү ирэх долгионы зураас
  float sh = 1.0 - smoothstep(0.0, 5.0, depth);
  float bn = vnoise(p*0.15 + t*0.05);
  float band1 = smoothstep(0.82, 0.97, fract(depth*0.45 - t*0.22 + bn*0.8)) * (1.0 - smoothstep(0.0, 4.5, depth));
  float band2 = smoothstep(0.86, 0.98, fract(depth*0.3 - t*0.15 + bn*1.3 + 0.5)) * (1.0 - smoothstep(0.0, 3.0, depth));
  float edgeF = 1.0 - smoothstep(0.0, 0.7, depth + (bn - 0.5)*0.4);
  float foam = max(max(band1, band2*0.8) * smoothstep(0.2, 0.6, vnoise(p*0.45 + t*0.25)), edgeF*0.9) * (1.0 - smoothstep(350.0, 800.0, camD)); // эргийн хөөс зөвхөн ойроос
  foam *= 0.5 + 0.5*sh;
  // далайн цагаан дал
  float cap = smoothstep(1.7, 2.4, s0 + (vnoise(p*0.2 - t*0.3) - 0.5)*1.4) * smoothstep(0.3, 0.7, vnoise(p*0.6 + t*0.4)) * near * smoothstep(10.0, 30.0, depth);
  foam = clamp(foam + cap*0.55, 0.0, 1.0); // далайн цагаан толбыг хассан
  // тэнгэрийн ойлт + нарны гялбаа
  vec3 L = normalize(uSunDir);
  vec3 R = reflect(-V, n);
  float fr = 0.02 + 0.98*pow(1.0 - max(dot(n, V), 0.0), 5.0);
  vec3 sky = mix(uSkyCol*1.18, uSkyCol*0.72, pow(clamp(R.y, 0.0, 1.0), 0.6));
  vec3 col = base * (0.35*uAmb + 0.65*max(dot(n, L), 0.0)*uSunCol);
  col = mix(col, sky, clamp(fr*0.85 + 0.06, 0.0, 1.0));
  float sp = max(dot(R, L), 0.0);
  col += uSunCol * (pow(sp, 220.0)*3.0 + pow(sp, 22.0)*0.16) * (1.0 - uNight*0.5);
  float gl = step(0.93, hash12(floor(p*2.5 + t*1.5))) * pow(sp, 6.0) * near;
  col += uSunCol * gl * 1.6;
  col = mix(col, vec3(0.95, 0.97, 1.0)*(0.45 + 0.55*uSunCol), foam);
  float a = mix(0.32, 0.96, smoothstep(0.0, 8.0, depth)) * smoothstep(0.0, 0.6, depth); // газрын дээгүүр гүехэн ус харагдахгүй
  if (uLake > 0.5) a *= smoothstep(0.0, 1.5, vWPos.y - th); // нуурын эрэг зөөлөн
  a = max(a, foam*0.92);
  gl_FragColor = vec4(col, a);
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
  #include <fog_fragment>
}`,
    transparent: true, depthWrite: false, fog: true,
  });
}

function riverMaterial() {
  return new THREE.ShaderMaterial({
    uniforms: THREE.UniformsUtils.merge([THREE.UniformsLib.fog, {}]),
    vertexShader: /* glsl */`
varying vec3 vWPos; varying vec2 vUv;
#include <fog_pars_vertex>
void main(){ vUv = uv; vec4 wp = modelMatrix * vec4(position,1.0); vWPos = wp.xyz; vec4 mvPosition = viewMatrix * wp; gl_Position = projectionMatrix * mvPosition;
#include <fog_vertex>
}`,
    fragmentShader: /* glsl */`
${COMMON}
varying vec2 vUv;
#include <fog_pars_fragment>
void main(){
  vec3 V = normalize(cameraPosition - vWPos);
  float t = uTime;
  float fl = vnoise(vec2(vUv.x*0.25 - t*1.6, vUv.y*4.0)) * 0.6 + vnoise(vec2(vUv.x*0.9 - t*2.6, vUv.y*9.0))*0.4;
  vec3 n = normalize(vec3((fl - 0.5)*0.5, 1.0, (vnoise(vec2(vUv.x*0.5 - t*2.0, vUv.y*6.0)) - 0.5)*0.5));
  float edge = smoothstep(0.0, 0.3, vUv.y) * smoothstep(1.0, 0.7, vUv.y);
  vec3 base = mix(uShallow*1.1, uDeep*1.4, edge*0.7);
  float foam = smoothstep(0.75, 0.95, fl) * 0.25;
  vec3 col = shade(base, n, V, foam, 0.8);
  gl_FragColor = vec4(col, 0.92*smoothstep(0.0, 0.18, vUv.y)*smoothstep(1.0, 0.82, vUv.y));
  #include <tonemapping_fragment>
  #include <colorspace_fragment>
  #include <fog_fragment>
}`,
    transparent: true, depthWrite: false, fog: true,
    polygonOffset: true, polygonOffsetFactor: -2, polygonOffsetUnits: -2,
  });
}

function bindU(mat, lake) {
  Object.assign(mat.uniforms, { uLake: { value: lake ? 1 : 0 }, uTime: U.uTime, uNight: U.uNight, uHeight: U.uHeight }, WU,
    { uBounds: { value: new THREE.Vector4(W.X0, W.Y0, W.X1 - W.X0, W.Y1 - W.Y0) } });
  return mat;
}

export function buildWater(scene) {
  // далай
  // далайн торыг зөвхөн усан дээр хийнэ: газрын доор далай байхгүй тул утсан дээр газраар нэвтэрч харагдахгүй
  const sp = [], si = [], sd = [];
  const quad = (x0, z0, x1, z1, dp = -60) => { const b = sp.length / 3; sp.push(x0, 0, z0, x1, 0, z0, x0, 0, z1, x1, 0, z1); sd.push(dp, dp, dp, dp); si.push(b, b + 2, b + 1, b + 1, b + 2, b + 3); };
  { const S = 4, HW = W.HW, HH = W.HH, H = W.H, vm = new Map();
    const vx = (i, j) => { const k = j * HW + i; let v = vm.get(k); if (v === undefined) { v = sp.length / 3; sp.push(W.X0 + i * W.cell, 0, W.Y0 + j * W.cellZ); sd.push(Math.max(H[k], -60)); vm.set(k, v); } return v; };
    for (let cj = 0; cj < HH - 1; cj += S) for (let ci = 0; ci < HW - 1; ci += S) {
      let lo = 1e9, hi = -1e9;
      for (let j = Math.max(cj - 1, 0); j <= Math.min(cj + S + 1, HH - 1); j++) for (let i = Math.max(ci - 1, 0); i <= Math.min(ci + S + 1, HW - 1); i++) { const v = H[j * HW + i]; lo = Math.min(lo, v); hi = Math.max(hi, v); }
      if (lo >= 1.0) continue;
      const i1 = Math.min(ci + S, HW - 1), j1 = Math.min(cj + S, HH - 1);
      if (hi < -8) { // гүн: нэг дөрвөлжин, булан бүр өөрийн гүнтэй
        const b = sp.length / 3, dv = (i, j) => Math.max(-60, Math.min(-8, H[j * HW + i]));
        sp.push(W.X0 + ci * W.cell, 0, W.Y0 + cj * W.cellZ, W.X0 + i1 * W.cell, 0, W.Y0 + cj * W.cellZ, W.X0 + ci * W.cell, 0, W.Y0 + j1 * W.cellZ, W.X0 + i1 * W.cell, 0, W.Y0 + j1 * W.cellZ);
        sd.push(dv(ci, cj), dv(i1, cj), dv(ci, j1), dv(i1, j1)); si.push(b, b + 2, b + 1, b + 1, b + 2, b + 3); continue; }
      for (let j = cj; j < j1; j++) for (let i = ci; i < i1; i++) { // эрэг орчим: нүд бүр өөрийн гүнтэй
        const p = vx(i, j), q = vx(i + 1, j), r = vx(i, j + 1), t = vx(i + 1, j + 1); si.push(p, r, q, q, r, t); }
    }
    const E = 15000; // дэлхийн гадна
    quad(W.X0 - E, W.Y0 - E, W.X1 + E, W.Y0); quad(W.X0 - E, W.Y1, W.X1 + E, W.Y1 + E);
    quad(W.X0 - E, W.Y0, W.X0, W.Y1); quad(W.X1, W.Y0, W.X1 + E, W.Y1); }
  const sg = new THREE.BufferGeometry(); sg.setAttribute('position', new THREE.Float32BufferAttribute(sp, 3)); sg.setAttribute('bed', new THREE.Float32BufferAttribute(sd, 1)); sg.setIndex(si);
  const sea = new THREE.Mesh(sg, bindU(waterMaterial()));
  sea.renderOrder = 2; scene.add(sea);
  // нуурууд: нуурын маскаас тор
  const pos = [], idx = [];
  const mk = W.lakesData, w = mk.w, h = mk.h, d = mk.d;
  const id = (i, j) => (i < 0 || j < 0 || i >= w || j >= h) ? 0 : d[(j * w + i) * 4];
  const vmap = new Map();
  const vert = (i, j, lv) => {
    const k = j * w + i; let v = vmap.get(k);
    if (v === undefined) { v = pos.length / 3; pos.push(W.X0 + i * W.cell, lv, W.Y0 + j * W.cellZ); vmap.set(k, v); }
    return v;
  };
  for (let j = 0; j < h - 1; j++) for (let i = 0; i < w - 1; i++) {
    const a = id(i, j) || id(i + 1, j) || id(i, j + 1) || id(i + 1, j + 1);
    if (!a) continue;
    const lv = W.lakeById[a] ? W.lakeById[a].level : 1;
    const p = vert(i, j, lv), q = vert(i + 1, j, lv), r = vert(i, j + 1, lv), s = vert(i + 1, j + 1, lv);
    idx.push(p, r, q, q, r, s);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setAttribute('bed', new THREE.Float32BufferAttribute(new Float32Array(pos.length / 3), 1)); g.setIndex(idx);
  const lakes = new THREE.Mesh(g, bindU(waterMaterial(), true)); lakes.renderOrder = 2; scene.add(lakes);
  // голууд
  const rp = [], ruv = [], ri = [];
  for (const r of W.rivers) {
    const P = r.p; const pts = [];
    for (let k = 0; k < P.length; k += 2) pts.push(new THREE.Vector2(P[k], P[k + 1]));
    // далайд хүрмэгц зогсооно
    let end = pts.length; for (let k = 2; k < pts.length; k++) if (heightAt(pts[k].x, pts[k].y) < -0.5) { end = k + 1; break; }
    const pp = pts.slice(0, end); if (pp.length < 2) continue;
    const half = 2.2 + r.w * 1.9; let along = 0; const base = rp.length / 3;
    for (let k = 0; k < pp.length; k++) {
      const a = pp[Math.max(k - 1, 0)], b = pp[Math.min(k + 1, pp.length - 1)];
      const dx = b.x - a.x, dz = b.y - a.y, L = Math.hypot(dx, dz) || 1, nx = -dz / L, nz = dx / L;
      const x = pp[k].x, z = pp[k].y;
      if (k) along += pp[k].distanceTo(pp[k - 1]);
      let y = Math.max(heightAt(x, z), heightAt(x + nx * half, z + nz * half), heightAt(x - nx * half, z - nz * half),
        heightAt(x + dx / L * 6, z + dz / L * 6), heightAt(x - dx / L * 6, z - dz / L * 6)) + 0.5;
      y = Math.max(y, 0.35);
      rp.push(x + nx * half, y, z + nz * half, x - nx * half, y, z - nz * half);
      ruv.push(along, 0, along, 1);
      if (k) { const v = base + k * 2; ri.push(v - 2, v - 1, v, v, v - 1, v + 1); }
    }
  }
  const rg = new THREE.BufferGeometry();
  rg.setAttribute('position', new THREE.Float32BufferAttribute(rp, 3));
  rg.setAttribute('uv', new THREE.Float32BufferAttribute(ruv, 2)); rg.setIndex(ri);
  const rivers = new THREE.Mesh(rg, bindU(riverMaterial())); rivers.renderOrder = 1; scene.add(rivers);
  return { sea, lakes, rivers };
}
