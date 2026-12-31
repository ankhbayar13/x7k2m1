"""Талбай: газрын давтагдах зураг (өвс, шороо, хад: өнгө + normal), холилтын зураг, өндөр, чулуу, шинэс, юмсын байр. Бүгд тооцоолсон.
Гаралт env/: uvs_a|n, shoroo_a|n, had_a|n (.png), holilt.png (R шороо, G хад, B өвсний өнгө, A сүүдэр/AO), gazar.glb, had.glb, shines.glb + shines.png, uul.. үгүй, taiz.json"""
import os, json, struct, sys, time
import numpy as np
from scipy import ndimage as ND
from scipy.spatial import cKDTree
from PIL import Image, ImageDraw
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gadarguu import Out
O = os.path.dirname(os.path.abspath(__file__)) + '/../env/'; A = np.array; T0 = time.time(); HALF = 22.
def sm(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a + (b - a) * t
def pn(u, v, f, seed):   # давтагдах шуугиан: u, v 0..1
    L = np.random.RandomState(seed).rand(f, f).astype('f4'); return ND.map_coordinates(L, [(v * f) % f, (u * f) % f], order=3, mode='grid-wrap')
def pf(u, v, f, n, seed, g=.5): return sum(pn(u, v, f * 2 ** i, seed + i) * g ** i for i in range(n)) / sum(g ** i for i in range(n))
def save(n, z): Image.fromarray((np.clip(z, 0, 1) * 255 + .5).astype('u1')).save(O + n + '.png')
def normal(h, k): gx = ND.sobel(h, 1, mode='wrap') / 8 * k; gy = ND.sobel(h, 0, mode='wrap') / 8 * k; n = np.dstack([-gx, gy, np.ones_like(h)]); return n / np.linalg.norm(n, axis=2, keepdims=True) * .5 + .5
def cav(h, r): return np.clip(1 + (h - ND.gaussian_filter(h, r, mode='wrap')) * 2.2, .45, 1.25)[..., None]
N = 1024; U, V = np.meshgrid((np.arange(N) + .5) / N, (np.arange(N) + .5) / N)
def grass():
    rs = np.random.RandomState(1); big = 1536; im = Image.new('RGB', (big, big), (74, 66, 34)); hi = Image.new('L', (big, big), 20); d = ImageDraw.Draw(im); e = ImageDraw.Draw(hi); K = 30000; P = rs.rand(K, 2) * big; tone = pf(P[:, 0] / big, P[:, 1] / big, 5, 3, 3); C = A([(108, 98, 44), (142, 124, 56), (176, 146, 72), (120, 118, 54), (196, 166, 92)], float)
    for i in range(K):
        q = i / K; a = rs.rand() * 6.283; l = rs.uniform(22, 62); x, y = P[i]; bx, by = np.cos(a + .5 * rs.randn()) * l, np.sin(a) * l; c = C[min(4, int(rs.rand() * 3 + tone[i] * 3.2))] * (.42 + .62 * q) * rs.uniform(.85, 1.12); h = int(40 + 200 * q); w = 3 if rs.rand() < .6 else 4
        for ox in ((0,) if 70 < x < big - 70 else (0, big, -big)):
            for oy in ((0,) if 70 < y < big - 70 else (0, big, -big)): L = [(x + ox, y + oy), (x + ox + bx * .5, y + oy + by * .42), (x + ox + bx, y + oy + by)]; d.line(L, tuple(int(v) for v in np.clip(c, 0, 255)), w); e.line(L, h, w)
    a = np.asarray(im.resize((N, N), Image.LANCZOS), 'f4') / 255; h = np.asarray(hi.resize((N, N), Image.LANCZOS), 'f4') / 255; a = a * cav(h, 14) * (.88 + .24 * pf(U, V, 4, 3, 40))[..., None]; save('uvs_a', np.dstack([a, h])); save('uvs_n', normal(ND.gaussian_filter(h, 1., mode='wrap'), 7))
def cells(n, seed):
    p = np.random.RandomState(seed).rand(n, 2); q = np.concatenate([p + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)]); d, i = cKDTree(q).query(np.c_[U.ravel(), V.ravel()], k=2, workers=4); return d[:, 0].reshape(N, N), d[:, 1].reshape(N, N), (i[:, 0] % n).reshape(N, N)
