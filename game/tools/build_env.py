#!/usr/bin/env python3
"""Турших талбайн мод, чулуу, бут, өвс (game/env/env.glb), газрын өвсөн хээ (game/env/grass.png).
Өнгө нь цэгийн өнгө, COLOR.a нь салхинд найгах хэмжээ (0..1). python3 game/tools/build_env.py  (numpy, pillow, scipy)"""
import numpy as np, json, struct, os
from PIL import Image, ImageDraw
OUT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/env/'; os.makedirs(OUT, exist_ok=True)
A = np.array; M = {}; rgb = lambda *c: A(c) / 255.
def norms(V, F):
    f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); q = np.unique((V * 1e4).round().astype(int), axis=0, return_inverse=True)[1].ravel(); N = np.zeros((q.max() + 1, 3))
    for i in range(3): np.add.at(N, q[F[:, i]], f)
    N = N[q]; return N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9)
def add(m, V, F, C, sway=0., N=None, ctr=None, flat=False):
    V = A(V, float); F = A(F, int); C = np.broadcast_to(A(C, float), (len(V), 3)); sway = np.broadcast_to(sway, (len(V),))
    if ctr is not None:   # гадагш харсан тал
        f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); d = (f * (V[F].mean(1) - A(ctr))).sum(1) < 0; F = np.where(d[:, None], F[:, ::-1], F)
    if flat: C = C[F].reshape(-1, 3); sway = sway[F].ravel(); V = V[F].reshape(-1, 3); F = np.arange(len(V)).reshape(-1, 3); f = np.cross(V[1::3] - V[::3], V[2::3] - V[::3]); f /= np.linalg.norm(f, axis=1, keepdims=True); N = np.repeat(f, 3, 0)
    if N is None: N = norms(V, F)
    M.setdefault(m, []).append((V, N / (np.linalg.norm(N, axis=1, keepdims=True) + 1e-9), np.c_[np.clip(C, 0, 1), sway], F))
def ico(sub):
    t = (1 + 5 ** .5) / 2; V = [A(v, float) / np.hypot(1, t) for v in [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]]
    F = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    for _ in range(sub):
        mid = {}; G = []
        def m(a, b):
            k = (min(a, b), max(a, b))
            if k not in mid: v = V[a] + V[b]; V.append(v / np.linalg.norm(v)); mid[k] = len(V) - 1
            return mid[k]
        for a, b, c in F: x, y, z = m(a, b), m(b, c), m(c, a); G += [(a, x, z), (b, y, x), (c, z, y), (x, y, z)]
        F = G
    return A(V), A(F)
def trunk(m, P, R, col, n=7, sway=0.):
    P = A(P, float); k = len(P); a = np.arange(n) / n * 2 * np.pi; V = np.concatenate([P[i] + np.c_[np.cos(a), np.zeros(n), np.sin(a)] * R[i] * (1 + (.18 * np.cos(a * 3)[:, None] if i == 0 else 0)) for i in range(k)])
    i, j = np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; F = np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]]
    c = col(V) if callable(col) else col; add(m, V, F, c, sway=np.repeat(np.linspace(0, sway, k), n))
