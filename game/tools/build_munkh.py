#!/usr/bin/env python3
"""3D Мөнх: game/d3/munkh.glb. build3d.py-ийн хэрэгсэл, будаг, ясыг ашиглана: ижил нэртэй яс тул Жангарын алхах, гүйх, зогсох хөдөлгөөн шууд таарна.
Өндөр 1.0 (малгайн оройтой), тоглоомд munkh3d.gd 0.72 болгож жижигрүүлнэ. Эзний зураг: art/tsarai/munkh_biye.png, chavh.png, хажуу, ар талыг art/reference/concept_pixel_jangar_munkh.png-ээс.
build3d.py өөрөө дуудна."""
import build3d as B, numpy as np
from build3d import A, add, loft, tube, ring, ball, strand, pipe, curve, smooth, grid, uvr, closed, two, SKIN, SKIN2, GOLD, RED
c_ = lambda *v: A(v) / 255
TAN, TAN2, CRM, FUR, DOME, SASH, PANT, BOOT, BOOT2, BRAC, IRON, ROLL, LEA, WOOD, BAND, WRAP = c_(212, 140, 62), c_(180, 110, 44), c_(244, 204, 146), c_(234, 200, 162), c_(170, 102, 50), c_(140, 58, 38), c_(86, 58, 46), c_(172, 102, 50), c_(196, 124, 64), c_(92, 58, 44), c_(152, 126, 104), c_(206, 152, 96), c_(122, 68, 36), c_(186, 114, 54), c_(226, 164, 74), c_(92, 50, 34)
X_ = lambda n: np.tile(A([1., 0, 0]), (n, 1)); Z_ = lambda n: np.tile(A([0, 0, 1.]), (n, 1)); Y_ = lambda n: np.tile(A([0, 1., 0]), (n, 1))
def main():
    J = B.J; B.M.clear(); B.CUR = 'body'; B.LOD = .56
    U = 1.20e-3; CH = .712; hp = lambda x, y, z: np.stack([np.asarray(x) * U, CH + np.asarray(y) * U, np.asarray(z) * U - .010], -1); h1 = lambda p: hp(*p)
    # ---- толгой: Жангарынхаас дугуй, жижиг хамартай
    ys = B.ys; B.U, B.CH, B.hp, B.NOSE, B.EAR = U, CH, hp, 13, 1.18
    B.wx = curve(ys, [15, 27, 38, 51, 61, 68, 72, 73, 73, 72, 68, 61, 45, 25, 2]); B.zf = curve(ys, [70, 82, 89, 93, 96, 99, 101, 99, 99, 100, 96, 84, 60, 34, 2]); B.zb = B.ZB0; B.HAIR = ''
    J['head'][:] = (0, .690, -.005); B.head()
    ctr = h1((0, 95, -20)); V, F = ball((0, 0, 0), (77, 80, 66), 22, 14); V = V + A((0, 96, -30)); add(hp(*V.T), F, B.HB * .50, 'head', shade=.8, out=ctr)
    def tuft(P, w, tex='hair2', m=8, ol=(.4, 1.), c=.80, th=.42, prof=None): strand([h1(p) for p in P], w * U, 'head', ctr, tex=tex, c=c, th=th, m=m, n=6, ol=ol, soft=.6, prof=prof or (lambda k: (.62 + .38 * np.sin(np.clip(k / .8, 0, 1) * np.pi)) * np.clip(1 - k ** 2.0, 0, 1) ** .9 + .003))
    # духны үс: голд нь том шовх, хажуугаар нь жижиг (зурагт шиг)
    for x0, y0, x1, y1, w in [(14, 172, -9, 108, 17), (-6, 172, -26, 128, 13), (-26, 170, -47, 120, 14), (30, 172, 22, 132, 13), (44, 166, 50, 122, 13)]:
        z = lambda x, y: 101 * np.sqrt(max(.05, 1 - (x / 84.) ** 2)) + 3 - max(0, y - 140) * .25; tuft([(x0, y0, z(x0, y0)), ((x0 + x1) / 2 + (x1 - x0) * .10, (y0 + y1) / 2, z((x0 + x1) / 2, (y0 + y1) / 2) + 5), (x1, y1, z(x1, y1) + 1)], w)
    for s in (1, -1):
        tuft([(s * 52, 168, 74), (s * 68, 130, 60), (s * 71, 96, 50), (s * 66, 64, 50)], 15); tuft([(s * 66, 160, 30), (s * 76, 128, 24), (s * 76, 108, 20), (s * 71, 88, 26)], 13)
        for az, y, r, w in [(104, 24, 92, 17), (118, 4, 100, 19), (134, -10, 97, 19), (152, -4, 92, 19), (170, -14, 84, 18)]:   # чихний доогуур, шил дээрх үзүүрүүд
            a = np.radians(az); d = A([np.sin(a) * s, 0, np.cos(a)]); o = A([0, 0, -22.]); tuft([o + d * 70 + A([0, y + 62, 0]), o + d * 80 + A([0, y + 26, 0]), o + d * (r - 8) + A([0, y + 4, 0]), o + d * r + A([0, y + 3, 0])], w, m=7)
    # ---- малгай: урдаа өндөр, хойшоо доошилсон үслэг хүрээ, арьсан орой, улаан залаа
    C0 = A([0, 126, -8.]); T = 52.; n = B.lod(46); th = np.arange(n) / n * 2 * np.pi; m = 11; ph = np.arange(m) / m * 2 * np.pi; rg = np.random.RandomState(4); V = np.zeros((n, m, 3)); co = np.ones((n, m)); up = A([0, .89, -.45])
    for i, a in enumerate(th):
        d = A([np.sin(a), 0, np.cos(a)]); P = C0 + d * A([102, 0, 104]) + A([0, T * np.cos(a), 0]); f = .5 + .5 * np.cos(a); hh = 41 - 10 * f; rr = 31 * (1 + .05 * np.sin(a * 9))
        for j, b in enumerate(ph): o = d * np.cos(b) * rr * (1 if np.cos(b) > 0 else .55) + up * np.sin(b) * hh; V[i, j] = P + o; co[i, j] = 1 - .10 * (np.sin(b) < -.4)
    F = grid(n, m); w_ = n - 1; j = np.arange(m); F = np.r_[F, np.c_[w_ * m + j, w_ * m + (j + 1) % m, j], np.c_[w_ * m + (j + 1) % m, (j + 1) % m, j]]; W = V.reshape(-1, 3); sn = W - C0; add(hp(*W.T), F, FUR * co.reshape(-1, 1), 'head', out=None, shade=.55, sn=sn * A([1, .8, 1]))
    # захын сэгсгэр үс: угаасаа хүрээндээ шингэж, зөвхөн үзүүр нь хар зураастай цухуйна
    for row, (b, k, L, w) in enumerate([(-1.05, 26, 30, 15), (-.30, 24, 26, 15), (.55, 24, 26, 15), (1.35, 22, 24, 14)]):
        for i in range(k):
            a = (i + .5 * (row % 2)) / k * 2 * np.pi; d = A([np.sin(a), 0, np.cos(a)]); f = .5 + .5 * np.cos(a); hh = 41 - 10 * f; P = C0 + d * A([102, 0, 104]) + A([0, T * np.cos(a), 0]); o = d * np.cos(b) + up * np.sin(b); p = P + d * np.cos(b) * 29 + up * np.sin(b) * hh; sd = np.cross(d, up); sd /= np.linalg.norm(sd); g = [-up * .85 + d * .25, d * .55 - up * .75, d * .7 + up * .35, up * .9 + d * .2][row] + sd * rg.uniform(-.35, .75); g /= np.linalg.norm(g); l = L * rg.uniform(.85, 1.2)
            strand([h1(p - g * l * .7 - o * 6), h1(p - o * 1.5), h1(p + g * l * .62 + o * (1.5 if row else -1))], w * U, 'head', h1(C0), nr=o, tex="white", c=FUR * (1.0 - .10 * (row == 0) - .04 * rg.rand()), th=.44, m=4, n=4, ol=(.0, [1.0, .42, .42, .9][row]), soft=.92, prof=lambda k: (.80 + .20 * np.sin(k * np.pi)) * (1 - k ** 2.0) + .004, shade=.55)
    top = A([-6, 240, -44.]); m = 9; k = np.linspace(0, 1, m); r = 100 * np.clip(1 - k ** 1.9, 0, 1) ** .72 * (1 - .10 * np.sin(k * np.pi)) + 3; P = (C0 + up * 12) + np.outer(k, top - C0 - up * 12); dZ = A([0, .45, .89])
    V, F, t, kk = loft(A([h1(p) for p in P]), X_(m), np.tile(dZ, (m, 1)), r * U, r * U, r * U, 34); seam = np.abs(np.sin(t * 3 + .5)); add(V, F, DOME * (1 - .34 * (seam < .20) + .12 * (seam > .80))[:, None], 'head', shade=.75)
    V, F = ball(h1(top + up * 6), A([15, 13, 15]) * U, 14, 10); add(V, F, GOLD * .95, 'head', out=h1(top + up * 6)); V, F, _, _ = ring(h1(top - up * 4), up, 17 * U, .004, .005, 16); add(V, F, GOLD * .85, 'head')
    # залаа: оройгоос түүний баруун, хойд тал руу унжина. 3 яс дагаж хийснэ
    tp = h1(top + up * 12); Q = [A(q) for q in [(0, 0, 0), (-34, 30, -20), (-84, 26, -44), (-122, -20, -62), (-138, -78, -70)]]; J['tail1'][:] = tp; J['tail2'][:] = tp + Q[2] * U; J['tail3'][:] = tp + Q[3] * U
    def tb(V, kk): return [('tail1', 1 - smooth(kk, .30, .55) + 1e-6), ('tail2', smooth(kk, .30, .55) * (1 - smooth(kk, .62, .86))), ('tail3', smooth(kk, .62, .86) + 1e-6)]
    for i, (dx, dy, dz, w, L, sh) in enumerate([(0, 0, 0, 21, 1.0, 1.), (6, 10, 14, 17, .92, 1.10), (-4, 8, -16, 17, .96, .90), (2, -12, 10, 16, 1.08, .86), (-6, -10, -12, 16, .84, .96), (4, 18, 0, 15, .72, 1.14)]):
        P = [tp + Q[0] * U] + [tp + (q * (L if j > 1 else 1) + A([dx, dy, dz]) * min(1, .45 * (j + 1))) * U for j, q in enumerate(Q[1:])]; strand(P, w * U, tb, tp + A([-.08, .0, -.05]), tex='white', c=RED * sh, th=.62, m=11, n=7, ol=(.5, 1.), soft=.5, prof=lambda k: (.42 + .58 * np.sin(np.clip(k / .85, 0, 1) * np.pi)) * np.clip(1 - k ** 2.6, 0, 1) ** .9 + .003)
    # ---- дээл
    k = A([.470, .50, .54, .60, .645, .672, .692, .706]); y = np.linspace(.470, .706, 11); m = len(y); rx = curve(k, [.088, .086, .088, .094, .098, .090, .068, .050])(y); zF = curve(k, [.070, .069, .073, .078, .074, .066, .055, .047])(y); zB = curve(k, [.066, .066, .070, .074, .072, .064, .053, .045])(y)
    V, F, t, K = loft(np.c_[np.zeros(m), y, np.full(m, -.004)], X_(m), Z_(m), rx, zF, zB, 38, 2.3); fr = V[F].mean(1)[:, 2] >= -.004; q = smooth(V[:, 1], .50, .57); W = [('belly', 1 - q + 1e-6), ('chest', q)]
    add(V, F[fr], 1., W, uv=uvr('mt', (V[:, 0] + .105) / .21, (.715 - V[:, 1]) / .25), out=(0, .58, 0), shade=.85); add(V, F[~fr], TAN, W, out=(0, .58, 0), shade=.85)
    a = np.linspace(np.radians(104), np.radians(436), 17); pipe(np.stack([np.cos(a) * .054, .707 - .010 * np.sin(a) + .004, np.sin(a) * .050 - .008], -1), .0085, CRM, 'chest', n=6)
    for s in (1, -1): arm(s)
    y0 = .497; m = 8; k = np.linspace(0, 1, m); y = y0 - .027 + .054 * k; bu = .007 + .003 * np.abs(np.sin(k * 3 * np.pi)); V, F, t, K = loft(np.c_[np.zeros(m), y, np.full(m, -.004)], X_(m), Z_(m), .0885 + bu, .071 + bu, .067 + bu, 36, 2.3); W = [('pelvis', .5), ('belly', .5)]; V[:, 1] += np.sin(t * 2 + .6) * .003 * (np.abs(K - .5) < .45); add(V, F, SASH * (1.06 - .30 * (1 - np.abs(np.sin(K * 3 * np.pi)) ** .5))[:, None], W)
    c = A([-.016, y0, .080]); V, F = ball(c, (.021, .024, .015), 14, 9); add(V, F, SASH * 1.12, W, out=c); J['sash1'][:] = (-.022, .485, .082); J['sash2'][:] = (-.030, .405, .105)
    for i, (x, L, w, z) in enumerate([(-.036, .185, .023, .006), (-.010, .150, .020, .0)]): k = np.linspace(0, 1, 8); C = np.c_[x - .010 * k * (1 - 2 * i), y0 - .012 - L * k, .080 + z + .058 * k]; V, F, t, kk = loft(C, X_(8), np.tile(A([0, .25, 1.]), (8, 1)), w * (.55 + .5 * k), np.full(8, .0042), np.full(8, .0042), 9, 2.6); q = smooth(kk, .4, .8); add(V, F, SASH * (1.04 - .16 * i - .14 * (np.cos(t * 3) > .6))[:, None], [('sash1', 1 - q + 1e-6), ('sash2', q)])
    skirt()
    for s in (1, -1): leg(s)
    pack(); hands()
    # ---- чавх: бүсэнд хавчуулсан, гарт барьсан хоёр хувилбар; чулууны уут
    o = A([.050, .512, .086]); u = A([.20, .97, .12]); u /= np.linalg.norm(u); sling(o, u, A([.98, -.20, .0]), 'pelvis', 'hilt')
    c = J['handL'] * A([-1, 1, 1]); e = J['handL'] - J['farmL']; e = e / np.linalg.norm(e) * A([-1, 1, 1]); d = A([-.05, .10, 1.]); d -= e * (d @ e); d /= np.linalg.norm(d); sling(c + e * .055 + A([.012, 0, .006]), d, np.cross(d, e), 'handR', 'sword')
    c = A([-.088, .418, .062]); nr = A([-.62, .10, .78]); nr /= np.linalg.norm(nr); sd = np.cross((0, 1, 0), nr); sd /= np.linalg.norm(sd); v = np.linspace(0, 1, 7); wd = curve([0, .15, .5, .8, 1], [.026, .030, .036, .034, .018])(v); dp = curve([0, .2, .6, .9, 1], [.008, .016, .021, .017, .006])(v)
    P = c + np.outer(v, A([0, -.080, 0])) + np.outer(np.full(7, .004), nr); V, F, t, kk = loft(P, np.tile(sd, (7, 1)), np.tile(nr, (7, 1)), wd, dp, dp * .6, 16, 2.4); x = (V - c) @ sd; add(V, F, 1., 'skR', uv=uvr('mp', .5 + x / .078, kk), shade=.8)
    for s in (1, -1): pipe(A([c + sd * s * .024 + A([0, .036, -.004]), c + sd * s * .030 + A([0, .014, .004]), c + sd * s * .031 - A([0, .012, 0])]), .0042, BAND, 'skR')
    print('Мөнх'); B.write(B.OUT + 'munkh.glb', whole=('body',), own=False)

