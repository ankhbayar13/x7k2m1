#!/usr/bin/env python3
"""3D Алтанцээж: game/d3/tseej.glb. build3d.py-ийн хэрэгсэл, яс, build_munkh.py-ийн гарыг хэрэглэнэ. Эзний зураг: art/tsarai/altantseej.png.
Хэсэг: body (толгой, бие, ханцуй), stand (хормой, гутал), sit (завилсан хөл), sword (гартаа барьсан таяг), hilt (сууж байхад дэргэд нь газарт шаасан таяг), bowl (аяга). Суух, зогсохыг d3/tseej3d.gd солино.
build3d.py өөрөө дуудна"""
import build3d as B, build_munkh as K, numpy as np
from build3d import A, add, loft, tube, ring, ball, strand, pipe, curve, smooth, grid, uvr, SKIN
c_ = lambda *v: A(v) / 255
GRN, GRN2, GLD, GLD2, SASH, BOOT, INNER, WOOD, BRZ, SILV = c_(40, 80, 58), c_(26, 54, 40), c_(246, 184, 52), c_(206, 138, 34), c_(178, 120, 68), c_(98, 68, 54), c_(66, 48, 42), c_(118, 76, 50), c_(196, 138, 62), c_(196, 192, 198)
H1, H2, H3 = c_(174, 167, 172), c_(200, 194, 198), c_(134, 127, 134)
X_ = lambda n: np.tile(A([1., 0, 0]), (n, 1)); Z_ = lambda n: np.tile(A([0, 0, 1.]), (n, 1)); Y_ = lambda n: np.tile(A([0, 1., 0]), (n, 1)); nrm = lambda v: v / np.linalg.norm(v)
SEAT = .335   # sit торны газрын түвшин (d3/tseej3d.gd SEAT)
# цээжний хэлбэр
KY = A([.470, .50, .54, .60, .645, .672, .692, .706]); RX = curve(KY, [.094, .092, .094, .102, .110, .104, .076, .055]); ZF = curve(KY, [.072, .071, .074, .080, .078, .069, .058, .052]); ZB = curve(KY, [.068, .068, .072, .077, .076, .072, .069, .066])
def on(x, y, o=.002): x = np.asarray(x, float); return np.stack([x, y, ZF(y) * np.clip(1 - np.abs(x / RX(y)) ** 2.3, 0, 1) ** (1 / 2.3) - .004 + o], -1)
def ribbon(C, N, w, bone, rep=1., tex='tgm', th=.0045, m=12, mesh=None, col=1.):
    from scipy.interpolate import CubicSpline
    C, N = A(C, float), A(N, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; s /= s[-1]; k = np.linspace(0, 1, m); C, N = CubicSpline(s, C)(k), CubicSpline(s, N)(k); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); X = np.cross(T, N); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T)
    V, F, t, kk = loft(C, X, Z, np.full(m, w), np.full(m, th), np.full(m, th), 8, 4); add(V, F, col, bone, mesh, uv=None if tex is None else uvr(tex, kk * rep, .5 + .5 * np.sign(np.cos(t)) * np.abs(np.cos(t)) ** .5), shade=.8)
