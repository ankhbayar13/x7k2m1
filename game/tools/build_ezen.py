#!/usr/bin/env python3
"""Хар хүчний эзэн ба ясан сэнтий (env/ezen.glb). Хэмжээ, хэлбэр, өнгийг эзний гурван зургаас авсан (зураг нь repo-д байхгүй: jangar/har_ezen_2027-01-01/).
python3 tools/build_ezen.py            -> env/ezen.glb: сууж буй эзэн (яс: chest, head, хуруунууд) + сэнтий. 1-р бүлэгт зөвхөн хав хар сүүдэр болж гарна (ezen.gd)
python3 tools/build_ezen.py zogs FILE  -> зогсож буй эзэн, бүтэн өнгөөрөө (дараагийн бүлгүүдэд; зурагтай нь тулгах)
python3 tools/build_ezen.py hee FILE   -> торгоны хээ (үүл, өлзий, эмжээр) 1024 зураг, 4 хэсэгтэй: торгоны торны UV үүнд таарна
Нэгж: зогсоо өндөр нь 1.0, +z урагш, +x эзний зүүн гар. COLOR.rgb бүтэн өнгө, COLOR.a салхинд хөдлөх хэмжээ. Зөвхөн numpy, pillow."""
import sys, json, struct, os, numpy as np
import tor
A = np.array; rng = np.random.RandomState(11); HERE = os.path.dirname(os.path.abspath(__file__)); rgb = lambda *c: A(c, float) / 255.
def unit(v): v = A(v, float); return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)
def ss(x, a, b): t = np.clip((A(x, float) - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def curve(P, k):   # Catmull-Rom, уртаар жигд
    P = A(P, float); Q = np.r_[[2 * P[0] - P[1]], P, [2 * P[-1] - P[-2]]]; out = []
    for i in range(len(P) - 1):
        a, b, c, d = Q[i:i + 4]; t = np.linspace(0, 1, 12, endpoint=False)[:, None]; out.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (3 * b - a - 3 * c + d) * t ** 3))
    out = np.r_[np.concatenate(out), [P[-1]]]; s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(out, axis=0), axis=1))]; u = np.linspace(0, s[-1], k); return np.stack([np.interp(u, s, out[:, i]) for i in range(out.shape[1])], -1)
# ---- өнгө (зургаас)
SILK, SILK1, GOLD, LIN = rgb(50, 42, 88), rgb(74, 62, 118), rgb(158, 118, 76), rgb(34, 31, 40)
FUR0, FUR1, IRON, BRONZE, ICE = rgb(26, 25, 31), rgb(66, 63, 76), rgb(72, 68, 68), rgb(132, 108, 78), rgb(196, 202, 218)
SKIN, NAIL, STONE, ROPE, HAIR, BOOT = rgb(132, 119, 124), rgb(92, 78, 82), rgb(92, 92, 96), rgb(118, 84, 60), rgb(46, 32, 36), rgb(52, 46, 46)
BONE, BONE1, HORN = rgb(206, 186, 150), rgb(128, 102, 74), rgb(74, 62, 56)
# ---- тор цуглуулах: M[тор] = [(V, N, C, sway, UV, жин, F)]
M = {}; XF = None; WT = {"root": 1.}
def add(m, V, F, C, N=None, sway=0., uv=None, w=None, flat=False):
    V = A(V, float); F = A(F, int); n = len(V); C = np.broadcast_to(A(C, float), (n, 3)); sway = np.broadcast_to(A(sway, float), (n,)); uv = np.zeros((n, 2)) if uv is None else A(uv, float); w = WT if w is None else w; W = {b: np.broadcast_to(A(x, float), (n,)) for b, x in w.items()}
    if N is not None: N = unit(N); x = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); q = (x * N[F].sum(1)).sum(1) < 0; F = np.where(q[:, None], F[:, ::-1], F)
    if flat or N is None:
        f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
        if flat: i = F.ravel(); V, C, sway, uv = V[i], C[i], sway[i], uv[i]; W = {b: x[i] for b, x in W.items()}; N = np.repeat(unit(f), 3, 0); F = np.arange(len(V)).reshape(-1, 3)
        else:
            N = np.zeros((n, 3))
            for i in range(3): np.add.at(N, F[:, i], f)
            N = unit(N)
    if XF is not None: V, N = XF(V, N)
    M.setdefault(m, []).append((V, N, np.clip(C, 0, 1), sway, uv, W, F))
def quads(k, n, wrap=True):
    i, j = np.meshgrid(np.arange(k - 1), np.arange(n if wrap else n - 1), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; return np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]]
def loft(m, P, R, col, n=8, oval=1., ref=(0, 0, 1), sway=0., wob=0., w=None, caps=True, soft=0., twist=0.):
    P = A(P, float); k = len(P); R = np.broadcast_to(A(R, float), (k,)); T = unit(np.gradient(P, axis=0)); X = unit(np.cross(T, np.tile(A(ref, float), (k, 1)))); Z = np.cross(X, T); a = np.arange(n) / n * 2 * np.pi + twist * np.arange(k)[:, None]; r = R[:, None] * (1 + wob * rng.uniform(-1, 1, (k, n)))
    g = np.cos(a)[..., None] * X[:, None] + np.sin(a)[..., None] * Z[:, None] * oval; V = (P[:, None] + g * r[..., None]).reshape(-1, 3); N = unit(g.reshape(-1, 3)); F = quads(k, n); c = A(col, float); c = np.repeat(c, n, 0) if c.ndim == 2 else np.tile(c, (len(V), 1)); s = np.repeat(np.broadcast_to(A(sway, float), (k,)), n); W = None if w is None else {b: np.repeat(np.broadcast_to(A(x, float), (k,)), n) for b, x in w.items()}
    if caps:
        V = np.r_[V, [P[0], P[-1]]]; N = np.r_[N, [-T[0], T[-1]]]; j = np.arange(n); q = (j + 1) % n; F = np.r_[F, np.c_[j, q, np.full(n, k * n)], np.c_[(k - 1) * n + q, (k - 1) * n + j, np.full(n, k * n + 1)]]; c = np.r_[c, [c[0], c[-1]]]; s = np.r_[s, [s[0], s[-1]]]
        if W: W = {b: np.r_[x, [x[0], x[-1]]] for b, x in W.items()}
    add(m, V, F, c, N=N, sway=s, w=W)
def lock(m, P, wd, c0, c1, out, k=5, n=4, sway=0., w=None, soft=.7, fat=.5):   # үслэгийн боодол
    C = curve(P, k); T = unit(np.gradient(C, axis=0)); o = np.broadcast_to(unit(out), (k, 3)); X = unit(np.cross(T, o)); Z = np.cross(X, T); u = np.linspace(0, 1, k); p = ((1 - fat) + fat * np.sin(np.clip(u / .7, 0, 1) * np.pi)) * (1 - u ** 2.) + .015; a = np.arange(n) / n * 2 * np.pi
    g = np.cos(a)[None, :, None] * X[:, None] + np.sin(a)[None, :, None] * Z[:, None] * .5; V = (C[:, None] + g * (wd * p)[:, None, None]).reshape(-1, 3); N = unit(g.reshape(-1, 3)) * (1 - soft) + np.repeat(o, n, 0) * soft; uu = np.repeat(u, n)[:, None]; c = (c0 * (1 - uu) + c1 * uu) * rng.uniform(.85, 1.15); add(m, V, quads(k, n), c, N=N, sway=np.repeat(u ** 1.5, n) * sway, w=w)
def rag(n, deep=.16, fine=.07, seed=0):   # урагдсан хормойн урт: том зүсэлт + шовх үзүүрүүд
    r = np.random.RandomState(seed + 100); u = np.linspace(0, 1, n); big = sum(r.uniform(.3, 1) * np.sin(u * f * np.pi * 2 + r.uniform(0, 6)) for f in (1.7, 3.1, 5.3)) / 2; z = np.where(np.arange(n) % 2, r.uniform(.0, 1., n), -r.uniform(.2, 1., n)); s_ = (r.uniform(0, 1, n) > .90) * r.uniform(.6, 2.2, n); return 1 + deep * big * .8 + fine * z - deep * (s_ + .55 * np.roll(s_, 1) + .35 * np.roll(s_, -1))
def cloth(m, f, nu, nv, tile, hem=None, sway=.5, w=None, tint=1., flip=False, ou=0., folds=0., fk=9., bias=1., hide=0.):   # hide: дээд хэсэг нь үслэгийн доор, сүүдэр дүрд ирмэг нь гэрэлтэхгүй   # f(u, v) -> (n, 3); hem: u тус бүрийн урт
    u = np.linspace(0, 1, nu); v = np.linspace(0, 1, nv) ** bias; U, V_ = np.meshgrid(u, v); h = np.ones(nu) if hem is None else hem; L = V_ * (1 + (h[None] - 1) * ss(V_, .25, 1)); e = 1e-3; g = lambda a, b: f(a.ravel(), b.ravel())
    P = g(U, L); N = unit(np.cross(g(U + e, L) - P, g(U, L + e) - P)) * (-1 if flip else 1)
    if folds: d = (np.sin(U * fk * 2 * np.pi + 1.3 * np.sin(V_ * 3) + ou * 9) * .6 + .4 * np.sin(U * fk * 4.7 * np.pi + 2)).ravel() * folds * ss(V_, 0, .5).ravel(); P = P + N * d[:, None]; Q = P.reshape(nv, nu, 3); N2 = unit(np.cross(np.gradient(Q, axis=1), np.gradient(Q, axis=0)).reshape(-1, 3)); N = np.where(((N2 * N).sum(1) < 0)[:, None], -N2, N2)
    F = quads(nv, nu, False); tx, ty = tile % 2, tile // 2; uv = np.c_[(tx + .01 + .98 * U.ravel()) / 2, (ty + .01 + .98 * np.clip(L.ravel(), 0, 1)) / 2]; W = w(U.ravel(), L.ravel()) if callable(w) else w; add(m, P, F, np.tile(SILK * tint if tile < 3 else LIN * tint, (len(P), 1)) * (1 - .35 * L.ravel()[:, None]) * (ss(L.ravel(), hide * .5, hide)[:, None] if hide else 1), N=N, sway=sway * ss(L, .3, 1.1).ravel(), uv=uv, w=W)
