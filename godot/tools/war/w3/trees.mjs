import fs from 'fs'; import { W, CT, cities, heightAt, THREE } from './bake.mjs';
const { isLand, solidLand, vegAt, colAt, rng } = await import('./src/world.js'); const T = 360, g = 6.2, n = [0, 0, 0, 0], tiles = {};
const avoid = cities.list.map(o => [o.c.x, o.c.y, (['steppe', 'home', 'forest', 'khitan', 'alamut', 'tibet', 'player'].includes(o.c.style) ? 70 : o.c.kind === 'camp' ? 40 : 112) * o.sc]);
for (let ti = Math.floor(W.X0 / T); ti <= W.X1 / T; ti++) for (let tj = Math.floor(W.Y0 / T); tj <= W.Y1 / T; tj++) { const r = rng(ti * 7919 + tj * 104729 + 3), out = []; const av = avoid.filter(([x, z, R]) => x > ti * T - R && x < (ti + 1) * T + R && z > tj * T - R && z < (tj + 1) * T + R);
  for (let a = 0; a < T; a += g) for (let b = 0; b < T; b += g) { const x = ti * T + a + r() * g, z = tj * T + b + r() * g; if (x < W.X0 || x > W.X1 || z < W.Y0 || z > W.Y1) continue; const v = vegAt(x, z), tot = v[0] + v[1] + v[2], cl = .55 + .45 * Math.sin(x * .021 + Math.sin(z * .017) * 2) * Math.sin(z * .019 + x * .004); let t = -1;
    if (r() > tot * 1.15 * cl) { const cc = colAt(x, z), gr = cc[1] - cc[0], sand = cc[0] - cc[1]; if (r() < (gr > .04 ? .03 : sand > .06 ? .004 : .016)) t = 3; else continue; }
    else { let p = r() * tot; t = p > v[0] ? p > v[0] + v[1] ? 2 : 1 : 0; }
    if (heightAt(x, z) < 1.2 || !isLand(x, z) || !solidLand(x, z) || av.some(([cx, cz, R]) => (x - cx) ** 2 + (z - cz) ** 2 < R * R)) continue; n[t]++; out.push([Math.floor((x - ti * T) / T * 256), Math.floor((z - tj * T) / T * 256), t | Math.floor(r() * 64) << 2]); }
  if (out.length) tiles[ti + '_' + tj] = out; }
const K = Object.keys(tiles), mx = Math.max(...K.map(k => tiles[k].length)); console.log(n, K.length, 'max', mx, 'mean', K.reduce((a, k) => a + tiles[k].length, 0) / K.length);
fs.writeFileSync('trees.json', JSON.stringify(tiles));
