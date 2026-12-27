#!/usr/bin/env python3
"""Ойн аварга, 1-р бүлгийн сүүлийн босс (game/env/avarga.glb). Эзний 2026-12-27-ны гурван зургаар: хараалтай (нил ягаан), эдгэрсэн (ногоон).
Нэг бие, хоёр будаг: бүх хэлбэрийг хоёр удаа, өөр палитраар үүсгэж, хараалтай өнгийг COLOR, эдгэрсэн өнгийг UV + UV2-т хийнэ. foe_avarga.gd шэйдэр хооронд нь хувиргана (heal 0..1).
Цэгийн 4 дэх утга: 1 хүртэл = гэрэлтэх, .04 = мод (шэйдэр судал зурна). Нэр: _n хар хүрээгүй; crys* зөвхөн хараалтай, bud*, jims зөвхөн эдгэрсэн үед. Бие 1.0 өндөр. things(): тулааны эд зүйлс (avzuil.glb). python3 game/tools/build_avarga.py"""
import json, struct, numpy as np
import build_foes as B, build_env as E
from build_foes import A, ell, cap, body, solid, lock, loft, ribbon, stud, unit, smooth, frame, flipx
from build_env import sweep, ico, rgb
WOOD = .04
PALS = [dict(w0=rgb(92, 56, 40), w1=rgb(178, 128, 84), l0=rgb(44, 54, 28), l1=rgb(126, 138, 44), l2=rgb(74, 50, 96), v0=rgb(40, 26, 58), v1=rgb(98, 64, 122), b0=rgb(134, 112, 122), b1=rgb(214, 198, 198), a0=rgb(66, 36, 34), a1=rgb(130, 76, 58), c=rgb(92, 52, 88), ce=rgb(190, 124, 70), pat=rgb(206, 140, 74), s=rgb(142, 56, 48), g=rgb(214, 146, 66), f=rgb(200, 144, 112), fs=rgb(128, 62, 120), eye=rgb(214, 116, 255), pup=rgb(255, 236, 255), eg=1., crack=rgb(146, 48, 226), cg=1., swirl=rgb(150, 96, 60), sg=0., lash=rgb(58, 22, 60)),
        dict(w0=rgb(104, 64, 38), w1=rgb(182, 130, 82), l0=rgb(56, 106, 32), l1=rgb(150, 188, 56), l2=rgb(60, 112, 34), v0=rgb(54, 96, 26), v1=rgb(122, 176, 50), b0=rgb(192, 160, 126), b1=rgb(246, 230, 204), a0=rgb(104, 62, 34), a1=rgb(176, 116, 62), c=rgb(128, 80, 54), ce=rgb(250, 188, 58), pat=rgb(252, 196, 66), s=rgb(182, 66, 42), g=rgb(246, 190, 70), f=rgb(232, 166, 108), fs=rgb(206, 124, 78), eye=rgb(252, 246, 236), pup=rgb(44, 26, 22), eg=0., crack=rgb(104, 64, 38), cg=0., swirl=rgb(252, 196, 66), sg=.35, lash=rgb(52, 26, 18))]
P = PALS[0]; rng = np.random.RandomState(7)
PIV = dict(pelvis=(0, .53, 0), torso=(0, .555, 0), head=(0, .865, .045), jaw=(0, .865, .075), beard=(0, .832, .125), hair=(0, .955, .045), knot=(0, .652, .132), crysT=(0, .555, 0), bud=(0, .865, .045),
    uarmL=(.205, .770, -.005), farmL=(.283, .590, .0), fistL=(.316, .455, .012), palmL=(.316, .455, .012), capeL=(.16, .845, -.01), crysL=(.283, .590, .0), thighL=(.125, .475, .0), shinL=(.165, .285, .0), footL=(.195, .095, -.03), crysS=(.165, .285, .0),
    browL=(.037, .9350, .158), eyeL=(.0330, .9092, .1376), lidL=(.0330, .9092, .1376), lowL=(.0330, .9092, .1376), skF=(0, .53, .13), skB=(0, .53, -.12), skL=(.14, .53, 0), jims=(0, 0, 0))
def wood(m, f, lo, hi, h, cave=.018, tint=1.):
    def col(V, N): k = smooth(N[:, 1] * .5 + .5, .05, .85)[:, None]; v = .5 + .5 * np.sin(V[:, 0] * 41 + 2 * np.sin(V[:, 1] * 23)) * np.sin(V[:, 2] * 47 + V[:, 1] * 19); return (P['w0'] * (1 - k) * .55 + P['w1'] * (.45 + .55 * k)) * (1 - .16 * smooth(v, .5, .85))[:, None] * tint
    solid(m, f, lo, hi, h, col, cave=cave, glow=WOOD)
def leaf(m, p, d, o, L, w, tip=None, bend=.25, k=None, fold=.22):   # p угаас d чиглэлд, o гадагш: голын судалтай, нугалсан навч
    d = unit(d); o = unit(A(o, float) - d * np.dot(o, d)); s = np.cross(d, o); p = A(p, float); at = lambda t, x, u: p + d * L * t + o * L * (bend * np.sin(t * 2.4) * .6 - bend * .55 * t * t + u) + s * w * x; z = fold * w / L
    T = [at(0, 0, 0), at(.34, -.86, -z), at(.30, 0, z * .8), at(.34, .86, -z), at(.66, -.68, -z), at(.64, 0, z * .7), at(.66, .68, -z), at(1, 0, 0)]; k = rng.uniform(.84, 1.12) if k is None else k; c0, c1 = P['l0'], P['l1']; e = c1 if tip is None else tip
    C = A([c0 * .8, c0 * .75 + c1 * .25, c0 * .2 + c1 * .8, c0 * .6 + c1 * .4, c0 * .45 + e * .45, c0 * .1 + e * .9, c0 * .25 + e * .72, e * 1.04]) * k; F = [(0, 1, 2), (0, 2, 3), (1, 4, 5), (1, 5, 2), (2, 5, 6), (2, 6, 3), (4, 7, 5), (5, 7, 6)]; V = A(T); f = np.cross(V[A(F)[:, 1]] - V[A(F)[:, 0]], V[A(F)[:, 2]] - V[A(F)[:, 0]]) @ o < 0; F = A([(a, c, b) if q else (a, b, c) for (a, b, c), q in zip(F, f)])
    N = np.tile(o, (8, 1)) + s * A([0, -.5, 0, .5, -.4, 0, .4, 0])[:, None] + d * A([0, 0, 0, 0, .1, .1, .1, .3])[:, None]; E.add(m, V, F, C, N=N); U = A([T[i] for i in (0, 1, 3, 4, 6, 7)]) - o * .004; E.add(m, U, A([(0, 2, 1), (1, 2, 3), (2, 4, 3), (3, 4, 5)]) if np.cross(U[2] - U[0], U[1] - U[0]) @ o < 0 else A([(0, 1, 2), (1, 3, 2), (2, 3, 4), (3, 5, 4)]), c0 * .85 * k, N=np.tile(-o * .3 + A([0, .5, 0]), (6, 1)))