def arm(s):
    J = B.J; S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d = (b - a) / np.linalg.norm(b - a); ref = (0, 0, 1); top = a - d * .026 - A([.008, 0, 0]); L = np.linalg.norm(b - top) + .004; bot = top + d * L
    pr = curve([0, .1, .25, .5, .78, 1], [.010, .030, .039, .044, .054, .063]); V, F, t, k = tube(top, bot, 0, 0, 24, 9, pr, ref, .95); fold = (np.sin(t * 2 + k * 6) > .72) & (k > .3) & (k < .74); add(V * m, F, np.where((k > .76)[:, None], CRM, TAN * (1 - .13 * fold)[:, None]), [('uarm' + S_, .02 + .98 * smooth(k, 0, .28)), ('chest', 1 - smooth(k, 0, .28) + 1e-6)], out=(top + bot) / 2 * m)
    V, F, _, _ = ring(top + d * L * .765, d, float(pr(.765)) - .001, .0032, .004, 24, .95); add(V * m, F, TAN2, 'uarm' + S_, ol=.4); V, F, _, _ = ring(bot - d * .004, d, .0615, .005, .008, 24, .95); add(V * m, F, CRM, 'uarm' + S_); n = 16; q = np.arange(n) / n * 2 * np.pi; x = np.cross(d, A(ref, float)); x /= np.linalg.norm(x); z = np.cross(x, d); V = np.r_[[bot + d * .001], bot + d * .0035 + (np.cos(q)[:, None] * x + np.sin(q)[:, None] * z * .95) * .061]; add(V * m, np.c_[np.zeros(n, int), 1 + np.arange(n), 1 + (np.arange(n) + 1) % n], TAN2 * .45, 'uarm' + S_, ol=0, out=(bot - d * .1) * m)
    e = (c - b) / np.linalg.norm(c - b); V, F, _, k = tube(b - d * .03, c + e * .012, .032, .025, 16, 8); q = smooth(k, .18, .40); add(V * m, F, SKIN, [('uarm' + S_, 1 - q + 1e-6), ('farm' + S_, q)], skin=1, shade=.75)
    b0 = b + e * .026; L = np.linalg.norm(c - b0) - .008; pf = lambda q: .0375 - .0065 * q; V, F, t, k = tube(b0, b0 + e * L, 0, 0, 20, 4, pf, ref, .98); add(V * m, F, BRAC, 'farm' + S_)
    for q in (.02, .98): V, F, _, _ = ring(b0 + e * L * q, e, pf(q), .0048, .0085, 20, .98); add(V * m, F, IRON, 'farm' + S_)
    x = np.cross(e, A(ref, float)); x /= np.linalg.norm(x); z = np.cross(x, e)
    for an in (20, 90, 160): an = np.radians(an); n_ = np.cos(an) * (x if x[0] > 0 else -x) + np.sin(an) * (z if z[2] > 0 else -z); p = b0 + e * L * .5 + n_ * pf(.5); V, F = ball(p, (.0065,) * 3, 9, 7); add(V * m, F, IRON * 1.2, 'farm' + S_, out=p * m, ol=.7)