def main():
    J = B.J; B.M.clear(); B.CUR = 'body'; B.LOD = .56
    U = 1.16e-3; CH = .738; hp = lambda x, y, z: np.stack([np.asarray(x) * U, CH + np.asarray(y) * U, np.asarray(z) * U - .012], -1); h1 = lambda p: hp(*p)
    ys = B.ys; B.U, B.CH, B.hp, B.NOSE, B.EAR, B.EARX = U, CH, hp, 18, .98, -16
    B.wx = curve(ys, [11, 18, 26, 34, 44, 53, 58, 60, 61, 62, 60, 54, 40, 22, 2]); B.zf = curve(ys, [74, 86, 92, 93, 92, 94, 95, 94, 97, 99, 95, 83, 59, 33, 2]); B.zb = curve(ys, [56, 46, 32, 16, -6, -36, -60, -74, -82, -85, -81, -70, -51, -28, -6]); B.HAIR = ''
    J['head'][:] = (0, .705, -.005); B.head(); ctr = h1((0, 100, -20))
    # ---- үс: духнаас хойш самнасан
    EC, ER = A([0, 124, 1.]), A([68, 101, 98.]); V, F = ball((0, 0, 0), (1, 1, 1), 34, 22); P = EC + V * ER; c = P[F].mean(1); hide = (c[:, 2] > 26) & (c[:, 1] < 150 - .012 * c[:, 0] ** 2) | (c[:, 1] < 104) & (c[:, 2] > -10); add(hp(*P.T), F[~hide], H3, 'head', out=ctr, shade=.8, ol=0, sn=hp(*P.T) - ctr)
    dr = lambda az, el: A([np.sin(np.radians(az)) * np.cos(np.radians(el)), np.sin(np.radians(el)), np.cos(np.radians(az)) * np.cos(np.radians(el))]); pr = lambda k: (.74 + .26 * np.sin(np.clip(k / .45, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 3.2, 0, 1) ** .8 + .003
    for i, az in enumerate([0, 17, -17, 34, -34, 51, -51, 68, -68, 86, -86]):
        a = abs(az); s = np.sign(az); d0 = dr(az, np.interp(a, [0, 17, 34, 51, 68, 86], [18, 21, 19, 12, 3, -4])); m1 = nrm(A([np.sin(np.radians(az)) * (.62 + .30 * a / 86), np.interp(a, [0, 86], [.86, .22]), np.interp(a, [0, 86], [.30, .05])])); m2 = nrm(A([np.sin(np.radians(az)) * .66, np.interp(a, [0, 86], [.72, .05]), -.62])); d1 = nrm(A([s * .30 - .08, -.62, -.80]))
        strand([h1(EC + d * ER * r) for d, r in ((d0, 1.035), (nrm(d0 + m1), 1.085), (m1, 1.085), (m2, 1.075), (d1, 1.05))], (20 if a < 60 else 21) * U, 'head', ctr, tex='white', c=[H1, H2, H1 * .94, H2 * .95][i % 4], th=.42, m=11, n=7, ol=(.5, .95), soft=.45, prof=pr)
    for s in (1, -1):   # чихний ард унжсан хэсэг, санчиг
        strand([h1(p) for p in [(s * 60, 118, 24), (s * 74, 96, -8), (s * 73, 66, -30), (s * 50, 34, -46)]], 24 * U, 'head', ctr, tex='white', c=H1, th=.50, m=10, n=7, ol=(.3, 1.), soft=.5); strand([h1(p) for p in [(s * 58, 146, 42), (s * 63, 122, 36), (s * 63, 100, 26), (s * 61, 86, 22)]], 10 * U, 'head', ctr, tex='white', c=H2, th=.35, m=7, n=5, ol=(.2, .7), soft=.6)
    strand([h1(p) for p in [(30, 70, -82), (10, 48, -84), (-22, 30, -76), (-52, 22, -52)]], 30 * U, 'head', ctr, tex='white', c=H1 * .95, th=.55, m=9, n=7, soft=.5, prof=lambda k: np.full_like(k, 1.))
    # сахал
    for s in (1, -1): strand([h1(p) for p in [(s * -1, 51.5, 108), (s * 12, 51, 107), (s * 26, 44, 100), (s * 37, 37, 90), (s * 44, 40, 84)]], 7.4 * U, 'head', h1((0, 40, 40)), tex='white', c=H2, th=.62, m=11, n=6, ol=(.6, .9), soft=.5, prof=lambda k: (.70 + .30 * np.sin(np.clip(k / .5, 0, 1) * np.pi)) * np.clip(1 - k ** 2.4, 0, 1) ** .8 + .004)
    for x, w, L, c in ((0, 15, 1., H2), (-8, 9, .82, H1), (8, 9, .82, H1 * .95)): strand([h1(p) for p in [(x, 21, 98), (x * .95, 4, 103), (x * .7, -20 * L, 102), (x * .3, -52 * L, 97)]], w * U, 'head', h1((0, -10, 40)), tex='white', c=c, th=.50, m=9, n=7, ol=(.3, 1.), soft=.5, prof=lambda k: (.62 + .38 * np.sin(np.clip(k / .55, 0, 1) * np.pi)) * np.clip(1 - k ** 2.2, 0, 1) ** .9 + .003)
    # сүлжээ: баруун мөрөн дээгүүр урагш
    from scipy.interpolate import CubicSpline
    P = A([h1((-50, 26, -52)), (-.088, .745, -.040), (-.092, .722, .030), (-.084, .672, .086), (-.082, .600, .098), (-.084, .545, .094)]); q = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; L = q[-1]; f = CubicSpline(q / L, P); n = 10; W = lambda k: [('head', 1 - k + 1e-6), ('chest', k)]
    for i in range(n * 2):
        k = (i + .5) / (n * 2); T = nrm(f(k, 1)); N = nrm(f(k) - A([-.055, .60, -.01])); N = nrm(N - T * (N @ T)); X = np.cross(T, N); s = 1 if i % 2 else -1; w = (.0235 - .004 * k); an = np.radians(34) * s; T2 = T * np.cos(an) - X * np.sin(an); X2 = np.cross(T2, N); V, F = ball((0, 0, 0), (1, 1, 1), 11, 8); p = f(k) + X * s * w * .36
        add(p + V[:, [0]] * X2 * w * .62 + V[:, [1]] * T2 * w * 1.02 + V[:, [2]] * N * w * .62, F, [H1, H2][i // 2 % 2] * (1 if s > 0 else .93), W(np.full(len(V), smooth(A(k), .05, .5))), out=p, shade=.8)
    e = P[-1]; T = nrm(f(1, 1)); V, F, _, _ = ring(e, T, .0175, .004, .015, 14); add(V, F, SILV, 'chest'); V, F, _, _ = ring(e + T * .024, T, .0165, .005, .009, 14); add(V, F, GLD, 'chest')
    strand([e + T * .028, e + T * .055 + A([-.003, 0, .004]), e + T * .085, e + T * .118], .021, 'chest', e + A([0, -.05, -.05]), nr=(0, 0, 1.), tex='white', c=H2, th=.7, m=9, n=7, ol=(.6, 1.), soft=.3, prof=lambda k: (.62 + .38 * np.sin(np.clip(k / .6, 0, 1) * np.pi)) * np.clip(1 - k ** 2.4, 0, 1) ** .9 + .003)
    # ---- бие
    y = np.linspace(.470, .706, 11); m = len(y); V, F, t, _ = loft(np.c_[np.zeros(m), y, np.full(m, -.004)], X_(m), Z_(m), RX(y), ZF(y), ZB(y), 38, 2.3); q = smooth(V[:, 1], .50, .57); add(V, F, GRN * (1 - .10 * (np.sin(t * 5 + V[:, 1] * 30) > .7))[:, None], [('belly', 1 - q + 1e-6), ('chest', q)], out=(0, .58, 0), shade=.9)
    for s in (1, -1): x = A([.012, .034, .062, .088]) * s; yy = A([.622, .652, .678, .690]); C = on(x, yy, .004); C[3] = (.090 * s, .698, .010); ribbon(C, [(0, .1, 1), (s * .1, .35, 1), (s * .2, .8, .8), (s * .2, 1, .1)], .0165, 'chest', .42)
    x = A([.004, -.022, -.050, -.074]); ribbon(on(x, A([.612, .570, .532, .500]), .004), [(0, 0, 1)] * 2 + [(-.3, 0, 1), (-.7, 0, .8)], .0155, [('chest', .6), ('belly', .4)], .42)
    # босоо зах: ногоон, алтан ирмэгтэй, урдаа задгай
    a = np.linspace(np.radians(112), np.radians(428), 19); g = lambda a, h, o: np.stack([np.cos(a) * (.056 + .006 * h + o), .698 + .048 * h + .006 * h * -np.sin(a), np.sin(a) * (.055 + .006 * h + o) - .008], -1); V = np.concatenate([g(a, h, 0) for h in (0., .5, 1.)]); F = grid(3, 19, False); add(V, F, GRN, 'chest', out=(0, .72, -.006), shade=.8); add(V * 1., F[:, ::-1], GRN2, 'chest', ol=0, out=None); B.M['body'].pop(); I = np.concatenate([g(a, h, -.004) for h in (0., .5, 1.)]); add(I, F, GRN2, 'chest', out=(0, .72, -.006), ol=0); x_ = B.M['body'].pop(); B.M['body'].append((x_[0], -x_[1]) + x_[2:6] + (x_[6][:, ::-1],) + x_[7:])
    E_ = np.r_[g(np.full(5, a[0]), np.linspace(-.25, 1, 5), .001), g(a, 1., .001)[1:-1], g(np.full(5, a[-1]), np.linspace(1, -.25, 5), .001)]; pipe(E_, .0066, GLD, 'chest')
    # нарны товруу
    o = on(0, .618, .012); 
    for i in range(8): a = i / 8 * 2 * np.pi + np.pi / 2; d = A([np.cos(a), np.sin(a), 0]); s = A([-d[1], d[0], 0]); r = .043 if i % 2 == 0 else .036; V = A([o + d * .018 + s * .010, o + d * .018 - s * .010, o + d * r, o + d * .020 + A([0, 0, .009]), o + d * .018 - A([0, 0, .006])]); add(V, [(0, 3, 2), (3, 1, 2), (0, 2, 4), (1, 4, 2), (0, 4, 3), (1, 3, 4)], GLD, 'chest', out=V.mean(0))
    V, F, _, _ = ring(o + A([0, 0, .003]), (0, 0, 1), .0195, .005, .007, 18, ref=(0, 1, 0)); add(V, F, GLD2 * 1.1, 'chest'); V, F = ball(o + A([0, 0, .003]), (.016, .016, .011), 14, 9); add(V, F, c_(255, 214, 90), 'chest', out=o)
    for s in (1, -1): arm(s)
    # бүс, зангилаа, унжсан үзүүр, уут
    y0 = .492; m = 8; k = np.linspace(0, 1, m); bu = .008 + .003 * np.abs(np.sin(k * 3 * np.pi)); V, F, t, KK = loft(np.c_[np.zeros(m), y0 - .030 + .060 * k, np.full(m, -.004)], X_(m), Z_(m), .096 + .008 * (1 - k) + bu, .075 + .008 * (1 - k) + bu, .072 + .008 * (1 - k) + bu, 36, 2.3); W = [('pelvis', .5), ('belly', .5)]; add(V, F, SASH * (1.10 - .34 * (1 - np.abs(np.sin(KK * 3 * np.pi)) ** .5))[:, None], W)
    B.CUR = 'stand'; k = np.linspace(0, 1, 8); C = np.c_[.026 + .012 * k, y0 + .010 - .185 * k, .086 + .046 * k]; V, F, t, kk = loft(C, X_(8), np.tile(A([0, .25, 1.]), (8, 1)), .017 + .006 * k, np.full(8, .0045), np.full(8, .0045), 9, 2.6); add(V, F, SASH * 1.06, 'pelvis')
    c = A([.078, .418, .098]); V, F = ball((0, 0, 0), (1, 1, 1), 16, 11); V[:, 1] -= .25 * np.maximum(V[:, 1], 0); add(c + V * A([.032, .036, .018]), F, c_(108, 72, 52), 'pelvis', out=c); V, F, _, _ = ring(c + A([0, .024, 0]), (0, 1, 0), .021, .005, .006, 14, .62); add(V, F, c_(132, 90, 62), 'pelvis')
    for s in (1, -1): pipe(A([c + A([s * .016, .026, .004]), c + A([s * .014, .070, -.012])]), .0035, GLD, 'pelvis')
    robe(); [boot(s) for s in (1, -1)]; B.CUR = 'sit'; seated(); B.CUR = 'body'; K.hands(); staff(); bowl()
    print('Алтанцээж'); B.write(B.OUT + 'tseej.glb', whole=('body', 'stand', 'sit'), own=False)
def arm(s):
    """мөрнөөс бугуй хүртэл тэлсэн өргөн ханцуй, алхан хээтэй захтай; дотор нь бор ханцуй"""
    J = B.J; S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; ref = (0, 0, 1); d1 = nrm(b - a); d2 = nrm(c - b); top = a - d1 * .028 - A([.006, 0, 0]); end = c - d2 * .020
    k = np.linspace(0, 1, 13); L1, L2 = np.linalg.norm(b - top), np.linalg.norm(end - b); s_ = k * (L1 + L2); P = np.where((s_ < L1)[:, None], top + d1 * s_[:, None], b + d2 * (s_ - L1)[:, None]); r = curve([0, .06, .16, .40, .60, .82, 1], [.012, .034, .043, .045, .050, .061, .070])(k); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); X = np.cross(D, A(ref, float)); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, D)
    V, F, t, kk = loft(P, X, Z, r * .86, r, r, 24); q = kk * (L1 + L2); e = smooth(q, L1 - .035, L1 + .035); w0 = 1 - smooth(kk, 0, .16); fold = (np.sin(t * 2 + kk * 7) > .74) & (kk > .2) & (kk < .72); W = [('chest', w0 + 1e-6), ('uarm' + S_, (1 - w0) * (1 - e) + 1e-6), ('farm' + S_, (1 - w0) * e + 1e-6)]; F = F[(F < 13 * B.lod(24) + 1).all(1)]; add(V * m, F, np.where((kk > .79)[:, None], GLD, GRN * (1 - .16 * fold)[:, None]), W, out=(top + end) / 2 * m, shade=.9)
    ks = A([.785, .86, .925]); n = 28; tt = np.linspace(0, 2 * np.pi, n + 1); V = []; UV = []   # алхан хээтэй зурвас
    for j, q in enumerate(ks): i = q * 12; i0 = int(i); g = i - i0; mix = lambda M_: M_[i0] * (1 - g) + M_[min(i0 + 1, 12)] * g; V.append(mix(P) + np.cos(tt)[:, None] * mix(X) * (mix(r) * .86 + .003) + np.sin(tt)[:, None] * mix(Z) * (mix(r) + .003)); UV.append(uvr('tgm', tt / 2 / np.pi, np.full(n + 1, j / 2.)))
    add(np.concatenate(V) * m, grid(3, n + 1, False), 1., 'farm' + S_, uv=np.concatenate(UV), out=(b + d2 * .05) * m, shade=.9, ol=0)
    V, F, _, _ = ring(end, d2, .0675, .006, .009, 26, 1.16); add(V * m, F, GLD, 'farm' + S_); n = 16; q = np.arange(n) / n * 2 * np.pi; x, z = X[-1], Z[-1]; V = np.r_[[end + d2 * .0095], end + d2 * .0095 + (np.cos(q)[:, None] * x * .86 + np.sin(q)[:, None] * z) * .0655]; add(V * m, np.c_[np.zeros(n, int), 1 + np.arange(n), 1 + (np.arange(n) + 1) % n], INNER * .55, 'farm' + S_, ol=0, out=(end - d2 * .1) * m)
    V, F, _, _ = tube(end - d2 * .02, c + d2 * .010, .032, .029, 16, 4); add(V * m, F, INNER * 1.25, 'farm' + S_, shade=.8)
def robe():
    """урт хормой: доод зах нь үүлэн хээтэй, урд нь ташуу давхарласан хөвөөтэй"""
    n = 57; t = np.linspace(-np.pi / 2, 1.5 * np.pi, n); y = A([.505, .46, .40, .33, .262, .205, .158]); k = (.505 - y) / .347; V = []
    for q, h in zip(k, y): r = .094 + .092 * q ** .9; w = .006 * np.sin(t * 9) * q; V.append(np.stack([np.cos(t) * (r + w), np.full(n, h) + .006 * np.sin(t * 9) * (q == 1), np.sin(t) * (r * .84 + w) - .004], -1))
    V = np.concatenate(V); F = grid(7, n, False); body = F.max(1) < 5 * n; ctr = (0, .33, 0); fold = np.sin(np.tile(t, 7) * 9 + .6); add(V, F[body], GRN * (1 + .10 * fold)[:, None], 'pelvis', out=ctr, shade=.9); H = V[4 * n:]; vv = np.repeat([0, .5, 1.], n); add(H, grid(3, n, False), 1., 'pelvis', uv=uvr('tgh', np.tile(np.linspace(0, 1, n), 3), .06 + .94 * vv), out=(0, .2, 0), shade=.9)
    I = V[2 * n:] * A([.97, 1, .97]); add(I, grid(5, n, False), GRN2 * .75, 'pelvis', out=ctr, ol=0); x = B.M['stand'].pop(); B.M['stand'].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:]); pipe(np.r_[V[6 * n:], V[6 * n:6 * n + 1]] - A([0, .001, 0]), .0055, GLD, 'pelvis', n=5)
    f = lambda x, q: A([x, .505 - .347 * q, np.sqrt(max(.01, 1 - (x / (.094 + .092 * q ** .9)) ** 2)) * (.094 + .092 * q ** .9) * .84 + .001]); ribbon([f(-.022 - .030 * q, q) for q in (.06, .3, .6, .97)], [(-.2, .2, 1)] * 4, .0135, 'pelvis', .8, m=9)
