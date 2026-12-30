#!/usr/bin/env python3
"""Дайснууд: Урт цагаан мангас (env/boss.glb), чулуун яст (env/yast.glb), шөнийн эрвээхэй (env/ervee.glb), мөөгөн могой (env/mogoi.glb).
Хэсэг бүр өөрийн тэнхлэгтэй (PIV), хөдөлгөөнийг game/foe/*.gd эргүүлж хийнэ. Зураггүй: өнгө нь цэгийн өнгө, COLOR.a = гэрэлтэх. Нэр нь _n-ээр төгссөн тор хар хүрээгүй.
Босс 1.0 өндөртэй, хэмжээг эзний 6 зургаас авсан (урд, хажуу, ар), тоглоомд томруулна. python3 game/tools/build_foes.py [boss yast ervee mogoi]"""
import sys, numpy as np
try: from skimage import measure
except ImportError: import tor as measure   # суугаагүй бол өөрийн тор гаргагч (tools/tor.py)
from scipy.interpolate import CubicSpline
import build_env as E
from build_env import sweep, ico, add, rgb
A = np.array; rng = np.random.RandomState(7)
def smooth(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def unit(v): v = A(v, float); return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)
# ---- зөөлөн нийлсэн биет: хэлбэрүүдийг нийлүүлж, торыг нь гаргана
def ell(c, r, tilt=0):
    c, r = A(c, float), A(r, float); a = np.radians(tilt); ca, sa = np.cos(a), np.sin(a)   # tilt: z тэнхлэгээр
    def f(p): q = p - c; q = np.stack([q[..., 0] * ca + q[..., 1] * sa, -q[..., 0] * sa + q[..., 1] * ca, q[..., 2]], -1); k0 = np.linalg.norm(q / r, axis=-1); k1 = np.linalg.norm(q / r ** 2, axis=-1) + 1e-9; return k0 * (k0 - 1) / k1
    return f
def cap(a, b, r0, r1=None):
    a, b = A(a, float), A(b, float); r1 = r0 if r1 is None else r1; d = b - a
    def f(p): t = np.clip(((p - a) @ d) / (d @ d), 0, 1); return np.linalg.norm(p - a - t[..., None] * d, axis=-1) - (r0 + (r1 - r0) * t)
    return f
def body(ops):   # ops: [(хэлбэр, зөөлрүүлэх, 1 нэмэх | -1 хасах)]
    def f(p):
        d = ops[0][0](p)
        for g, k, s in ops[1:]:
            e = g(p)
            if s > 0: h = np.clip(.5 + .5 * (e - d) / k, 0, 1); d = e * (1 - h) + d * h - k * h * (1 - h)
            else: h = np.clip(.5 - .5 * (e + d) / k, 0, 1); d = d * (1 - h) - e * h + k * h * (1 - h)
        return d
    return f
def both(L): return [(g, k, s) for w in L for g, k, s in ([w] if len(w) == 3 else [])]
def grad(f, p, e=.0015): return unit(np.stack([f(p + A(v) * e) - f(p - A(v) * e) for v in np.eye(3)], -1))
def solid(m, f, lo, hi, h, col, cave=.014, glow=0.):
    ax = [np.arange(l, u + h, h) for l, u in zip(lo, hi)]; g = np.stack(np.meshgrid(*ax, indexing='ij'), -1); V, F, _, _ = measure.marching_cubes(f(g), 0, spacing=(h,) * 3); V = V + A(lo); N = grad(f, V)
    x = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); q = (x * N[F].sum(1)).sum(1) < 0; F = np.where(q[:, None], F[:, ::-1], F); F = F[np.linalg.norm(x, axis=1) > 1e-10]
    c = col(V, N) if callable(col) else np.tile(col, (len(V), 1)); k = np.clip(f(V + N * cave) / cave, 0, 1); c = c * (.60 + .40 * smooth(k, .35, .95))[:, None]   # хонхор газар бараан
    add(m, V, F, c, sway=glow, N=N)
def lock(m, P, w, c0, c1, ctr=None, th=.45, n=5, k=6, nrm=None, soft=.55, fat=.35):   # үсний боодол: хавтгай, үзүүртэй
    P = A(P, float); t = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; t /= t[-1]; u = np.linspace(0, 1, k) ** .85; C = CubicSpline(t, P)(u) if len(P) > 2 else P[0] + (P[1] - P[0]) * u[:, None]; T = unit(np.gradient(C, axis=0)); o = unit(C - A(ctr)) if nrm is None else np.tile(unit(nrm), (k, 1)); X = unit(np.cross(T, o)); Z = np.cross(X, T)
    p = ((1 - fat) + fat * np.sin(np.clip(u / .75, 0, 1) * np.pi)) * (1 - u ** 2.2) + .02; a = np.arange(n) / n * 2 * np.pi; V = (C[:, None] + (np.cos(a)[None, :, None] * X[:, None] + np.sin(a)[None, :, None] * Z[:, None] * th) * (w * p)[:, None, None]).reshape(-1, 3); N = unit(V - np.repeat(C, n, 0)) * (1 - soft) + np.repeat(o, n, 0) * soft
    i, j = np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; F = np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]]; g = unit(V - np.repeat(C, n, 0)); f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); d = (f * g[F].sum(1)).sum(1) < 0; F = np.where(d[:, None], F[:, ::-1], F)
    s = rng.uniform(.90, 1.08); uu = np.repeat(u, n)[:, None]; c = (A(c0) * (1 - smooth(uu, 0, .75)) + A(c1) * smooth(uu, 0, .75)) * s; add(m, V, F, c * (1 - .10 * (np.sin(np.tile(a, k)) < -.3))[:, None], N=N)
def frame(ax, ref=(0, 0, 1)): y = unit(ax); x = unit(np.cross(y, A(ref, float))); return x, y, np.cross(x, y)
def loft(m, P, R, col, n=14, oval=1., ref=(0, 0, 1), caps=True, flat=False, wob=0.):   # тойрог огтлолтой биет; col өнгө эсвэл мөр бүрийн өнгө
    P = A(P, float); k = len(P); R = np.broadcast_to(A(R, float), (k,)); T = unit(np.gradient(P, axis=0)); a = np.arange(n) / n * 2 * np.pi; X = unit(np.cross(T, np.tile(A(ref, float), (k, 1)))); Z = np.cross(X, T); r = R[:, None] * (1 + wob * rng.uniform(-1, 1, (k, n))); V = (P[:, None] + (np.cos(a)[None, :, None] * X[:, None] + np.sin(a)[None, :, None] * Z[:, None] * oval) * r[..., None]).reshape(-1, 3); g = unit(V - np.repeat(P, n, 0))
    i, j = np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; F = np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]]; c = A(col, float); c = np.repeat(c, n, 0) if c.ndim == 2 else np.tile(c, (len(V), 1))
    if caps: V = np.r_[V, [P[0], P[-1]]]; g = np.r_[g, [-T[0], T[-1]]]; j = np.arange(n); q = (j + 1) % n; F = np.r_[F, np.c_[j, q, np.full(n, k * n)], np.c_[(k - 1) * n + q, (k - 1) * n + j, np.full(n, k * n + 1)]]; c = np.r_[c, [c[0], c[-1]]]
    f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); d = (f * g[F].sum(1)).sum(1) < 0; F = np.where(d[:, None], F[:, ::-1], F); add(m, V, F, c, flat=flat)
