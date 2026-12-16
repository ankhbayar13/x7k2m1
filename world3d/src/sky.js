// Тэнгэр, нар/сар, гэрэл, манан, өдөр-шөнийн цаг
import * as THREE from 'three';
import { U } from './terrain.js';
import { WU } from './water.js';

const C = (r, g, b) => new THREE.Color(r, g, b);
export const PRESETS = [
  { name: 'Өдөр', el: 40, az: 215, sun: C(1.0, 0.95, 0.84), si: 3.5, hs: C(0.62, 0.74, 0.98), hg: C(0.44, 0.42, 0.3), hi: 0.85,
    fog: C(0.74, 0.83, 0.93), top: C(0.28, 0.5, 0.86), hor: C(0.8, 0.87, 0.95), deep: C(0.04, 0.23, 0.42), sh: C(0.16, 0.6, 0.65), night: 0, exp: 1.06 },
  { name: 'Үдэш', el: 9, az: 250, sun: C(1.0, 0.6, 0.32), si: 2.6, hs: C(0.55, 0.55, 0.78), hg: C(0.38, 0.26, 0.2), hi: 0.95,
    fog: C(0.96, 0.7, 0.52), top: C(0.22, 0.3, 0.6), hor: C(1.0, 0.64, 0.4), deep: C(0.05, 0.16, 0.32), sh: C(0.22, 0.45, 0.5), night: 0.15, exp: 1.05 },
  { name: 'Шөнө', el: 40, az: 140, sun: C(0.55, 0.65, 0.95), si: 0.75, hs: C(0.16, 0.22, 0.4), hg: C(0.05, 0.05, 0.08), hi: 0.55,
    fog: C(0.05, 0.07, 0.14), top: C(0.008, 0.015, 0.05), hor: C(0.07, 0.1, 0.2), deep: C(0.01, 0.04, 0.09), sh: C(0.03, 0.12, 0.16), night: 1, exp: 1.1 },
  { name: 'Өглөө', el: 14, az: 110, sun: C(1.0, 0.82, 0.66), si: 2.3, hs: C(0.6, 0.68, 0.9), hg: C(0.42, 0.38, 0.32), hi: 1.0,
    fog: C(0.88, 0.86, 0.9), top: C(0.35, 0.55, 0.88), hor: C(0.98, 0.86, 0.78), deep: C(0.05, 0.22, 0.38), sh: C(0.2, 0.55, 0.6), night: 0, exp: 1.0 },
];

