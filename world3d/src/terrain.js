// Газрын гадарга: хэсэгчилсэн тор (LOD), нарийн шэйдэр (хад, цас, өвс, хил, үүлний сүүдэр)
import * as THREE from 'three';
import { W } from './world.js';
import { NOISE } from './glsl.js';

const CH = 64; // нэг хэсэгт хэдэн нүд
export const U = {
  uTime: { value: 0 }, uBorder: { value: 1 }, uCloud: { value: 0 }, uNight: { value: 0 },
  uTerr: { value: null }, uHeight: { value: null }, uSun: { value: new THREE.Vector3(1, 1, 1) },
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
uniform float uTime, uBorder, uCloud, uNight; uniform sampler2D uTerr;
${NOISE}
vec3 lin(vec3 c){ return pow(c, vec3(2.2)); }
float bh(vec2 p){ return vnoise(p*0.2) + vnoise(p*0.62)*0.45 + vnoise(p*1.9)*0.15; }`)
      .replace('#include <map_fragment>', `#include <map_fragment>
vec3 P = vWPos; vec3 N0 = normalize(vWN);
float camD = length(P - cameraPosition);
float detail = 1.0 - smoothstep(500.0, 3200.0, camD);
float slope = 1.0 - N0.y;
float n1 = fbm3(P.xz*0.011);
float n2 = vnoise(P.xz*0.085);
float n3 = vnoise(P.xz*0.43);
vec3 c = diffuseColor.rgb;
c *= mix(1.0, 0.8 + 0.4*(n2*0.6 + n3*0.4), detail*0.85);
float rk = smoothstep(0.22, 0.42, slope + (n1-0.5)*0.22) * step(1.0, P.y);
vec3 rockC = mix(lin(vec3(0.42,0.39,0.34)), lin(vec3(0.62,0.57,0.5)), n3*0.7 + n1*0.3);
rockC *= 0.82 + 0.3*(0.5 + 0.5*sin(P.y*0.55 + n2*6.0 + n1*4.0));

float sl = clamp(296.0 - (4562.0 - P.z)*0.053, 18.0, 300.0);
float sn = smoothstep(sl - 14.0, sl + 16.0, P.y + (n1-0.5)*46.0 + (n3-0.5)*10.0) * (1.0 - smoothstep(0.5, 0.78, slope));
// уулгүй тул цас, хад байхгүй
float wet = (1.0 - smoothstep(0.0, 2.2, P.y)) * step(-0.3, P.y);
c *= 1.0 - 0.22*wet;
vec4 tr = texture2D(uTerr, vMapUv);
float edge = smoothstep(0.6, 0.95, tr.a);

float fill = step(0.02, tr.a) * (0.03 + 0.17*smoothstep(250.0, 2400.0, camD));
c = mix(c, tr.rgb, uBorder * fill * (1.0 - edge));
c = mix(c, mix(tr.rgb, vec3(1.0, 0.92, 0.7), 0.3) * 1.2, uBorder * edge * (0.45 + 0.4*smoothstep(150.0, 1200.0, camD)) * step(0.5, P.y));
float cs = smoothstep(0.5, 0.78, fbm3(P.xz*0.00105 + uTime*vec2(0.010, 0.0035)));
c *= 1.0 - 0.32*cs*uCloud;
diffuseColor.rgb = c;`)
      .replace('#include <normal_fragment_maps>', `#include <normal_fragment_maps>
if (detail > 0.01) {
  float b0 = bh(P.xz), bx = bh(P.xz + vec2(0.7, 0.0)), bz = bh(P.xz + vec2(0.0, 0.7));
  vec3 gr = vec3(bx - b0, 0.0, bz - b0) / 0.7;
  float amp = (0.35 + 2.2*rk + 0.6*sn) * detail;
  vec3 nW = normalize(N0 - gr*amp);
  normal = normalize((viewMatrix * vec4(nW, 0.0)).xyz);
}`);
  };
  m.customProgramCacheKey = () => 'terrain1';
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