def stud(m, c, r, col, out=None, sub=0): V, F = ico(sub); add(m, V * r + A(c), F, A(col) * (1 + .15 * V[:, 1:2]), ctr=c)
def cuff(m, c, ax, r, L, num, w, flare=.6, rows=2, c0=None, c1=None, oval=1., ref=(0, 0, 1)):   # үслэг ханцуйвч: ax дагуу унжсан боодлууд
    x, y, z = frame(ax, ref); c = A(c, float); c0 = FUR0 if c0 is None else c0; c1 = FUR1 if c1 is None else c1; k = 5; loft(m, [c - y * L * .28, c - y * L * .12, c + y * L * .22, c + y * L * .5], [r * .80, r * 1.12, r * 1.14, r * .92], [c1 * .9, c1 * .85, c0, c0 * .8], n=10, oval=oval, ref=ref)
    for q in range(rows):
        for i in range(num):
            a = (i + .5 * q + rng.uniform(-.15, .15)) / num * 2 * np.pi; o = np.cos(a) * x + np.sin(a) * z * oval; s = c + y * L * (-.22 + .34 * q / max(1, rows - 1) * 1.) * 1.; l = L * rng.uniform(.62, .92); lock(m, [s + o * r * .92, s + o * r * (1.0 + flare * .32) + y * l * .45, s + o * r * (1.0 + flare * .5) + y * l], w, c0 if q else c0 * 1.08, c1, ctr=c, k=4, n=4, th=.5)
def tab(m, top, down, wid, L, col, edge, out, tip=.35, thick=.006, gem=True, bow=0.):   # арьсан хавтас: доод үзүүр нь шовх
    top, d, w, o = A(top, float), unit(down), unit(wid), unit(out); W = np.linalg.norm(wid); p2 = lambda x, y, e=0.: top + w * x * W + d * y * L + o * (e + bow * y * y)
    def slab(s, e, c, y0=0.): Q = [(-s, y0), (s, y0), (s * 1.04, 1 - tip - (1 - s) * .10), (0, 1 - (1 - s) * .16), (-s * 1.04, 1 - tip - (1 - s) * .10)]; V = A([p2(x, y, e + thick) for x, y in Q] + [p2(x, y, e - thick) for x, y in Q]); F = [(0, 1, 2), (0, 2, 4), (4, 2, 3), (5, 7, 6), (5, 9, 7), (9, 8, 7)] + [t for i in range(5) for t in ((i, (i + 1) % 5, i + 5), ((i + 1) % 5, (i + 1) % 5 + 5, i + 5))]; add(m, V, F, c, ctr=V.mean(0), flat=True)
    slab(1., 0., A(edge)); slab(.80, thick * .55, A(col) * rng.uniform(.9, 1.1))
    if gem: stud(m, p2(0, 1 - tip * .75, thick * 1.8), W * .20, GOLD)
def ribbon(m, f, uv, wd, o, x, y, n, col, off=.0022):   # гадаргуу дээр наасан зураас: uv цэгүүдийг n чиглэлээр буулгана
    uv = A(uv, float); T = unit(np.gradient(uv, axis=0)); S = np.c_[-T[:, 1], T[:, 0]]; wd = np.broadcast_to(A(wd, float), (len(uv),)); V = []
    for s in (-1, 0, 1):
        q = uv + S * (wd * s)[:, None]; p = A(o) + q[:, :1] * A(x) + q[:, 1:] * A(y) + A(n) * .12
        for _ in range(40): p = p - A(n) * np.clip(f(p), -.01, .02)[:, None] * .9
        V.append(p + grad(f, p) * off)
    k = len(uv); V = np.concatenate(V); i = np.arange(k - 1); F = np.concatenate([np.c_[a * k + i, a * k + i + 1, a * k + k + i] for a in (0, 1)] + [np.c_[a * k + i + 1, a * k + k + i + 1, a * k + k + i] for a in (0, 1)]); N = grad(f, V); x_ = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); q = (x_ * N[F].sum(1)).sum(1) < 0; add(m, V, np.where(q[:, None], F[:, ::-1], F), col, N=N)
SK1, SK0, HAIR1, HAIR0, FUR1, FUR0 = rgb(186, 170, 172), rgb(134, 116, 124), rgb(240, 236, 230), rgb(158, 150, 148), rgb(238, 222, 194), rgb(158, 134, 108)
LEA, LEA0, LEAE, GOLD, RED, TAT, WOOD, WOOD0, IRON, IRON1 = rgb(100, 62, 46), rgb(60, 37, 32), rgb(164, 108, 62), rgb(236, 178, 78), rgb(176, 50, 42), rgb(190, 54, 50), rgb(150, 100, 56), rgb(92, 58, 36), rgb(104, 106, 118), rgb(176, 180, 192)

# ---------------- Урт цагаан мангас
JB = dict(pelvis=(0, .56, 0), torso=(0, .59, 0), head=(0, .845, .035), jaw=(0, .892, .055), beard=(0, .862, .115), mane=(0, .915, .02), uarmL=(.172, .795, -.012), farmL=(.215, .632, -.004), thighL=(.088, .47, 0), shinL=(.148, .290, .004), footL=(.176, .078, -.014),
    capeL=(.13, .84, -.02), skF=(0, .575, .098), skB=(0, .575, -.092), skL=(.118, .575, 0), club=(-.236, .378, .014), handL=(.229, .452, .012))
def flipx(src, dst):   # зүүн хэсгийг толин тусгалаар баруун болгоно
    for s in ('', '_n'):
        if src + s in E.M: E.M[dst + s] = [(V * A([-1, 1, 1]), N * A([-1, 1, 1]), C.copy(), F[:, ::-1]) for V, N, C, F in E.M[src + s]]
