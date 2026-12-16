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

// PNG (8 бит RGB/RGBA) задлагч: өнгө хувиргалтгүй яг утга
async function decodePNG(buf, w0, h0) {
  if (typeof DecompressionStream === 'undefined') return null;
  const d = new Uint8Array(buf), dv = new DataView(buf); let o = 8, w = 0, h = 0, ct = 0, bd = 0; const parts = [];
  while (o < d.length) { const len = dv.getUint32(o), type = String.fromCharCode(d[o + 4], d[o + 5], d[o + 6], d[o + 7]);
    if (type === 'IHDR') { w = dv.getUint32(o + 8); h = dv.getUint32(o + 12); bd = d[o + 16]; ct = d[o + 17]; if (d[o + 20]) return null; }
    else if (type === 'IDAT') parts.push(d.subarray(o + 8, o + 8 + len)); else if (type === 'IEND') break;
    o += 12 + len; }
  if (bd !== 8 || (ct !== 0 && ct !== 2 && ct !== 6) || (w0 && (w !== w0 || h !== h0))) return null;
  const bpp = ct === 6 ? 4 : ct === 2 ? 3 : 1, stride = w * bpp;
  const raw = new Uint8Array(await new Response(new Blob(parts).stream().pipeThrough(new DecompressionStream('deflate'))).arrayBuffer());
  if (raw.length < (stride + 1) * h) return null;
  const out = new Uint8Array(w * h * 4); let prev = new Uint8Array(stride), cur = new Uint8Array(stride);
  for (let y = 0; y < h; y++) { const f = raw[y * (stride + 1)], r = raw.subarray(y * (stride + 1) + 1, (y + 1) * (stride + 1));
    for (let x = 0; x < stride; x++) { const a = x >= bpp ? cur[x - bpp] : 0, b = prev[x], c = x >= bpp ? prev[x - bpp] : 0; let v = r[x];
      if (f === 1) v += a; else if (f === 2) v += b; else if (f === 3) v += (a + b) >> 1;
      else if (f === 4) { const p = a + b - c, pa = Math.abs(p - a), pb = Math.abs(p - b), pc = Math.abs(p - c); v += pa <= pb && pa <= pc ? a : pb <= pc ? b : c; }
      cur[x] = v & 255; }
    if (bpp === 1) for (let x = 0; x < w; x++) { const k = (y * w + x) * 4; out[k] = out[k + 1] = out[k + 2] = cur[x]; out[k + 3] = 255; }
    else for (let x = 0; x < w; x++) { const k = (y * w + x) * 4; out[k] = cur[x * bpp]; out[k + 1] = cur[x * bpp + 1]; out[k + 2] = cur[x * bpp + 2]; out[k + 3] = 255; }
    const t = prev; prev = cur; cur = t; }
  out.width = w; out.height = h;
  return out;
}
// өгөгдлийн зургийг зураг биш файл (maps.json, base64) хэлбэрээр уншина: утас, сервер зургийг өөрчилж чадахгүй, яг утга
async function loadData(name, w0, h0) {
  try { if (!mapsP) mapsP = fetch(base0 + 'maps.json' + qs0).then(r => r.json());
    const bin = atob((await mapsP)[name]), u = new Uint8Array(bin.length); for (let i = 0; i < bin.length; i++) u[i] = bin.charCodeAt(i);
    const p = await decodePNG(u.buffer, w0, h0); if (p) return { w: p.width, h: p.height, d: p, exact: true }; } catch (e) {}
  const im = await loadRaw(base0 + name + '.png' + qs0);
  return { w: im.width, h: im.height, d: pixels(im), exact: false };
}
let base0 = '', qs0 = '', mapsP = null;
// нөөц арга: canvas-аар уншсан үед гарсан ганц нүдний огцом үсрэлтийг засна (далай, нам газар)
function despike(H, w, h, hs) {
  const step = 256 / hs, src = Float32Array.from(H), nb = new Float32Array(8);
  for (let j = 1; j < h - 1; j++) for (let i = 1; i < w - 1; i++) {
    let n = 0; for (let dj = -1; dj <= 1; dj++) for (let di = -1; di <= 1; di++) if (di || dj) nb[n++] = src[(j + dj) * w + i + di];
    nb.sort(); const med = (nb[3] + nb[4]) / 2, k = j * w + i, df = src[k] - med;
    if (med < 3 && Math.abs(df) > step * 0.6) H[k] = src[k] - Math.round(df / step) * step;
  }
}