def dirt():
    f = pf(U, V, 5, 6, 60, .6); h = f * .5; c = mix(A([108, 78, 50]) / 255, A([170, 130, 86]) / 255, sm(f, .30, .70)[..., None]); rs = np.random.RandomState(7)
    for n, r0, sd in ((420, .0125, 8), (2400, .0055, 9)):   # хайрга: дугуй биш, зах нь жигд бус
        d, _, k = cells(n, sd); d = d * (1 + .5 * (pf(U, V, 60, 2, sd + 50) - .5)); R = rs.uniform(.25, 1., n)[k] * r0 * (rs.rand(n) < .42)[k] * (.8 + .5 * pf(U, V, 40, 2, sd + 70)); t = np.clip(1 - d / np.maximum(R, 1e-5), 0, 1); b = np.minimum(np.sqrt(t), .72); g = rs.uniform(.5, 1.0, n)[k]; pc = np.stack([g * .60, g * .50, g * .41], -1); m = sm(t, 0., .12)[..., None]; c = c * (1 - .35 * (sm(1 - d / np.maximum(R * 1.35, 1e-5), 0, .3))[..., None] * (1 - m)); c = mix(c, pc, m * .9); h = np.where(t > 0, np.maximum(h, h + b * .20 * (r0 / .0125) ** .5), h)
    c = c * cav(h, 10); save('shoroo_a', np.dstack([c, np.clip(h, 0, 1)])); save('shoroo_n', normal(ND.gaussian_filter(h, .8, mode='wrap'), 11))
def rock():   # цавчигдсан тал: үе бүрийн хэсэг өөр өнцгөөр налуу
    w = (pf(U, V, 5, 4, 120, .6) - .5) * .16; h = np.zeros((N, N))
    for n, sd, k_, cr in ((16, 21, .34, .05), (75, 22, .34, .045), (320, 23, .22, .025)):
        rs = np.random.RandomState(sd); p = rs.rand(n, 2); q = np.concatenate([p + [i, j] for i in (-1, 0, 1) for j in (-1, 0, 1)]); uw = np.c_[(U + w).ravel(), (V + np.roll(w, 300, 1)).ravel()]; d, i = cKDTree(q).query(uw, k=2, workers=4); g = rs.randn(n, 2) * n ** .5 * .16; o = rs.rand(n); t = i[:, 0] % n; h += k_ * (((uw - q[i[:, 0]]) * g[t]).sum(1) + o[t] * .35).reshape(N, N); h -= cr * (1 - sm((d[:, 1] - d[:, 0]) * n ** .5, 0, .10)).reshape(N, N)
    h = ND.gaussian_filter(h, 2.2, mode='wrap'); h = (h - h.min()) / (h.max() - h.min()); r = 1 - np.abs(2 * pf(U + w * .5, V + w * .5, 6, 5, 130, .55) - 1); h = h * .50 + r * .24 + pf(U, V, 26, 4, 160) * .26
    c = mix(A([112, 101, 97]) / 255, A([164, 147, 128]) / 255, sm(h * .6 + pf(U, V, 5, 5, 170, .6) * .5, .32, .80)[..., None]); c = c * (.90 + .20 * pf(U, V, 60, 2, 172))[..., None]; li = sm(pf(U, V, 11, 5, 180, .65), .60, .68)[..., None]; c = mix(c, A([170, 144, 76]) / 255, li * .45); c = c * cav(h, 9); save('had_a', np.dstack([c, np.clip(h, 0, 1)])); save('had_n', normal(ND.gaussian_filter(h, .8, mode='wrap'), 15))
def cloud():
    n = 256; u, v = np.meshgrid((np.arange(n) + .5) / n, (np.arange(n) + .5) / n); h = pf(u, v, 34, 2, 400) * .7 + pf(u, v, 9, 2, 410) * .5; Image.fromarray((normal(h, 3.2) * 255 + .5).astype('u1')).save(O + 'arisnuh.png')   # арьсны нүх
    save('uul_suuder', np.dstack([sm(pf(U, V, 3, 4, 300, .45), .40, .62)] * 3)[::4, ::4])

