#!/usr/bin/env python3
"""Наймаачин (game/d3/hun3.glb): бүдүүн, хацартай, эрчилсэн сахалтай хүн. **Түр загвар, зураггүй.** Яс, хэрэгсэл нь build_hongor.py person()-той адил.
Тогоо (дуулга), шанага нь build_nuudel.py-д. python3 game/tools/build_naimaa.py, дараа нь godot --headless --import"""
import build3d as B, build_munkh as K, numpy as np, build_hongor as H
from build_hongor import A, add, loft, ring, ball, strand, pipe, curve, smooth, grid, c_, X_, Z_, nrm, ribbon
def main():
    DEEL, DEEL2, TRIM, BELT, HR = c_(46, 104, 104), c_(34, 80, 84), c_(236, 178, 84), c_(206, 92, 46), c_(46, 34, 34)
    H.skull(.45); ys = B.ys; B.M.clear(); B.CUR = 'body'; B.wx = curve(ys, [22, 38, 52, 62, 70, 76, 79, 78, 76, 74, 69, 61, 45, 25, 2]); B.zf = curve(ys, [76, 88, 94, 97, 97, 99, 99, 97, 98, 100, 96, 84, 60, 34, 2]); B.head()
    hp = B.hp; ctr = hp(0, 116, -10); h1 = lambda L: [hp(*map(float, p)) for p in L]; fat = lambda k: (.70 + .30 * np.sin(np.clip(k / .5, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 3.2, 0, 1) ** .8 + .003
    lk = lambda L, w, c=1., **k: strand(h1(L), w * B.U, 'head', ctr, tex='white', c=HR * c, **{**dict(th=.42, m=8, n=6, ol=(.4, 1.), soft=.5, prof=fat), **k})
    # үс: ар талдаа гөлгөр, оройд нь жижиг боосон зангилаа
    V, F = ball((0, 0, 0), (1, 1, 1), 34, 22); P = A([0, 116, -5.]) + V * A([80, 108, 101]); c = P[F].mean(1); hide = (c[:, 2] > 10) & (c[:, 1] < 176 - .010 * c[:, 0] ** 2) | (c[:, 1] < 44) | (c[:, 1] < 118) & (c[:, 2] > -14); add(hp(*P.T), F[~hide], HR, 'head', out=ctr, shade=.8, sn=hp(*P.T) - ctr, ol=.8)
    for a, l in ((0, 20), (2.1, 18), (4.2, 18)): lk([(0, 218, -14), (np.sin(a) * 13, 236, -14 + np.cos(a) * 13), (np.sin(a) * 5, 240 + l, -16)], 15, 1.2)
    V, F, _, _ = ring(hp(0, 222, -14), (0, 1, 0), .013, .006, .008, 14); add(V, F, c_(196, 60, 50), 'head')
    # эрчилсэн сахал, эрүүний богино сахал
    for s in (1, -1): lk([(s * 1, 53, 110), (s * 18, 50, 109), (s * 38, 44, 98), (s * 54, 50, 86), (s * 58, 60, 80)], 9.5, m=9)
    for x, w, L in ((0, 13, 1.), (-9, 9, .8), (9, 9, .8)): lk([(x, 17, 98), (x, 2, 102), (x * .6, -16 * L, 100)], w, .96)
    # бие: том гэдэс
    big = lambda y: 1 + .46 * np.exp(-((y - .515) / .072) ** 2) + .10 * smooth(y, .55, .64) * (1 - smooth(y, .66, .70)); RX = lambda y: H.RX(y) * (1 + (big(y) - 1) * .62); ZF = lambda y: H.ZF(y) * (big(y) + .20 * np.exp(-((y - .50) / .05) ** 2)); ZB = lambda y: H.ZB(y) * (1 + (big(y) - 1) * .35)
    y = np.linspace(.440, .712, 13); m = len(y); V, F, t, _ = loft(np.c_[np.zeros(m), y, np.full(m, -.004)], X_(m), Z_(m), RX(y), ZF(y), ZB(y), 34, 2.25); q = smooth(V[:, 1], .47, .56); add(V, F, DEEL, [('belly', 1 - q + 1e-6), ('chest', q)], out=(0, .58, 0), shade=.9)
    on = lambda x, y, o=.004: np.stack([np.asarray(x, float), y, ZF(y) * np.clip(1 - np.abs(np.asarray(x, float) / RX(y)) ** 2.25, 0, 1) ** (1 / 2.25) - .004 + o], -1)
    yy = A([.690, .655, .600, .555, .505]); ribbon(on(np.interp(yy, [.505, .69], [-.112, .050]), yy), [(.2, .4, 1), (.1, .15, 1), (0, 0, 1), (-.3, 0, 1), (-.8, 0, .7)], .0105, 'chest', col=TRIM, m=11); a = np.linspace(np.radians(112), np.radians(428), 13); pipe(np.stack([np.cos(a) * .060, .706 - .010 * np.sin(a) + .004, np.sin(a) * .056 - .009], -1), .015, TRIM, 'chest', n=6)
    for k in (.2, .5, .8): p = on(np.interp(np.interp(k, [0, 1], [.665, .52]), [.505, .69], [-.112, .050]), np.interp(k, [0, 1], [.665, .52]), .012); V, F = ball(p, (.009, .009, .007), 10, 8); add(V, F, TRIM * 1.05, 'chest', out=p)
    J = B.J
    for s in (1, -1):   # өргөн ханцуй, үслэг зах
        S_ = 'L' if s > 0 else 'R'; mi = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d1, d2 = nrm(b - a), nrm(c - b); top = a - d1 * .032; end = c - d2 * .020; L1, L2 = np.linalg.norm(b - top), np.linalg.norm(end - b); k = np.linspace(0, 1, 10); sd = k * (L1 + L2); P = np.where((sd < L1)[:, None], top + d1 * sd[:, None], b + d2 * (sd - L1)[:, None]); r = curve([0, .06, .18, .45, .7, 1], [.014, .040, .056, .053, .048, .050])(k); D = np.gradient(P, axis=0); D /= np.linalg.norm(D, axis=1, keepdims=True); X = np.cross(D, A([0, 0, 1.])); X /= np.linalg.norm(X, axis=1, keepdims=True)
        V, F, t, kk = loft(P, X, np.cross(X, D), r, r, r, 18); q = kk * (L1 + L2); e = smooth(q, L1 - .035, L1 + .035); w0 = 1 - smooth(kk, 0, .16); add(V * mi, F, DEEL * (1 - .12 * (np.sin(t * 2 + kk * 7) > .75))[:, None], [('chest', w0 + 1e-6), ('uarm' + S_, (1 - w0) * (1 - e) + 1e-6), ('farm' + S_, (1 - w0) * e + 1e-6)], out=(top + end) / 2 * mi, shade=.9); V, F, _, _ = ring(end, d2, .050, .010, .016, 18); add(V * mi, F, c_(232, 214, 184), 'farm' + S_)
    y0 = .462; m = 5; k = np.linspace(0, 1, m); f = float(RX(y0)) + .007, float(ZF(y0)) + .008, float(ZB(y0)) + .007; V, F, t, KK = loft(np.c_[np.zeros(m), y0 - .024 + .048 * k, np.full(m, -.004)], X_(m), Z_(m), *[np.full(m, w) for w in f], 28, 2.25); add(V, F, BELT * (1.08 - .25 * (np.abs(KK - .5) < .1))[:, None], [('pelvis', .5), ('belly', .5)])
    for x, col in ((.072, c_(214, 160, 70)), (.100, c_(150, 58, 52))): p = A([x, y0 - .045, f[1] * .80]); V, F = ball(p, (.020, .026, .016), 12, 9); add(V, F, col, 'pelvis', out=p)   # бүсний даалин хоёр
    y1, yb = .455, .165; m, n = 5, 7
    for ac, wt, wb, bone, z1 in ((0, 58, 50, 'skL', .98), (np.pi, 58, 50, 'skR', .98), (np.pi / 2, 58, 47, 'skF', 1.0), (-np.pi / 2, 58, 47, 'skB', .90)):
        v = A([0, .3, .62, .91, 1.]); u = np.linspace(0, 1, n); V = np.stack([np.stack([np.cos(ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u)) * (.128 + .066 * q), np.full(n, y1 + (yb - y1) * q), np.sin(ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u)) * (.128 + .066 * q) * z1 - .004], -1) for q in v]).reshape(-1, 3); q = np.repeat(smooth(v, 0, .35), n); W = [(bone, q + 1e-6), ('pelvis', 1 - q)]; F = grid(m, n, False); bd = F.max(1) < 4 * n
        add(V, F[bd], DEEL2 * (1 - .1 * (np.sin(np.tile(u, m) * 13) > .7))[:, None], W, out=(0, .3, 0), shade=.9); add(V[3 * n:], grid(2, n, False), TRIM, [(bone, 1.)], out=(0, .3, 0), shade=.9); add(V * A([.97, 1, .97]), F, DEEL * .5, W, out=(0, .3, 0), ol=0); x = B.M['body'].pop(); B.M['body'].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
    K.PANT, K.BOOT, K.BOOT2 = c_(74, 56, 46), c_(120, 66, 46), c_(150, 96, 60); [K.leg(s) for s in (1, -1)]; H.K.hands()
    for n in ('hilt', 'sword'): B.M[n] = B.M['handL0'][:1]
    B.write(B.OUT + 'hun3.glb', whole=('body',), own=False)
if __name__ == '__main__': main()