def vine(m, c0, c1, r0, r1, turns, a0, t=.0135, n=26, thorn=0, leaves=0, sq=1., flip=1, wob=.006):   # мөчийг ороосон ороонго
    c0, c1 = A(c0, float), A(c1, float); x, y, z = frame(c1 - c0); u = np.linspace(0, 1, n); a = a0 + flip * turns * 2 * np.pi * u; r = r0 + (r1 - r0) * u + wob * np.sin(u * 19); Q = c0 + (c1 - c0) * u[:, None] + (np.cos(a)[:, None] * x + np.sin(a)[:, None] * z * sq) * r[:, None]; R = t * (.35 + .65 * np.sin(np.clip(u * 1.02, 0, 1) * np.pi) ** .35)
    sweep(m, Q, R, [P['v0'] * .5 + P['v1'] * (.55 + .10 * np.sin(i * .9)) for i in range(n)], n=6)
    for i in range(thorn): j = int((i + .5) / thorn * n); o = unit(Q[j] - (c0 + (c1 - c0) * u[j])); q = Q[j] + o * R[j] * .6; sweep(m, [q, q + o * .016 + (c1 - c0) * .02, q + o * .030 - unit(c1 - c0) * .006], [.0085, .0055, .0004], [P['v0'], P['v1'] * .8, P['v1']], n=4)
    for i in range(leaves): j = int((i + .7) / leaves * n) % n; o = unit(Q[j] - (c0 + (c1 - c0) * u[j])); leaf(m, Q[j] + o * .006, A([0, -1., 0]) + o * .5 + np.cross(o, [0, 1, 0]) * rng.uniform(-.5, .5), o, .062 * rng.uniform(.8, 1.2), .017)
def crack(m, f, L, wd, o, x, y, n, sg=False):   # гадаргуу дээрх ан цав: дунд нь гэрэлтэнэ; эдгэрэхэд модны судал болно
    if not sg: L = A(L, float); L = np.concatenate([L[i] + (L[i + 1] - L[i]) * np.linspace(0, 1, 5)[:-1 if i < len(L) - 2 else None, None] for i in range(len(L) - 1)])
    u = np.linspace(0, 1, len(L)); V0 = len(E.M.get(m, [])); ribbon(m, f, L, wd * (np.sin(np.clip(u * .94 + .03, 0, 1) * np.pi) ** .7), o, x, y, n, P['swirl'] if sg else P['crack'], off=.0055)
    for q in range(V0, len(E.M[m])): V, N, C, F = E.M[m][q]; C = C.copy(); C[:, 3] = P['sg'] if sg else P['cg'] * .85; E.M[m][q] = (V, N, C, F)
def crystal(m, p, d, L, r): d = unit(d); x, y, z = frame(d); p = A(p, float); a = np.arange(5) / 5 * 6.283; ring = lambda t, q: p + d * L * t + (np.cos(a)[:, None] * x + np.sin(a)[:, None] * z) * r * q; V = np.r_[[p - d * L * .12], ring(.15, .75), ring(.62, 1.), [p + d * L]]; j = np.arange(5); q = (j + 1) % 5; F = np.r_[np.c_[np.zeros(5, int), 1 + j, 1 + q], np.c_[1 + j, 6 + j, 1 + q], np.c_[1 + q, 6 + j, 6 + q], np.c_[6 + j, np.full(5, 11), 6 + q]]; C = np.where((np.arange(12) % 2 == 0)[:, None], rgb(150, 44, 220), rgb(214, 110, 255)); C[-1] = rgb(255, 214, 255); E.add(m, V, F, C, sway=.55, ctr=p + d * L * .4, flat=True)
pm = lambda f, k, s=1: [(f(1), k, s), (f(-1), k, s)]
def rbox(c, h, r, yaw=0):   # булантай хуруу
    c, h = A(c, float), A(h, float) - r; a = np.radians(yaw); ca, sa = np.cos(a), np.sin(a)
    def f(p): q = p - c; q = np.abs(np.stack([q[..., 0] * ca - q[..., 2] * sa, q[..., 1], q[..., 0] * sa + q[..., 2] * ca], -1)) - h; return np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - r
    return f