def boss():
    E.M = {}
    def skin(V, N): k = smooth(N[:, 1] * .5 + .5, .1, .8)[:, None]; v = .5 + .5 * np.sin(V[:, 0] * 71 + np.sin(V[:, 1] * 53) * 2) * np.sin(V[:, 1] * 67 + V[:, 2] * 59); return (SK0 * (1 - k) + SK1 * k) * (1 - .10 * smooth(v, .55, .8))[:, None]
    pm = lambda f, k, s=1: [(f(1), k, s), (f(-1), k, s)]
    # их бие
    T = [(ell((0, .735, -.008), (.148, .118, .100)), 0, 1), (ell((0, .645, .004), (.124, .10, .090)), .04, 1), (ell((0, .55, 0), (.112, .07, .085)), .03, 1)] + pm(lambda s: cap((s * .02, .855, -.012), (s * .145, .815, -.015), .050, .044), .03) + pm(lambda s: ell((s * .066, .752, .062), (.074, .050, .046), s * 8), .010) + pm(lambda s: ell((s * .122, .70, -.026), (.042, .092, .058)), .02)
    for y, r in ((.692, .018), (.656, .018), (.620, .017)): T += pm(lambda s: ell((s * .028, y, .078), (.027, r, .020)), .007)
    T += pm(lambda s: ell((s * .088, .652, .052), (.030, .055, .036), s * -18), .014) + [(cap((0, .85, -.122), (0, .60, -.104), .011), .02, -1)] + pm(lambda s: ell((s * .06, .77, -.082), (.056, .070, .036)), .015) + [(cap((0, .80, 0), (0, .885, .035), .064, .050), .03, 1)]
    ft = body(T); solid('torso', ft, (-.21, .50, -.15), (.21, .905, .13), .0142, skin)
    for s in (1, -1): V, F = ico(1); add('torso_n', V * A([.010, .010, .006]) + A([s * .072, .737, .1085]), F, rgb(150, 92, 92), ctr=(s * .072, .737, .1085))
    for L in ([(-.10, .70), (-.02, .78)], [(.11, .80), (.055, .70)], [(.03, .69), (.085, .645)]): u = np.linspace(0, 1, 10); ribbon('torso_n', ft, A(L[0]) + (A(L[1]) - A(L[0])) * u[:, None], .0035 * np.sin(u * np.pi) + .0004, (0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1), rgb(150, 66, 66))   # сорви
    for L in ([(-.10, .78), (.05, .66)], [(.02, .74), (.10, .64)]): u = np.linspace(0, 1, 10); ribbon('torso_n', ft, A(L[0]) + (A(L[1]) - A(L[0])) * u[:, None], .004 * np.sin(u * np.pi) + .0004, (0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, -1), rgb(150, 66, 66))
    # мөрний үслэг нөмрөг: бүрхүүл + эгнэсэн боодлууд. Дунд хэсэг биед, хоёр тал нь гараа дагана
    def dome(a, r): sa, ca = np.sin(a), np.cos(a); y = .900 - .036 * r ** 2 - .022 * np.maximum(0, r - .75) * 4 * abs(sa) - (.050 * r if ca > 0 else .035 * r) * abs(ca); return A([sa * r * .262, y, -.026 + ca * r * (.128 if ca > 0 else .125)])
    for a0, a1, m in ((40, 128, 'capeL'), (124, 236, 'torso')):
        a = np.radians(np.linspace(a0, a1, 13)); r = np.linspace(.22, 1.06, 6); V = A([dome(x, y) for y in r for x in a]); i, j = np.meshgrid(np.arange(5), np.arange(12), indexing='ij'); i, j = i.ravel(), j.ravel(); F = np.r_[np.c_[i * 13 + j, i * 13 + j + 1, i * 13 + 13 + j], np.c_[i * 13 + j + 1, i * 13 + 14 + j, i * 13 + 13 + j]]; V = np.r_[V, V - A([0, .014, 0])]; add(m + '_n', V, np.r_[F, F[:, ::-1] + 78], np.r_[np.tile(FUR0 * 1.02, (78, 1)), np.tile(FUR0 * .55, (78, 1))], N=np.r_[np.tile([0, 1., 0], (78, 1)) + V[:78] * A([3, 0, 3]), np.tile([0, -1., 0], (78, 1))])
    for q, (r, num, L, w) in enumerate([(1.02, 44, .150, .023), (.80, 40, .120, .022), (.56, 32, .105, .021), (.32, 22, .095, .020)]):
        for i in range(num):
            a = 36 + (i + .5 * (q % 2) + rng.uniform(-.2, .2)) / num * 290; a_ = np.radians(a); back = max(0., -np.cos(a_)); m = 'capeL' if a < 126 else ('torso' if a < 234 else None)
            if m is None: continue
            p = dome(a_, r); o = unit(A([np.sin(a_), 0, np.cos(a_)])); l = L * (1 + (.62 * back if q == 0 else .40 * back) - (.42 if q == 0 else .25) * abs(np.sin(a_)) ** 3) * rng.uniform(.85, 1.12); front = max(0., np.cos(a_)); lock(m, [p - o * .02 + A([0, .010, 0]), p + o * (.024 + .012 * q) + A([0, -.012 - l * .22, 0]), p + o * (.030 + .010 * q + .012 * back) + A([0, -l, 0])], w * rng.uniform(.9, 1.15), FUR0, FUR1, ctr=(0, .74, -.02), k=5, th=.42)
    # гар: дал булчин, бугалга
    U = [(ell((.182, .782, -.012), (.064, .070, .066)), 0, 1), (cap((.186, .77, -.01), (.213, .64, -.004), .050, .043), .02, 1), (ell((.206, .705, .022), (.040, .052, .036)), .012, 1), (ell((.204, .700, -.040), (.038, .058, .034)), .012, 1), (ell((.234, .735, -.008), (.028, .050, .040)), .014, 1)]
    fu = body(U); solid('uarmL', fu, (.09, .57, -.10), (.29, .87, .08), .0135, skin)
    t = np.linspace(0, 1, 44); sp = lambda cx, cy, r, turn, s0, sg: [(cx + sg * r * (1 - q * .93) * np.cos(s0 + turn * 2 * np.pi * q), cy + r * (1 - q * .93) * np.sin(s0 + turn * 2 * np.pi * q)) for q in t]
    def tattoo(o, x, n):
        o = A(o, float); D = lambda uv, w: ribbon('uarmL_n', fu, uv, w, o, x, (0, 1, 0), n, TAT); D([(.033 * np.cos(q), .748 + .033 * np.sin(q)) for q in np.linspace(0, 2 * np.pi, 30)], .0052); D([(.016 * np.cos(q), .748 + .016 * np.sin(q)) for q in np.linspace(0, 2 * np.pi, 20)], .0048)
        D(sp(-.022, .688, .026, 2.0, 1.9, 1), .0055 * (1 - .3 * t)); u = np.linspace(0, 1, 18); D(np.c_[.034 - .046 * u + .018 * np.sin(u * 6), .716 - .058 * u], .0065 * np.sin(np.clip(u, .04, .98) * np.pi) + .0005); D(np.c_[.012 - .05 * u ** 1.5, .664 - .035 * u], .006 * (1 - u) + .0006)
    tattoo((.24, 0, -.004), (0, 0, 1), (.98, 0, .17)); 
    f_ = body([(cap((.215, .632, -.004), (.229, .470, .011), .044, .031), 0, 1), (ell((.229, .455, .012), (.028, .024, .028)), .012, 1)]); solid('farmL', f_, (.155, .42, -.06), (.285, .50, .075), .0084, skin, cave=.007)
    # атгасан гар: хуруунууд шийдмийн ишийг (z дагуу, GR радиустай) бүтэн тойрч атгана. Гар шийдэмтэйгээ хамт эргэдэг тул хэзээ ч салахгүй
    G_, GR = A([.236, .378, .014]), .0185; at_ = lambda a, r, z: G_ + A([np.cos(np.radians(a)) * r, np.sin(np.radians(a)) * r, z]); ff = [(ell((.229, .450, .012), (.027, .026, .028)), 0, 1), (ell((.234, .424, .014), (.027, .029, .040)), .016, 1), (cap((.262, .404, -.018), (.262, .404, .044), .013), .012, 1)]
    for z, q in ((-.022, .0108), (-.001, .0118), (.021, .0118), (.042, .0110)):
        P_ = [at_(a, GR + q * .92, z) for a in (62, 18, -28, -74, -122, -164)]; ff += [(cap(P_[i], P_[i + 1], q * (1 - .03 * i), q * (1 - .03 * (i + 1))), .0025, 1) for i in range(5)]
    P_ = [G_ + A([-.012, .044, .036]), at_(158, GR + .016, .050), at_(205, GR + .021, .052), at_(246, GR + .023, .046)]; ff += [(cap(P_[i], P_[i + 1], .0125 - .0008 * i, .0120 - .0008 * i), .004, 1) for i in range(3)]
    fh_ = body(ff); solid('handL', lambda q: np.maximum(fh_(q), GR * .97 - np.hypot(q[..., 0] - G_[0], q[..., 1] - G_[1])), (.180, .325, -.045), (.290, .485, .078), .0062, skin, cave=.007)
    ax = unit(A([.013, -.142, .014])); p = lambda q: A([.215, .632, -.004]) + ax * q
    loft('farmL', [p(-.012), p(.03), p(.10), p(.168)], [.052, .057, .050, .043], [LEA0] * 4, n=16)
    for q, r in ((.052, .0585), (.092, .055), (.132, .0505), (.164, .0475)):
        loft('farmL', [p(q - .015), p(q - .012), p(q + .012), p(q + .015)], [r - .004, r, r - .001, r - .006], [LEAE, LEA, LEA, LEAE], n=16); x, y, z = frame(ax)
        for i in range(9): a = i / 9 * 6.283 + q * 20; stud('farmL', p(q) + (np.cos(a) * x + np.sin(a) * z) * r, .0062, GOLD)
    cuff('farmL', p(.006), ax, .058, .072, 15, .0165)
    flipx('uarmL', 'uarmR'); flipx('farmL', 'farmR'); flipx('handL', 'handR'); flipx('capeL', 'capeR')
    # толгой
    C = A([0, .905, .070]); K = 1.18; h = lambda x, y, z: C + A([x, y, z]) * K; el = lambda c, r, t=0: ell(h(*c), A(r) * K, t); ca = lambda a, b, r0, r1=None: cap(h(*a), h(*b), r0 * K, (r1 or r0) * K)
    H = [(el((0, .010, -.012), (.050, .056, .056)), 0, 1), (el((0, -.012, .024), (.043, .046, .034)), .012, 1), (ca((-.034, .015, .046), (.034, .015, .046), .0125), .010, 1), (ca((0, .018, .052), (0, -.012, .069), .009, .0125), .007, 1)] + pm(lambda s: el((s * .013, -.016, .060), (.010, .008, .010)), .005) + pm(lambda s: el((s * .033, -.008, .040), (.017, .013, .016)), .008) + [(el((0, -.029, .046), (.031, .010, .020)), .008, 1)] + pm(lambda s: el((s * .019, .000, .066), (.012, .0065, .012)), .006, -1) + pm(lambda s: ca((s * .012, .036, .050), (s * .028, .030, .044), .004), .006)
    fh = body(H); solid('head', fh, h(-.066, -.046, -.074), h(.066, .074, .088), .0074, skin, cave=.008)
    for s in (1, -1):
        V, F = ico(2); add('head', V * A([.008, .022, .015]) * K + h(s * .052, -.002, -.006), F, SK1 * .92, ctr=h(s * .052, -.002, -.006))
        V, F = ico(1); add('head_n', V * A([.0105, .0068, .006]) * K + h(s * .0195, .0005, .0545), F, rgb(255, 118, 40), sway=.75, ctr=h(s * .0195, .0005, .0545)); add('head_n', V * A([.0042, .0052, .003]) * K + h(s * .0185, .0005, .0602), F, rgb(36, 8, 8), ctr=h(s * .0185, .0005, .0602))
        for i in range(5): b = h(s * (.008 + .009 * i), .019 + .0020 * i, .0585 - .0025 * i); lock('head', [b, b + A([s * .010, .012, .006]) * K, b + A([s * (.024 + .003 * i), .014 + .003 * i, -.004]) * K], .0085, HAIR0, HAIR1, ctr=h(0, 0, 0), k=4, n=4)   # хөмсөг
        u = np.linspace(0, 1, 8)
        for L in ([(s * .006, .046), (s * .026, .026)], [(s * .044, .006), (s * .026, -.020)], [(s * .034, .010), (s * .046, -.012)]): ribbon('head_n', fh, (A(L[0]) + (A(L[1]) - A(L[0])) * u[:, None]) * K, .003 * np.sin(u * np.pi) + .0003, C, (1, 0, 0), (0, 1, 0), (0, 0, 1), TAT)
        for i in range(3): b = h(s * (.008 + .010 * i), -.032, .058 - .004 * i); sweep('head', [b, b + A([0, -.009, .001]) * K], [.0042 * K, .0006], rgb(238, 212, 150), n=5)
        for i in range(4): b = h(s * (.012 + .008 * i), -.024 - .001 * i, .062 - .006 * i); lock('head', [b, b + A([s * .012, -.018, .006]) * K, b + A([s * (.018 + .003 * i), -.052 - .006 * i, -.004]) * K], .0095, HAIR0 * 1.1, HAIR1, ctr=h(0, -.02, 0), k=4, n=4)   # сахал
    add('head', *(lambda V, F: (V * A([.030, .012, .026]) * K + h(0, -.034, .030), F))(*ico(1)), rgb(74, 18, 22), ctr=h(0, -.034, .030))
    Q = [(el((0, -.052, .030), (.040, .014, .034)), 0, 1), (ca((-.022, -.045, .054), (.022, -.045, .054), .0095), .008, 1), (el((0, -.062, .050), (.020, .012, .016)), .010, 1)]; fj = body(Q); solid('jaw', fj, h(-.052, -.086, -.012), h(.052, -.030, .080), .0072, skin, cave=.007)
    for s in (1, -1):
        sweep('jaw', [h(s * .024, -.046, .058), h(s * .040, -.043, .072), h(s * .051, -.024, .076), h(s * .050, .000, .072), h(s * .043, .016, .068)], A([.0105, .0115, .0095, .006, .0008]) * K, [rgb(196, 150, 86), rgb(226, 190, 128), rgb(246, 226, 178), rgb(252, 240, 208), rgb(255, 250, 232)], n=8)
        for i in range(3): b = h(s * (.004 + .008 * i), -.040, .061 - .002 * i); sweep('jaw', [b, b + A([0, .010, .001]) * K], [.0040 * K, .0006], rgb(238, 212, 150), n=5)
    for q in range(3):   # сахал: эрүүнээс цээж хүртэл
        n = 9 + 2 * q
        for i in range(n): x = (i / (n - 1) - .5) * 2; b = h(x * .038, -.056 - .004 * (1 - x * x), .058 - .040 * x * x - .006 * q); l = (.078 + .055 * (1 - x * x) + .016 * (2 - q)) * rng.uniform(.88, 1.1); lock('beard', [b, b + A([x * .014, -l * .35, .020 - .006 * q]), b + A([x * .016, -l * .72, .012 - .006 * q]), b + A([x * .010, -l * 1.1, .010 - .006 * q])], .0135, HAIR0 * 1.05, HAIR1, ctr=h(0, -.07, -.02), k=5, n=5)
    for x, l in ((-.052, .150), (0, .172), (.052, .150)):   # гурван гэзэг, алтан ирмэг
        b = h(x * .72, -.066, .060 if x == 0 else .046); d = unit(A([x * .5, -1, .10 if x == 0 else .16])); N_ = 7
        for i in range(N_): c = b + d * l * (i + .5) / N_; V, F = ico(1); s = 1 if i % 2 else -1; add('beard', V * A([.0112, .0150, .0098]) * (1 - .25 * i / N_) + c + A([s * .0048, 0, .003]), F, (HAIR0 * (.5 - .5 * V[:, 1:2]) + HAIR1 * (.5 + .5 * V[:, 1:2])), ctr=c + A([s * .0048, 0, .003]))
        for i in (.80, 1.02): c = b + d * l * i; loft('beard', [c - d * .009, c - d * .006, c + d * .006, c + d * .009], [.009, .0128, .0128, .009], [GOLD * .8, GOLD, GOLD, GOLD * .7], n=9)
        for i in range(4): a = i * 1.57 + .4; o = A([np.cos(a), 0, np.sin(a)]); c = b + d * l * 1.05; lock('beard', [c, c + d * .022 + o * .009, c + d * .052], .0085, HAIR0, HAIR1, ctr=c + d * .02, k=4, n=4)
    # дэл: духнаас хойш самнасан, үзүүр нь салсан урт боодлууд
    hc = h(0, .006, -.016); add('head', *(lambda V, F: (V * A([.056, .061, .061]) * K + hc, F[~((V[F].mean(1)[:, 2] > .30) & (V[F].mean(1)[:, 1] < .72))]))(*ico(2)), HAIR0 * .9, N=ico(2)[0])
    def hl(az, el_, l, w, m, fall, up=.02, out=.10, k=6):   # угаасаа гавал дагаж босоод, хойш, доош унаж, үзүүр нь гадагш салбайна
        a, e = np.radians(az), np.radians(el_); d = A([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)]); b = hc + d * A([.052, .058, .056]) * K; bk = unit(A([np.sin(a) * .55, 0, min(-.25, np.cos(a) - .75)])); g = A([0, -1., 0]); o = unit(A([np.sin(a), .25, np.cos(a) * .3 - .5]))
        lock(m, [b - d * .008, b + d * .014 + bk * l * .30 + A([0, up, 0]) + g * fall * l * .06, b + d * .016 + bk * l * .62 + A([0, up * .8, 0]) + g * fall * l * .34 + o * l * out * .4, b + d * .010 + bk * l * .86 + g * fall * l * .74 + o * l * out * 1.5], w, HAIR0, HAIR1, ctr=hc + A([0, -.03, -.02]), k=k, n=5, th=.50, fat=.5)
    for az, el_, l, w in [(0, 64, .13, .017), (20, 56, .13, .017), (-20, 56, .13, .017), (40, 44, .14, .018), (-40, 44, .14, .018), (12, 78, .16, .019), (-12, 78, .16, .019), (56, 28, .14, .017), (-56, 28, .14, .017), (36, 68, .17, .019), (-36, 68, .17, .019)]: hl(az, el_, l * rng.uniform(.9, 1.15), w, 'head', .35, up=.040 if el_ > 60 else .026, out=.05)
    for el_, n, l, w, fall, out in [(74, 5, .19, .026, .42, .10), (48, 9, .22, .026, .72, .12), (20, 11, .23, .025, 1.05, .14), (-4, 11, .21, .024, 1.35, .15), (-24, 9, .19, .022, 1.6, .14)]:
        for i in range(n): az = 70 + (i + rng.uniform(-.25, .25)) / (n - 1) * 220; hl(az, el_ + rng.uniform(-8, 8), l * rng.uniform(.72, 1.25), w * rng.uniform(.9, 1.25), 'mane', fall * rng.uniform(.8, 1.15), up=rng.uniform(.006, .030) + (.022 if el_ > 40 else 0), out=out * rng.uniform(.3, 1.6))
    for i in range(9): x = (i / 8 - .5) * .15; lock('mane', [hc + A([x * .6, -.02, -.060]), hc + A([x * 1.1, -.085, -.125]), hc + A([x * 1.25, -.18, -.150]), hc + A([x * 1.1, -.275 + abs(x) * .55, -.140])], .024, HAIR0, HAIR1, ctr=(0, .75, -.02), k=7)   # нуруугаар унжсан
    for s in (1, -1):   # чихний урд сэвлэг, ар талын хоёр гэзэг
        for i in range(3): b = h(s * (.046 + .003 * i), .010 - .016 * i, .016 - .004 * i); lock('head', [b, b + A([s * .016, -.03, .004]), b + A([s * .020, -.085 - .01 * i, .004])], .0125, HAIR0, HAIR1, ctr=hc, k=5)
        b = hc + A([s * .040, -.055, -.150]); loft('mane', [b, b + A([0, -.022, -.004])], [.013, .013], RED * .8, n=8); [loft('mane', [b + A([0, -.004 - .010 * q, 0]), b + A([0, -.009 - .010 * q, 0])], [.0155, .0155], GOLD * .9, n=8) for q in range(2)]
    # бүс, банзал
    cuff('pelvis', (0, .618, 0), (0, -1, 0), .125, .046, 30, .0150, flare=.35, oval=.80); loft('pelvis', [(0, .470, 0), (0, .53, 0), (0, .60, 0)], [.080, .118, .126], LEA0, n=20, oval=.80)
    loft('pelvis', [(0, .606, 0), (0, .602, 0), (0, .556, 0), (0, .552, 0)], [.130, .137, .137, .130], [LEAE, LEA, LEA, LEAE], n=24, oval=.80); [loft('pelvis', [(0, y + .005, 0), (0, y - .005, 0)], [.1395, .1395], LEAE, n=24, oval=.80) for y in (.598, .560)]
    for i in range(18): a = i / 18 * 6.283; stud('pelvis', (np.cos(a) * .138, .579, np.sin(a) * .138 * .80), .0095 if i % 2 else .0065, GOLD)
    for s, y in ((1, .579), (-1, .579)):
        z = s * .112; loft('pelvis', [(0, y, z), (0, y, z + s * .010), (0, y, z + s * .014)], [.036, .036, .030], [GOLD * .75, GOLD, GOLD * .7], n=18, ref=(0, 1, 0)); V, F = ico(1); add('pelvis', V * A([.010, .010, .007]) + A([0, y, z + s * .015]), F, GOLD * 1.1, ctr=(0, y, z + s * .015))
        for i in range(8): a = i / 8 * 6.283; c = A([np.cos(a) * .020, y + np.sin(a) * .020, z + s * .0145]); V, F = ico(0); add('pelvis', V * A([.0085, .0075, .005]) + c, F, GOLD, ctr=c)
    def at(a, r=.128): return A([np.sin(a) * r, .566, np.cos(a) * r * .80])
    def panel(m, a, L, W, col, lay, gem=True, edge=None, tip=.30): a = np.radians(a); o = unit(A([np.sin(a), 0, np.cos(a) / .8])); t = np.cross(A([0, 1., 0]), o); tab(m, at(a, .124 + .007 * lay), A([o[0] * .36, -1, o[2] * .36]), t * W, L, col, LEAE if edge is None else edge, o, tip=tip, gem=gem)
    for m, a0, a1 in (('skF', -48, 48), ('skL', 42, 138), ('skB', 132, 228)):
        for q, (l, w) in enumerate([(.262, .025), (.200, .023)]):   # банзлын үслэг давхарга
            n = 9 - q
            for i in range(n):
                a = np.radians(a0 + (i + .5) / n * (a1 - a0)); mid = max(0., np.cos(a - np.radians((a0 + a1) / 2)) - .75) * 4; o = unit(A([np.sin(a), 0, np.cos(a)])); b = at(a, .108 + .008 * q); l_ = l * (.72 + .34 * (mid if m == 'skB' else (1 - mid) if m == 'skF' else .6)) * rng.uniform(.9, 1.1); lock(m, [b, b + o * .026 + A([0, -l_ * .5, 0]), b + o * .036 + A([0, -l_ * 1.12, 0])], w, FUR0, FUR1, ctr=(0, .50, 0), k=5)
    for a, L, lay in [(26, .165, 1), (-26, .165, 1), (40, .150, 0), (-40, .150, 0)]: panel('skF', a, L, .024, LEA, lay)
    for a, L, lay in [(54, .165, 1), (74, .175, 0), (92, .180, 1), (110, .185, 0), (127, .175, 1)]: panel('skL', a, L, .024, LEA, lay)
    for a, L, lay in [(143, .165, 0), (157, .185, 1), (203, .185, 1), (217, .165, 0)]: panel('skB', a, L, .024, LEA, lay)
    for m, a, k in (('skF', 0, 1.), ('skB', 180, .86)):   # урт хормойвч: улаан даавуу, арьсан хавтас
        panel(m, a, .325 * k, .034, RED * .85, -.4, gem=False, edge=RED * .55, tip=.16); panel(m, a, .255 * k, .032, LEA0 * 1.15, 1.2); panel(m, a, .135 * k, .034, LEA, 2.2); a_ = np.radians(a); o = A([0, 0, np.cos(a_)]); [stud(m, at(a_, .160) + A([0, -.150 * k - .03 * i, 0]) + o * .020, .0065, GOLD) for i in range(2)]
    for m, a in (('skF', 17), ('skF', -17), ('skF', 34), ('skF', -34), ('skL', 64), ('skL', 100), ('skB', 150), ('skB', 210)):   # алтан унжлага
        a_ = np.radians(a); o = unit(A([np.sin(a_), 0, np.cos(a_)])); b = at(a_, .142); l = .070 + .02 * (a % 3); sweep(m, [b, b + o * .010 + A([0, -l * .5, 0])], [.0035, .0035], GOLD * .8, n=4); V, F = ico(0); c = b + o * .014 + A([0, -l * .5 - .017, 0]); add(m, V * A([.0095, .018, .0095]) + c, F, GOLD, ctr=c); sweep(m, [c + A([0, -.016, 0]), c + A([0, -.040, 0])], [.0055, .0005], GOLD * .9, n=5)
    flipx('skL', 'skR')
    # хөл
    ft_ = body([(cap((.088, .47, 0), (.146, .30, .006), .078, .056), 0, 1), (ell((.112, .40, .030), (.056, .080, .046), -16), .015, 1), (ell((.098, .41, -.034), (.054, .075, .044), -16), .015, 1)]); solid('thighL', ft_, (0, .23, -.10), (.23, .56, .10), .0155, skin)
    sa = unit(A([.028, -.212, -.018])); p = lambda q: A([.148, .290, .004]) + sa * q
    loft('shinL', [p(-.02), p(.05), p(.10), p(.16), p(.21)], [.050, .058, .056, .046, .042], [LEA0] * 5, n=16)
    for i, (q, r) in enumerate([(.075, .0605), (.103, .0595), (.131, .0555), (.158, .0510)]):
        x, y, z = frame(sa); tl = unit(sa + x * (.16 if i % 2 else -.16)); loft('shinL', [p(q) - tl * .0135, p(q) - tl * .010, p(q) + tl * .010, p(q) + tl * .0135], [r - .005, r + .001, r + .001, r - .005], [LEAE, LEA, LEA, LEAE], n=16)
        for j in range(4): a = j / 4 * 6.283 + i; stud('shinL', p(q) + (np.cos(a) * x + np.sin(a) * z) * (r + .001), .0062, GOLD)
    cuff('shinL', p(.012), sa, .064, .088, 17, .0185); cuff('footL', A([.175, .096, -.012]), (0, -1, 0), .050, .060, 15, .0155)
    G = [(cap((.176, .085, -.018), (.178, .045, -.016), .038, .040), 0, 1), (ell((.178, .030, -.046), (.036, .032, .036)), .015, 1), (cap((.178, .046, -.010), (.186, .024, .070), .036, .028), .02, 1), (ell((.190, .020, .072), (.046, .022, .032)), .015, 1)]
    for i, (x, z, r) in enumerate([(.156, .114, .0175), (.180, .118, .0140), (.200, .112, .0130), (.217, .102, .0120), (.232, .089, .0115)]): G += [(cap((x * .5 + .095, .020, .075), (x, r * .98, z), r * .95, r), .006, 1)]
    fo = body(G); solid('footL', lambda q: np.maximum(fo(q), -q[..., 1]), (.11, -.012, -.10), (.265, .10, .145), .0098, skin, cave=.008)
    for x, z, r in [(.156, .114, .0175), (.180, .118, .0140), (.200, .112, .0130), (.217, .102, .0120), (.232, .089, .0115)]: V, F = ico(1); c = (x, r * 1.55, z + r * .50); add('footL_n', V * A([r * .66, r * .42, r * .62]) + A(c), F, rgb(226, 204, 176), ctr=c)
    for k in ('thigh', 'shin', 'foot'): flipx(k + 'L', k + 'R')
    # шийдэм: доошоо өргөсдөг мод, төмөр цагираг, өргөс. Гарын голоос доош
    o = A(JB['club']); L = [(.150, .020), (.143, .024), (.130, .024), (.122, .0165), (-.02, .0165), (-.12, .020), (-.22, .026), (-.32, .036), (-.42, .046), (-.50, .052), (-.535, .050), (-.565, .030), (-.585, .004)]; loft('club', [o + A([0, y, 0]) for y, r in L], [r for y, r in L], [WOOD0 * .9, WOOD, WOOD, WOOD0] + [WOOD * (.86 + .14 * (i % 2)) for i in range(9)], n=12, wob=.05, flat=True)
    for i, y in enumerate(np.arange(.112, -.050, -.014)): loft('club', [o + A([0, y + .005, 0]), o + A([0, y - .005, 0])], [.0190, .0190], LEA if i % 2 else LEA0, n=10)
    R_ = lambda y: np.interp(-y, [-l[0] for l in L], [l[1] for l in L])
    for i, y in enumerate((-.10, -.165, -.235, -.305, -.375, -.445, -.515)):
        r = R_(y); t_ = .0075 + .0012 * i; loft('club', [o + A([0, y + t_, 0]), o + A([0, y + t_ * .8, 0]), o + A([0, y - t_ * .8, 0]), o + A([0, y - t_, 0])], [r, r + .005, r + .005, r], [IRON * .8, IRON1 * .85, IRON, IRON * .7], n=12)
        if i >= 2:
            for j in range(6): a = j / 6 * 6.283 + i * .5; d = A([np.cos(a), .05, np.sin(a)]); q = o + A([0, y, 0]) + d * (r + .002); sweep('club', [q, q + d * (.022 + .0045 * (i - 2))], [.0098 + .0010 * i, .0006], [IRON, IRON1 * 1.15], n=6)
    P = dict(JB); [P.__setitem__(k[:-1] + 'R', (-P[k][0],) + tuple(P[k][1:])) for k in list(P) if k.endswith('L')]; save('boss', P)
