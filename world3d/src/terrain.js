// Газрын гадарга: хэсэгчилсэн тор (LOD), нарийн шэйдэр (хад, цас, өвс, хил, үүлний сүүдэр)
import * as THREE from 'three';
import { W } from './world.js';
import { NOISE } from './glsl.js';

const CH = 64; // нэг хэсэгт хэдэн нүд
export const U = {
  uTime: { value: 0 }, uBorder: { value: 1 }, uCloud: { value: 0 }, uNight: { value: 0 },
  uOwn: { value: null }, uWin: { value: 0 }, uAut: { value: 0 }, uSpr: { value: 0 }, uTerr: { value: null }, uHeight: { value: null }, uSun: { value: new THREE.Vector3(1, 1, 1) },
};

let NRM;
function normals() {
  const { HW, HH, H } = W, cx = W.cell, cz = W.cellZ; NRM = new Float32Array(HW * HH * 3);
  for (let j = 0; j < HH; j++) for (let i = 0; i < HW; i++) {
    const l = H[j * HW + Math.max(i - 1, 0)], r = H[j * HW + Math.min(i + 1, HW - 1)];
    const u = H[Math.max(j - 1, 0) * HW + i], d = H[Math.min(j + 1, HH - 1) * HW + i];
    let nx = (l - r) / (2 * cx), nz = (u - d) / (2 * cz), ny = 1; const L = Math.hypot(nx, ny, nz);
    const k = (j * HW + i) * 3; NRM[k] = nx / L; NRM[k + 1] = ny / L; NRM[k + 2] = nz / L;
  }
}

function axis(a0, a1, step) { const r = []; for (let a = a0; a < a1; a += step) r.push(a); r.push(a1); return r; }

function buildChunk(i0, i1, j0, j1, step) {
  const { HW, H, X0, Y0, X1, Y1 } = W; const cx = W.cell, cz = W.cellZ;
  const xs = axis(i0, i1, step), zs = axis(j0, j1, step), nx = xs.length, nz = zs.length;
  const nv = nx * nz + 2 * (nx + nz);
  const pos = new Float32Array(nv * 3), nor = new Float32Array(nv * 3), uv = new Float32Array(nv * 2);
  let v = 0;
  const put = (i, j, drop) => {
    const k = j * HW + i;
    pos[v * 3] = X0 + i * cx; pos[v * 3 + 1] = H[k] - drop; pos[v * 3 + 2] = Y0 + j * cz;
    nor[v * 3] = NRM[k * 3]; nor[v * 3 + 1] = NRM[k * 3 + 1]; nor[v * 3 + 2] = NRM[k * 3 + 2];
    uv[v * 2] = (pos[v * 3] - X0) / (X1 - X0); uv[v * 2 + 1] = 1 - (pos[v * 3 + 2] - Y0) / (Y1 - Y0);
    return v++;
  };
  for (const j of zs) for (const i of xs) put(i, j, 0);
  const idx = [];
  for (let b = 0; b < nz - 1; b++) for (let a = 0; a < nx - 1; a++) {
    const p = b * nx + a, q = p + 1, r = p + nx, s = r + 1;
    idx.push(p, r, q, q, r, s);
  }
  // хормой (LOD-ын хоорондох завсрыг нуух)
  const SK = 6 + step * 6;
  const edge = (list, mk) => {
    const base = v; list.forEach(([i, j]) => put(i, j, SK));
    for (let t = 0; t < list.length - 1; t++) {
      const a = mk(t), b = mk(t + 1), c = base + t, d = base + t + 1;
      idx.push(a, c, b, b, c, d, a, b, c, b, d, c); // хоёр талтай
    }
  };
  edge(xs.map(i => [i, zs[0]]), t => t);
  edge(xs.map(i => [i, zs[nz - 1]]), t => (nz - 1) * nx + t);
  edge(zs.map(j => [xs[0], j]), t => t * nx);
  edge(zs.map(j => [xs[nx - 1], j]), t => t * nx + nx - 1);
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.BufferAttribute(pos.subarray(0, v * 3), 3));
  g.setAttribute('normal', new THREE.BufferAttribute(nor.subarray(0, v * 3), 3));
  g.setAttribute('uv', new THREE.BufferAttribute(uv.subarray(0, v * 2), 2));
  g.setIndex(v > 65535 ? new THREE.Uint32BufferAttribute(idx, 1) : new THREE.Uint16BufferAttribute(idx, 1));
  g.computeBoundingSphere(); g.computeBoundingBox();
  return g;
}