def boot(s):
    K.PANT, K.BOOT, K.BOOT2 = c_(58, 44, 40), BOOT, GLD * .98; K.leg(s); J = B.J; S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); c = J['footL']; n = 22; a = np.arange(n + 1) / n * 2 * np.pi; zz = .032 + np.sin(a) * .094; fw = np.interp((zz + .06) / .184, [0, .1, .3, .6, .85, 1], [.036, .051, .054, .065, .063, .046]); P = np.stack([c[0] + np.sign(np.cos(a)) * np.abs(np.cos(a)) ** .75 * fw + (zz + .008) * .10, np.full(n + 1, .020), zz + c[2] + .008], -1); pipe(P * m, .0085, GLD, 'foot' + S_, n=6)   # алтан ул
    q = np.linspace(-1.35, 1.35, 9); P = np.stack([c[0] + .006 + np.sin(q) * .056, .026 + np.cos(q) * .062, np.full(9, c[2] + .050)], -1); pipe(P * m, .0055, GLD, 'foot' + S_, n=5)
def seated():
    """завилсан хөл: хоёр өвдөг, дээгүүр нь дээлийн хормой, урд нь гутал. Газар нь y = SEAT"""
    g = SEAT; n = 57; t = np.linspace(-np.pi / 2, 1.5 * np.pi, n); V = []; R = [(.490, .092, .074, .070), (.462, .125, .105, .085), (.420, .190, .150, .100), (.385, .225, .175, .112), (.356, .250, .196, .124), (g + .006, .282, .222, .142)]
    for i, (h, rx, zf, zb) in enumerate(R):
        c, s = np.cos(t), np.sin(t); kn = np.exp(-((np.abs(c) - .88) / .20) ** 2) * (s > -.5); e = 2 / 2.3; q = i / 5; w = .010 * np.sin(t * 11) * max(0, q - .5) * 2; V.append(np.stack([np.sign(c) * np.abs(c) ** e * (rx + w), h + .020 * kn * np.sin(np.clip(q * 1.25, 0, 1) * np.pi), np.sign(s) * np.abs(s) ** e * np.where(s > 0, zf + w, zb + w) + .012 * q], -1))
    V = np.concatenate(V); add(V, grid(5, n, False), GRN * (1 + .10 * np.sin(np.tile(t, 6) * 11 + .6))[:, None], 'pelvis', out=(0, .40, 0), shade=.9) if False else None
    F = grid(6, n, False); top = F.max(1) < 5 * n; add(V, F[top], GRN * (1 + .08 * np.sin(np.tile(t, 6) * 11 + .6))[:, None], 'pelvis', out=(0, .36, 0), shade=.9); H = V[4 * n:].copy(); add(np.r_[H[:n] * .45 + V[3 * n:4 * n] * .55 + A([0, .0015, 0]), H[n:]], grid(2, n, False), 1., 'pelvis', uv=uvr('tgh', np.tile(np.linspace(0, 1, n), 2), np.r_[np.full(n, .10), np.full(n, 1.)]), out=(0, .30, 0), shade=.9, ol=0); pipe(V[5 * n:], .0065, GLD, 'pelvis', n=5)
    for s in (1, -1):   # гуя: ташаанаас өвдөг хүртэл
        P = A([(.050, .425, .030), (.120, .425, .075), (.190, .412, .100), (.232, .395, .092)]) * A([s, 1, 1]); k = np.linspace(0, 1, 7); from scipy.interpolate import CubicSpline; C = CubicSpline([0, .35, .75, 1], P)(k); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); X = np.cross(T, Y_(7)); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T); r = curve([0, .3, .7, .92, 1], [.050, .066, .068, .050, .018])(k); V, F, tt, _ = loft(C, X, Z, r, r * .92, r * .9, 20); add(V, F, GRN * (1.04 - .12 * (np.sin(tt * 2 + 1) > .7))[:, None], 'pelvis', shade=.9)
        P = A([(.215, .366, .118), (.120, .362, .185), (.020, .364, .226), (-.045, .366, .236)]) * A([s, 1, 1]) + A([0, .008 * (s > 0), -.040 * (s < 0)]); C = CubicSpline([0, .4, .8, 1], P)(k); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); X = np.cross(T, Y_(7)); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T); r = curve([0, .5, .62, .85, 1], [.052, .046, .040, .043, .030])(k); V, F, tt, kk = loft(C, X, Z, r, r * .95, r * .85, 18); add(V, F, np.where((kk > .55)[:, None], BOOT, GRN * .96), 'pelvis', shade=.9); V, F, _, _ = ring(C[5], T[5], .0425, .004, .008, 16); add(V, F, GLD, 'pelvis')
    P = [(-.024, .476, .082), (-.030, .455, .104), (-.040, .425, .138), (-.052, .405, .178)]; ribbon(P, [(0, .5, 1), (0, .8, .8), (0, .9, .6), (0, .9, .5)], .014, 'pelvis', .45, m=9)