def pine(m, H, seed, g0, g1):
    r = np.random.RandomState(seed); trunk(m, [(0, -.15, 0), (0, .18, 0), (0, H * .55, 0)], [.15, .095, .05], lambda V: rgb(104, 72, 50) * (1 - .25 * (np.arange(len(V)) % 2))[:, None], sway=.2); T = 5; n = 18
    for t in range(T):
        f = t / (T - 1); y0 = .42 + (H - 1.05) * f ** .92; R = .86 * (1 - f) ** .85 + .22; h = .92 - .22 * f; a = np.arange(n) / n * 2 * np.pi + r.uniform(0, 6); z = np.where(np.arange(n) % 2 == 0, 1., .70) * r.uniform(.9, 1.1, n)
        rim = np.c_[np.cos(a) * R * z, y0 - .11 * (z - .7) / .3 + r.uniform(-.03, .03, n), np.sin(a) * R * z]; mid = np.c_[np.cos(a) * R * .50, np.full(n, y0 + h * .40), np.sin(a) * R * .50] * 1.; top = A([[0, y0 + h, 0]]); low = A([[0, y0 + .10, 0]])
        V = np.r_[rim, mid, top, low]; j = np.arange(n); q = (j + 1) % n; F = np.r_[np.c_[j, q, n + j], np.c_[q, n + q, n + j], np.c_[n + j, n + q, np.full(n, 2 * n)]]; c = np.r_[g1 * np.where(z > .85, 1.12, .80)[:, None], np.tile(g0 * .62 + g1 * .42, (n, 1)), [g0 * .9], [g0 * .5]]
        N = np.r_[np.c_[np.cos(a), np.full(n, .55), np.sin(a)], np.c_[np.cos(a), np.full(n, .8), np.sin(a)], [[0, 1, 0]], [[0, -1, 0]]]; sw = np.r_[np.full(n, .35 + .5 * f), np.full(n, .3 + .5 * f), [.4 + .6 * f], [.3]]
        add(m, V, F, c * (.90 + .16 * f), sway=sw, N=N, ctr=(0, y0 + .15, 0)); add(m, V, np.c_[q, j, np.full(n, 2 * n + 1)], g0 * .45, sway=sw, N=np.tile([0, -1., 0], (len(V), 1)))
def blob(m, c, s, seed, g0, g1, sway=.5, sub=1, rough=.13, base=None):
    V, F = ico(sub); r = np.random.RandomState(seed); d = 1 + (r.uniform(-rough, rough, len(V)) if sub < 2 else np.where(np.arange(len(V)) < 42, .88, 1.10) * r.uniform(.93, 1.08, len(V)) - 1);   # sub 2: навчны багц шиг арзгар ирмэг
    P = V * d[:, None] * A(s) + A(c); b = A(base if base is not None else c, float); N = V * .55 + (P - b) * 1.2; k = np.clip((V[:, 1] + .7) / 1.6 + (d - 1) * 1.6, 0, 1)[:, None]
    add(m, P, F, g0 * (1 - k) + g1 * k, sway=sway, N=N, ctr=c)
def birch(m, seed):
    r = np.random.RandomState(seed); H = 1.55; bend = r.uniform(-.12, .12, 2); P = [(bend[0] * f ** 2, -.12 + (H + .3) * f, bend[1] * f ** 2) for f in np.linspace(0, 1, 7)]
    def col(V): q = np.repeat(np.arange(7), 7); j = np.tile(np.arange(7), 7); return np.where((((q * 3 + j * 5) % 7) < 2)[:, None], rgb(70, 62, 60), rgb(232, 226, 212))
    trunk(m, P, np.linspace(.10, .045, 7), col, sway=.25); g0, g1 = rgb(66, 118, 40), rgb(164, 200, 74); b = (bend[0], H + .35, bend[1])
    for i, (x, y, z, s) in enumerate([(0, .58, 0, .52), (.36, .08, .16, .54), (-.38, .14, .10, .52), (.02, .10, -.34, .54)]): blob(m, (b[0] + x, b[1] + y, b[2] + z), (s, s * .84, s), seed * 9 + i, g0, g1, sway=.55 + .3 * y, base=b, sub=2)
def lump(m, s, seed, col, flat=True, sub=1):
    V, F = ico(sub); r = np.random.RandomState(seed); P = V * (1 + r.uniform(-.17, .17, len(V)))[:, None] * A(s); P[:, 1] = np.maximum(P[:, 1], -.35 * s[1]); k = np.clip(V[:, 1] * .5 + .5, 0, 1)[:, None]; moss = (V[:, 1] > .55)[:, None] * .45
    add(m, P + A([0, s[1] * .22, 0]), F, (col * (.72 + .36 * k)) * (1 - moss) + rgb(104, 138, 62) * moss, ctr=(0, 0, 0), flat=flat)
