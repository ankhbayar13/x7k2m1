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
uniform float uTime, uNight, uAmb; uniform sampler2D uHeight; uniform vec4 uBounds;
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
varying vec3 vWPos;
#include <fog_pars_vertex>
void main(){ vec4 wp = modelMatrix * vec4(position,1.0); vWPos = wp.xyz; vec4 mvPosition = viewMatrix * wp; gl_Position = projectionMatrix * mvPosition;
#include <fog_vertex>
}`,
    fragmentShader: /* glsl */`
${COMMON}
#include <fog_pars_fragment>
void main(){
  vec2 uv = (vWPos.xz - uBounds.xy) / uBounds.zw;
  float inside = step(0.0, uv.x)*step(uv.x, 1.0)*step(0.0, uv.y)*step(uv.y, 1.0);
  float th = mix(-90.0, texture2D(uHeight, uv).r, inside);
  float depth = vWPos.y - th;
  vec3 V = normalize(cameraPosition - vWPos);
  float camD = length(cameraPosition - vWPos);
  float det = 1.0 - smoothstep(800.0, 6000.0, camD);
  vec2 p = vWPos.xz; float t = uTime;
  float e = 1.2, w0 = wv(p, t);
  vec3 n = normalize(vec3(-(wv(p + vec2(e,0.0), t) - w0)/e * 2.2*det, 1.0, -(wv(p + vec2(0.0,e), t) - w0)/e * 2.2*det));
  vec3 base = mix(uShallow, uDeep, smoothstep(0.5, 38.0, depth));
  base = mix(base, uShallow*1.25, (1.0 - smoothstep(0.0, 4.0, depth))*0.6);
  float sh = 1.0 - smoothstep(0.0, 2.6, depth);
  float foam = sh * (0.55 + 0.45*sin(depth*4.0 - t*1.8 + vnoise(p*0.15)*6.0)) * smoothstep(0.25, 0.65, vnoise(p*0.35 + t*0.2));
  foam += smoothstep(0.82, 0.95, vnoise(p*0.11 + vec2(t*0.08, -t*0.05)) * vnoise(p*0.31 - t*0.1)*1.8) * 0.35 * det;
  foam = clamp(foam, 0.0, 1.0);
  vec3 col = shade(base, n, V, foam, 1.0);
  float a = mix(0.3, 0.95, smoothstep(0.0, 9.0, depth));
  a = max(a, foam*0.9);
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

function bindU(mat) {
  Object.assign(mat.uniforms, { uTime: U.uTime, uNight: U.uNight, uHeight: U.uHeight }, WU,
    { uBounds: { value: new THREE.Vector4(W.X0, W.Y0, W.X1 - W.X0, W.Y1 - W.Y0) } });
  return mat;
}

export function buildWater(scene) {
  // далай
  const sea = new THREE.Mesh(new THREE.PlaneGeometry(W.X1 - W.X0 + 30000, W.Y1 - W.Y0 + 24000, 1, 1).rotateX(-Math.PI / 2), bindU(waterMaterial()));
  sea.position.set((W.X0 + W.X1) / 2, 0, (W.Y0 + W.Y1) / 2);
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
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3)); g.setIndex(idx);
  const lakes = new THREE.Mesh(g, bindU(waterMaterial())); lakes.renderOrder = 2; scene.add(lakes);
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