def hands():
    J = B.J
    for form in range(3):
        V0, F0, G0, C0 = B.hand(form, 7.5)
        for s in (1, -1):
            S_ = 'L' if s > 0 else 'R'; c = J['handL']; e = c - J['farmL']; e = e / np.linalg.norm(e); V = V0 * .96e-3; ax = A([.18, 0, 1.]); ax -= e * (ax @ e); ax /= np.linalg.norm(ax); oz = np.cross(ax, -e); oz = oz if oz[0] > 0 else -oz
            W = c + e * .010 + np.outer(V[:, 0], ax) + np.outer(V[:, 1], -e) + np.outer(V[:, 2], oz); mn = f'hand{S_}{form}'; add(W * A([s, 1, 1]), F0, C0, 'hand' + S_, mesh=mn, shade=.8, skin=1); q = B.M[mn][-1]; B.M[mn][-1] = (q[0], (np.outer(G0[:, 0], ax) + np.outer(G0[:, 1], -e) + np.outer(G0[:, 2], oz)) * A([s, 1, 1])) + q[2:]
def skirt():
    y1, y0 = .497, .262; m, n = 6, 9; pi = np.pi
    for b, x in (('skF', (0, .485, .06)), ('skB', (0, .485, -.06)), ('skL', (.08, .485, 0)), ('skR', (-.08, .485, 0))): B.J[b][:] = x
    def panel(ac, wt, wb, bone, rt, rb, z1, tex):
        v = np.linspace(0, 1, m); u = np.linspace(0, 1, n); V = np.zeros((m, n, 3))
        for i, q in enumerate(v): a = ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u); r = rt + (rb - rt) * q ** .92; w = .0035 * np.sin(u * np.pi * 4) * q; V[i] = np.stack([np.cos(a) * (r + w), np.full(n, y1 + (y0 - y1) * q) + .010 * q * np.abs(2 * u - 1) ** 2, np.sin(a) * (r * z1 + w) - .004], -1)
        vv, uu = np.meshgrid(v, u, indexing='ij'); q = np.repeat(smooth(v, 0, .35), n); two(V.reshape(-1, 3), m, n, [(bone, q + 1e-6), ('pelvis', 1 - q)], uv=uvr(tex, uu.ravel() if tex == 'msf' else 1 - uu.ravel(), vv.ravel()), inner=TAN2 * .55, edge=CRM * .9)
    panel(0, 56, 47, 'skL', .088, .148, .92, 'msb'); panel(pi, 56, 47, 'skR', .088, .148, .92, 'msb'); panel(pi / 2, 58, 42, 'skF', .088, .158, .88, 'msf'); panel(-pi / 2, 58, 42, 'skB', .087, .158, .86, 'msb')
