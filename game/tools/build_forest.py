#!/usr/bin/env python3
"""Ойн том талбай: модны загварууд (game/env/forest.glb), газрын зураглал (game/env/forest.bin).
Модыг эзний зургаар (zurag_12-26, 6 мод). Газрын өндөр, зам, горхи, ургамлын байрлал бүгд энд: талбайг өөрчлөх бол PATHS, GLADE, HILLS, STREAM-ийг зас.
python3 game/tools/build_forest.py  (numpy, pillow, scipy). Дараа нь godot --headless --import"""
import numpy as np, struct, re, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_env as E
from build_env import add, sweep, ico, rgb, A
E.M.clear(); OUT = E.OUT; UP = A([0, 1., 0]); mix = lambda a, b, t: a * (1 - t) + b * t
# ---------------------------------------------------------------- загварууд
def spray(m, P0, az, L, W, lift, droop, g0, g1, f=3, sway=.5, thick=.10):
    """Хуруу шиг салаалсан навчит мөчир: дээд тал нь цайвар, доод тал нь бараан"""
    d = A([np.cos(az), 0, np.sin(az)]); s = A([-d[2], 0, d[0]]); P0 = A(P0, float); at = lambda t: P0 + d * L * t + UP * (lift * t - droop * t * t); wid = lambda t: W * (np.sin(np.pi * np.clip(t, 0, 1) ** .75) * .85 + .15)
    side = []
    for i in range(f):
        t = .22 + .62 * i / max(f - 1, 1) if f > 1 else .55; side.append((t + .10, wid(t), 1))
        if i < f - 1: t2 = t + .31 / (f - 1); side.append((t2 + .02, wid(t2) * .56, 0))
    R = [(0, .02, 0)] + side; rim = [at(t) + s * w - UP * (.05 + .16 * w * k) for t, w, k in R] + [at(1.08) - UP * .05] + [at(t) - s * w - UP * (.05 + .16 * w * k) for t, w, k in R[::-1]]; kk = [k for _, _, k in R] + [1] + [k for _, _, k in R[::-1]]; tt = [t for t, _, _ in R] + [1.] + [t for t, _, _ in R[::-1]]
    sp = [0., .5, .92] if f > 1 else [.45]; S = [at(t) + UP * thick * (1 - .6 * t) for t in sp]; n = len(rim); V = rim + S + [at(.5) - UP * .06]; c = [mix(g0, g1, 1.05 if k else .06) for k in kk] + [mix(g0, g1, x) * y for x, y in ([(0, .72), (.50, 1), (.86, 1)] if f > 1 else [(.55, .95)])] + [g0 * .42]; F = []
    own = [int(np.argmin([abs(t - q) for q in sp])) for t in tt]
    for i in range(n - 1):
        F.append((i, i + 1, n + own[i]));
        if own[i] != own[i + 1]: F.append((n + own[i], i + 1, n + own[i + 1]))
    V = A(V); F = A(F); f_ = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); F = np.where(f_[:, 1:2] < 0, F[:, ::-1], F); mid = at(.5); N = (V - mid) * A([1., .3, 1.]) / max(L, .1) * 1.1 + UP * .62 + d * .25; N[-1] = -UP
    add(m, V[:-1], F, A(c)[:-1], sway=sway, N=N[:-1]); i = np.arange(n - 1); B = np.c_[i, i + 1, np.full(n - 1, n)]; V2 = np.r_[V[:n], V[-1:]]; f_ = np.cross(V2[B[:, 1]] - V2[B[:, 0]], V2[B[:, 2]] - V2[B[:, 0]]); B = np.where(f_[:, 1:2] > 0, B[:, ::-1], B); add(m, V2, B, np.r_[np.tile(g0 * .55, (n, 1)), [g0 * .40]], sway=sway, N=np.r_[N[:n] * A([1, 0, 1]) - UP * .5, [-UP]])
def clump(m, c, R, h, seed, g0, g1, k=8, sway=.5):
    """Дугуй, захдаа сэрвээтэй навчны багц (хус, өвөг мод)"""
    r = np.random.RandomState(seed); a0 = r.uniform(0, 6); a = a0 + np.arange(k) / k * 2 * np.pi; b = a0 + np.arange(2 * k) / (2 * k) * 2 * np.pi; o = np.arange(2 * k) % 2; c = A(c, float); w = r.uniform(.9, 1.1, k)
    mid = np.c_[np.cos(a) * R * .66 * w, h * r.uniform(.66, .84, k), np.sin(a) * R * .66 * w]; q = R * np.where(o == 0, 1., .80) * r.uniform(.94, 1.06, 2 * k); rim = np.c_[np.cos(b) * q, np.where(o == 0, -.06, .08) * h * 1.6, np.sin(b) * q]; V = np.r_[mid, rim, [[0, h, 0]], [[0, -.34 * h, 0]]]
    i = np.arange(k); j = (i + 1) % k; F = np.r_[np.c_[i, j, np.full(k, 3 * k)], np.c_[k + 2 * i, k + 2 * i + 1, i], np.c_[k + 2 * i + 1, j, i], np.c_[k + 2 * i + 1, k + 2 * j, j]]; e = np.arange(2 * k); B = np.c_[k + e, k + (e + 1) % (2 * k), np.full(2 * k, 3 * k + 1)]
    C = np.r_[[mix(g0, g1, x) for x in r.uniform(.45, 1.0, k)], [mix(g0, g1, .55 if x == 0 else .05) for x in o], [g1 * 1.04], [g0 * .45]]; N = V * A([1, 1.1, 1]); N = N / np.linalg.norm(N, axis=1, keepdims=True) + UP * .25
    add(m, V + c, F, C, sway=sway, N=N, ctr=c); add(m, V + c, B, np.where((np.arange(len(V)) < 3 * k)[:, None], g0 * .62, C), sway=sway, N=N * A([1, 0, 1]) - UP * .55, ctr=c)
