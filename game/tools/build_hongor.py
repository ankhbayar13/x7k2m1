#!/usr/bin/env python3
"""3D Хонгор (game/d3/hongor.glb) ба баригдсан 3 хүн (game/d3/hun0..2.glb, **түр загвар, зураггүй**). build3d.py-ийн яс, хэрэгслийг хэрэглэнэ. Эзний зураг: art/tsarai/hongor.png.
Морь нь тусдаа: build_horse.py. build3d.py өөрөө дуудна; ганцаараа: python3 game/tools/build_hongor.py"""
import build3d as B, build_munkh as K, numpy as np
from build3d import A, add, loft, tube, ring, ball, strand, pipe, curve, smooth, grid, uvr, SKIN
from scipy.interpolate import CubicSpline
c_ = lambda *v: A(v) / 255
CREAM, RED, RED2, GLD, NAVY, NAVY2, PANT, BOOT, LEA, SILV = c_(230, 206, 182), c_(172, 46, 46), c_(120, 28, 32), c_(250, 186, 46), c_(52, 70, 118), c_(34, 46, 84), c_(70, 48, 44), c_(112, 76, 62), c_(92, 58, 46), c_(196, 190, 190)
HAIR = c_(192, 54, 38)
X_ = lambda n: np.tile(A([1., 0, 0]), (n, 1)); Z_ = lambda n: np.tile(A([0, 0, 1.]), (n, 1)); nrm = lambda v: v / np.linalg.norm(v)
# цээжний хэлбэр
KY = A([.440, .458, .49, .54, .60, .645, .672, .692, .704, .712]); RX = curve(KY, [.096, .098, .101, .105, .112, .114, .106, .080, .058, .046]); ZF = curve(KY, [.070, .073, .078, .083, .084, .078, .070, .058, .050, .044]); ZB = curve(KY, [.066, .068, .071, .077, .080, .077, .070, .056, .048, .042])
def on(x, y, o=.003): x = np.asarray(x, float); return np.stack([x, y, ZF(y) * np.clip(1 - np.abs(x / RX(y)) ** 2.35, 0, 1) ** (1 / 2.35) - .004 + o], -1)
def ribbon(C, N, w, bone, tex=None, rep=1., th=.0045, m=12, mesh=None, col=1., ol=1.):
    C, N = A(C, float), A(N, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; s /= s[-1]; k = np.linspace(0, 1, m); C, N = CubicSpline(s, C)(k), CubicSpline(s, N)(k); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); X = np.cross(T, N); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T)
    V, F, t, kk = loft(C, X, Z, np.full(m, w), np.full(m, th), np.full(m, th), 8, 4); add(V, F, col, bone, mesh, uv=None if tex is None else uvr(tex, kk * rep, .5 + .5 * np.sign(np.cos(t)) * np.abs(np.cos(t)) ** .5), shade=.8, ol=ol)
def skull(lod):
    """толгой: Жангарын анхны хэлбэр (үсгүй)"""
    ys = B.ys; B.M.clear(); B.CUR = 'body'; B.LOD = lod; B.U, B.CH = 1.08e-3, .748; B.hp = lambda x, y, z: np.stack([np.asarray(x) * B.U, B.CH + np.asarray(y) * B.U, np.asarray(z) * B.U - .012], -1); B.NOSE, B.EAR, B.EARX, B.HAIR = 17, 1., 0., ''
    B.wx = curve(ys, [11, 20, 29.5, 39.5, 51, 60, 66, 68.5, 69.5, 70, 68, 61, 45, 25, 2]); B.zf = curve(ys, [74, 84, 89, 91, 91, 95, 97, 95, 98, 100, 96, 84, 60, 34, 2]); B.zb = B.ZB0; B.J['head'][:] = (0, .715, -.005); B.head()