def staff():
    """таяг: гарт барьсан нь тайван байрлалд +z дагуу (шуугаа нугалахад босно)"""
    J = B.J; c = J['handL'] * A([-1, 1, 1]); e = nrm(J['handL'] - J['farmL']) * A([-1, 1, 1]); d = A([-.02, .02, 1.]); d = nrm(d - e * (d @ e)); rod(c + e * .052 + A([.010, 0, .004]), d, nrm(np.cross(d, e)), 'handR', 'sword', -.60)
    rod(A([-.335, SEAT + .60, .02]), nrm(A([-.05, 1, -.03])), A([1., 0, 0]), 'pelvis', 'hilt', -.64)
def rod(o, u, sd, bone, mesh, lo):
    nr = nrm(np.cross(sd, u)); sd = np.cross(u, nr); q = lambda x, y, z=0.: o + sd * x + u * y + nr * z; fr = lambda n: (np.tile(sd, (n, 1)), np.tile(nr, (n, 1)))
    k = np.linspace(0, 1, 6); V, F, _, _ = loft(A([q(0, lo + (.20 - lo) * i) for i in k]), *fr(6), np.full(6, .0125), np.full(6, .0125), np.full(6, .0125), 10); add(V, F, WOOD, bone, mesh)
    for y, r in ((lo + .02, .0155), (lo + .17, .0155), (-.055, .0155), (.075, .0155), (.17, .0175)): V, F, _, _ = ring(q(0, y), u, r, .004, .011, 12); add(V, F, GLD, bone, mesh)
    c = q(0, .275); a = np.linspace(0, 2 * np.pi, 25)[:-1]; b = .066 + .010 * np.cos(a * 4 + .4) + .006 * np.sin(a * 2); m = len(a); lay = lambda f, z: np.stack([c + sd * np.cos(x) * y * f + u * np.sin(x) * y * f + nr * z for x, y in zip(a, b)]); V = np.r_[lay(.86, -.014), lay(1., -.007), lay(1., .007), lay(.86, .014), [c - nr * .014, c + nr * .014]]; F = grid(4, m); j = np.arange(m); j2 = (j + 1) % m; F = np.r_[F, np.c_[j2, j, np.full(m, 4 * m)], np.c_[3 * m + j, 3 * m + j2, np.full(m, 4 * m + 1)]]; add(V, F, BRZ * (1 + .12 * np.cos(np.r_[np.tile(a, 4), 0, 0] * 4))[:, None], bone, mesh, out=c)
    V, F, _, _ = ring(q(0, .200), u, .015, .012, .018, 12); add(V, F, BRZ * .9, bone, mesh)
    for s in (1, -1):   # толь: хоёр талдаа
        V, F, _, _ = ring(c + nr * .014 * s, nr, .048, .006, .006, 22, ref=u); add(V, F, GLD, bone, mesh); V, F = ball((0, 0, 0), (1, 1, 1), 18, 8); V = c + nr * .0205 * s + V[:, [0]] * sd * .046 + V[:, [1]] * u * .046 + V[:, [2]] * nr * .005; g = ((V - c) @ sd - (V - c) @ u) / .06; add(V, F, np.where((np.abs(g - .25) < .22)[:, None], c_(255, 236, 178), c_(222, 170, 92) * (1 + .15 * g)[:, None]), bone, mesh, out=c + nr * .015 * s, ol=0, shade=.3)
    P = [q(-.004, .340), q(-.030, .365), q(-.014, .400), q(.010, .392), q(.006, .372)]; from scipy.interpolate import CubicSpline; k = np.linspace(0, 1, 9); pipe(CubicSpline(np.linspace(0, 1, 5), A(P))(k), .015 * (1 - .75 * k) + .002, BRZ * 1.1, bone, n=7, mesh=mesh)
    P = [q(-.052, .222, .004), q(-.062, .185, .004), q(-.060, .150, .004)]; pipe(A(P), .0030, GLD, bone, n=4, mesh=mesh); V, F = ball(P[1], (.009,) * 3, 9, 7); add(V, F, GLD, bone, mesh, out=P[1]); C = A([q(-.060, y, .004) for y in (.155, .140, .115, .075)]); V, F, _, _ = loft(C, *fr(4), A([.005, .011, .014, .016]), A([.005, .010, .012, .013]), A([.005, .010, .012, .013]), 9); add(V, F, c_(150, 70, 44), bone, mesh)
def bowl():
    c = A([0, .528, .200]); r = A([.020, .038, .052, .060, .055, .036, .002]); h = A([-.028, -.026, -.006, .024, .024, .010, .010]); V, F, _, k = loft(np.c_[np.zeros(7), c[1] + h, np.full(7, c[2])], X_(7), Z_(7), r, r, r, 22, cap=False); add(V, F, np.where((k > .75)[:, None], c_(236, 196, 92), np.where((k > .45)[:, None], c_(150, 98, 60), c_(104, 66, 46))), 'chest', 'bowl', out=c - A([0, .004, 0])); x = B.M['bowl'][-1]
if __name__ == '__main__': main(); B.atlas.save(B.OUT + 'atlas.png', optimize=True); import runpy, os; runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pack_tex.py'))