def build():
    global rng; rng = np.random.RandomState(7); B.rng = np.random.RandomState(7); E.M = {}
    # ---- их бие: өргөн цээж, бөгтөр нуруу
    T = [(ell((0, .735, -.015), (.200, .125, .125)), 0, 1), (ell((0, .640, .005), (.148, .110, .112)), .05, 1), (ell((0, .555, 0), (.138, .060, .108)), .03, 1), (ell((0, .800, -.055), (.170, .085, .105)), .05, 1)] + pm(lambda s: ell((s * .085, .745, .075), (.088, .056, .050), s * 10), .016) + pm(lambda s: ell((s * .045, .672, .096), (.040, .030, .024)), .010) + pm(lambda s: ell((s * .042, .615, .096), (.036, .026, .022)), .010) + pm(lambda s: ell((s * .115, .640, .045), (.036, .062, .046), s * -14), .016)
    T += [(ell((0, .652, .138), (.036, .036, .030)), .012, -1), (cap((0, .80, 0), (0, .875, .045), .075, .055), .03, 1)]; ft = body(T); wood('torso', ft, (-.26, .48, -.19), (.26, .93, .17), .0195)
    F_ = ((0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1))   # цээжний ан цав: зангилаанаас салаална
    for L, w in [([(.02, .655), (.05, .685), (.068, .68), (.105, .725), (.125, .72), (.165, .765)], .0115), ([(-.02, .655), (-.045, .69), (-.075, .69), (-.10, .73), (-.155, .755)], .0115), ([(-.02, .630), (-.06, .625), (-.080, .600), (-.130, .595)], .0095), ([(.02, .630), (.055, .632), (.085, .60), (.125, .60)], .0095), ([(0, .66), (.014, .70), (-.008, .735), (.004, .78)], .010), ([(.068, .68), (.095, .665), (.135, .672)], .008), ([(-.075, .69), (-.10, .67), (-.14, .68)], .008)]: crack('torso_n', ft, L, w, *F_)
    for L, w in [([(0, .585), (-.03, .635), (-.045, .63), (-.10, .71)], .011), ([(0, .585), (.035, .64), (.05, .635), (.10, .70)], .011)]: crack('torso_n', ft, L, w, (0, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, -1))
    # хар зангилаа: цээжин дэх гэрэлтэй цөм, түүнийг ороосон үндэс
    k0 = A(PIV['knot']); V, F = ico(2); d = 1 + .22 * (np.sin(V[:, 0] * 9) * np.sin(V[:, 1] * 8 + 1) > .15); E.add('knot_n', V * d[:, None] * .031 + k0, F, np.where((V[:, 2:3] * d[:, None]) > .95, rgb(250, 200, 255), rgb(176, 62, 236)), sway=.9, ctr=k0)
    for i in range(5): a = np.linspace(0, 5.4, 14) + i * 1.3; t = A([np.cos(i * 1.25), np.sin(i * 1.25), .35]); x, y, z = frame(t); sweep('knot', k0 + (np.cos(a)[:, None] * x + np.sin(a)[:, None] * z) * .0345, .0072 * np.sin(np.linspace(.15, 3.0, 14)) + .001, [rgb(38, 22, 52), rgb(82, 48, 108)] * 7, n=5)
    # ---- навчин нөмрөг: суурь бүрхүүл + 5 эгнээ. Дунд нь биед, хажуу нь гараа дагана
    def dome(a, r): sa, ca = np.sin(a), np.cos(a); return A([sa * r * .312, .934 - .070 * r ** 2 - .035 * np.maximum(0, r - .7) * 3 * abs(sa) - (.085 * r if ca > 0 else .01 * r) * abs(ca), -.022 + ca * r * (.150 if ca > 0 else .165)])
    for a0, a1, m in ((30, 132, 'capeL'), (126, 234, 'torso'), (-32, 32, 'torso')):
        a = np.radians(np.linspace(a0, a1, 11)); r = np.linspace(.16, 1.0, 6); V = A([dome(x, y) for y in r for x in a]) - A([0, .012, 0]); i, j = np.meshgrid(np.arange(5), np.arange(10), indexing='ij'); i, j = i.ravel(), j.ravel(); F = np.r_[np.c_[i * 11 + j, i * 11 + j + 1, i * 11 + 11 + j], np.c_[i * 11 + j + 1, i * 11 + 12 + j, i * 11 + 11 + j]]; f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])[:, 1] < 0; F = np.where(f[:, None], F[:, ::-1], F); E.add(m + '_n', np.r_[V, V - A([0, .012, 0])], np.r_[F, F[:, ::-1] + 66], np.r_[np.tile(P['l0'] * .9, (66, 1)), np.tile(P['l0'] * .45, (66, 1))], N=np.r_[V * A([3, 0, 3]) + A([0, 1., 0]), np.tile([0, -1., 0], (66, 1))])
    for q, (r, num, L, w) in enumerate([(1.0, 34, .150, .032), (.84, 32, .135, .031), (.66, 28, .125, .029), (.47, 22, .115, .027), (.29, 14, .100, .025)]):
        for i in range(num):
            a = (i + .5 * (q % 2) + rng.uniform(-.2, .2)) / num * 360; a_ = np.radians(a); m = 'capeL' if 32 <= a < 129 else 'torso' if a < 32 or 129 <= a < 231 or a > 328 else None; u, t = rng.uniform(.85, 1.15), rng.uniform()
            if m is None: continue
            p = dome(a_, r); o = unit(A([np.sin(a_), 0, np.cos(a_)])); back = max(0., -np.cos(a_)); front = max(0., np.cos(a_)); l = L * (1 + [.60, .55, .50, .40, .30][q] * back ** 3) * u * (1 - .28 * front); n = o * (.80 - .1 * q) + A([0, .55 + .12 * q, 0]); leaf(m, p, A([0, -1., 0]) * (.80 - .13 * q) + o * (.42 + .10 * q) * (1 - .62 * back), n, l, w * rng.uniform(.9, 1.15), tip=P['l2'] if q < 2 and t < .45 else None, bend=.22)
    for i in range(7):   # энгэрийн навч: цээжинд буусан хоёр зах
        for s in (1, -1): t = i / 6; p = A([s * (.165 - .070 * t), .800 - .070 * t, .112 + .014 * t]); leaf('torso', p, A([s * -.15, -1, .20]), A([s * .35, .25, 1]), .080 * rng.uniform(.85, 1.1), .024)
    # ---- гар: мөр, бугалга, шуу
    fu = body([(ell((.212, .755, -.005), (.070, .070, .074)), 0, 1), (cap((.220, .760, 0), (.283, .590, 0), .066, .056), .02, 1), (ell((.262, .690, .024), (.052, .066, .042), 18), .012, 1), (ell((.252, .690, -.040), (.044, .066, .036), 18), .012, 1)]); wood('uarmL', fu, (.10, .50, -.12), (.37, .87, .11), .0185)
    for L in ([(-.03, .755), (.0, .725), (-.004, .70), (.03, .665)], [(.0, .725), (.025, .72), (.04, .735)]): crack('uarmL_n', fu, L, .007, (.30, 0, 0), (0, 0, 1), (0, 1, 0), (1, 0, 0))
    ff = body([(cap((.283, .590, 0), (.312, .475, .008), .058, .066), 0, 1), (ell((.312, .535, .010), (.060, .070, .066), 12), .02, 1)]); wood('farmL', ff, (.20, .40, -.09), (.40, .67, .10), .0175)
    u = np.linspace(0, 1, 34); q = lambda c, r, t0, n: [(c[0] + r * (1 - .92 * v) * np.cos(t0 + n * 6.283 * v), c[1] + r * (1 - .92 * v) * np.sin(t0 + n * 6.283 * v)) for v in u]; crack('farmL_n', ff, q((.006, .530), .030, 1.2, 1.7), .0062, (.30, 0, 0), (0, 0, 1), (0, 1, 0), (1, 0, 0), sg=True)
    crack('farmL_n', ff, [(-.02, .585), (-.002, .565), (-.012, .545), (.012, .51)], .0065, (.31, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)); w0, w1 = A([.281, .605, 0]), A([.318, .455, .012]); vine('farmL', w0, w1, .070, .078, 2.55, .6, thorn=5, leaves=5, n=40); vine('farmL', w0 + A([0, -.02, 0]), w1 + A([0, .045, 0]), .072, .080, 1.2, 3.4, t=.0105, flip=-1, thorn=2, n=22)
    for i in range(8): a = i / 8 * 6.283 + .3; x, y, z = frame(w1 - w0); o = np.cos(a) * x + np.sin(a) * z; leaf('farmL', w0 + o * .055 + A([0, .010, 0]), A([0, -1., 0]) + o * .55, o, .075 * rng.uniform(.8, 1.2), .022, tip=P['l2'] if i % 3 == 0 else None)
    # гарын сарвуу: хагас нударга, дэлгэсэн алга. Том, дөрвөлжин хуруу
    h = lambda x, y, z: A([.318 + x, .390 + y, .010 + z]); HX, HN = (.20, .28, -.11), (.43, .50, .13); palm = [(ell(h(0, .025, 0), (.052, .056, .072)), 0, 1), (cap(h(0, .05, 0), h(-.002, .085, 0), .054, .056), .02, 1)]
    G = list(palm)
    for i, z in enumerate((-.054, -.018, .018, .054)): r = .0235 - .001 * abs(i - 1); G += [(cap(h(.022, -.012, z), h(.018, -.064 + .003 * abs(i - 1.5), z * 1.06), r * .93), .0015, 1), (cap(h(.016, -.074, z), h(-.030, -.082, z), r * .90), .0015, 1), (cap(h(-.034, -.078, z), h(-.046, -.040, z * .95), r * .9), .003, 1)]
    G += [(cap(h(-.030, .030, .060), h(-.052, -.006, .088), .026, .024), .008, 1), (cap(h(-.052, -.006, .088), h(-.056, -.044, .078), .023, .020), .004, 1)]; fg = body(G); wood('fistL', fg, (.23, .27, -.10), (.42, .50, .14), .0125, cave=.013)
    G = list(palm)
    for i, (z, l) in enumerate(((-.056, .070), (-.019, .086), (.019, .088), (.056, .074))): r = .0225; G += [(cap(h(.004, -.012, z), h(-.004, -.012 - l * .6, z * 1.16), r * .93), .0015, 1), (cap(h(-.004, -.012 - l * .6, z * 1.12), h(-.022, -.012 - l * 1.12, z * 1.2), r * .96, r * .85), .003, 1)]
    G += [(cap(h(-.020, .030, .060), h(-.040, -.010, .096), .026, .024), .008, 1), (cap(h(-.040, -.010, .096), h(-.056, -.046, .104), .022, .019), .004, 1)]; fp = body(G); wood('palmL', fp, (.22, .24, -.12), (.42, .50, .15), .0135, cave=.013)
    # ---- бүс: улаан торго, алтан зоос, ороонго
    loft('pelvis', [(0, .575, 0), (0, .57, 0), (0, .548, 0), (0, .543, 0)], [.146, .156, .157, .148], [P['s'] * .7, P['s'], P['s'] * .9, P['s'] * .6], n=26, oval=.80); loft('pelvis', [(0, .543, 0), (0, .538, 0), (0, .514, 0), (0, .509, 0)], [.148, .158, .156, .146], [P['s'] * .6, P['s'] * .95, P['s'] * .85, P['s'] * .55], n=26, oval=.80); loft('pelvis', [(0, .515, 0), (0, .46, 0), (0, .42, 0)], [.145, .140, .10], P['w0'] * .7, n=16, oval=.82)
    z = .128; loft('pelvis', [(0, .542, z), (0, .542, z + .012), (0, .542, z + .018)], [.047, .047, .040], [P['g'] * .6, P['g'], P['g'] * .8], n=20, ref=(0, 1, 0)); loft('pelvis', [(0, .542, z + .016), (0, .542, z + .0195)], [.034, .032], [P['g'] * .55, P['g'] * .62], n=18, ref=(0, 1, 0))
    for i in range(4): a = i * np.pi / 2 + np.pi / 4; c = A([np.cos(a) * .0135, .542 + np.sin(a) * .0135, z + .021]); loft('pelvis_n', [c - A([0, 0, .002]), c + A([0, 0, .0035])], [.0125, .0085], [P['g'] * .9, P['g'] * 1.15], n=4, ref=(0, 1, 0), flat=True)
    a = np.linspace(-2.5, 2.7, 30); vine_ = np.c_[np.sin(a) * .166, .552 + .026 * np.sin(a * 1.9 + .8), np.cos(a) * .138]; sweep('pelvis', vine_, .0135 * np.sin(np.linspace(.25, 2.95, 30)) ** .5, [P['v0'] * .5 + P['v1'] * (.55 + .10 * np.sin(i * .9)) for i in range(30)], n=6)
    # ---- банзал: урт хормойвч, навчин эгнээ
    def cloth(m, s, W, L, y0, z0, two):
        def sheet(k, dz, c, tipy, e): xs = A([-1, -.5, 0, .5, 1]); V = []; t = np.linspace(0, 1, 5); [V.append([x * W * k * (1 + .10 * v), y0 - L * v * (1 if v < 1 else (1 + tipy * (1 - abs(x)) - .10 * (abs(x) == .5))) - (1 - k) * .02 * (v == 0) + (1 - k) * L * .16 * (v == 1), z0 + s * (dz + .030 * v + .004 * np.cos(x * 5))]) for v in t for x in xs]; i, j = np.meshgrid(np.arange(4), np.arange(4), indexing='ij'); i, j = i.ravel(), j.ravel(); F = np.r_[np.c_[i * 5 + j, i * 5 + j + 1, i * 5 + 5 + j], np.c_[i * 5 + j + 1, i * 5 + 6 + j, i * 5 + 5 + j]]; V = A(V); f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]])[:, 2] * s < 0; F = np.where(f[:, None], F[:, ::-1], F); E.add(m, np.r_[V, V - A([0, 0, s * e])], np.r_[F, F[:, ::-1] + 25], np.r_[c * np.repeat(np.linspace(.78, 1.05, 5), 5)[:, None], np.tile(c * .5, (25, 1))], N=np.r_[np.tile([0, .2, s * 1.], (25, 1)) + V * A([3, 0, 0]), np.tile([0, 0, -s * 1.], (25, 1))])
        sheet(1., .004, P['ce'], .24, .006); sheet(.80, .009, P['c'], .20, .003)
        if two:   # алтан улзуй хээ
            c = lambda t: z0 + s * (.0175 + .030 * t); y = y0 - L * .62; g = lambda Q, r: sweep(m + '_n', [(x, y + v, c((y0 - y - v) / L)) for x, v in Q], r, P['pat'], n=4); a = np.linspace(0, 5.2, 16)
            for q in (1, -1): g([(q * (.021 - .013 * np.cos(v) * (1 - .10 * v)), -.010 + .013 * np.sin(v) * (1 - .10 * v)) for v in a], .0036)
            g([(.013 * np.cos(v + 4.71), .020 + .015 * np.sin(v + 4.71)) for v in np.linspace(.3, 5.98, 14)], .0036); g([(0, .034), (0, .052)], [.006, .0005]); g([(0, -.004), (0, -.030), (0, -.046)], [.004, .006, .0005])
    cloth('skF', 1, .062, .270, .520, .132, True); cloth('skB', -1, .072, .235, .520, -.126, False)
    for s, x in ((1, .046), (-1, -.052)): sweep('skF', [(x * .6, .520, .150), (x, .47, .168), (x * 1.15, .415 - .02 * s, .176)], [.012, .017, .021], [P['s'] * .8, P['s'], P['s'] * .85], n=5)
    for m, a0, a1 in (('skF', 14, 52), ('skL', 50, 130), ('skB', 128, 164)):
        for sd in ((1, -1) if m != 'skL' else (1,)):
            for q, (L, w, y) in enumerate([(.225, .040, .500), (.170, .038, .505), (.115, .034, .510)]):
                n = [3, 3, 2][q] if m != 'skL' else [6, 6, 5][q]
                for i in range(n):
                    a = np.radians(a0 + (i + .5) / n * (a1 - a0)); o = A([sd * np.sin(a), 0, np.cos(a)]); p = A([sd * np.sin(a) * (.150 + .007 * q), y, np.cos(a) * (.120 + .007 * q)]); leaf(m, p, A([0, -1, 0]) + o * (.46 + .08 * q), o + A([0, .25, 0]), L * rng.uniform(.85, 1.12), w * rng.uniform(.9, 1.15), tip=P['l2'] if q < 1 else None, bend=.12)
                    if q == 0: lock(m, [p - o * .010, p + o * .055 + A([0, -.13, 0]), p + o * .085 + A([0, -.250 * rng.uniform(.85, 1.1), 0])], .036, P['c'] * .55, P['c'] * .8, nrm=o, k=4, n=4)
    # ---- хөл: зузаан их бие шиг
    fh = body([(cap((.118, .465, 0), (.165, .290, .004), .076, .082), 0, 1), (ell((.142, .385, .030), (.066, .085, .058), -12), .015, 1), (ell((.146, .385, -.036), (.060, .085, .050), -12), .015, 1)]); wood('thighL', fh, (.01, .20, -.12), (.28, .59, .12), .0200)
    crack('thighL_n', fh, [(.02, .455), (.0, .42), (.012, .40), (-.012, .345), (-.002, .32)], .0085, (.14, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)); crack('thighL_n', fh, [(.012, .40), (.035, .385), (.05, .395)], .0065, (.14, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)); crack('thighL_n', fh, [(-.02, .45), (.01, .41), (.0, .38), (.03, .34)], .007, (.2, 0, 0), (0, 0, 1), (0, 1, 0), (1, 0, 0))
    fs = body([(cap((.165, .285, .0), (.190, .115, -.014), .076, .092), 0, 1), (ell((.180, .210, -.030), (.074, .075, .066)), .02, 1)]); wood('shinL', fs, (.05, .02, -.13), (.31, .39, .11), .0195)
    crack('shinL_n', fs, [(.03, .235), (.008, .20), (.02, .18), (-.006, .13)], .010, (.18, 0, 0), (1, 0, 0), (0, 1, 0), (0, 0, 1)); s0, s1 = A([.163, .290, 0]), A([.183, .165, -.010]); vine('shinL', s0, s1, .092, .102, 2.2, .2, t=.0150, thorn=4, leaves=4, n=38); vine('shinL', s0 + A([.004, -.03, 0]), s1 + A([0, .02, 0]), .094, .100, 1.0, 2.6, t=.012, flip=-1, thorn=2, n=22)
    for i in range(8): a = i / 8 * 6.283; o = A([np.cos(a), 0, np.sin(a)]); leaf('shinL', A([.168, .270, 0]) + o * .082, A([0, -1., 0]) + o * .35, o, .075 * rng.uniform(.8, 1.2), .023, tip=P['l2'] if i % 2 else None)
    G = [(cap((.190, .115, -.030), (.196, .062, -.030), .078, .080), 0, 1), (ell((.200, .050, .045), (.092, .052, .085)), .025, 1)]
    for x, z, w, l, y, yaw in [(.142, .108, .034, .062, .040, -4), (.204, .118, .029, .060, .036, 6), (.255, .102, .026, .054, .032, 16), (.293, .074, .022, .046, .028, 28)]: G += [(rbox((x, y, z), (w, y + .004, l), .016, yaw), .0025, 1)]
    fo = body(G); wood('footL', lambda q: np.maximum(fo(q), -q[..., 1]), (.08, -.013, -.13), (.33, .21, .20), .0145, cave=.014); a = np.linspace(-1.9, 1.9, 18); sweep('footL', np.c_[.196 + np.sin(a) * .094, .098 - .018 * np.cos(a), .010 + np.cos(a) * .088], .0085, P['swirl'], n=5)
    # ---- толгой
    K = 1.20; C0 = A([0, .902, .092]); H = lambda x, y, z: C0 + A([x, y, z]) * K; el = lambda c, r, t=0: ell(H(*c), A(r) * K, t); ca = lambda a, b, r0, r1=None: cap(H(*a), H(*b), r0 * K, (r1 or r0) * K)
    G = [(el((0, .008, -.010), (.060, .070, .062)), 0, 1), (ca((-.036, .024, .040), (.036, .024, .040), .0150), .010, 1), (ca((0, .020, .050), (0, -.006, .066), .0095, .0150), .007, 1), (el((0, -.036, .032), (.044, .020, .034)), .010, 1)] + pm(lambda s: el((s * .0145, -.012, .060), (.0115, .009, .011)), .005) + pm(lambda s: el((s * .038, -.012, .038), (.022, .017, .020)), .008) + pm(lambda s: el((s * .0275, .006, .058), (.0180, .0125, .0145)), .006, -1); fc = body(G)
    def skin(V, N): k = smooth(N[:, 1] * .5 + .5, .1, .8)[:, None]; e = np.minimum(*[np.linalg.norm((V - H(s * .0275, .006, .050)) * A([1, 1.25, .6]), axis=1) for s in (1, -1)]); t = smooth(e, .040, .014)[:, None] * .75; return (P['f'] * (.72 + .30 * k)) * (1 - t) + P['fs'] * (.80 + .2 * k) * t
    solid('head', fc, H(-.074, -.066, -.076), H(.074, .086, .088), .0098, skin, cave=.008)
    e = lambda s: H(s * .0275, .006, .0380)
    for s in (1,):
        c = e(s); V, F = ico(2); r = .0172 * K; E.add('eyeL_n', V * r * A([1.02, .90, .85]) + c, F, P['eye'], sway=P['eg'], ctr=c)
        def g(R, col, gl, dx=0., dy=0., e=.0009):   # солонго, гялбаа: нүдний гадаргууг дагасан дугуй
            a = np.arange(14) / 14 * 6.283; q = np.r_[[[dx, dy]], np.c_[np.cos(a) * R * .6 + dx, np.sin(a) * R * .65 + dy], np.c_[np.cos(a) * R + dx, np.sin(a) * R * 1.08 + dy]] / r; z = np.sqrt(np.maximum(0, 1 - (q[:, 0] / 1.02) ** 2 - (q[:, 1] / .90) ** 2)) * .85 * r + e; E.add('eyeL_n', c + np.c_[q * r, z], [w for i in range(14) for j in [(i + 1) % 14] for w in ((0, i + 1, j + 1), (i + 1, i + 15, j + 1), (j + 1, i + 15, j + 15))], col, sway=gl, N=np.tile([0, 0, 1.], (29, 1)))
        g(.0098 * K, P['pup'] * (.75 if P['eg'] else 1.) + P['eye'] * .25 * P['eg'], P['eg']); g(.0032 * K, A([1., 1, 1]), P['eg'] if P['eg'] else .5, .0034 * K, .0040 * K, .0014)
        for m, sy in (('lidL', 1), ('lowL', -1)):   # зовхи: хагас бөмбөрцөг, ирмэг нь хар сормуус
            R = .0192 * K; ph = np.linspace(0, np.pi / 2, 6); a = np.arange(18) / 18 * 6.283; V = A([[np.cos(p) * np.cos(q), sy * np.sin(p), np.cos(p) * np.sin(q)] for p in ph for q in a]) * R * A([1.02, .92, .88]); i, j = np.meshgrid(np.arange(5), np.arange(18), indexing='ij'); i, j = i.ravel(), j.ravel(); q = (j + 1) % 18; F = np.r_[np.c_[i * 18 + j, i * 18 + 18 + j, i * 18 + q], np.c_[i * 18 + q, i * 18 + 18 + j, i * 18 + 18 + q]]; E.add(m + '_n', V + c, F, (P['f'] * .92 * .5 + P['fs'] * .5) * (.88 if sy > 0 else 1.), ctr=c)
            a = np.arange(19) / 18 * 6.283; sweep(m + '_n', c + np.c_[np.cos(a) * R * 1.03, np.zeros(19), np.sin(a) * R * .90], .0021, P['lash'], n=4)
    for i in range(6):   # хөмсөг: зузаан, гадагш самнасан
        t = i / 5; b = A(PIV['browL']) + A([-.026 + .042 * t, -.001 + .004 * np.sin(t * 3), .004 - .010 * t * t]); lock('browL', [b + A([-.006, -.003, 0]), b + A([.012, .008 - .003 * t, .004]), b + A([.034, .006 - .012 * t, -.007 - .008 * t])], .0118, P['b0'] * .55 + P['b1'] * .45, P['b1'], nrm=(0, .4, 1), k=4, n=5, th=.6)
    # ам: хонхор, дээд шүд толгойд; доод уруул, шүд, хэл эрүүнд
    V, F = ico(2); E.add('head', V * A([.043, .036, .030]) * K + H(0, -.054, .018), F, rgb(58, 20, 28), ctr=H(0, -.054, .018)); V, F = ico(1)
    for i in range(6): x = (i - 2.5) * .0098; E.add('head_n', V * A([.0050, .0062, .0040]) * K + H(x, -.0425 - .004 * abs(x) / .025, .0570 - 9. * x * x), F, rgb(246, 236, 218), ctr=H(x, -.0385, .0560 - 9. * x * x))
    for s in (1, -1): b = H(s * .0275, -.044, .0505); sweep('head_n', [b, b + A([0, -.018, .002])], [.0052, .0006], rgb(250, 242, 224), n=5)
    G = [(el((0, -.072, .020), (.044, .017, .038)), 0, 1), (ca((-.024, -.0625, .050), (.024, -.0625, .050), .0095), .008, 1)]; fj = body(G); solid('jaw', fj, H(-.056, -.100, -.026), H(.056, -.044, .074), .0088, lambda V, N: np.tile(P['f'] * .5 + P['fs'] * .42, (len(V), 1)), cave=.007)
    V, F = ico(2); E.add('jaw_n', V * A([.022, .0085, .022]) * K + H(0, -.0535, .036), F, rgb(214, 84, 84), ctr=H(0, -.0535, .036))
    for i in range(5): x = (i - 2) * .0095; V, F = ico(1); E.add('jaw_n', V * A([.0046, .0048, .0036]) * K + H(x, -.0530, .0540 - 9. * x * x), F, rgb(240, 228, 208), ctr=H(x, -.0530, .0540 - 9. * x * x))
    for s in (1, -1): b = H(s * .0260, -.055, .0490); sweep('jaw_n', [b, b + A([s * .001, .017, .002])], [.0056, .0006], rgb(250, 242, 224), n=5)
    for m, k in (('lipS', 1), ('lipF', -1)): u = np.linspace(-1, 1, 11); PIV[m] = PIV['head']; sweep(m + '_n', [H(x * .031, -.0475 + k * .0085 * (x * x - .5), .0665 - .017 * x * x) for x in u], .0022 * (1 - .6 * u ** 4), P['lash'], n=4)
    for s in (1, -1):   # сахал: хамрын доороос хоёр тийш, хацраас доош
        for i in range(5): t = i / 4; b = H(s * (.004 + .026 * t), -.0225 - .003 * t, .0660 - .014 * t); lock('head', [b, b + A([s * (.016 + .004 * t), -.006 - .003 * t, .007]), b + A([s * (.032 + .006 * t), -.022 - .012 * t, .000]), b + A([s * (.040 + .008 * t), -.046 - .016 * t, -.004])], .0150, P['b0'] * .7 + P['b1'] * .3, P['b1'], ctr=H(0, -.03, .0), k=5, n=5)
        for q in range(2):
            for i in range(4): t = i / 3; b = H(s * (.050 + .004 * q), .002 - .032 * t, .030 - .018 * q); lock('head', [b, b + A([s * .020, -.030, .006 - .004 * q]), b + A([s * (.036 - .010 * t), -.080 - .010 * t, .004])], .0185, P['b0'] * .75 + P['b1'] * .25, P['b1'], ctr=H(0, -.02, -.02), k=4, n=5)
    for q in range(3):   # урт сахал: дунд нь шовх
        n = 7 + 2 * q
        for i in range(n): x = (i / (n - 1) - .5) * 2; b = H(x * .044, -.066 - .004 * (1 - x * x), .052 - .032 * x * x - .008 * q); l = (.066 + .062 * (1 - abs(x)) + .012 * q) * rng.uniform(.9, 1.08); lock('beard', [b, b + A([x * .020, -l * .30, .022 - .006 * q]), b + A([x * .020, -l * .70, .024 - .008 * q]), b + A([x * .006 + .004, -l * 1.08, .014 - .006 * q])], .0200, P['b0'] * .8 + P['b1'] * .2, P['b1'], ctr=H(0, -.08, -.02), k=5, n=5)
    # үс: навчис, духан дээр нь дээш босоо том навч
    hc = H(0, .012, -.018); V, F = ico(2); keep = ~((V[F].mean(1)[:, 2] > .42) & (V[F].mean(1)[:, 1] < .62)); E.add('head', V * A([.070, .074, .070]) * K + hc, F[keep], P['l0'] * .8, N=V)
    for q, (e_, n, L, w) in enumerate([(-28, 11, .120, .030), (2, 13, .115, .030), (30, 12, .105, .029), (56, 9, .095, .030), (78, 5, .085, .030)]):
        for i in range(n):
            a = np.radians(48 + (i + .5 * (q % 2) + rng.uniform(-.15, .15)) / (n - .5) * 264); e_r = np.radians(e_); d = A([np.sin(a) * np.cos(e_r), np.sin(e_r), np.cos(a) * np.cos(e_r)]); o = unit(A([np.sin(a), .5 * (e_ > 20) + .1, np.cos(a)])); leaf('head', hc + d * A([.068, .074, .070]) * K, A([0, -1., 0]) + A([np.sin(a), 0, np.cos(a)]) * (.45 + .012 * max(e_, 0)), o, L * rng.uniform(.85, 1.15), w)
    for az, L in ((-34, .070), (34, .070), (-16, .062), (16, .062), (-52, .085), (52, .085)): a = np.radians(az); leaf('head', hc + A([np.sin(a) * .052, .068, np.cos(a) * .052]) * K, A([np.sin(a) * 1.3, -.35 - abs(np.sin(a)) * .5, np.cos(a) * .55]), A([np.sin(a) * .5, 1., .8]), L, .023, bend=.5)
    for x, L in ((0, .075), (-.5, .058), (.5, .058)): leaf('head', H(x * .03, .064, .016), A([x * .7, 1, .15]), A([x, .2, 1]), L, .024, bend=.6)
    # эвэр: модны мөчир; эдгэрэхэд нахиа гарна
    for s in (1, -1):
        def br(L, r0, r1, n=7): L = A(L, float) * A([s, 1, 1]); k = len(L); c = [P['a0'] * (.55 - .5 * i / k) + P['a1'] * (.5 + .5 * i / k) * (1 if i % 2 else .86) for i in range(k)]; sweep('head', L, np.linspace(r0, r1, k), c, n=n); return L[-1], unit(L[-1] - L[-2])
        ends = [br([(.052, .965, .055), (.095, .990, .052), (.140, .992, .040), (.172, 1.020, .030), (.178, 1.062, .026), (.160, 1.098, .030), (.158, 1.128, .040)], .0230, .0060), br([(.140, .992, .040), (.180, 1.000, .030), (.222, .998, .036), (.258, 1.018, .046), (.268, 1.048, .044)], .0155, .0045), br([(.222, .998, .036), (.250, .982, .050), (.282, .986, .056)], .0100, .0035, 6), br([(.178, 1.062, .026), (.200, 1.090, .010), (.196, 1.120, -.004)], .0100, .0035, 6), br([(.160, 1.098, .030), (.136, 1.112, .026), (.122, 1.136, .030)], .0075, .0030, 5), br([(.150, .994, .036), (.168, .975, -.006), (.188, .992, -.046), (.190, 1.024, -.062)], .0125, .0040, 6), br([(.100, .987, .052), (.108, 1.024, .066), (.100, 1.046, .080)], .0085, .0030, 5)]
        for p, d in ends: leaf('bud', p - d * .004, d + A([s * .3, .3, .2]), A([s * .2, .1, 1]), .042, .0165, k=1.05); leaf('bud', p - d * .008, d * .4 + A([s * .9, .2, -.1]), A([0, .4, 1]), .032, .0135, k=1.)
    # ---- талст (зөвхөн хараалтай), жимс (зөвхөн эдгэрсэн)
    crystal('crysL', (.340, .600, .012), (.62, 1., .10), .075, .017); crystal('crysL', (.352, .575, .035), (.9, .55, .45), .045, .011); crystal('crysS', (.215, .270, .050), (.6, .8, .7), .055, .013)
    for s in (1, -1): crystal('crysT', (s * .205, .832, .112 if s > 0 else .098), (s * .35, .1, 1), .055, .016); crystal('crysT', (s * .175, .850, -.150), (s * .5, .9, -.7), .065, .016)
    V, F = ico(2); E.add('jims', V * A([.020, .021, .020]), F, rgb(224, 44, 40), sway=.25, ctr=(0, 0, 0)); sweep('jims', [(0, .018, 0), (.003, .032, 0)], [.003, .002], rgb(96, 62, 34), n=4); leaf('jims', (.002, .028, 0), (1, .4, .2), (0, 1, 0), .030, .010)
    for k in ('uarm', 'farm', 'fist', 'palm', 'cape', 'crys', 'thigh', 'shin', 'foot', 'brow', 'eye', 'lid', 'low', 'sk'): flipx(k + 'L', k + 'R')
    E.M['crysZ'] = E.M.pop('crysS'); flipx('crysZ', 'crysY'); return E.M