export class Sky {
  constructor(scene, renderer) {
    this.renderer = renderer;
    this.sun = new THREE.DirectionalLight(0xffffff, 2.5);
    this.sun.castShadow = true;
    const s = this.sun.shadow; s.mapSize.set(2048, 2048); s.bias = -0.0006; s.normalBias = 0.6; s.radius = 1.5;
    s.camera.near = 10; s.camera.far = 6000;
    scene.add(this.sun, this.sun.target);
    this.hemi = new THREE.HemisphereLight(0xffffff, 0x444444, 1); scene.add(this.hemi);
    scene.fog = new THREE.Fog(0xffffff, 1000, 20000);
    this.su = { uTop: { value: C(0, 0, 0) }, uHor: { value: C(0, 0, 0) }, uSunDir: WU.uSunDir, uSunCol: WU.uSunCol, uNight: U.uNight, uTime: U.uTime };
    this.dome = new THREE.Mesh(new THREE.SphereGeometry(1, 32, 16), new THREE.ShaderMaterial({
      uniforms: this.su, side: THREE.BackSide, depthWrite: false, depthTest: false, fog: false,
      vertexShader: `varying vec3 vD; void main(){ vD = normalize(position); vec4 p = projectionMatrix * modelViewMatrix * vec4(position,1.0); gl_Position = p.xyww; }`,
      fragmentShader: `uniform vec3 uTop, uHor, uSunDir, uSunCol; uniform float uNight, uTime; varying vec3 vD;
        float h(vec3 p){ return fract(sin(dot(p, vec3(12.9898,78.233,45.164)))*43758.5453); }
        void main(){ vec3 d = normalize(vD); float y = max(d.y, 0.0);
          vec3 c = mix(uHor, uTop, pow(y, 0.55));
          float s = max(dot(d, normalize(uSunDir)), 0.0);
          c += uSunCol * (pow(s, 600.0)*3.0 + pow(s, 12.0)*0.25*(1.0 - uNight*0.7));
          if (uNight > 0.01) { vec3 q = floor(d*420.0); float st = step(0.9975, h(q)) * smoothstep(0.02, 0.25, y);
            c += vec3(st) * uNight * (0.6 + 0.4*sin(uTime*2.0 + h(q)*30.0)); }
          gl_FragColor = vec4(c, 1.0);
          #include <tonemapping_fragment>
          #include <colorspace_fragment>
        }`,
    }));
    this.dome.renderOrder = -10; this.dome.frustumCulled = false; scene.add(this.dome);
    this.cur = this.lerpable(PRESETS[0]); this.idx = 0; this.from = null; this.t = 1;
    this.apply(this.cur);
  }
  lerpable(p) { return { ...p, sun: p.sun.clone(), hs: p.hs.clone(), hg: p.hg.clone(), fog: p.fog.clone(), top: p.top.clone(), hor: p.hor.clone(), deep: p.deep.clone(), sh: p.sh.clone() }; }
  next() { this.idx = (this.idx + 1) % PRESETS.length; this.from = this.lerpable(this.cur); this.t = 0; return PRESETS[this.idx].name; }
  apply(p) {
    const el = THREE.MathUtils.degToRad(p.el), az = THREE.MathUtils.degToRad(p.az);
    WU.uSunDir.value.set(Math.sin(az) * Math.cos(el), Math.sin(el), -Math.cos(az) * Math.cos(el)).normalize();
    this.sun.color.copy(p.sun); this.sun.intensity = p.si;
    this.hemi.color.copy(p.hs); this.hemi.groundColor.copy(p.hg); this.hemi.intensity = p.hi;
    this.su.uTop.value.copy(p.top); this.su.uHor.value.copy(p.hor);
    WU.uSunCol.value.copy(p.sun).multiplyScalar(Math.min(p.si / 2.6, 1));
    WU.uSkyCol.value.copy(p.hor).lerp(p.top, 0.4);
    WU.uDeep.value.copy(p.deep); WU.uShallow.value.copy(p.sh); WU.uAmb.value = p.hi;
    U.uNight.value = p.night;
    this.renderer.toneMappingExposure = p.exp;
    this.fogCol = p.fog;
  }
  update(dt, camera, target, dist, scene) {
    if (this.t < 1) {
      this.t = Math.min(1, this.t + dt / 2.2); const k = this.t * this.t * (3 - 2 * this.t), A = this.from, B = PRESETS[this.idx], c = this.cur;
      for (const key of ['el', 'si', 'hi', 'night', 'exp']) c[key] = A[key] + (B[key] - A[key]) * k;
      let da = ((B.az - A.az + 540) % 360) - 180; c.az = A.az + da * k;
      for (const key of ['sun', 'hs', 'hg', 'fog', 'top', 'hor', 'deep', 'sh']) c[key].copy(A[key]).lerp(B[key], k);
      this.apply(c);
    }
    this.dome.position.copy(camera.position); this.dome.scale.setScalar(camera.far * 0.9);
    scene.fog.color.copy(this.fogCol);
    scene.fog.near = dist * 1.2 + 400; scene.fog.far = dist * 4.5 + 6000;
    // сүүдрийн камер зөвхөн ойрын хэсгийг хамарна
    const S = THREE.MathUtils.clamp(dist * 0.9, 160, 1600), cam = this.sun.shadow.camera;
    cam.left = -S; cam.right = S; cam.top = S; cam.bottom = -S; cam.updateProjectionMatrix();
    const sd = WU.uSunDir.value;
    this.sun.target.position.copy(target);
    this.sun.position.copy(target).addScaledVector(sd, 2500);
    // зураасжилт багасгах: тексел рүү тааруулна
    this.sun.shadow.intensity = dist < 2600 ? THREE.MathUtils.smoothstep(2600 - dist, 0, 600) * (1 - this.cur.night * 0.6) : 0;
    this.renderer.shadowMap.autoUpdate = this.sun.shadow.intensity > 0.01;
  }
}
