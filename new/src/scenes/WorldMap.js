// Дэлхийн газрын зураг: хэвтээ, чирж гүйлгэнэ, 2 хуруугаар/дугуйгаар томруулна, улсын шилтгээн дээр дарж мэдээлэл харна.
import { COUNTRIES } from '../data/world.js';
import { VIEW, toStage } from '../view.js';

const X0 = -9600, X1 = 5400, Y0 = -2000, Y1 = 6800;          // дэлхийн хил (terrain.webp энэ хэмжээгээр сунана)
const HOME = { x: 1500, y: 2700 };                              // Монгол нутгийн төв
const TY = { heavy: 'Хүнд явган', cav: 'Морьт', archer: 'Харваач', foot: 'Явган' };
const fmt = n => String(Math.round(n)).replace(/\B(?=(\d{3})+(?!\d))/g, ',');

export class WorldMap extends Phaser.Scene {
  constructor() { super('WorldMap'); }

  preload() {
    this.load.image('terrain', 'assets/terrain.webp?v=1');
    const kg = new Set(COUNTRIES.map(c => c.kg));
    kg.forEach(k => this.load.image('kg_' + k, k === 'mn' ? '../hf/tr/tr_b2.webp?v=1' : '../hf/kg/' + k + '.webp?v=1'));   // mn = Монгол овгийн хүрээ (гэр)
  }

  create() {
    document.getElementById('load').style.display = 'none';
    const cam = this.cameras.main;
    this.add.image(X0, Y0, 'terrain').setOrigin(0, 0).setDisplaySize(X1 - X0, Y1 - Y0);
    cam.setBounds(X0, Y0, X1 - X0, Y1 - Y0);

    // улсууд
    this.items = COUNTRIES.map(c => {
      const g = this.add.container(c.x, c.y);
      const col = Phaser.Display.Color.HexStringToColor(c.c || '#d4a017').color;
      const ring = this.add.ellipse(0, 6, 230, 70, col, 0.35).setStrokeStyle(6, col, 0.9);
      const img = this.add.image(0, 10, 'kg_' + c.kg).setOrigin(0.5, 1);
      const s = 240 / Math.max(img.width, 1); img.setScale(s);
      const lbl = this.add.text(0, 30, c.n, { fontFamily: 'Georgia,serif', fontSize: '64px', fontStyle: 'bold', color: '#fff3cf', stroke: '#2a1608', strokeThickness: 10 }).setOrigin(0.5, 0);
      const pw = this.add.text(0, 104, '⚔ ' + fmt(c.p), { fontFamily: 'system-ui,sans-serif', fontSize: '44px', fontStyle: 'bold', color: '#ffd770', stroke: '#2a1608', strokeThickness: 8 }).setOrigin(0.5, 0);
      g.add([ring, img, lbl, pw]);
      return { c, g, lbl, pw };
    });

    // гэр маркер
    const hm = this.hm = this.add.container(HOME.x, HOME.y);
    hm.add([this.add.circle(0, 0, 70, 0x2e86c1, 0.85).setStrokeStyle(8, 0xffd770),
      this.add.text(0, 0, '🏠', { fontSize: '80px' }).setOrigin(0.5),
      this.add.text(0, 90, 'Миний нутаг', { fontFamily: 'Georgia,serif', fontSize: '60px', fontStyle: 'bold', color: '#ffd770', stroke: '#000', strokeThickness: 10 }).setOrigin(0.5, 0)]);

    this.minZ = () => Math.max(VIEW.w / (X1 - X0), VIEW.h / (Y1 - Y0));
    this.setZoom(0.12); cam.centerOn(HOME.x, HOME.y);
    this.bindInput();
    document.getElementById('zi').onclick = () => this.setZoom(cam.zoom * 1.4);
    document.getElementById('zo').onclick = () => this.setZoom(cam.zoom / 1.4);
    document.getElementById('home').onclick = () => { this.setZoom(0.12); cam.centerOn(HOME.x, HOME.y); };
    this.scale.on('resize', () => this.setZoom(cam.zoom));
  }