def save(name, piv):
    for k in E.M: o = A(piv[k.replace('_n', '')], float); E.M[k] = [(V - o, N, C, F) for V, N, C, F in E.M[k]]
    n = sum(len(w[3]) for k in E.M for w in E.M[k]); E.write(E.OUT + name + '.glb', {k: piv[k.replace('_n', '')] for k in E.M}); print(name, 'нийт', n)

# ---------------- жижиг мангасууд (түр загвар, жинхэнэ хэмжээгээр)
def plates(m, n, r, size, half, seed):   # чулуун ялтсууд, завсраар нь гэрэл гийнэ
    g = np.random.RandomState(seed); r = A(r); k = np.arange(n) + .5; y = 1 - 2 * k / n * (.62 if half else 1); a = np.pi * (1 + 5 ** .5) * k; q = np.sqrt(np.maximum(0, 1 - y * y)); D = np.c_[np.cos(a) * q, y, np.sin(a) * q]
    V, F = ico(2); keep = F if not half else F[V[F].mean(1)[:, 1] > -.32]; add(m, V * r * .93, keep, rgb(60, 196, 180), sway=.55, ctr=(0, 0, 0))
    for d in D:
        V, F = ico(1); u = unit(d / r); x = unit(np.cross(u, A([.3, 1, .2]))); z = np.cross(x, u); s = size * g.uniform(.76, .98); P = V * (1 + g.uniform(-.13, .13, len(V)))[:, None]; P = (P[:, :1] * x * s + P[:, 1:2] * u * s * .52 + P[:, 2:] * z * s) + d * r * .96; up = np.clip(P[:, 1] / r[1], 0, 1)[:, None]; moss = (np.clip(d[1] - .45, 0, 1) * g.uniform(.4, 1.5)); c = rgb(168, 162, 164) * g.uniform(.84, 1.10) * (.78 + .26 * up); add(m, P, F, c * (1 - moss) + rgb(98, 138, 66) * moss, ctr=d * r * .9, flat=True)