# ---------------- тайзны байрлал: хойш нь -z. taiz.gd эндээс taiz.json уншина
NPC = A([2.1, -1.75]); JT = A([1.02, -1.6]); FOE = A([-6.6, -8.6]); START = A([-1.6, 3.6]); ARENA = (FOE + [.8, .8], 6.2)
PATH = [(-6, 23), (-3.6, 13), (-1.6, 5), (-.2, 1.2), (.7, -1.6), (-1.2, -4.6), (-5.2, -7.6), (-9.6, -14), (-13, -23)]
def curve(P, n=400): from scipy.interpolate import CubicSpline; P = A(P, float); t = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T))]; return CubicSpline(t, P)(np.linspace(0, t[-1], n))
def wn(x, y, f, seed): L = np.random.RandomState(seed).rand(64, 64); return ND.map_coordinates(L, [(y * f) % 64, (x * f) % 64], order=3, mode='grid-wrap')
def wf(x, y, f, n, seed): return sum(wn(x, y, f * 2.03 ** i, seed + i) * .5 ** i for i in range(n)) / sum(.5 ** i for i in range(n))
def height(x, z):
    r = np.hypot(x, z); da = np.hypot(x - ARENA[0][0], z - ARENA[0][1]); dn = np.hypot(x - 1.6, z + 1.7); flat = np.minimum(sm(da, 3.5, 8.5), sm(dn, 1.2, 4.)); h = (wf(x, z, .16, 3, 1) - .5) * .85 * flat + (wf(x, z, .7, 2, 4) - .5) * .06; return h + sm(r, 17, 34) * (wf(x, z, .05, 3, 8) - .30) * 1.5
def place():
    rs = np.random.RandomState(12); L = curve(PATH); T = cKDTree(L); rocks = []; keep = [(NPC, 1.6), (JT, 1.5), (START, 1.3), (ARENA[0], 5.4)]
    big = [(-3.4, -2.6, 1.05), (-4.3, -1.7, .62), (-2.9, -1.6, .34), (6.3, .9, .85), (7.1, 1.5, .42), (-4.9, 6.6, .8), (-4.2, 7.3, .36), (2.6, 6.2, .55), (-13.6, -9.0, 1.25), (-12.6, -10.4, .6), (11.2, -4.6, 1.1), (12.0, -3.4, .6), (-1.6, -14.8, .95), (13.5, 7., 1.3), (-11., 3.2, 1.2)]
    for x, z, s in big: rocks.append([x, z, s, rs.rand() * 6.28, int(rs.randint(4))])
    while len(rocks) < 74:
        x, z = rs.uniform(-19, 19, 2); s = .07 + .20 * rs.rand() ** 2.4
        if all(np.hypot(x - c[0], z - c[1]) > r for c, r in keep) and T.query([x, z])[0] > .55: rocks.append([x, z, s, rs.rand() * 6.28, int(rs.randint(4))])
    trees = [(-12.6, -3.2, 1.05), (-14.4, -5.0, .86), (-7.4, 1.6, .95), (10.4, -1.0, 1.0), (12.6, .8, .82), (-1.2, -14.2, 1.1), (-3.2, -16.0, .9), (12.2, -13.0, 1.1), (14.2, -9.4, .85), (-14.2, -13.4, 1.15), (-15, 5, 1.), (2.6, 12.4, 1.0), (-9.5, 11.5, 1.05)]
    return rocks, [[x, z, s, rs.rand() * 6.28, i % 2] for i, (x, z, s) in enumerate(trees)]
def mask(rocks, trees):
    n = 1024; x, z = np.meshgrid((np.arange(n) + .5) / n * 2 * HALF - HALF, (np.arange(n) + .5) / n * 2 * HALF - HALF); L = curve(PATH); d = cKDTree(L).query(np.c_[x.ravel(), z.ravel()], workers=4)[0].reshape(n, n); e = wf(x, z, 1.1, 4, 20) - .5
    p = 1 - sm(d + e * 1.3, .30, .95); da = np.hypot(x - ARENA[0][0], z - ARENA[0][1]); p = np.maximum(p, (1 - sm(da + e * 5.5, 2.0, 4.8)) * .92); dn = np.hypot(x - 1.55, z + 1.7); p = np.maximum(p, (1 - sm(dn + e * 2.2, .6, 1.7)) * .85); p = np.maximum(p, sm(wf(x, z, .5, 4, 33), .60, .70) * .55)
    g = sm(wf(x + e * 2.2, z - e * 2.2, .34, 4, 40), .66, .78) * .8; ao = np.ones_like(p)
    for X, Z, s, _, _ in rocks: r = np.hypot(x - X, z - Z) / s; ao *= mix(.42, 1., sm(r, .55, 1.5)); g = np.maximum(g, (1 - sm(r + e * 1.2, .9, 1.7)) * .8 * (s > .3)); p = np.maximum(p, (1 - sm(r + e, .9, 1.35)) * .7)
    for X, Z, s, _, _ in trees: r = np.hypot(x - X, z - Z) / s; ao *= mix(.55, 1., sm(r, .1, 1.3)); p = np.maximum(p, (1 - sm(r + e, .3, .9)) * .7)
    g *= sm(da, 3, 5); save('holilt', np.dstack([p, g, wf(x, z, .22, 4, 50), ao]))