export async function loadWorld(base, progress, qs = '') {
  const meta = await (await fetch(base + 'world.json' + qs)).json(); progress(0.1);
  Object.assign(W, meta);
  // өндрийн PNG-г өөрөө задална: iPhone-ий canvas өнгийг бага зэрэг өөрчилдөг тул далайд цэг, зураас гардаг байсан
  base0 = base; qs0 = qs;
  const HD = await loadData('height', meta.HW, meta.HH), hp = HD.d;
  progress(0.3);
  const H = new Float32Array(meta.HW * meta.HH);
  for (let i = 0; i < H.length; i++) H[i] = ((hp[i * 4] << 8 | hp[i * 4 + 1]) - 32768) / meta.hscale;
  despike(H, meta.HW, meta.HH, meta.hscale);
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
  [W.ids, W.veg, W.lakesData] = await Promise.all([loadData('ids'), loadData('veg'), loadData('lakes')]);
  // дотоод нуурыг газар болгоно (утсан дээр цэнхэр/цагаан толбо гаргадаг байсан)
  const M = new Uint8Array(W.lakesData.w * W.lakesData.h); // хуучин нуурын газар
  { const L = W.lakesData, lk = {}; for (const l of meta.lakes) lk[l.id] = l;
    for (let k = 0; k < L.w * L.h; k++) { const a = L.d[k * 4];
      if (a && lk[a] && L.w === meta.HW && L.h === meta.HH) H[k] = Math.max(H[k], lk[a].level, 2.0); // нуурын ёроолыг эргэн тойрны газартай тэгшилнэ
      if (a) M[k] = 1; L.d[k * 4] = 0; } }
  // далайг цэвэрлэнэ: том газраас 3+ нүд хол далай үргэлж гүн, далайн дунд жижиг толбо/зураас (6 нүднээс бага) үлдэхгүй
  { const w = meta.HW, h = meta.HH, n = w * h, land = new Uint8Array(n), comp = new Int32Array(n), q = new Int32Array(n);
    for (let k = 0; k < n; k++) land[k] = H[k] >= 0.3 ? 1 : 0;
    for (let k0 = 0; k0 < n; k0++) { if (!land[k0] || comp[k0]) continue;
      let a = 0, b = 0; q[b++] = k0; comp[k0] = -1;
      while (a < b) { const k = q[a++], i = k % w; for (const m of [i > 0 ? k - 1 : -1, i < w - 1 ? k + 1 : -1, k - w, k + w]) if (m >= 0 && m < n && land[m] && !comp[m]) { comp[m] = -1; q[b++] = m; } }
      for (let t = 0; t < b; t++) comp[q[t]] = b; }
    // том газраас зай (хэвтээ/босоо/диагональ алхам)
    const D = new Uint8Array(n).fill(255); let a = 0, b = 0;
    for (let k = 0; k < n; k++) if (land[k] && comp[k] >= 40) { D[k] = 0; q[b++] = k; }
    while (a < b) { const k = q[a++], i = k % w, j = (k / w) | 0, d = D[k] + 1; if (d > 4) continue;
      for (let dj = -1; dj <= 1; dj++) for (let di = -1; di <= 1; di++) { const u = i + di, v = j + dj; if (u < 0 || v < 0 || u >= w || v >= h) continue; const m = v * w + u; if (D[m] > d) { D[m] = d; q[b++] = m; } } }
    for (let k = 0; k < n; k++) { if (D[k] < 3) continue;
      if (!land[k] || comp[k] < 6) H[k] = Math.min(H[k], -12); } }
  progress(0.4);
  const tl = new THREE.TextureLoader();
  const ld = u => new Promise((res, rej) => tl.load(u, res, undefined, rej));
  [W.colorTex, W.terrTex] = await Promise.all([ld(base + 'color.jpg' + qs), ld(base + 'terr.png' + qs)]);
  W.colorTex.colorSpace = THREE.SRGBColorSpace;
  // хуучин нуурын өнгийг эргэн тойрны газрын өнгөөр будна
  { const im = W.colorTex.image, cw = im.width, ch = im.height, mw = W.lakesData.w, mh = W.lakesData.h;
    const cv = document.createElement('canvas'); cv.width = cw; cv.height = ch;
    const g = cv.getContext('2d', { willReadFrequently: true }); g.drawImage(im, 0, 0);
    const id = g.getImageData(0, 0, cw, ch), D = id.data, bad = new Uint8Array(cw * ch); let todo = [];
    for (let y = 0; y < ch; y++) for (let x = 0; x < cw; x++) {
      const mx = Math.round(x / (cw - 1) * (mw - 1)), my = Math.round(y / (ch - 1) * (mh - 1));
      let hit = 0; for (let dy = -2; dy <= 2 && !hit; dy++) for (let dx = -2; dx <= 2; dx++) { const u = mx + dx, v = my + dy; if (u >= 0 && v >= 0 && u < mw && v < mh && M[v * mw + u]) { hit = 1; break; } }
      if (hit) { bad[y * cw + x] = 1; todo.push(y * cw + x); }
    }
    for (let pass = 0; pass < 400 && todo.length; pass++) {
      const next = [], done = [];
      for (const k of todo) { const x = k % cw, y = (k / cw) | 0; let r = 0, gg = 0, b = 0, n = 0;
        for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [-1, -1], [1, -1], [-1, 1]]) { const u = x + dx, v = y + dy; if (u < 0 || v < 0 || u >= cw || v >= ch) continue; const q = v * cw + u; if (bad[q]) continue; r += D[q * 4]; gg += D[q * 4 + 1]; b += D[q * 4 + 2]; n++; }
        if (n) { D[k * 4] = r / n; D[k * 4 + 1] = gg / n; D[k * 4 + 2] = b / n; done.push(k); } else next.push(k); }
      for (const k of done) bad[k] = 0; todo = next;
    }
    g.putImageData(id, 0, 0); W.colorTex.image = cv; W.colorTex.needsUpdate = true; }
  { const im = W.colorTex.image, cw = 1024, ch = 601, cv = document.createElement('canvas'); cv.width = cw; cv.height = ch; // газрын өнгө (бут, өвс тарихад)
    const g = cv.getContext('2d', { willReadFrequently: true }); g.drawImage(im, 0, 0, cw, ch); W.col = { w: cw, h: ch, d: g.getImageData(0, 0, cw, ch).data }; }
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
  // далай дээр мод, бут гарахгүй: эргээс 2 нүднээс дотогш, жижиг арлууд дээр биш
  { const w = meta.HW, h = meta.HH, n = w * h, land = new Uint8Array(n), comp = new Int32Array(n), S = new Uint8Array(n);
    for (let k = 0; k < n; k++) land[k] = H[k] >= 0.3 ? 1 : 0;
    const q = new Int32Array(n);
    for (let k0 = 0; k0 < n; k0++) { if (!land[k0] || comp[k0]) continue;
      let a = 0, b = 0; q[b++] = k0; comp[k0] = -1;
      while (a < b) { const k = q[a++], i = k % w; for (const m of [i > 0 ? k - 1 : -1, i < w - 1 ? k + 1 : -1, k - w, k + w]) if (m >= 0 && m < n && land[m] && !comp[m]) { comp[m] = -1; q[b++] = m; } }
      for (let t = 0; t < b; t++) comp[q[t]] = b; }
    for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) { const k = j * w + i; if (!land[k] || comp[k] < 40) continue;
      let ok = 1; for (let dj = -2; dj <= 2 && ok; dj++) for (let di = -2; di <= 2; di++) { const u = i + di, v = j + dj; if (u < 0 || v < 0 || u >= w || v >= h || !land[v * w + u]) { ok = 0; break; } }
      S[k] = ok; }
    W.solid = S; }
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
export function solidLand(x, z) { // эргээс хол, том газар дээр (мод, мал тавихад)
  const i = Math.round((x - W.X0) / W.cell), j = Math.round((z - W.Y0) / W.cellZ);
  if (i < 0 || j < 0 || i >= W.HW || j >= W.HH) return false; return W.solid[j * W.HW + i] === 1;
}
export function vegAt(x, z) {
  const V = W.veg, i = Math.round((x - W.X0) / (W.X1 - W.X0) * (V.w - 1)), j = Math.round((z - W.Y0) / (W.Y1 - W.Y0) * (V.h - 1));
  if (i < 0 || j < 0 || i >= V.w || j >= V.h) return [0, 0, 0];
  const k = (j * V.w + i) * 4; return [V.d[k] / 255, V.d[k + 1] / 255, V.d[k + 2] / 255];
}
// газрын өнгө 0..1 (sRGB)
export function colAt(x, z) {
  const C = W.col, i = Math.round((x - W.X0) / (W.X1 - W.X0) * (C.w - 1)), j = Math.round((z - W.Y0) / (W.Y1 - W.Y0) * (C.h - 1));
  if (!C || i < 0 || j < 0 || i >= C.w || j >= C.h) return [0.4, 0.5, 0.3];
  const k = (j * C.w + i) * 4; return [C.d[k] / 255, C.d[k + 1] / 255, C.d[k + 2] / 255];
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