PIV = dict(yast=dict(shell=(0, .27, -.02), ball=(0, .29, 0), body=(0, .20, 0), head=(0, .22, .20), tail=(0, .20, -.24), legFL=(.15, .15, .13), legFR=(-.15, .15, .13), legBL=(.16, .15, -.14), legBR=(-.16, .15, -.14)),
    ervee=dict(body=(0, .32, 0), wingL=(.045, .40, -.03), wingR=(-.045, .40, -.03), hindL=(.040, .32, -.04), hindR=(-.040, .32, -.04), tail=(0, .27, -.05)),
    mogoi=dict(s0=(0, -.10, 0), s1=(0, .06, 0), s2=(0, .20, 0), s3=(0, .33, 0), head=(0, .45, 0), jaw=(0, .47, .05), mound=(0, 0, 0)), zuil=dict(wave=(0, 0, 0), orb=(0, 0, 0), mound=(0, 0, 0), stone=(0, 0, 0)))
def yast():
    E.M = {}; pm = lambda f, k, s=1: [(f(1), k, s), (f(-1), k, s)]; B0, B1 = rgb(84, 66, 62), rgb(156, 124, 96); hide = lambda V, N: B0 * (1 - smooth(N[:, 1:2], -.6, .7)) + B1 * smooth(N[:, 1:2], -.6, .7)
    k0 = PIV['yast']; plates('shell', 25, (.265, .235, .290), .098, True, 3); E.M['shell'] = [(V + A(k0['shell']), N, C, F) for V, N, C, F in E.M['shell']]; plates('ball', 40, (.275, .275, .275), .100, False, 5); E.M['ball'] = [(V + A(k0['ball']), N, C, F) for V, N, C, F in E.M['ball']]
    solid('body', body([(ell((0, .20, -.01), (.225, .105, .250)), 0, 1)]), (-.25, .08, -.28), (.25, .32, .26), .034, hide)
    h = body([(ell((0, .235, .30), (.105, .095, .110)), 0, 1), (ell((0, .200, .395), (.078, .058, .060)), .04, 1), (cap((-.06, .285, .355), (.06, .285, .355), .026), .02, 1), (cap((0, .22, .12), (0, .23, .28), .085), .04, 1)] + pm(lambda s: ell((s * .050, .245, .400), (.026, .018, .022)), .01, -1)); solid('head', h, (-.13, .10, .06), (.13, .36, .48), .021, hide)
    for s in (1, -1):
        V, F = ico(1); add('head', V * A([.024, .020, .016]) + A([s * .052, .247, .384]), F, rgb(255, 214, 70), sway=1., ctr=(s * .052, .247, .384)); add('head_n', V * A([.008, .017, .008]) + A([s * .050, .247, .398]), F, rgb(30, 14, 16), ctr=(s * .050, .247, .398)); add('head_n', V * A([.010, .008, .008]) + A([s * .024, .222, .452]), F, rgb(40, 24, 26), ctr=(s * .024, .222, .452))
        sweep('head', [(s * .055, .165, .420), (s * .070, .185, .435), (s * .072, .215, .425)], [.015, .012, .002], rgb(246, 236, 210), n=5); sweep('head', [(s * .085, .300, .30), (s * .125, .345, .28), (s * .13, .395, .30)], [.028, .020, .003], [rgb(110, 106, 112), rgb(140, 136, 142), rgb(190, 186, 184)], n=6)
        for z, n_ in ((.13, 'legF'), (-.14, 'legB')):
            n_ += 'L' if s > 0 else 'R'; sweep(n_, [(s * .15, .17, z), (s * .175, .09, z + .01), (s * .175, .02, z + .01)], [.075, .060, .068], [B1, B1 * .9, B0], n=8); [sweep(n_, [(s * .175 + q * .036, .025, z + .055), (s * .175 + q * .038, .010, z + .100)], [.019, .003], rgb(230, 216, 190), n=5) for q in (-1, 0, 1)]
    u = np.linspace(-1, 1, 9); sweep('head_n', [(x * .055, .178 + .012 * x * x, .452 - .030 * x * x) for x in u], .006, rgb(40, 20, 24), n=5); sweep('tail', [(0, .20, -.24), (0, .17, -.34), (0, .19, -.42)], [.055, .035, .010], [B1, B0, B0]); [stud('tail', (0, .205 + .01 * i, -.30 - .045 * i), .026 - .004 * i, rgb(140, 136, 142)) for i in range(3)]
    save('yast', k0)
