#!/usr/bin/env python3
"""Бүлгийн төгсгөлийн загварууд, зураг хэрэглэхгүй, өнгө нь цэгт:
env/zam.glb: хаалт том чулуу (bul), хагархай (hag0-6), модны хар тэмдэг (temdeg), анчны суудал (suudal), аваргын үлдээдэг жимс (jims), аваргын мөрөн дэх суудал (suudal2), нууц замын ороонго (hana0-1), ойн захын уул, хаалга, Саварын сүүдэр (uul, uul_h, savar)
env/buga.glb: буга; env/tuulai.glb: туулай (road.gd хөдөлгөнө)
python3 game/tools/build_road.py [savar.png], дараа нь godot --headless --import. Саварын хүрээ SAVAR-д бичигдсэн; зураг өгвөл дахин мөрлөж хэвлэнэ"""
import sys, numpy as np, build_env as E, build_foes as B
from build_env import A, rgb, add, ico, sweep
from build_foes import ell, cap, body, solid, lock, smooth
from scipy.interpolate import CubicSpline
OUT = E.OUT; E.M.clear(); r = np.random.RandomState(5); mix = lambda a, b, t: a * (1 - t) + b * t
flat = lambda V, F: (V[F].reshape(-1, 3), np.arange(len(F) * 3).reshape(-1, 3))
def fn(V, F): n = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); n = n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-9); return np.repeat(n, 3, 0)
def stone(m, c, s, seed, col, moss=.0, sub=1, jag=.16):   # олон талт чулуу; moss: дээд талын хөвд
    V, F = ico(sub); q = np.random.RandomState(seed); P = V * q.uniform(1 - jag, 1 + jag, len(V))[:, None] * A(s) + A(c); n = fn(P, F)[::3]; k = col * q.uniform(.84, 1.12, len(F))[:, None]
    if moss: g = n[:, 1] * .75 + .55 * V[F].mean(1)[:, 1] > 1.25 - moss; k = np.where(g[:, None], mix(rgb(58, 100, 36), rgb(124, 164, 52), q.uniform(0, 1, (len(F), 1))), k)
    V2, F2 = flat(P, F); add(m, V2, F2, np.repeat(k, 3, 0), N=fn(P, F), ctr=c)
