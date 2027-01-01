"""Дүрийн гарыг л солино (game/tools/gar.py өөрчлөгдсөний дараа): бие, нүүр, будгийн байрлал хэвээр, шинэ гарыг ../proj/pc/tex/<нэр>_a|n|o.webp-ийн сул зайд буулгаж, ../proj/d3/<нэр>.glb дотор солино. dur.py-г бүтэн ажиллуулахгүй.
python3 gar.py munkh tseej hongor hun0 hun1 hun2 hun3 [old=git-ийн хувилбар]   (bpy, numpy, scipy, pillow). old: гарт барьсан зүйл, ханцуйн цэг зөөгдсөн бол тэр хувилбарын glb-тэй тулгаж зөөнө
Зүүн, баруун гар нэг зураг хуваана (толин тусгал)."""
import sys, os, json, struct, subprocess, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/../../turshilt/tools')
from gadarguu import *
import bpy; from mathutils.bvhtree import BVHTree; from scipy.spatial import cKDTree
H = os.path.dirname(os.path.abspath(__file__)); P_ = H + '/../proj/'; FAR = .030   # сүүдрийн зай: хуруу, ханцуйных л; биеийн сүүдрийг тооцвол алга нь хар болно (гар хөдөлдөг)
HANDS = ['hand%s%d' % (s, f) for s in 'LR' for f in range(3)]
def part(g, n):
    nd = next(x for x in g.j['nodes'] if x.get('name') == n and 'mesh' in x); p = g.j['meshes'][nd['mesh']]['primitives'][0]; return {k: g.acc(v) for k, v in p['attributes'].items()}, g.acc(p['indices']).reshape(-1, 3).astype(int)
def raster(uv, F, SZ, eps=.02):   # гурвалжин бүрийн доторх пиксел: мөр, багана, гурвалжин, жин
    q = uv[F] * SZ - .5; lo = np.floor(q.min(1)).astype(int); hi = np.ceil(q.max(1)).astype(int); w = hi[:, 0] - lo[:, 0] + 1; h = hi[:, 1] - lo[:, 1] + 1; n = w * h; ti = np.repeat(np.arange(len(F)), n); k = np.arange(n.sum()) - np.repeat(np.cumsum(n) - n, n); x = lo[ti, 0] + k % w[ti]; y = lo[ti, 1] + k // w[ti]
    a, b, c = q[:, 0], q[:, 1], q[:, 2]; d = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0]); d = np.where(np.abs(d) < 1e-9, 1e-9, d); px = x - a[ti, 0]; py = y - a[ti, 1]; l1 = (px * (c - a)[ti, 1] - py * (c - a)[ti, 0]) / d[ti]; l2 = (py * (b - a)[ti, 0] - px * (b - a)[ti, 1]) / d[ti]
    ok = (l1 > -eps) & (l2 > -eps) & (l1 + l2 < 1 + eps) & (x >= 0) & (y >= 0) & (x < SZ) & (y < SZ); return y[ok], x[ok], ti[ok], np.c_[1 - l1 - l2, l1, l2][ok].astype('f4')
def unwrap(V, F):
    """bpy-гийн smart project: арлууд; буцаах нь [(цэгийн дугаар, uv метрээр, гурвалжин)]"""
    me = bpy.data.meshes.new('h'); me.from_pydata(V.tolist(), [], F.tolist()); o = bpy.data.objects.new('h', me); bpy.context.scene.collection.objects.link(o); [x.select_set(False) for x in bpy.context.scene.objects]; o.select_set(True); bpy.context.view_layer.objects.active = o
    bpy.ops.object.mode_set(mode='EDIT'); bpy.ops.mesh.select_all(action='SELECT'); bpy.ops.uv.smart_project(angle_limit=1.5, island_margin=.01); bpy.ops.object.mode_set(mode='OBJECT'); assert len(me.polygons) == len(F)
    U = A([x.uv[:] for x in me.uv_layers.active.data]).reshape(-1, 3, 2); T = A([x.vertices[:] for x in me.polygons]); bpy.data.objects.remove(o)
    key = np.unique(np.c_[T.ravel(), (U.reshape(-1, 2) * 1e5).round()], axis=0, return_inverse=True)[1].ravel().reshape(-1, 3); n = key.max() + 1; vi = np.zeros(n, int); vi[key] = T; uv = np.zeros((n, 2)); uv[key] = U; lab = np.arange(n)
    while True:
        l = lab.copy(); m = l[key].min(1); [np.minimum.at(l, key[:, i], m) for i in range(3)]; l = l[l]
        if (l == lab).all(): break
        lab = l
    out = []
    for k in np.unique(lab[key[:, 0]]):
        f = key[lab[key[:, 0]] == k]; us, f = np.unique(f, return_inverse=True); f = f.reshape(-1, 3); a3 = np.linalg.norm(np.cross(V[vi[us]][f[:, 1]] - V[vi[us]][f[:, 0]], V[vi[us]][f[:, 2]] - V[vi[us]][f[:, 0]]), axis=1).sum(); q = uv[us]; e, g = q[f[:, 1]] - q[f[:, 0]], q[f[:, 2]] - q[f[:, 0]]; q = (q - q.min(0)) * np.sqrt(a3 / max(np.abs(e[:, 0] * g[:, 1] - e[:, 1] * g[:, 0]).sum(), 1e-12))
        if np.ptp(q[:, 0]) > np.ptp(q[:, 1]): q = np.c_[q[:, 1].max() - q[:, 1], q[:, 0]]
        out.append((vi[us], q, f))
    return out
