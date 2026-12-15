// Өгөгдөл ачаалах, өндрийн функц
import * as THREE from 'three';

export const W = {}; // meta, H (Float32Array), ids, veg, lakes ...

function loadImg(url) {
  return new Promise((res, rej) => { const im = new Image(); im.onload = () => res(im); im.onerror = rej; im.src = url; });
}
async function loadRaw(url) { // өнгө хөрвүүлэлтгүй яг утгаар нь
  const blob = await (await fetch(url)).blob();
  try { return await createImageBitmap(blob, { colorSpaceConversion: 'none', premultiplyAlpha: 'none' }); }
  catch (e) { return loadImg(URL.createObjectURL(blob)); }
}
function pixels(im) {
  const c = document.createElement('canvas'); c.width = im.width; c.height = im.height;
  const g = c.getContext('2d', { willReadFrequently: true }); g.drawImage(im, 0, 0);
  return g.getImageData(0, 0, im.width, im.height).data;
}

export async function loadWorld(base, progress, qs = '') {
  const meta = await (await fetch(base + 'world.json' + qs)).json(); progress(0.1);
  Object.assign(W, meta);
  const hp = pixels(await loadRaw(base + 'height.png' + qs)); progress(0.3);
  const H = new Float32Array(meta.HW * meta.HH);
  for (let i = 0; i < H.length; i++) H[i] = ((hp[i * 4] << 8 | hp[i * 4 + 1]) - 32768) / meta.hscale;
  // уул байхгүй: газрыг бараг тэгш, зөөлөн долгиотой болгоно
  const flat = h => h <= 3 ? h : 3 + (h - 3) * 0.06;
  for (let i = 0; i < H.length; i++) H[i] = flat(H[i]);
  for (const l of meta.lakes) l.level = flat(l.level);
  // дэлхийн захад газар шулуун тасрахгүй: жинхэнэ эрэг шиг гүн далай руу зөөлөн орно
  { const w = meta.HW, h = meta.HH, cx = (meta.X1 - meta.X0) / (w - 1), cz = (meta.Y1 - meta.Y0) / (h - 1);
    const B = 300, DEEP = -90;
    const wig = (s, k) => Math.sin(s * 0.011 + k) * 0.5 + Math.sin(s * 0.029 + k * 2.3) * 0.3 + Math.sin(s * 0.071 + k * 4.1) * 0.2;
    const ss = t => t * t * (3 - 2 * t);
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) {
      const x = i * cx, z = j * cz;
      const d = Math.min(x + wig(z, 1) * 50, (w - 1 - i) * cx + wig(z, 2) * 50, z + wig(x, 3) * 50, (h - 1 - j) * cz + wig(x, 4) * 50);
      if (d >= B) continue;
      const k = j * w + i, t = ss(Math.max(0, d / B));
      if (H[k] > DEEP) H[k] = DEEP + (H[k] - DEEP) * t;
    } }
  W.H = H;
  const [ids, veg, lakes] = await Promise.all(['ids.png', 'veg.png', 'lakes.png'].map(f => loadRaw(base + f + qs)));
  W.ids = { w: ids.width, h: ids.height, d: pixels(ids) };
  W.veg = { w: veg.width, h: veg.height, d: pixels(veg) };
  W.lakesData = { w: lakes.width, h: lakes.height, d: pixels(lakes) };
  progress(0.4);
  const tl = new THREE.TextureLoader();
  const ld = u => new Promise((res, rej) => tl.load(u, res, undefined, rej));
  [W.colorTex, W.terrTex] = await Promise.all([ld(base + 'color.jpg' + qs), ld(base + 'terr.png' + qs)]);
  W.colorTex.colorSpace = THREE.SRGBColorSpace;
  W.terrTex.colorSpace = THREE.SRGBColorSpace;
  for (const t of [W.colorTex, W.terrTex]) { t.anisotropy = 4; t.generateMipmaps = true; t.minFilter = THREE.LinearMipmapLinearFilter; }
  progress(0.55);
  // өндрийн текстур (ус, бусад шэйдэрт)
  const hf = new Uint16Array(H.length);
  for (let i = 0; i < H.length; i++) hf[i] = THREE.DataUtils.toHalfFloat(H[i]);
  const ht = new THREE.DataTexture(hf, meta.HW, meta.HH, THREE.RedFormat, THREE.HalfFloatType);
  ht.minFilter = ht.magFilter = THREE.LinearFilter; ht.needsUpdate = true;
  W.heightTex = ht;
  W.lakeById = {}; for (const l of meta.lakes) W.lakeById[l.id] = l;
  W.cell = (meta.X1 - meta.X0) / (meta.HW - 1);
  W.cellZ = (meta.Y1 - meta.Y0) / (meta.HH - 1);
  return W;
}

// (x,z) дээрх газрын өндөр (усан доор сөрөг)
export function heightAt(x, z) {
  const fx = Math.min(Math.max((x - W.X0) / W.cell, 0), W.HW - 1.001);
  const fz = Math.min(Math.max((z - W.Y0) / W.cellZ, 0), W.HH - 1.001);
  const i = fx | 0, j = fz | 0, u = fx - i, v = fz - j, w = W.HW, H = W.H;
  const a = H[j * w + i], b = H[j * w + i + 1], c = H[(j + 1) * w + i], d = H[(j + 1) * w + i + 1];
  return (a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v;
}
// усны түвшин (далай 0, нуур өөрийн түвшин) эсвэл null
export function waterAt(x, z) {
  const L = W.lakesData, i = Math.round((x - W.X0) / W.cell), j = Math.round((z - W.Y0) / W.cellZ);
  if (i >= 0 && j >= 0 && i < L.w && j < L.h) {
    const id = L.d[(j * L.w + i) * 4];
    if (id) { const lk = W.lakeById[id]; if (lk) return lk.level; }
  }
  return heightAt(x, z) < 0.3 ? 0 : null;
}
export function isLand(x, z) { return waterAt(x, z) === null; }
export function vegAt(x, z) {
  const V = W.veg, i = Math.round((x - W.X0) / (W.X1 - W.X0) * (V.w - 1)), j = Math.round((z - W.Y0) / (W.Y1 - W.Y0) * (V.h - 1));
  if (i < 0 || j < 0 || i >= V.w || j >= V.h) return [0, 0, 0];
  const k = (j * V.w + i) * 4; return [V.d[k] / 255, V.d[k + 1] / 255, V.d[k + 2] / 255];
}
// газрын (x,z) аль улсынх вэ (-1 = хэнийх ч биш)
export function countryAt(x, z) {
  const I = W.ids, i = Math.round((x - W.X0) / (W.X1 - W.X0) * I.w - 0.5), j = Math.round((z - W.Y0) / (W.Y1 - W.Y0) * I.h - 0.5);
  if (i < 0 || j < 0 || i >= I.w || j >= I.h) return -1;
  return I.d[(j * I.w + i) * 4] - 1;
}
// энгийн давтагдах санамсаргүй тоо
export function rng(seed) {
  let s = seed >>> 0 || 1;
  return () => { s ^= s << 13; s >>>= 0; s ^= s >>> 17; s ^= s << 5; s >>>= 0; return s / 4294967296; };
}
