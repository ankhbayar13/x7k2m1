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
# газрын зураг, ургамлын байрлал: build_map.py
