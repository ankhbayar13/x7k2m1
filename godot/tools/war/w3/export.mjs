import fs from 'fs'; import { W, CT, cities, scene, heightAt, D, THREE } from './bake.mjs';
const { addPlayerBase } = await import('./src/cities.js');
const SUN = new THREE.Vector3(-0.439, 0.643, 0.627).normalize(), sunC = [1, .95, .84].map(v => v * 1.114), sky = [.62, .74, .98].map(v => v * .36), gnd = [.44, .42, .3].map(v => v * .36);
const aces = (r, g, b) => { r /= .6; g /= .6; b /= .6; const a = [.59719 * r + .35458 * g + .04823 * b, .076 * r + .90834 * g + .01566 * b, .0284 * r + .13383 * g + .83777 * b].map(v => (v * (v + .0245786) - .000090537) / (v * (.983729 * v + .432951) + .238081));
  return [1.60475 * a[0] - .53108 * a[1] - .07367 * a[2], -.10208 * a[0] + 1.10813 * a[1] - .00605 * a[2], -.00327 * a[0] - .07276 * a[1] + 1.07602 * a[2]].map(v => { v = Math.min(1, Math.max(0, v)); return v <= .0031308 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - .055; }); };
// a small depth raster looking along -d (d points to the eye)
function raster(P, d, res, half, idb) {
  const u = Math.abs(d.y) > .98 ? new THREE.Vector3(1, 0, 0) : new THREE.Vector3(0, 1, 0).cross(d).normalize(), v = d.clone().cross(u).normalize(), Z = new Float32Array(res * res).fill(-1e9), id = idb ? new Int32Array(res * res).fill(-1) : null, n = P.length / 9, k = res / (2 * half);
  const at = i => [(P[i] * u.x + P[i + 1] * u.y + P[i + 2] * u.z) * k + res / 2, (P[i] * v.x + P[i + 1] * v.y + P[i + 2] * v.z) * k + res / 2, P[i] * d.x + P[i + 1] * d.y + P[i + 2] * d.z];
  for (let t = 0; t < n; t++) { const a = at(t * 9), b = at(t * 9 + 3), c = at(t * 9 + 6); const A = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]); if (Math.abs(A) < 1e-9) continue; if (idb && A < 0) continue;
    const x0 = Math.max(0, Math.floor(Math.min(a[0], b[0], c[0]))), x1 = Math.min(res - 1, Math.ceil(Math.max(a[0], b[0], c[0]))), y0 = Math.max(0, Math.floor(Math.min(a[1], b[1], c[1]))), y1 = Math.min(res - 1, Math.ceil(Math.max(a[1], b[1], c[1])));
    for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) { const px = x + .5, py = y + .5, w0 = ((b[0] - px) * (c[1] - py) - (b[1] - py) * (c[0] - px)) / A, w1 = ((c[0] - px) * (a[1] - py) - (c[1] - py) * (a[0] - px)) / A, w2 = 1 - w0 - w1; if (w0 < -.001 || w1 < -.001 || w2 < -.001) continue;
      const z = w0 * a[2] + w1 * b[2] + w2 * c[2], q = y * res + x; if (z > Z[q]) { Z[q] = z; if (id) id[q] = t; } } }
  return { Z, id, u, v, res, k, d };
}
const lit = (R, x, y, z, bias) => { const a = (x * R.u.x + y * R.u.y + z * R.u.z) * R.k + R.res / 2, b = (x * R.v.x + y * R.v.y + z * R.v.z) * R.k + R.res / 2, d = x * R.d.x + y * R.d.y + z * R.d.z; let s = 0; for (const [i, j] of [[-.9, -.4], [.4, -.9], [.9, .4], [-.4, .9]]) { const u = Math.floor(a + i), v = Math.floor(b + j); s += u < 0 || v < 0 || u >= R.res || v >= R.res ? 1 : R.Z[v * R.res + u] > d + bias ? 0 : 1; } return s / 4; };
const VIEWS = []; for (const el of [36, 56, 78]) for (const az of [-42, -20, 0, 20, 42]) { const e = el * Math.PI / 180, a = az * Math.PI / 180; VIEWS.push(new THREE.Vector3(Math.sin(a) * Math.cos(e), Math.sin(e), Math.cos(a) * Math.cos(e))); }
const CELL = 256; const models = []; const parts = []; let off = 0, tot = 0, kept = 0;
function model(name, g, cx, gy, cz, g2) {
  const p0 = g.attributes.position.array, n0 = g.attributes.normal.array, c0 = g.attributes.color.array, a0 = g.attributes.ao.array, gl = g.attributes.glow.array, n = p0.length / 9; const P = new Float32Array(p0.length); let R = 0, top = 0;
  for (let i = 0; i < p0.length; i += 3) { P[i] = p0[i] - cx; P[i + 1] = p0[i + 1] - gy; P[i + 2] = p0[i + 2] - cz; R = Math.max(R, Math.hypot(P[i], P[i + 2])); top = Math.max(top, P[i + 1]); }
  const seen = new Uint8Array(n), half = Math.hypot(R, top) + 4, res = Math.min(1400, Math.round(half * 7)); for (const d of VIEWS) { const r = raster(P, d, res, half, true); for (const t of r.id) if (t >= 0) seen[t] = 1; }
  const S = raster(P, SUN, Math.min(1600, Math.round(half * 8)), half), V = [], C = [], I = [], map = new Map();
  for (let t = 0; t < n; t++) { if (!seen[t]) continue; const mx = (P[t * 9] + P[t * 9 + 3] + P[t * 9 + 6]) / 3, my = (P[t * 9 + 1] + P[t * 9 + 4] + P[t * 9 + 7]) / 3, mz = (P[t * 9 + 2] + P[t * 9 + 5] + P[t * 9 + 8]) / 3;
    for (let j = 0; j < 3; j++) { const i = t * 9 + j * 3, nx = n0[i], ny = n0[i + 1], nz = n0[i + 2], ndl = Math.max(0, nx * SUN.x + ny * SUN.y + nz * SUN.z); const x = P[i], y = P[i + 1], z = P[i + 2], q = .12, low = ny > .9 && y < 2.2;
      const vis = low ? 1 : ndl > 0 ? lit(S, x + (mx - x) * q + nx * .35, y + (my - y) * q + ny * .35, z + (mz - z) * q + nz * .35, .5) : 0, ao = (.58 + .42 * Math.min(1, Math.max(0, a0[t * 3 + j] / 2.6)) ** .8) * (low ? 1.35 : 1);
      const amb = [0, 1, 2].map(k => gnd[k] + (sky[k] - gnd[k]) * (ny * .5 + .5)); const alb = [0, 1, 2].map(k => c0[i + k] * Math.min(1, ao)); const L = [0, 1, 2].map(k => alb[k] * (amb[k] + sunC[k] * ndl * vis) + (gl[t * 3 + j] ? [.16, .09, .03][k] : 0)); const o = aces(...L).map(v => Math.round(v * 255));
      const tint = g2 && (Math.abs(g2.attributes.color.array[i] - c0[i]) + Math.abs(g2.attributes.color.array[i + 1] - c0[i + 1]) > .01); const al = tint ? 0 : low ? 255 : ny > .35 ? 170 : 90; if (tint) { const l = Math.round(255 * Math.min(1, (amb[1] + sunC[1] * ndl * vis) * .82 * Math.min(1, ao))); o[0] = o[1] = o[2] = l; }
      const key = `${Math.round(x * 50)},${Math.round(y * 50)},${Math.round(z * 50)},${o},${al}`; let v = map.get(key); if (v === undefined) { v = V.length / 3; V.push(x, y, z); C.push(...o, al); map.set(key, v); } I.push(v); } }
  const k = I.length / 3; tot += n; kept += k;
  // shadow on the flat ground: seen from above, y = 0
  const sh = Buffer.alloc(CELL * CELL), hs = R * 1.02 + 14; for (let j = 0; j < CELL; j++) for (let i = 0; i < CELL; i++) { let s = 0; for (const [a, b] of [[.25, .25], [.75, .25], [.25, .75], [.75, .75]]) s += lit(S, ((i + a) / CELL * 2 - 1) * hs, .3, ((j + b) / CELL * 2 - 1) * hs, 1.2); sh[j * CELL + i] = 255 - s / 4 * 255; }
  const v = Buffer.from(new Float32Array(V).buffer), c = Buffer.from(C), ix = Buffer.from(new Uint32Array(I).buffer); parts.push(v, c, ix); models.push({ n: name, nv: V.length / 3, ni: I.length, top: +top.toFixed(1), r: +R.toFixed(1), hs: +hs.toFixed(1) }); fs.appendFileSync('shadow.raw', sh); return models.length - 1;
}
fs.writeFileSync('shadow.raw', ''); const place = []; const rel = o => [o.c.x, Math.max(heightAt(o.c.x, o.c.y), .5), o.c.y]; const camps = {}; let clan = -1;
const src = { getter: null }; const base = (lv, col, seed) => { const m = addPlayerBase(scene, 1600, 2700, col, seed, lv); return m.geometry; }; const hy = Math.max(heightAt(1600, 2700), .5);
for (const o of cities.list) { const [x, y, z] = rel(o), c = o.c; let m;
  if (c.kind === 'camp') { if (!(c.lv in camps)) camps[c.lv] = model('camp' + c.lv, o.mesh.geometry, x, y, z); m = camps[c.lv]; }
  else if (c.kind === 'clan') { if (clan < 0) clan = model('clan', o.mesh.geometry, x, y, z); m = clan; }
  else m = model(c.home ? 'home' : c.gid, o.mesh.geometry, x, y, z);
  place.push([c.home ? 'city' : c.kind === 'clan' ? 'clan' + c.ci : c.gid, m, Math.round(c.x), Math.round(c.y), c.c || '#c0392b', c.kg || '', c.style, c.id]); }