  setZoom(z, sx, sy) {
    const cam = this.cameras.main, nz = Phaser.Math.Clamp(z, this.minZ(), 0.6);
    if (sx == null) { sx = VIEW.w / 2; sy = VIEW.h / 2; }
    const wp = cam.getWorldPoint(sx, sy);
    cam.setZoom(nz);
    const wp2 = cam.getWorldPoint(sx, sy);
    cam.scrollX += wp.x - wp2.x; cam.scrollY += wp.y - wp2.y;
    // хол үед нэр/хүчийг томруулж уншигдахуйц байлгана
    const k = Phaser.Math.Clamp(0.24 / nz, 0.6, 4);
    (this.items || []).forEach(it => { it.g.setScale(k); it.pw.setVisible(nz > 0.07); });
    if (this.hm) this.hm.setScale(k * 0.7);
  }

  // Өөрсдийн оролт: тайз эргэсэн үед ч зөв (toStage)
  bindInput() {
    const el = document.getElementById('stage').querySelector('canvas'), cam = this.cameras.main, P = new Map();
    let moved = 0, pinch = null;
    el.addEventListener('pointerdown', e => { el.setPointerCapture(e.pointerId); P.set(e.pointerId, toStage(e.clientX, e.clientY)); moved = 0;
      if (P.size === 2) { const [a, b] = [...P.values()]; pinch = { d: Math.hypot(a.x - b.x, a.y - b.y), z: cam.zoom }; } });
    el.addEventListener('pointermove', e => { if (!P.has(e.pointerId)) return; const p = toStage(e.clientX, e.clientY), o = P.get(e.pointerId); P.set(e.pointerId, p);
      if (P.size === 1) { const dx = p.x - o.x, dy = p.y - o.y; moved += Math.abs(dx) + Math.abs(dy); cam.scrollX -= dx / cam.zoom; cam.scrollY -= dy / cam.zoom; }
      else if (P.size === 2 && pinch) { const [a, b] = [...P.values()]; const d = Math.hypot(a.x - b.x, a.y - b.y); moved = 99; this.setZoom(pinch.z * d / pinch.d, (a.x + b.x) / 2, (a.y + b.y) / 2); } });
    const up = e => { const p = P.get(e.pointerId); P.delete(e.pointerId); if (P.size < 2) pinch = null; if (p && moved < 8 && P.size === 0) this.tap(p.x, p.y); };
    el.addEventListener('pointerup', up); el.addEventListener('pointercancel', up);
    el.addEventListener('wheel', e => { e.preventDefault(); const p = toStage(e.clientX, e.clientY); this.setZoom(cam.zoom * (e.deltaY < 0 ? 1.15 : 1 / 1.15), p.x, p.y); }, { passive: false });
  }

  tap(sx, sy) {
    const w = this.cameras.main.getWorldPoint(sx, sy);
    let best = null, bd = 1e9;
    this.items.forEach(it => { const d = Math.hypot(it.c.x - w.x, it.c.y - (w.y + 60 * it.g.scaleX)); if (d < bd) { bd = d; best = it; } });
    const r = 260 * (best ? best.g.scaleX : 1);
    if (best && bd < r) this.showPop(best.c); else this.hidePop();
  }

  showPop(c) {
    const el = document.getElementById('pop');
    el.innerHTML = '<h3>' + c.n + '</h3>' +
      '<div class="r">Хүч: <b>' + fmt(c.p) + '</b></div>' +
      '<div class="r">Голлох цэрэг: <b>' + (TY[c.ty] || c.ty) + '</b></div>' +
      '<div class="bt"><button disabled>⚔ Дайрах (удахгүй)</button><button class="g" id="pc">Хаах</button></div>';
    el.style.display = 'block';
    document.getElementById('pc').onclick = () => this.hidePop();
    this.cameras.main.pan(c.x, c.y, 300, 'Sine.easeOut');
  }
  hidePop() { document.getElementById('pop').style.display = 'none'; }
}