def things():   # тулааны эд зүйлс (avzuil.glb): газраас гарах үндэс, ороох үндэс, хөх алчуур
    global rng; rng = np.random.RandomState(3); B.rng = np.random.RandomState(3); E.M = {}; V0, V1 = rgb(48, 28, 66), rgb(122, 78, 146)
    for i in range(7):
        a = i * 2.4; q = 0 if i == 0 else .17 + .05 * (i % 3); h = [1.15, .80, .62, .74, .52, .66, .48][i]; x, z = np.cos(a) * q, np.sin(a) * q * .7; u = np.linspace(0, 1, 9); w = .10 * np.sin(u * 5 + i); sweep('root', np.c_[x * (1 + .8 * u) + w * np.cos(a + 1.5), -.12 + (h + .12) * u, z * (1 + .8 * u) + w * np.sin(a + 1.5) * .6], (.085 if i == 0 else .062) * (1 - u ** 1.6) + .002, [V0 * (.8 + .5 * v) + (V1 - V0) * v for v in u], n=6)
        for j in (3, 5): p = A([x * (1 + .8 * u[j]) + w[j] * np.cos(a + 1.5), -.12 + (h + .12) * u[j], z * (1 + .8 * u[j]) + w[j] * np.sin(a + 1.5) * .6]); o = A([np.cos(a + j), .5, np.sin(a + j)]); sweep('root', [p, p + o * .06, p + o * .12], [.030, .018, .001], [V0, V1, rgb(190, 120, 235)], n=5)
    for s, y0, y1, r, t, k in ((1, -.05, .86, .235, 2.6, 0.), (-1, -.05, .70, .250, 1.9, 2.2)): u = np.linspace(0, 1, 44); a = k + s * t * 6.283 * u; sweep('coil', np.c_[np.cos(a) * r * (1 + .25 * (1 - u) ** 3 - .15 * u), y0 + (y1 - y0) * u, np.sin(a) * r * (1 + .25 * (1 - u) ** 3 - .15 * u)], .040 * (1 - .75 * u ** 2), [V0 * .6 + V1 * (.35 + .15 * np.sin(i)) for i in range(44)], n=6)
    n = 9; g = np.linspace(-1, 1, n); xx, zz = np.meshgrid(g, g); y = .035 + .030 * np.sin(xx * 4 + zz * 2) + .026 * np.sin(zz * 5 - xx); y *= 1 - .6 * np.maximum(np.abs(xx), np.abs(zz)) ** 4; V = np.stack([xx * .26 + .04 * np.sin(zz * 3), y, zz * .20 + .03 * np.sin(xx * 4)], -1).reshape(-1, 3); i, j = np.meshgrid(np.arange(n - 1), np.arange(n - 1), indexing='ij'); i, j = i.ravel(), j.ravel(); F = np.r_[np.c_[i * n + j, i * n + n + j, i * n + j + 1], np.c_[i * n + j + 1, i * n + n + j, i * n + n + j + 1]]; e = np.maximum(np.abs(xx), np.abs(zz)).ravel(); C = np.where((e > .70)[:, None] & (e < .9)[:, None], rgb(236, 226, 196), np.where(((np.round(xx * 4) + np.round(zz * 4)) % 4 == 0).ravel()[:, None] & (e < .6)[:, None], rgb(150, 196, 240), rgb(52, 104, 196))); E.add('cloth', V, F, C, sway=.10); E.add('cloth', V - A([0, .006, 0]), F[:, ::-1], C * .6)
    E.write(E.OUT + 'avzuil.glb', {})