def ervee():
    E.M = {}; pm = lambda f, k, s=1: [(f(1), k, s), (f(-1), k, s)]; F0, F1 = rgb(70, 66, 118), rgb(196, 190, 226); fur = lambda V, N: F0 * (1 - smooth(N[:, 1:2], -.5, .8)) + F1 * smooth(N[:, 1:2], -.5, .8); k0 = PIV['ervee']
    solid('body', body([(ell((0, .36, 0), (.085, .092, .080)), 0, 1), (ell((0, .455, .045), (.068, .058, .062)), .02, 1)]), (-.11, .24, -.11), (.11, .54, .13), .020, fur); [loft('tail', [(0, .285 - .045 * i, -.045 - .018 * i), (0, .235 - .045 * i, -.068 - .018 * i)], [.066 - .011 * i, .052 - .011 * i], F1 * .95 if i % 2 else F0 * 1.15, n=9) for i in range(4)]
    for i in range(16): a = i / 16 * 6.283; o = A([np.cos(a), 0, np.sin(a)]); lock('body', [A([0, .415, .01]) + o * .055, A([0, .400, .01]) + o * .095, A([0, .345, .01]) + o * .112], .028, F1 * .8, rgb(236, 230, 246), ctr=(0, .38, 0), k=4, n=4)
    for s in (1, -1):
        V, F = ico(2); c = A([s * .036, .462, .088]); add('body', V * A([.034, .038, .026]) + c, F, rgb(255, 150, 50), sway=.9, ctr=c); add('body_n', V * A([.013, .024, .009]) + c + A([-s * .003, 0, .021]), F, rgb(36, 12, 30), ctr=c); L = [(s * .022, .505, .06), (s * .070, .575, .085), (s * .135, .600, .080), (s * .185, .580, .070)]; sweep('body', L, [.010, .008, .006, .002], F0 * 1.2, n=5); [sweep('body', [A(L[1]) * (1 - q) + A(L[2]) * q, A(L[1]) * (1 - q) + A(L[2]) * q + A([s * .01, e * .045 * (1 - .3 * q), .0])], [.006, .001], F1, n=4) for q in (0., .35, .7, 1.) for e in (1, -1)]
        sweep('body', [(s * .012, .418, .100), (s * .018, .395, .112)], [.010, .001], rgb(250, 244, 226), n=5); [sweep('body', [(s * .05, .33 - .03 * i, .055), (s * .09, .27 - .03 * i, .085), (s * .07, .21 - .03 * i, .080)], [.012, .010, .003], F0, n=5) for i in range(2)]
    def wing(m, o, d0, d1, R, spot, sr, seed):   # тойрог торон далавч: өнгө нь байрлалаас
        o = A(o, float); na, nr = 26, 9; a = np.radians(np.linspace(d0, d1, na)); q = np.linspace(0, 1, na); e = R * (.62 + .38 * np.sin(q * np.pi) ** .6) * (1 + .055 * np.sin(q * 34)) * (1 + .16 * np.cos((q - .30) * 4.)); r = np.linspace(0, 1, nr) ** .8; x = np.outer(r, np.cos(a) * e); y = np.outer(r, np.sin(a) * e); z = -.10 * (np.outer(r, np.ones(na))) ** 2 * R * 3 * .4; rr = np.outer(r, np.ones(na)); ds = np.hypot(x - spot[0], y - spot[1]); c = np.stack([np.interp(rr, [0, .35, .72, .84, .9, 1], [w[i] for w in (F1, rgb(116, 116, 190), rgb(62, 58, 126), rgb(40, 36, 86), rgb(150, 214, 220), rgb(226, 240, 240))]) for i in range(3)], -1); c = c * (1 - .16 * (np.sin(np.outer(np.ones(nr), a) * 26) > .6))[..., None]
        gl = np.zeros_like(rr)
        for lim, col, g in ((1.3, rgb(30, 22, 58), 0), (1., rgb(255, 170, 60), .8), (.62, rgb(180, 50, 60), .5), (.34, rgb(30, 12, 34), 0)): k = ds < sr * lim; c[k] = col; gl[k] = g
        V = np.stack([o[0] + x, o[1] + y, o[2] + z], -1).reshape(-1, 3); i, j = np.meshgrid(np.arange(nr - 1), np.arange(na - 1), indexing='ij'); i, j = i.ravel(), j.ravel(); F = np.r_[np.c_[i * na + j, i * na + na + j, i * na + j + 1], np.c_[i * na + j + 1, i * na + na + j, i * na + na + j + 1]]; f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])[:, 2] < 0; F = np.where(f[:, None], F[:, ::-1], F); n = len(V)
        add(m, np.r_[V + A([0, 0, .004]), V - A([0, 0, .004])], np.r_[F, F[:, ::-1] + n], np.r_[c.reshape(-1, 3), c.reshape(-1, 3) * .9], sway=np.r_[gl.ravel(), gl.ravel()], N=np.r_[np.tile([0, .5, 1.], (n, 1)), np.tile([0, .5, -1.], (n, 1))])
    wing('wingL', k0['wingL'], -14, 74, .50, (.235, .17), .070, 1); wing('hindL', k0['hindL'], -88, -4, .36, (.13, -.14), .050, 2); flipx('wingL', 'wingR'); flipx('hindL', 'hindR'); save('ervee', k0)