def ico(sub=0):
    t = (1 + 5 ** .5) / 2; V = [A(v, float) / np.hypot(1, t) for v in [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t), (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]]; F = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8), (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    for _ in range(sub):
        mid = {}; G = []
        def q(a, b):
            k = (min(a, b), max(a, b))
            if k not in mid: v = V[a] + V[b]; V.append(v / np.linalg.norm(v)); mid[k] = len(V) - 1
            return mid[k]
        for a, b, c in F: x, y, z = q(a, b), q(b, c), q(c, a); G += [(a, x, z), (b, y, x), (c, z, y), (x, y, z)]
        F = G
    return A(V), A(F)
def gem(m, c, r, col, sway=0., w=None, tall=1.35, sub=0): V, F = ico(sub); P = V * (1 + rng.uniform(-.16, .16, len(V)))[:, None] * A([1, tall, .9]) * r; add(m, P + A(c), F, col * (1 + .25 * V[:, 1:2]), flat=True, sway=sway, w=w, N=V)
def pend(m, top, L, r=.0115, w=None, sway=.6):   # олсонд зүүсэн чулуу
    top = A(top, float); loft(m, [top, top + A([.002, -L * .5, 0]), top + A([0, -L, 0])], .0024, ROPE, n=4, sway=[0, sway * .5, sway], w=w); loft(m, [top + A([0, -L + .012, 0]), top + A([0, -L - .002, 0])], .0046, ROPE * 1.1, n=5, sway=sway, w=w); gem(m, top + A([0, -L - r * 1.2, 0]), r, STONE, sway=sway, w=w)
def rope(m, c, ax, r, turns=2, rad=.0052, oval=1., col=None, w=None, pitch=1.9):   # яс, бүс ороосон олс
    y = unit(ax); x = unit(np.cross(y, A([.13, .2, 1.]))); z = np.cross(x, y); a = np.linspace(0, turns * 2 * np.pi, 10 * turns + 1); loft(m, A(c) + np.cos(a)[:, None] * x * r + np.sin(a)[:, None] * z * r * oval + y * ((a / (2 * np.pi) - turns / 2) * rad * pitch)[:, None], rad, LIN * 1.5 if col is None else col, n=5, ref=y, w=w, wob=.12)
# ---- зөөлөн нийлсэн биет (гар, гавал, том яс)
def cap(a, b, r0, r1=None): a, b = A(a, float), A(b, float); r1 = r0 if r1 is None else r1; d = b - a; return lambda p: np.linalg.norm(p - a - np.clip(((p - a) @ d) / (d @ d), 0, 1)[..., None] * d, axis=-1) - (r0 + (r1 - r0) * np.clip(((p - a) @ d) / (d @ d), 0, 1))
def ell(c, r): c, r = A(c, float), A(r, float); return lambda p: (lambda k0, k1: k0 * (k0 - 1) / k1)(np.linalg.norm((p - c) / r, axis=-1), np.linalg.norm((p - c) / r ** 2, axis=-1) + 1e-9)
def body(ops):
    def f(p):
        d = ops[0][0](p)
        for g, k, s in ops[1:]:
            e = g(p); h = np.clip(.5 + .5 * ((e - d) if s > 0 else -(e + d)) / k, 0, 1); d = (e * (1 - h) + d * h - k * h * (1 - h)) if s > 0 else (d * (1 - h) - e * h + k * h * (1 - h))
        return d
    return f
def solid(f, lo, hi, h):
    ax = [np.arange(l, u + h, h) for l, u in zip(lo, hi)]; g = np.stack(np.meshgrid(*ax, indexing='ij'), -1); V, F, _, _ = tor.marching_cubes(f(g), 0, spacing=(h,) * 3); V = V + A(lo); e = h * .5; N = unit(np.stack([f(V + A(v) * e) - f(V - A(v) * e) for v in np.eye(3)], -1)); return V, F, N
def cave(f, V, N, d): return np.clip(f(V + N * d) / d, 0, 1)   # хонхор нь бараан

# ======== ЭЗЭН
BONES = {"root": ((0, 0, 0), None)}
def lord(sit):
    global XF, WT
    lean = np.radians(7. if sit else 0.); base = A([0, .480, -.045]) if sit else A([0, .60, 0]); cl, sl = np.cos(lean), np.sin(lean); R = A([[1, 0, 0], [0, cl, -sl], [0, sl, cl]])
    up = lambda p: (A(p, float) - A([0, .60, 0])) @ R.T + base   # их биеийн зогсоо байрлалыг суугаагийнх болгоно
    def xf(V, N): return up(V), N @ R.T
    bow = np.radians(10. if sit else 0.); HP = A([0, .845, .035]); cb, sb = np.cos(bow), np.sin(bow); RB = A([[1, 0, 0], [0, cb, -sb], [0, sb, cb]]); drop = A([0, -.006, .014]) if sit else A([0, 0, 0])
    def xh(V, N): return xf((V - HP) @ RB.T + HP + drop, N @ RB.T)
    BONES["chest"] = (up([0, .62, 0]), "root"); BONES["head"] = (up(HP + drop), "chest")
    # -- толгой
    XF = xh; WT = {"head": 1.}; c0 = A([0, 0, .055]); prof = [(.0, .866), (.040, .868), (.0505, .893), (.0520, .899), (.0455, .902), (.0450, .910), (.0468, .913), (.0440, .918), (.0420, .930), (.0365, .944), (.0265, .956), (.0160, .963), (.0118, .967), (.0135, .970), (.0092, .973), (.0078, .980), (.0110, .982), (.0082, .985), (.0078, .991), (.0110, .993), (.0100, .999), (.0, 1.001)]
    n = 28; a = np.arange(n) / n * 2 * np.pi; V = np.concatenate([np.c_[np.sin(a) * r, np.full(n, y) - .010 * (y < .905) * (y > .88) * np.cos(a) ** 2 * (np.cos(a) < 0), np.cos(a) * r * 1.04] + c0 for r, y in prof]); gold = A([2, 3, 6, 13, 16, 19]); c = np.concatenate([np.tile(BRONZE if i in gold else IRON * .8, (n, 1)) for i in range(len(prof))]); add('body', V, quads(len(prof), n), c)
    for i in range(6): b = i / 6 * 2 * np.pi; loft('body', [c0 + A([np.sin(b) * r * 1.02, y, np.cos(b) * r * 1.06]) for r, y in prof[7:13]], [.0032, .0032, .0030, .0028, .0024, .002], BRONZE, n=5, ref=(0, 1, .2))
    loft('body', [c0 + A([0, .928, .047]), c0 + A([0, .910, .056]), c0 + A([0, .893, .058])], [.002, .0075, .002], BRONZE * 1.1, n=6)   # духны чимэг
    for s in (-1, 1): loft('body', curve([c0 + A([0, .903, .0545]), c0 + A([s * .020, .910, .050]), c0 + A([s * .038, .914, .032])], 6), [.0040, .0050, .0020, .0035, .002, .001], BRONZE, n=5); gem('body', c0 + A([s * .030, .926, .030]), .0045, BRONZE, tall=1.)
    V, F = ico(2); add('body', V * A([.040, .055, .040]) + c0 + A([0, .862, -.004]), F, rgb(8, 7, 11), N=V)   # хоосон харанхуй нүүр
    loft('body', [c0 + A([0, .87, -.01]), (0, .80, .02), (0, .76, 0)], [.036, .040, .055], rgb(8, 7, 11), n=10)
    def almond(s, k):   # нүд: нарийн, хөмсөг рүүгээ өргөгдсөн
        q = np.linspace(0, 2 * np.pi, 15)[:-1]; x = np.cos(q) * .0142; y = np.sin(q) * .0046 * (1 - .60 * np.cos(q) ** 2) * np.where(np.sin(q) > 0, .55, 1.15); P = np.c_[s * (.0200 + x), .8790 + y + x * .24, .0510 - .16 * (x + .0195) ** 2 / .02] + A([0, 0, c0[2]]); return P
    for s in (-1, 1): P = almond(s, 1); ctr = P.mean(0); V = np.r_[P, [ctr + A([0, 0, .002])]]; k = len(P); j = np.arange(k); add('eye' + ('L' if s > 0 else 'R'), V, np.c_[j, (j + 1) % k, np.full(k, k)], rgb(225, 215, 255), N=np.tile([0, 0, 1.], (k + 1, 1)))
    EYES[:] = [xh(almond(s, 1).mean(0)[None], A([[0, 0, 1.]]))[0][0] for s in (-1, 1)]
    # гинжин хөшиг: хэлхээ бүр ээлжилсэн цагираг
    th = np.arange(5) / 5 * 2 * np.pi; ph = np.arange(3) / 3 * 2 * np.pi
    def link(c, d, o, s):   # d доош, o гадагш
        x = np.cross(d, o); g = []
        for t in th: e = np.cos(t) * x * .72 + np.sin(t) * d; g.append(c + e * s + (np.cos(ph)[:, None] * e + np.sin(ph)[:, None] * o) * s * .33)
        i, j = np.meshgrid(np.arange(5), np.arange(3), indexing='ij'); i, j = i.ravel(), j.ravel(); F = np.r_[np.c_[i * 3 + j, (i + 1) % 5 * 3 + j, i * 3 + (j + 1) % 3], np.c_[i * 3 + (j + 1) % 3, (i + 1) % 5 * 3 + j, (i + 1) % 5 * 3 + (j + 1) % 3]]; V = np.concatenate(g); return V, F, unit(V - c) * .5 + o * .5
    for q in range(21):
        u = (q - 10) / 10; az = u * 1.05; L = (.142 - .050 * abs(u) ** 1.6) * rng.uniform(.88, 1.06); m_ = int(L / .0066); top = c0 + A([np.sin(az) * .0425, .870 if abs(u) < .75 else .880, np.cos(az) * .0440])
        for i in range(m_):
            v = i / m_; p = top + A([-np.sin(az) * .010 * v, -i * .0066, .030 * v + .006 * np.sin(v * 3 + q)]); o = unit(A([np.sin(az), .15, np.cos(az)])); o = o if i % 2 else unit(np.cross(o, A([0, 1, 0])) * .9 + o * .5); V, F, N = link(p, A([0, -1., 0]), o, .0044); add('body', V, F, IRON * rng.uniform(.9, 1.5), N=N, sway=.25 * v ** 2)
    back = curve([(-.040, .866, .070), (-.030, .80, .088), (0, .775, .100), (.030, .80, .088), (.040, .866, .070)], 5)   # хөшигний ард цоорхойгүй хар
    V = A([(-.036, .872, .086), (.036, .872, .086), (.030, .80, .100), (-.030, .80, .100), (0, .765, .108)]); add('body', V, [(0, 1, 2), (0, 2, 3), (3, 2, 4)], rgb(10, 9, 13), N=np.tile([0, 0, 1.], (5, 1)))
    # хацрын хавтас, шилний хаалт: давхар ялтас
    def plates(m, O, x, d, o, rows, W0, W1, h, col, trim):
        for i in range(rows):
            v = i / max(1, rows - 1); W_ = W0 + (W1 - W0) * v; p = A(O) + d * h * i + o * (.0025 * i); c = [p - x * W_ + d * 0, p + x * W_, p + x * W_ * 1.06 + d * h * 1.25 + o * .0045, p - x * W_ * 1.06 + d * h * 1.25 + o * .0045]; c += [q - o * .004 for q in c]; add(m, c, [(0, 1, 2), (0, 2, 3), (4, 6, 5), (4, 7, 6), (3, 2, 6), (3, 6, 7), (0, 3, 7), (0, 7, 4), (1, 5, 6), (1, 6, 2)], [col * rng.uniform(.85, 1.2)] * 2 + [trim] * 2 + [col * .5] * 4, flat=True, N=unit(A(c) - A(c).mean(0)))
    for s in (-1, 1):
        o = unit([s * .80, .28, .55]); d = unit([s * .36, -.95, .02]); x = unit(np.cross(d, o)); plates('body', A([s * .047, .886, .068]), x, d, o, 5, .016, .023, .0165, IRON * .8, BRONZE)
        for k in range(3): b = np.radians(118 + 28 * k) * s; o = unit([np.sin(b), .25, np.cos(b)]); d = unit([np.sin(b) * .35, -1, np.cos(b) * .35]); plates('body', c0 + A([np.sin(b) * .046, .888, np.cos(b) * .046]), unit(np.cross(d, o)), d, o, 4, .0125, .016, .017, IRON * .7, BRONZE * .8)
        pend('body', (s * .052, .830, .088), .060 if s < 0 else .072, .010)
    # сүүлэн цацаг: салхинд хийссэн
    for i in range(46):
        u = rng.uniform(0, 1); z = rng.uniform(-.012, .012); L = rng.uniform(.62, 1.10); w1 = rng.uniform(-.022, .022); w2 = rng.uniform(-.034, .034); wv = lambda q: .010 * np.sin(q * 9 + u * 5); P = A([(0, .998, .055), (.022 + .006 * u, 1.011 + .006 * u, .052), (.058 * L, 1.000 + .012 * u + w1 * .3, .044 + z), (.096 * L, .980 + .024 * u + w1 + wv(1), .030 + z * 2), (.132 * L, .955 + .030 * u + w1 + w2 * .5 + wv(2), .020 + z * 3), (.166 * L, .922 + .034 * u + w2 + wv(3), .010 + z * 4), (.190 * L, .880 + .03 * u + w2 * 1.3, .004 + z * 5)]); lock('body', P, rng.uniform(.0035, .0062), HAIR * .8, HAIR * 1.5, (0, .5, 1), k=9, n=4, sway=1., soft=.35)
    # -- их бие
    XF = xf; WT = {"chest": 1.}; V, F = ico(3); lowfade = lambda y: {"chest": ss(y, .56, .66), "root": 1 - ss(y, .56, .66)}; P = V * A([.150, .150, .098]) + A([0, .700, -.018]); add('body', P, F, rgb(8, 7, 11), N=V, w=lowfade(P[:, 1])); P = V * A([.112, .10, .085]) + A([0, .600, -.005]); add('body', P, F, LIN, N=V, w=lowfade(P[:, 1]))
    chest = lambda x, y: .090 * np.sqrt(np.clip(1 - (x / .150) ** 2, .02, 1)) + .012 - .55 * np.clip(.64 - y, 0, 1) * .2   # цээжний гадаргуугийн z
    def lam(m, rows, cols, w_, xy, colr):   # хуягийн ялтас
        for i in range(rows):
            for j in range(cols):
                x = (j - (cols - 1) / 2) * w_; c, d, o = xy(x, i); X = unit(np.cross(d, o)); h = .0155; q = [c - X * w_ * .47, c + X * w_ * .47, c + X * w_ * .47 + d * h * 1.15 + o * .0042, c - X * w_ * .47 + d * h * 1.15 + o * .0042]; q += [p - o * .003 for p in q]; f = rng.uniform(.75, 1.25); ic = ICE * .7 if rng.uniform() > .9 else colr * 1.35 * f; add(m, q, [(0, 1, 2), (0, 2, 3), (3, 2, 6), (3, 6, 7), (0, 3, 7), (0, 7, 4), (1, 5, 6), (1, 6, 2)], [colr * f * .8] * 2 + [ic] * 2 + [colr * .4] * 4, flat=True, N=unit(A(q) - A(q).mean(0)), w=lowfade(A(q)[:, 1]))
    lam('body', 8, 5, .0215, lambda x, i: (A([x - .004, .765 - i * .0155, chest(x, .765 - i * .0155) + .004]), A([0, -1., 0]), unit([x * 4, .1, 1])), IRON)
    def lapel(u, v): # баруун энгэрээ давсан торго: мөрнөөс бүс рүү
        x0 = .060 - .072 * v; x1 = .150 - .030 * v; x = x0 + (x1 - x0) * u; y = .80 - .165 * v; return np.c_[x, y, chest(x, y) + .016 - .010 * (1 - u) * 0]
    cloth('cloth', lapel, 14, 12, 0, sway=0., folds=.003, fk=3.)
    cloth('cloth', lambda u, v: np.c_[-.150 + .085 * u, .80 - .175 * v, chest(-.150 + .085 * u, .80 - .175 * v) + .012], 11, 10, 3, sway=0., folds=.003, tint=1.5, hem=rag(11, .1, .1, 4))
    for s in (-1, 1): cloth('cloth', lambda u, v, s=s: np.c_[s * (.02 + .125 * u), .80 - .19 * v, -.018 - .098 * np.sqrt(np.clip(1 - ((.02 + .125 * u) / .155) ** 2, .02, 1)) - .01], 10, 8, 1, sway=0., folds=.004)
    WT = lowfade(A(.63)); WT = {"chest": .6, "root": .4}
    for i, (y, r) in enumerate([(.648, 1.), (.634, 1.04), (.620, 1.05), (.606, 1.02)]): a = np.linspace(0, 2 * np.pi, 37); loft('body', np.c_[np.sin(a) * .122 * r, np.full(37, y) + .002 * np.sin(a * 9), np.cos(a) * .096 * r - .006], .0082, ROPE * .55 * (1 + .15 * (i % 2)), n=6, ref=(0, 1, 0), caps=False, wob=.10)
    V = []; B_ = [(-1, -1), (1, -1), (1, 1), (-1, 1)]   # цууртсан тэврэлт
    for k, (sc, z) in enumerate([(1., 0.), (1., .010), (.90, .014), (.84, .0115), (.0, .0125)]): V += [(x * .049 * sc * (.94 if abs(y) else 1), .627 + y * .0235 * sc, .096 + z) for x, y in [(-1, -.7), (-.92, -1), (0, -1.03), (.92, -1), (1, -.7), (1, .7), (.92, 1), (0, 1.03), (-.92, 1), (-1, .7)]]
    add('body', V, quads(5, 10), np.repeat(A([IRON * .6, IRON * 1.2, IRON * 1.9, IRON * 1.2, IRON * 1.4]), 10, 0), flat=True, N=unit(A(V) - A([0, .627, .07])))
    for s in (-1, 1): loft('body', np.c_[s * (.010 + .018 * (1 - np.cos(np.linspace(0, 5, 14))) * np.linspace(1, .4, 14)), .627 + .012 * np.sin(np.linspace(0, 5, 14)) * np.linspace(1, .4, 14), np.full(14, .110)], .0020, IRON * 2., n=4)
    loft('body', [(.006, .651, .111), (.001, .640, .1115), (.008, .630, .1115), (-.002, .618, .1115), (.003, .603, .111)], .0016, rgb(8, 8, 10), n=4)
    # -- үслэг мөрөвч
    WT = {"chest": 1.}; hun = .016 if sit else 0.
    def mant(a, s):   # a: өнцөг (0 урд), s: 0 хүзүү .. 1 ирмэг
        front, side = np.cos(a), np.abs(np.sin(a)); rx = .050 + .192 * s ** .72; rz = .052 + (.070 if front > 0 else .088) * s ** .8; y = .866 + hun * (1 - s) - .035 * s - (.088 + .030 * (1 - side) + .070 * max(0, -front) ** 2) * s ** 2.0 + .012 * side * np.sin(s * np.pi); return A([np.sin(a) * rx, y, .022 * (1 - s) - .018 + np.cos(a) * rz])
    G = A([[mant(a, s) for a in np.linspace(0, 2 * np.pi, 33)[:-1]] for s in np.linspace(0, 1, 8)]); ga = np.tile(np.linspace(0, 2 * np.pi, 33)[:-1], 8); open_ = lambda a: abs((a + np.pi) % (2 * np.pi) - np.pi) < .30
    Fq = quads(8, 32); Gv = G.reshape(-1, 3) - A([0, .012, 0]); keep = ~A([open_(ga[f].mean()) if np.ptp(ga[f]) < 3 else True for f in Fq]); add('body', Gv, Fq[keep], rgb(8, 7, 11), N=Gv - A([0, .66, 0]))
    for r_ in range(15):
        s = .02 + .98 * r_ / 14; num = int(24 + 40 * s)
        for i in range(num):
            a = (i + .5 * (r_ % 2) + rng.uniform(-.35, .35)) / num * 2 * np.pi
            if open_(a) and s > .12: continue
            p = mant(a, s); e = mant(a, min(1.12, s + .09)) - p; o = unit(np.cross(mant(a + .05, s) - p, e)); o = o if o @ (p - A([0, .66, 0])) > 0 else -o; d = unit(unit(e) + A([np.sin(a) * .25, -.30 * s, np.cos(a) * .25]) + rng.normal(0, .16, 3)); L = rng.uniform(.045, .092) * (.62 + .55 * s); ic = rng.uniform() > .93
            lock('body', [p - o * .004, p + d * L * .5 + o * rng.uniform(.008, .020), p + d * L + o * rng.uniform(-.006, .014) + A([0, -.014 * s, 0])], rng.uniform(.0065, .0115), FUR0, FUR1 if not ic else ICE * .8, o, k=5, sway=.10 * s, soft=.6)
    # үслэгийн доорх богино нөмрөгийн хэсэг, зүүлт
    sh = A([.190, .742, -.012])
    # -- гар: мөр (chest) -> бугуй (root) руу жин нь аажмаар шилжинэ
    for s in (-1, 1):
        XF = None; S = up(sh * A([s, 1, 1])) + (A([0, .010, 0]) if sit else 0); El = A([s * .352, .500, -.040]) if sit else A([s * .248, .600, -.004]); Wr = WRIST * A([s, 1, 1]) if sit else A([s * .262, .498, .020]); SD = 'L' if s > 0 else 'R'
        ax = curve([S, (S + El) / 2 + A([s * .016, .012, 0]), El, (El + Wr) / 2 + A([0, .0, 0]), Wr], 40); g = np.linspace(0, 1, 40); aw = lambda t: {"chest": 1 - ss(t, .05, .90), "root": ss(t, .05, .90)}
        loft('body', ax[:38], np.interp(g[:38], [0, .3, .6, 1], [.060, .050, .040, .030]), LIN * .8, n=10, w=aw(g[:38]))
        T = unit(np.gradient(ax, axis=0)); bellR = lambda t: np.interp(t, [0, .25, .5, .75, .92, 1.], [.060, .066, .066, .074, .088, .094]) * (1. if not sit else .94)
        XX = unit(np.cross(T, np.tile(A([0, 0, 1.]) if not sit else A([0, 1., .0]), (40, 1)))); ZZ = np.cross(XX, T)
        def sleeve(u, v, off=0., end=.95, droop=1.):   # өргөн ханцуй: бугуйн доогуур сул унжина
            t = np.clip(v, 0, 1.4) * end; i = np.clip(t, 0, 1); P_ = np.stack([np.interp(i, g, ax[:, k]) for k in range(3)], -1); X_ = unit(np.stack([np.interp(i, g, XX[:, k]) for k in range(3)], -1)); Z_ = unit(np.stack([np.interp(i, g, ZZ[:, k]) for k in range(3)], -1)); an = u * 2 * np.pi; r = bellR(i) + off; Q = P_ + (X_ * np.cos(an)[:, None] + Z_ * np.sin(an)[:, None] * .86) * r[:, None]; low = np.clip(-(Q - P_)[:, 1] / r, 0, 1); Q = Q + (T[-1] if not sit else A([0, -.25, .35]))[None] * ((t - i) * .30)[:, None]
            if sit: Q[:, 1] -= droop * .085 * ss(t, .45, 1.) * low ** 1.3 + .10 * np.clip(t - 1, 0, 1) * low; Q[:, 1] = np.maximum(Q[:, 1], .20)
            return Q
        cloth('cloth', sleeve, 41, 20, 1, hem=rag(41, .07, .07, 20 + int(s)), sway=.25, w=lambda u, v: aw(v * .95), folds=.0045, fk=6., hide=.40)
        cloth('cloth', lambda u, v: sleeve(u, v, -.010, 1.), 37, 12, 3, hem=rag(37, .16, .14, 30 + int(s)), sway=.45, w=lambda u, v: aw(v), folds=.004, fk=5.)
        for k in range(7): u = A([rng.uniform(.0, 1.)]); p = sleeve(u, A([rng.uniform(.86, .98)]))[0]; pend('body', p, rng.uniform(.028, .060), rng.uniform(.009, .0125), w={"root": .9, "chest": .1})
        for k in range(18): u = A([rng.uniform(0, 1)]); p = sleeve(u, A([.99]), -.006)[0]; L = rng.uniform(.03, .085); lock('body', [p, p + A([rng.uniform(-.006, .006), -L * .5, 0]), p + A([rng.uniform(-.01, .01), -L, 0])], rng.uniform(.004, .008), LIN, LIN * .8, (s, 0, .6), k=4, sway=.8, w={"root": 1.})
        # мөрний богино хормойвч + зүүлт
        def flap(u, v): an = -.95 + 2.1 * u; k = 1 + .12 * v; return up(np.c_[s * (.190 + .030 + .040 * v + np.cos(an) * .058 * k), .752 - .115 * v, -.012 + np.sin(an) * .074 * k])
        cloth('cloth', flap, 19, 7, 1, hem=rag(19, .05, .08, 40 + int(s)), sway=.1, w={"chest": .85, "root": .15}, folds=.002, hide=.75)
        for k in range(5): u = .08 + .21 * k; p = flap(A([u]), A([.92]))[0]; pend('body', p, rng.uniform(.035, .085), rng.uniform(.010, .0135), w={"chest": .6, "root": .4})
        hand(s, Wr, sit)
    XF = None; WT = {"root": 1.}
    # -- доод бие
    if sit: low_sit()
    else: low_stand()
EYES = [A([0, 0, 0])] * 2; AXIS = {}
WRIST = A([.272, .520, .118])
def hand(s, Wr, sit):   # урт, ясархаг таван хуруу. Ороох тэнхлэг AXIS[хуруу] -> ezen.gd хуруугаа атгуулна
    SD = 'L' if s > 0 else 'R'; f = unit([0, -.16, 1.]) if sit else unit([.05, -1., .10]); n = unit([.10, 1., .16]) if sit else unit([.35, .08, 1.]); n = unit(n - f * (n @ f)); t = np.cross(n, f) * (1 if sit else 1); t = t if t[0] > 0 else -t   # t: гадагш (эзний зүүн гарт +x)
    if not sit: pass
    W = Wr * A([s, 1, 1]); ops = [(cap(W - f * .035, W + f * .010, .0235, .0225), 0, 1)]; J = {}; seg = []
    rot = lambda v, k, a: v * np.cos(a) + np.cross(k, v) * np.sin(a) + k * (k @ v) * (1 - np.cos(a)); cu = -1 if np.cross(t, f) @ n > 0 else 1   # доош нугарах эргэлтийн тэмдэг
    FN = [("f1", -.030, .083, .104, -.17, .0118), ("f2", -.010, .090, .118, -.04, .0122), ("f3", .011, .087, .110, .08, .0116), ("f4", .030, .076, .088, .22, .0104)]; fl = [(8, 34, 30), (4, 38, 30), (6, 40, 30), (12, 42, 30)] if sit else [(14, 22, 18), (20, 26, 20), (26, 30, 22), (32, 32, 24)]
    for (nm, x, y, L, sp, r), (a1, a2, a3) in zip(FN, fl):
        K = W + t * x + f * y + n * (.004 - 8 * x * x); d = unit(f + t * sp); ax = unit(np.cross(n, d)) * 1.; ax = ax if np.cross(ax, d) @ n < 0 else -ax; P = [K]; q = d
        for a, l in ((a1, .46), (a2, .31), (a3, .23)): q = rot(q, ax, np.radians(a)); P.append(P[-1] + q * L * l)
        ops += [(cap(W + t * x * .55 + f * .016 + n * .003, K, .0135, r * 1.05), .010, 1), (cap(P[0], P[1], r * 1.06, r * .86), .005, 1), (cap(P[1], P[2], r * .88, r * .74), .004, 1), (cap(P[2], P[3], r * .76, r * .50), .004, 1), (ell(P[0] + n * .003, (r * 1.22,) * 3), .005, 1), (ell(P[1], (r * 1.05,) * 3), .003, 1), (ell(P[2], (r * .90,) * 3), .003, 1)]; J[nm + 'a'] = (P[0], ax); J[nm + 'b'] = (P[1], ax); seg += [(nm + 'a', P[0], P[1]), (nm + 'b', P[1], P[3])]; NL.append(None); nails(s, SD, P[3], q, rot(n, ax, np.radians(a1 + a2 + a3)), r, nm + 'b' + SD)
    K = W - t * .026 + f * .024 - n * .006; d = unit(f * .70 - t * .62 - n * .22); ax = unit(np.cross(d, t) * .3 + f * .6 * 0 + np.cross(n, d) * .8); ax = ax if np.cross(ax, d) @ n < 0 else -ax; P = [K, K + d * .050]; q = rot(d, ax, np.radians(20)); P.append(P[1] + q * .034); q = rot(q, ax, np.radians(16)); P.append(P[2] + q * .026)
    ops += [(cap(W + f * .008 - t * .010, P[1], .0165, .0122), .010, 1), (cap(P[1], P[2], .0122, .0102), .004, 1), (cap(P[2], P[3], .0104, .0065), .004, 1), (ell(P[1], (.0138,) * 3), .004, 1)]; J['f0a'] = (P[0], ax); J['f0b'] = (P[1], ax); seg += [('f0a', P[0], P[1]), ('f0b', P[1], P[3])]; nails(s, SD, P[3], q, n, .0118, 'f0b' + SD)
    for x in (-.02, -.005, .010): ops.append((cap(W - f * .02 + n * .020 + t * x * .5, W + f * .070 + n * .0145 + t * x * 1.5, .0030, .0032), .006, 1))   # шөрмөс
    fn = body(ops); lo = W + np.minimum.reduce([p for _, a, b in seg for p in (a - W, b - W)] + [-f * .04]) - .030; hi = W + np.maximum.reduce([p for _, a, b in seg for p in (a - W, b - W)] + [-f * .04]) + .030; V, F, N = solid(fn, lo, hi, .0034); c = SKIN * (.45 + .55 * cave(fn, V, N, .006))[:, None] * (1 + .10 * np.sin(V[:, :1] * 700) * np.sin(V[:, 1:2] * 530 + V[:, 2:] * 610))
    bd = np.stack([np.linalg.norm(V - a - np.clip(((V - a) @ (b - a)) / ((b - a) @ (b - a)), 0, 1)[:, None] * (b - a), axis=1) for _, a, b in seg] + [cap(W - f * .035, W + f * .030, .0)(V) * 1.]); bd[-1] = np.minimum(bd[-1], np.min([cap(W + f * .02, k0, 0.)(V) for nm, k0, _ in seg if nm.endswith('a') and nm != 'f0a'], axis=0) * .9); wt = np.exp(-(bd / .0055) ** 1.0); wt /= wt.sum(0); WW = {nm + SD: wt[i] for i, (nm, _, _) in enumerate(seg)}; WW["root"] = wt[-1]
    # нэг цэгт 4 яс л зөвшөөрнө
    add('body', V * A([s, 1, 1]), F if s > 0 else F[:, ::-1], c, N=N * A([s, 1, 1]), w=WW)
    for nm, (p, ax) in J.items(): BONES[nm + SD] = (p * A([s, 1, 1]), "root" if nm.endswith('a') else nm[:2] + 'a' + SD); AXIS[nm + SD] = (ax * A([1, s, s])).tolist()
NL = []
def nails(s, SD, p, d, n, r, bone): C = curve([p - d * .010 + n * r * .30, p + d * .004 + n * r * .15, p + d * .016 - n * .002], 4) * A([s, 1, 1]); loft('body', C, [r * .50, r * .48, r * .30, .0006], NAIL, n=6, oval=.45, ref=n * A([s, 1, 1]), w={bone: 1.})
def boot(x, y, z, toe, s):   # хөшүүн хуучин гутал
    c = A([x, y, z]); d = unit([toe, 0, 1.]); o = np.cross([0, 1, 0], d); ax = curve([c - d * .050 + A([0, .022, 0]), c - d * .020 + A([0, .030, 0]), c + d * .030 + A([0, .029, 0]), c + d * .075 + A([0, .025, 0]), c + d * .112 + A([0, .021, 0])], 12); loft('body', ax, [.034, .042, .044, .043, .043, .044, .045, .046, .045, .040, .030, .012], BOOT, n=14, oval=.62, ref=(0, 1, 0)); loft('body', ax - A([0, .018, 0]), A([.036, .044, .046, .046, .046, .047, .048, .049, .048, .043, .033, .014]), BOOT * .5, n=14, oval=.16, ref=(0, 1, 0))
    loft('body', curve([c + A([0, .020, -.018]), c + A([0, .075, -.014]), c + A([0, .135, -.018])], 7), [.044, .044, .046, .046, .048, .050, .050], BOOT * .9, n=14); rope('body', c + A([0, .092, -.015]), (0, 1, 0), .050, 1, .0048, col=BRONZE * .8); rope('body', c + A([0, .140, -.018]), (0, 1, 0), .052, 1, .0060, col=BRONZE)
    for k in (-1, 1): loft('body', curve([c + d * .112 + A([0, .033, 0]), c + d * .06 + o * k * .012 + A([0, .054, 0]), c + d * .024 + A([0, .066, 0])], 6), .0024, BRONZE * .8, n=4)
def hang(f, k, lo, hi, L0, L1, out, sw=.8):   # урагдсан оосрууд
    for _ in range(k):
        p = f(A([rng.uniform(lo, hi)]), A([rng.uniform(.90, 1.0)]))[0] - A(out(0)) * .004 if callable(out) else f(A([rng.uniform(lo, hi)]), A([rng.uniform(.90, 1.)]))[0]; L = rng.uniform(L0, L1); lock('body', [p + A([0, .02, 0]), p + A([rng.uniform(-.005, .005), -L * .5, rng.uniform(-.004, .006)]), p + A([rng.uniform(-.012, .012), -L, rng.uniform(-.006, .012)])], rng.uniform(.005, .011), LIN, LIN * .7, (0, 0, 1), k=4, sway=sw)
def low_sit():
    for s in (-1, 1): loft('body', curve([(s * .075, .395, -.02), (s * .118, .410, .10), (s * .145, .400, .215)], 8), [.078, .076, .072, .070, .067, .064, .060, .056], LIN, n=12); loft('body', curve([(s * .145, .405, .205), (s * .150, .28, .255), (s * .152, .17, .245)], 7), [.058, .060, .056, .052, .048, .046, .044], LIN, n=12); boot(s * .152, .096, .250, s * .22, s)
    prof = curve([(.045, .505), (.095, .478), (.170, .466), (.240, .458), (.284, .425), (.298, .355), (.296, .280), (.300, .215), (.306, .165)], 60)   # (z, y): бэлхүүсээс өвдөг даваад доош
    def lap(u, v, x0=-.205, x1=.205, lift=0.):
        x = x0 + (x1 - x0) * u; i = np.clip(v, 0, 1.25) * 59; z = np.interp(i, np.arange(60), prof[:, 0]) + .0; y = np.interp(i, np.arange(60), prof[:, 1]) - np.clip(v - 1, 0, 1) * .36; wide = .52 + .48 * ss(v, 0, .30); X = x * wide; hump = np.exp(-((np.abs(X) - .145) / .058) ** 2); top = 1 - ss(v, .42, .62); y = y + top * (-.062 + .068 * hump) * ss(v, .0, .25) - top * .110 * ss(np.abs(X), .175, .225) * ss(v, .05, .3); z = z + (1 - top) * (-.110 + .118 * hump) * (1 - .25 * ss(v, .6, 1.)) - (1 - top) * .05 * ss(np.abs(X), .18, .23) + lift; return np.c_[X, y + lift * top, z]
    cloth('cloth', lambda u, v: lap(u, v, -.030, .225, .008), 45, 30, 0, hem=rag(45, .16, .055, 1), sway=.35, folds=.0050, fk=4.5)
    cloth('cloth', lambda u, v: lap(u, v, -.225, -.052, .006), 31, 30, 2, hem=rag(31, .18, .060, 2), sway=.35, folds=.0050, fk=3.5)
    cloth('cloth', lambda u, v: lap(u, v * 1.08, -.222, .222, -.006), 71, 24, 3, hem=rag(71, .22, .09, 3), sway=.5, folds=.006, fk=8)
    for i in range(18):
        for j in range(4):
            x = -.041 + (j - 1.5) * .0215; v = .10 + i * .050; p = lap(A([.5]), A([v]), x, x + 1e-4, .003)[0]; q = lap(A([.5]), A([v + .01]), x, x + 1e-4, .003)[0]; d = unit(q - p); o = unit(np.cross([1, 0, 0], d) * -1); o = o if o @ A([0, .6, 1]) > 0 else -o; X = unit(np.cross(d, o)); w_ = .0100; h = .0175; c = [p - X * w_, p + X * w_, p + X * w_ + d * h + o * .0042, p - X * w_ + d * h + o * .0042]; c += [k - o * .003 for k in c]; f_ = rng.uniform(.75, 1.3); add('body', c, [(0, 1, 2), (0, 2, 3), (3, 2, 6), (3, 6, 7), (0, 3, 7), (0, 7, 4), (1, 5, 6), (1, 6, 2)], [IRON * f_ * .8] * 2 + [IRON * 1.4 * f_ if rng.uniform() > .12 else ICE * .7] * 2 + [IRON * .4] * 4, flat=True, N=unit(A(c) - A(c).mean(0)))
    for x, v in ((.03, .10), (.065, .12), (.095, .08), (.125, .11), (-.085, .09), (-.115, .12), (-.06, .07)): p = lap(A([.5]), A([v + .0]), x / .6, x / .6 + 1e-4, .014)[0]; pend('body', p + A([0, .0, .004]), .004, .011, sway=.0)
    for x in (.055, .105, .150, -.075, -.125, -.165): p = lap(A([.5]), A([.62]), x, x + 1e-4, .014)[0]; pend('body', p, rng.uniform(.05, .11), rng.uniform(.010, .014))
    hang(lambda u, v: lap(u, v, -.20, .20, -.004), 46, 0, 1, .03, .095, None)
    for s in (-1, 1):   # суудлын хажуугаар унжсан хормой
        side = lambda u, v, s=s: np.c_[s * (.165 + .050 * ss(v, 0, .25) + .010 * np.sin(u * 9)), .430 - .030 * v - .285 * v ** 1.1 + .02 * (1 - v), -.10 + .30 * u]; cloth('cloth', side, 25, 12, 2, hem=rag(25, .18, .08, 7 + s), sway=.3, folds=.006, fk=3.)
def low_stand():
    for s in (-1, 1): loft('body', [(s * .060, .58, 0), (s * .11, .35, .0), (s * .145, .14, -.01)], [.050, .060, .048], LIN, n=12); boot(s * .148, 0., -.012, s * .05, s)
    def skirt(u, v, a0, a1, off=0., flare=1.): a = a0 + (a1 - a0) * u; rx = .116 + .105 * v ** .8 * flare + off; rz = .094 + .060 * v ** .8 + off; return np.c_[np.sin(a) * rx, .610 - .470 * v, np.cos(a) * rz - .008]
    cloth('cloth', lambda u, v: skirt(u, v, -.10, 1.30, .008), 37, 26, 0, hem=rag(37, .17, .05, 1), sway=.35, folds=.005, fk=4.5); cloth('cloth', lambda u, v: skirt(u, v, -1.30, -.36, .006), 27, 26, 2, hem=rag(27, .15, .06, 2), sway=.35, folds=.005, fk=3.5); cloth('cloth', lambda u, v: skirt(u, v, 1.20, 5.10, .006), 61, 24, 2, hem=rag(61, .15, .05, 5), sway=.35, folds=.006, fk=8); cloth('cloth', lambda u, v: skirt(u, v * 1.05, 0, 2 * np.pi, -.008), 91, 22, 3, hem=rag(91, .16, .08, 3), sway=.5, folds=.006, fk=12)
    for i in range(25):
        for j in range(5):
            x = -.045 + (j - 2) * .0215; y = .585 - i * .0172; z = (.094 + .058 * ((.61 - y) / .47) ** .8) * np.sqrt(max(.1, 1 - (x / .2) ** 2)) - .002; c = A([x, y, z]); d = unit([0, -1, .12]); o = unit([x * 3, .1, 1]); X = A([1., 0, 0]); q = [c - X * .010, c + X * .010, c + X * .010 + d * .020 + o * .0042, c - X * .010 + d * .020 + o * .0042]; q += [k - o * .003 for k in q]; f_ = rng.uniform(.75, 1.3); add('body', q, [(0, 1, 2), (0, 2, 3), (3, 2, 6), (3, 6, 7), (0, 3, 7), (0, 7, 4), (1, 5, 6), (1, 6, 2)], [IRON * f_ * .8] * 2 + [IRON * 1.4 * f_ if rng.uniform() > .12 else ICE * .7] * 2 + [IRON * .4] * 4, flat=True, N=unit(A(q) - A(q).mean(0)))
    for a, L in ((-.95, .075), (-.75, .09), (-.62, .14), (-.45, .06), (.35, .11), (.62, .05), (.72, .075), (.88, .14), (2.2, .1), (3.0, .09), (3.9, .1), (4.5, .12)): p = skirt(A([.5]), A([.04]), a, a + 1e-4, .018)[0]; pend('body', p, L, rng.uniform(.012, .016))
    hang(lambda u, v: skirt(u, v, 0, 2 * np.pi), 70, 0, 1, .03, .10, None)

# ======== ЯСАН СЭНТИЙ. Зургийн пиксел -> нэгж: px(x, y, z)
K_ = .00106; BK = 1.27   # BK: нурууг нь эзэн багтахаар томруулсан
def px(x, y, z=0.): return A([x * K_, (980 - y) * K_, z])
def bk(x, y, z=0.): p = px(x, y, z); return A([p[0] * BK, .33 + (p[1] - .33) * BK, p[2]])
def bonec(P, lo=.0): P = A(P); return BONE * (.62 + .38 * ss(P[:, 1], .05, .5))[:, None]
def tusk(P, r0, r1, n=10, k=22, mid=1.10, col=None):   # хавирга: дундаа жаахан бүдүүн, үзүүр нь шовх, ан цавтай
    C = curve(P, k); u = np.linspace(0, 1, k); R = (r0 + (r1 - r0) * u) * (1 + (mid - 1) * np.sin(u * np.pi)) * (1 - ss(u, .90, 1.0) * .75); base = bonec(C) if col is None else np.tile(col, (k, 1)); base = base * (.78 + .30 * ss(u, 0, .5))[:, None] * rng.uniform(.88, 1.08, (k, 1)); loft('throne', C, R, base, n=n, wob=.055); return C, R
def femur(a, b, r, tw=0.):   # том яс: хоёр үзүүр нь булуутай
    a, b = A(a, float), A(b, float); d = unit(b - a); x = unit(np.cross(d, A([np.sin(tw), .1, np.cos(tw)]))); ops = [(cap(a, (a + b) / 2, r * 1.05, r * .80), 0, 1), (cap((a + b) / 2, b, r * .80, r * 1.1), .02, 1)]
    for p, e, q in ((a, -1, 1.28), (b, 1, 1.5)): ops += [(ell(p + x * r * .85 + d * e * r * .25, (r * q * .86,) * 3), r * .55, 1), (ell(p - x * r * .85 + d * e * r * .25, (r * q * .80,) * 3), r * .55, 1)]
    fn = body(ops); pad = r * 2.6; V, F, N = solid(fn, np.minimum(a, b) - pad, np.maximum(a, b) + pad, r * .36); add('throne', V, F, bonec(V) * (.50 + .50 * cave(fn, V, N, r * .5))[:, None] * (1 + .08 * np.sin(V @ d * 160 + 3 * np.sin(V @ x * 300)))[:, None], N=N)
def throne():
    global XF, WT
    XF = None; WT = {"root": 1.}; sp = -.235
    # чулуун суурь
    for ring, (r, h, n, yy) in enumerate([(1.0, .070, 23, 0.), (.80, .115, 17, 0.), (.60, .155, 11, 0.)]):
        for i in range(n):
            a = (i + rng.uniform(-.2, .2)) / n * 2 * np.pi; c = A([np.sin(a) * .415 * r, 0, np.cos(a) * .335 * r - .02]); w_ = .415 * r * np.pi / n * 1.12; H = h * rng.uniform(.82, 1.12); t = A([np.cos(a), 0, -np.sin(a)]); o = A([np.sin(a), 0, np.cos(a)]); V = A([c + t * x * w_ * rng.uniform(.84, 1.0) + o * z * .068 * rng.uniform(.8, 1.1) + A([0, y * H * (1 if y == 0 else rng.uniform(.90, 1.06)), 0]) for y in (0, 1) for x, z in ((-1, -1), (1, -1), (1, 1), (-1, 1))]); V[4:, [0, 2]] = V[4:, [0, 2]] * .93 + c[[0, 2]] * .07; F = [(4, 5, 6), (4, 6, 7), (0, 1, 5), (0, 5, 4), (1, 2, 6), (1, 6, 5), (2, 3, 7), (2, 7, 6), (3, 0, 4), (3, 4, 7)]; f_ = rng.uniform(.55, .85); add('throne', V, F, np.r_[np.tile(STONE * f_ * .6, (4, 1)), np.tile(STONE * f_ + ICE * .22 * (rng.uniform() > .45), (4, 1))], flat=True, N=V - c - A([0, H * .5, 0]))
    for i in range(46):   # суудлын доорх овоолсон чулуу
        a = rng.uniform(0, 2 * np.pi); y = rng.uniform(.10, .27); r = .24 - .28 * (y - .10) + rng.uniform(-.02, .02); V, F = ico(0); s = rng.uniform(.026, .046); V = V * (1 + rng.uniform(-.2, .2, len(V)))[:, None] * s; c = A([np.sin(a) * r, y, np.cos(a) * r * .72 - .05]); add('throne', V + c, F, STONE * rng.uniform(.35, .6), flat=True, N=V)
    V, F = ico(2); add('throne', V * A([.215, .30, .155]) + A([0, .02, -.055]), F, STONE * .25, N=V)
    # суудал: хөндлөн яс, үслэг
    for y, z, x in ((.262, .145, .215), (.268, .075, .20), (.262, .0, .20), (.262, -.08, .20)): loft('throne', [(-x, y, z), (0, y + .006, z), (x, y, z)], [.024, .020, .024], BONE * .72, n=9, wob=.04)
    for i in range(150): x, z = rng.uniform(-.165, .165), rng.uniform(-.14, .165); d = unit([x * 2 + rng.normal(0, .5), -.10, z * 2 + .5 + rng.normal(0, .5)]); p = A([x, .300 - .2 * max(0, abs(x) - .14), z]); lock('throne', [p, p + d * .03 + A([0, .012, 0]), p + d * .062 + A([0, -.006 - .05 * ss(z, .12, .17), 0])], rng.uniform(.009, .014), rgb(56, 52, 62), rgb(120, 114, 128), (0, 1, 0), k=4)
    V, F = ico(2); add('throne', V * A([.185, .030, .165]) + A([0, .280, .005]), F, rgb(40, 37, 45), N=V)
    # хөл яс
    for s in (-1, 1):
        femur((s * .215, .405, .135), (s * .262, .105, .215), .026, .4 * s); femur((s * .305, .30, .05), (s * .385, .095, .09), .020, 1.); femur((s * .060, .145, .175), (s * .225, .115, .235), .021, .3); femur((s * .175, .215, .165), (-s * .02, .205, .172), .019, .2); femur((s * .25, .33, -.16), (s * .36, .09, -.20), .022, 1.2); femur((s * .30, .20, .13), (s * .30, .125, -.17), .020, .1)
        for c, ax, r in (((s * .228, .320, .158), (s * .15, -1, .25), .033), ((s * .248, .205, .187), (s * .15, -1, .25), .027), ((s * .345, .20, .07), (s * .3, -1, .15), .024)): rope('throne', c, ax, r, 3, .0068)
        pend('throne', (s * .205, .215, .215), .045, .012); pend('throne', (s * .262, .30, .19), .07, .011)
    # нуруу
    ys = [60 + 47 * i for i in range(9)]; zz = lambda y: sp - .055 * ss(y, .45, .85) + .085 * ss(y, .95, 1.35)
    for i, y in enumerate(ys):
        r = .030 + .0026 * i; c = bk(0, y); c[2] = zz(c[1]); q = bk(0, y + 47); q[2] = zz(q[1]); d = q - c; loft('throne', [c, c + d * .10, c + d * .32, c + d * .62, c + d * .88, c + d * .97], [r * .80, r * 1.22, r * .92, r * .90, r * 1.30, r * .85], A([BONE * .55, BONE, BONE * .85, BONE * .82, BONE, BONE * .5]), n=12, wob=.05)
        for s in (-1, 1): loft('throne', curve([c + d * .35 + A([s * r * .6, 0, .004]), c + d * .30 + A([s * r * 1.7, .004, .012]), c + d * .20 + A([s * r * 2.3, .016, .016])], 5), [.016, .013, .0125, .013, .006], BONE * .9, n=7, wob=.06)
        loft('throne', curve([c + d * .4 - A([0, 0, r * .6]), c + d * .5 - A([0, .0, r * 2.2]), c + d * .8 - A([0, 0, r * 3.])], 5), [.015, .013, .011, .009, .004], BONE * .7, n=6)
    top = bk(0, 60); top[2] = zz(top[1])
    for s in (-1, 1): loft('throne', curve([top + A([s * .004, -.005, 0]), top + A([s * .018, .030, .010]), top + A([s * .012, .068, .022])], 6), [.019, .017, .014, .011, .008, .003], BONE, n=7)
    # хавирганууд: (нуруун дээрх y, хамгийн өргөн x, түүний y, үзүүр x, үзүүр y, урагшлах, бүдүүн)
    for y, ex, ey, tx, ty, fz, r in ((125, 86, 100, 76, 62, .05, .0125), (180, 136, 150, 148, 95, .09, .0165), (232, 176, 130, 66, 22, .14, .0200), (292, 214, 215, 205, 150, .15, .0185), (372, 232, 300, 212, 192, .18, .0200), (440, 262, 345, 262, 245, .20, .0205), (505, 255, 440, 290, 330, .18, .0200)):
        for s in (-1, 1):
            j = rng.uniform(-6, 6, 2); c = bk(s * 26, y + 8); z0 = zz(c[1]); P = [A([c[0], c[1], z0]), bk(s * ex * .55, y + 14, 0) + A([0, 0, z0 + .015]), bk(s * (ex * .93), (y + ey) / 2 + 12, 0) + A([0, 0, z0 + fz * .40]), bk(s * (ex + 6), ey - 10 + j[0], 0) + A([0, 0, z0 + fz * .75]), bk(s * (tx + 6 + j[1]), ty, 0) + A([0, 0, z0 + fz])]; C, R = tusk(P, r, r * .18, n=9, k=20)
            if y in (180, 232, 372): i = 13; rope('throne', C[i], C[i + 1] - C[i], R[i] * 1.15, 2, .0055); pend('throne', C[i] + A([0, -R[i], 0]), rng.uniform(.03, .08), .011)
    # хоёр том соёо: гавлын араас өргөгдөж, дээгүүр нь тэврэнэ
    for s in (-1, 1):
        C, R = tusk([px(s * 210, 545, .075), px(s * 232, 500, -.03), bk(s * 268, 440, -.135), bk(s * 322, 300, -.225), bk(s * 318, 190, -.235), bk(s * 262, 92, -.185), bk(s * 148, 26, -.085)], .041, .006, n=13, k=34, mid=1.12)
        for i in (6, 11, 16, 20, 25): rope('throne', C[i], C[i + 1] - C[i], R[i] * 1.04, 2 + i % 2, .0068)
        for i, L in ((11, .09), (12, .05), (16, .12), (17, .07), (20, .05), (21, .10)): pend('throne', C[i] + A([s * R[i] * .9, -.01, .01]), L, rng.uniform(.011, .014))
        tusk([px(s * 200, 560, -.04), bk(s * 222, 450, -.15), bk(s * 285, 300, -.19), bk(s * 268, 180, -.15), bk(s * 176, 78, -.05)], .031, .005, n=11, k=26); loft('throne', [px(s * 180, 560, -.02), px(s * 110, 528, -.15)], [.024, .020], BONE * .7, n=9, wob=.05)
    for s in (-1, 1): skull(s)
    # торгон нөмрөг (ихэнх нь эзний ард нуугдана), нурууны ноорхой
    drape = lambda u, v: np.c_[(u - .5) * .36 * (1 - .15 * v), .70 - .10 * (1 - (2 * u - 1) ** 2) * (1 - v) - .32 * v, np.full_like(u, -.150) + .012 * np.sin(u * 11)]; cloth('tcloth', drape, 33, 14, 2, hem=rag(33, .12, .07, 50), sway=.2, folds=.008, fk=4.)
    cloth('tcloth', lambda u, v: np.c_[(u - .5) * .185, .292 - .03 * v - .225 * v, .172 + .030 * ss(v, 0, .2) + 0 * u], 21, 12, 0, hem=rag(21, .15, .08, 51), sway=.25, folds=.005, fk=3.)
    for i in range(13): x = -.40 + .80 * i / 12; yt = .92 - .9 * x * x + rng.uniform(-.05, .05); W_ = rng.uniform(.045, .09); L = rng.uniform(.20, .42); cloth('tcloth', lambda u, v: np.c_[x + (u - .5) * W_ * (1 - .3 * v), yt - L * v + .02 * np.sin(u * 7), np.full_like(u, zz(yt) - .035 - .05 * (abs(x) > .2)) + .01 * np.sin(u * 9 + v * 4)], 9, 9, 3, hem=rag(9, .3, .2, 60 + i), sway=.7, folds=.004, fk=1.5, tint=1.7 if i % 2 else 1.1)
    for s in (-1, 1): cloth('tcloth', lambda u, v: np.c_[s * (.335 + .012 * np.sin(u * 8)) + 0 * v, .455 - .27 * v, -.065 + .095 * u], 13, 10, 1, hem=rag(13, .15, .1, 80 + s), sway=.3, folds=.004, fk=2.)
def skull(s):   # араатны гавал: түшлэг. Гар нь дээр нь тавигдана. Дотор тооцоо +x талд, дараа нь толин тусгал
    c = A([.270, .418, .172]); f = unit([.05, -.86, .46]); u = unit([0, .46, .86]); u = unit(u - f * (u @ f)); x = np.cross(u, f); W = lambda a, b, d: c + x * a + u * b + f * d
    ops = [(ell(W(0, -.010, -.006), (.060, .050, .056)), 0, 1), (cap(W(0, .004, .030), W(0, -.002, .150), .046, .027), .022, 1)]
    for k in (-1, 1): ops += [(ell(W(k * .040, .026, .018), (.026, .016, .016)), .010, 1), (cap(W(k * .058, .002, .020), W(k * .060, -.006, .062), .013, .012), .012, 1), (cap(W(k * .060, -.004, .060), W(k * .030, .004, .132), .012, .012), .010, 1), (ell(W(k * .042, .036, .048), (.0215, .044, .0225)), .004, -1)]
    ops += [(cap(W(0, .030, .168), W(0, .030, .250), .0150, .0175), .005, -1)]
    for k in (-1, 1): ops += [(cap(W(k * .0215, .006, .130), W(k * .0235, .008, .215), .0115, .0085), .007, 1), (cap(W(k * .0235, .008, .215), W(k * .0150, .012, .262), .0085, .0035), .004, 1)]
    ops += [(cap(W(0, .026, .060), W(0, .024, .140), .0170, .0115), .010, 1), (cap(W(0, .024, .140), W(0, .020, .196), .0110, .0030), .004, 1)]
    fn = body(ops); V, F, N = solid(fn, c - A([.10, .29, .09]), c + A([.11, .09, .20]), .0058); crack = .90 + .10 * np.sin(V[:, 0] * 260 + 5 * np.sin(V[:, 1] * 90)) ; col = BONE * (.16 + .84 * cave(fn, V, N, .020) ** 1.5)[:, None] * crack[:, None]; dk = np.minimum.reduce([ell(W(k * .042, .030, .048), (.0215, .040, .0225))(V) for k in (-1, 1)] + [cap(W(0, .024, .172), W(0, .024, .250), .0150, .0170)(V)]); col = col * (.10 + .90 * ss(dk, -.0035, .0015))[:, None]; G = A([s, 1, 1]); add('throne', V * G, F if s > 0 else F[:, ::-1], col, N=N * G)
    P = curve([W(.038, .000, -.020), W(.086, -.004, -.034), c + A([.126, .046, -.030]), c + A([.144, .096, -.028]), c + A([.130, .146, -.016])], 20) * G; R = np.linspace(.034, .005, 20) * (1 + .10 * (np.arange(20) % 2)); loft('throne', P, R, np.tile(HORN, (20, 1)) * (1 + .25 * (np.arange(20) % 2))[:, None], n=11, wob=.04); rope('throne', P[3], P[4] - P[3], .036, 3, .0068); rope('throne', P[12], P[13] - P[12], .019, 2, .0045)
    for i, L in ((3, .085), (4, .12), (8, .07)): pend('throne', P[i] + A([0, -.03, .01]), L, rng.uniform(.011, .014))

# ======== хээ (өөрөө зурсан): 0 урд хормой, 1 ханцуй, 2 ар тал, 3 доторлогоо
def hee(path):
    from PIL import Image, ImageDraw, ImageFilter
    S = 2048; im = Image.new('RGB', (S, S)); d = ImageDraw.Draw(im); r = np.random.RandomState(5); H = S // 2; ch = lambda c: tuple(int(x * 255) for x in np.clip(c, 0, 1)); G = ch(GOLD)
    def cloud(x, y, z, fl=1):
        for cx, cy, q in ((0, 0, 1.), (-.95 * fl, .25, .75), (.95 * fl, .30, .62), (-1.75 * fl, .55, .45)):
            a = np.linspace(0, 4.6 * np.pi, 90); k = np.linspace(1, .12, 90) * .62 * q * z; P = [(x + cx * z + np.cos(t) * w * fl, y + cy * z + np.sin(t) * w * .8) for t, w in zip(a, k)]; d.line(P, fill=G, width=max(3, int(z * .13)), joint='curve')
        P = [(x + (-1.9 + 3.6 * t) * z * fl, y + (.80 + .10 * np.sin(t * 9)) * z) for t in np.linspace(0, 1, 30)]; d.line(P, fill=G, width=int(z * .22), joint='curve')
    def knot(x, y, z):   # өлзий
        w = int(z * .15); g = z * .5
        for k in (-1, 0, 1):
            for L in ([(k * g, -1.5 * g), (k * g, 1.5 * g)], [(-1.5 * g, k * g), (1.5 * g, k * g)]): d.line([(x + (a - b) * .707, y + (a + b) * .707) for a, b in L], fill=G, width=w)
        for L in ([(-1, -1.5), (-1, -2), (0, -2), (0, -1.5)], [(1, 1.5), (1, 2), (0, 2), (0, 1.5)], [(-1.5, 1), (-2, 1), (-2, 0), (-1.5, 0)], [(1.5, -1), (2, -1), (2, 0), (1.5, 0)], [(-1.5, -1), (-1.5, -1.5), (-1, -1.5)], [(1.5, 1), (1.5, 1.5), (1, 1.5)], [(1, -1.5), (1.5, -1.5), (1.5, -1)], [(-1, 1.5), (-1.5, 1.5), (-1.5, 1)]): d.line([(x + (a * g - b * g) * .707, y + (a * g + b * g) * .707) for a, b in L], fill=G, width=w, joint='curve')
    def trim(x0, y0, x1, y1):   # угалзтай эмжээр
        v = y1 - y0 > x1 - x0; w = (x1 - x0) if v else (y1 - y0); L = (y1 - y0) if v else (x1 - x0); pt = lambda a, b: (x0 + b, y0 + a) if v else (x0 + a, y0 + b); d.rectangle([x0, y0, x1, y1], fill=ch(SILK * .8)); lw = max(3, w // 12); [d.line([pt(0, w * q), pt(L, w * q)], fill=G, width=lw) for q in (.08, .92)]; n = max(1, int(L / (w * .9)))
        for i in range(n): c = (i + .5) * L / n; a = np.linspace(0, 3.6 * np.pi, 50); k = np.linspace(.36, .05, 50) * w; d.line([pt(c + np.cos(t) * q * (1 if i % 2 else -1), w * .5 + np.sin(t) * q) for t, q in zip(a, k)], fill=G, width=lw)
    for t in range(4): x, y = t % 2 * H, t // 2 * H; d.rectangle([x, y, x + H, y + H], fill=ch(SILK if t < 3 else LIN))
    trim(0, 0, 90, H); trim(0, H - 200, H, H - 110); cloud(620, 330, 105); cloud(560, 800, 95, -1); knot(300, 560, 120); knot(820, 620, 100)
    trim(H, H - 150, S, H - 50); cloud(H + 300, 640, 90); cloud(H + 740, 560, 85, -1); cloud(H + 520, 330, 70)
    trim(0, S - 170, H, S - 80); trim(0, H, 80, S); knot(H // 2, H + 380, 130); cloud(330, H + 690, 95); cloud(740, H + 700, 95, -1); im = im.filter(ImageFilter.GaussianBlur(1.2)); a = np.asarray(im, float) / 255; yy, xx = np.mgrid[0:S, 0:S]; nz = Image.fromarray((r.uniform(0, 255, (S // 32, S // 32))).astype('uint8')).resize((S, S), Image.BICUBIC); nz = np.asarray(nz, float) / 255; fr = np.asarray(Image.fromarray((r.uniform(0, 255, (S // 5, S // 5))).astype('uint8')).resize((S, S), Image.BICUBIC), float) / 255
    a = a * (.74 + .42 * nz + .05 * np.sin(xx * .9) * np.sin(yy * .9))[..., None]; a = a * (1 - (fr > .93)[..., None] * .5) + ICE * ((fr > .93) * .5)[..., None]; Image.fromarray((np.clip(a, 0, 1) * 255).astype('uint8')).resize((1024, 1024), Image.LANCZOS).save(path, optimize=True)

def write(path):   # ясан холболттой тор (body, cloth, нүд) + ясгүй сэнтий (throne, tcloth)
    buf = bytearray(); views = []; acc = []; nodes = []; meshes = []; total = 0; names = list(BONES)
    def ac(a, ct, ty, mm=False, norm=False):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes)); buf.extend(a.tobytes()); q = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=ty)
        if norm: q['normalized'] = True
        if mm: q['min'] = a.min(0).tolist(); q['max'] = a.max(0).tolist()
        acc.append(q); return len(acc) - 1
    for i, n in enumerate(names): p, up_ = BONES[n]; o = A(BONES[up_][0]) if up_ else 0; nodes.append(dict(name=n, translation=[float(x) for x in A(p) - o]))
    for i, n in enumerate(names): kids = [j for j, k in enumerate(names) if BONES[k][1] == n]; nodes[i].update(dict(children=kids) if kids else {})
    ib = np.tile(np.eye(4), (len(names), 1, 1)); ib[:, 3, :3] = [-A(BONES[n][0]) for n in names]; skin = ac(ib.astype('<f4').reshape(-1, 16), 5126, 'MAT4'); roots = [0]
    for m in M:
        o = 0; F = []
        for x in M[m]: F.append(x[6] + o); o += len(x[0])
        V, N, C, S, U = [np.concatenate([x[i] for x in M[m]]) for i in range(5)]; F = np.concatenate(F); W = np.zeros((o, len(names))); i = 0
        for x in M[m]:
            for b, w in x[5].items(): W[i:i + len(x[0]), names.index(b)] = w
            i += len(x[0])
        jt = np.argsort(-W, axis=1)[:, :4]; wt = np.take_along_axis(W, jt, 1); wt /= wt.sum(1, keepdims=True); Q = np.round(np.c_[V * 2e4, N * 50, C * 255, S * 50, U * 4096, wt * 50, jt]).astype(np.int32); _, k, inv = np.unique(Q, axis=0, return_index=True, return_inverse=True); V, N, C, S, U, jt, wt = [x[k] for x in (V, N, C, S, U, jt, wt)]; F = inv.ravel()[F]; F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]; total += len(F)
        at = dict(POSITION=ac(V.astype('<f4'), 5126, 'VEC3', True), NORMAL=ac(unit(N).astype('<f4'), 5126, 'VEC3'), COLOR_0=ac(np.round(np.c_[C, np.clip(S, 0, 1)] * 255).astype('u1'), 5121, 'VEC4', norm=True))
        if 'cloth' in m: at['TEXCOORD_0'] = ac(U.astype('<f4'), 5126, 'VEC2')
        nd = dict(name=m, mesh=len(meshes))
        if m not in ('throne', 'tcloth'): at['JOINTS_0'] = ac(jt.astype('u1'), 5121, 'VEC4'); at['WEIGHTS_0'] = ac(wt.astype('<f4'), 5126, 'VEC4'); nd['skin'] = 0
        meshes.append(dict(name=m, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR'))])); roots.append(len(nodes)); nodes.append(nd); print(m, len(V), len(F), end='  ')
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=roots)], nodes=nodes, meshes=meshes, skins=[dict(joints=list(range(len(names))), inverseBindMatrices=skin, skeleton=0)], accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))]); js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf)); print('\nнийт', total, 'KB', os.path.getsize(path) // 1024)
if __name__ == '__main__':
    k = sys.argv[1] if len(sys.argv) > 1 else ''
    if k == 'hee': hee(sys.argv[2])
    elif k == 'zogs': lord(False); write(sys.argv[2])
    else: lord(True); throne(); write(sys.argv[1] if k else HERE + '/../env/ezen.glb'); print('EYES', [np.round(e, 4).tolist() for e in EYES]); print('AXIS', {n: np.round(v, 2).tolist() for n, v in AXIS.items()})