def write(path, m0, m1, piv):   # build_env.write + хоёр дахь будаг UV, UV2-т
    buf = bytearray(); views = []; acc = []; nodes = []; meshes = []; total = 0
    def ac(a, ct, ty, mm=False):
        while len(buf) % 4: buf.append(0)
        views.append(dict(buffer=0, byteOffset=len(buf), byteLength=a.nbytes)); buf.extend(a.tobytes()); q = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=ty)
        if mm: q['min'] = a.min(0).tolist(); q['max'] = a.max(0).tolist()
        acc.append(q); return len(acc) - 1
    for n in m0:
        o = 0; F = []; p = A(piv[n.replace('_n', '')], float)
        for x in m0[n]: F.append(x[3] + o); o += len(x[0])
        V, N, C = [np.concatenate([x[i] for x in m0[n]]).astype('<f4') for i in range(3)]; V1, D = [np.concatenate([x[i] for x in m1[n]]).astype('<f4') for i in (0, 2)]; assert np.allclose(V, V1), n; V = V - p.astype('<f4'); F = np.concatenate(F); total += len(F)
        # ижил цэгүүдийг нийлүүлж хөнгөлнө
        Q = np.round(np.c_[V * 2e4, N * 60, C * 255, D * 255]).astype(np.int32); _, i, inv = np.unique(Q, axis=0, return_index=True, return_inverse=True); V, N, C, D = V[i], N[i], C[i], D[i]; F = inv.ravel()[F]; F = F[(F[:, 0] != F[:, 1]) & (F[:, 1] != F[:, 2]) & (F[:, 0] != F[:, 2])]
        at = dict(POSITION=ac(V, 5126, 'VEC3', True), NORMAL=ac(N, 5126, 'VEC3'), COLOR_0=ac(C, 5126, 'VEC4'), TEXCOORD_0=ac(D[:, :2].copy(), 5126, 'VEC2'), TEXCOORD_1=ac(D[:, 2:].copy(), 5126, 'VEC2')); meshes.append(dict(name=n, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR'))])); nodes.append(dict(name=n, mesh=len(meshes) - 1, translation=[float(q) for q in p])); print(n, len(F), end='  ')
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=list(range(len(nodes))))], nodes=nodes, meshes=meshes, accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))]); js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf)); print('\nнийт', total)
if __name__ == '__main__':
    m0 = build(); P = PALS[1]; m1 = build()
    for k in list(PIV):
        if k.endswith('L'): PIV[k[:-1] + 'R'] = (-PIV[k][0],) + tuple(PIV[k][1:])
    PIV['crysZ'] = PIV['shinL']; PIV['crysY'] = PIV['shinR']; write(E.OUT + 'avarga.glb', m0, m1, PIV); things()