def braid(P, n, w0, w1, col, bones, tex='fur', lod=(11, 8)):
    """сүлжээ: P муруйн дагуу зөрсөн гогцоо; bones(k) -> жин"""
    P = A(P, float); q = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; f = CubicSpline(q / q[-1], P)
    for i in range(n * 2):
        k = (i + .5) / (n * 2); T = nrm(f(k, 1)); N = nrm(f(k) - A([-.02, .60, -.01])); N = nrm(N - T * (N @ T)); X = np.cross(T, N); s = 1 if i % 2 else -1; w = w0 + (w1 - w0) * k; an = np.radians(34) * s; T2 = T * np.cos(an) - X * np.sin(an); X2 = np.cross(T2, N); V, F = ball((0, 0, 0), (1, 1, 1), *lod); p = f(k) + X * s * w * .36
        u = np.arctan2(V[:, 0], V[:, 2]) / np.pi * .5 + .5; add(p + V[:, [0]] * X2 * w * .62 + V[:, [1]] * T2 * w * 1.02 + V[:, [2]] * N * w * .62, F, col * (1 if s > 0 else .90), bones(np.full(len(V), k)), uv=None if tex is None else uvr(tex, u, .5 - V[:, 1] * .45), out=p, shade=.8)
    return f
def locks(red):
    """сэгсгэр урт үс: зүүн талдаа хагалбартай, чих, шил хүртэл давхарласан, үзүүр нь гадагш эргэсэн боодлууд. az 0 урд, 90 зүүн, 180 ард; өндөр эрүүнээс, пикселээр"""
    hp, U = B.hp, B.U; HC, HR = A([0, 126, -6.]), A([80, 99, 101.]); ctr = hp(0, 112, -8); r = np.random.RandomState(3); h1 = lambda L: [hp(*map(float, p)) for p in L]
    V, F = ball((0, 0, 0), (1, 1, 1), 30, 20); P = HC + V * HR; c = P[F].mean(1); hide = (c[:, 2] > 22) & (c[:, 1] < 160 - .005 * c[:, 0] ** 2) | (c[:, 1] < 112) & (c[:, 2] > -14); add(hp(*P.T), F[~hide], HAIR * .60, 'head', out=ctr, shade=.8, ol=0, sn=hp(*P.T) - ctr)
    pr = lambda k: (.52 + .48 * np.sin(np.clip(k / .42, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 2.2, 0, 1) ** .9 + .003
    def SH(az, y, q): f = np.sqrt(max(.05, 1 - ((y - HC[1]) / HR[1]) ** 2)) if y > HC[1] else 1.; a = np.radians(az); return A([np.sin(a) * HR[0] * f * q, y, HC[2] + np.cos(a) * HR[2] * f * q])
    def sweep(az, y, R, w, sw, c=1., top=100, m=9, n=6):
        az += r.uniform(-4, 4); y += r.uniform(-5, 5); a0 = az - sw * np.sign(az); a = np.radians(az); red(h1([SH(a0, min(y + top, 221), .98), SH(a0 + (az - a0) * .5, min(y + top * .62, 208), 1.11), SH(a0 + (az - a0) * .85, y + top * .20, 1.17), [np.sin(a) * (R + 4), y - 6, HC[2] + np.cos(a) * (R + 4)], [np.sin(a) * (R + 26), y + 9, HC[2] + np.cos(a) * (R + 26)]]), w * U, 'head', ctr, c=c, th=.42, m=m, n=n, ol=(.3, 1.), soft=.62, prof=pr)
    for az in (140, -140, 172, -166): sweep(az, 2, 96, 27, 6, .82, 90)                                # шил
    for az, y, R in [(112, 30, 104), (-112, 28, 106), (136, 40, 116), (-138, 38, 116), (165, 34, 112), (-164, 36, 112)]: sweep(az, y, R, 28, 14, .92)
    for az, y, R in [(98, 84, 112), (-98, 80, 114), (122, 92, 128), (-124, 90, 128), (150, 88, 128), (-150, 88, 128), (179, 84, 122)]: sweep(az, y, R, 31, 24, 1.)
    for az, y, R in [(84, 140, 108), (-86, 138, 112), (112, 150, 124), (-114, 146, 126), (142, 148, 126), (-142, 150, 126), (178, 146, 122)]: sweep(az, y, R, 33, 30, 1.04, 84)
    for az, y, R in [(66, 196, 88), (-70, 194, 96), (104, 206, 98), (-110, 204, 100), (150, 204, 98), (-155, 202, 98), (178, 208, 96), (28, 226, 62)]: sweep(az, y, R, 30, 30, 1.08, 34)
    k = dict(th=.36, m=11, n=7, ol=(.3, 1.), soft=.6, prof=pr); f = lambda L, w, c=1.05: red(h1(L), w * U, 'head', ctr, c=c, **k)   # духны үс
    for s, x in ((1, 78), (-1, 78)): f([(s * 20, 210, 44), (s * 62, 186, 48), (s * x, 140, 38), (s * (x + 1), 96, 30), (s * (x + 18), 52, 28)], 21, .98)
    f([(16, 217, 40), (46, 204, 78), (70, 166, 76), (82, 128, 60), (112, 112, 58)], 26); f([(14, 218, 46), (32, 206, 92), (54, 176, 98), (66, 146, 88), (80, 126, 88)], 19, 1.1)
    f([(12, 217, 40), (-26, 208, 78), (-62, 172, 82), (-80, 132, 66), (-114, 114, 60)], 28); f([(12, 219, 44), (-14, 210, 96), (-42, 176, 106), (-58, 142, 98), (-74, 114, 90)], 23, 1.1); f([(12, 218, 50), (0, 202, 104), (-20, 172, 112), (-32, 144, 108), (-38, 118, 104)], 16, 1.14)
def hongor():
    skull(.54); o_, rc = B.strand, dict(B.RECT)
    # ---- үс: Жангарын хуучин сэгсгэр засалт, улаан; оройд нь дээш эргэсэн ганц ширхэг
    def red(P, w, bones, ctr, c=1.0, **k): o_(P, w, bones, ctr, tex='fur', c=HAIR * c, **k)
    locks(red); hp = B.hp; ctr = hp(0, 122, -8)
    red([hp(*p) for p in [(14, 214, 34), (6, 246, 44), (-26, 270, 54), (-62, 262, 66), (-84, 236, 72)]], 9 * B.U, 'head', ctr, th=.6, m=16, ol=(.6, 1.), prof=lambda k: (.55 + .45 * np.sin(np.clip(k / .5, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 2.0, 0, 1) ** .9 + .004)
    # сүлжээ: дагзнаас баруун мөр дээгүүр урагш, хоёр мөнгөн боолттой
    W = lambda k: [('head', 1 - smooth(k, .05, .45) + 1e-6), ('chest', smooth(k, .05, .45))]; f = braid([hp(-34, 22, -66), (-.082, .752, -.052), (-.096, .728, .018), (-.090, .690, .076), (-.080, .628, .104), (-.076, .572, .104)], 8, .030, .024, HAIR, W); e = f(1.); T = nrm(f(1., 1)); q = f(.60); Tq = nrm(f(.60, 1))
    V, F, _, _ = ring(q, Tq, .026, .005, .008, 14); add(V, F, SILV, 'chest'); V, F, _, _ = ring(e, T, .0205, .005, .012, 14); add(V, F, SILV, 'chest')
    o_([e + T * .006, e + T * .034 + A([-.003, 0, .004]), e + T * .070, e + T * .108], .024, 'chest', e + A([0, -.05, -.05]), nr=(0, 0, 1.), tex='fur', c=HAIR, th=.7, m=8, n=7, ol=(.6, 1.), soft=.3, prof=lambda k: (.62 + .38 * np.sin(np.clip(k / .6, 0, 1) * np.pi)) * np.clip(1 - k ** 2.4, 0, 1) ** .9 + .003); 
    # ---- цээж: цайвар, баруун энгэр, мөр нь улаан
    y = np.linspace(.440, .712, 13); m = len(y); V, F, t, _ = loft(np.c_[np.zeros(m), y, np.full(m, -.004)], X_(m), Z_(m), RX(y), ZF(y), ZB(y), 40, 2.35); q = smooth(V[:, 1], .47, .54); dg = V[:, 0] - np.interp(V[:, 1], [.47, .69], [-.088, .062]); red_ = np.maximum(smooth(-dg, -.004, .010) * (V[:, 2] > -.01), smooth(V[:, 1], .664, .674))[:, None]
    add(V, F, (CREAM * (1 - red_) + RED * red_) * (1 - .10 * (np.sin(t * 5 + V[:, 1] * 30) > .75))[:, None], [('belly', 1 - q + 1e-6), ('chest', q)], out=(0, .58, 0), shade=.85)
    yy = A([.690, .655, .600, .545, .490]); ribbon(on(np.interp(yy, [.49, .69], [-.074, .062]), yy, .004), [(.2, .4, 1), (.1, .15, 1), (0, 0, 1), (-.3, 0, 1), (-.6, 0, .8)], .0200, [('chest', .75), ('belly', .25)], 'hgm', .62)
    for s in (1, -1): x = A([.050, .078, .098]) * s; ribbon(np.c_[x, [.703, .693, .676], np.full(3, .022)], [(s * .3, 1, .2), (s * .5, 1, .1), (s * .9, .8, 0)], .0065, 'chest', None, col=GLD, m=6); ribbon(np.c_[x, [.703, .693, .676], np.full(3, -.030)], [(s * .3, 1, -.2), (s * .5, 1, -.1), (s * .9, .8, 0)], .0065, 'chest', None, col=GLD, m=6)
    # босоо зах: улаан, алтан ирмэгтэй
    n = 17; a = np.linspace(np.radians(112), np.radians(428), n); hs = np.linspace(-.3, 1, 4)
    def cp(a, h, o): r = .050 + .010 * h + o; return np.stack([np.cos(a) * r * 1.05, .698 + .046 * h + .010 * h * -np.sin(a), np.sin(a) * r - .010 + .006 * h], -1)
    c0 = A([0, .72, -.01])
    for o, col in ((.004, RED), (-.003, RED2)):
        V = np.concatenate([cp(a, h, o) for h in hs]); F = grid(4, n, False); add(V, F, col, 'chest', out=c0)
        if o < 0: x = B.M['body'].pop(); B.M['body'].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
    pipe(np.r_[cp(np.full(5, a[0]), np.linspace(-.25, 1, 5), 0), cp(a, 1., 0)[1:-1], cp(np.full(5, a[-1]), np.linspace(1, -.25, 5), 0)], .0070, GLD, 'chest')
    # арслан товруу
    o = on(-.004, .612, .006); nr = A([0, .10, 1.]); nr /= np.linalg.norm(nr); n = 20; tt = np.arange(n) / n * 2 * np.pi; wv = 1 + .07 * np.cos(tt * 7); V, U = [], []
    for r, z in [(.02, .016), (.45, .017), (.80, .012), (1., .002), (1., -.010)]: V.append(o + np.stack([np.cos(tt) * r * wv * .036, np.sin(tt) * r * wv * .038, np.zeros(n)], -1) + nr * z); U.append(uvr('lion', .5 + np.cos(tt) * min(r, .94) * .47, .5 - np.sin(tt) * min(r, .94) * .47))
    add(np.concatenate(V), grid(5, n), 1., 'chest', uv=np.concatenate(U), out=o - nr * .03, shade=.5, ol=1.4)
    # ---- ханцуй, бугуйвч, гутал, сэлэм: Жангарынх, өнгө нь өөр
    old = {k: getattr(B, k) for k in ('BLUE', 'BROWN', 'DBROWN', 'GOLD', 'NAVY', 'RED')}; B.BLUE, B.BROWN, B.DBROWN, B.GOLD, B.NAVY, B.RED = CREAM, LEA, RED2 * .8, GLD, PANT, NAVY; B.RECT['mea'] = B.RECT['hgm']
    for s in (1, -1): B.arm(s)
    B.belt(); B.BROWN = BOOT; B.DBROWN = c_(70, 44, 36)
    for s in (1, -1): B.leg(s)
    B.BROWN = c_(66, 46, 44); B.DBROWN = c_(80, 52, 42); swords(); [setattr(B, k, v) for k, v in old.items()]; B.RECT.clear(); B.RECT.update(rc); skirt(); K.hands(); print('Хонгор'); B.write(B.OUT + 'hongor.glb', whole=('body',), own=False)
def swords():
    """хоёр сэлэм: хуй нь нуруун дээр зөрсөн (chest яс), иш hilt/hiltL мөрөн дээгүүр; гарт барих sword (баруун), swordL (зүүн, толин тусгал)"""
    J = B.J; blade, STEEL = B.blade_path, B.STEEL
    for s, z, S_ in ((-1, -.112, ''), (1, -.134, 'L')):   # баруун мөрнөөс зүүн ташаа, нөгөө нь эсрэгээр
        o = A([s * .125, .742, z + .012]); d = nrm(A([-s * .60, -.80, -.03])); up = nrm(np.cross(A([0, 0, 1.]), d)) * s; side = np.cross(d, up); m = 14; L_ = .40; C = blade(o, d, up, L_, .020, m); w = np.full(m, .0180); X = np.tile(side, (m, 1)); Z = np.tile(up, (m, 1)); V, F, _, _ = loft(C, X, Z, w * .55, w, w, 14, 2.4); add(V, F, B.BROWN * .95, 'chest', out=C.mean(0))
        for a, b, g in ((0, .10, 1.12), (.30, .35, 1.12), (.62, .67, 1.12), (.88, 1.02, 1.12)):
            q = np.linspace(a, b, 5); C2 = o + np.outer(q * L_, d) + np.outer(.020 * q ** 2, up); e = np.where(q > .97, .75, 1); V, F, _, _ = loft(C2, X[:5], Z[:5], .0180 * .62 * g * e, .0180 * g * e, .0180 * g * e, 14, 2.4); add(V, F, B.GOLD, 'chest')
        B.hilt(o - d * .004, -d, up, 'chest', 'hilt' + S_)
    c = J['handL'] * A([-1, 1, 1]); e = J['handL'] - J['farmL']; e = nrm(e) * A([-1, 1, 1]); o = c + e * .062 + A([.012, 0, .047]); d = A([-.05, .10, 1.]); d -= e * (d @ e); d = nrm(d); up = -e; side = np.cross(d, up)
    m = 18; k = np.linspace(0, 1, m); C = blade(o, d, up, .40, .045, m); w = .0165 * np.where(k > .8, np.sqrt(np.clip(1 - (k - .8) / .2, 0, 1)) + .02, 1); X = np.tile(side, (m, 1)); Z = np.tile(up, (m, 1)); V, F, t, kk = loft(C, X, Z, np.full(m, .0032), w, w, 8, 1.6); add(V, F, STEEL * np.where(np.sin(t) > .3, .82, 1.05)[:, None], 'handR', 'sword', shade=.6); B.hilt(o, -d, up, 'handR', 'sword')
    B.M['swordL'] = [mirror(x) for x in B.M['sword']]
def mirror(x):
    """баруун гарын торыг зүүн гарт: x тэнхлэгээр эргүүлнэ, ясыг нь солино"""
    V, N, C, U, B_, W, F, O2, SN = x; m = A([-1, 1, 1]); return V * m, N * m, C.copy(), U.copy(), np.full_like(B_, B.BI['handL']) * (W > 0), W.copy(), F[:, ::-1], O2.copy(), SN * m
def skirt():
    y1, y0 = .452, .200; m, n = 6, 9; pi = np.pi
    def panel(ac, wt, wb, bone, rt, rb, z1, u0):
        v = A([0, .22, .44, .68, .84, 1.]); u = np.linspace(0, 1, n); V = np.zeros((m, n, 3))
        for i, q in enumerate(v): a = ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u); r = rt + (rb - rt) * q ** .95; w = .004 * np.sin(u * np.pi * 4) * q; V[i] = np.stack([np.cos(a) * (r + w), np.full(n, y1 + (y0 - y1) * q) + .010 * q * np.abs(2 * u - 1) ** 2, np.sin(a) * (r * z1 + w) - .004], -1)
        V = V.reshape(-1, 3); q = np.repeat(smooth(v, 0, .35), n); W = [(bone, q + 1e-6), ('pelvis', 1 - q)]; F = grid(m, n, False); body = F.max(1) < 4 * n; ctr = A([0, .3, 0]); uu = np.tile(u, m); fold = 1 - .09 * (np.sin(uu * 17 + ac * 3) > .72)
        add(V, F[body], CREAM * fold[:, None], W, out=ctr, shade=.9)
        H = V[3 * n:]; h = 3 * n; add(H, grid(3, n, False), 1., [(bone, q[-h:] + 1e-6), ('pelvis', 1 - q[-h:])], uv=uvr('hgh', u0 + .5 * uu[-h:], np.repeat([.02, .52, 1.], n)), out=ctr, shade=.9)
        nn = B.M[B.CUR][-2][1]; I = V.copy(); I -= nrm_(V * A([1, 0, 1])) * .005; add(I, F, RED2, W, out=ctr, ol=0); x = B.M[B.CUR].pop(); B.M[B.CUR].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
        E_ = np.r_[np.arange(m) * n, (m - 1) * n + np.arange(1, n), (np.arange(m)[::-1] * n + n - 1)[1:]]; add(np.r_[V[E_], I[E_]], grid(2, len(E_), False), GLD * .92, [(bone, np.tile(q[E_], 2) + 1e-6), ('pelvis', 1 - np.tile(q[E_], 2))], out=ctr)
        return V.reshape(m, n, 3)
    panel(0, 56, 47, 'skL', .101, .160, .90, 0); panel(pi, 56, 47, 'skR', .101, .160, .90, .5); V = panel(pi / 2, 58, 41, 'skF', .101, .172, .86, .25); panel(-pi / 2, 58, 41, 'skB', .100, .172, .84, .0)
    # урд энгэрийн босоо хээ
    P = V[:, 3] * .5 + V[:, 4] * .5; ribbon(P[[0, 2, 3, 4]] + A([0, 0, .003]), [(0, .2, 1)] * 4, .0170, 'skF', 'hgm', .62, m=8, th=.0035)
nrm_ = lambda v: v / (np.linalg.norm(v, axis=1, keepdims=True) + 1e-9)
# ---------------------------------------------------------------- баригдсан хүмүүс: түр, энгийн
def person(i):
    """0 эмэгтэй (алчуур), 1 өвгөн (малгай, сахал), 2 охин"""
    DEEL, TRIM, BELT, HR = [(c_(142, 84, 104), c_(226, 190, 120), c_(214, 160, 70), c_(52, 36, 34)), (c_(98, 98, 82), c_(196, 172, 128), c_(130, 84, 52), c_(196, 192, 190)), (c_(196, 122, 60), c_(240, 214, 160), c_(90, 120, 88), c_(60, 40, 34))][i]
    skull(.40); hp = B.hp; ctr = hp(0, 120, -10); h1 = lambda L: [hp(*map(float, p)) for p in L]; fat = lambda k: (.70 + .30 * np.sin(np.clip(k / .5, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 3.2, 0, 1) ** .8 + .003
    lk = lambda L, w, c=1., **k: strand(h1(L), w * B.U, 'head', ctr, tex='white', c=HR * c, **{**dict(th=.42, m=8, n=6, ol=(.4, 1.), soft=.5, prof=fat), **k})
    # үсний суурь: дух, нүүр ил
    V, F = ball((0, 0, 0), (1, 1, 1), 34, 22); P = A([0, 116, -3.]) + V * A([79, 111, 101]); c = P[F].mean(1); hide = (c[:, 2] > 24) & (c[:, 1] < 158 - .010 * c[:, 0] ** 2) | (c[:, 1] < 30) | (c[:, 1] < 112) & (c[:, 2] > -10); add(hp(*P.T), F[~hide], HR, 'head', out=ctr, shade=.8, sn=hp(*P.T) - ctr, ol=.8)
    if i != 1:
        for s in (1, -1): lk([(s * 4, 206, 62), (s * 34, 190, 82), (s * 60, 156, 70), (s * 74, 112, 40), (s * 74, 72, 10)], 21, 1.12, m=10); lk([(s * 2, 214, 20), (s * 40, 206, 34), (s * 68, 170, 30), (s * 78, 124, 6)], 26, 1.05, m=9); lk([(s * 40, 150, -72), (s * 50, 96, -84), (s * 44, 52, -70), (s * 26, 30, -52)], 34)
        if i == 0: braid([hp(0, 40, -84), (0, .72, -.108), (0, .64, -.116), (0, .55, -.112), (0, .48, -.112)], 6, .030, .020, HR, lambda k: [('head', 1 - smooth(k, .05, .5) + 1e-6), ('chest', smooth(k, .05, .5))], None, (9, 7))
        else:
            for s in (1, -1): braid([hp(s * 72, 62, -14), (s * .100, .770, .010), (s * .098, .705, .055), (s * .084, .650, .088)], 5, .024, .017, HR, lambda k: [('head', 1 - smooth(k, .1, .6) + 1e-6), ('chest', smooth(k, .1, .6))], None, (8, 6)); V, F = ball((s * .083, .642, .090), (.018, .012, .016), 9, 7); add(V, F, c_(196, 60, 50), 'chest', out=(s * .083, .642, .090))
    if i == 0:   # ногоон толгойн алчуур (хөх алчуур бол Мөнхийн ээжийнх)
        S_ = c_(88, 128, 92); V, F = ball((0, 0, 0), (1, 1, 1), 34, 20); P = A([0, 132, -8.]) + V * A([82, 106, 106]); c = P[F].mean(1); hide = (c[:, 1] < 150 - .30 * c[:, 2]) | (c[:, 2] > 40) & (c[:, 1] < 196); hide = c[:, 1] < 158 + .42 * c[:, 2]; add(hp(*P.T), F[~hide], S_, 'head', out=ctr, shade=.85, sn=hp(*P.T) - ctr); th = np.linspace(0, 2 * np.pi, 19); Y = 158 + .42 * np.cos(th) * 88; r = np.sqrt(np.clip(1 - ((Y - 132) / 106) ** 2, .1, 1)); pipe(hp(np.sin(th) * 84 * r, Y, -8 + np.cos(th) * 108 * r), .0085, S_ * 1.18, 'head'); V, F = ball(hp(0, 104, -110), (.022, .016, .016), 10, 7); add(V, F, S_ * .92, 'head', out=hp(0, 104, -110)); [strand(h1([(0, 104, -112), (s * 16, 78, -120), (s * 26, 44, -112)]), 15 * B.U, 'head', ctr, tex='white', c=S_, th=.3, m=6, n=5) for s in (1, -1)]
    if i == 1:   # тоорцог малгай, цагаан сахал
        C = c_(110, 66, 50); y = A([150, 176, 204, 226, 238.]); r = A([90, 93, 86, 62, 10.]); V, F, t, _ = loft(h1([(0, q, -6) for q in y]), X_(5), Z_(5), r * B.U, r * 1.10 * B.U, r * 1.06 * B.U, 26); add(V, F, C * (1 - .2 * (np.abs(np.sin(t * 3)) < .2))[:, None], 'head'); V, F, _, _ = ring(hp(0, 158, -6), (0, 1, 0), 92 * B.U, .012, .020, 26, 1.09); add(V, F, c_(196, 168, 132), 'head'); V, F = ball(hp(0, 246, -6), (.012,) * 3, 9, 7); add(V, F, c_(196, 60, 50), 'head', out=hp(0, 246, -6))
        for s in (1, -1): lk([(s * 1, 52, 106), (s * 16, 50, 104), (s * 32, 38, 94), (s * 38, 24, 86)], 8, m=7)
        for x, w, L in ((0, 17, 1.), (-14, 12, .8), (14, 12, .8)): lk([(x, 18, 94), (x, -4, 100), (x * .7, -34 * L, 98), (x * .3, -62 * L, 90)], w, .96)
    y = np.linspace(.440, .712, 9); m = len(y); V, F, t, _ = loft(np.c_[np.zeros(m), y, np.full(m, -.004)], X_(m), Z_(m), RX(y) * .94, ZF(y), ZB(y), 30, 2.3); q = smooth(V[:, 1], .47, .54); add(V, F, DEEL, [('belly', 1 - q + 1e-6), ('chest', q)], out=(0, .58, 0), shade=.9)
    yy = A([.690, .655, .600, .545, .490]); ribbon(on(np.interp(yy, [.49, .69], [-.078, .050]), yy, .003), [(.2, .4, 1), (.1, .15, 1), (0, 0, 1), (-.3, 0, 1), (-.7, 0, .8)], .0085, 'chest', col=TRIM, m=9); a = np.linspace(np.radians(112), np.radians(428), 13); pipe(np.stack([np.cos(a) * .056, .706 - .010 * np.sin(a) + .004, np.sin(a) * .053 - .009], -1), .011, TRIM, 'chest', n=5)
    J = B.J
    for s in (1, -1):   # урт ханцуй
        S_ = 'L' if s > 0 else 'R'; mi = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d1, d2 = nrm(b - a), nrm(c - b); top = a - d1 * .028; end = c - d2 * .014; L1, L2 = np.linalg.norm(b - top), np.linalg.norm(end - b); k = np.linspace(0, 1, 10); sd = k * (L1 + L2); P = np.where((sd < L1)[:, None], top + d1 * sd[:, None], b + d2 * (sd - L1)[:, None]); r = curve([0, .06, .18, .45, .7, 1], [.012, .034, .046, .043, .039, .043])(k); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); X = np.cross(D, A([0, 0, 1.])); X /= np.linalg.norm(X, axis=1, keepdims=True); V, F, t, kk = loft(P, X, np.cross(X, D), r, r, r, 18); q = kk * (L1 + L2); e = smooth(q, L1 - .035, L1 + .035); w0 = 1 - smooth(kk, 0, .16); add(V * mi, F, DEEL * (1 - .12 * (np.sin(t * 2 + kk * 7) > .75))[:, None], [('chest', w0 + 1e-6), ('uarm' + S_, (1 - w0) * (1 - e) + 1e-6), ('farm' + S_, (1 - w0) * e + 1e-6)], out=(top + end) / 2 * mi, shade=.9); V, F, _, _ = ring(end, d2, .042, .005, .011, 18); add(V * mi, F, TRIM, 'farm' + S_)
    y0 = .456; m = 5; k = np.linspace(0, 1, m); V, F, t, KK = loft(np.c_[np.zeros(m), y0 - .024 + .048 * k, np.full(m, -.004)], X_(m), Z_(m), np.full(m, .108), np.full(m, .089), np.full(m, .085), 26, 2.3); add(V, F, BELT * (1.08 - .25 * (np.abs(KK - .5) < .1))[:, None], [('pelvis', .5), ('belly', .5)])
    pi = np.pi; m, n = 5, 7; y1, yb = .452, .150   # хормой: 4 хавтас, алхахад дагана
    for ac, wt, wb, bone, z1 in ((0, 58, 50, 'skL', .90), (pi, 58, 50, 'skR', .90), (pi / 2, 58, 46, 'skF', .88), (-pi / 2, 58, 46, 'skB', .88)):
        v = A([0, .3, .62, .91, 1.]); u = np.linspace(0, 1, n); V = np.stack([np.stack([np.cos(ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u)) * (.094 + .076 * q), np.full(n, y1 + (yb - y1) * q), np.sin(ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u)) * (.094 + .076 * q) * z1 - .004], -1) for q in v]).reshape(-1, 3); q = np.repeat(smooth(v, 0, .35), n); W = [(bone, q + 1e-6), ('pelvis', 1 - q)]; F = grid(m, n, False); vv = np.repeat(v, n)[:, None]; bd = F.max(1) < 4 * n
        add(V, F[bd], DEEL * (1 - .1 * (np.sin(np.tile(u, m) * 13) > .7))[:, None], W, out=(0, .3, 0), shade=.9); add(V[3 * n:], grid(2, n, False), TRIM, [(bone, 1.)], out=(0, .3, 0), shade=.9); add(V * A([.97, 1, .97]), F, DEEL * .5, W, out=(0, .3, 0), ol=0); x = B.M['body'].pop(); B.M['body'].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
    K.PANT, K.BOOT, K.BOOT2 = c_(66, 52, 48), c_(104, 70, 54), c_(130, 92, 70); [K.leg(s) for s in (1, -1)]; hands1(); print('хүн', i); B.write(B.OUT + 'hun%d.glb' % i, whole=('body',), own=False)
def hands1():   # зөвхөн нээлттэй гар; бусад нэр нь хоосон биш байх ёстой тул жижиг гурвалжин
    K.hands()
    for s in 'LR':
        for f in (0, 1): x = B.M['hand%s%d' % (s, f)][-1]; B.M['hand%s%d' % (s, f)] = [x[:6] + (x[6][:1],) + x[7:]]
    for n in ('hilt', 'sword'): B.M[n] = B.M['handL0']
def main(): hongor(); [person(i) for i in range(3)]
if __name__ == '__main__': main(); B.atlas.save(B.OUT + 'atlas.png', optimize=True); import runpy, os; runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pack_tex.py'))