def leg(s):
    J = B.J; S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = J['thighL'], J['shinL'], J['footL']; ax = lambda h: np.interp(h, [c[1], b[1], a[1]], [c[0], b[0], a[0]]); az = lambda h: np.interp(h, [c[1], b[1], a[1]], [c[2], b[2], a[2]])
    y = np.linspace(.42, .148, 11); r = curve([.145, .160, .185, .215, .26, .32, .42], [.044, .060, .0715, .0735, .066, .056, .044])(y); V, F, t, k = loft(np.c_[ax(y), y, az(y)], X_(11), Z_(11), r, r * 1.02, r * 1.02, 22); q = smooth(V[:, 1], .20, .27); fold = np.exp(-((V[:, 1] - .178 - .010 * np.sin(t * 3)) / .007) ** 2) + .7 * np.exp(-((V[:, 1] - .235 - .014 * np.sin(t * 2 + 1)) / .007) ** 2); add(V * m, F, PANT * (1.06 - .28 * fold)[:, None], [('thigh' + S_, q + 1e-6), ('shin' + S_, 1 - q)])
    y = np.linspace(.166, .036, 9); r = curve([.03, .06, .085, .105, .135, .166], [.046, .044, .0445, .0465, .049, .052])(y) + .0014 * np.sin(y * 170); V, F, t, k = loft(np.c_[ax(y), y, az(y)], X_(9), Z_(9), r, r * 1.05, r * 1.06, 22); q = smooth(V[:, 1], .05, .09); fold = np.exp(-((V[:, 1] - .088 - .006 * np.sin(t * 2)) / .006) ** 2) + .6 * np.exp(-((V[:, 1] - .112 - .005 * np.cos(t)) / .005) ** 2); add(V * m, F, BOOT * (1.02 - .24 * fold)[:, None], [('shin' + S_, q + 1e-6), ('foot' + S_, 1 - q)])
    y = A([.140, .143, .152, .166, .171]); r = A([.0505, .0560, .0575, .0585, .0530]); V, F, _, _ = loft(np.c_[ax(y), y, az(y)], X_(5), Z_(5), r, r * 1.05, r * 1.05, 22); add(V * m, F, BOOT2 * 1.04, 'shin' + S_)
    yy = np.linspace(.140, .072, 5); pipe(np.c_[ax(yy), yy, az(yy) + .0535] * m, .0026, BOOT2 * 1.2, 'shin' + S_, n=4)
    z = np.linspace(-.052, .118, 13); f = (z + .052) / .17; w = curve([0, .05, .15, .35, .62, .82, .94, 1], [.014, .036, .045, .048, .058, .058, .046, .016])(f); tp = curve([0, .06, .2, .42, .6, .8, .93, 1], [.044, .072, .084, .086, .076, .068, .052, .026])(f); toe = lambda V: np.c_[V[:, 0] + (V[:, 2] - c[2]) * .10, V[:, 1:]]
    V, F, t, k = loft(np.c_[np.full(13, c[0]), np.full(13, .016), z + c[2] + .008], X_(13), Y_(13), w, tp - .016, np.full(13, .006), 18, 2.2); V = toe(V); fz = f[np.minimum((k * 12).round().astype(int), 12)]; add(V * m, F, BOOT * (1.04 - .30 * np.exp(-((fz - .62) / .035) ** 2) + .10 * smooth(fz, .66, .74))[:, None], 'foot' + S_)
    n = B.lod(30); a_ = np.arange(n) / n * 2 * np.pi; zc, xc = np.sin(a_), np.cos(a_); zz_ = .032 + zc * .093; fw = np.interp((zz_ + .06) / .184, [0, .1, .3, .6, .85, 1], [.034, .049, .052, .063, .061, .044]); base = np.stack([c[0] + np.sign(xc) * np.abs(xc) ** .75 * fw, np.zeros(n), zz_ + c[2] + .008], -1); V = toe(np.concatenate([base + A([0, h, 0]) for h in (0., .015, .019)])); o = len(V); V = np.r_[V, [V[:n].mean(0)]]; j = np.arange(n); F = np.r_[grid(3, n), np.c_[(j + 1) % n, j, np.full(n, o)]]; add(V * m, F, BOOT * .62, 'foot' + S_, out=(c * A([1, 0, 1]) + A([0, .01, .03])) * m)