def tri_normals(V, F): f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); n = np.zeros_like(V); [np.add.at(n, F[:, i], f) for i in range(3)]; return n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9)
def glb(f, M):   # M: {нэр: (V, N, UV, C, F)}
    o = Out(); ms, nd = [], []
    for n, (V, Nn, uv, C, F) in M.items():
        at = dict(POSITION=o.add(V.astype('<f4'), 'VEC3', 34962), NORMAL=o.add(Nn.astype('<f4'), 'VEC3', 34962), TEXCOORD_0=o.add(uv.astype('<f4'), 'VEC2', 34962)); at.update(dict(COLOR_0=o.add(C.astype('<f4'), 'VEC4', 34962)) if C is not None else {})
        ms.append(dict(name=n, primitives=[dict(attributes=at, indices=o.add(F.astype('<u4').reshape(-1, 1), 'SCALAR', 34963))])); nd.append(dict(name=n, mesh=len(ms) - 1)); print(' ', n, len(F))
    s = json.dumps(dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nd))))], nodes=nd, meshes=ms, accessors=o.a, bufferViews=o.v, buffers=[dict(byteLength=len(o.b))])).encode(); s += b' ' * (-len(s) % 4); o.b += b'\0' * (-len(o.b) % 4)
    open(O + f, 'wb').write(struct.pack('<4sIIII', b'glTF', 2, 28 + len(s) + len(o.b), len(s), 0x4E4F534A) + s + struct.pack('<II', len(o.b), 0x004E4942) + bytes(o.b))
def ground():
    k = 64; q = np.linspace(-HALF, HALF, k + 1); x, z = np.meshgrid(q, q); V = np.c_[x.ravel(), height(x, z).ravel(), z.ravel()]; i, j = np.meshgrid(np.arange(k), np.arange(k)); a = (j * (k + 1) + i).ravel(); F = np.r_[np.c_[a, a + k + 1, a + 1], np.c_[a + 1, a + k + 1, a + k + 2]][:, ::-1]
    # гадна тойрог: ойрын ирмэгтэй яг таарна
    side = np.concatenate([np.c_[q[:-1], np.full(k, -HALF)], np.c_[np.full(k, HALF), q[:-1]], np.c_[q[::-1][:-1], np.full(k, HALF)], np.c_[np.full(k, -HALF), q[::-1][:-1]]]); m = len(side); W = [side]; d = side / np.linalg.norm(side, axis=1, keepdims=True)
    for r in (26, 32, 40, 52, 70, 95): t = min(1, (r - 22) / 18); W.append(mix(side * r / HALF, d * r, t))
    W = A(W); V2 = np.c_[W[..., 0].ravel(), height(W[..., 0], W[..., 1]).ravel(), W[..., 1].ravel()]; b = np.concatenate([np.c_[s * m + np.arange(m), s * m + (np.arange(m) + 1) % m, (s + 1) * m + np.arange(m), (s + 1) * m + (np.arange(m) + 1) % m] for s in range(len(W) - 1)]); F2 = np.r_[b[:, [0, 1, 2]], b[:, [1, 3, 2]]]
    def nr(V, e=.15): hx = (height(V[:, 0] + e, V[:, 2]) - height(V[:, 0] - e, V[:, 2])) / 2 / e; hz = (height(V[:, 0], V[:, 2] + e) - height(V[:, 0], V[:, 2] - e)) / 2 / e; n = np.c_[-hx, np.ones_like(hx), -hz]; return n / np.linalg.norm(n, axis=1, keepdims=True)
    up = lambda V, F: np.where((np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])[:, 1] < 0)[:, None], F[:, ::-1], F); uv = lambda V: V[:, [0, 2]] / 2 / HALF + .5
    glb('gazar.glb', {'oir': (V, nr(V), uv(V), None, up(V, F)), 'hol': (V2, nr(V2), uv(V2), None, up(V2, F2))}); g = np.linspace(-HALF, HALF, 221); X, Z = np.meshgrid(g, g); height(X, Z).astype('<f4').tofile(O + 'undur.bin')