def main(who, old=None):
    g = Glb(G + 'd3/' + who + '.glb'); pc = Glb(P_ + 'd3/' + who + '.glb'); tx = {k: np.asarray(Image.open(P_ + 'pc/tex/%s_%s.webp' % (who, k)).convert('RGB')).astype('f4') / 255 for k in 'ano'}; SZ = tx['a'].shape[0]; names = [x['name'] for x in pc.j['nodes'] if 'mesh' in x]
    busy = np.zeros((SZ, SZ), bool); area = []
    for n in names:   # гараас бусад хэсгийн эзэлсэн зай
        if n.endswith('_l') or n in HANDS: continue
        at, F = part(pc, n); uv = at.get('TEXCOORD_1', at['TEXCOORD_0']); y, x, _, _ = raster(uv, F, SZ); busy[y, x] = True; V = at['POSITION']; a3 = np.linalg.norm(np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]), axis=1).sum(); e, h = uv[F[:, 1]] - uv[F[:, 0]], uv[F[:, 2]] - uv[F[:, 0]]; area.append((a3, np.abs(e[:, 0] * h[:, 1] - e[:, 1] * h[:, 0]).sum() * SZ ** 2))
    den = np.sqrt(sum(q[1] for q in area) / sum(q[0] for q in area)); busy = ND.binary_dilation(busy, iterations=3); say(who, 'нягт пиксел/м', den, 'сул', 1 - busy.mean())
    # хэлбэр бүрийн арлууд; ижил торыг (Хонгорын handL0 = handL1) нэг удаа
    forms = {}; same = {}
    for f in range(3):
        at, F = part(g, 'handL%d' % f)
        if len(F) < 9: same[f] = None; continue
        k = at['POSITION'].tobytes(); q = next((i for i, z in forms.items() if z[0]['POSITION'].tobytes() == k), None); same[f] = f if q is None else q
        if q is None: forms[f] = (at, F, unwrap(at['POSITION'].astype(float), F))
    for k_ in (1.45, 1.25, 1.1, 1., .9, .8, .7, .6):   # хамгийн нягтаар нь багтаана
        bz = busy.copy(); put = {}; L = sorted([(f, i) for f in forms for i in range(len(forms[f][2]))], key=lambda z: -np.ptp(forms[z[0]][2][z[1]][1], axis=0).prod())
        for f, i in L:
            uv = forms[f][2][i][1] * den * k_; w, h = np.ceil(uv.max(0)).astype(int) + 7; m = np.zeros((h, w), bool); o = np.zeros_like(m); s_ = max(h, w); y, x, _, _ = raster((uv + 3.5) / s_, forms[f][2][i][2], s_, .25); m[np.minimum(y, h - 1), np.minimum(x, w - 1)] = True; m = ND.binary_dilation(m, iterations=3)
            b4 = lambda z: z[:z.shape[0] // 4 * 4, :z.shape[1] // 4 * 4].reshape(z.shape[0] // 4, 4, -1, 4).any((1, 3)); m4 = b4(np.pad(m, ((0, -h % 4), (0, -w % 4)))); z4 = b4(bz); S4 = len(z4); q = (S4 + m4.shape[0], S4 + m4.shape[1])   # 4 пикселийн тороор хайна: хурдан
            hit = np.fft.irfft2(np.fft.rfft2(z4.astype('f4'), q) * np.conj(np.fft.rfft2(m4.astype('f4'), q)), q)[:S4 - m4.shape[0], :S4 - m4.shape[1]] < .5; c = np.argwhere(hit) * 4
            if not len(c): break
            y0, x0 = c[0]; bz[y0:y0 + h, x0:x0 + w] |= m; put[f, i] = (uv + 3.5 + A([x0, y0])) / SZ
        if len(put) == len(L): break
    assert len(put) == len(L), 'зай хүрсэнгүй'; say('арал', len(L), 'нягт x', k_)
    # сүүдэр (AO): бие, ханцуйтай нь хамт цацраг, цэг бүрд
    def bvh(f): VV, FF, n0 = [], [], 0; B_ = [n for n in ('body', 'deel', 'stand') if any(x.get('name') == n for x in g.j['nodes'])] + ['handL%d' % f]; [(VV.append(z[0]['POSITION']), FF.append(z[1])) for z in (part(g, n) for n in B_)]; o = np.cumsum([0] + [len(v) for v in VV]); return BVHTree.FromPolygons(np.concatenate(VV).tolist(), np.concatenate([a + b for a, b in zip(FF, o)]).tolist())
    K = 48; i = np.arange(K); u = (i + .5) / K; ph = i * 2.399963; sr = np.sqrt(u); D = np.c_[sr * np.cos(ph), sr * np.sin(ph), np.sqrt(1 - u)]
    alb, hgt, rgh, ao = np.zeros((SZ, SZ, 3), 'f4'), np.zeros((SZ, SZ), 'f4'), np.zeros((SZ, SZ), 'f4'), np.ones((SZ, SZ), 'f4'); got = np.zeros((SZ, SZ), bool); new = {}
    for f, (at, F0, isl) in forms.items():
        V0, N0 = at['POSITION'].astype(float), at['NORMAL'].astype(float); T = bvh(f); X_ = np.cross(np.where(np.abs(N0[:, :1]) > .8, A([[0, 1., 0]]), A([[1., 0, 0]])), N0); X_ /= np.linalg.norm(X_, axis=1, keepdims=True); Y_ = np.cross(N0, X_); oc = np.zeros(len(V0))
        for v in range(len(V0)):
            for d in D @ np.stack([X_[v], Y_[v], N0[v]]):
                t = T.ray_cast((V0[v] + N0[v] * .0025).tolist(), d.tolist(), FAR)[3]; oc[v] += 0 if t is None else (1 - (t / FAR) ** 1.5 * .8) * .75
        vi = np.concatenate([z[0] for z in isl]); uv = np.concatenate([put[f, i] for i in range(len(isl))]); o = np.cumsum([0] + [len(z[0]) for z in isl]); F = np.concatenate([z[2] + b for z, b in zip(isl, o)]); new[f] = (vi, uv, F)
        y, x, ti, l = raster(uv, F, SZ); bar = lambda Z: (Z[vi][F[ti]] * l.reshape(l.shape + (1,) * (Z.ndim - 1))).sum(1); P = bar(V0).astype('f4'); c = np.clip(bar(at['COLOR_0'][:, :3].astype(float)), 0, 1)
        c *= (1 + (fbm(P * A([9, 5, 9], 'f4'), 3) - .5) * .22)[:, None]; alb[y, x] = np.clip(c, 0, 1) * A([.81, .77, .78]); hgt[y, x] = (fbm(P * 210, 2) - .5) * .0011; rgh[y, x] = .56 + (fbm(P * 25, 2) - .5) * .16; ao[y, x] = 1 - bar(oc) / K; got[y, x] = True
    d_, ii = ND.distance_transform_edt(~got, return_indices=True); near = d_ <= 3.5; fl = lambda z: z[tuple(ii)]; alb, hgt, rgh, ao = map(fl, (alb, hgt, rgh, ao)); s = 1 / (den * k_)
    lum = alb.mean(2); hgt = ND.gaussian_filter(hgt, .7) + (ND.gaussian_filter(lum, 1.2) - ND.gaussian_filter(lum, 6)) * .0035; ed = ND.binary_erosion(got, iterations=2); gx, gy = ND.sobel(hgt, 1) / 8 / s * ed, ND.sobel(hgt, 0) / 8 / s * ed; lim = 1.1 / np.maximum(np.hypot(gx, gy), 1.1); n = np.dstack([-gx * lim, gy * lim, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True); alb = alb * (.62 + .38 * sm(ao, .15, .85))[..., None]
    for k, z, ql in (('a', alb, 94), ('n', n * .5 + .5, 95), ('o', np.dstack([ao, np.clip(rgh, .12, 1), 0 * ao]), 94)): tx[k][near] = z[near]; Image.fromarray((np.clip(tx[k], 0, 1) * 255 + .5).astype('u1')).save(P_ + 'pc/tex/%s_%s.webp' % (who, k), quality=ql, method=6)
    # glb: гар шинэ, бусад хэсэг хуучнаараа (зөөгдсөн цэгийг old-той тулгаж зөөнө)
    mv = {}
    if old:
        with tempfile.NamedTemporaryFile(suffix='.glb') as t: t.write(subprocess.run(['git', 'show', old + ':game/d3/%s.glb' % who], cwd=H, capture_output=True, check=True).stdout); t.flush(); g0 = Glb(t.name)
        for m in names:
            if m in HANDS or m.endswith('_l'): continue
            a, b = part(g0, m), part(g, m)
            if a[0]['POSITION'].shape == b[0]['POSITION'].shape and len(a[1]) > 9 and np.abs(a[0]['POSITION'] - b[0]['POSITION']).max() > 1e-6: mv[m] = (np.c_[a[0]['POSITION'], a[0]['NORMAL'] * .01], b[0]['POSITION'], b[0]['NORMAL'])
    O_ = Out(); J = json.loads(json.dumps(pc.j)); J['accessors'] = O_.a; J['bufferViews'] = O_.v; nj = len(J['skins'][0]['joints']); J['skins'][0]['inverseBindMatrices'] = O_.add(pc.acc(pc.j['skins'][0]['inverseBindMatrices']).astype('<f4'), 'MAT4'); TY = dict(POSITION='VEC3', NORMAL='VEC3', COLOR_0='VEC4', TEXCOORD_0='VEC2', TEXCOORD_1='VEC2', JOINTS_0='VEC4', WEIGHTS_0='VEC4')
    for nd in J['nodes'][nj:]:
        m = nd['name']; pr = J['meshes'][nd['mesh']]['primitives'][0]; at, F = part(pc, m); at = {k: v.copy() for k, v in at.items()}
        if m in HANDS or len(F) < 2 and not m.endswith('_l'):
            f = same[int(m[-1])] if m in HANDS else None; src = part(g, m)
            if f is None: vi, F = np.arange(3), src[1][:1]; vi, F = F[0], A([[0, 1, 2]]); uv = np.zeros((3, 2))
            else: vi, uv, F = new[f]; F = F if m[4] == 'L' else F[:, ::-1]
            assert m not in HANDS or m[4] == 'L' or np.allclose(src[0]['POSITION'] * A([-1, 1, 1]), part(g, m.replace('R', 'L'))[0]['POSITION'], atol=1e-6) or f is None
            at = dict(POSITION=src[0]['POSITION'][vi], NORMAL=src[0]['NORMAL'][vi], TEXCOORD_0=uv.astype('f4'), JOINTS_0=src[0]['JOINTS_0'][vi], WEIGHTS_0=src[0]['WEIGHTS_0'][vi])
        elif m in mv: q, p1, n1 = mv[m]; d, i = cKDTree(q).query(np.c_[at['POSITION'], at['NORMAL'] * .01]); assert d.max() < 1e-4, (m, d.max()); c = np.linalg.norm(at['POSITION'] - p1[i], axis=1); at['POSITION'] = p1[i]; at['NORMAL'] = n1[i]; say('  зөөсөн', m, (c > 1e-6).sum(), float(c.max()))
        pr['attributes'] = {k: O_.add(v.astype('u1' if k == 'JOINTS_0' else '<f4'), TY[k], 34962) for k, v in at.items()}; pr['indices'] = O_.add(F.astype('<u4').reshape(-1, 1), 'SCALAR', 34963)
    O_.b += b'\0' * (-len(O_.b) % 4); J['buffers'] = [dict(byteLength=len(O_.b))]; s = json.dumps(J, separators=(',', ':')).encode(); s += b' ' * (-len(s) % 4); f = P_ + 'd3/' + who + '.glb'; open(f, 'wb').write(struct.pack('<4sIIII', b'glTF', 2, 28 + len(s) + len(O_.b), len(s), 0x4E4F534A) + s + struct.pack('<II', len(O_.b), 0x004E4942) + bytes(O_.b)); say('бэлэн', f, os.path.getsize(f))
if __name__ == '__main__':
    a = sys.argv[1:]; old = next((x[4:] for x in a if x.startswith('old=')), None); [main(w, old) for w in a if '=' not in w]
