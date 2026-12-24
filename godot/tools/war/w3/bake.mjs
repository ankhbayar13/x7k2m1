import fs from 'fs'; import * as THREE from 'three';
const RAW = fs.readFileSync('color.rgba'); let OUT = null;
const small = () => { const o = new Uint8ClampedArray(1024*601*4); for (let j=0;j<601;j++) for (let i=0;i<1024;i++) for (let c=0;c<4;c++) { const a=(j*2)*2048+i*2, s=OUT||RAW; o[(j*1024+i)*4+c]=(s[a*4+c]+s[(a+1)*4+c]+s[(a+2048)*4+c]+s[(a+2049)*4+c])/4; } return o; };
globalThis.document = { createElement: () => { const cv = { width: 0, height: 0, getContext: () => new Proxy({}, { get: (t, k) => k in t ? t[k] : k === 'getImageData' ? (x, y, w, h) => ({ width: w, height: h, data: w === 2048 ? new Uint8ClampedArray(RAW) : small() }) : k === 'putImageData' ? d => { OUT = d.data; } : () => {}, set: (t, k, v) => { t[k] = v; return true; } }) }; return cv; } };
globalThis.fetch = async u => { const f = u.replace(/\?.*/, ''); const b = fs.readFileSync(f); return { json: async () => JSON.parse(b), blob: async () => new Blob([b]) }; };
THREE.TextureLoader.prototype.load = (u, ok) => { ok({ image: { width: 2048, height: 1202 } }); };
const { W, loadWorld, heightAt, isLand } = await import('./src/world.js'); const CT = await import('./src/countries.js'); const { buildCities } = await import('./src/cities.js');
await loadWorld('data/', () => {});
const D = JSON.parse(fs.readFileSync('/tmp/hx/w1.json')); const TYPE = { }, ents = D.all.map(e => ({ id: e[0], t: e[1], x: e[2], y: e[3], n: e[4], p: e[10] || e[5], lv: e[6], ty: e[7] }));
const cl = D.cl.map((q, i) => ({ ...q, i, hx: q.hx ?? q.x, hy: q.hy ?? q.y, my: i === 0 }));
CT.applyGame({ C: D.C, me: { lv: 18, df: [1, 2, 1] }, clans: cl, ents });
const scene = new THREE.Scene(); const cities = buildCities(scene); const out = []; let T = 0, by = {};
for (const o of cities.list) { const n = o.mesh.geometry.attributes.position.count / 3; T += n; const k = o.c.kind || o.c.style; by[k] = by[k] || [0, 0]; by[k][0]++; by[k][1] += n; }
console.log(cities.list.length, 'tris', T, JSON.stringify(by)); console.log(JSON.stringify(D.cl[0]), scene.children.length, scene.children.slice(-3).map(m => m.type + (m.count || m.geometry.attributes.position.count)));
fs.writeFileSync('H.f32', Buffer.from(W.H.buffer)); fs.writeFileSync('col.rgba', Buffer.from(OUT.buffer));
export { W, CT, cities, scene, heightAt, isLand, D, THREE };