def rocks_():
    import trimesh; M = {}
    for v in range(4):
        rs = np.random.RandomState(30 + v); s = trimesh.creation.icosphere(subdivisions=3 if v < 2 else 2); V = A(s.vertices, float); F = A(s.faces)
        for _ in range(15): n = rs.randn(3); n /= np.linalg.norm(n); d = rs.uniform(.52, .86); o = np.maximum(V @ n - d, 0); V -= o[:, None] * n * .96
        V *= A([rs.uniform(.95, 1.25), rs.uniform(.62, .90), rs.uniform(.8, 1.05)]); r = V / np.linalg.norm(V, axis=1, keepdims=True); V += r * ((wf(V[:, 0] * 3 + 9, V[:, 1] * 3 + V[:, 2] * 4 + 9, .9, 3, v) - .5) * .16)[:, None]; V[:, 1] = np.maximum(V[:, 1], -.30) + .22; Nn = tri_normals(V, F); fn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); ax = np.abs(fn).argmax(1); key = F * 3 + ax[:, None]; u, inv = np.unique(key, return_inverse=True); vi = u // 3; k = u % 3; P = V[vi]; uv = np.where((k == 0)[:, None], P[:, [2, 1]], np.where((k == 1)[:, None], P[:, [0, 2]], P[:, [0, 1]])) * [.42, -.42] + rs.rand(2)
        C = np.ones((len(P), 4)); C[:, 0] = mix(.35, 1, sm(P[:, 1], -.06, .42)); C[:, 1] = sm(Nn[vi][:, 1], .55, .92); M['had%d' % v] = (P, Nn[vi], uv, C, inv.reshape(-1, 3))
    glb('had.glb', M)