pine('pine', 3.1, 1, rgb(24, 66, 44), rgb(60, 124, 62)); birch('birch', 3); lump('rock', (.46, .36, .40), 5, rgb(150, 150, 146)); lump('rock', (.22, .17, .2), 8, rgb(140, 140, 138)); V, *_ = M['rock'][-1]; V += A([.44, 0, .22])
for i, (x, z, s) in enumerate([(0, 0, .36), (.30, .12, .27)]): blob('bush', (x, s * .62, z), (s, s * .8, s), 40 + i, rgb(40, 92, 40), rgb(116, 164, 62), sway=.3, base=(0, .05, 0), sub=2)
r = np.random.RandomState(6)
for i in range(7):   # өвсний зүйдэл
    a = i / 7 * 6.28 + r.uniform(-.3, .3); d = A([np.cos(a), 0, np.sin(a)]); s = np.cross(d, (0, 1, 0)) * .013; h = r.uniform(.10, .19); b = d * r.uniform(.01, .05); V = [b - s, b + s, b + d * h * .25 + s * .7 + A([0, h * .6, 0]), b + d * h * .25 - s * .7 + A([0, h * .6, 0]), b + d * h * .62 + A([0, h, 0])]
    add('grass', V, [(0, 1, 2), (0, 2, 3), (3, 2, 4)], [rgb(74, 122, 44)] * 2 + [rgb(112, 162, 58)] * 2 + [rgb(164, 200, 86)], sway=A([0, 0, .5, .5, 1.]), N=np.tile([0, 1., 0], (5, 1)))
for i, (x, z, h, c) in enumerate([(0, 0, .17, rgb(250, 236, 120)), (.08, .05, .13, rgb(246, 246, 240)), (-.06, .07, .15, rgb(250, 236, 120))]):
    b = A([x, 0, z]); add('flower', [b - A([.006, 0, 0]), b + A([.006, 0, 0]), b + A([0, h, 0])], [(0, 1, 2)], rgb(96, 146, 56), sway=A([0, 0, .8]), N=np.tile([0, 1., 0], (3, 1))); a = np.arange(10) / 10 * 6.283; R = np.where(np.arange(10) % 2, .012, .034)
    add('flower', np.r_[[b + A([0, h + .012, 0])], b + np.c_[np.cos(a) * R, np.full(10, h), np.sin(a) * R]], [(0, j + 1, (j + 1) % 10 + 1) for j in range(10)], np.r_[[rgb(240, 180, 60)], np.tile(c, (10, 1))], sway=.8, N=np.tile([0, 1., 0], (11, 1)))
def write(path):
    buf = bytearray(); views = []; acc = []; nodes = []; meshes = []
    def ac(a, ct, ty, mm=False):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes)); buf.extend(a.tobytes()); q = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=ty)
        if mm: q['min'] = a.min(0).tolist(); q['max'] = a.max(0).tolist()
        acc.append(q); return len(acc) - 1
    for n, L in M.items():
        o = 0; F = []
        for x in L: F.append(x[3] + o); o += len(x[0])
        V, N, C = [np.concatenate([x[i] for x in L]).astype('<f4') for i in range(3)]; F = np.concatenate(F)[:, ::1]; at = dict(POSITION=ac(V, 5126, 'VEC3', True), NORMAL=ac(N, 5126, 'VEC3'), COLOR_0=ac(C, 5126, 'VEC4')); meshes.append(dict(name=n, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR'))])); nodes.append(dict(name=n, mesh=len(meshes) - 1)); print(n, len(F))
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))]); js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf))
def grass_tex(S=512):   # давтагддаг өвсөн хээ, дундаж нь 0.5 саарал
    r = np.random.RandomState(1); im = Image.new('L', (S, S), 128); d = ImageDraw.Draw(im)
    for i in range(5200):
        x, y = r.uniform(0, S, 2); l = r.uniform(9, 24); w = r.uniform(-6, 6); c = int(np.clip(r.normal(128, 26), 60, 205))
        for ox in (-S, 0, S):
            for oy in (-S, 0, S):
                if -30 < x + ox < S + 30 and -30 < y + oy < S + 30: d.polygon([(x + ox - 2, y + oy), (x + ox + 2, y + oy), (x + ox + w, y + oy - l)], fill=c)
    from scipy import ndimage as nd
    im = Image.fromarray(np.clip(nd.gaussian_filter(np.asarray(im).astype(float), .7, mode='wrap'), 0, 255).astype('uint8')); im.save(OUT + 'grass.png', optimize=True)
if __name__ == '__main__': write(OUT + 'env.glb'); grass_tex()