for (const [lv, nm] of [[6, 'pl1'], [19, 'pl2'], [30, 'pl3']]) model(nm, base(lv, '#c0392b', 'aa' + lv), 1600, hy, 2700);
// roads: thin strips
{ const rd = scene.children.find(m => m.geometry && m.geometry.index && m.geometry.attributes.color && !m.geometry.attributes.glow && !m.geometry.attributes.aA); const p = rd.geometry.attributes.position.array, V = [], I = [...rd.geometry.index.array]; for (let i = 0; i < p.length; i += 3) V.push(p[i], .12, p[i + 2]); console.log('roads', V.length / 3, I.length / 3); parts.push(Buffer.from(new Float32Array(V).buffer), Buffer.alloc(V.length / 3 * 4, 255), Buffer.from(new Uint32Array(I).buffer)); models.push({ n: 'roads', nv: V.length / 3, ni: I.length, top: 0, r: 0, hs: 0 }); }
// flags
const fm = scene.children.find(m => m.isInstancedMesh); const fl = []; { const M = new THREE.Matrix4(), a = fm.geometry.attributes.aCell.array; for (let i = 0; i < fm.count; i++) { fm.getMatrixAt(i, M); const e = M.elements; fl.push([+e[12].toFixed(1), +e[13].toFixed(1), +e[14].toFixed(1), +Math.hypot(e[0], e[1], e[2]).toFixed(2), a[i * 2] + a[i * 2 + 1] * 8]); } }
fs.writeFileSync('models.bin', Buffer.concat(parts)); fs.writeFileSync('models.json', JSON.stringify({ models, place, flags: fl, cell: CELL }));
console.log('tris', tot, '->', kept, 'verts', models.reduce((a, m) => a + m.nv, 0), 'models', models.length, 'flags', fl.length); console.log(JSON.stringify(models.filter((m, i) => i % 9 === 0)));
