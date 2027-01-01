#!/usr/bin/env python3
"""Ойн захаас харагдах уулын ам (env/uulam.glb): хоёр хадан хана (hana), дээрээс нь нурж буй чулуун хаалга (haalga), алтан сийлбэр (hee), доор нь тулж зогсох Савар (savar), асга чулуу (asga), газар (gazar).
Савар хэн болох нь 1-р бүлэгт танигдахгүй: эзний зургаас мөрлөсөн хүрээг (savar_hure.txt) зөөлөн товойлгож, road.gd араас нь гэрэлтэй хар сүүдэр болгоно. Сийлбэр: өлзий, алхан хээ, угалз.
Нэгж метр, төв нь Саварын хөл, +z тоглогч руу. COLOR.rgb өнгө, COLOR.a сүүдэр (хонхор газар бараан); gazar-т COLOR.a = тунгалаг. python3 tools/build_savar.py (numpy), дараа нь godot --headless --import"""
import os, json, struct, numpy as np
import build_ezen as Z, tor
from build_ezen import A, unit, ss, curve, rgb, ico, quads
rng = np.random.RandomState(21); HERE = os.path.dirname(os.path.abspath(__file__)); M = {}
def add(m, V, F, C, N=None, ao=1., flat=False):
    V, F = A(V, float), A(F, int); n = len(V); C = np.broadcast_to(A(C, float), (n, 3)); ao = np.broadcast_to(A(ao, float), (n,))
    if N is not None: N = unit(N); x = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); q = (x * N[F].sum(1)).sum(1) < 0; F = np.where(q[:, None], F[:, ::-1], F)
    f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])
    if flat: i = F.ravel(); V, C, ao = V[i], C[i], ao[i]; N = np.repeat(unit(f), 3, 0); F = np.arange(len(V)).reshape(-1, 3)
    elif N is None or n > 60:
        N = np.zeros((n, 3))
        for i in range(3): np.add.at(N, F[:, i], f)
    M.setdefault(m, []).append((V, unit(N), np.clip(C, 0, 1), np.clip(ao, 0, 1), F))
# ---- шуугиан
R_ = np.random.RandomState(4).uniform(0, 1, (64, 64, 64))
def n3(p): p = A(p, float); i = np.floor(p).astype(int); f = p - i; f = f * f * (3 - 2 * f); g = lambda a, b, c: R_[(i[..., 0] + a) % 64, (i[..., 1] + b) % 64, (i[..., 2] + c) % 64]; L = lambda a, b, t: a + (b - a) * t; return L(L(L(g(0, 0, 0), g(1, 0, 0), f[..., 0]), L(g(0, 1, 0), g(1, 1, 0), f[..., 0]), f[..., 1]), L(L(g(0, 0, 1), g(1, 0, 1), f[..., 0]), L(g(0, 1, 1), g(1, 1, 1), f[..., 0]), f[..., 1]), f[..., 2])
ridge = lambda p: 1 - 2 * np.abs(n3(p) - .5)
ROCK, ROCK1, MOSS, SNOW, GOLD = rgb(112, 116, 128), rgb(150, 146, 142), rgb(92, 112, 62), rgb(236, 240, 250), rgb(222, 166, 70)
# ---- хадан хана: дотор ирмэг нь хавцлын ам, гадагш намсана. u: 0 хавцлын гүн .. 1 гадна үзүүр
for s in (-1, 1):
    nu, nv = 74, 58; u = np.linspace(0, 1, nu); v = np.linspace(0, 1, nv); U, V_ = np.meshgrid(u, v); t = np.clip((U - .14) / .86, 0, 1); k = np.clip(U / .14, 0, 1)   # k: хавцал руу харсан тал
    inner = 3.55 + .55 * np.sin(V_ * 5 + s) + 1.9 * V_ ** 1.6; X = inner + t ** 1.15 * (30 - inner); q = np.random.RandomState(6 + s); px = [0, .06, .14, .22, .30, .42, .56, .74, 1.]; top = np.interp(t, px, [12.2, 14.6, 17.8 + s, 16.6, 17.4 - s * 1.2, 12.6, 10.2, 5.2, -.6]) + 1.5 * (ridge(np.stack([t * 21, t * 0 + 3 * s, t * 0], -1)) - .5) * (1 - t)
    Y0 = -.42 - .012 * np.maximum(X - 4, 0) ** 1.5; Y = Y0 + V_ * (top - Y0); D = -(1 - k) * 8.0 + 1.2 * t - 3.2 * V_ * (.35 + t); P = np.stack([X * .33, Y * .12, D * .1 + 9 * s], -1); wp_ = n3(P * .8 + 3) * 2.2; but = ridge(P * A([1, .55, 1]) + wp_[..., None] * A([.35, .1, 0])) * 2.3 + ridge(P * A([2.6, 1.1, 1]) + 5) * 1.0 + (n3(P * A([6.4, 5., 1]) + 9) - .5) * .9; lay = Y * .42 + n3(np.stack([X * .22, Y * .16, 0 * X], -1)) * 3.2; led = lay - np.floor(lay)   # босоо хавирга, жигд биш хэвтээ давхарга
    D = D + (but - 1.6) * k ** .5 * (1 - .5 * t) - .30 * ss(led, .45, 1.) * n3(np.stack([X * .5, Y * .5, 0 * X + 4], -1)) * 1.6; X = X + (1 - k) * (but - 1.6) * .35; W = np.stack([s * X, Y, D - .9], -1).reshape(-1, 3); F = quads(nv, nu, False)
    g = n3(W * .9) * .5 + n3(W * 2.7) * .5; c = ROCK + (ROCK1 - ROCK) * ss(g, .35, .75)[:, None]; c = c * (.80 + .30 * n3(W * A([.5, 2.6, .5])))[:, None]; N_ = None; ao = ss((but - .6).ravel(), .0, 1.9) * .5 + .5; ao = ao * (.45 + .55 * k.ravel()) * (.80 + .20 * ss(led.ravel(), .0, .25))
    Q = W.reshape(nv, nu, 3); nn = unit(np.cross(np.gradient(Q, axis=1), np.gradient(Q, axis=0))) * s; ny = nn[..., 1].ravel(); sn = ss(Y.ravel(), 10.5, 14.5) * ss(ny + .35 * (g - .5), .10, .42); ms = ss(Y.ravel(), 7.5, 1.) * ss(ny + .5 * (g - .5), .12, .5) * .75; c = c * (1 - ms[:, None]) + MOSS * ms[:, None]; c = c * (1 - sn[:, None]) + SNOW * sn[:, None]; add('hana', W, F, c, N=nn.reshape(-1, 3), ao=np.maximum(ao, sn * .9))