def pack():
    # үүргэвч, боодолтой хөнжил, мөрний оосор
    y = np.linspace(0, 1, 7); hw = A([.070, .092, .100, .102, .098, .088, .060]); dp = A([.026, .046, .054, .056, .052, .042, .024]); P = np.c_[np.zeros(7), .470 + .165 * y, np.full(7, -.122)]; V, F, t, k = loft(P, X_(7), Z_(7), hw, dp * .9, dp, 24, 3.6); bk = V[F].mean(1)[:, 2] < -.128; add(V, F[bk], 1., 'chest', uv=uvr('mb', .5 - V[:, 0] / .206, (.638 - V[:, 1]) / .172), out=(0, .55, -.12), shade=.85); add(V, F[~bk], c_(128, 74, 40), 'chest', out=(0, .55, -.12), shade=.85)
    for s in (1, -1):   # хажуугийн халаас
        c = A([s * .106, .525, -.122]); V, F = ball((0, 0, 0), (1, 1, 1), 14, 9); V = np.sign(V) * np.abs(V) ** .75 * A([.026, .042, .036]) + c; add(V, F, c_(134, 78, 42), 'chest', out=c); c2 = c + A([s * .003, .022, 0]); V, F = ball((0, 0, 0), (1, 1, 1), 14, 7); V = np.sign(V) * np.abs(V) ** .75 * A([.028, .024, .039]) + c2; add(V, F, c_(158, 96, 52), 'chest', out=c2); q = c + A([s * .030, -.004, 0]); V, F = ball(q, (.005, .011, .006), 8, 6); add(V, F, BAND, 'chest', out=q)
    yc, zc, R = .672, -.128, .046; x = A([-.150, -.146, -.05, .05, .146, .150]); r = A([.036, R, R * .97, R * .97, R, .036]); V, F, t, k = loft(np.c_[x, np.full(6, yc), np.full(6, zc)], Y_(6), Z_(6), r, r, r, 22, cap=False); add(V, F, ROLL * (1 - .10 * (np.sin(t * 3 + 1) > .5))[:, None], 'chest', shade=.8)
    for s in (1, -1): n = 16; a = np.arange(n) / n * 2 * np.pi; V = np.r_[[[s * .1505, yc, zc]], np.stack([np.full(n, s * .150), yc + np.cos(a) * .0375, zc + np.sin(a) * .0375], -1)]; F = np.c_[np.zeros(n, int), 1 + np.arange(n), 1 + (np.arange(n) + 1) % n]; add(V, F, 1., 'chest', uv=uvr('mr', np.r_[.5, .5 + np.sin(a) * .48], np.r_[.5, .5 - np.cos(a) * .48]), out=(0, yc, zc), ol=0, shade=.8)
    for x in (-.066, .066): V, F, _, _ = ring((x, yc, zc), (1, 0, 0), R - .001, .0045, .012, 20); add(V, F, LEA, 'chest')
    for s in (1, -1):
        P = A([(.060, .640, -.082), (.063, .690, -.062), (.068, .703, -.012), (.071, .688, .036), (.073, .640, .072), (.078, .585, .079), (.088, .540, .060), (.098, .515, .010), (.090, .510, -.060)]) * A([s, 1, 1]); k = np.linspace(0, 1, 14); from scipy.interpolate import CubicSpline; C = CubicSpline(np.linspace(0, 1, len(P)), P)(k); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); N = C - A([0, .60, -.004]); N[:, 0] *= .55; X = np.cross(T, N); X /= np.linalg.norm(X, axis=1, keepdims=True); N = np.cross(X, T); C = C + N * .0035; V, F, t, kk = loft(C, X, N, np.full(14, .0125), np.full(14, .0042), np.full(14, .0042), 8, 3); add(V, F, LEA * (1.12 - .3 * (np.abs(np.cos(t)) > .85))[:, None], 'chest')
        q = C[8] + N[8] * .005; V, F = ball(q, (.0055,) * 3, 8, 6); add(V, F, IRON, 'chest', out=q, ol=.6)
