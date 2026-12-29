#!/usr/bin/env python3
"""1-р бүлгийн урт газрын зураг -> game/env/forest.bin: явж болох талбайн хэлбэр (edge), газрын өндөр, өнгө, хадан давааны шат (terr), саад, гол горхи, ургамлын байрлал.
Байрлалыг field.gd-ийн const-уудаас уншина (хойд зүг нь хасах z). Талбайн хэлбэр зөвхөн энд: ZONES. Ойн хатсан байдал wilt(z), field.gd LIFE-ийнхтэй ижил.
python3 game/tools/build_map.py [зураг.png]  (numpy, scipy, pillow; 20 секунд орчим). Godot-д import хэрэггүй. Загварууд build_forest.py, build_shine.py"""
import numpy as np, struct, re, os, sys
from scipy.spatial import cKDTree
from scipy.interpolate import CubicSpline
OUT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))) + '/'; A = np.array
# ---------------------------------------------------------------- field.gd-ийн const-ууд
def consts(src):
    G = {'Vector2': lambda x, y: A([x, y], float), 'Rect2': lambda *a: A(a, float), 'Color': lambda *a: A(a), 'true': True, 'false': False}
    for m in re.finditer(r'^const (\w+)(?:: ?[\w\[\]]+)? :?= ', src, re.M):
        i = m.end(); d = 0; j = i
        while j < len(src) and not (src[j] in '\n#' and d == 0): d += (src[j] in '([{') - (src[j] in ')]}'); j += 1
        try: G[m.group(1)] = eval(src[i:j].strip(), {}, G)
        except Exception: pass
    return G
G = consts(open(OUT + 'field.gd').read()); globals().update({k: v for k, v in G.items() if k.isupper() or k == 'TRUE_'}); P = lambda L: A(L, float)
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((np.asarray(x, float) - a) / (b - a), 0, 1))
def wilt(z): n = -np.asarray(z, float); return .5 * ss(26, 110, n) + .45 * ss(105, 152, n) - .2 * ss(196, 204, n) + .25 * ss(248, 262, n) - .8 * ss(279, 296, n)
def curve(L, n=None): L = P(L); t = np.r_[0, np.cumsum(np.hypot(*np.diff(L, axis=0).T) ** .5)]; return CubicSpline(t, L)(np.linspace(0, t[-1], n or max(12, int(t[-1] * 16)))) if len(L) > 2 else L[0] + (L[1] - L[0]) * np.linspace(0, 1, n or 24)[:, None]
def far(p, L): return cKDTree(L).query(np.asarray(p, float))[0]
# ---------------------------------------------------------------- замууд
BX, BZ = BRIDGE
MAIN = [curve(L) for L in [
    [(.3, 4.2), (.9, -.7), (2.6, -5), (1.0, -9.5), (-2.2, -13), (BX, BZ + 1.9), (BX, BZ - 1.9), (-.4, -21.5), (1.2, -26.5), FORK[0]],
    TRAIL[0][TRUE_[0]], TRAIL[1][TRUE_[1]], TRAIL[2][TRUE_[2]],
    [TRAIL[2][0][-1], (-1.2, -67.6), (-.3, -71.6), (.2, -74.0)], [(-.3, -71.6), (3.0, -74.2), (4.7, -78.0), VINE, (4.2, -85.4), (3.0, -88.6), (.6, -92.0), (-4.4, -93.6), (WALL[0]['at'][0][1], -95.2)], [(-3.4, -93.4), (WALL[0]['at'][1][1], -95.3)],
    [(VISTA[0], VISTA[1] - .9), (-4.0, -110.0), (-3.2, -114.0), (-.4, -118.4), (1.4, -121.6), DOCK[0]],
    [DOCK[1], (1.0, -132.6), (-.6, -136.4), (-1.4, -140.2), (-.6, -144.4), (0, -148.4), STATUE[1], (.2, -154.4), (0, -160.0), (-.3, -165.4), BOSS_SPOT, (.2, -178.0), AMAN, (.3, -187.6), (-.9, -191.6), (SEER[0], SEER[1] + .6)],
    [(DOOR[0], DOOR[1] + .6), (DOOR[0], DOOR[1] - 1.6), (-1.4, -201.6), (.6, -206.4), (1.4, -214.0), (.8, -222.0), (.2, -230.0), (.8, -238.0), (.4, -246.0), GATE, (.6, -257.6), AVARGA_SPOT],
    [ROAD[0], (.6, -273.), ROAD[1], ROAD[2], ROAD[3], RIM], [RIM, (-.2, -300.), (.6, -310.5)]]]
STUB = [curve(t) for i, f in enumerate(TRAIL) for j, t in enumerate(f) if j != TRUE_[i]]
SIDE = STUB + [curve(L) for L in [
    [(.9, -.9), (-2.6, -3.6), (-7, -5.8), (-9.0, -8.6), (-9.2, -11.2)], [(2.6, -5), (6.8, -6.4), (10.4, -9.4), (11.2, -13), (10.4, -16.6), (9.2, -20.4), (6.2, -24.0), (1.6, -26.8)], [(11.1, -12.9), (12.8, -13.0), SEAL, SECRET],
    [(3.2, -88.2), *DETOUR, (1.4, -120.4)], [(-.4, -118.4), (-3.6, -118.6), (CHEST[0] + .6, CHEST[1] + 1.0)], [(3.0, -118.6), (SHOP[0] - 1.2, SHOP[1] - .2)], [(1.4, -121.6), (-1.4, -123.4), (RUIN[0], RUIN[1] + 2.6)], [(1.0, -132.6), (CUB[0] - .6, CUB[1] + .3)],
    [BOSS_SPOT, *VALLEY], [(BOSS_SPOT[0] - .9, BOSS_SPOT[1] - .9), (NET[0] + .9, NET[1] + .9)],
    [(.6, -206.4), (-3.4, -208.8), (OVOO5[0] + 1.6, OVOO5[1] + .6)], [(.8, -219.0), (4.6, -219.6), (SHAGAI[0] - 1.6, SHAGAI[1] + .6)], [(.4, -231.6), (-3.2, -232.6), JIL], [(.7, -240.4), (4.2, -241.4), (SWAMP[0] - 2.2, SWAMP[1] + .4)]]]