def lumps(m, L, col, seed, flat=True):
    g = np.random.RandomState(seed)
    for x, y, z, r in L: V, F = ico(1); add(m, V * (1 + g.uniform(-.2, .2, len(V)))[:, None] * r + A([x, y, z]), F, A(col) * g.uniform(.8, 1.15) * (.8 + .2 * V[:, 1:2]), ctr=(x, y, z), flat=flat)
def mogoi():
    E.M = {}; B0, B1, BE = rgb(136, 62, 54), rgb(206, 116, 70), rgb(246, 214, 160); k0 = PIV['mogoi']; ys = [-.10, .06, .20, .33, .45, .52]; R = [.105, .098, .088, .080, .074, .070]
    for i in range(4):   # үеүд: урд нь цайвар хэвлий
        n = 14; a = np.arange(n) / n * 2 * np.pi; y = np.linspace(ys[i] - .02, ys[i + 1] + .02, 5); w = np.interp(y, ys, R) * A([.93, 1.03, 1.05, 1.03, .93]); V = np.stack([np.outer(w, np.cos(a)), np.outer(y, np.ones(n)), np.outer(w, np.sin(a))], -1).reshape(-1, 3); ii, j = np.meshgrid(np.arange(4), np.arange(n), indexing='ij'); ii, j = ii.ravel(), j.ravel(); q = (j + 1) % n; F = np.r_[np.c_[ii * n + j, ii * n + n + j, ii * n + q], np.c_[ii * n + q, ii * n + n + j, ii * n + n + q]]; f = smooth(np.tile(np.sin(a), 5), .45, .62)[:, None]; b = (.82 + .18 * (np.repeat(np.arange(5), n) % 4 > 0))[:, None]; add('s%d' % i, V, F, ((B0 if i % 2 else B1) * (1 - f) + BE * f) * b, ctr=(0, (ys[i] + ys[i + 1]) / 2, 0))
        for s in (1, -1): sweep('s%d' % i, [(s * w[2] * .9, y[2], -.03), (s * (w[2] + .035), y[2] + .035, -.045)], [.018, .002], rgb(150, 220, 120), n=5)
    pm = lambda f, k, s=1: [(f(1), k, s), (f(-1), k, s)]; sk = lambda V, N: B0 * (1 - smooth(N[:, 1:2], -.6, .6)) + B1 * smooth(N[:, 1:2], -.6, .6)
    solid('head', body([(ell((0, .52, .02), (.088, .078, .092)), 0, 1), (ell((0, .505, .105), (.066, .034, .055)), .03, 1)] + pm(lambda s: ell((s * .045, .545, .105), (.026, .022, .024)), .01, -1)), (-.12, .42, -.10), (.12, .62, .18), .019, sk); solid('jaw', body([(ell((0, .462, .075), (.060, .022, .070)), 0, 1)]), (-.08, .42, -.02), (.08, .50, .16), .018, lambda V, N: np.tile(BE * .92, (len(V), 1))); add('head', *(lambda V, F: (V * A([.052, .020, .060]) + A([0, .480, .080]), F))(*ico(1)), rgb(92, 20, 34), ctr=(0, .48, .08))
    for s in (1, -1):
        V, F = ico(1); c = A([s * .046, .546, .092]); add('head', V * A([.023, .021, .018]) + c, F, rgb(190, 255, 120), sway=1., ctr=c); add('head_n', V * A([.006, .018, .008]) + c + A([0, 0, .014]), F, rgb(20, 30, 14), ctr=c); sweep('head', [(s * .036, .490, .142), (s * .034, .440, .146)], [.011, .001], rgb(250, 246, 230), n=5); sweep('jaw', [(s * .026, .470, .128), (s * .026, .498, .132)], [.008, .001], rgb(250, 246, 230), n=5)
    # мөөгний малгай: унжсан захтай, доороо гэрэлтэх судалтай
    n = 20; a = np.arange(n) / n * 2 * np.pi; pr = [(.03, .735), (.10, .722), (.165, .685), (.205, .630), (.214, .592), (.196, .580), (.120, .600), (.05, .605)]; V = np.concatenate([np.c_[np.cos(a) * r * (1 + .05 * np.sin(a * 5 + 1) * (r > .15)), np.full(n, y) - .016 * np.cos(a * 3) * (r > .15), np.sin(a) * r * (1 + .05 * np.sin(a * 5 + 1) * (r > .15)) - .015] for r, y in pr]); k = len(pr); ii, j = np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij'); ii, j = ii.ravel(), j.ravel(); q = (j + 1) % n; F = np.r_[np.c_[ii * n + j, ii * n + n + j, ii * n + q], np.c_[ii * n + q, ii * n + n + j, ii * n + n + q]]; V = np.r_[V, [[0, .738, -.015]]]; F = np.r_[F, np.c_[j[:n], q[:n], np.full(n, k * n)]]
    CP = [rgb(166, 58, 92), rgb(158, 52, 88), rgb(136, 42, 80), rgb(112, 34, 72), rgb(230, 180, 170), rgb(200, 232, 140), rgb(160, 200, 100), rgb(90, 60, 60)]; c = np.r_[np.repeat(A(CP), n, 0), [CP[0]]]; c[5 * n:7 * n][np.tile(np.arange(n) % 2 == 0, 2)] *= .7; g = np.zeros(len(V)); g[5 * n:7 * n] = .5; add('head', V, F, c, sway=g, ctr=(0, .635, -.015))
    for az, r, s in [(30, .10, .026), (100, .14, .030), (165, .09, .022), (215, .155, .028), (285, .12, .030), (340, .165, .022), (60, .172, .018)]: a_ = np.radians(az); y = np.interp(r, [.03, .10, .165, .205], [.735, .722, .685, .630]); V, F = ico(1); c = A([np.cos(a_) * r, y, np.sin(a_) * r - .015]); add('head', V * A([s, s * .45, s]) + c, F, rgb(214, 246, 160), sway=.35, ctr=c)
    lumps('mound', [(np.cos(a) * .17, .01, np.sin(a) * .17, .055 + .018 * (i % 3)) for i, a in enumerate(np.arange(11) / 11 * 6.283)], rgb(112, 76, 50), 4); save('mogoi', k0)