# ---- хаалга: өөрийн хавтгай дээрээ, дараа нь хазайлгана
TILT = np.radians(7.1); CEN = A([.10, 5.62, -.25]); HW, HH = 3.72, 3.18
def put(P): P = A(P, float); c, s = np.cos(TILT), np.sin(TILT); return np.stack([P[..., 0] * c - P[..., 1] * s, P[..., 0] * s + P[..., 1] * c, P[..., 2]], -1) + CEN
def spin(N): c, s = np.cos(TILT), np.sin(TILT); return np.stack([N[..., 0] * c - N[..., 1] * s, N[..., 0] * s + N[..., 1] * c, N[..., 2]], -1)
def face(x, y): e = np.minimum(HW - np.abs(x), HH - np.abs(y)); p = np.stack([x * .8, y * .8, 0 * x + 2], -1); inset = -.10 * (ss(e, .50, .58) - ss(e, 1.12, 1.20)); return (n3(p) - .5) * .14 + (n3(p * 3.1) - .5) * .05 - .34 * ss(e, .34, .0) ** 2 + inset
nu, nv = 62, 54; U, V_ = np.meshgrid(np.linspace(-1, 1, nu), np.linspace(-1, 1, nv)); jag = lambda a, k: (n3(np.stack([a * 2.1 + k * 7, a * 0 + k, a * 0], -1)) - .5) * .34 + (n3(np.stack([a * 6.3 + k, a * 0, a * 0 + k], -1)) - .5) * .16
xw = np.where(U > 0, HW + jag(V_ * HH, 1) * 1.1, HW + jag(V_ * HH, 2) * 1.1); yw = np.where(V_ > 0, HH + jag(U * HW, 3) * 1.5 + .30 * np.cos(U * 2.6), HH + jag(U * HW, 4) * .5); cut = lambda x, y, cx, cy, r: np.maximum(0, 1 - np.hypot((x - cx) / r, (y - cy) / r))   # эмтэрсэн булан
X, Y = U * xw, V_ * yw; cc = cut(U, V_, 1, 1, .42) * .9 + cut(U, V_, -1, 1, .30) * .9 + cut(U, V_, 1, -1, .16) * .4; X -= np.sign(U) * cc * .75 * np.abs(U); Y -= np.sign(V_) * cc * .9 * np.abs(V_); zf = face(X, Y) - cc * .25; W = np.stack([X, Y, zf], -1); F = quads(nv, nu, False)
def stone(W, ny=None): g = n3(W * 1.1 + 3) * .5 + n3(W * 3.3) * .5; c = ROCK + (ROCK1 - ROCK) * ss(g, .30, .75)[..., None]; return c * (.82 + .30 * n3(W * 7.))[..., None], g
c, g = stone(W); mo = np.clip(ss(V_, .45, 1.) * ss(g, .40, .62) + .8 * ss(V_, -.55, -1.) * ss(g, .5, .7) + .5 * ss(np.abs(U), .7, 1) * ss(g, .5, .7), 0, .85); c = c * (1 - mo[..., None]) + MOSS * mo[..., None]; e = np.minimum(HW - np.abs(X), HH - np.abs(Y)); ao = 1 - .35 * (ss(e, .42, .55) - ss(e, .62, .75)) - .25 * (ss(e, 1.0, 1.15) - ss(e, 1.2, 1.35)); add('haalga', put(W).reshape(-1, 3), F, c.reshape(-1, 3), N=np.tile(A([0, 0, 1.]), (nu * nv, 1)), ao=ao.ravel())
rim = np.r_[W[0], W[1:, -1], W[-1, ::-1][1:], W[::-1, 0][1:]]; k = 5; B = np.stack([rim * A([1 - .010 * i, 1 - .012 * i, 1]) + A([0, 0, -.42 * i]) + (A([0, 0, 0]) if i == 0 else rng.uniform(-.06, .06, (len(rim), 3))) for i in range(k)]); o = np.repeat((rim * A([1 / HW, 1 / HH, 0]))[None], k, 0); c, g = stone(B); up = (B[..., 1] > HH * .8)[..., None] * ss(g, .35, .6)[..., None] * .9; c = c * (1 - up) + MOSS * up; add('haalga', put(B).reshape(-1, 3), quads(k, len(rim)), c.reshape(-1, 3), N=spin(o).reshape(-1, 3), ao=np.repeat(np.linspace(1, .55, k), len(rim)) * np.where(o[..., 1].ravel() < -.9, .35, 1.)); add('haalga', put(B[-1]), [(0, i, i + 1) for i in range(1, len(rim) - 1)], ROCK * .4, N=np.tile(A([0, 0, -1.]), (len(rim), 1)), ao=.4)
# хагарал
def strip(m, P, w, c, lift=.02, ao=1., bev=0., drop=None):   # гадаргууг дагасан зурвас; bev: товойлт
    P = A(P, float); T = unit(np.gradient(P, axis=0)); S = np.c_[-T[:, 1], T[:, 0]]; w = np.broadcast_to(A(w, float), (len(P),))[:, None]; col = []; rows = [(-1, 0), (-.62, 1), (.62, 1), (1, 0)] if bev else [(-1, 0), (0, 0), (1, 0)]; V = []
    for a, h in rows: q = P + S * w * a; V.append(np.c_[q, face(q[:, 0], q[:, 1]) + lift + h * bev])
    n = len(P); V = np.stack(V, 1); nr = len(rows); F = quads(n, nr, False)
    if drop is not None: F = F[~np.isin(F.min(1) // nr, drop)]
    N = np.zeros((n, nr, 3)); N[..., 2] = 1
    if bev: N[:, 0, :2] = -S * 1.1; N[:, 3, :2] = S * 1.1; N[:, 0, 2] = N[:, 3, 2] = .6
    C = np.broadcast_to(A(c, float), (n, 3)) if A(c).ndim < 2 else c; M.setdefault(m, []).append((put(V).reshape(-1, 3), unit(spin(N)).reshape(-1, 3), np.clip(np.repeat(C, nr, 0), 0, 1), np.full(n * nr, ao), F))
for P, w in (([(1.1, HH), (.85, 2.2), (1.35, 1.5), (1.0, .7), (1.5, -.1), (1.35, -.7)], .060), ([(1.35, 1.5), (2.2, 1.15), (2.7, .4)], .035), ([(-HW, .6), (-2.9, .35), (-2.5, -.35), (-1.8, -.6), (-1.55, -1.3)], .050), ([(-2.5, -.35), (-2.75, -1.2), (-2.4, -1.9)], .030), ([(-.6, -HH), (-.35, -2.5), (-.7, -2.0)], .045), ([(1.0, .7), (.35, .35)], .028)):
    C_ = curve(P, 34); C_[1:-1] += rng.uniform(-.045, .045, (32, 2)); strip('haalga', C_, w * np.linspace(1, .12, 34) * rng.uniform(.7, 1.3, 34), rgb(20, 18, 22), .012, ao=.3)
# ---- алтан сийлбэр
def gold(P, w=.060, whole=False):
    P = A(P, float); D = [P[0]]
    for a, b in zip(P, P[1:]): n = max(1, int(np.linalg.norm(b - a) / .16)); D += [a + (b - a) * i / n for i in range(1, n + 1)]
    D = A(D); g = n3(np.c_[D * 1.3, np.full(len(D), 11.)]); c = GOLD * (.62 + .60 * ss(g, .25, .7))[:, None]; gone = None if whole else np.where(g < .165)[0]; strip('hee', D, w, c, .022, bev=.045, drop=gone)
def box(a, b, w): gold([(-a, -b), (a, -b), (a, b), (-a, b), (-a, -b)], w)
box(HW - .44, HH - .44, .050); box(HW - 1.24, HH - 1.24, .050)
def key(p, d, L, out, h=.50):   # цэвэр алхан хээ: П, эсрэг П ээлжилнэ, дэгээтэй
    d, o = A(d, float), A(out, float); n = max(1, round(L / .84)); s = L / n
    for i in range(n): b = A(p) + d * s * i; gold([b + d * s * x + o * h * y for x, y in ((.0, 0), (.0, 1), (.68, 1), (.68, .36), (.34, .36), (.34, .64))], .040); gold([b + d * s * x + o * h * y for x, y in ((.0, 0), (1., 0))], .040)
a, b = HW - .58, HH - .58; h = .48; key((-a + .52, -b), (1, 0), 2 * a - 1.04, (0, 1), h); key((a - .52, b), (-1, 0), 2 * a - 1.04, (0, -1), h); key((a, -b + .52), (0, 1), 2 * b - 1.04, (-1, 0), h); key((-a, b - .52), (0, -1), 2 * b - 1.04, (1, 0), h)
def knot(x, y, z, w):   # өлзий
    g = z * .5; r = lambda a, b: (x + (a * g - b * g) * .7071, y + (a * g + b * g) * .7071)
    for k in (-1, 0, 1): gold([r(k, -1.5), r(k, 1.5)], w, True); gold([r(-1.5, k), r(1.5, k)], w, True)
    for L in ([(-1, -1.5), (-1, -2), (0, -2), (0, -1.5)], [(1, 1.5), (1, 2), (0, 2), (0, 1.5)], [(-1.5, 1), (-2, 1), (-2, 0), (-1.5, 0)], [(1.5, -1), (2, -1), (2, 0), (1.5, 0)], [(-1.5, -1), (-1.5, -1.5), (-1, -1.5)], [(1.5, 1), (1.5, 1.5), (1, 1.5)], [(1, -1.5), (1.5, -1.5), (1.5, -1)], [(-1, 1.5), (-1.5, 1.5), (-1.5, 1)]): gold([r(*q) for q in L], w, True)
knot(0, 0, 1.02, .075)
for s in (-1, 1):   # хоёр талд нь эвэр угалз
    for q in (-1, 1): t = np.linspace(0, 3.5 * np.pi, 30); R = np.linspace(.46, .07, 30); gold(np.r_[[(s * 1.42, 0), (s * 1.50, q * .10)], np.c_[s * (1.88 - np.cos(t) * R), q * (.52 + np.sin(t) * R)]], .055, True)
# ---- Савар: хүрээгээ товойлгосон бие
S = np.loadtxt(HERE + '/savar_hure.txt') * 2.5; h = .05; x0, x1, y1 = S[:, 0].min() - .1, S[:, 0].max() + .1, S[:, 1].max() + .1; gx, gy = np.arange(x0, x1, h), np.arange(-.1, y1, h); PX, PY = np.meshgrid(gx, gy, indexing='ij'); P2 = np.stack([PX, PY], -1); dd = np.full(PX.shape, 1e9); ins = np.zeros(PX.shape, bool)
for a_, b_ in zip(S, np.roll(S, -1, 0)):
    d = b_ - a_; t = np.clip(((P2 - a_) @ d) / (d @ d + 1e-12), 0, 1); dd = np.minimum(dd, np.linalg.norm(P2 - a_ - t[..., None] * d, axis=-1)); c_ = (a_[1] > PY) != (b_[1] > PY); ins ^= c_ & (PX < (b_[0] - a_[0]) * (PY - a_[1]) / (b_[1] - a_[1] + 1e-12) + a_[0])
sd = np.where(ins, dd, -dd); gz = np.arange(-.72, .721, .08); th = np.sqrt(np.maximum(sd, 0) * .62); D = np.where(sd[..., None] > 0, np.abs(gz)[None, None] - th[..., None], np.maximum(-sd[..., None], np.abs(gz)[None, None] * .6 - sd[..., None])); V, F, _, _ = tor.marching_cubes(D, 0, spacing=(h, h, .08)); V = V + A([x0, -.1, -.72]); N = np.zeros_like(V); f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); q = (f * (V[F].mean(1) * A([0, 0, 1.]))).sum(1); F = F if q.sum() > 0 else F[:, ::-1]; add('savar', V + A([0, 0, -.45]), F, rgb(20, 20, 30))
# ---- асга: хөл доорх, хананы ёроол дахь унасан чулуу
def rock(c, r, col=1.): V, F = ico(1); V = V * (1 + np.random.RandomState(int(abs(c[0] * 997 + c[2] * 71)) % 9999).uniform(-.24, .24, len(V)))[:, None] * A([1, .72, .9]) * r; cc, g = stone(V + A(c)); mo = ss(V[:, 1] / r, .35, .6) * ss(g, .45, .6) * .7; cc = cc * (1 - mo[:, None]) + MOSS * mo[:, None]; add('asga', V + A(c), F, cc * col, flat=True, ao=np.clip(.55 + .5 * V[F.ravel()][:, 1] / r, .3, 1) if False else 1.)
gy_ = lambda x, z: -.10 - .034 * np.maximum(z, 0) ** 1.4 - .012 * np.maximum(np.abs(x) - 4, 0) ** 1.5 + .16 * (n3(np.stack([A(x) * .6, A(x) * 0, A(z) * .6], -1)) - .5)
for i in range(70):
    s = rng.choice((-1, 1)); near = i < 34; x = s * (rng.uniform(1.2, 3.6) if near else 3.2 + rng.exponential(1.8)); z = rng.uniform(-.6, 1.6) if near else rng.uniform(-.5, 2.6); r = (rng.uniform(.06, .20) if near else rng.uniform(.14, .62)) * (1 + .4 * (abs(x) > 3)); rock((x, float(gy_(x, z)) + r * .28, z), r)
for x, z, r in ((-2.75, .2, .42), (2.95, .3, .50), (-3.6, 1.0, .70), (3.9, .9, .62), (2.2, 1.1, .24), (-1.9, 1.0, .22)): rock((x, float(gy_(x, z)) + r * .3, z), r)
# ---- газар: хавцлын шалнаас урагш намсаж, зах нь уусна
gx, gz = np.linspace(-34, 34, 84), np.r_[np.linspace(-9, 0, 10), np.linspace(.5, 19, 30)]; PX, PZ = np.meshgrid(gx, gz); W = np.stack([PX, gy_(PX, PZ) + .25 * ss(np.abs(PX), 2.6, 4.2) * ss(PZ, 2., -.5), PZ], -1); g = n3(W * 1.4) * .6 + n3(W * 4.) * .4; path_ = ss(np.abs(PX + .15 * np.sin(PZ)), 1.9, .7); c = MOSS * 1.15 + (rgb(168, 132, 86) - MOSS * 1.15) * np.clip(path_ + ss(g, .5, .7) * .5, 0, 1)[..., None]; c = c * (.78 + .44 * g)[..., None]; al = ss(np.abs(PX), 33, 22) * ss(PZ, 18.5, 9.); add('gazar', W.reshape(-1, 3), quads(len(gz), len(gx), False), c.reshape(-1, 3), N=np.tile(A([0, 1., 0]), (PX.size, 1)), ao=al.ravel())
def write(path):
    buf = bytearray(); views = []; acc = []; nodes = []; meshes = []; total = 0
    def ac(a, ct, ty, mm=False, norm=False):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes)); buf.extend(a.tobytes()); q = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=ty)
        if norm: q['normalized'] = True
        if mm: q['min'] = a.min(0).tolist(); q['max'] = a.max(0).tolist()
        acc.append(q); return len(acc) - 1
    for m in M:
        o = 0; F = []
        for x in M[m]: F.append(x[4] + o); o += len(x[0])
        V, N, C, S_ = [np.concatenate([x[i] for x in M[m]]) for i in range(4)]; F = np.concatenate(F); total += len(F); at = dict(POSITION=ac(V.astype('<f4'), 5126, 'VEC3', True), NORMAL=ac(unit(N).astype('<f4'), 5126, 'VEC3'), COLOR_0=ac(np.round(np.c_[C, S_] * 255).astype('u1'), 5121, 'VEC4', norm=True)); meshes.append(dict(name=m, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR'))])); nodes.append(dict(name=m, mesh=len(meshes) - 1)); print(m, len(V), len(F), end='  ')
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))]); js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf)); print('\nнийт', total, 'KB', os.path.getsize(path) // 1024)
if __name__ == '__main__': write(HERE + '/../env/uulam.glb')