main, side = np.concatenate(MAIN), np.concatenate(SIDE); stream = curve([(-28, -18.8), (-17, -17.6), (-11, -16.4), (-6.5, -16.6), BRIDGE, (2, -16.2), (6, -15.4), (10.4, -16.6), (17, -18.6), (28, -17.6)], 900); river = curve(RIVER, 1200)
# ---------------------------------------------------------------- явж болох талбай: сөрөг нь дотор тал
def box(cx, cz, hx, hz, r): return lambda p: (lambda q: np.hypot(np.maximum(q[..., 0], 0), np.maximum(q[..., 1], 0)) + np.minimum(q.max(-1), 0) - r)(np.abs(p - A([cx, cz])) - A([hx, hz]) + r)
def cap(L, r): return lambda p: far(p, L) - r
def disc(c, r): return lambda p: np.hypot(p[..., 0] - c[0], p[..., 1] - c[1]) - r
LX, LZ, LW, LH = LAND
ZONES = [box(0, -10.4, 15.5, 17.8, 9.), disc(SECRET, SECRET_R), cap(curve([(12, -12.7), SEAL, SECRET]), .85), cap(curve([(0, -25), (1.2, -27.5), FORK[0]]), 1.7)]
ZONES += [disc(f, FORK_R) for f in FORK] + [cap(curve(t), 1.15) for f in TRAIL for t in f]
ZONES += [disc((-1.5, -64), 3.5), cap(curve([(-1.5, -64), (-1.2, -67.6), (-.3, -72)]), 1.5), disc((GER[0], GER[1] + 2.2), 5.6), disc((GER[0] + .3, GER[1]), 5.4), cap(curve([(4.4, -77), (5.0, -80), VINE, (4.4, -85.4), (3.2, -87.4)]), 1.15), disc((3.0, -87.4), 3.5),
    box(-4.6, -93.2, 7.4, 3.6, 2.4), cap(curve([(3.0, -88.5), *DETOUR]), 1.9), disc((12.2, -103.), 3.0),                              # давааны урд, голын эрэг
    box(-5.0, -100.65, 6.2, 5.55, 1.4), cap(curve([(-4.4, -105.6), (-4.2, -110), (-3.2, -114), (-.4, -118.6)]), 2.3), box(-.6, -120.6, 10.4, 4.9, 3.4), disc(SHOP, 2.6), box(0, -124.4, 7.0, 3.2, 1.),
    box(1.0, -132.0, 6.6, 2.9, 2.2), cap(curve([(0, -134), (-1.0, -137), (-1.4, -140.2)]), 1.5), disc((-1.4, -140.2), 3.6), cap(curve([(-1.4, -140.2), (-.6, -144.4), (0, -147.6)]), 1.5), disc((0, -147.6), 3.1),
    cap(np.c_[np.zeros(60), np.linspace(-149, -157, 60)], 2.35), disc((0, -160), 3.6), cap(curve([(0, -160), (-.3, -165), BOSS_SPOT]), 1.9), disc(BOSS_SPOT, 6.1), disc(NET, 1.9), cap(curve([BOSS_SPOT, *VALLEY]), 1.6), disc(GLEN, 4.3), cap(curve([BOSS_SPOT, (.2, -178.), AMAN, (.3, -187.6), SEER]), 1.75), disc(AMAN, 3.3), disc((SEER[0] + .4, SEER[1] + .8), 4.7), box(SEER[0] - .2, SEER[1] - 1.2, 4.0, 2.4, 1.0),
    cap(curve([(DOOR[0], DOOR[1] + 1), (DOOR[0], DOOR[1] - 1.6), (-1.4, -203)]), 1.35), box(LX + LW / 2, LZ + LH / 2, LW / 2, LH / 2, 9.),
    cap(curve([(.4, -248), GATE, (.6, -257.6), AVARGA_SPOT]), GORGE), disc(AVARGA_SPOT, DEEP), disc(RIM, RIM_R)] + [cap(a + (b - a) * np.linspace(0, 1, 60)[:, None], LANE_R) for a, b in zip(ROAD, ROAD[1:])]
def edge(p):
    p = np.asarray(p, float); e = np.min([z(p) for z in ZONES], 0); rv = far(p, river); e = np.where(np.abs(p[..., 1] + 110) < 32, np.maximum(e, RIVER_R + .12 - rv), e)
    gap = box(5.0, -101.6, 3.6, 7.0, 1.)(p); return np.maximum(e, np.where((gap < 0) & (far(p, dway) > 1.9), -gap, -99.))
dway = curve([(3.0, -88.5), *DETOUR])
# хадан давааны хоёр шат: урд нүүр нь шулуун (авирах газартай), бусад тал нь арзгар
wob = lambda x, z, k: .28 * np.sin(x * 1.7 + k) + .22 * np.sin(z * 2.3 + k * 2) + .14 * np.sin(x * 4.1 - z * 3.3 + k)
def terr(i, p):
    p = np.asarray(p, float); x, z = p[..., 0], p[..., 1]; w = WALL[i]; f = np.zeros_like(x)
    for _, a in w['at']: f = np.maximum(f, 1 - ss(.55, 1.5, np.abs(x - a)))
    south = z - (w['z'] + (wob(x, 0 * z, i * 3.) * 1.25 - .15) * (1 - f)); lo, hi, back = [(-11.6, 1.7, -108.), (-10.6, .9, -107.2)][i]; d = np.maximum.reduce([south, lo + .5 * wob(z, x, 1. + i) - x, x - hi - .5 * wob(z, x, 5. + i), back - z]); return d
