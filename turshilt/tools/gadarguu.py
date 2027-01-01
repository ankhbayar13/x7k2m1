"""Бэлэн дүрийн хуулбарт жинхэнэ гадаргуу (өнгө, normal, roughness, metal) бэлдэнэ. Эх загвар ../game-д огт өөрчлөгдөхгүй.
python3 gadarguu.py jangar|tseej|boss   (pip install numpy scipy pillow xatlas embreex trimesh)
Гаралт: <нэр>.glb (шинэ UV), <нэр>_a.png өнгө, <нэр>_n.png normal, <нэр>_o.png (R: AO, G: roughness, B: metal). AO-г энд цацрагаар тооцож зурагт шингээнэ."""
import json, struct, sys, os, time
import numpy as np
try: import xatlas
except ImportError: xatlas = None   # зөвхөн main()-д хэрэгтэй
from scipy import ndimage as ND
from PIL import Image
H = os.path.dirname(os.path.abspath(__file__)); G = H + '/../../game/'; O = H + '/../'
A = np.array; T0 = time.time()
def say(*a): print('%5.1f' % (time.time() - T0), *a, flush=True)
def sm(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
RN = np.random.RandomState(5).rand(64, 64, 64).astype('f4')
def noise(p):   # 3D шуугиан, 0..1
    return ND.map_coordinates(RN, (p.T % 64), order=1, mode='grid-wrap', prefilter=False)
def fbm(p, n=4): return sum(noise(p * 2 ** i + i * 7.3) * .5 ** i for i in range(n)) / sum(.5 ** i for i in range(n))

# ---------------- glb унших, бичих
KIND = {5126: '<f4', 5125: '<u4', 5123: '<u2', 5121: 'u1'}; WID = {'SCALAR': 1, 'VEC2': 2, 'VEC3': 3, 'VEC4': 4, 'MAT4': 16}
class Glb:
    def __init__(s, f):
        b = open(f, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]; s.j = json.loads(b[20:20 + n]); s.b = b[28 + n:]
    def acc(s, i):
        a = s.j['accessors'][i]; v = s.j['bufferViews'][a['bufferView']]; o = v.get('byteOffset', 0) + a.get('byteOffset', 0); w = WID[a['type']]; t = np.dtype(KIND[a['componentType']]); st = v.get('byteStride', t.itemsize * w)
        q = np.lib.stride_tricks.as_strided(np.frombuffer(s.b, 'u1', offset=o)[:], (a['count'], t.itemsize * w), (st, 1)) if st != t.itemsize * w else np.frombuffer(s.b, 'u1', a['count'] * st, o).reshape(a['count'], st)
        return np.frombuffer(q.tobytes(), t).reshape(a['count'], w)
class Out:
    def __init__(s): s.b = bytearray(); s.v = []; s.a = []
    def add(s, x, ty, tgt=None, norm=False):
        x = np.ascontiguousarray(x); ct = {'f4': 5126, 'u4': 5125, 'u2': 5123, 'u1': 5121}[x.dtype.str[1:]]
        while len(s.b) % 4: s.b.append(0)
        v = dict(buffer=0, byteOffset=len(s.b), byteLength=x.nbytes); v.update(dict(target=tgt) if tgt else {}); s.v.append(v); s.b += x.tobytes()
        a = dict(bufferView=len(s.v) - 1, componentType=ct, count=len(x), type=ty); a.update(dict(normalized=True) if norm else {})
        if ty == 'VEC3': a.update(min=[float(q) for q in x.min(0)], max=[float(q) for q in x.max(0)])
        s.a.append(a); return len(s.a) - 1

# ---------------- материал: (өнгө 0..1 sRGB, байрлал, жин) -> төрөл бүрийн маск
SKIN, CLOTH, GOLD, LEATHER, HAIR, FUR, STEEL, WOOD = range(8)
#          rough metal  нэхээс  нугалаа  ширэг  ширхэг
LOOKS = {SKIN: (.56, 0, 0, 0, .25, 0), CLOTH: (.70, 0, 1, 1, 0, 0), GOLD: (.36, .85, .25, .1, .15, 0), LEATHER: (.58, 0, 0, .25, 1, 0), HAIR: (.46, 0, 0, 0, 0, 1), FUR: (.88, 0, 0, 0, 0, 1.15), STEEL: (.26, .95, 0, 0, .12, 0), WOOD: (.66, 0, 0, 0, .3, .5)}
def kinds(c, P, skin, head, furb, who, part):
    r, g, b = c.T; mx = c.max(1); mn = c.min(1); sat = (mx - mn) / (mx + 1e-4); k = np.full(len(c), CLOTH)
    brown = (r > g) & (g > b * .9) & (mx < .62) & (sat > .18); gold = (r > .58) & (g > r * .50) & (g < r * .92) & (b < r * .55); k[brown] = LEATHER; k[gold] = GOLD
    if who == 'boss':
        k[:] = SKIN; k[brown & (sat > .30)] = LEATHER; k[gold] = GOLD; k[(r > .5) & (g < .40) & (b < .36)] = CLOTH
        k[(mx > .52) & (r - b > .045) & (sat < .40) & (r - g > .015) & (g - b > .02)] = FUR
        for n in ('mane', 'beard'):
            if part.startswith(n): k[~gold] = HAIR
        if part.startswith('club'): k[:] = STEEL; k[(r - b) > .06] = WOOD
        if part.startswith('head'): k[(sat < .12) & (mx > .66)] = HAIR
        if part.startswith('cape'): k[~gold] = FUR
        return k
    k[(sat < .17) & (mx > .42)] = STEEL if part in ('sword', 'hilt') and who == 'jangar' else FUR
    if who == 'jangar': k[furb & (sat < .3)] = FUR
    if who == 'tseej': k[(sat < .3) & (mx > .35)] = HAIR if part != 'sword' else GOLD; k[(part == 'sword') & brown] = WOOD
    k[head & (skin < .5) & ~gold & (r < .8)] = HAIR
    if part.startswith('hand') or part == 'face': k[(skin > .3)] = SKIN
    k[skin > .5] = SKIN; return k

def main(who):
    SZ = 2048; boss = who == 'boss'; g = Glb(G + ('env/' if boss else 'd3/') + who + '.glb'); J = g.j; parts = []
    drop = {'jangar': ['har'], 'tseej': ['sit', 'hilt', 'bowl', 'handL0', 'handR0'], 'boss': []}[who]
    for ni, nd in enumerate(J['nodes']):
        if 'mesh' not in nd or nd['name'].endswith('_l') or nd['name'] in drop: continue
        p = J['meshes'][nd['mesh']]['primitives'][0]; at = {k: g.acc(v) for k, v in p['attributes'].items()}; parts.append(dict(name=nd['name'], node=ni, F=g.acc(p['indices']).reshape(-1, 3).astype('u4'), off=A(nd.get('translation', [0, 0, 0]), 'f4'), **at))
    names = [n.get('name') for n in J['nodes']]; jo = [names[i] for i in J['skins'][0]['joints']] if not boss else []
    atl = np.asarray(Image.open(G + 'd3/atlas.png').convert('RGB'), 'f4') / 255
    X = xatlas.Atlas()
    for p in parts: X.add_mesh(p['POSITION'], p['F'], p['NORMAL'])
    co = xatlas.ChartOptions(); co.max_iterations = 1; co.normal_deviation_weight = 1.2; po = xatlas.PackOptions(); po.resolution = SZ; po.padding = 5; po.bilinear = True; po.create_image = False
    X.generate(co, po); W_, H_ = X.width, X.height; say(who, 'xatlas', W_, H_, 'charts', X.chart_count, 'atlas', X.atlas_count, 'util', X.utilization)
    alb = np.zeros((SZ, SZ, 3), 'f4'); hgt = np.zeros((SZ, SZ), 'f4'); rgh = np.full((SZ, SZ), .7, 'f4'); met = np.zeros((SZ, SZ), 'f4'); ao = np.ones((SZ, SZ), 'f4'); got = np.zeros((SZ, SZ), bool); scl = []; tris = []; jobs = []
    for i, p in enumerate(parts):
        vm, F, uv = X[i]; p['vm'] = vm; p['F2'] = F; uv = uv.astype('f4'); s = max(W_, H_); uv = uv * A([W_, H_], 'f4') / s; p['uv'] = uv; V = p['POSITION'][vm] + p['off']; N = p['NORMAL'][vm]
        if not p['name'] in ('handL2', 'handR2', 'handL1', 'sword') or who != 'jangar': tris.append((V, F))
        q = uv[F] * SZ - .5; lo = np.floor(q.min(1)).astype(int); hi = np.ceil(q.max(1)).astype(int); w = hi[:, 0] - lo[:, 0] + 1; h = hi[:, 1] - lo[:, 1] + 1; n = w * h; ti = np.repeat(np.arange(len(F)), n); k = np.arange(n.sum()) - np.repeat(np.cumsum(n) - n, n)
        x = lo[ti, 0] + k % w[ti]; y = lo[ti, 1] + k // w[ti]; a, b, c = q[:, 0], q[:, 1], q[:, 2]; d = (b[:, 0] - a[:, 0]) * (c[:, 1] - a[:, 1]) - (b[:, 1] - a[:, 1]) * (c[:, 0] - a[:, 0]); d = np.where(np.abs(d) < 1e-9, 1e-9, d)
        px = x - a[ti, 0]; py = y - a[ti, 1]; l1 = (px * (c - a)[ti, 1] - py * (c - a)[ti, 0]) / d[ti]; l2 = (py * (b - a)[ti, 0] - px * (b - a)[ti, 1]) / d[ti]; ok = (l1 > -.02) & (l2 > -.02) & (l1 + l2 < 1.02) & (x >= 0) & (y >= 0) & (x < SZ) & (y < SZ)
        ti, x, y, l1, l2 = ti[ok], x[ok], y[ok], l1[ok], l2[ok]; L = np.c_[1 - l1 - l2, l1, l2].astype('f4'); bar = lambda Z: (Z[F[ti]] * L[..., None]).sum(1)
        P = bar(V); Nn = bar(N); Nn /= np.linalg.norm(Nn, axis=1, keepdims=True) + 1e-9; C = bar(p['COLOR_0'][vm]); e1 = np.linalg.norm(V[F[:, 1]] - V[F[:, 0]], axis=1); u1 = np.linalg.norm(q[:, 1] - q[:, 0], axis=1); scl.append(np.c_[e1, u1])
        if boss: c0 = np.clip(C[:, :3], 0, 1) ** 1.22; skin = np.zeros(len(P)); head = furb = np.zeros(len(P), bool)
        else:
            t = np.clip(bar(p['TEXCOORD_0'][vm]), 0, 1) * 1024 - .5; tx = np.stack([ND.map_coordinates(atl[..., j], [t[:, 1], t[:, 0]], order=1, mode='nearest') for j in range(3)], 1); c0 = np.clip(tx * C[:, :3], 0, 1); u2 = p['TEXCOORD_1'][vm][:, 1]; skin = bar((u2 - 2 * np.floor(u2 / 2 + .01))[:, None])[:, 0]
            top = A([jo[z] for z in p['JOINTS_0'][vm][np.arange(len(vm)), p['WEIGHTS_0'][vm].argmax(1)]]); f0 = F[ti, 0]; head = np.isin(top, ['head', 'tail1', 'tail2', 'tail3', 'brL1', 'brL2', 'brR1', 'brR2'])[f0]; furb = np.isin(top, ['fur', 'capL', 'capR', 'capB'])[f0]
        M = kinds(c0, P, skin, head, furb, who, p['name']); lk = A([LOOKS[z] for z in range(8)], 'f4')[M]; Q = P * (.60 if boss else 1.0)   # нарийн хээний хэмжээ (мангас том тул хээ нь том)
        uvm = np.c_[x, y].astype('f4')
        # өндөр (метр): нэхээс, нугалаа, ширний үрчлээ, үс үслэгийн ширхэг, алтан хээ товойно
        wv = (np.sin(uvm[:, 0] * 1.10) * np.sin(uvm[:, 1] * 1.10)) * .00016; fold = (fbm(Q * A([22, 6, 22], 'f4'), 3) - .5) * .011; lth = -np.abs(fbm(Q * 120, 3) - .5) * .0042 + (fbm(Q * 30, 2) - .5) * .005
        st = (noise(Q * A([330, 26, 60], 'f4')) * .6 + noise(Q * A([150, 14, 150], 'f4')) - .8) * .0042; pore = (fbm(Q * 210, 2) - .5) * .0011 + (fbm(Q * 14, 2) - .5) * .004 * boss
        ht = wv * lk[:, 2] + fold * lk[:, 3] + lth * lk[:, 4] * (M != SKIN) + pore * (M == SKIN) + st * lk[:, 5] + (M == GOLD) * .0022
        if boss: ht *= 2.6
        r = lk[:, 0] + (fbm(Q * 45, 3) - .5) * .30 * (M != SKIN) + (fbm(Q * 25, 2) - .5) * .16 * (M == SKIN) - .06 * (M == HAIR) * noise(Q * A([330, 26, 60], 'f4'))
        # өнгөний жижиг ялгаа: хавтгай будаг биш, бодит даавуу шиг
        v = 1 + (fbm(Q * A([9, 5, 9], 'f4'), 3) - .5) * .22 + (lk[:, 5] > 0) * (noise(Q * A([330, 26, 60], 'f4')) - .5) * .30 + (M == LEATHER) * (fbm(Q * 60, 3) - .5) * .5; c1 = np.clip(c0 * v[:, None], 0, 1)
        if not boss: c1 = np.where((M == SKIN)[:, None], c1 * A([.81, .77, .78]), c1)   # face-ийн шэйдэртэй адил
        if boss: c1 = np.where((M == SKIN)[:, None], c1 * (A([.99, .95, .93]) + (fbm(Q * 5, 3) - .5)[:, None] * A([.10, .26, .30])), c1)
        for a_, b_ in ((alb, c1), (hgt, ht), (rgh, r), (met, lk[:, 1])): a_[y, x] = b_
        got[y, x] = True; jobs.append((y, x, P, Nn)); p['_kinds'] = np.bincount(M, minlength=8)
        say('  ', p['name'], len(F), 'kinds', p['_kinds'])
    # AO: 1/2 нягтралаар, косинус жинтэй 48 цацраг
    import trimesh; from trimesh.ray.ray_pyembree import RayMeshIntersector
    n0 = 0; VV, FF = [], []
    for V, F in tris: VV.append(V); FF.append(F + n0); n0 += len(V)
    ry = RayMeshIntersector(trimesh.Trimesh(np.concatenate(VV), np.concatenate(FF), process=False)); K = 48; i = np.arange(K); u = (i + .5) / K; ph = i * 2.399963; sr = np.sqrt(u); D = np.c_[sr * np.cos(ph), sr * np.sin(ph), np.sqrt(1 - u)]
    acc = np.zeros((SZ // 2, SZ // 2), 'f4'); cnt = np.zeros_like(acc)
    for y, x, P, N in jobs:
        s = (y % 2 == 0) & (x % 2 == 0); y, x, P, N = y[s], x[s], P[s], N[s]; hsh = (x * 73 ^ y * 151) % 97 / 97 * 6.283; r_ = np.where(np.abs(N[:, :1]) > .8, A([[0, 1, 0]]), A([[1, 0, 0]])); X_ = np.cross(r_, N); X_ /= np.linalg.norm(X_, axis=1, keepdims=True); Y_ = np.cross(N, X_); occ = np.zeros(len(P)); far = .30
        for d in D:
            ca, sa = np.cos(hsh), np.sin(hsh); dx = d[0] * ca - d[1] * sa; dy = d[0] * sa + d[1] * ca; dr = X_ * dx[:, None] + Y_ * dy[:, None] + N * d[2]
            t = np.asarray(ry._scene.run((P + N * .0025).astype('f4'), dr.astype('f4'), query='DISTANCE')); occ += np.where(t < far, 1 - (t / far) ** 1.5 * .8, 0)
        acc[y // 2, x // 2] = 1 - occ / K; cnt[y // 2, x // 2] = 1
    b = ND.gaussian_filter(acc * cnt, .8) / np.maximum(ND.gaussian_filter(cnt, .8), 1e-3); ii = ND.distance_transform_edt(cnt < .5, return_distances=False, return_indices=True); b = np.where(cnt > .5, b, b[tuple(ii)]); ao = ND.zoom(b, 2, order=1)[:SZ, :SZ]; say('AO', float(ao[got].mean()))
    ii = ND.distance_transform_edt(~got, return_distances=False, return_indices=True); fill = lambda z: z[tuple(ii)]
    alb, hgt, rgh, met, ao = map(fill, (alb, hgt, rgh, met, ao)); sc = np.concatenate(scl); s = np.median((sc[:, 0] / np.maximum(sc[:, 1], 1e-6))[sc[:, 1] > 1]) * (1.3 if boss else 1.0); say('texel м', s)
    lum = alb.mean(2); hgt = ND.gaussian_filter(hgt, .7) + (ND.gaussian_filter(lum, 1.2) - ND.gaussian_filter(lum, 6)) * .0035   # зурсан зураас, хээ өөрөө бага зэрэг товойно
    gx = ND.sobel(hgt, 1) / 8 / s; gy = ND.sobel(hgt, 0) / 8 / s; edge = ND.binary_erosion(got, iterations=2); gx *= edge; gy *= edge; mg = np.sqrt(gx ** 2 + gy ** 2); lim = 1.1 / np.maximum(mg, 1.1); n = np.dstack([-gx * lim, gy * lim, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
    alb = alb * (.62 + .38 * sm(ao, .15, .85))[..., None]
    sv = lambda n_, z: Image.fromarray((np.clip(z, 0, 1) * 255 + .5).astype('u1')).save(O + 'env/%s_%s.png' % (who, n_)); sv('a', alb); sv('n', n * .5 + .5); sv('o', np.dstack([ao, np.clip(rgh, .12, 1), met]))
    # glb
    o = Out(); ms, nodes = [], []
    if not boss: nj = len(J['skins'][0]['joints']); nodes = [dict(n) for n in J['nodes'][:nj]]; ibm = o.add(g.acc(J['skins'][0]['inverseBindMatrices']).astype('<f4'), 'MAT4')
    top = [] if boss else [i for i in J['scenes'][0]['nodes'] if i < nj]
    for p in parts:
        vm = p['vm']; at = dict(POSITION=o.add(p['POSITION'][vm].astype('<f4'), 'VEC3', 34962), NORMAL=o.add(p['NORMAL'][vm].astype('<f4'), 'VEC3', 34962)); face = p['name'] == 'face'
        if face or boss: at['COLOR_0'] = o.add(p['COLOR_0'][vm].astype('<f4'), 'VEC4', 34962)
        if face: at['TEXCOORD_0'] = o.add(p['TEXCOORD_0'][vm].astype('<f4'), 'VEC2', 34962)
        at['TEXCOORD_1' if face else 'TEXCOORD_0'] = o.add(p['uv'].astype('<f4'), 'VEC2', 34962)
        if not boss: at['JOINTS_0'] = o.add(p['JOINTS_0'][vm], 'VEC4', 34962); at['WEIGHTS_0'] = o.add(p['WEIGHTS_0'][vm].astype('<f4'), 'VEC4', 34962)
        ms.append(dict(name=p['name'], primitives=[dict(attributes=at, indices=o.add(p['F2'].astype('<u4').reshape(-1, 1), 'SCALAR', 34963))])); nd = dict(name=p['name'], mesh=len(ms) - 1); nd.update(dict(translation=[float(q) for q in p['off']]) if boss else dict(skin=0)); nodes.append(nd); top.append(len(nodes) - 1)
    j = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=top)], nodes=nodes, meshes=ms, accessors=o.a, bufferViews=o.v, buffers=[dict(byteLength=len(o.b))])
    if not boss: j['skins'] = [dict(joints=list(range(nj)), inverseBindMatrices=ibm, skeleton=0)]
    s = json.dumps(j, separators=(',', ':')).encode(); s += b' ' * (-len(s) % 4); o.b += b'\0' * (-len(o.b) % 4); f = O + ('env/' if boss else 'd3/') + who + '.glb'
    open(f, 'wb').write(struct.pack('<4sIIII', b'glTF', 2, 28 + len(s) + len(o.b), len(s), 0x4E4F534A) + s + struct.pack('<II', len(o.b), 0x004E4942) + bytes(o.b)); say('бэлэн', f, os.path.getsize(f))
if __name__ == '__main__': main(sys.argv[1])