export function makeTerrainMaterial() {
  const m = new THREE.MeshLambertMaterial({ map: W.colorTex });
  U.uTerr.value = W.terrTex; U.uHeight.value = W.heightTex;
  m.onBeforeCompile = sh => {
    Object.assign(sh.uniforms, U);
    sh.vertexShader = sh.vertexShader
      .replace('#include <common>', '#include <common>\nvarying vec3 vWPos; varying vec3 vWN;')
      .replace('#include <project_vertex>', '#include <project_vertex>\nvWPos = (modelMatrix * vec4(transformed,1.0)).xyz; vWN = normalize(mat3(modelMatrix) * objectNormal);');
    sh.fragmentShader = sh.fragmentShader
      .replace('#include <common>', `#include <common>
varying vec3 vWPos; varying vec3 vWN;
uniform float uTime, uBorder, uCloud, uNight, uWin, uAut, uSpr; uniform sampler2D uTerr; uniform sampler2D uOwn;
${NOISE}
vec3 lin(vec3 c){ return pow(c, vec3(2.2)); }
float bh(vec2 p){ return vnoise(p*0.2) + vnoise(p*0.62)*0.45 + vnoise(p*1.9)*0.15; }
// төрлөөс хамаарсан жижиг гадаргын өндөр (өвс, элсний долгион, хад, цас)
float hgt(vec2 p, float gk, float sk, float rk, float sn, float dk){
  float h = 0.0;
  if (gk + dk > 0.02) h += (gk*0.7 + dk*0.5) * bh(p);
  if (sk > 0.02) h += sk * (0.32*sin(dot(p, vec2(0.85,0.52))*1.6 + vnoise(p*0.085)*9.0) + 3.0*sin(dot(p, vec2(0.28,0.96))*0.045 + vnoise(p*0.011)*7.0));
  if (rk > 0.02) h += rk * ((1.0 - abs(2.0*vnoise(p*0.22) - 1.0))*1.8 + vnoise(p*0.9)*0.5);
  if (sn > 0.02) h += sn * vnoise(p*0.3)*0.5;
  return h;
}`)
      .replace('#include <map_fragment>', `#include <map_fragment>
vec3 P = vWPos; vec3 N0 = normalize(vWN);
float camD = length(P - cameraPosition);
float detail = 1.0 - smoothstep(500.0, 3200.0, camD);
float near = 1.0 - smoothstep(60.0, 420.0, camD);
float n1 = fbm3(P.xz*0.011);
float n2 = vnoise(P.xz*0.085);
float n3 = vnoise(P.xz*0.43);
float n4 = detail > 0.01 ? vnoise(P.xz*1.9) : 0.5;
vec3 b0 = diffuseColor.rgb;
float land = smoothstep(0.25, 1.4, P.y);
// газрын төрөл: өвс, элс, хуурай тал, хад, цас
float gK = smoothstep(0.012, 0.1, b0.g - b0.r) * land;
float sK = smoothstep(0.03, 0.13, b0.r - b0.g) * land;
float dK = (1.0 - gK) * (1.0 - sK) * land;
float rK = smoothstep(11.5, 14.5, P.y + (n1 - 0.5)*3.0) * land;
float snK = max(smoothstep(17.6, 19.8, P.y + (n1 - 0.5)*6.0 + (n3 - 0.5)*1.5),
  smoothstep(-1150.0, -1450.0, P.z + (n1 - 0.5)*260.0)) * land; // хойд нутаг бүхэлдээ цастай
vec3 c = b0 * (0.86 + 0.28*fbm3(P.xz*0.0035));
// өвс: өнгөний толбо, ширхэг, хуурай хэсэг, цэцэг
vec3 grassC = mix(c*vec3(0.8, 0.96, 0.76), c*vec3(1.16, 1.08, 0.8), smoothstep(0.28, 0.76, fbm3(P.xz*0.045)));
grassC *= mix(1.0, 0.72 + 0.56*n4, detail*0.9);
grassC = mix(grassC, c*vec3(1.3, 1.08, 0.66), smoothstep(0.7, 0.9, n2)*0.38);
float fh = hash12(floor(P.xz*2.2)), fl = step(0.991 - 0.02*uSpr, fh) * near * gK; // хавар цэцэг олон
grassC = mix(grassC, mix(vec3(0.95, 0.85, 0.25), vec3(0.9, 0.3, 0.5), fract(fh*97.0)), fl*0.85);
// тод шар ногоон зүлэг (шинэ хэв маяг)
{ float gl = dot(grassC, vec3(0.3, 0.55, 0.15));
  vec3 vivid = mix(lin(vec3(0.36, 0.62, 0.14)), lin(vec3(0.55, 0.74, 0.2)), smoothstep(0.25, 0.8, fbm3(P.xz*0.006 + 3.0)));
  vivid *= 0.82 + 0.36*n2*mix(1.0, n4 + 0.5, detail*0.6);
  grassC = mix(grassC, vivid * clamp(0.35 + 0.75*gl/0.12, 0.45, 1.05), 0.55);
  grassC = mix(vec3(dot(grassC, vec3(0.3, 0.55, 0.15))), grassC, 1.1); }
// элс: манхан, салхины долгион
float dune = sin(dot(P.xz, vec2(0.28, 0.96))*0.045 + n1*7.0);
float rip = sin(dot(P.xz, vec2(0.85, 0.52))*1.6 + n2*9.0 + n3*3.0);
vec3 sandC = c * (0.93 + 0.09*dune + 0.07*rip*detail);
sandC = mix(sandC, sandC*vec3(1.1, 1.0, 0.86), n3*0.5);
sandC = mix(sandC, lin(vec3(0.9, 0.74, 0.46)) * (0.88 + 0.12*dune + 0.08*rip*detail), 0.45); // тод алтан элс
// хуурай тал
vec3 dryC = c * (0.84 + 0.32*mix(n2, n4, detail*0.6));
// хад: ан цав
float cr = 1.0 - abs(2.0*vnoise(P.xz*0.22) - 1.0), cr2 = 1.0 - abs(2.0*vnoise(P.xz*0.9 + 5.0) - 1.0);
vec3 rockC = mix(lin(vec3(0.44, 0.41, 0.37)), lin(vec3(0.62, 0.58, 0.52)), n3*0.6 + n1*0.4);
rockC *= (1.0 - 0.45*smoothstep(0.9, 1.0, cr)) * (1.0 - 0.3*smoothstep(0.9, 1.0, cr2)*detail);
// цас: гялбаа
vec3 snowC = vec3(0.9, 0.93, 0.99) * (0.9 + 0.1*n3) + step(0.986, hash12(floor(P.xz*4.0))) * near * 0.6;
snowC = mix(snowC, vec3(0.62, 0.8, 0.95), smoothstep(0.55, 0.75, fbm3(P.xz*0.02 + 7.0))*0.55); // хөх мөсөн толбо
vec3 lc = grassC*gK + sandC*sK + dryC*dK;
lc = mix(lc, rockC, rK*0.85);
lc = mix(lc, snowC, snK);
// улирал: намар шаргал, өвөл цас (хойд нутагт их), хавар шинэ ногоон; өмнөд халуун бүс, цөлд бага
{ float lat = smoothstep(4600.0, 3000.0, P.z + (n1 - 0.5)*500.0);
  vec3 autC = mix(lin(vec3(0.78, 0.68, 0.3)), lin(vec3(0.76, 0.54, 0.24)), smoothstep(0.3, 0.8, n1));
  autC *= (0.9 + 0.2*n3) * mix(1.0, 0.85 + 0.3*n4, detail*0.5);
  lc = mix(lc, autC, uAut * gK * (0.3 + 0.32*lat));
  lc = mix(lc, lc*vec3(0.9, 1.1, 0.86), uSpr * gK * lat);
  float wc = clamp(uWin*1.7 - (1.0 - lat)*1.3 - (n1 - 0.5)*0.9 - (n3 - 0.5)*0.12 - 0.2, 0.0, 1.0) * (1.0 - 0.9*sK) * (1.0 - snK);
  lc = mix(lc, vec3(0.86, 0.9, 0.96) * (0.92 + 0.08*n3), wc); }
c = mix(c, lc, land);
float wet = (1.0 - smoothstep(0.0, 2.2, P.y)) * step(-0.3, P.y);
c *= 1.0 - 0.22*wet;
vec4 tr = texture2D(uTerr, vMapUv);
float edge = smoothstep(0.6, 0.95, tr.a);
float fill = step(0.02, tr.a) * (0.03 + 0.17*smoothstep(250.0, 2400.0, camD));
c = mix(c, tr.rgb, uBorder * fill * (1.0 - edge));
c = mix(c, mix(tr.rgb, vec3(1.0, 0.92, 0.7), 0.3) * 1.2, uBorder * edge * (0.45 + 0.4*smoothstep(150.0, 1200.0, camD)) * step(0.5, P.y));
// эзэлсэн нутаг: таны (алтан) өнгөөр будна, хил нь тод
{ float om = texture2D(uOwn, vMapUv).r, oL = step(0.3, P.y);
  float far = smoothstep(200.0, 2400.0, camD);
  float own = smoothstep(0.42, 0.58, om) * oL;
  vec3 oc = lin(vec3(1.0, 0.8, 0.3));
  float strp = step(0.55, fract((P.x + P.z) * 0.0075)) * smoothstep(700.0, 1600.0, camD); // ойроос зураасгүй (тариан талбай шиг харагдахгүй)
  c = mix(c, oc * (0.95 + 0.2*strp), own * (0.3 + 0.3*far + 0.12*strp));
  float oe = (1.0 - smoothstep(0.0, 0.12 + 0.25*far, abs(om - 0.5))) * oL;
  c = mix(c, lin(vec3(1.0, 0.86, 0.35)) * 1.3, oe); }
diffuseColor.rgb = c;`)
      .replace('#include <normal_fragment_maps>', `#include <normal_fragment_maps>
if (detail > 0.01) {
  float e = 0.6, h0 = hgt(P.xz, gK, sK, rK, snK, dK);
  vec2 gr = vec2(hgt(P.xz + vec2(e, 0.0), gK, sK, rK, snK, dK) - h0, hgt(P.xz + vec2(0.0, e), gK, sK, rK, snK, dK) - h0) / e;
  vec3 nW = normalize(N0 - vec3(gr.x, 0.0, gr.y) * detail * 0.9);
  normal = normalize((viewMatrix * vec4(nW, 0.0)).xyz);
}`);
  };
  m.customProgramCacheKey = () => 'terrain5';
  return m;
}

