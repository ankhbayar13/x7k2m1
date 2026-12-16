// Age of Empires маягийн камер: өнцөг тогтмол (58°), хойд зүг үргэлж дээшээ, эргэхгүй.
// 1 хуруу — зөвхөн чирэх/дарах, 2 хуруу — томруулах
import * as THREE from 'three';
import { W, heightAt } from './world.js';

export const VIEW = { rot: false, w: 0, h: 0 };
export function toStage(cx, cy) { return VIEW.rot ? { x: cy, y: innerWidth - cx } : { x: cx, y: cy }; }

const D2R = Math.PI / 180;
export class MapControls {
  constructor(camera, el) {
    this.cam = camera; this.el = el;
    this.t = new THREE.Vector3(1500, 0, 2700); this.dist = 2600; this.yaw = 0; this.tilt = 0;
    this.vel = new THREE.Vector2(); this.anim = null; this.onTap = null; this.onMove = null;
    this.minD = 55; this.maxD = 3400;
    this.ray = new THREE.Raycaster(); this.bind();
  }
  pitch() { return 58 * D2R; }
  update(dt) {
    if (this.anim) {
      const a = this.anim; a.t = Math.min(1, a.t + dt / a.dur); const k = a.t < 0.5 ? 4 * a.t ** 3 : 1 - (-2 * a.t + 2) ** 3 / 2;
      this.t.lerpVectors(a.t0, a.t1, k);
      this.dist = Math.exp(Math.log(a.d0) + (Math.log(a.d1) - Math.log(a.d0)) * k + Math.sin(Math.PI * k) * a.hop);
      this.yaw = a.y0 + (a.y1 - a.y0) * k; this.tilt = a.tl0 + (a.tl1 - a.tl0) * k;
      if (a.t >= 1) this.anim = null;
    } else if (this.vel.lengthSq() > 0.01 && !this.down) {
      this.panPx(this.vel.x * dt * 60, this.vel.y * dt * 60); this.vel.multiplyScalar(Math.pow(0.04, dt));
    }
    this.yaw = 0; this.tilt = 0;
    this.clamp();
    this.t.y = Math.max(heightAt(this.t.x, this.t.z), 0);
    const p = this.pitch(), c = this.cam;
    c.position.set(this.t.x + Math.sin(this.yaw) * Math.cos(p) * this.dist, this.t.y + Math.sin(p) * this.dist, this.t.z + Math.cos(this.yaw) * Math.cos(p) * this.dist);
    const gh = Math.max(heightAt(c.position.x, c.position.z), 0) + 6 + this.dist * 0.04;
    if (c.position.y < gh) c.position.y = gh;
    c.lookAt(this.t);
    c.near = Math.max(0.8, this.dist * 0.015); c.far = this.dist * 6 + 26000; c.updateProjectionMatrix();
  }
  clamp() {
    const d = Math.min(this.dist, this.maxD); // камер дэлхийн дотор л явна (дэлгэцийн дээд тал илүү хол харагдана)
    const mx = 250 + d * 0.85, mTop = 200 + d * 0.65, mBot = 150 + d * 0.45;
    // гэхдээ ямар ч улс руу (Япон, Мали, Норвег, Пандья ...) заавал очиж болно
    const B = W.reach || { x0: -9200, x1: 5050, z0: -300, z1: 6600 };
    this.t.x = THREE.MathUtils.clamp(this.t.x, Math.min(W.X0 + mx, B.x0), Math.max(W.X1 - mx, B.x1));
    this.t.z = THREE.MathUtils.clamp(this.t.z, Math.min(W.Y0 + mTop, B.z0), Math.max(W.Y1 - mBot, B.z1));
    this.dist = THREE.MathUtils.clamp(this.dist, this.minD, this.maxD); // томруулах нь зөвхөн 2 хуруугаар (эсвэл +/- товч)
  }
  scale() { return this.dist * 2 * Math.tan(this.cam.fov * D2R / 2) / VIEW.h; }
  panPx(dx, dy) {
    const s = this.scale(), p = this.pitch(), cy = Math.cos(this.yaw), sy = Math.sin(this.yaw);
    const k = Math.min(1 / Math.sin(p), 2.2);
    this.t.x += (-dx * cy - dy * sy * k) * s; this.t.z += (dx * sy - dy * cy * k) * s;
    if (this.onMove) this.onMove();
  }
  groundAt(sx, sy) {
    const v = new THREE.Vector2(sx / VIEW.w * 2 - 1, -(sy / VIEW.h) * 2 + 1);
    this.ray.setFromCamera(v, this.cam);
    const pl = new THREE.Plane(new THREE.Vector3(0, 1, 0), -this.t.y), out = new THREE.Vector3();
    return this.ray.ray.intersectPlane(pl, out) ? out : null;
  }
  zoomAt(f, sx, sy) {
    const nd = THREE.MathUtils.clamp(this.dist * f, this.minD, this.maxD), real = nd / this.dist;
    if (sx != null) { const g = this.groundAt(sx, sy); if (g) this.t.lerp(new THREE.Vector3(g.x, this.t.y, g.z), 1 - real); }
    this.dist = nd;
  }
  flyTo(x, z, d, opts = {}) {
    const t1 = new THREE.Vector3(x, 0, z);
    let y1 = opts.yaw ?? this.yaw; const dy = ((y1 - this.yaw + Math.PI * 3) % (Math.PI * 2)) - Math.PI; y1 = this.yaw + dy;
    const far = this.t.distanceTo(t1);
    this.anim = { t: 0, dur: opts.dur || THREE.MathUtils.clamp(0.7 + far / 3500, 0.8, 2.2), t0: this.t.clone(), t1, d0: this.dist, d1: d,
      y0: this.yaw, y1, tl0: this.tilt, tl1: opts.tilt ?? this.tilt, hop: opts.hop ?? Math.min(far / 2500, 1.4) };
  }
  bind() {
    const el = this.el, P = new Map(); let moved = 0, g = null, last = 0, lastTap = 0;
    const two = () => { const [a, b] = [...P.values()]; return { a, b, d: Math.hypot(a.x - b.x, a.y - b.y), ang: Math.atan2(b.y - a.y, b.x - a.x), mx: (a.x + b.x) / 2, my: (a.y + b.y) / 2 }; };
    el.addEventListener('pointerdown', e => {
      el.setPointerCapture(e.pointerId); P.set(e.pointerId, toStage(e.clientX, e.clientY)); this.down = true; this.anim = null; this.vel.set(0, 0);
      if (P.size === 1) moved = 0;
      if (P.size === 2) g = two();
    });
    el.addEventListener('pointermove', e => {
      if (!P.has(e.pointerId)) return; const p = toStage(e.clientX, e.clientY), o = P.get(e.pointerId); P.set(e.pointerId, p);
      if (P.size === 1) {
        const dx = p.x - o.x, dy = p.y - o.y; moved += Math.abs(dx) + Math.abs(dy);
        this.panPx(dx, dy); const now = performance.now(), dt = Math.max(now - last, 8); last = now;
        this.vel.set(dx * 16 / dt, dy * 16 / dt);
      } else if (P.size === 2 && g) {
        const n = two(); moved = 99;
        this.zoomAt(g.d / Math.max(n.d, 1), n.mx, n.my);
        this.panPx(n.mx - g.mx, n.my - g.my);
        g = n;
      }
    });
    const up = e => {
      const p = P.get(e.pointerId); P.delete(e.pointerId); if (P.size < 2) g = null;
      if (P.size === 1) { this.vel.set(0, 0); }
      if (P.size === 0) {
        this.down = false;
        if (p && moved < 8) {
          const now = performance.now();
          lastTap = now; if (this.onTap) this.onTap(p.x, p.y); // 1 хуруу: зөвхөн чирэх, дарах (томруулахгүй)
          this.vel.set(0, 0);
        }
        if (performance.now() - last > 80) this.vel.set(0, 0);
      }
    };
    el.addEventListener('pointerup', up); el.addEventListener('pointercancel', up);
    el.addEventListener('wheel', e => { e.preventDefault(); const p = toStage(e.clientX, e.clientY); this.anim = null; this.zoomAt(e.deltaY < 0 ? 1 / 1.15 : 1.15, p.x, p.y); }, { passive: false });
    el.addEventListener('gesturestart', e => e.preventDefault());
  }
}