# ---- хаалт чулуу: хавцлыг бүтэн хаана (хагас өргөн 1.75), дунд нь алтан судал (COLOR.a, цохиход гэрэлтэнэ)
ST = rgb(132, 130, 134); stone('bul', (0, .86, 0), (1.72, 1.32, .95), 21, ST, .62, sub=2, jag=.07); stone('bul', (-1.15, .30, .55), (.70, .55, .50), 22, ST * .92, .5); stone('bul', (1.10, .26, .62), (.78, .50, .46), 23, ST * .95, .5); stone('bul', (.10, .10, .88), (.55, .30, .32), 24, ST * .9, .35)
def crack(P, w): P = A(P, float); sweep('bul', P, [w * (1 - .8 * i / (len(P) - 1)) for i in range(len(P))], rgb(74, 66, 70), n=4, sway=.0)
crack([(-.08, 1.95, .62), (.06, 1.62, .86), (-.10, 1.28, .985), (.10, .92, 1.03), (-.02, .55, .99), (.08, .30, .95)], .050); crack([(-.10, 1.28, .985), (-.42, 1.10, .96), (-.62, 1.16, .88), (-.95, .95, .75)], .036); crack([(.10, .92, 1.03), (.46, .98, .97), (.70, .78, .90), (1.02, .84, .72)], .036); crack([(.06, 1.62, .86), (.40, 1.72, .72), (.62, 1.60, .66)], .028)
for i, (c, s) in enumerate([((-.85, 1.30, .1), (.62, .52, .50)), ((.80, 1.32, .0), (.64, .50, .52)), ((0, 1.75, 0), (.52, .40, .46)), ((-1.05, .50, .2), (.60, .50, .52)), ((1.05, .52, .2), (.62, .50, .50)), ((-.05, .95, .35), (.58, .52, .48)), ((.05, .32, .3), (.60, .36, .50))]): stone('hag%d' % i, (0, 0, 0), s, 40 + i, ST * 1.02, .35 if i < 3 else 0.)
HAG = [(-.85, 1.30, .1), (.80, 1.32, .0), (0, 1.75, 0), (-1.05, .50, .2), (1.05, .52, .2), (-.05, .95, .35), (.05, .32, .3)]   # road.gd HAG-тэй ижил
# ---- модны холтос дээрх хар тэмдэг: +z талд, гол нь (0, .78, .235)
PU, PU1 = rgb(120, 40, 190), rgb(214, 120, 255); R0 = .245
def onbark(x, y, d=0.): a = x / R0; return (np.sin(a) * (R0 + d), y, np.cos(a) * (R0 + d))
a_ = np.linspace(-1.05, 1.05, 9); V = [onbark(s * R0 * t, .78 + .30 * u * (1 + .10 * np.sin(t * 9 + u * 3)), .004) for u in (-1, -.5, 0, .5, 1) for t, s in zip(a_, [1] * 9)]; F = [t for j in range(4) for i in range(8) for t in ((j * 9 + i, j * 9 + i + 1, j * 9 + 9 + i), (j * 9 + i + 1, j * 9 + 10 + i, j * 9 + 9 + i))]
add('temdeg', V, F, [rgb(38, 26, 40) * (1 if 0 < k % 9 < 8 and 0 < k // 9 < 4 else 1.7) for k in range(45)], ctr=(0, .78, 0))
def glyph(P, w): P = [onbark(x, .78 + y, .012) for x, y in P]; sweep('temdeg', P, [w * (.55 + .45 * np.sin(np.pi * (i + .5) / len(P))) for i in range(len(P))], [mix(PU, PU1, .5 + .5 * np.sin(i * 1.3)) for i in range(len(P))], n=5, sway=1.)
t = np.linspace(0, 2 * np.pi, 15); glyph([(np.cos(q) * .105, np.sin(q) * .125) for q in t], .017); q = np.linspace(.2, 2 * np.pi * 1.35, 14); glyph([(np.cos(z) * .012 * z * .9, np.sin(z) * .013 * z * .9) for z in q], .014)   # цагираг доторх мушгиа: аваргын цээжний зангилаа мэт
for s in (1, -1): glyph([(s * .09, .07), (s * .15, .13), (s * .155, .20), (s * .11, .235)], .015); glyph([(s * .09, -.08), (s * .14, -.15), (s * .12, -.23), (s * .16, -.27)], .014)
glyph([(0, -.125), (.015, -.19), (-.01, -.27)], .014)
# ---- анчны суудал: мод руу шахсан банз, хоёр тулгуур, түшлэг, дээр нь жимстэй аяга
W0, W1 = rgb(150, 98, 54), rgb(196, 140, 84)
def plank(m, a, b, c, col):   # a: төв, b: хагас хэмжээ, c: x тэнхлэгээр налуу
    k, s = np.cos(c), np.sin(c); V = A([(x, y * k - z * s, y * s + z * k) for x in (-b[0], b[0]) for y in (-b[1], b[1]) for z in (-b[2], b[2])]) + A(a); F = A([(0, 1, 3), (0, 3, 2), (4, 6, 7), (4, 7, 5), (0, 4, 5), (0, 5, 1), (2, 3, 7), (2, 7, 6), (0, 2, 6), (0, 6, 4), (1, 5, 7), (1, 7, 3)]); V2, F2 = flat(V, F); add(m, V2, F2, col, N=fn(V, F), ctr=a, flat=True)
def seat(m, y, z, k):
    for i in range(3): plank(m, (0, y, z + (i - 1) * .098 * k), (.225 * k, .018 * k, .044 * k), 0., W1 * (.92 + .07 * i))
    for i, x in enumerate((-.13, 0, .13)): plank(m, (x * k, y + .15 * k, z - .165 * k), (.052 * k, .15 * k, .014 * k), -.10, W1 * (.9 + .06 * i))
    plank(m, (0, y + .245 * k, z - .150 * k), (.20 * k, .018 * k, .010 * k), -.10, W0)
    for s in (1, -1): sweep(m, [(s * .17 * k, y - .012, z + .10 * k), (s * .15 * k, y - .14 * k, z + .0 * k), (s * .10 * k, y - .27 * k, z - .15 * k)], [.024 * k, .022 * k, .020 * k], W0, n=6); sweep(m, [(s * .205 * k, y + .27 * k, z - .16 * k), (s * .215 * k, y + .12 * k, z - .02 * k), (s * .205 * k, y + .01 * k, z + .11 * k)], .013 * k, W0 * .9, n=5)
seat('suudal', .62, .40, 1.); an = np.linspace(0, 2 * np.pi, 11)
sweep('suudal', [(.0, .64, .42), (.0, .66, .42), (.0, .69, .42)], [.045, .070, .082], rgb(120, 74, 44), n=10)
for i in range(7): a = i * .9; q = .045 if i < 6 else 0; V, F = ico(1); add('jims', V * .026 + A([np.cos(a) * q, .700 + (.02 if i == 6 else 0), .42 + np.sin(a) * q]), F, rgb(206, 34, 40) * (1 + .18 * V[:, 1:2]), ctr=(np.cos(a) * q, .70, .42 + np.sin(a) * q))
for i, x in enumerate((-.26, .27)): lock('suudal', [(x, .60, .30), (x * 1.25, .50, .34), (x * 1.2, .36, .36)], .05, rgb(40, 110, 40), rgb(140, 190, 60), nrm=(0, .3, 1.), th=.25)
for y in (.36, .92): sweep('suudal', [(np.sin(a) * .262, y + .012 * np.sin(a * 3), np.cos(a) * .262) for a in an], .017, rgb(206, 178, 126), n=5)   # олс
seat('suudal2', 0., 0., 1.)
# ---- нууц замын ороонго: хоёр тал нь тусдаа, исгэрэхэд хоёр тийш татагдана (road: x тэнхлэг дагуу). Ногоон, зангилаа нь цагаан цэцэг
G0, G1 = rgb(34, 84, 36), rgb(112, 160, 56)
for h, s in enumerate((1, -1)):
    m = 'hana%d' % h
    for i in range(7):
        q = np.random.RandomState(60 + i + 10 * h); y0 = q.uniform(-.1, .1); z = s * (.95 - .13 * i); P = [(q.uniform(-.12, .12), -.1, z), (q.uniform(-.16, .16), .45, z - s * .10), (q.uniform(-.2, .2), .95, z - s * .32), (q.uniform(-.12, .12), 1.25 - .05 * i, z - s * .62 if i < 4 else z - s * .3)]; f = CubicSpline(np.linspace(0, 1, 4), A(P)); x = np.linspace(0, 1, 12); V = f(x); sweep(m, V, list(np.linspace(.058, .022, 12)), [mix(G0, G1, .5 + .4 * (k % 2)) * .8 for k in range(12)], n=6)
        for k in range(6):
            u = (k + .7) / 6.4; p = f(u); a = q.uniform(0, 6.283); d = A([np.cos(a), .35, np.sin(a)]); lock(m, [p, p + d * .10, p + d * .19 - A([0, .05, 0])], .055, G0, G1 * q.uniform(.9, 1.15), nrm=(0, 1, .2), th=.25, k=4)
        if i % 2 == 0:
            p = f(.62); [lock(m, [p + A([.03, 0, 0]), p + A([.05 + .02 * abs(np.cos(b)), np.cos(b) * .07, np.sin(b) * .07])], .030, rgb(226, 240, 236), rgb(255, 255, 250), nrm=(1, 0, 0), th=.3, k=3) for b in np.linspace(0, 5.03, 5)]; V, F = ico(0); add(m, V * .018 + p + A([.055, 0, 0]), F, rgb(120, 236, 220), sway=.8, ctr=p)
# ---- ойн захаас харагдах уул (хавтгай давхарга, xy хавтгайд, +z нь камер руу). Нэгж: 1 = 1 м, өргөн 130
def poly(m, P, z, col, tri=None):   # гүдгэр бус олон өнцөгтийг чих огтлох аргаар
    P = A(P, float); n = len(P); I = list(range(n)); area = lambda a, b, c: (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0]); s = np.sign(sum(P[i][0] * P[(i + 1) % n][1] - P[(i + 1) % n][0] * P[i][1] for i in range(n))); F = []; guard = 0
    while len(I) > 3 and guard < 9000:
        for k in range(len(I)):
            guard += 1; a, b, c = I[k - 1], I[k], I[(k + 1) % len(I)]
            if area(P[a], P[b], P[c]) * s <= 1e-12: continue
            if any(j not in (a, b, c) and all(area(P[u], P[v], P[j]) * s > -1e-12 for u, v in ((a, b), (b, c), (c, a))) for j in I): continue
            F.append((a, b, c)); I.pop(k); break
        else: break
    F.append(tuple(I[:3])); F = [f if s > 0 else f[::-1] for f in F]; C = A([col(p) for p in P]) if callable(col) else np.tile(col, (n, 1)); add(m, np.c_[P, np.full(n, z)], F, C, N=np.tile(A([0, 0, 1.]), (n, 1)), ctr=(0, 0, z - 9))
AIR = rgb(153, 201, 219); SKY = rgb(58, 118, 186)
Y = [-6, 0, 5, 11, 20, 45]; K = [AIR, AIR, mix(AIR, rgb(255, 226, 178), .55), mix(AIR, SKY, .25), mix(AIR, SKY, .75), SKY * .82]
add('uul', [(x, y, -4) for y in Y for x in (-70, 70)], [t for i in range(5) for t in ((2 * i, 2 * i + 1, 2 * i + 2), (2 * i + 1, 2 * i + 3, 2 * i + 2))], [c for c in K for _ in (0, 1)], N=np.tile(A([0, 0, 1.]), (12, 1)), ctr=(0, 0, -20))
def cloud(x, y, w, h, z, c, seed):
    q = np.random.RandomState(seed); n = 13; P = [(x - w, y)] + [(x - w + 2 * w * (i + 1) / (n + 1), y + h * np.sin(np.pi * (i + 1) / (n + 1)) ** .6 * q.uniform(.6, 1.25)) for i in range(n)] + [(x + w, y)]; poly('uul', P, z, lambda p: mix(c * .93, c, min(1, max(0, (p[1] - y) / h))))
for i, (x, y, w, h) in enumerate([(-22, 17, 9, 1.5), (15, 21, 11, 1.7), (33, 14.5, 8, 1.2), (-41, 22, 10, 1.6), (-4, 25, 7, 1.0)]): cloud(x, y, w, h, -3.5, rgb(250, 246, 238), 5 + i)
def peak(x, w, h, z, rock, seed, snow=.45, haze=0.):   # гурвалжин оргил: зүүн тал нар тусна, баруун тал сүүдэр, цасан малгай шовх ирмэгтэй
    q = np.random.RandomState(seed); L = 6; lf = [(x - w * (t + q.uniform(-.05, .05) * (0 < t < 1)), h * (1 - t ** .92)) for t in np.linspace(0, 1, L)]; rt = [(x + w * .92 * (t + q.uniform(-.05, .05) * (0 < t < 1)), h * (1 - t ** .92)) for t in np.linspace(0, 1, L)]; rd = [(x + w * (.10 * np.sin(i * 2.1 + seed) + .05 * i), h * (1 - t)) for i, t in enumerate(np.linspace(0, 1, L))]
    hz = lambda c, y: mix(c, AIR, np.clip(haze + .55 * (1 - y / h) ** 2.2, 0, 1)); poly('uul', lf + rd[::-1][:-1], z, lambda p: hz(rock * 1.18, p[1])); poly('uul', rt + rd[::-1][:-1], z, lambda p: hz(rock * .72, p[1]))
    sn = snow; ll = [p for p in lf if p[1] > h * (1 - sn)]; rl = [p for p in rt if p[1] > h * (1 - sn)]; y = h * (1 - sn); n = 5
    def cap_(edge, end, c): zig = [(mix(end[0], x + w * .06, i / n), y + h * sn * (.10 + .28 * (i % 2)) - h * .05 * (i % 3)) for i in range(n + 1)]; poly('uul', edge + [end] + zig[1:] , z + .05, lambda p: mix(c, AIR, haze * .7))
    e = lambda S, sg: (x + sg * w * (sn ** (1 / .92)) * (1 if sg < 0 else .92), y); cap_(ll, e(lf, -1), rgb(252, 252, 255)); cap_(rl, e(rt, 1), rgb(176, 200, 228))
RK = rgb(92, 112, 146)
for x, w, h, s in [(-44, 15, 15, 1), (-30, 13, 18.5, 2), (-17, 11, 14.5, 3), (18, 12, 16.5, 4), (31, 14, 19.5, 5), (46, 14, 14, 6), (-56, 14, 17, 7), (58, 14, 18, 8)]: peak(x, w, h, -3 + s * .02, mix(RK, AIR, .42), 10 + s, .50, .36)
for x, w, h, s in [(-36, 13, 12.5, 1), (-24, 12, 15, 2), (24, 12.5, 14, 3), (38, 13, 12, 4), (-50, 14, 13, 5), (52, 14, 13, 6)]: peak(x, w, h, -2 + s * .02, mix(RK, AIR, .16), 30 + s, .42, .16)
# уулын ам: хоёр эгц хана, хооронд нь гэрэлт завсар
CL, CD = rgb(74, 88, 118), rgb(44, 52, 78); hz = lambda c: (lambda p: mix(c, AIR, float(np.clip(.60 * (1 - p[1] / 4.2), 0, .62))))
poly('uul', [(-7.5, -1), (7.5, -1), (7.5, 10), (-7.5, 10)], -1.5, lambda p: mix(rgb(255, 236, 190), AIR, np.clip(p[1] / 11, 0, 1)))
WL = [(-3.2, -1), (-3.5, 2.6), (-3.0, 4.6), (-3.9, 7.2), (-3.4, 9.4), (-4.7, 12.2), (-5.4, 15.8), (-7.2, 18.6), (-8.3, 16.9), (-10.2, 17.6), (-12.4, 13.2), (-15.2, 11.6), (-18.5, 7.0), (-23, 4.0), (-29, 0), (-29, -1)]; WR = [(-x * 1.03, y * .94 + .25 * np.sin(x)) for x, y in WL]
for s, W in ((-1, WL), (1, WR)):
    poly('uul', W, -1. + .02 * s, hz(mix(CL, CD, .35 if s < 0 else .62))); q = np.random.RandomState(3 + s)
    for i in range(1, 7): a, b = A(W[i]), A(W[i + 1]); c = a + A([s * q.uniform(1.4, 3.2), q.uniform(-2.4, -.6)]); poly('uul', [a, b, c], -.9 + .01 * i, hz(mix(CL, CD, .85) if i % 2 else mix(CL, rgb(150, 160, 184), .38)))   # талууд
    for i in range(5, 11): a, b = A(W[i]), A(W[i + 1]); m_ = (a + b) / 2 + A([s * .25, -1.5 - .5 * (i % 2)]); poly('uul', [a, b, m_], -.8 + .01 * i, rgb(246, 249, 255) if s < 0 and i < 8 or s > 0 and i >= 8 else rgb(186, 206, 232))   # цас
# дов толгод: урд хормой, ойн ногоон руу уусна
for i, (z, y0, amp, c) in enumerate([(-.6, 2.4, .9, mix(rgb(110, 150, 120), AIR, .55)), (-.3, 1.5, .7, mix(rgb(112, 156, 96), AIR, .45)), (0., .6, .5, mix(rgb(110, 160, 84), AIR, .34))]):
    x = np.linspace(-70, 70, 41); y = y0 + amp * np.sin(x * .13 + i * 2) + amp * .5 * np.sin(x * .31 + i) - (1.1 * np.exp(-(x / 5.) ** 2) if i < 2 else .5 * np.exp(-(x / 6.) ** 2)); V = np.r_[np.c_[x, y, np.full(41, z)], np.c_[x, np.full(41, -6.), np.full(41, z)]]; k = np.arange(40); add('uul', V, np.r_[np.c_[k + 41, k + 42, k], np.c_[k + 42, k + 1, k]], np.r_[np.tile(c, (41, 1)), np.tile(mix(c, AIR, .85), (41, 1))], N=np.tile(A([0, 0, 1.]), (82, 1)), ctr=(0, 0, z - 9))
# чулуун хаалга, Саварын сүүдэр: тусдаа тор (savar), гол нь хаалганы голын доор
SH = rgb(20, 22, 38); RIMC = rgb(92, 92, 128)
SAVAR = None
def trace(path):   # эзний зургийн «чулуу өргөсөн» дүрийн хүрээг мөрлөнө, өргөсөн чулууг нь хасна
    from PIL import Image; from skimage import measure, morphology
    i = np.asarray(Image.open(path).convert('RGB')).astype(float); h, w = i.shape[:2]; c = i[int(h * .54):, int(w * .34):int(w * .60)]; bg = c[5, -5]; m = np.abs(c - bg).sum(-1) > 60; l = measure.label(m); m = l == np.argmax(np.bincount(l[l > 0])); from scipy import ndimage as nd; m = nd.binary_fill_holes(morphology.binary_opening(m, morphology.disk(2)))
    yy, xx = np.mgrid[:m.shape[0], :m.shape[1]]; top = np.interp(xx, [18, 365], [152, 92]); m &= ~((yy < top) & ~((np.hypot((xx - 118) / 34, (yy - 143) / 30) < 1) | (np.hypot((xx - 285) / 34, (yy - 113) / 34) < 1) | (np.abs(xx - 190) < 26) & (yy > 118)))
    m = nd.binary_fill_holes(m); l = measure.label(m); m = l == np.argmax(np.bincount(l[l > 0])); C = max(measure.find_contours(np.pad(m, 1).astype(float), .5), key=len); C = measure.approximate_polygon(C, 1.6)[:-1]; P = np.c_[C[:, 1] - 195, m.shape[0] - C[:, 0]]; P[:, 1] -= P[:, 1].min(); return P / np.ptp(P[:, 1])
S_FILE = __file__.replace('build_road.py', 'savar_hure.txt')
if len(sys.argv) > 1: np.savetxt(S_FILE, trace(sys.argv[1]), fmt='%.4f')
SAVAR = np.loadtxt(S_FILE); H = 2.5
poly('savar', SAVAR * H, .3, lambda p: mix(SH, rgb(52, 48, 74), .35 * p[1] / H))
hy = 2.32   # хаалганы доод ирмэг: гар, мөрөн дээр нь
def slab(P, z, c): poly('savar', P, z, c)
D0 = [(-3.6, hy - .42), (-2.2, hy - .25), (0, hy + .02), (1.5, hy + .20), (3.9, hy + .52), (3.75, 8.3), (2.9, 9.1), (.8, 8.75), (-1.2, 9.0), (-3.2, 8.2), (-3.75, 7.0)]; slab(D0, .1, lambda p: mix(rgb(40, 42, 64), rgb(70, 72, 100), np.clip((p[1] - hy) / 7, 0, 1)))
for q in ([(-3.6, hy - .42), (-2.2, hy - .25), (0, hy + .02), (1.5, hy + .20), (3.9, hy + .52), (3.9, hy + .74), (1.5, hy + .43), (0, hy + .26), (-2.2, hy), (-3.6, hy - .16)],): slab(q, .2, SH * 1.1)   # доод ирмэгийн зузаан
ME = [[(-2.6, 3.2), (-2.6, 7.4), (2.7, 7.8), (2.8, 3.9)], [(-2.0, 3.9), (-2.0, 6.7), (2.1, 7.0), (2.15, 4.5)]]
for L_ in ME:
    L_ = L_ + [L_[0]]
    for a, b in zip(L_, L_[1:]): a, b = A(a), A(b); d = (b - a) / np.linalg.norm(b - a); n = A([-d[1], d[0]]) * .055; slab([a - n, b - n, b + n, a + n], .22, rgb(112, 108, 140))
for i in range(5): x = -1.35 + i * .72; y = 5.45 + .06 * i; [slab([(x + (u - .2) * k_, y + (v - .3) * k_), (x + (u - .2 + (.09 if w else .40)) * k_, y + (v - .3) * k_), (x + (u - .2 + (.09 if w else .40)) * k_, y + (v - .3 + (.60 if w else .09)) * k_), (x + (u - .2) * k_, y + (v - .3 + (.60 if w else .09)) * k_)], .23, rgb(120, 116, 150)) for k_ in ((1, -1)[i % 2],) for u, v, w in ((0, 0, 0), (0, 0, 1), (.31, .0, 1), (.15, .28, 0), (.15, .28, 1))]
for i, (x, y, z) in enumerate([(-2.6, .35, .32), (2.4, .25, .28), (-1.7, .15, .18), (3.0, .5, .20), (1.6, .10, .15), (-3.1, .2, .22)]): a = np.arange(7) / 7 * 6.283 + i; poly('savar', np.c_[x + np.cos(a) * z, y * .5 + np.abs(np.sin(a)) * z * .9], .35, SH * 1.2)
print({k: sum(len(w[3]) for w in v) for k, v in E.M.items()}); E.write(OUT + 'zam.glb')

# ================ буга
E.M.clear(); C1, C0, BL, HF, AN = rgb(196, 124, 66), rgb(134, 76, 42), rgb(244, 226, 196), rgb(60, 44, 42), rgb(226, 196, 150)
def coat(V, N): k = smooth(N[:, 1] * .5 + .5, .10, .75)[:, None]; b = smooth(-N[:, 1], .55, .9)[:, None]; return (C0 * (1 - k) + C1 * k) * (1 - b) + BL * b
P = dict(body=(0, .62, 0), neck=(0, .68, .26), head=(0, .98, .40), tail=(0, .72, -.33), fuL=(.075, .54, .22), flL=(.076, .30, .225), buL=(.078, .56, -.23), blL=(.080, .32, -.275))
for k in list(P):
    if k.endswith('L'): P[k[:-1] + 'R'] = (-P[k][0],) + P[k][1:]
solid('body', body([(ell((0, .62, 0), (.125, .140, .30)), 0, 1), (ell((0, .635, .20), (.118, .150, .14)), .05, 1), (ell((0, .64, -.20), (.125, .140, .15)), .05, 1), (cap((0, .68, .22), (0, .80, .30), .088, .070), .06, 1)]), (-.16, .44, -.40), (.16, .88, .40), .026, coat)
solid('neck', body([(cap((0, .68, .27), (0, .97, .385), .080, .052), 0, 1)]), (-.12, .56, .16), (.12, 1.05, .47), .024, coat)
def face(V, N): c = coat(V, N); m = smooth(V[:, 2], .555, .585)[:, None]; return c * (1 - m) + HF * m
HB = body([(ell((0, .985, .42), (.056, .060, .070)), 0, 1), (cap((0, .970, .45), (0, .925, .56), .044, .030), .03, 1), (ell((0, .918, .575), (.030, .026, .026)), .02, 1)]); solid('head', HB, (-.09, .86, .32), (.09, 1.07, .63), .0165, face)
for s in (1, -1):
    V, F = ico(1); c = A([s * .050, .995, .458]); add('head_n', V * A([.010, .017, .015]) + c, F, rgb(34, 20, 18), ctr=c); c = A([s * .057, 1.001, .464]); add('head_n', V * .005 + c, F, rgb(255, 255, 250), sway=.6, ctr=c)
    lock('head', [(s * .045, 1.02, .39), (s * .11, 1.055, .375), (s * .165, 1.045, .37)], .040, C1, C1 * 1.05, nrm=(0, 0, 1.), th=.4, k=5)
    T = [(s * .028, 1.03, .40), (s * .075, 1.13, .36), (s * .135, 1.24, .33), (s * .145, 1.37, .36), (s * .105, 1.47, .40)]; sweep('head', T, [.017, .016, .014, .011, .004], [AN * .75, AN * .85, AN, AN * 1.05, AN * 1.1], n=6)
    for i, d, l in ((1, (.25 * s, .35, .9), .12), (2, (.8 * s, .55, .25), .13), (3, (.75 * s, .65, -.2), .10)): p = A(T[i]); d = A(d) / np.linalg.norm(d); sweep('head', [p, p + d * l * .55 + A([0, .01, 0]), p + d * l + A([0, .035, 0])], [.012, .009, .003], [AN * .9, AN, AN * 1.1], n=5)
lock('tail', [(0, .73, -.31), (0, .72, -.37), (0, .65, -.40)], .042, C0, BL, nrm=(0, .3, -1.), th=.6, k=5)
def leg(V, N): q = smooth(-V[:, 1], -.16, -.05)[:, None]; return coat(V, N) * (1 - q) + C0 * .8 * q
for f, x, z, z2, y in (('f', .075, .22, .225, .30), ('b', .078, -.23, -.275, .32)):
    solid(f + 'uL', body([(cap((x, .57, z), (x, y, z2), .062 if f == 'f' else .080, .032), 0, 1)]), (x - .10, y - .06, min(z, z2) - .11), (x + .10, .68, max(z, z2) + .11), .023, coat); sweep(f + 'lL', [(x, y + .02, z2), (x, y * .55, z2 + .01), (x, .06, z2 + .005)], [.031, .021, .020], [C1 * .9, C0, C0 * .8], n=8); sweep(f + 'lL', [(x, .065, z2 + .005), (x, .02, z2 + .018), (x, .0, z2 + .02)], [.022, .028, .029], HF, n=8)
    for m in ('uL', 'lL'): B.flipx(f + m, f + m[0] + 'R')
print({k: sum(len(w[3]) for w in v) for k, v in E.M.items()})
def rel(P):   # цэгүүдийг хэсгийн тэнхлэгээс
    for k in E.M: E.M[k] = [(V - A(P[k.replace('_n', '')]), N, C, F) for V, N, C, F in E.M[k]]
rel(P); E.write(OUT + 'buga.glb', {k: P[k.replace('_n', '')] for k in E.M})
# ================ туулай
E.M.clear(); C1, C0, BL = rgb(206, 172, 132), rgb(140, 106, 78), rgb(250, 242, 228); P = dict(body=(0, .105, 0), head=(0, .175, .085), earL=(.022, .225, .07), earR=(-.022, .225, .07), leg=(0, .07, -.05), arm=(0, .06, .07))
solid('body', body([(ell((0, .10, -.02), (.068, .070, .105)), 0, 1), (ell((0, .125, .06), (.050, .056, .055)), .03, 1), (ell((0, .115, -.128), (.026, .026, .024)), .012, 1)]), (-.09, .01, -.17), (.09, .20, .13), .0145, lambda V, N: np.where(V[:, 2:] < -.118, BL, coat(V, N)))
solid('head', body([(ell((0, .180, .10), (.043, .044, .050)), 0, 1), (ell((0, .168, .138), (.024, .020, .020)), .015, 1)]), (-.06, .12, .03), (.06, .24, .18), .0115, coat)
for s, k in ((1, 'earL'), (-1, 'earR')): lock(k, [(s * .020, .215, .075), (s * .034, .275, .055), (s * .036, .335, .035)], .020, C1, C0, nrm=(0, .2, 1.), th=.4, k=6); V, F = ico(1); c = A([s * .036, .190, .124]); add('head_n', V * A([.007, .011, .010]) + c, F, rgb(30, 18, 18), ctr=c)
V, F = ico(0); add('head_n', V * .007 + A([0, .175, .158]), F, rgb(220, 120, 120), ctr=(0, .175, .158))
for s in (1, -1): solid('leg', body([(ell((s * .048, .055, -.045), (.026, .046, .055)), 0, 1), (cap((s * .050, .014, -.06), (s * .050, .012, .015), .014, .011), .015, 1)]), (s * .048 - .04, -.01, -.12), (s * .048 + .04, .12, .05), .013, coat); sweep('arm', [(s * .028, .075, .075), (s * .028, .03, .088), (s * .028, .008, .10)], [.016, .012, .013], [C1, C1, BL], n=6)
rel(P); print({k: sum(len(w[3]) for w in v) for k, v in E.M.items()}); E.write(OUT + 'tuulai.glb', {k: P[k.replace('_n', '')] for k in E.M})