export class Terrain {
  constructor(scene) {
    normals();
    this.mat = makeTerrainMaterial();
    this.depthMat = null;
    this.chunks = [];
    const { HW, HH } = W;
    for (let j0 = 0; j0 < HH - 1; j0 += CH) for (let i0 = 0; i0 < HW - 1; i0 += CH) {
      const i1 = Math.min(i0 + CH, HW - 1), j1 = Math.min(j0 + CH, HH - 1);
      const grp = new THREE.Group();
      const c = { i0, i1, j0, j1, grp, lods: {}, cur: -1, center: new THREE.Vector3() };
      const g = this.lod(c, 8); g.computeBoundingBox();
      const bb = g.boundingBox; bb.getCenter(c.center); c.box = bb.clone(); c.box.min.y -= 60;
      scene.add(grp); this.chunks.push(c);
    }
    this.frustum = new THREE.Frustum(); this.m4 = new THREE.Matrix4();
  }
  lod(c, step) {
    if (!c.lods[step]) {
      const g = buildChunk(c.i0, c.i1, c.j0, c.j1, step);
      const m = new THREE.Mesh(g, this.mat); m.receiveShadow = true; m.castShadow = step <= 2; m.visible = false;
      m.matrixAutoUpdate = false; m.frustumCulled = false;
      c.grp.add(m); c.lods[step] = m;
    }
    return c.lods[step].geometry;
  }
  update(camera, quality) {
    this.m4.multiplyMatrices(camera.projectionMatrix, camera.matrixWorldInverse); this.frustum.setFromProjectionMatrix(this.m4);
    const cp = camera.position, k = quality < 1 ? 0.6 : 1;
    for (const c of this.chunks) {
      const vis = this.frustum.intersectsBox(c.box);
      c.grp.visible = vis; if (!vis) continue;
      const d = c.box.distanceToPoint(cp);
      const step = d < 900 * k ? 1 : d < 2600 * k ? 2 : d < 6500 * k ? 4 : 8;
      if (step !== c.cur) {
        this.lod(c, step);
        for (const s in c.lods) c.lods[s].visible = (+s === step);
        c.cur = step;
      }
    }
  }
}