def zuil():   # тулааны жижиг зүйлс: газрын давалгаа, гэрэлт бөмбөлөг, шороон овгор
    E.M = {}; r = np.random.RandomState(2)
    for x, h, z in [(0, .34, 0), (-.11, .22, .05), (.10, .20, -.04), (.03, .16, .12), (-.05, .17, -.12)]: sweep('wave', [(x, -.05, z), (x + .02, h * .5, z), (x + .07, h, z)], [.075, .050, .004], [rgb(96, 70, 52), rgb(140, 112, 86), rgb(206, 184, 150)], n=6)
    lumps('wave', [(-.16, .02, .10, .045), (.15, .02, .12, .04), (-.2, .02, -.06, .05), (.0, .02, .2, .04)], rgb(112, 80, 54), 3); V, F = ico(2); add('orb', V * .095, F, rgb(255, 170, 70) * (.8 + .2 * V[:, 1:2]), sway=1., ctr=(0, 0, 0)); [sweep('orb', [d * .08, d * .13 + A([0, 0, -.05])], [.028, .002], rgb(190, 70, 120), n=5) for d in unit(r.normal(size=(12, 3)))]
    lumps('mound', [(np.cos(a) * q, .02 + .05 * (1 - q / .2), np.sin(a) * q * .8, .07) for q, k in ((0, 1), (.10, 5), (.19, 9)) for a in np.arange(k) / k * 6.283], rgb(118, 82, 54), 6); lumps('stone', [(0, 0, 0, .05)], rgb(150, 144, 138), 8); save('zuil', PIV['zuil'])
if __name__ == '__main__':
    for n in sys.argv[1:] or ['boss', 'yast', 'ervee', 'mogoi', 'zuil']: rng = np.random.RandomState(7); globals()[n]()