# ---------------------------------------------------------------- газрын өндөр, тор
ST_, X0, Z0, NX = .5, -27., -314., 109; NZ = int((10 - Z0) * 2) + 21; gx, gz = np.meshgrid(X0 + ST_ * np.arange(NX), Z0 + ST_ * np.arange(NZ)); GP = np.stack([gx, gz], -1)
HILLS = [(4.8, -2.2, 1.25, 1.6, 2.1), (-12.5, -4.5, 1.3, 2.4, 2.2), (6.2, -12.8, .8, 1.6, 1.5), (12.5, -22.5, 1.3, 2.4, 2.2), (-9.5, -21.5, 1.2, 2.4, 2.2), (-5.5, -79.5, .6, 1.8, 1.8), (-8.0, -205.5, 1.1, 2.4, 2.0), (OVOO5[0], OVOO5[1], 1.15, 2.6, 2.4), (9.5, -210.5, 1.3, 2.6, 2.4), (-9.5, -221.5, 1.4, 2.6, 2.4), (10.5, -231.5, 1.2, 2.4, 2.2), (-9.5, -244.5, 1.3, 2.6, 2.4), (6.0, -248.8, .8, 1.8, 1.5)]
FLAT = [(*BOSS_SPOT, 4.6, 6.6), (*AVARGA_SPOT, 3., 7.), (*CHEST, 1.2, 3.2), (*DEER, 1.2, 2.6), (SEER[0], SEER[1] - .8, 3.6, 6.), (*GLEN, 2.7, 5.2), (*RIM, 1.5, 4.5), (*BOULDER, .8, 2.4), (*SECRET, 1.2, 3.), (*GER, 3., 5.5), (*SHOP, 1.8, 3.5), (*DOCK[0], .8, 2.), (*DOCK[1], .8, 2.), (*STATUE[1], 2.2, 4.), (*AMAN, 2., 4.), (*SHAGAI, 2., 4.), (*JIL, 3.2, 5.), (*SWAMP, 3.4, 5.4), (*GATE, 2.5, 4.5), (*NET, 1.4, 3.), (*CUB, .8, 2.)] + [(*f, 1.6, 3.6) for f in FORK]
H1, H2 = WALL[0]['top'], WALL[1]['top']
def ground(p):
    x, z = p[..., 0], p[..., 1]; h = .05 * np.sin(x * .9 + 1) * np.cos(z * .8) + .10 * np.sin(x * .31 + z * .23) + .02; e = edge(p)
    for a, b, k, sx, sz in HILLS: h = h + k * np.exp(-.5 * (((x - a) / sx) ** 2 + ((z - b) / sz) ** 2))
    for a, b, r0, r1 in FLAT: h = h * ss(r0, r1, np.hypot(x - a, z - b))
    s = far(p, stream); near = np.abs(z + 17) < 14; h = np.where(near, h * ss(.8, 2.8, s) + .02 - .42 * (1 - ss(.45, 1.35, s)), h); br = np.maximum(np.abs(x - BX) - .8, np.abs(z - BZ) - 2.6); h = np.where((br < 0) & (s > 1.2), np.minimum(h, .05), h)
    r = far(p, river); nr = np.abs(z + 110) < 34; h = np.where(nr, h * ss(RIVER_R + .2, RIVER_R + 3., r) + .02 - .75 * (1 - ss(RIVER_R - .9, RIVER_R + .55, r)), h)
    # давааны ар: хоёрдугаар шатны хойд ирмэгээс доошоо налуу бэл
    k = ss(-119.5, -106.6, z); ridge = (H2 - .03) * k * (1 - ss(2.0, 5.2, np.abs(x + 4.3) - .8 * ss(-106, -112, z) * 0)); h = np.where((z < -106.2) & (z > -121), np.maximum(h, ridge), h); inside = terr(1, p) < -.35; h = np.where(inside & (z > -107.2), np.where(z < -105.4, (H2 - .10) * ss(-105.4, -106.4, z), 0.), h); h = np.where((terr(0, p) < -.2) & ~inside & (z > -106.0), np.minimum(h, .3), h)
    # захаас цааш өгсөнө; хавцалд эгц, өндөр
    g = ss(-146, -152, z) * (1 - ss(-196, -201, z)) + .8 * ss(-250.5, -254, z) * (1 - ss(-261, -264, z)); up = 1.1 * ss(.4, 6.5, e) * (1 - g) + g * (2.5 * ss(.25, 2.2, e) + .9 * ss(2., 6.5, e)); flank = 2.7 * ss(.15, 1.7, e) * ss(-94.8, -97.5, z) * (1 - ss(-109, -115, z)) * np.where(np.abs(x + 5) < 14.5, 1 - ss(11.6, 14.5, np.abs(x + 5)), 0) * ss(-.1, .5, terr(0, p)); far_ = ss(-297., -303., z); wet = np.where(near, ss(1.1, 3.4, s), 1.) * np.where(nr, ss(RIVER_R + .3, RIVER_R + 3.4, r), 1.); return h + np.maximum(up, flank) * wet * (1 - far_) - 1.6 * ss(-299.5, -308., z)