def bole(m, P, R, c, n=7, flare=1.7, seed=0, sway=0., marks=0):
    """Иш: ёроолдоо үндэс шиг тэлсэн, босоо зураастай"""
    P = A(P, float); k = len(P); a = np.arange(n) / n * 2 * np.pi; r = np.random.RandomState(seed); V = []; C = []
    for i in range(k):
        q = R[i] * (1 + (flare - 1) * (1 if i == 0 else 0) * (.55 + .45 * (np.arange(n) % 2 == 0))); V.append(P[i] + np.c_[np.cos(a) * q, np.zeros(n), np.sin(a) * q]); C.append(c * np.where(np.arange(n) % 2 == 0, 1.10, .74)[:, None] * (.82 if i == 0 else 1.))
    i, j = np.meshgrid(np.arange(k - 1), np.arange(n), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % n; add(m, np.concatenate(V), np.r_[np.c_[i * n + j, i * n + n + j, i * n + q], np.c_[i * n + q, i * n + n + j, i * n + n + q]], np.concatenate(C), sway=np.repeat(np.linspace(0, sway, k), n))
    for _ in range(marks):   # хусны хар толбо
        t = r.uniform(.12, .85); p = A([np.interp(t * (k - 1), np.arange(k), P[:, z]) for z in range(3)]); rr = np.interp(t * (k - 1), np.arange(k), R) * 1.02; x = r.uniform(0, 6.28); w = r.uniform(.35, .65); y = r.uniform(.018, .034)
        V_ = A([p + A([np.cos(x + s * w), 0, np.sin(x + s * w)]) * rr * (1.03 if s else 1.06) + UP * u for s, u in ((-1, 0), (0, y), (1, 0), (0, -y))]); add(m, V_, [(0, 1, 2), (0, 2, 3)], rgb(46, 40, 38), ctr=p, N=np.tile(A([np.cos(x), .1, np.sin(x)]), (4, 1)))
BARK = rgb(134, 82, 46)
def conifer(m, H, lo, tiers, per, L, W, lift, droop, g0, g1, seed, top=.5, gap=0., stick=0, trunk_r=.12, wob=.0):
    hi = m.endswith('_lo'); r = np.random.RandomState(seed); bole(m, [(0, -.15, 0), (0, .22, 0), (wob, H * .5, wob * .5), (0, H * .93, 0)], [trunk_r, trunk_r * .92, trunk_r * .62, .02], BARK, n=5 if hi else 7, sway=.3)
    for t in range(tiers):
        f = t / max(tiers - 1, 1); y = lo + (H * .90 - lo) * f ** .95; k = max(3, int(round(per * (1 - .45 * f)))); a0 = r.uniform(0, 6)
        for i in range(k):
            l = L * ((1 - f) ** .8 * (1 - top * .3) + .20) * r.uniform(.82, 1.12); a = a0 + (i + r.uniform(-.18, .18) * (1 + gap)) / k * 2 * np.pi
            if r.rand() < gap * .55: continue
            tone = r.uniform(.86, 1.08); y1 = y + r.uniform(-.06, .06) * (1 + gap); spray(m, (np.cos(a) * .04 + (np.cos(a) * l * .18 if gap else 0), y1, np.sin(a) * .04 + (np.sin(a) * l * .18 if gap else 0)), a, l, W * (l / L) ** .6 * (1.3 if hi else 1), lift * l, droop * l, g0 * tone, g1 * tone, f=1 if hi else 4 if l > .62 and gap == 0 else 3 if l > .42 else 2, sway=.25 + .5 * f)
            if stick and not hi and i % 2 == 0 and f < .9: d = A([np.cos(a), 0, np.sin(a)]); sweep(m, [A([0, y1 - .10, 0]), d * l * .28 + UP * (y1 - .04), d * l * .55 + UP * (y1 + lift * l * .5)], [.032, .024, .01], BARK * .8, n=4)
    spray(m, (0, H * .86, 0), r.uniform(0, 6), .04, .10, 0, 0, g0, g1, f=1); V, F = ico(0); add(m, V * A([.09, .26, .09]) + UP * (H * .95), F, mix(g0, g1, .8), sway=.8, ctr=(0, H * .95, 0))
    if stick and not hi:   # доод хатуу мөчрүүд
        for i in range(2): a = r.uniform(0, 6); y = lo * r.uniform(.55, .9); d = A([np.cos(a), 0, np.sin(a)]); sweep(m, [UP * y, d * .16 + UP * (y + .02), d * .26 + UP * (y + .10)], [.026, .018, .006], BARK * .85, n=4)
SP0, SP1 = rgb(14, 74, 66), rgb(104, 176, 52); PN0, PN1 = rgb(16, 72, 58), rgb(66, 146, 62); YL0, YL1 = rgb(176, 104, 14), rgb(255, 208, 44); GL0, GL1 = rgb(84, 122, 20), rgb(190, 212, 52)
for s in ('', '_lo'):
    conifer('pine' + s, 3.9, .72, 6 if not s else 5, 7 if not s else 5, 1.12, .36, -.12, .30, SP0, SP1, 3, trunk_r=.15)
    conifer('scots' + s, 4.3, 1.55, 5, 5 if not s else 4, 1.05, .44, .10, .10, PN0, PN1, 8, gap=.45, stick=1, trunk_r=.15, wob=.07)
    conifer('larchy' + s, 3.7, .95, 6 if not s else 5, 5 if not s else 4, 1.10, .34, -.10, -.16, YL0, YL1, 5, gap=.2, stick=1, trunk_r=.12)
    conifer('larchg' + s, 3.8, .95, 6 if not s else 5, 5 if not s else 4, 1.08, .34, -.10, -.14, GL0, GL1, 6, gap=.2, stick=1, trunk_r=.12)
BI0, BI1 = rgb(34, 104, 44), rgb(150, 206, 62); WH = rgb(236, 232, 220)
for s in ('', '_lo'):
    m = 'birch' + s; bole(m, [(0, -.15, 0), (0, .3, 0), (.05, 1.4, 0), (-.02, 2.5, 0), (0, 3.2, 0)], [.115, .100, .082, .055, .02], WH, n=5 if s else 7, flare=1.5, sway=.25, marks=0 if s else 13, seed=4); r = np.random.RandomState(9)
    for i in range(9):
        a = i * 2.4; y = 1.75 + i * .21; q = [.72, .66, .74, .60, .62, .50, .44, .28, 0.][i]; c = (np.cos(a) * q, y, np.sin(a) * q); clump(m, c, r.uniform(.46, .60) * (1.1 if s else 1), .36, i, BI0, BI1, k=4 if s else 7, sway=.3 + .05 * i)
        if i < 5 and not s: sweep(m, [(0, y - .55, 0), (c[0] * .5, y - .25, c[2] * .5), (c[0] * .9, y - .05, c[2] * .9)], [.034, .024, .010], WH * .93, n=4)
# өвөг мод: мушгиралдсан олон иш, өргөн үндэс, том титэм
B2 = rgb(150, 92, 48); r = np.random.RandomState(2); m = 'ancient'
for i in range(6):
    a = i / 6 * 2 * np.pi + .3; pts = []
    for t, y in zip(np.linspace(0, 1, 9), [0, .35, .8, 1.3, 1.8, 2.25, 2.7, 3.1, 3.45]): b = a + 1.5 * t; q = .72 * (1 - t) ** 2.2 + .20 + 1.75 * max(0, t - .42) ** 1.35 * 1.9; pts.append((np.cos(b) * q, y - .1, np.sin(b) * q))
    sweep(m, pts, [.30, .29, .27, .25, .22, .19, .16, .12, .06], [B2 * (.74 + .45 * ((k + i) % 2)) for k in range(9)], n=7)
    e = A(pts[-1]); o = A([np.cos(a + 2.2), 0, np.sin(a + 2.2)]); sweep(m, [A(pts[5]), A(pts[5]) * .6 + (e + o * .7) * .4 + UP * .1, e + o * .8 - UP * .35], [.12, .09, .04], B2 * .9, n=5)
for i in range(9):   # үндэс
    a = i / 9 * 2 * np.pi + r.uniform(-.15, .15); l = r.uniform(1.3, 1.95); w = r.uniform(-.5, .5); sweep(m, [(np.cos(a + w * t) * (.35 + l * t), [.55, .26, .16, .10, -.10][k], np.sin(a + w * t) * (.35 + l * t)) for k, t in enumerate(np.linspace(0, 1, 5))], [.24, .18, .14, .10, .04], [B2 * x for x in (.8, 1.1, .85, 1.1, .8)], n=6)
AN0, AN1 = rgb(16, 78, 66), rgb(124, 188, 54)
for i in range(19):
    if i < 10: a = i / 10 * 2 * np.pi; q = r.uniform(2.0, 2.5); y = r.uniform(3.05, 3.5); R = r.uniform(.85, 1.1)
    elif i < 16: a = i / 6 * 2 * np.pi; q = r.uniform(1.0, 1.4); y = r.uniform(3.9, 4.2); R = r.uniform(.95, 1.15)
    else: a = i * 2.1; q = .35; y = 4.45 + .12 * (i - 16); R = 1.0
    clump(m, (np.cos(a) * q, y, np.sin(a) * q), R, .72, 50 + i, AN0, AN1, k=11, sway=.25)
# чулуу, хөвдтэй чулуу, бут
def rock(m, c, s, seed, moss, col=rgb(134, 132, 126), sub=1):
    V, F = ico(sub); r = np.random.RandomState(seed); P = V * r.uniform(.84, 1.14, len(V))[:, None] * A(s) + A(c); f = V[F].mean(1); C = np.repeat(np.where((f[:, 1] + .25 * np.sin(f[:, 0] * 5) > 1 - moss)[:, None], mix(rgb(62, 104, 36), rgb(128, 168, 52), .5 + .5 * f[:, :1]), col * r.uniform(.86, 1.12, len(F))[:, None]), 3, 0)
    n = np.repeat(np.cross(P[F[:, 1]] - P[F[:, 0]], P[F[:, 2]] - P[F[:, 0]]), 3, 0); n /= np.linalg.norm(n, axis=1, keepdims=True); add(m, P[F].reshape(-1, 3), np.arange(len(F) * 3).reshape(-1, 3), C, sway=0., N=n, ctr=c)
rock('rock', (0, .16, 0), (.50, .36, .42), 5, .72); rock('rock', (.44, .05, .20), (.22, .17, .20), 6, .5, sub=0); rock('rock', (-.36, .03, .28), (.18, .13, .16), 7, .4, sub=0)
rock('step', (0, 0, 0), (.30, .10, .24), 3, .12, col=rgb(150, 150, 146)); G0, G1 = rgb(40, 104, 34), rgb(136, 190, 54)
for i, (x, z, q) in enumerate([(0, 0, .40), (.30, .10, .28), (-.26, .14, .30), (.02, -.24, .28)]): clump('bush', (x, .10, z), q, .42 * q / .40, 20 + i, G0, G1, k=7, sway=.35)
r = np.random.RandomState(5)
for i in range(8):   # ойм
    a = i / 8 * 2 * np.pi + r.uniform(-.2, .2); l = r.uniform(.30, .42); d = A([np.cos(a), 0, np.sin(a)]); s = A([-d[2], 0, d[0]]); T = [0, .3, .6, 1.]; c = [d * l * t + UP * (.30 * t - .26 * t * t) for t in T]; w = [.012, .080, .060, 0]; V = []; [V.extend([c[k] - s * w[k] - UP * .02 * (k > 0), c[k] + UP * .012, c[k] + s * w[k] - UP * .02 * (k > 0)]) for k in range(4)]; F = []
    for k in range(3): F += [(3 * k, 3 * k + 1, 3 * k + 3), (3 * k + 1, 3 * k + 4, 3 * k + 3), (3 * k + 1, 3 * k + 2, 3 * k + 4), (3 * k + 2, 3 * k + 5, 3 * k + 4)]
    add('fern', V, F, [mix(rgb(20, 88, 48), rgb(110, 184, 70), .25 + .25 * k + (.2 if q == 1 else 0)) for k in range(4) for q in range(3)], sway=[.0, 0, 0, .3, .3, .3, .6, .6, .6, 1, 1, 1], N=np.tile(UP + d * .3, (12, 1)))
# гэрэлтдэг мөөг: COLOR.a = гэрэлтэх
def shroom(m, x, z, h, R, lean, n=8, c0=rgb(24, 150, 190), c1=rgb(120, 250, 232)):
    p = A([x + lean, h, z]); sweep(m, [(x, -.03, z), (x + lean * .3, h * .5, z), p], [R * .26, R * .20, R * .22], rgb(196, 226, 214), n=5, sway=.35); a = np.arange(n) / n * 2 * np.pi; V = [p + UP * R * .75]
    for q, y in ((.62, .52), (1., 0.), (.55, -.05)): V += [p + A([np.cos(b) * R * q, y * R, np.sin(b) * R * q]) for b in a]
    i = np.arange(n); j = (i + 1) % n; F = np.r_[np.c_[np.zeros(n, int), 1 + j, 1 + i], np.c_[1 + i, 1 + j, 1 + n + i], np.c_[1 + j, 1 + n + j, 1 + n + i], np.c_[1 + n + i, 1 + n + j, 1 + 2 * n + i], np.c_[1 + n + j, 1 + 2 * n + j, 1 + 2 * n + i]]; C = [c1] + [mix(c0, c1, .75 if q % 2 else .35) for q in range(n)] + [mix(c0, c1, .2)] * n + [c1] * n
    add(m, V, F, C, sway=[.9] + [.75] * n + [.6] * n + [1.] * n, ctr=p)
shroom('shroom', 0, 0, .26, .15, .02); shroom('shroom', .20, .08, .16, .10, .03, n=6); shroom('shroom', -.15, .13, .12, .085, -.02, n=6); shroom('shroom', -.08, -.17, .19, .09, -.03, n=6)
# хөх босоо чулуу, гэрэлтэх судалтай
def prism(m, w, d, h, col, seed, n=6, tip=.55, slant=.12):
    r = np.random.RandomState(seed); a = np.arange(n) / n * 2 * np.pi + .3; R = [np.c_[np.cos(a) * w * q, np.full(n, y) + (np.cos(a) * slant if y == h else 0), np.sin(a) * d * q] for q, y in ((1.12, -.2), (1., h * .35), (.88, h * .75), (tip, h))]; V = np.r_[np.concatenate(R) * (1 + r.uniform(-.05, .05, (4 * n, 1)) * A([1, 0, 1])), [[0, h + .05, 0]]]; F = []
    for k in range(3):
        for i in range(n): j = (i + 1) % n; F += [(k * n + i, k * n + n + i, k * n + j), (k * n + j, k * n + n + i, k * n + n + j)]
    F += [(3 * n + i, 4 * n, 3 * n + (i + 1) % n) for i in range(n)]; add(m, V, F, col, ctr=(0, h * .4, 0), flat=True)
def ribbon(m, P, w, col, z, sway=0., nrm=(0, 0, 1.)):   # нүүрэн тал дээрх зураас (x, y)
    P = A(P, float); T = np.gradient(P, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True) + 1e-9; w = np.broadcast_to(w, (len(P),)); S = np.c_[-T[:, 1], T[:, 0]] * w[:, None]; z = z if callable(z) else (lambda p, z=z: np.full(len(p), z)); a, b = P - S, P + S; V = np.r_[np.c_[a, z(a)], np.c_[b, z(b)]]; k = len(P); i = np.arange(k - 1); add(m, V, np.r_[np.c_[i, i + 1, k + i], np.c_[i + 1, k + i + 1, k + i]], col, sway=sway, ctr=(0, V[:, 1].mean(), -5), N=np.tile(A(nrm), (2 * k, 1)))
prism('menhir', .24, .17, 1.45, rgb(128, 142, 172), 3); rock('menhir', (.24, .0, .12), (.18, .13, .16), 4, .5, sub=0); rock('menhir', (-.22, .0, .14), (.15, .12, .14), 9, .6, sub=0)
CY = rgb(110, 240, 250); zz = lambda p: .215 - .055 * p[:, 1]
ribbon('menhir', [(0, .35), (0, .62), (0, .92)], .014, CY, zz, 1.); ribbon('menhir', [(np.cos(a) * .075, .70 + np.sin(a) * .075) for a in np.linspace(0, 2 * np.pi, 11)], .012, CY, zz, 1.); ribbon('menhir', [(-.08, .98), (0, 1.06), (.08, .98)], .013, CY, zz, 1.)
# буган чулуу: ташуу оройтой хавтан, дээр нь хушуу нь урт, эвэр нь нуруу дагасан бугууд
W, D_, H = .27, .11, 1.95; ST = rgb(158, 146, 132); V = A([(-W * 1.08, -.25, D_), (W * 1.08, -.25, D_), (W * .96, H - .22, D_ * .9), (-W * .96, H, D_ * .9), (-W * 1.08, -.25, -D_), (W * 1.08, -.25, -D_), (W * .96, H - .22, -D_ * .9), (-W * .96, H, -D_ * .9)])
add('deerstone', V, [(0, 1, 2), (0, 2, 3), (1, 5, 6), (1, 6, 2), (5, 4, 7), (5, 7, 6), (4, 0, 3), (4, 3, 7), (3, 2, 6), (3, 6, 7)], ST, ctr=(0, H / 2, 0), flat=True); CA = rgb(226, 210, 178); z = D_ + .008
def deer(x, y, s, rot):
    c_, s_ = np.cos(rot), np.sin(rot); T = lambda P: [(x + s * (px * c_ - py * s_), y + s * (px * s_ + py * c_)) for px, py in P]; rb = lambda P, w: ribbon('deerstone', T(P), A(w) * s, CA, z)
    rb([(-1.0, -.10), (-.75, .02), (-.35, .06), (.05, .02), (.35, .14), (.55, .36)], [.05, .17, .20, .19, .13, .08]); rb([(.50, .34), (.66, .44), (.86, .42), (1.12, .34)], [.09, .10, .05, .012])   # бие, хүзүү, хушуу
    for k in range(4): q = .42 - k * .34; rb([(q + .10, .42 + .02 * k), (q - .06, .50), (q - .16, .62), (q - .06, .72), (q + .05, .66)], [.045, .05, .045, .035, .015])   # эвэр
    rb([(.50, .42), (.1, .44), (-.4, .40), (-.95, .30)], [.04, .05, .045, .02]); rb([(-.70, -.10), (-.45, -.26), (-.15, -.24)], [.06, .05, .02]); rb([(.02, -.12), (.22, -.28), (.46, -.22)], [.06, .05, .02])
deer(-.02, .66, .20, .45); deer(0, 1.02, .20, .45); deer(.02, 1.36, .17, .45); ribbon('deerstone', [(-W, .40), (0, .385), (W, .40)], .018, CA, z); ribbon('deerstone', [(-W, .31), (0, .295), (W, .31)], .012, CA, z); ribbon('deerstone', [(-.11 + np.cos(a) * .055, 1.70 + np.sin(a) * .055) for a in np.linspace(0, 6.2832, 11)], .013, CA, z)
for i in range(7): a = i / 7 * 6.283; rock('deerstone', (np.cos(a) * .48, .02, np.sin(a) * .40), (.17, .11, .15), 30 + i, .45, sub=0)
# овоо: чулуун овоолго, мод, хөх хадаг
r = np.random.RandomState(8)
for L_, (n, q, y, s) in enumerate([(12, .74, .06, .22), (10, .54, .22, .20), (8, .36, .38, .18), (5, .20, .53, .16), (2, .06, .66, .15)]):
    for i in range(n): a = i / n * 6.283 + L_ * .4; k = s * r.uniform(.85, 1.2); rock('ovoo', (np.cos(a) * q, y + r.uniform(-.03, .03), np.sin(a) * q), (k, k * .72, k), 60 + i + 13 * L_, .12 if L_ < 2 else 0., col=rgb(158, 150, 142) * r.uniform(.82, 1.1), sub=0)
rock('ovoo', (0, .22, 0), (.62, .42, .62), 1, 0., col=rgb(120, 116, 112), sub=0); sweep('ovoo', [(0, .5, 0), (.02, 1.2, 0), (0, 1.75, .01)], [.035, .030, .022], rgb(128, 86, 52), n=5)
for i, (x, z_) in enumerate([(.16, .10), (-.17, .05), (.02, -.18)]): sweep('ovoo', [(x * .4, .6, z_ * .4), (x * 1.1, 1.35, z_ * 1.1)], [.02, .012], rgb(120, 80, 50), n=4)
for i in range(7):
    a = i * 2.2; y = 1.66 - i * .11; d = A([np.cos(a), 0, abs(np.sin(a)) * .8 + .35]); C = [rgb(30, 98, 206), rgb(70, 150, 236)][i % 2]; s = UP * .5 + A([-d[2], 0, d[0]]) * .5; P = [d * .03 + UP * y, d * .16 + UP * (y - .10), d * .22 + UP * (y - .30), d * .32 + UP * (y - .46)]; V = []; [V.extend([p - s * .075, p + s * .075]) for p in P]; F = []; [F.extend([(2 * k, 2 * k + 1, 2 * k + 2), (2 * k + 1, 2 * k + 3, 2 * k + 2)]) for k in range(3)]
    n_ = np.tile(d + UP * .3, (8, 1)); sw = [0, 0, .5, .5, 1.2, 1.2, 2.2, 2.2]; add('ovoo', V, F, C, sway=sw, N=n_, ctr=(0, 1.2, -9))
# унасан гуалин
m = 'log'; X = np.linspace(-1.25, 1.25, 8); sweep(m, [(x, .19 + .02 * np.sin(x * 3), .03 * np.sin(x * 2)) for x in X], [.20, .225, .20, .215, .20, .19, .20, .18], [B2 * (.70 + .3 * (k % 2)) for k in range(8)], n=9)
for s in (-1, 1): a = np.linspace(0, 2 * np.pi, 10)[:-1]; x = s * 1.262; V = [(x, .19, 0)] + [(x, .19 + np.cos(b) * q, np.sin(b) * q) for q in (.10, .165) for b in a]; F = [(0, 1 + i, 1 + (i + 1) % 9) for i in range(9)] + [t for i in range(9) for t in ((1 + i, 10 + i, 1 + (i + 1) % 9), (1 + (i + 1) % 9, 10 + i, 10 + (i + 1) % 9))]; add(m, V, F, [rgb(214, 164, 100)] + [rgb(186, 130, 74)] * 9 + [rgb(224, 178, 112)] * 9, ctr=(0, .19, 0), N=np.tile(A([s, 0, 0]), (19, 1)))
for i, x in enumerate((-.85, -.3, .2, .75)): clump(m, (x, .33, -.02), .24, .10, 80 + i, rgb(58, 104, 34), rgb(130, 174, 56), k=6, sway=0)
sweep(m, [(.5, .3, .1), (.62, .46, .24), (.64, .62, .28)], [.06, .045, .02], B2 * .8, n=5); G = 'loglit'
# гүүр: 2 дүнз, банз, намхан хашлага. Урт нь z дагуу 3.6
P1 = rgb(166, 114, 68)
for s in (-1, 1): sweep('bridge', [(s * .46, -.10, -1.85), (s * .46, -.09, 0), (s * .46, -.10, 1.85)], .085, P1 * .7, n=6); sweep('bridge', [(s * .60, .34, -1.6), (s * .60, .36, 0), (s * .60, .34, 1.6)], .026, P1 * .95, n=5); [sweep('bridge', [(s * .60, -.25, z_), (s * .60, .42, z_)], [.040, .034], P1 * .8, n=5) for z_ in (-1.6, 0, 1.6)]
r = np.random.RandomState(3)
for i in range(15): z_ = -1.75 + i * .25; w = .62 + r.uniform(-.04, .04); y = -.022; V = A([(sx * w, y + sy * .022, z_ + sz * .112) for sx in (-1, 1) for sy in (-1, 1) for sz in (-1, 1)]); add('bridge', V, [(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)], P1 * r.uniform(.84, 1.12), ctr=(0, y, z_), flat=True)
# авдар: их бие, таг (ар талынхаа нугасаар эргэнэ)
def box(m, x0, x1, y0, y1, z0, z1, c): V = A([(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]); add(m, V, [(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)], c, ctr=V.mean(0), flat=True)
RD, GO, DK = rgb(178, 58, 36), rgb(248, 190, 62), rgb(70, 34, 24)
box('chest', -.36, .36, .03, .34, -.22, .22, RD); box('chest', -.33, .33, .335, .345, -.19, .19, DK * .5)
for x in (-.36, .36): box('chest', x - .035, x + .035, 0, .355, -.235, .235, GO)
box('chest', -.38, .38, 0, .06, -.24, .24, GO * .9); ribbon('chest', [(-.24, .20), (-.16, .27), (-.08, .20), (-.16, .13), (-.24, .20)], .014, GO, .228); ribbon('chest', [(.24, .20), (.16, .27), (.08, .20), (.16, .13), (.24, .20)], .014, GO, .228)
a = np.linspace(0, np.pi, 8); k = len(a)
def arch(x0, x1, q, c): V = [(x, np.sin(b) * .20 * q, .22 - np.cos(b) * .22 * q) for x in (x0, x1) for b in a]; F = [t for i in range(k - 1) for t in ((i, i + 1, k + i), (i + 1, k + i + 1, k + i))] + [(0, i, i + 1) for i in range(1, k - 1)] + [(k, k + i, k + i + 1) for i in range(1, k - 1)] + [(0, k - 1, k), (k - 1, 2 * k - 1, k)]; add('lid', V, F, c, ctr=((x0 + x1) / 2, .06, .22), flat=True)
arch(-.35, .35, 1., RD * 1.05); [arch(x - .036, x + .036, 1.08, GO) for x in (-.35, 0, .35)]; box('lid', -.055, .055, -.09, .05, .44, .475, GO); box('lid', -.014, .014, -.05, .0, .475, .482, DK)
# хатсан мод: ойн гүнд (Ойн аварга хараалтай үед)
DB = rgb(104, 88, 92)
for s in ('', '_lo'):
    m = 'dead' + s; bole(m, [(0, -.15, 0), (.02, .35, 0), (-.05, 1.2, .03), (.06, 2.1, -.02), (.02, 2.9, 0)], [.17, .13, .105, .07, .015], DB, n=5 if s else 7, flare=2.0, seed=6); r = np.random.RandomState(31)
    for i in range(5 if s else 8):
        a = i * 2.4 + .4; y = .85 + i * (.36 if s else .23); L = r.uniform(.55, .85) * (1 - .06 * i); d = A([np.cos(a), 0, np.sin(a)]); q = [A([0, y - .1, 0]), d * L * .45 + UP * (y + .10), d * L * .8 + UP * (y + .38), d * L * .92 + UP * (y + .66)]; sweep(m, q, [.052, .038, .024, .004], [DB * .85, DB * 1.05, DB * .95, DB * 1.15], n=4)
        if not s: e = A([-d[2], 0, d[0]]) * (1 if i % 2 else -1); sweep(m, [q[1], q[1] + (d * .5 + e) * L * .28 + UP * .05, q[1] + (d * .6 + e * 1.2) * L * .42 + UP * .24], [.026, .018, .003], DB, n=4)
# ой сэргэхэд хатсан модонд ургах навч (leaf): 'dead'-ийн мөчрүүдийн үзүүрт
LF0, LF1 = rgb(48, 128, 40), rgb(176, 224, 70)
for s in ('', '_lo'):
    r = np.random.RandomState(31); m = 'leaf' + s; n = 5 if s else 8
    for i in range(n):
        a = i * 2.4 + .4; y = .85 + i * (.36 if s else .23); L = r.uniform(.55, .85) * (1 - .06 * i); d = A([np.cos(a), 0, np.sin(a)]); clump(m, d * L * .88 + UP * (y + .52), (.50 if s else .43) * (1 - .03 * i), .32, 200 + i, LF0, LF1, k=4 if s else 7, sway=.4)
    clump(m, (0, 2.85, 0), .52, .42, 220, LF0, LF1, k=5 if s else 8, sway=.6)
E.write(OUT + 'forest.glb')

# ---------------------------------------------------------------- газрын зураг
src = open(OUT + '../field.gd').read(); vec = lambda s: [tuple(map(float, x)) for x in re.findall(r'Vector2\((-?[\d.]+), (-?[\d.]+)\)', s)]
line = lambda n: next(l for l in src.splitlines() if l.startswith('const ' + n + ' ') or l.startswith('const ' + n + ':'))
BOSS = vec(line('BOSS_SPOT'))[0]; MOBS = vec(line('MOB_SPOTS')); BOX = [float(x) for x in re.search(r'Rect2\((.*?)\)', line('BOX')).group(1).split(',')]; CHEST = vec(line('CHEST'))[0]; TREE_AT = vec(line('ANCIENT'))[0]; BRIDGE = vec(line('BRIDGE'))[0]
MAIN = [(.3, 4.2), (.9, -.7), (2.6, -5), (1.0, -9.5), (-2.2, -13), (BRIDGE[0], BRIDGE[1] + 1.9), (BRIDGE[0], BRIDGE[1] - 1.9), (.2, -21.5), (4.2, -24.8), (4.0, -29.3), (.6, -32.6), (-.8, -36.2), BOSS]
SEER, DOOR, MIRR, FIRE_, SIT_ = vec(line('SEER'))[0], vec(line('DOOR'))[0], vec(line('MIRROR')), vec(line('FIRE'))[0], vec(line('SEER_SPOT'))[0]   # Алтанцээжийн чөлөө
GLEN, HORSE, NET, THORN = vec(line('GLEN'))[0], vec(line('HORSE'))[0], vec(line('NET'))[0], vec(line('THORN'))   # Хонгорын чөлөө, хүмүүсийн тор
SIDE = [[(.9, -.9), (-2.6, -3.6), (-7, -5.8), (-9.1, -8.4)],                              # хад руу
        [(2.6, -5), (6.8, -6.4), (10.4, -9.4), (11.2, -13), (10.4, -16.6), (9.2, -20.4), (6.6, -23.2), (4.2, -24.8)],   # буган чулуу, гарам
        [(-.6, -20.6), (-4.6, -22.6), (CHEST[0] + .6, CHEST[1] + .9), (-11.4, -28.6), (-7.6, -32.2), (-3.2, -32.0), (.6, -32.6)],   # өвөг мод
        [(4.0, -29.3), (7.6, -28.8), (10.6, -30.4)]]                                      # мөөгтэй гуалин
STREAM = [(-28, -18.8), (-17, -17.6), (-11, -16.4), (-6.5, -16.6), BRIDGE, (2, -16.2), (6, -15.4), (10.4, -16.6), (17, -18.6), (28, -17.6)]
DEER, LOG = (11.6, -10.6), (11.0, -31.4)
GLADE = [(.9, -.7, 2.3), (.3, 3.2, 2.0), (-9.2, -8.0, 1.7), (*DEER, 2.3), (CHEST[0], CHEST[1] + .3, 2.3), (LOG[0], LOG[1] + .8, 1.9), (*BOSS, 5.3), (3.0, -.3, 1.0), (-2.2, -2.6, .9)] + [(*p, 1.85) for p in MOBS]
HILLS = [(4.8, -2.2, 1.25, 1.6, 2.1), (-12.5, -2.5, 1.3, 2.4, 2.2), (6.2, -12.8, .8, 1.6, 1.5), (12.5, -23.5, 1.3, 2.4, 2.4), (-4.2, -27.2, 1.15, 2.2, 2.0), (12.8, -38.0, 1.5, 2.6, 2.6), (-10.5, -37.5, 1.4, 2.6, 2.4)]
C0, H0, RC = A([0., -19.5]), A([15.5, 26.7]), 9.0   # явж болох талбай: дугуй булантай тэгш өнцөгт (field.gd edge())
def edge(p): q = np.abs(p - C0) - H0 + RC; return np.hypot(np.maximum(q[..., 0], 0), np.maximum(q[..., 1], 0)) + np.minimum(q.max(-1), 0) - RC
from scipy.interpolate import splprep, splev
def curve(P, n=None): P = A(P, float); t = np.r_[0, np.cumsum(np.hypot(*np.diff(P, axis=0).T) ** .5)]; from scipy.interpolate import CubicSpline; c = CubicSpline(t, P); return c(np.linspace(0, t[-1], n or int(t[-1] * 14)))
def dist(p, L):   # p (...,2)-оос муруй хүртэлх зай
    from scipy.spatial import cKDTree; return cKDTree(L).query(p)[0]
def rim(p): c = A([BOX[0] + BOX[2] / 2, BOX[1] + BOX[3] / 2]); q = np.abs(p - c) - A([BOX[2], BOX[3]]) / 2 + .5; return np.hypot(np.maximum(q[..., 0], 0), np.maximum(q[..., 1], 0)) + np.minimum(q.max(-1), 0) - .5
DEEP = vec(line('AVARGA_SPOT'))[0]; num = lambda n: float(re.search(r'const ' + n + r' := ([\d.]+)', src).group(1)); GO, DR = num('GORGE'), num('DEEP')
def lobe(p): q = np.asarray(p, float); b, a = A(BOSS), A(DEEP); d = a - b; t = np.clip(((q - b) @ d) / (d @ d), 0, 1); return np.minimum(np.hypot(*np.moveaxis(q - b - t[..., None] * d, -1, 0)) - GO, np.hypot(q[..., 0] - a[0], q[..., 1] - a[1]) - DR)
def edge2(p): return np.where(np.asarray(p)[..., 1] > -44, edge(p), np.minimum(edge(p), lobe(p)))   # ойн гүнтэй нь
ROAD, LANE, RIM, RIMR, BOULD = vec(line('ROAD')), num('LANE_R'), vec(line('RIM'))[0], num('RIM_R'), vec(line('BOULDER'))[0]; SEAL, SECR, SECRR, MARK, SEATT = vec(line('SEAL'))[0], vec(line('SECRET'))[0], num('SECRET_R'), vec(line('MARK'))[0], vec(line('SEAT'))[0]
def seg(q, a, b): q = np.asarray(q, float); a, b = A(a), A(b); d = b - a; t = np.clip(((q - a) @ d) / (d @ d), 0, 1); return np.hypot(*np.moveaxis(q - a - t[..., None] * d, -1, 0))
def lane(q): q = np.asarray(q, float); return np.minimum(np.hypot(q[..., 0] - RIM[0], q[..., 1] - RIM[1]) - RIMR, np.min([seg(q, a, b) for a, b in zip(ROAD, ROAD[1:])], 0) - LANE)
def pocket(q): q = np.asarray(q, float); return np.minimum(np.hypot(q[..., 0] - SECR[0], q[..., 1] - SECR[1]) - SECRR, seg(q, SEAL, SECR) - .85)
def edge3(p): p = np.asarray(p, float); e = edge2(p); e = np.where(p[..., 1] < -60, np.minimum(e, lane(p)), e); return np.where((p[..., 0] > 13) & (p[..., 1] < -8) & (p[..., 1] > -18), np.minimum(e, pocket(p)), e)   # гарах зам, нууц чөлөөтэй нь (field.gd edge())
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
main, side, stream = curve(MAIN, 900), np.concatenate([curve(s, 500) for s in SIDE]), curve(STREAM, 900)
def ground(p):
    x, z = p[..., 0], p[..., 1]; h = .05 * np.sin(x * .9 + 1) * np.cos(z * .8) + .10 * np.sin(x * .31 + z * .23) + .02
    for a, b, k, sx, sz in HILLS: h = h + k * np.exp(-.5 * (((x - a) / sx) ** 2 + ((z - b) / sz) ** 2))
    flat = np.minimum(1, ss(3.6, 6.2, np.hypot(x - BOSS[0], z - BOSS[1]))) * ss(.3, 2.4, rim(p)) * ss(1.2, 3.2, np.hypot(x - CHEST[0], z - CHEST[1])) * ss(1.2, 2.6, np.hypot(x - DEER[0], z - DEER[1])); h = h * flat
    h = h * ss(3.6, 6.0, np.hypot(x - SEER[0], (z - SEER[1] + .8) * .92))   # Алтанцээжийн чөлөө тэгш
    h = h * ss(2.7, 5.2, np.hypot(x - GLEN[0], z - GLEN[1]))
    s = dist(p, stream); h = h * ss(.8, 2.8, s) + .02; h = h - .42 * (1 - ss(.45, 1.35, s)); br = np.maximum(np.abs(x - BRIDGE[0]) - .8, np.abs(z - BRIDGE[1]) - 2.6); h = np.where((br < 0) & (s > 1.2), np.minimum(h, .05), h)
    h = h * ss(3.0, 7.0, np.hypot(x - DEEP[0], z - DEEP[1])); h = h * ss(1.5, 4.5, np.hypot(x - RIM[0], z - RIM[1])) * ss(.8, 2.4, np.hypot(x - BOULD[0], z - BOULD[1])) * ss(1.2, 3.0, np.hypot(x - SECR[0], z - SECR[1])); o = ss(-86., -92., z); return h + 1.1 * ss(.4, 6.5, edge3(p)) * ss(1.1, 3.4, s) * (1 - o) - 1.6 * ss(-88.5, -97., z)   # горхи ойгоос цааш ч урссаар
ST_, X0, Z0, NX, NZ = .5, -27., -100., 109, 241; gx, gz = np.meshgrid(X0 + ST_ * np.arange(NX), Z0 + ST_ * np.arange(NZ)); GP = np.stack([gx, gz], -1); HH = ground(GP)
def hsample(p):   # field.gd base()-тэй ижил
    u = (p[..., 0] - X0) / ST_; v = (p[..., 1] - Z0) / ST_; i = np.clip(u.astype(int), 0, NX - 2); j = np.clip(v.astype(int), 0, NZ - 2); u = u - i; v = v - j; a, b, c, d = HH[j, i], HH[j, i + 1], HH[j + 1, i], HH[j + 1, i + 1]; return np.where(u + v < 1, a + u * (b - a) + v * (c - a), d + (1 - u) * (c - d) + (1 - v) * (b - d))
rng = np.random.RandomState(12); TOP = float(re.search(r'const TOP := ([\d.]+)', src).group(1)); inst = {}; solid = []; shade = []; glow = []
def put(k, x, z, s, hard=0., top=9., rot=None, y=None, sy=None):
    p = A([x, z], float); up = rim(p) < 0; y0 = (TOP if up else float(hsample(p))) if y is None else y; a = rng.uniform(0, 6.283) if rot is None else rot; inst.setdefault(k, []).append((x, y0 - .02, z, a, s, s * rng.uniform(.94, 1.08) if sy is None else sy))
    if hard: solid.append((x, z, hard * s, y0 + top * s if top < 9 else 99., 1. if up else 0.))
    if k in KIND: shade.append((x + .42 * s, z - .60 * s, 1.0 * s, .60))
    elif k in ('rock', 'bush', 'menhir'): shade.append((x + .08, z - .12, .62 * s, .5))
    if k == 'shroom': glow.append((x, z, 1.15 * s, .9))
    if k == 'menhir': glow.append((x, z + .25, 1.0, .55))
KIND = {'pine': .19, 'scots': .19, 'larchy': .17, 'larchg': .17, 'birch': .15}
# онцгой газрууд
put('ancient', *TREE_AT, 1., .95, rot=.4, sy=1.); shade.append((TREE_AT[0] + .3, TREE_AT[1] - .4, 3.0, .6)); put('deerstone', *DEER, 1., .42, 1.9, rot=0., sy=1.); shade.append((DEER[0] + .2, DEER[1] - .3, .8, .5)); O = (BOX[0] + 1.6, BOX[1] + 1.7); put('ovoo', *O, 1., .78, rot=0., sy=1.)
put('log', *LOG, 1., 0, rot=.22, sy=1.); [solid.append((LOG[0] + np.cos(.22) * t, LOG[1] - np.sin(.22) * t, .22, float(hsample(A(LOG))) + .42, 0.)) for t in (-1.1, -.7, -.3, .1, .5, .9, 1.1)]
for x, z, s in ((-.9, .42, 1.), (.4, .45, .8), (1.5, -.1, 1.1), (-1.5, .1, .9), (.2, -.5, 1.)): put('shroom', LOG[0] + x, LOG[1] + z, s)
for i in range(11):   # боссын чулуун хүрээ, урд талд нь орох зай
    a = np.pi / 2 + (i + 1) / 12 * 2 * np.pi; put('menhir', BOSS[0] + np.cos(a) * 4.9, BOSS[1] + np.sin(a) * 4.7, rng.uniform(1.0, 1.35), .30, 1.4, rot=0.)
for x, z in ((-1.3, -34.6), (.75, -34.9)): put('menhir', x, z, .8, .28, 1.4, rot=0.)
for x, z in ((-1.5, .2), (1.45, -.3)): put('menhir', DEER[0] + x, DEER[1] + z, .62, .26, 1.4, rot=0.)
for a in (.3, 1.2, 2.2, 2.9, 4.0, 5.3): put('shroom', TREE_AT[0] + np.cos(a) * 2.2, TREE_AT[1] + np.sin(a) * 2.0, rng.uniform(.8, 1.2))
for t in np.linspace(-1.15, 1.15, 5): put('step', 10.4 + rng.uniform(-.1, .1), -16.6 + t, rng.uniform(.9, 1.15), y=-.20, sy=1.)
items = vec('') + [(1.75, -.7), (.1, 1.), (3., -.3), (-2.2, -2.6)]
def free(p, m, sd, gl, st, big=False):
    p = A(p); return dist(p, main) > m and dist(p, side) > sd and all(np.hypot(p[0] - g[0], p[1] - g[1]) > g[2] + gl for g in GLADE) and dist(p, stream) > st and rim(p) > .75 and all(np.hypot(p[0] - s[0], p[1] - s[1]) > s[2] + (.85 if big else .5) for s in solid if s[2] > .1)
def forest(x, z):   # хаана ямар мод
    a = np.sin(x * .23 + 1.3) + np.sin(z * .19 + x * .11); w = dict(pine=1., scots=.35, larchy=.18, larchg=.25, birch=.45)
    if x > 3 and z > -15: w = dict(pine=.35, scots=.25, larchy=1.3, larchg=.5, birch=.25)
    if x < -3 and z > -14: w = dict(pine=.5, scots=.2, larchy=.15, larchg=.5, birch=1.4)
    if -26 < z < -14: w['larchg'] += .5; w['birch'] += .4
    if z < -31: w = dict(pine=1.2, scots=1.0, larchy=.06, larchg=.1, birch=.05)
    k = list(w); q = A([w[i] for i in k]) * (1 + .4 * np.sin(a * 3 + np.arange(5))); return k[rng.choice(5, p=q / q.sum())]
trees = []
for it in range(9000):   # талбай доторх мод
    p = A([rng.uniform(-15.2, 15.2), rng.uniform(-46, 7)]); e = float(edge(p))
    if e > -.6 or not free(p, 1.30, 1.10, .25, 1.75, True): continue
    if any(np.hypot(p[0] - t[0], p[1] - t[1]) < 1.95 for t in trees): continue
    trees.append(p); k = forest(*p); put(k, *p, rng.uniform(.82, 1.18), KIND[k])
inner = len(trees)
for it in range(9000):   # тойрсон битүү ой. Урд тал (камер талд) намхан бут
    p = A([rng.uniform(-23, 23), rng.uniform(-55, 13)]); e = float(edge(p))
    if e < .45 or e > 7 or dist(p, stream) < 1.5 or any(np.hypot(p[0] - t[0], p[1] - t[1]) < (1.35 if e < 2.2 else 1.8) for t in trees): continue
    if p[1] > 5.5 and e < 6: trees.append(p); put('bush' if rng.rand() < .7 else 'rock', *p, rng.uniform(1., 1.6)); continue
    trees.append(p); put(forest(*p), *p, rng.uniform(.95, 1.35))
for n, k, hard, top, sz, gap in [(60, 'rock', .46, .46, (.7, 1.35), .9), (75, 'bush', .40, .5, (.8, 1.25), .85)]:
    c = 0
    while c < n:
        p = A([rng.uniform(-15, 15), rng.uniform(-45.5, 6.5)])
        if edge(p) > -.4 or not free(p, .95, .85, .1, 1.35) or np.hypot(p[0] - 1.2, p[1]) < 2.4: continue
        put(k, *p, rng.uniform(*sz), hard, top); c += 1
for i in range(26): t = rng.randint(180, 720); q = stream[t] + rng.uniform(-1, 1, 2) * .3; n_ = A([-(stream[t + 1] - stream[t])[1], (stream[t + 1] - stream[t])[0]]); n_ /= np.linalg.norm(n_); p = stream[t] + n_ * rng.choice([-1, 1]) * rng.uniform(.9, 1.25); (abs(p[0] - BRIDGE[0]) > 1.4 and abs(p[0] - 10.4) > 1.2) and put('step', *p, rng.uniform(.5, 1.1))
c = 0
while c < 62:   # мөөг: модны ёроол, өвөг мод, боссын замд олон
    t = trees[rng.randint(inner)]; a = rng.uniform(0, 6.28); p = t + A([np.cos(a), np.sin(a)]) * rng.uniform(.38, .6)
    if rng.rand() > .12 + .88 * ss(-8, -34, p[1]) or dist(p, main) < .7 or dist(p, side) < .6: continue
    put('shroom', *p, rng.uniform(.7, 1.15)); c += 1
def near_solid(p): return any(np.hypot(p[0] - s[0], p[1] - s[1]) < s[2] * .85 for s in solid)
S_ = A([(s[0], s[1], s[2]) for s in solid])
def scatter(k, n, lo, hi, m=.62, ok=None):
    P = np.c_[rng.uniform(-19, 19, n), rng.uniform(-49, 10, n)]; e = edge(P); g = (e < 3.2) & (dist(P, main) > m) & (dist(P, side) > m * .85) & (dist(P, stream) > 1.12) & (np.abs(rim(P)) > .12); g &= (np.hypot(P[:, None, 0] - S_[None, :, 0], P[:, None, 1] - S_[None, :, 1]) > S_[None, :, 2] * .85).all(1)
    if ok is not None: g &= ok(P)
    for p in P[g]: put(k, *p, rng.uniform(lo, hi))
patch = lambda f, th: (lambda P: np.sin(P[:, 0] * f + 1) + np.sin(P[:, 1] * f * 1.2 + 2) + np.sin((P[:, 0] + P[:, 1]) * f * .7) > th)
scatter('grass', 4600, .8, 1.5); away = lambda P: np.hypot(P[:, 0] - BOSS[0], P[:, 1] - BOSS[1]) > 4.2
scatter('fern', 900, .75, 1.25, .9, lambda P: patch(.55, .2)(P) & away(P)); scatter('flower', 420, .9, 1.4, .7, lambda P: patch(.8, .6)(P) & away(P))
# ---- ойн гүн (Ойн аварга): хуучин талбайн мод байраараа, хавцал, гүний талбайг чөлөөлж, эргэн тойронд нь хатсан мод тарина
rng = np.random.RandomState(77); gone = lambda x, z, m: z < -44.4 and lobe(A([x, z])) < m
for k in inst: inst[k] = [q for q in inst[k] if not gone(q[0], q[2], -.1 if k in ('grass', 'fern', 'flower') else .55)]
solid = [q for q in solid if not gone(q[0], q[1], .55)]; shade = [q for q in shade if not gone(q[0], q[1], .9)]; glow = [q for q in glow if not gone(q[0], q[1], .5)]
trees = [A([q[0], q[2]]) for k in KIND for q in inst[k]]; KIND['dead'] = .19; near = lambda p: min([np.hypot(*(p - t)) for t in trees[-900:]] or [9])
for it in range(5000):
    p = A([rng.uniform(-17, 19), rng.uniform(-73, -45)]); e = float(edge2(p))
    if e < .5 or e > 7 or near(p) < (1.45 if e < 2 else 1.9): continue
    trees.append(p); k = 'dead' if e < 1.6 or rng.rand() < .55 else ('scots' if rng.rand() < .5 else 'pine'); put(k, *p, rng.uniform(.95, 1.35), KIND[k])
for a in np.linspace(.35, 5.93, 9): p = A(DEEP) + A([np.sin(a), np.cos(a)]) * (DR - 1.15 + rng.uniform(-.3, .3)); put('dead' if rng.rand() < .7 else 'rock', *p, rng.uniform(.8, 1.05), .24)   # талбайн захын ганц нэг мод
for t in np.linspace(.32, .55, 4):
    for s_ in (-1, 1): p = A(BOSS) + (A(DEEP) - A(BOSS)) * t; put('rock', p[0] + s_ * (GO + .25), p[1] + rng.uniform(-.3, .3), rng.uniform(1.0, 1.5), .42, .46)
for i in range(16): a = rng.uniform(0, 6.283); q = DR - rng.uniform(.5, 1.6); p = A(DEEP) + A([np.cos(a), np.sin(a)]) * q; dist(p, A([BOSS, DEEP])) > 1.2 and p[1] < -50 and put('shroom', *p, rng.uniform(.7, 1.1))
main = np.concatenate([main, curve([BOSS, (.9, -47.5), (.4, -51.5), DEEP], 260)])
for it in range(900):
    p = A([rng.uniform(-8, 10), rng.uniform(-66, -46)]); e = float(edge2(p))
    if lobe(p) < 1.5 and dist(p, main) > .7 and np.hypot(*(p - A(DEEP))) > 3.6 and not near_solid(p): put('grass' if rng.rand() < .8 else 'fern', *p, rng.uniform(.7, 1.2))
# ---- Алтанцээжийн чөлөө: бусад ойн байрлалыг хөдөлгөхгүйгээр дундаас нь арилгаж, хадны ард хэдэн мод нэмнэ
rng = np.random.RandomState(41); spath = np.concatenate([curve([(-.6, -20.6), (-1.5, -22.6), (-1.9, -25.0), (-1.2, -26.6)], 200), curve([(DOOR[0], DOOR[1] + .6), (DOOR[0], DOOR[1] - 1.2), (DOOR[0] + .1, -32.2)], 120)])
def glade(x, z, m): return min(np.hypot(x - SEER[0], z - SEER[1] - .1) - 3.9, np.hypot(x - SEER[0], z - SEER[1] - 1.6) - 3.3, max(abs(x - DOOR[0]) - 3.9, abs(z - DOOR[1] + .6) - 1.0), float(dist(A([x, z]), spath)) - .55, max(abs(x + .8) - 4.6, abs(z + 23.9) - 2.5)) < m
soft = ('grass', 'fern', 'flower'); clear = lambda x, z: float(dist(A([x, z]), spath)) < .5 or abs(x - DOOR[0]) < 3.5 and -31.4 < z < -30.0 or min(np.hypot(x - q[0], z - q[1]) for q in MIRR + [FIRE_, SIT_]) < .62
for k in inst: inst[k] = [q for q in inst[k] if not (clear(q[0], q[2]) if k in soft else glade(q[0], q[2], .25))]
solid = [q for q in solid if not (glade(q[0], q[1], .25) and q[3] < 99) and not (q[3] >= 99 and glade(q[0], q[1], .25))]; shade = [q for q in shade if not glade(q[0], q[1], .5)]; glow = [q for q in glow if not glade(q[0], q[1], .3)]
for x, z, k in [(-5.7, -31.6, 'pine'), (-4.6, -31.75, 'scots'), (1.0, -31.6, 'pine'), (2.0, -30.9, 'scots'), (-6.3, -30.2, 'pine')]: put(k, x, z, rng.uniform(1.0, 1.2), KIND[k])
for x, z in [(-5.9, -28.9), (1.9, -29.2), (2.2, -27.0), (-5.9, -26.0), (3.2, -24.6)]: put('bush', x, z, rng.uniform(.8, 1.1), .40, .5)
for x, z in [(-5.3, -29.6), (1.25, -29.7), (-4.9, -29.75), (1.55, -28.3), (-5.6, -27.4)]: put('shroom', x, z, rng.uniform(.8, 1.1))
for it in range(260):
    p = A([rng.uniform(-6.4, 2.4), rng.uniform(-30, -23)]); q = np.hypot(p[0] - SEER[0], p[1] - SEER[1])
    if 1.2 < q < 4.2 and not clear(*p) and not near_solid(p) and dist(p, main) > .7 and dist(p, side) > .6: put('grass' if rng.rand() < .86 else 'flower', *p, rng.uniform(.6, 1.0))
shade.append((SIT_[0] + .1, SIT_[1] - .15, .55, .5)); side = np.concatenate([side, spath])
# ---- Хонгорын чөлөө, тор: мөн адил бусдыг хөдөлгөхгүй
rng = np.random.RandomState(52); hpath = np.concatenate([curve(P, 160) for P in ([(2.6, -40.0), (4.7, -39.8), (6.3, -40.2), (7.3, -40.8)], [(7.9, -39.9), (7.7, -37.8), (6.3, -34.8), (3.4, -32.9), (.6, -32.6)], [(-.9, -41.9), (-1.9, -42.6), (-2.5, -43.2)])])
def glen(x, z, m): return min(np.hypot(x - GLEN[0], z - GLEN[1]) - 3.0, np.hypot(x - NET[0], z - NET[1]) - 1.25, float(dist(A([x, z]), hpath)) - .55, max(abs(x - GLEN[0]) - 2.6, abs(z - GLEN[1] - 3.4) - 1.6)) < m
hclear = lambda x, z: float(dist(A([x, z]), hpath)) < .45 or np.hypot(x - HORSE[0], z - HORSE[1]) < .75 or np.hypot(x - NET[0], z - NET[1]) < 1.3 or min(np.hypot(x - q[0], z - q[1]) for q in THORN) < .5
stone = lambda x, z: 4.4 < np.hypot(x - BOSS[0], (z - BOSS[1]) * 4.9 / 4.7) < 5.4   # босын хүрээний хөшөө үлдэнэ
for k in inst: inst[k] = [q for q in inst[k] if not (hclear(q[0], q[2]) if k in soft else glen(q[0], q[2], .2) and not (k == 'menhir' and stone(q[0], q[2])))]
solid = [q for q in solid if not glen(q[0], q[1], .2) or abs(q[2] / .30 - 1.175) < .18 and q[3] < 3 and stone(q[0], q[1])]; shade = [q for q in shade if not glen(q[0], q[1], .4)]; glow = [q for q in glow if not glen(q[0], q[1], .2)]
for x, z, k in [(6.0, -43.9, 'pine'), (8.7, -45.1, 'scots'), (12.9, -43.4, 'pine'), (13.0, -40.3, 'scots')]: put(k, x, z, rng.uniform(1.0, 1.2), KIND[k])
for x, z in [(6.6, -42.6), (9.9, -44.6), (12.5, -41.6), (6.5, -38.9)]: put('bush', x, z, rng.uniform(.8, 1.1), .40, .5)
for x, z in [(7.0, -43.6), (12.1, -40.6), (10.9, -44.2), (6.3, -41.9)]: put('shroom', x, z, rng.uniform(.8, 1.1))
for it in range(240):
    p = A([rng.uniform(5.8, 12.6), rng.uniform(-44.6, -37)])
    if 1.0 < np.hypot(p[0] - GLEN[0], p[1] - GLEN[1]) < 4.6 and not hclear(*p) and not near_solid(p): put('grass' if rng.rand() < .84 else 'flower', *p, rng.uniform(.6, 1.0))
shade.append((HORSE[0] + .15, HORSE[1] - .1, .85, .5)); shade.append((NET[0], NET[1], 1.4, .5)); side = np.concatenate([side, hpath])
# ---- гарах зам, ойн зах (road.gd): бусдыг хөдөлгөхгүй
rng = np.random.RandomState(63); rpath = curve([ROAD[0], (.6, -62.), ROAD[1], ROAD[2], ROAD[3], RIM], 420); out = curve([RIM, (-.2, -89.), (.6, -99.5)], 140)
for k in inst: inst[k] = [q for q in inst[k] if not (q[2] < -63.5 and float(lane((q[0], q[2]))) < (-.05 if k in soft else .55))]
solid = [q for q in solid if not (q[1] < -63.5 and float(lane((q[0], q[1]))) < .55)]; shade = [q for q in shade if not (q[1] < -63.5 and float(lane((q[0], q[1]))) < .8)]; glow = [q for q in glow if not (q[1] < -63.5 and float(lane((q[0], q[1]))) < .4)]
trees = [A([q[0], q[2]]) for k in KIND for q in inst[k]]
for it in range(6000):   # хажуугийн ой: хатсан, ногоон холилдоно; захаас цааш нээлттэй тал
    p = A([rng.uniform(-19, 17), rng.uniform(-90, -63)]); e = float(edge3(p))
    if e < .45 or e > 7 or p[1] < -86.5 and abs(p[0] + .6) < 9 + (p[1] + 86.5) * -.4 or min(np.hypot(*(p - t)) for t in trees) < (1.45 if e < 2 else 1.95): continue
    trees.append(p); f = ss(-68, -82, p[1]); k = 'dead' if rng.rand() < .62 * (1 - f) else rng.choice(['pine', 'larchg', 'birch', 'scots'], p=[.34, .22, .28, .16]); put(k, *p, rng.uniform(.9, 1.3), KIND[k])
for x, z, s in ((BOULD[0] - 1.75, BOULD[1] + .1, 1.7), (BOULD[0] + 1.8, BOULD[1] - .05, 1.75), (BOULD[0] - 2.4, BOULD[1] - .7, 1.5), (BOULD[0] + 2.5, BOULD[1] - .6, 1.6)): put('rock', x, z, s, .42, .46)   # чулууны хоёр хаяа
for x, z in ((-5.6, -80.6), (3.2, -80.9), (-6.0, -84.6), (3.5, -85.2), (-1.7, -71.3), (-5.0, -75.6)): put('bush', x, z, rng.uniform(.8, 1.15), .40, .5)
for x, z in ((-6.9, -89.2), (6.2, -88.6), (-10.5, -91.), (9.8, -91.5), (-4.6, -92.5), (4.9, -93.4)): put('rock', x, z, rng.uniform(.9, 1.5), .46, .46)
def lsoft(k, n, x0, x1, z0, z1, lo, hi, ok):
    P = np.c_[rng.uniform(x0, x1, n), rng.uniform(z0, z1, n)]
    for p in P:
        if ok(p) and not near_solid(p): put(k, *p, rng.uniform(lo, hi))
rd = lambda p: float(dist(p, rpath)); bl = lambda p: np.hypot(p[0] - BOULD[0], p[1] - BOULD[1])
lsoft('grass', 900, -9, 7, -88.5, -63.5, .75, 1.35, lambda p: float(lane(p)) < 1.6 and rd(p) > .62 and bl(p) > 1.7); lsoft('fern', 90, -8, 6, -80, -64, .7, 1.1, lambda p: -.4 < float(lane(p)) < 1.6 and rd(p) > .9 and bl(p) > 1.8)
lsoft('grass', 700, -12, 11, -96, -87.5, .8, 1.4, lambda p: float(dist(p, out)) > .6)
lsoft('spring', 520, -8, 6, -88, -63.2, .9, 1.7, lambda p: float(lane(p)) < 1.0 and rd(p) > .58 and bl(p) > 1.5); lsoft('spring', 260, -12, 11, -95, -87, .9, 1.6, lambda p: float(dist(p, out)) > .7)
lsoft('spring', 420, -7, 9.5, -65.5, -49, .9, 1.7, lambda p: float(edge2(p)) < .8 and np.hypot(*(p - A(DEEP))) > 2.6 and dist(p, main) > .6)
main = np.concatenate([main, rpath, out])
# ---- хар тэмдэгт мод, суудалтай мод (signs.gd өөрөө тавина), нууц чөлөө
rng = np.random.RandomState(74); npath = curve([(11.1, -12.9), (12.8, -13.0), SEAL, SECR], 160)
def nook(x, z, m): return min(np.hypot(x - MARK[0], z - MARK[1]) - .75, max(abs(x - MARK[0]) - .55, abs(z - MARK[1] - .9) - .9), np.hypot(x - SEATT[0], z - SEATT[1]) - .75, max(abs(x - SEATT[0]) - .55, abs(z - SEATT[1] - .7) - .7), float(pocket((x, z))), float(dist(A([x, z]), npath)) - .55) < m
nclear = lambda x, z: float(dist(A([x, z]), npath)) < .45 or np.hypot(x - SECR[0], z - SECR[1]) < .8
for k in inst: inst[k] = [q for q in inst[k] if not (nclear(q[0], q[2]) if k in soft else nook(q[0], q[2], .4))]
solid = [q for q in solid if not nook(q[0], q[1], .4)]; shade = [q for q in shade if not nook(q[0], q[1], .6)]; glow = [q for q in glow if not nook(q[0], q[1], .3)]
for x, z in ((14.4, -11.35), (14.45, -14.1), (15.3, -11.2), (15.5, -14.45)): put('rock', x, z, 1.35, .42, .5)
for i in range(15):
    a = i / 15 * 6.283; q = SECRR + rng.uniform(.55, .85); p = A(SECR) + A([np.cos(a), np.sin(a)]) * q
    if float(seg(p, SEAL, SECR)) > 1.2: put('birch' if i % 3 else 'larchg', *p, rng.uniform(.8, 1.0), .16)
for i in range(7): a = i / 7 * 6.283 + .5; p = A(SECR) + A([np.cos(a), np.sin(a)]) * (SECRR - .35); float(seg(p, SEAL, SECR)) > .8 and put('shroom', *p, rng.uniform(.8, 1.2))
lsoft('grass', 200, 15.5, 20.5, -15.5, -10.5, .6, 1.0, lambda p: np.hypot(p[0] - SECR[0], p[1] - SECR[1]) < SECRR + .3 and not nclear(*p)); lsoft('flower', 60, 15.5, 20.5, -15.5, -10.5, .9, 1.4, lambda p: np.hypot(p[0] - SECR[0], p[1] - SECR[1]) < SECRR + .3 and not nclear(*p))
for q in (MARK, SEATT): solid.append((q[0], q[1], .24, 99., 0.)); shade.append((q[0] + .42, q[1] - .6, 1.0, .6))
side = np.concatenate([side, npath]); inst['leaf'] = list(inst['dead'])
# газрын өнгө: r зам, g сүүдэр, b горхины ёроол, a мөөгний гэрэл
COL = np.zeros((NZ, NX, 4)); dm, ds, dw = dist(GP, main), dist(GP, side), dist(GP, stream); COL[..., 0] = np.maximum(1 - ss(.30, .85, dm), .92 * (1 - ss(.22, .70, ds))); COL[..., 0] = np.maximum(COL[..., 0], .80 * (1 - ss(2.4, 4.4, np.hypot(gx - BOSS[0], gz - BOSS[1])))); COL[..., 0] = np.maximum(COL[..., 0], .85 * (1 - ss(2.8, 5.6, np.hypot(gx - DEEP[0], gz - DEEP[1])))); COL[..., 0] = np.maximum(COL[..., 0], .55 * (1 - ss(.5, 1.7, np.hypot(gx + .3, gz + 27.3)))); COL[..., 0] = np.maximum(COL[..., 0], .60 * (1 - ss(.6, 2.6, np.hypot(gx - GLEN[0], gz - GLEN[1])))); COL[..., 0] = np.maximum(COL[..., 0], .45 * (1 - ss(1.2, 4.2, np.hypot(gx - RIM[0], gz - RIM[1])))); COL[..., 2] = 1 - ss(.75, 1.25, dw)
for L_, ch in ((shade, 1), (glow, 3)):
    for x, z, q, k in L_: d = np.hypot(gx - x, gz - z) / q; COL[..., ch] = np.maximum(COL[..., ch], k * (1 - ss(.30, 1.05, d)))
COL[..., 1] = np.maximum(COL[..., 1], .35 * ss(.2, 2.5, edge3(GP)) * (1 - ss(-86., -90., gz))); COL = (np.clip(COL, 0, 1) * 255).round().astype('u1')
CELL = 4.; CX, CZ = 14, 30; buf = bytearray(struct.pack('<ii3f', NX, NZ, X0, Z0, ST_)); buf += HH.astype('<f4').tobytes() + COL.tobytes() + struct.pack('<i', len(solid)) + A(solid, dtype='<f4').tobytes() + struct.pack('<i', len(stream[::9])) + stream[::9].astype('<f4').tobytes() + struct.pack('<i', len(inst))
for k, L in inst.items():
    L = A(L); ci = np.clip(((L[:, 0] + 28) / CELL).astype(int), 0, CX - 1) + CX * np.clip(((L[:, 2] + 100) / CELL).astype(int), 0, CZ - 1); o = np.argsort(ci, kind='stable'); L = L[o]; off = np.searchsorted(ci[o], np.arange(CX * CZ + 1)); c, s = np.cos(L[:, 3]), np.sin(L[:, 3]); q, y, z = L[:, 4], L[:, 5], np.zeros(len(L))
    T = np.c_[c * q, z, s * q, L[:, 0], z, y, z, L[:, 1], -s * q, z, c * q, L[:, 2]].astype('<f4'); n = k.encode(); buf += struct.pack('<i', len(n)) + n + struct.pack('<i', len(L)) + off.astype('<i4').tobytes() + T.tobytes(); print(k, len(L), end='; ')
open(OUT + 'forest.bin', 'wb').write(buf); print('\ninner trees', inner, 'solids', len(solid), 'bytes', len(buf), 'h', HH.min(), HH.max())
if len(sys.argv) > 1:   # дээрээс харсан бүдүүвч
    from PIL import Image, ImageDraw
    k = 14; im = Image.new('RGB', (int(54 * k), int(121 * k)), (70, 110, 50)); d = ImageDraw.Draw(im); f = lambda p: ((p[0] - X0) * k, (p[1] - Z0) * k); g = np.kron(COL, np.ones((7, 7, 1), 'u1')); im.paste(Image.fromarray(np.uint8(np.clip(A([70, 110, 50]) + g[..., :1] * A([.5, .15, .2]) - g[..., 1:2] * .15 + g[..., 2:3] * A([-.1, .1, .5]) + g[..., 3:4] * A([0, .3, .4]), 0, 255))[:im.height, :im.width]))
    for n, c, r in [('pine', (14, 74, 50), .8), ('scots', (20, 90, 70), .8), ('larchy', (230, 180, 40), .8), ('larchg', (170, 200, 50), .8), ('birch', (120, 200, 80), .7), ('dead', (120, 90, 110), .7), ('ancient', (100, 170, 50), 2.6), ('rock', (150, 150, 150), .4), ('bush', (60, 140, 40), .4), ('menhir', (90, 130, 210), .35), ('shroom', (100, 250, 240), .2), ('deerstone', (240, 220, 180), .5), ('ovoo', (60, 120, 230), .7)]:
        for q in inst.get(n, []): x, y = f((q[0], q[2])); d.ellipse([x - r * k, y - r * k, x + r * k, y + r * k], fill=c, outline=(0, 0, 0))
    d.rectangle([*f(BOX[:2]), *f((BOX[0] + BOX[2], BOX[1] + BOX[3]))], outline=(255, 255, 255), width=2)
    for p in MOBS: x, y = f(p); d.ellipse([x - 8, y - 8, x + 8, y + 8], fill=(220, 40, 40))
    im.save(sys.argv[1])