def larch():
    n = 1024; rs = np.random.RandomState(3); im = Image.new('RGB', (n, n), (150, 112, 40)); al = Image.new('L', (n, n), 0); d = ImageDraw.Draw(im); e = ImageDraw.Draw(al)   # дээд тал: мөчир (0..1, 0..0.62), доор: холтос
    def ln(L, c, w): d.line(L, tuple(int(q) for q in np.clip(c, 0, 255)), w); e.line(L, 255, w)
    H = 634; mid = H / 2
    def tw(x0, y0, a, l, w, dep):
        L = [(x0, y0)]
        for i in range(8): a += rs.randn() * .06; L.append((L[-1][0] + np.cos(a) * l / 8, L[-1][1] + np.sin(a) * l / 8))
        ln(L, (92, 62, 38), w)
        if dep < 2:
            for i in range(1, 9):
                for s in ((-1, 1) if dep == 0 else (rs.choice([-1, 1]),)): tw(*L[i - 0 if i < 9 else 8], a + s * rs.uniform(.55, 1.0), l * (.40 if dep == 0 else .42) * (1.15 - i / 11) * rs.uniform(.8, 1.2), max(2, w // 2), dep + 1)
        for x, y in L[1:]:
            for _ in range(2 if dep < 2 else 3):
                b = rs.rand() * 6.283; q = rs.rand(); c = mix(A([148, 104, 30]), A([240, 190, 84]), q) * rs.uniform(.8, 1.05)
                for k in range(11): f = b + k * .571; r = rs.uniform(12, 25); ln([(x, y), (x + np.cos(f) * r, y + np.sin(f) * r)], c * rs.uniform(.85, 1.1), 3)
    tw(8, mid, 0., 860, 10, 0); a = np.asarray(im, 'f4') / 255; m = np.asarray(al, 'f4') / 255; ii = ND.distance_transform_edt(m < .5, return_distances=False, return_indices=True); a = a[tuple(ii)]
    u, v = np.meshgrid(np.arange(n) / n, np.arange(n - 640) / n); b = 1 - np.abs(2 * pf(u * 1., v * .25, 14, 4, 200) - 1); a[640:] = mix(A([60, 42, 34]) / 255, A([142, 104, 78]) / 255, (sm(b, .35, .9) * (.7 + .6 * pf(u, v, 6, 3, 210)))[..., None]); m = m.copy(); m[640:] = 1; save('shines', np.dstack([a, m])); M = {}
    for t in range(2):
        rs = np.random.RandomState(60 + t); HH = 4.7; Vs, Ns, Us, Cs, Fs = [], [], [], [], []; c = 0; bend = lambda y: A([np.sin(y * .7 + t) * .05, 0, np.cos(y * .6) * .05]); ys = np.linspace(-.1, HH, 7); k = 7
        for i, y in enumerate(ys):
            r = .115 * (1 - y / HH) ** .85 + .012 + .05 * np.exp(-max(y, 0) * 7)
            for j in range(k + 1): a_ = j / k * 2 * np.pi; o = A([np.cos(a_), .1, np.sin(a_)]); Vs.append(o * [r, 0, r] + [0, y, 0] + bend(y)); Ns.append(o); Us.append([j / k * .5, .66 + (y * .22) % .3]); Cs.append([1, 0, 0, .75])
        Us = [[u_[0], .65 + .33 * (i_ // (k + 1)) / 6] for i_, u_ in enumerate(Us)]
        for i in range(6):
            for j in range(k): q = i * (k + 1) + j; Fs += [[q, q + k + 1, q + 1], [q + 1, q + k + 1, q + k + 2]]
        lv = 19
        for i in range(lv):
            f = i / (lv - 1); y = .85 + (HH - .95) * f; nb = 6 if f < .8 else 4; L = 1.22 * (1 - f) ** .72 + .16; L *= .75 + .25 * sm(f, 0, .12)
            for j in range(nb):
                a_ = j / nb * 2 * np.pi + i * 1.1 + rs.randn() * .15; l = L * rs.uniform(.82, 1.14); dr = -.20 - .16 * (1 - f) + rs.randn() * .05; o = A([np.cos(a_), 0, np.sin(a_)]); sd = A([-np.sin(a_), 0, np.cos(a_)]); w = l * .46; tilt = rs.randn() * .25
                for cr in (0, 1):
                    S = (sd * np.cos(tilt) + A([0, 1, 0]) * np.sin(tilt)) if cr == 0 else (sd * -np.sin(tilt) * .5 + A([0, 1, 0]) * .8); b0 = len(Vs)
                    for s, t_ in ((0, 0), (.5, .55), (1., 1.)):
                        P = A([0, y, 0]) + bend(y) + o * l * t_ + A([0, 1, 0]) * l * (dr * t_ + .22 * t_ * t_)
                        for g in (-1, 1): p = P + S * g * w; Vs.append(p); nn = (p - A([0, y - .5, 0])) + [0, .25, 0]; Ns.append(nn / np.linalg.norm(nn)); Us.append([t_, .31 + g * .305]); Cs.append([mix(.45, 1., t_ * .75 + .25 * f), 1, l * t_, .9])
                    for s in (0, 1): q = b0 + s * 2; Fs += [[q, q + 1, q + 2], [q + 1, q + 3, q + 2]]
        M['shines%d' % t] = (A(Vs), A(Ns), A(Us), A(Cs, float), A(Fs))
    glb('shines.glb', M)
if __name__ == '__main__':
    W = sys.argv[1:] or ['grass', 'dirt', 'rock', 'field']
    if 'grass' in W: grass()
    if 'dirt' in W: dirt()
    if 'rock' in W: rock(); cloud()
    if 'field' in W:
        R, T = place(); mask(R, T); ground(); rocks_(); larch(); json.dump(dict(rocks=np.round(A(R), 3).tolist(), trees=np.round(A(T), 3).tolist(), npc=NPC.tolist(), jt=JT.tolist(), foe=FOE.tolist(), start=START.tolist(), arena=[*ARENA[0].tolist(), ARENA[1]]), open(O + 'taiz.json', 'w'))
    print('бэлэн', W, round(time.time() - T0, 1))