def sling(o, u, sd, bone, mesh):
    """чавх: o бариулын төв, u дээш, sd хажуу тийш"""
    nr = np.cross(sd, u); nr /= np.linalg.norm(nr); sd = np.cross(u, nr); q = lambda x, y, z=0.: o + sd * x + u * y + nr * z; P = lambda L: A([q(*p) for p in L]); fr = lambda n: (np.tile(sd, (n, 1)), np.tile(nr, (n, 1)))
    k = np.linspace(0, 1, 5); V, F, _, kk = loft(P([(0, y) for y in -.052 + .086 * k]), *fr(5), A([.010, .0135, .0130, .0125, .0145]), A([.010, .0125, .0125, .012, .0125]), A([.010, .0125, .0125, .012, .0125]), 10); add(V, F, np.where((np.abs(kk - .5) < .3)[:, None], WRAP, WOOD), bone, mesh)
    V, F, _, _ = ring(q(0, .022), u, .0135, .0035, .007, 12); add(V, F, RED, bone, mesh)
    for s in (1, -1):
        k = np.linspace(0, 1, 7); C = B.bez([q(0, .026), q(s * .010, .052), q(s * .040, .050), q(s * .043, .098)], k); pipe(C, .0128 - .0030 * k, WOOD * 1.05, bone, n=8, mesh=mesh); V, F, _, _ = ring(q(s * .0425, .086), u, .0105, .0035, .006, 10); add(V, F, BAND, bone, mesh)
        k = np.linspace(0, 1, 8); C = B.bez([q(s * .046, .084, -.008), q(s * .058, .050, -.016), q(s * .054, -.002, -.018), q(s * .020, -.018, -.021)], k); pipe(C, .0032, BAND, bone, n=5, mesh=mesh)
        k = np.linspace(0, 1, 6); C = B.bez([q(.012, .020, .006), q(.026, .010, .010), q(.030 + .008 * s, -.008, .012), q(.034 + .014 * s, -.030 - .010 * s, .012)], k); V, F, _, _ = loft(C, *fr(6), .0035 + .006 * np.sin(k * 2.6), np.full(6, .002), np.full(6, .002), 6); add(V, F, RED, bone, mesh)
        c = q(s * .014, .044, .0125); V, F = ball((0, 0, 0), (1, 1, 1), 8, 6); add(V[:, [0]] * sd * .009 + V[:, [1]] * u * .006 + V[:, [2]] * nr * .003 + c, F, GOLD, bone, mesh, out=c, ol=.4)
    V, F = ball((0, 0, 0), (1, 1, 1), 12, 8); add(V[:, [0]] * sd * .023 + V[:, [1]] * u * .012 + V[:, [2]] * nr * .007 + q(0, -.018, -.022), F, LEA * .72, bone, mesh, out=q(0, -.018, -.022))
if __name__ == '__main__': main()