print('map', NX, NZ); HH = ground(GP); EE = edge(GP)
def bil(M, p): u = (p[..., 0] - X0) / ST_; v = (p[..., 1] - Z0) / ST_; i = np.clip(u.astype(int), 0, NX - 2); j = np.clip(v.astype(int), 0, NZ - 2); u, v = np.clip(u - i, 0, 1), np.clip(v - j, 0, 1); return M[j, i], M[j, i + 1], M[j + 1, i], M[j + 1, i + 1], u, v
def hs(p): a, b, c, d, u, v = bil(HH, np.asarray(p, float)); return np.where(u + v < 1, a + u * (b - a) + v * (c - a), d + (1 - u) * (c - d) + (1 - v) * (b - d))   # field.gd base()-тэй ижил
def es(p): a, b, c, d, u, v = bil(EE, np.asarray(p, float)); return (a * (1 - u) + b * u) * (1 - v) + (c * (1 - u) + d * u) * v
# ---------------------------------------------------------------- ургамал, саад
rng = np.random.RandomState(12); inst = {}; solid = []; shade = []; glow = []
class Near:   # ойрын цэг хүртэлх зай, 2 м-ийн нүдээр
    def __init__(s): s.g = {}
    def add(s, x, z, r=0.): s.g.setdefault((int(x // 2), int(z // 2)), []).append((x, z, r))
    def d(s, x, z, m=2): i, j = int(x // 2), int(z // 2); return min([np.hypot(x - q[0], z - q[1]) - q[2] for a in range(i - m, i + m + 1) for b in range(j - m, j + m + 1) for q in s.g.get((a, b), ())] or [9.])
trees, hard = Near(), Near(); KIND = {'pine': .19, 'scots': .19, 'larchy': .17, 'larchg': .17, 'birch': .15, 'dead': .19, 'husk': .18}
def put(k, x, z, s, r=0., top=9., rot=None, y=None, sy=None):
    p = A([x, z], float); lv = 2 if terr(1, p) < 0 else 1 if terr(0, p) < 0 else 0; y0 = (float(hs(p)) if not lv or (lv == 2 and z < -107) else [0, H1, H2][lv]) if y is None else y; a = rng.uniform(0, 6.283) if rot is None else rot; inst.setdefault(k, []).append((x, y0 - .02, z, a, s, s * rng.uniform(.94, 1.08) if sy is None else sy))
    if r: solid.append((x, z, r * s, y0 + top * s if top < 9 else 99., float(lv))); hard.add(x, z, r * s)
    if k in KIND: trees.add(x, z); shade.append((x + .42 * s, z - .60 * s, 1.0 * s, .60 if k not in ('dead', 'husk') else .4))
    elif k in ('rock', 'bush', 'menhir', 'crag', 'stump'): shade.append((x + .08, z - .12, .62 * s, .5))
    if k == 'shroom': glow.append((x, z, 1.15 * s, .9))
    if k == 'menhir': glow.append((x, z + .25, 1.0, .55))
# сул байлгах газрууд: [x, z, радиус] мод, том юм үл ургана
CLEAR = [(.9, -.7, 2.3), (.3, 3.2, 2.0), (-9.2, -8.6, 1.6), (*DEER, 2.3), (LOG[0], LOG[1] + .8, 1.9), (3., -.3, 1.), (-2.2, -2.6, .9), (*MARK, 1.6), (*SEAT, 1.6), (NOOK[0] - .8, NOOK[1], 2.4), (.8, 6.5, .9), (-1.4, 6.5, .9), (*CHEST, 2.2), (*SHOP, 2.7), (*CUB, 1.6), (*DOCK[0], 1.6), (*DOCK[1], 1.6), (RUIN[0], RUIN[1] + 2.6, 1.6), (*OVOO5, 2.7), (*SHAGAI, 3.0), (*JIL, JIL_R + 1.1), (*SWAMP, 4.0), (*GATE, 3.0), (*GER, 4.4), (-4.2, -119.6, 2.)] + [(*p, 1.9) for p in MOB_SPOTS] + [(x, z, 2.6) for x, z in [(4.0, -208.5), (.6, -223.0), (3.6, -235.5), (-2.4, -245.5)]]
CL = P([c for c in CLEAR]); md, sd = cKDTree(main), cKDTree(side)
def free(x, z, m, s, gl, big=False):
    p = A([x, z]); return md.query(p)[0] > m and sd.query(p)[0] > s and (np.hypot(CL[:, 0] - x, CL[:, 1] - z) > CL[:, 2] + gl).all() and hard.d(x, z) > (.85 if big else .5)
def water(x, z, m): p = A([x, z]); return (abs(z + 17) < 12 and far(p, stream) < 1.12 + m) or (abs(z + 110) < 32 and far(p, river) < RIVER_R + m)
rocky = lambda x, z: (terr(0, A([x, z])) < .7) or (-108 < z < -94.5 and -14 < x < 6.4 and dw.query(A([x, z]))[0] > 2.3)   # хадан даваа, түүний хажуу бие: мод ургахгүй
dw = cKDTree(dway)
def forest(x, z):   # хаана ямар мод: урагшаа ногоон, хойшоо шарлаж, хатна
    w = float(wilt(z)); a = np.sin(x * .23 + 1.3) + np.sin(z * .19 + x * .11); W = dict(pine=1., scots=.35, larchy=.18, larchg=.25, birch=.45)
    if z > -26:
        if x > 3 and z > -15: W = dict(pine=.35, scots=.25, larchy=1.3, larchg=.5, birch=.25)
        if x < -3 and z > -14: W = dict(pine=.5, scots=.2, larchy=.15, larchg=.5, birch=1.4)
    else: W = dict(pine=.8, scots=.8, larchy=.3 + 1.2 * w, larchg=.3, birch=.45 * (1 - w))
    if z < -197: W = dict(pine=1., scots=1.4, larchy=.1, larchg=.1, birch=.0)
    if z < -279: W = dict(pine=.7, scots=.4, larchy=.1, larchg=.6, birch=.7)
    W['dead'] = .06 + 2.4 * w ** 2 + (6. if w > .9 else 0); W['husk'] = .02 + 3.2 * w ** 1.6
    k = list(W); q = A([W[i] for i in k]); q[:5] *= 1 + .4 * np.sin(a * 3 + np.arange(5)); return k[rng.choice(7, p=q / q.sum())]
# онцгой газрууд
put('ancient', *ANCIENT, 1., .95, rot=.4, sy=1.); shade.append((ANCIENT[0] + .3, ANCIENT[1] - .4, 3.0, .6)); put('deerstone', *DEER, 1., .42, 1.9, rot=0., sy=1.); shade.append((DEER[0] + .2, DEER[1] - .3, .8, .5)); put('ovoo', *OVOO, 1., .78, rot=0., sy=1.)
put('log', *LOG, 1., 0, rot=.22, sy=1.); [solid.append((LOG[0] + np.cos(.22) * t, LOG[1] - np.sin(.22) * t, .22, float(hs(LOG)) + .42, 0.)) for t in (-1.1, -.7, -.3, .1, .5, .9, 1.1)]; [hard.add(LOG[0] + t, LOG[1], .4) for t in (-1, 0, 1)]
for x, z, s in ((-.9, .42, 1.), (.4, .45, .8), (1.5, -.1, 1.1), (-1.5, .1, .9), (.2, -.5, 1.)): put('shroom', LOG[0] + x, LOG[1] + z, s)
for i in range(11):   # боссын чулуун хүрээ, урд, хойд, зүүн талд зай
    a = np.pi / 2 + (i + 1) / 12 * 2 * np.pi; x, z = BOSS_SPOT[0] + np.cos(a) * 5.0, BOSS_SPOT[1] + np.sin(a) * 4.9
    if md.query([x, z])[0] > 1.0 and sd.query([x, z])[0] > 1.0: put('menhir', x, z, rng.uniform(1.0, 1.35), .30, 1.4, rot=0.)
for x, z in ((-1.5, .2), (1.45, -.3)): put('menhir', DEER[0] + x, DEER[1] + z, .62, .26, 1.4, rot=0.)
for a in (.3, 1.2, 2.2, 2.9, 4.0, 5.3): put('shroom', ANCIENT[0] + np.cos(a) * 2.2, ANCIENT[1] + np.sin(a) * 2.0, rng.uniform(.8, 1.2))
for t in np.linspace(-1.15, 1.15, 5): put('step', 10.4 + rng.uniform(-.1, .1), -16.6 + t, rng.uniform(.9, 1.15), y=-.20, sy=1.)
for q in (MARK, SEAT): solid.append((q[0], q[1], .24, 99., 0.)); hard.add(*q, .3); shade.append((q[0] + .42, q[1] - .6, 1.0, .6))
for x, z in ((14.4, -11.35), (14.45, -14.1), (15.3, -11.2), (15.5, -14.45)): put('rock', x, z, 1.35, .42, .5)
for i in range(7): a = i / 7 * 6.283 + .5; p = SECRET + A([np.cos(a), np.sin(a)]) * (SECRET_R - .35); sd.query(p)[0] > .8 and put('shroom', *p, rng.uniform(.8, 1.2))
for x, z, s in ((-1.75, .1, 1.7), (1.8, -.05, 1.75), (-2.4, -.7, 1.5), (2.5, -.6, 1.6)): put('rock', BOULDER[0] + x, BOULDER[1] + z, s, .42, .46)   # хаалт чулууны хоёр хаяа
# хавцлын хад: ирмэг дагуу хоёр эгнээ, харанхуй чулуун шон. Урд талынх нь намхан: камерт саадгүй
def crags(z0, z1, n, lo=.75, hi=1.25):
    c = 0
    for it in range(n * 40):
        x, z = rng.uniform(-16, 20), rng.uniform(z1, z0); e = float(es(A([x, z])))
        if not .35 < e < 1.9 or np.hypot(x - GLEN[0], z - GLEN[1]) < 5.6 and z > GLEN[1] or trees.d(x, z) < .95 or water(x, z, .6): continue
        south = float(es(A([x, z - 1.2]))) < e - .5; s = rng.uniform(lo, hi) * (.55 if south else 1.); trees.add(x, z); inst.setdefault('crag', []).append((x, float(hs(A([x, z]))) - .25, z, rng.uniform(0, 6.283), s, s * rng.uniform(.9, 1.3))); c += 1
        if c >= n: break
    print('crag', c)
crags(-149, -192, 150); crags(-250, -263, 26); crags(-88, -119, 40, .6, .95)
# аварга мод (сахиулын нутаг): дотор нь цөөн, захаар нь
c = 0
for it in range(4000):
    x, z = rng.uniform(-19, 19), rng.uniform(-262, -200); e = float(es(A([x, z])))
    if (e < 0 and (e > -.4 or not free(x, z, 2.6, 2.2, .9))) or e > 3.6 or trees.d(x, z, 3) < (4.6 if e < 0 else 3.6): continue
    trees.add(x, z); put('avmod', x, z, rng.uniform(.85, 1.2), .92); shade.append((x + .3, z - .5, 2.6, .55)); c += 1
print('avmod', c)
n0 = 0
for it in range(16000):   # талбай доторх мод: ойн зах, наймаачны эрэг, сахиулын нутаг
    x = rng.uniform(-15.2, 15.2); z = [rng.uniform(-27.5, 7), rng.uniform(-125, -115), rng.uniform(-251, -201)][it % 5 // 2 if it % 5 < 4 else 0]; e = float(es(A([x, z])))
    if e > -.6 or trees.d(x, z) < (1.95 if z > -30 else 2.5) or not free(x, z, 1.3, 1.1, .25, True) or water(x, z, .8): continue
    k = forest(x, z); put(k, x, z, rng.uniform(.82, 1.18), KIND[k]); n0 += 1
for it in range(60000):   # тойрсон битүү ой. Урд захад намхан бут
    x, z = rng.uniform(-24, 24), rng.uniform(-299, 13); e = float(es(A([x, z])))
    if e < .45 or e > 7 or (z < -297.5 and abs(x + .6) < 9 + (z + 297.5) * -.4) or trees.d(x, z) < (1.35 if e < 2.2 else 1.8) + (.5 if float(hs(A([x, z]))) > 2. else 0) or water(x, z, .5) or rocky(x, z): continue
    if z > 5.5 and e < 6: trees.add(x, z); put('bush' if rng.rand() < .7 else 'rock', x, z, rng.uniform(1., 1.6)); continue
    if np.hypot(CL[:, 0] - x, CL[:, 1] - z).min() < .8: continue
    put(forest(x, z), x, z, rng.uniform(.95, 1.35))
for i in range(15):
    a = i / 15 * 6.283; q = SECRET_R + rng.uniform(.55, .85); p = SECRET + A([np.cos(a), np.sin(a)]) * q
    if sd.query(p)[0] > 1.2 and trees.d(*p) > .9: put('birch' if i % 3 else 'larchg', *p, rng.uniform(.8, 1.0), .16)
for a in np.linspace(.35, 5.93, 9): p = AVARGA_SPOT + A([np.sin(a), np.cos(a)]) * (DEEP - 1.15 + rng.uniform(-.3, .3)); md.query(p)[0] > 1.3 and put('dead' if rng.rand() < .7 else 'rock', *p, rng.uniform(.8, 1.05), .24)   # гүний захын ганц нэг мод
# чулуу, бут, хожуул, хар үндэс
def inside(k, n, r, top, sz, z0, z1, ok=lambda x, z: True, m=.95, s=.85, gl=.1):
    c = 0
    for it in range(n * 60):
        x, z = rng.uniform(-15, 15), rng.uniform(z1, z0); e = float(es(A([x, z])))
        if e > -.4 or not free(x, z, m, s, gl) or water(x, z, .4) or terr(0, A([x, z])) < .5 or np.hypot(x - 1.2, z) < 2.4 or not ok(x, z): continue
        put(k, x, z, rng.uniform(*sz), r, top); c += 1
        if c >= n: break
inside('rock', 34, .46, .46, (.7, 1.35), 6, -27); inside('bush', 44, .40, .5, (.8, 1.25), 6, -27); inside('rock', 9, .46, .46, (.7, 1.2), -110, -135); inside('bush', 6, .40, .5, (.8, 1.1), -110, -135); inside('rock', 26, .46, .46, (.8, 1.5), -201, -251); inside('bush', 16, .40, .5, (.8, 1.2), -201, -251); inside('stump', 10, .2, .42, (.8, 1.2), -201, -251); inside('stump', 3, .2, .42, (.8, 1.1), -110, -135)
inside('broot', 9, .16, .5, (.7, 1.1), -152, -190, m=.8, s=.7); inside('broot', 9, .16, .5, (.8, 1.2), -262, -276, m=1.2)
c = 0
while c < 95:   # хар үндэс: хавцлын хана, замын захаар
    x, z = rng.uniform(-9, 14), rng.uniform(-192, -147); e = float(es(A([x, z])))
    if not -.35 < e < .7 or md.query([x, z])[0] < .8 or hard.d(x, z) < .2: continue
    inst.setdefault('broot', []).append((x, float(hs(A([x, z]))) - .04, z, rng.uniform(0, 6.283), *([rng.uniform(.6, 1.35)] * 2))); c += 1
for i in range(26): t = rng.randint(180, 720); n_ = A([-(stream[t + 1] - stream[t])[1], (stream[t + 1] - stream[t])[0]]); n_ /= np.linalg.norm(n_); p = stream[t] + n_ * rng.choice([-1, 1]) * rng.uniform(.9, 1.25); (abs(p[0] - BX) > 1.4 and abs(p[0] - 10.4) > 1.2) and put('step', *p, rng.uniform(.5, 1.1))
for i in range(150):   # голын эрэг: чулуу, зэгс
    t = rng.randint(40, 1160); n_ = A([-(river[t + 1] - river[t])[1], (river[t + 1] - river[t])[0]]); n_ /= np.linalg.norm(n_); p = river[t] + n_ * rng.choice([-1, 1]) * (RIVER_R + rng.uniform(-.25, .35)); k = rng.rand()
    if min(np.hypot(*(p - q)) for q in (DOCK[0], DOCK[1], RUIN + A([0, 2.6]), RUIN - A([0, 2.6]))) > 1.3: put('step' if k < .4 else 'reed', *p, rng.uniform(.7, 1.3))
for i in range(60): a = rng.uniform(0, 6.283); p = SWAMP + A([np.cos(a), np.sin(a)]) * rng.uniform(2.9, 4.2); sd.query(p)[0] > .7 and put('reed', *p, rng.uniform(.8, 1.3))
TT = P([(q[0], q[2]) for k in KIND for q in inst.get(k, ())]); TT = TT[es(TT) < 1.2]; c = 0
while c < 150:   # мөөг: модны ёроол; сахиулын нутагт олон
    t = TT[rng.randint(len(TT))]; a = rng.uniform(0, 6.28); p = t + A([np.cos(a), np.sin(a)]) * rng.uniform(.38, .6); want = .12 + .5 * ss(-20, -60, p[1]) * (1 - ss(-146, -150, p[1])) + 1. * ss(-198, -203, p[1]) * (1 - ss(-258, -262, p[1]))
    if rng.rand() > want or md.query(p)[0] < .7 or sd.query(p)[0] < .6 or water(*p, .2): continue
    put('shroom', *p, rng.uniform(.7, 1.15)); c += 1
SL = P([s[:3] for s in solid]); stree = cKDTree(SL[:, :2])
def scatter(k, den, lo, hi, z0, z1, m=.62, ok=None, emax=3.2, x0=-19, x1=19):
    n = int(den * (x1 - x0) * (z0 - z1)); Q = np.c_[rng.uniform(x0, x1, n), rng.uniform(z1, z0, n)]; e = es(Q); g = (e < emax) & (md.query(Q)[0] > m) & (sd.query(Q)[0] > m * .85) & (np.where(np.abs(Q[:, 1] + 17) < 14, far(Q, stream), 9) > 1.12) & (np.where(np.abs(Q[:, 1] + 110) < 34, far(Q, river), 9) > RIVER_R + .15); t0, t1 = terr(0, Q), terr(1, Q); g &= (np.abs(t0) > .12) & ((np.abs(t1) > .12) | (Q[:, 1] < -106.5)); g &= ~((t0 > 0) & (t0 < .8) & (e > .3)); g &= hs(Q) < 2.2 + 3 * (Q[:, 1] > -125)
    d, i = stree.query(Q); g &= d > SL[i, 2] * .85
    if ok is not None: g &= ok(Q)
    for p in Q[g]: put(k, *p, rng.uniform(lo, hi))
patch = lambda f, th: (lambda Q: np.sin(Q[:, 0] * f + 1) + np.sin(Q[:, 1] * f * 1.2 + 2) + np.sin((Q[:, 0] + Q[:, 1]) * f * .7) > th)
awayfrom = lambda c, r: (lambda Q: np.hypot(Q[:, 0] - c[0], Q[:, 1] - c[1]) > r); both = lambda *f: (lambda Q: np.all([q(Q) for q in f], 0)); thin = lambda a: (lambda Q: rng.rand(len(Q)) < a(Q[:, 1]))
scatter('grass', 2.05, .8, 1.5, 10, -299, ok=both(thin(lambda z: 1 - .72 * ss(-140, -156, z) * (1 - ss(-279, -290, z)) + .35 * ss(-199, -204, z) * (1 - ss(-250, -258, z))), awayfrom(BOSS_SPOT, 4.4), awayfrom(AVARGA_SPOT, 3.6), awayfrom((SEER[0], SEER[1] - .3), 1.3), awayfrom(JIL, 2.2), awayfrom(SHAGAI, 1.6), awayfrom(GER, 2.6)))
scatter('grass', .9, .8, 1.4, -297, -309, x0=-12, x1=11, emax=99)
scatter('fern', .42, .75, 1.25, 10, -100, .9, both(patch(.55, .2), awayfrom(GER, 2.6))); scatter('fern', .5, .9, 1.5, -200, -251, .9, both(patch(.55, .0), awayfrom(JIL, 3.2), awayfrom(SHAGAI, 2.6)))
scatter('flower', .19, .9, 1.4, 10, -62, .7, patch(.8, .6)); scatter('flower', .16, .9, 1.4, -276, -299, .7, patch(.8, .4))
scatter('grass', 1.2, .6, 1.0, -10.5, -15.5, .45, awayfrom(SECRET, .8), x0=15.5, x1=20.5); scatter('flower', .8, .9, 1.4, -10.5, -15.5, .45, awayfrom(SECRET, .8), .2, 15.5, 20.5)
dead_ = lambda Q: wilt(Q[:, 1]) > .55   # ой сэргэхэд гарах цэцэг
scatter('spring', .55, .9, 1.7, -108, -299, .6, both(patch(.7, -.4), awayfrom(AVARGA_SPOT, 2.6)), 1.0); scatter('spring', 1.0, .9, 1.7, -262, -299, .58, None, 1.0); scatter('spring', .9, .9, 1.6, -297, -309, x0=-12, x1=11, emax=99)
inst['leaf'] = list(inst['dead'])
# холын мод: зөвхөн давааны оройгоос харахад (VISTA)
for it in range(5200):
    x, z = rng.uniform(-75, 75), rng.uniform(-215, 25); e = float(es(A([np.clip(x, -26, 26), z]))) + max(0, abs(x) - 26)
    if e > 6.4 and trees.d(x, z) > 1.7 and not water(x, z, 1.): trees.add(x, z); inst.setdefault('cone', []).append((x, 1.0 + .5 * np.sin(x * .2) * np.cos(z * .17), z, rng.uniform(0, 6.28), rng.uniform(.95, 1.5), rng.uniform(.9, 1.6)))
# ---------------------------------------------------------------- газрын өнгө: r зам, g сүүдэр, b усны ёроол, a мөөгний гэрэл
COL = np.zeros((NZ, NX, 4)); dm, dd = md.query(GP)[0], sd.query(GP)[0]; COL[..., 0] = np.maximum(1 - ss(.30, .85, dm), .92 * (1 - ss(.22, .70, dd)))
for (x, z), r0, r1, k in [(BOSS_SPOT, 2.6, 5.0, .85), (AVARGA_SPOT, 2.8, 5.6, .85), ((SEER[0] + 1.9, SEER[1] - .3), .5, 1.7, .55), (GLEN, .6, 2.6, .6), (RIM, 1.2, 4.2, .45), (GER, 1.9, 3.4, .75), (SHOP, .8, 2.2, .7), (JIL, 1.2, 3.4, .7), (SHAGAI, .8, 2.2, .7), (AMAN, 1., 2.8, .7), (GATE, 1., 2.8, .75), (STATUE[1], 1., 2.6, .7), ((3.0, -87.4), .8, 2.8, .45), ((-1.5, -64.), .8, 2.8, .45), ((-1.4, -140.2), .8, 2.8, .45), ((0, -160.), .8, 2.8, .55), ((12.2, -103.), .8, 2.6, .5)]: COL[..., 0] = np.maximum(COL[..., 0], k * (1 - ss(r0, r1, np.hypot(gx - x, gz - z))))
COL[..., 2] = np.maximum(np.where(np.abs(gz + 17) < 14, 1 - ss(.75, 1.25, far(GP, stream)), 0), np.where(np.abs(gz + 110) < 34, 1 - ss(RIVER_R - .3, RIVER_R + .5, far(GP, river)), 0)); COL[..., 2] = np.maximum(COL[..., 2], .9 * (1 - ss(1.6, 2.9, np.hypot(gx - SWAMP[0], gz - SWAMP[1]))))
for L_, ch in ((shade, 1), (glow, 3)):
    for x, z, q, k in L_:
        i0, i1 = int((x - q * 1.1 - X0) / ST_), int((x + q * 1.1 - X0) / ST_) + 2; j0, j1 = int((z - q * 1.1 - Z0) / ST_), int((z + q * 1.1 - Z0) / ST_) + 2; s = np.s_[max(j0, 0):max(j1, 0), max(i0, 0):max(i1, 0)]; COL[s][..., ch] = np.maximum(COL[s][..., ch], k * (1 - ss(.30, 1.05, np.hypot(gx[s] - x, gz[s] - z) / q)))
COL[..., 1] = np.maximum(COL[..., 1], .35 * ss(.2, 2.5, EE) * (1 - ss(-297., -301., gz))); COL = (np.clip(COL, 0, 1) * 255).round().astype('u1')
# ---------------------------------------------------------------- бичих. Толгой: торны хэмжээ; тоонууд i2 (см, мм): файл бага
CELL = 4.; CX = 14; Z1 = -316.; CZ = int(np.ceil((16 - Z1) / CELL)); buf = bytearray(struct.pack('<ii3fif', NX, NZ, X0, Z0, ST_, CZ, Z1)); buf += (HH * 1000).round().astype('<i2').tobytes() + COL.tobytes() + (np.clip(EE, -30, 30) * 1000).round().astype('<i2').tobytes()
tx, tz = np.meshgrid(np.arange(-14, 4.01, .25), np.arange(-110, -93.99, .25)); TP = np.stack([tx, tz], -1); buf += struct.pack('<ii3f', tx.shape[1], tx.shape[0], -14., -110., .25)
for i in (0, 1): buf += (np.clip(terr(i, TP), -30, 30) * 1000).round().astype('<i2').tobytes()
buf += struct.pack('<i', len(solid)) + A(solid, dtype='<f4').tobytes()
for L_, w in ((stream[::9], 1.12), (river[::12], RIVER_R + .22)): buf += struct.pack('<if', len(L_), w) + L_.astype('<f4').tobytes()
buf += struct.pack('<i', len(inst))
for k, L in inst.items():
    L = A(L); ci = np.clip(((L[:, 0] + 28) / CELL).astype(int), 0, CX - 1) + CX * np.clip(((L[:, 2] - Z1) / CELL).astype(int), 0, CZ - 1); o = np.argsort(ci, kind='stable'); L = L[o]; off = np.searchsorted(ci[o], np.arange(CX * CZ + 1)); a = L[:, 3] % (2 * np.pi); q = np.c_[L[:, 0] * 400, L[:, 1] * 1000, L[:, 2] * 100, a / (2 * np.pi) * 32000, L[:, 4] * 1000, L[:, 5] * 1000].round().astype('<i2'); n = k.encode(); buf += struct.pack('<i', len(n)) + n + struct.pack('<i', len(L)) + off.astype('<i4').tobytes() + q.tobytes(); print(k, len(L), end='; ')
open(OUT + 'env/forest.bin', 'wb').write(buf); print('\ninner', n0, 'solids', len(solid), 'KB', len(buf) // 1024, 'h', HH.min().round(2), HH.max().round(2))
# ---------------------------------------------------------------- хадан давааны хана, дээд тал -> env/davaa.glb (davaa0, davaa1 хана; top0, top1 дээд тал: COLOR.r шороо)
sys.path.insert(0, OUT + 'tools'); import build_env as E; E.M.clear()
def cliff(i):
    c = A([-5., -101.6]) if i == 0 else A([-4.9, -103.9]); low, top = [(0., H1), (H1, H2)][i]; r = np.random.RandomState(30 + i); L = []
    for a in np.linspace(0, 2 * np.pi, 900, endpoint=False):   # захын шугам
        d = A([np.cos(a), np.sin(a)]); q = np.linspace(.5, 12, 460); t = terr(i, c + d * q[:, None]); k = int(np.argmax(t > 0)); L.append(c + d * (q[k - 1] + (q[k] - q[k - 1]) * (-t[k - 1]) / (t[k] - t[k - 1])))
    L = A(L); s = np.r_[0, np.cumsum(np.hypot(*np.diff(np.r_[L, L[:1]], axis=0).T))]; n = int(s[-1] / .20); u = np.linspace(0, s[-1], n, endpoint=False); P2 = np.c_[np.interp(u, s, np.r_[L[:, 0], L[0, 0]]), np.interp(u, s, np.r_[L[:, 1], L[0, 1]])]; T = np.roll(P2, -1, 0) - np.roll(P2, 1, 0); T /= np.linalg.norm(T, axis=1, keepdims=True); N2 = np.c_[T[:, 1], -T[:, 0]]; N2 *= np.sign((N2 * (P2 - c)).sum(1))[:, None]
    calm = np.zeros(n)
    for _, x in WALL[i]['at']: calm = np.maximum(calm, (1 - ss(.45, .95, np.abs(P2[:, 0] - x))) * (np.abs(P2[:, 1] - WALL[i]['z']) < .5))
    rows = 11; Y = np.linspace(0, 1, rows + 1); V = np.zeros((rows + 1, n, 3)); C = np.zeros((rows + 1, n, 3)); bw = .62; cols = int(s[-1] / bw) + 1
    for j, y in enumerate(Y):   # чулуун блокууд: мөр бүр өөр шилжилттэй, блок бүр өөр гүнтэй
        lay = min(int(y * 4.2 + 1e-6), 4); off = r.uniform(0, 1) if 0 else [0., .45, .2, .7, .35][lay]; b = ((u / bw + off).astype(int) + lay * 97); dep = np.random.RandomState(7 + i).uniform(0, 1, 3000)[b % 3000]; tone = np.random.RandomState(17 + i).uniform(.80, 1.14, 3000)[b % 3000]; f = (u / bw + off) % 1; crack = 1 - .55 * (np.minimum(f, 1 - f) < .10)
        out = (.05 + .34 * dep * (1 - .25 * y)) * crack + .30 * (1 - y) ** 2 - .10 * (y == 1) + r.uniform(-.03, .03, n); out = out * (1 - calm) + .06 * calm * (1 - y); p = P2 + N2 * out[:, None]; g = hs(p) - .25 if i == 0 else np.full(n, low - .08); V[j] = np.c_[p[:, 0], g + (top - g) * y + (r.uniform(-.05, .05, n) if 0 < j < rows else 0), p[:, 1]]
        moss = np.clip((y - .80) / .2, 0, 1)[None] if 0 else max(0., (y - .82) / .18); C[j] = (A([.56, .53, .50]) * (tone * (.70 + .30 * y) * (.62 + .38 * (crack > .9)))[:, None]) * (1 - .6 * moss) + A([.34, .40, .20]) * .6 * moss
    a, b = np.meshgrid(np.arange(rows), np.arange(n), indexing='ij'); a, b = a.ravel(), b.ravel(); q = (b + 1) % n; F = np.r_[np.c_[a * n + b, a * n + n + b, a * n + q], np.c_[a * n + q, a * n + n + b, a * n + n + q]]; V = V.reshape(-1, 3); C = C.reshape(-1, 3); nn = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); d = (nn * np.r_[np.c_[N2[b][:, 0], 0 * b, N2[b][:, 1]], np.c_[N2[b][:, 0], 0 * b, N2[b][:, 1]]]).sum(1) < 0; F = np.where(d[:, None], F[:, ::-1], F); nn = np.where(d[:, None], -nn, nn); nn /= np.linalg.norm(nn, axis=1, keepdims=True) + 1e-9
    E.add('davaa%d' % i, V[F].reshape(-1, 3), np.arange(len(F) * 3).reshape(-1, 3), np.repeat(C[F].mean(1), 3, 0), N=np.repeat(nn, 3, 0))
    # дээд тал: цагирагууд
    ring = [0., .3, .55, .75, .88, .96, 1.]; R = [c + (P2 + N2 * .0 - c) * q for q in ring]; V = np.concatenate([np.c_[p[:, 0], np.full(n, top), p[:, 1]] for p in R]); way = far(V[:, [0, 2]], curve([(-8., -96.), (-6.6, -98.4), (-6.9, -100.4), (-2.6, -100.4)] if i == 0 else [(-6.9, -100.8), (-5.6, -103.2), (-4.3, -106.8)])); r_ = np.maximum(.85 * (1 - ss(.3, .9, way)), np.repeat([0, 0, 0, 0, .15, .5, .8], n)); 
    if i == 0: r_ = np.maximum(r_, .8 * (1 - ss(.6, 1.5, np.hypot(V[:, 0] - CAMP[0], V[:, 2] - CAMP[1]))))
    F = np.concatenate([np.r_[np.c_[k * n + np.arange(n), k * n + n + np.arange(n), k * n + (np.arange(n) + 1) % n], np.c_[k * n + (np.arange(n) + 1) % n, k * n + n + np.arange(n), k * n + n + (np.arange(n) + 1) % n]] for k in range(len(ring) - 1)]); f = np.cross(V[F[:, 1]] - V[F[:, 0]], V[F[:, 2]] - V[F[:, 0]]); F = np.where(f[:, 1:2] < 0, F[:, ::-1], F); E.add('top%d' % i, V, F, np.c_[r_, 0 * r_, 0 * r_], N=np.tile([0, 1., 0], (len(V), 1)))
    # ирмэгийн чулуу, хормойн нуранги
    for k in range(34 if i == 0 else 26):
        b = r.randint(n); foot = k % 2 == 0; 
        if calm[b] > .02 or (foot and P2[b, 1] < -106 and i) or (not foot and i and P2[b, 1] < -106.4 and abs(P2[b, 0] + 4.3) < 3): continue
        W, G_ = E.ico(1); z = r.uniform(.16, .42) if foot else r.uniform(.12, .26); p = P2[b] + N2[b] * (r.uniform(.15, .5) if foot else -.10); y = (float(hs(p)) if i == 0 else low) if foot else top; Q = W * r.uniform(.8, 1.2, (len(W), 1)) * z * A([1.15, .75, 1.]) + A([p[0], y + z * .15, p[1]]); f = np.cross(Q[G_[:, 1]] - Q[G_[:, 0]], Q[G_[:, 2]] - Q[G_[:, 0]]); f /= np.linalg.norm(f, axis=1, keepdims=True); k_ = np.where(f[:, 1:2] > .75, A([.36, .42, .22]), A([.55, .52, .49]) * r.uniform(.8, 1.12, (len(G_), 1))); E.add('davaa%d' % i, Q[G_].reshape(-1, 3), np.arange(len(G_) * 3).reshape(-1, 3), np.repeat(k_, 3, 0), N=np.repeat(f, 3, 0), ctr=(p[0], y, p[1]))
cliff(0); cliff(1); E.write(OUT + 'env/davaa.glb')
if len(sys.argv) > 1:   # дээрээс харсан бүдүүвч: хойд зүг зүүн тийш, эгнээгээр
    from PIL import Image, ImageDraw
    k = 9; im = Image.new('RGB', (54 * k, NZ // 2 * k)); g = np.kron(COL, np.ones((5, 5, 1), 'u1')); w = np.kron(wilt(gz), np.ones((5, 5)))[..., None]; e = np.kron(EE, np.ones((5, 5)))[..., None]; b = A([70, 120, 45]) * (1 - w) + A([110, 95, 70]) * w; c = b + g[..., :1] * A([.3, .2, .1]) - g[..., 1:2] * .15 + g[..., 2:3] * A([-.2, .1, .6]) + g[..., 3:4] * A([0, .3, .4]); c = np.where(e > 0, c * .55, c); im = Image.fromarray(np.uint8(np.clip(c, 0, 255))).resize(im.size); d = ImageDraw.Draw(im); f = lambda p: ((p[0] - X0) * k, (p[1] - Z0) * k)
    for n, cl, r in [('pine', (14, 74, 50), .8), ('scots', (20, 90, 70), .8), ('larchy', (230, 180, 40), .8), ('larchg', (170, 200, 50), .8), ('birch', (120, 200, 80), .7), ('husk', (150, 100, 60), .7), ('dead', (120, 90, 110), .6), ('avmod', (90, 60, 40), 1.1), ('ancient', (100, 170, 50), 2.6), ('crag', (60, 60, 75), .6), ('rock', (150, 150, 150), .4), ('bush', (60, 140, 40), .4), ('menhir', (90, 130, 210), .35), ('shroom', (100, 250, 240), .2), ('broot', (20, 10, 25), .4), ('ovoo', (60, 120, 230), .7)]:
        for q in inst.get(n, []): x, y = f((q[0], q[2])); d.ellipse([x - r * k, y - r * k, x + r * k, y + r * k], fill=cl, outline=(0, 0, 0))
    for p in MOB_SPOTS: x, y = f(p); d.ellipse([x - 6, y - 6, x + 6, y + 6], fill=(220, 40, 40))
    for n in ('GER', 'SHOP', 'CHEST', 'CUB', 'BOSS_SPOT', 'NET', 'GLEN', 'AMAN', 'SEER', 'DOOR', 'OVOO5', 'SHAGAI', 'JIL', 'SWAMP', 'GATE', 'AVARGA_SPOT', 'BOULDER', 'RIM', 'VISTA', 'CAMP', 'VINE', 'MARK', 'SEAT', 'SEAL'): d.text(f(G[n]), n, fill=(255, 255, 0))
    H_ = im.height // 4 + 1; o = Image.new('RGB', (im.width * 4 + 30, H_)); [o.paste(im.crop((0, i * H_, im.width, min((i + 1) * H_, im.height))), ((3 - i) * (im.width + 10), 0)) for i in range(4)]; o.save(sys.argv[1])
