#!/usr/bin/env python3
"""3D Жангар: загвар (game/d3/jangar.glb), будаг (game/d3/atlas.png) хоёрыг кодоор үүсгэнэ.
Өндөр 1.0 (хөлөөс оройн үс хүртэл), +z урагш, +x түүний зүүн тал. Хэмжээ, хээг art/jangar_parts-аас авсан.
Ясны нэр, дараалал нь бөхийн body.gd-тэй ижил 16 яс, дээр нь хормой, гэзэг, тууз, бүсний яс нэмсэн.
python3 game/tools/build3d.py   (numpy, scipy, pillow, scikit-image)"""
import numpy as np, json, struct, os
from PIL import Image, ImageDraw
from scipy import ndimage as nd
from skimage import measure
R = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ART = lambda n: Image.open(f'{R}/game/d2/parts/{n}.png')
OUT = R + '/game/d3/'; os.makedirs(OUT, exist_ok=True)
A = np.array
BLUE, DBLUE, GOLD, RED, DRED, BROWN, DBROWN, NAVY = [A(c) / 255 for c in [(43, 74, 172), (24, 32, 78), (243, 178, 44), (214, 48, 34), (160, 26, 24), (104, 66, 48), (66, 40, 32), (58, 62, 104)]]
SKIN, SKIN2, CREAM, STEEL = [A(c) / 255 for c in [(255, 184, 122), (214, 124, 78), (228, 210, 190), (205, 214, 226)]]
H0, H1, H2, H3 = [A(c) / 255 for c in [(28, 18, 19), (54, 35, 31), (112, 72, 51), (150, 98, 62)]]

# ---------- яс
BN = 'pelvis belly chest head uarmL farmL handL thighL shinL footL uarmR farmR handR thighR shinR footR'.split()
J = dict(pelvis=(0, .43, 0), belly=(0, .47, 0), chest=(0, .55, 0), head=(0, .715, -.005),
 uarmL=(.108, .662, -.004), farmL=(.152, .515, -.002), handL=(.170, .405, .014), thighL=(.062, .40, 0), shinL=(.078, .235, .006), footL=(.086, .055, -.008))
PAR = dict(pelvis=None, belly='pelvis', chest='belly', head='chest', uarmL='chest', farmL='uarmL', handL='farmL', thighL='pelvis', shinL='thighL', footL='shinL')
for k in list(J):
    if k.endswith('L'): J[k[:-1] + 'R'] = (-J[k][0],) + tuple(J[k][1:]); p = PAR[k]; PAR[k[:-1] + 'R'] = p[:-1] + 'R' if p.endswith('L') else p
TIE = A((0, .972, -.082))
EXTRA = [('skF', 'pelvis', (0, .45, .07)), ('skB', 'pelvis', (0, .45, -.07)), ('skL', 'pelvis', (.09, .45, 0)), ('skR', 'pelvis', (-.09, .45, 0)),
 ('tail1', 'head', tuple(TIE)), ('tail2', 'tail1', (0, .955, -.165)), ('tail3', 'tail2', (0, .875, -.205)),
 ('rib1', 'head', tuple(TIE + A((0, -.004, -.012)))), ('rib2', 'rib1', (0, .925, -.17)), ('sash1', 'pelvis', (-.045, .445, .085)), ('sash2', 'sash1', (-.05, .37, .1)), ('scab', 'pelvis', (.095, .458, .052))]
for n, p, x in EXTRA: BN.append(n); J[n] = x; PAR[n] = p
BI = {n: i for i, n in enumerate(BN)}
J = {k: A(v, float) for k, v in J.items()}

# ---------- будгийн зураг
S = 1024; atlas = Image.new('RGB', (S, S), (255, 255, 255)); RECT = {}
def put(n, im, x, y):  # ирмэгийг 2 пиксел сунгаж, хөрш өнгө нэвтрэхээс сэргийлнэ
    e = np.pad(np.asarray(im.convert('RGB')), ((2, 2), (2, 2), (0, 0)), 'edge'); atlas.paste(Image.fromarray(e), (x - 2, y - 2)); atlas.paste(im, (x, y)); RECT[n] = (x, y, im.width, im.height)
def filled(im, er=6):  # гадна талыг ойрын өнгөөр дүүргэнэ
    a = np.asarray(im); i = nd.distance_transform_edt(~nd.binary_erosion(a[..., 3] > 250, iterations=er, border_value=0), return_distances=False, return_indices=True)
    return Image.fromarray(a[i[0], i[1], :3])
def trim(im, cx):  # мөрний алтан хөвөөг авна (ханцуй дээр нь суудаг)
    a = np.asarray(im).copy(); y, x = np.mgrid[:a.shape[0], :a.shape[1]]; m = (np.abs(x - cx) > 88) & (y > 50) & (y < 215); a[m, 3] = 0
    if cx > 130: a[(x - cx > 78) & (y > 40) & (y < 215)] = [38, 66, 158, 255]
    return Image.fromarray(a)
def face_tex():
    a = np.asarray(ART('f_head')).astype(float)[..., :3]; h, w = a.shape[:2]; y, x = np.mgrid[:h, :w]
    base = np.zeros((h, w, 3)) + SKIN * 255
    m = np.zeros((h, w)); I = Image.new('L', (w, h)); d = ImageDraw.Draw(I)
    d.polygon([(90, 143), (108, 131), (126, 141), (150, 152), (152, 166), (138, 180), (112, 180), (92, 164)], fill=255)
    d.polygon([(222, 143), (204, 131), (186, 141), (162, 152), (160, 166), (174, 180), (200, 180), (221, 164)], fill=255)
    d.polygon([(143, 188), (170, 188), (170, 206), (143, 206)], fill=255); d.polygon([(125, 206), (187, 206), (180, 231), (132, 231)], fill=255)
    d.polygon([(98, 178), (112, 178), (112, 192), (98, 192)], fill=255); d.polygon([(200, 178), (214, 178), (214, 192), (200, 192)], fill=255)
    m = nd.gaussian_filter(np.asarray(I) / 255., 1.6)[..., None]
    lum = a.mean(2); hair = (lum < 60) & (y < 136) & (np.abs(x - 156) < 32); m = m * (1 - nd.binary_dilation(hair, iterations=2))[..., None]
    # эх зургийн арьсны өнгийг суурьтай тааруулах
    ref = np.median(a[180:200, 180:200].reshape(-1, 3), 0); a = np.clip(a * (SKIN * 255 / ref), 0, 255)
    return Image.fromarray((base * (1 - m) + a * m).astype('uint8')).crop((76, 120, 236, 240)).resize((480, 360), 3)
FBOX = (76, 120, 236, 240)
put('face', face_tex(), 0, 0)
tf = Image.new('RGBA', ART('f_torso').size); tf.alpha_composite(ART('f_collar')); tf.alpha_composite(ART('f_torso')); put('tf', filled(trim(tf, 134)), 484, 0); put('tb', filled(trim(ART('b_torso'), 120)), 756, 0)
sk = ART('f_skf').convert('RGB'); put('skirt', sk.transform((300, 330), Image.QUAD, (39, 6, 5, 219, 211, 219, 175, 6), 3), 0, 364)
put('medal', filled(ART('f_fur')).crop((241, 59, 324, 142)).resize((128, 128), 3), 304, 364)
def meander():
    w, h, n = 1016, 44, 12; im = Image.new('RGB', (w * 2, h * 2), tuple((BLUE * 255).astype(int))); d = ImageDraw.Draw(im); g = tuple((GOLD * 255).astype(int)); s = w * 2 / n
    for i in range(n):
        x = i * s; P = [(0, .82), (.36, .82), (.36, .42), (.2, .42), (.2, .62)]; Q = [(.36, .82), (.62, .82), (.62, .18), (.0, .18)]
        for L in (P, [(.62, .18), (1, .18)], [(.62, .82), (.62, .18)], [(.8, .18), (.8, .6)], [(.8, .82), (1, .82)]):
            d.line([(x + a * s, b * h * 2) for a, b in L], fill=g, width=13, joint='curve')
    return im.resize((w, h), 3)
put('mea', meander(), 4, 740)
put('white', Image.new('RGB', (32, 32), (255, 255, 255)), 990, 990)
def uvr(n, u, v): x, y, w, h = RECT[n]; return np.stack([(x + 1 + np.clip(u, 0, 1) * (w - 2)) / S, (y + 1 + np.clip(v, 0, 1) * (h - 2)) / S], -1)
WHITE = A([1006 / S, 1006 / S])

# ---------- торны хэрэгсэл
M = {}
class Part:
    def __init__(s, V, F, C, W, UV=None, flat=1.0): s.V, s.F, s.C, s.W, s.UV, s.k = V, F, C, W, UV, flat
def add(V, F, col, bone, mesh='body', uv=None, shade=1.0, out=None, two=False):
    """col: (3,) эсвэл (n,3); bone: нэр эсвэл [(нэр, жин(n))]; shade: 1 бүтэн сүүдэр, 0 сүүдэргүй"""
    V = np.asarray(V, float); F = np.asarray(F, int); n = len(V)
    a, b, c = V[F[:, 0]], V[F[:, 1]], V[F[:, 2]]; fn = np.cross(b - a, c - a); ok = np.linalg.norm(fn, axis=1) > 1e-12; F, fn, a, b, c = F[ok], fn[ok], a[ok], b[ok], c[ok]
    if out is None: flip = (fn * (a + b + c) / 3).sum() < 0            # битүү биет: эзлэхүүний тэмдэг
    else: flip = (fn * ((a + b + c) / 3 - A(out))).sum() < 0
    if flip: F = F[:, ::-1]; fn = -fn
    q = np.unique((V * 2e4).round().astype(int), axis=0, return_inverse=True)[1].ravel(); N = np.zeros((q.max() + 1, 3))
    for i in range(3): np.add.at(N, q[F[:, i]], fn)
    N = N[q]; N /= np.linalg.norm(N, axis=1, keepdims=True) + 1e-12
    C = np.zeros((n, 4)); C[:, :3] = col; C[:, 3] = shade
    B = np.zeros((n, 4), int); W = np.zeros((n, 4))
    for i, (bn, w) in enumerate([(bone, 1.0)] if isinstance(bone, str) else bone): B[:, i] = BI[bn]; W[:, i] = w
    W /= W.sum(1, keepdims=True); U = np.zeros((n, 2)) + WHITE if uv is None else uv
    M.setdefault(mesh, []).append((V, N, C, U, B, W, F))
def grid(m, n, wrap=True):
    F = []; k = n if wrap else n - 1
    i, j = np.meshgrid(np.arange(m - 1), np.arange(k), indexing='ij'); i, j = i.ravel(), j.ravel(); j2 = (j + 1) % n
    return np.r_[np.c_[i * n + j, i * n + j2, i * n + n + j], np.c_[i * n + j2, i * n + n + j2, i * n + n + j]]
def smooth(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def curve(xs, ys): # гөлгөр муруй
    from scipy.interpolate import PchipInterpolator; return PchipInterpolator(xs, ys, extrapolate=True)
def loft(P, X, Z, rx, rzf, rzb, n=24, e=2.0, cap=True):
    """P: төвүүд (m,3), X, Z: тэнхлэгүүд; rx, урд/хойд радиус; e: дөрвөлжин чанар. -> V, F, өнцөг, мөр"""
    m = len(P); t = np.arange(n) / n * 2 * np.pi; c, s = np.cos(t), np.sin(t); e = np.broadcast_to(e, (m,))
    V = np.zeros((m, n, 3))
    for i in range(m):
        cx = np.sign(c) * np.abs(c) ** (2 / e[i]); cz = np.sign(s) * np.abs(s) ** (2 / e[i])
        V[i] = P[i] + cx[:, None] * rx[i] * X[i] + (cz * np.where(cz > 0, rzf[i], rzb[i]))[:, None] * Z[i]
    V = V.reshape(-1, 3); F = grid(m, n); T = np.tile(t, m); K = np.repeat(np.arange(m) / (m - 1), n)
    if cap:
        for r in (0, m - 1): o = len(V); V = np.r_[V, [P[r]]]; T = np.r_[T, 0]; K = np.r_[K, r / (m - 1)]; q = r * n + np.arange(n); F = np.r_[F, np.c_[q, r * n + (np.arange(n) + 1) % n, np.full(n, o)]] if r else np.r_[F, np.c_[r * n + (np.arange(n) + 1) % n, q, np.full(n, o)]]
    return V, F, T, K
def tube(a, b, r0, r1, n=20, m=6, prof=None, ref=(0, 0, 1), oval=1.0, cap=True):
    a, b = A(a, float), A(b, float); y = (b - a) / np.linalg.norm(b - a); x = np.cross(y, A(ref, float)); x /= np.linalg.norm(x); z = np.cross(x, y); k = np.linspace(0, 1, m)
    r = r0 + (r1 - r0) * k if prof is None else prof(k)
    return loft(a + np.outer(k, b - a), np.tile(x, (m, 1)), np.tile(z, (m, 1)), r, r * oval, r * oval, n, cap=cap)
def ring(c, ax, r, th, h, n=28, oval=1.0, ref=(0, 0, 1)):  # алтан хүрээ
    k = 7; t = np.linspace(0, np.pi, k); ax = A(ax, float); ax /= np.linalg.norm(ax); x = np.cross(ax, A(ref, float)); x /= np.linalg.norm(x); z = np.cross(x, ax)
    P = A(c) + np.outer(-np.cos(t) * h, ax); rr = r + np.sin(t) * th
    return loft(P, np.tile(x, (k, 1)), np.tile(z, (k, 1)), rr, rr * oval, rr * oval, n)
def ball(c, r, n=16, m=10, rot=None):
    u = np.linspace(0, np.pi, m); t = np.arange(n) / n * 2 * np.pi; V = np.stack([np.outer(np.sin(u), np.cos(t)), np.outer(np.cos(u), np.ones(n)), np.outer(np.sin(u), np.sin(t))], -1).reshape(-1, 3) * A(r)
    if rot is not None: V = V @ rot.T
    return V + A(c), grid(m, n)
def bez(P, k):
    P = A(P, float); k = k[:, None]; return (1 - k) ** 3 * P[0] + 3 * (1 - k) ** 2 * k * P[1] + 3 * (1 - k) * k ** 2 * P[2] + k ** 3 * P[3]
def lock(P, w, th, nrm, m=12, n=8, prof=None):
    """үсний/үслэгийн нэг боодол: Безье муруй дагасан хавтгай, үзүүр рүүгээ нарийсдаг"""
    k = np.linspace(0, 1, m); C = bez(P, k); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True)
    nr = np.broadcast_to(A(nrm, float), C.shape) if np.ndim(nrm) == 1 else nrm(C)
    X = np.cross(T, nr); X /= np.linalg.norm(X, axis=1, keepdims=True) + 1e-9; Z = np.cross(X, T)
    p = (prof or (lambda k: (.62 + .38 * np.sin(np.clip(k / .7, 0, 1) * np.pi)) * (1 - k ** 2.6) ** .8 + .004))(k)
    return loft(C, X, Z, w * p, th * p, th * p, n)
def mirror(V): return V * A([-1, 1, 1])

# ---------- толгой (зургийн пикселээр хэмжээд хувиргана)
U = 1.08e-3; CH = .748   # 1 пиксел, эрүүний өндөр
hp = lambda x, y, z: np.stack([np.asarray(x) * U, CH + np.asarray(y) * U, np.asarray(z) * U - .012], -1)
ys = A([-3, 2, 8, 16, 28, 43, 62, 88, 113, 143, 165, 185, 203, 214, 219.])
wx = curve(ys, [9, 19, 27, 36, 46, 55, 62, 66.5, 68, 69, 68, 61, 45, 25, 2])
zf = curve(ys, [84, 90, 93, 94, 93, 95, 97, 95, 97, 100, 96, 84, 60, 34, 2])
zb = curve(ys, [50, 38, 24, 8, -14, -44, -66, -80, -87, -90, -86, -74, -54, -30, -6])
def head():
    yy = np.unique(np.r_[np.linspace(-3, 50, 16), np.linspace(50, 110, 20), np.linspace(110, 219, 20)]); n = 48; V = []
    t = np.arange(n) / n * 2 * np.pi
    for y in yy:
        c0 = min(20., (zf(y) + zb(y)) / 2 + 8); ex = 2.25 if y < 170 else 2.0
        c, s = np.cos(t), np.sin(t); x = np.sign(c) * abs(c) ** (2 / ex) * wx(y); z = np.sign(s) * abs(s) ** (2 / ex); z = c0 + np.where(z > 0, z * (zf(y) - c0), z * (c0 - zb(y)))
        if y > 0:  # хамар, уруул, нүдний хонхор
            f = np.where(s > 0, 1, 0); z = z + f * (14 * np.exp(-(x / 10) ** 2 - ((y - 63) / 11) ** 2) + 9 * np.exp(-(x / 7) ** 2 - ((y - 80) / 17) ** 2) + 3.5 * np.exp(-(x / 22) ** 2 - ((y - 40) / 8) ** 2) - 4 * np.exp(-((abs(x) - 34) / 17) ** 2 - ((y - 86) / 10) ** 2))
        V.append(np.stack([x, np.full(n, y), z], -1))
    P = np.concatenate(V); F = grid(len(yy), n); o = len(P); P = np.r_[P, [[0, -3.2, 66], [0, 220, 4]]]
    j = np.arange(n); F = np.r_[F, np.c_[(len(yy) - 1) * n + j, (len(yy) - 1) * n + (j + 1) % n, np.full(n, o + 1)]]
    px, py = P[:, 0] + 156, 253 - P[:, 1]; u = (px - FBOX[0]) / (FBOX[2] - FBOX[0]); v = (py - FBOX[1]) / (FBOX[3] - FBOX[1])
    uv = uvr('face', u, v); fr = (P[F][:, :, 2] > 14).all(1)
    add(hp(*P.T), F[fr], 1., 'head', uv=uv, shade=.55, out=hp(0, 100, 0)); add(hp(*P.T), F[~fr], SKIN, 'head', shade=.55, out=hp(0, 100, 0))
    for s in (1, -1):  # чих
        a = np.radians(24) * s; rot = A([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); 
        V, F = ball((0, 0, 0), (9, 25, 18), 16, 12, rot); V[:, 1] *= 1 + .1 * np.sign(V[:, 1]); add(hp(V[:, 0] + 74 * s, V[:, 1] + 70, V[:, 2] - 14), F, SKIN, 'head', shade=.7, out=hp(74 * s, 70, -14))
        V, F = ball((0, 0, 0), (6, 16, 10.5), 14, 10, rot); add(hp(V[:, 0] + 78.5 * s, V[:, 1] + 73, V[:, 2] - 9), F, SKIN2, 'head', shade=.7, out=hp(78 * s, 73, -9))
    V, F, _, k = tube((0, .69, -.012), (0, .79, -.006), .047, .043, 20, 6); add(V, F, np.where(k[:, None] > .5, SKIN2, SKIN * .93), 'head', shade=.8)
head()
SC = A([0, 128, 2.]); SR = A([75, 96, 101.])            # толгойн хуйхны эллипсоид
def scalp(d, r=1.0): d = A(d, float); d = d / np.linalg.norm(d, axis=-1, keepdims=True); return SC + d * SR * r
HV = []
def hair():
    V, F = ball((0, 0, 0), (1, 1, 1), 40, 26); P = SC + V * SR * A([1.0, 1.02, 1.0])   # хуйх
    def hide(p): return ((p[:, 2] > 40) & (p[:, 1] < 150 - 0.10 * np.abs(p[:, 0]))) | ((p[:, 1] < 112) & (p[:, 2] > 0)) | (p[:, 1] < 32)
    c = P[F].mean(1); F = F[~hide(c)]; add(hp(*P.T), F, H0 * 1.15, 'head', out=hp(*SC), shade=.8)
    nrm = lambda C: (C - hp(*SC)) / A(SR) ** 2
    def L(root, exit, tip, w, col=0.5, lift=1.12, curl=(0, 0, 0)):
        """root: хуйхан дээрх эхлэл, exit: хуйхнаас хөндийрөх цэг, tip: үзүүр, curl: үзүүрийн эргэлт"""
        rt = A(root, float) / np.linalg.norm(root); ex = A(exit, float) / np.linalg.norm(exit); tip = A(tip, float)
        mid = scalp(rt * .5 + ex * .5, lift + .05); e = scalp(ex, lift + .06); out = e + (tip - e) * .55 - A(curl, float)
        C0 = A([scalp(rt, 1.0), mid, e, out, tip]); from scipy.interpolate import CubicSpline
        tt = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C0, axis=0), axis=1))]; tt /= tt[-1]; m = 18; k = np.linspace(0, 1, m); C = hp(*CubicSpline(tt, C0)(k).T)
        T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); N_ = nrm(C); X = np.cross(T, N_); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T)
        p = (.55 + .45 * np.sin(np.clip(k / .85, 0, 1) * np.pi)) * (1 - k ** 3.2) ** .75 + .003
        V, F, t, k = loft(C, X, Z, w * U * p, w * .46 * U * p, w * .40 * U * p, 10)
        s = smooth(k, .10, .35) * (1 - smooth(k, .62, .9)); st = np.abs(np.cos(t * 1.5 + rt[0] * 5)) ** 2; cc = H1 * (.82 + .30 * col) + (H2 - H1) * (s * st * (.30 + .9 * col))[:, None]
        add(V, F, cc * ((1 - .25 * smooth(k, .8, 1)) * (1 - .62 * np.abs(np.cos(t)) ** 7) * (.62 + .38 * smooth(k, .0, .3)))[:, None], 'head', shade=.9)
    pt = (.24, 1, .42)      # голын хуваалт
    # зүүн тийш (зураг дээр) долгиолсон том боодлууд, доороос дээш
    for q in [((-1, .02, -.50), (-116, 34, -44), 28, .25, (0, 16, 0), (-.1, 1, -.5)), ((-1, .36, -.02), (-128, 92, -56), 32, .45, (0, 18, 6), (0, 1, -.1)), ((-.86, .42, .84), (-98, 94, 40), 27, .7, (0, 12, 0)),
              ((-1, .56, .26), (-142, 134, -48), 38, .6, (0, 20, 6)), ((-.72, .74, .78), (-122, 142, 16), 34, .95, (0, 16, 0)),
              ((1, .02, -.50), (112, 38, -44), 28, .25, (0, 16, 0), (.1, 1, -.5)), ((1, .36, .0), (124, 90, -52), 32, .45, (0, 18, 6), (0, 1, -.1)), ((.80, .46, .88), (94, 102, 46), 25, .75, (0, 10, 0)),
              ((1, .56, .28), (140, 130, -46), 38, .7, (0, 22, 6)), ((.74, .74, .72), (126, 166, 4), 34, .95, (0, 20, 0))]:
        L(q[5] if len(q) > 5 else pt, q[0], q[1], q[2], q[3], curl=q[4])
    L(pt, (-.10, .60, 1.1), (-34, 112, 118), 21, .95, curl=(-16, 0, -10)); L(pt, (-.36, .62, 1.05), (-60, 120, 112), 22, .8, curl=(-6, 6, -8)); L(pt, (.44, .62, 1.05), (54, 122, 114), 18, .85, curl=(8, 4, -8))
    for sd in (1, -1):  # чихний урдах сахал үс
        V, F, t, k = lock(hp(*A([(sd * 68, 142, 34), (sd * 77, 116, 30), (sd * 75, 90, 24), (sd * 69, 60, 22)]).T), 14 * U, 5 * U, (sd, 0, .2), 9, 8); add(V, F, H1 * .85, 'head', shade=.9)
    # оройн босоо үзүүрүүд
    L((.2, 1, .6), (-.25, 1.1, .35), (-62, 244, 6), 26, 1., curl=(0, -14, -10)); L((.1, 1, .5), (.45, 1.1, .35), (58, 244, 14), 24, 1., curl=(0, -14, -10)); L((0, 1, .3), (-.75, .95, .2), (-114, 208, -26), 32, .85, curl=(0, 18, 0))
    L((.2, 1, .2), (.85, .85, .0), (118, 200, -44), 32, .8, curl=(0, 18, 0)); L((.1, 1, .5), (.0, 1.1, .75), (26, 236, 128), 20, 1., curl=(0, -16, 6)); L((0, 1, .1), (-.95, .72, -.15), (-140, 176, -34), 34, .6, curl=(0, 18, 0))
    # ар, хажуу: дөрвөн эгнээ
    rng = np.random.RandomState(7)
    for row, (ey, ty, rad, w, cnt) in enumerate([(-.62, 2, 112, 30, 7), (-.16, 40, 138, 36, 7), (.30, 96, 148, 38, 6), (.68, 158, 146, 38, 5)]):
        for i in range(cnt):
            f = (i + .5 * (row % 2)) / (cnt - .5); a0 = [42, 30, 14, 16][row]; a = np.radians(a0 + (180 - 2 * a0) * f); x, z = np.cos(a), -np.sin(a); sd = 1 if x > 0 else -1; a2 = a + sd * rng.uniform(.06, .20); r2 = rad * rng.uniform(.94, 1.06)
            L((x * .4, 1 if row > 1 else .6, z * .4 - .1), (x, ey, z), (np.cos(a2) * r2 * .88, ty + rng.uniform(-10, 10), -np.sin(a2) * r2), w * rng.uniform(.92, 1.1), .2 + .18 * row, curl=(-sd * 4, 18, 4))
hair()
def ponytail():
    t = TIE; ax = A((0, .75, -.66)); V, F, _, _ = ring(t, ax, .024, .009, .014, 18); add(V, F, GOLD, 'head')
    V, F, _, _ = ring(t - ax * .018, ax, .027, .009, .009, 18); add(V, F, RED, 'head')
    o = t + ax * .012
    def T(tip, up, w, bones, col, c2=None):
        tip = A(tip, float); b = o + ax * up; mid = c2 if c2 is not None else A((tip[0] * .75, max(tip[1], b[1]) + .022, (tip[2] + b[2]) / 2 - .006))
        w = w * 1.35; V, F, a, k = lock([o - ax * .01, b, mid, tip], w, w * .5, lambda C: C - (t + A((0, -.05, -.06))), 16, 9, lambda k: (.45 + .55 * np.sin(np.clip(k / .8, 0, 1) * np.pi)) * (1 - k ** 3) ** .8 + .004)
        s = np.abs(np.cos(a * 1.5 + tip[0] * 40)) ** 3 * np.sin(k * np.pi); cc = (H1 * (.9 + .25 * col) + (H2 - H1) * (s * (.4 + .7 * col))[:, None]) * (1 - .6 * np.abs(np.cos(a)) ** 7)[:, None]
        if bones == 0: add(V, F, cc, [('head', 1 - k * .7), ('tail1', k * .7)], shade=.9)
        else: d = np.linalg.norm(V - t, axis=1); w1 = 1 - smooth(d, .06, .14); w3 = smooth(d, .14, .22); add(V, F, cc, [('tail1', w1), ('tail2', (1 - w1) * (1 - w3) + 1e-6), ('tail3', w3)], shade=.9)
    for tip, up, w in [((-.092, .995, -.115), .045, .020), ((.092, .99, -.12), .045, .020), ((-.066, 1.040, -.165), .055, .021), ((.066, 1.035, -.17), .055, .021), ((-.028, 1.02, -.215), .065, .022), ((.030, 1.015, -.22), .065, .022),
                       ((-.050, 1.055, -.075), .04, .017), ((.052, 1.052, -.08), .04, .017), ((0, 1.045, -.205), .07, .020)]: T(tip, up, w, 0, 1.)
    for tip, up, w, c in [((0, .74, -.215), .075, .030, .5), ((-.035, .775, -.205), .07, .028, .6), ((.035, .765, -.21), .07, .028, .4), ((-.02, .80, -.25), .085, .027, .8), ((.022, .79, -.255), .085, .027, .7), ((-.055, .85, -.215), .07, .022, .7), ((.055, .84, -.22), .07, .022, .6)]:
        T(tip, up, w, 1, c, A((tip[0] * 1.3, .93, -.235 + (tip[2] + .215) * 1.0)))
    for s, L_ in ((-1, 1.0), (1, .86)):  # улаан тууз
        P = [t - ax * .012 + A((0, 0, -.012)), t + A((s * .045, .01, -.05)), t + A((s * .075, -.05, -.085)), t + A((s * .098, -.125 * L_, -.10))]
        k = np.linspace(0, 1, 14); C = bez(P, k); w = .012 + .024 * k ** .8; T_ = np.gradient(C, axis=0); T_ /= np.linalg.norm(T_, axis=1, keepdims=True); X = np.cross(T_, A((s * .35, 0.2, -1.))); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T_); C = C + Z * (np.sin(k * 8) * .012)[:, None]
        V, F, a, kk = loft(C, X, Z, w, np.full(14, .0028), np.full(14, .0028), 8, 2.6); q = smooth(kk, .3, .7); add(V, F, RED * (1 - .22 * np.sin(kk * 9)[:, None] ** 2), [('rib1', 1 - q), ('rib2', q + 1e-6)])
        V, F = ball(t - ax * .016 + A((s * .017, .002, -.022)), (.017, .012, .011), 12, 8); add(V, F, RED, 'head', out=t - ax * .016 + A((s * .017, .002, -.022)))
ponytail()

# ---------- дээл
def torso():
    y = np.linspace(.440, .712, 22); k = A([.440, .458, .49, .54, .60, .645, .672, .692, .704, .712])
    rx = curve(k, [.098, .100, .103, .106, .112, .114, .106, .080, .058, .046])(y); zF = curve(k, [.070, .073, .078, .083, .084, .078, .070, .058, .050, .044])(y); zB = curve(k, [.066, .068, .071, .077, .080, .077, .070, .056, .048, .042])(y)
    m = len(y); P = np.c_[np.zeros(m), y, np.full(m, -.004)]; n = 40
    V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), rx, zF, zB, n, 2.35)
    # урд, арын зургийг тус тусад нь наана: заагийн цэгүүдийг давхарлана
    c = V[F].mean(1)[:, 2] >= -.004
    for f, im, sx, cx in ((F[c], 'tf', 1, 134), (F[~c], 'tb', -1, 120)):
        w, h = RECT[im][2:]; u = (sx * V[:, 0] / 1.0e-3 * .96 + cx) / w; v = 1 - (V[:, 1] - .437) / (.292 * 1.0); q = smooth(V[:, 1], .47, .54); add(V, f, 1., [('belly', 1 - q + 1e-6), ('chest', q)], uv=uvr(im, u, v), out=(0, .58, 0), shade=.85)
    # зах
    n = 34; a = np.linspace(np.radians(90 + 20), np.radians(450 - 20), n); hs = np.linspace(-.3, 1, 5)
    def cp(a, h, o): r = .050 + .010 * h + o; return np.stack([np.cos(a) * r * 1.05, .698 + .046 * h + .010 * h * -np.sin(a), np.sin(a) * r - .010 + .006 * h], -1)
    for o, col, flip in ((.004, BLUE, 1), (-.003, DBLUE, 0)):
        V = np.concatenate([cp(a, h, o) for h in hs]); F = grid(5, n, False); q = V[F].mean(1); ctr = A([0, .72, -.01]); a_, b_, c_ = [V[F[:, i]] for i in range(3)]; d = (np.cross(b_ - a_, c_ - a_) * ((q - ctr) * A([1, 0, 1]))).sum(1); F = np.where((d < 0)[:, None] == bool(flip), F[:, ::-1], F)
        add(V, F, col, 'chest', out=ctr if flip else None); 
        if not flip: x = M['body'][-1]; M['body'][-1] = (x[0], -x[1] if (x[1] * ((x[0] - ctr) * A([1, 0, 1]))).sum() > 0 else x[1]) + x[2:6] + (F,)
    E_ = np.r_[cp(np.full(6, a[0]), np.linspace(-.25, 1, 6), 0), cp(a, 1., 0)[1:-1], cp(np.full(6, a[-1]), np.linspace(1, -.25, 6), 0)]; pipe(E_, .0062, GOLD, 'chest')
def pipe(C, r, col, bone, n=8, mesh='body', shade=1.0):
    C = A(C, float); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); ref = A([0.13, .3, 1.]); X = np.cross(T, ref); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T); r = np.full(len(C), r) if np.isscalar(r) else r
    V, F, _, _ = loft(C, X, Z, r, r, r, n); add(V, F, col, bone, mesh, shade=shade, out=None)
torso()
def arm(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d = (b - a) / np.linalg.norm(b - a); ref = (0, 0, 1)
    top = a - d * .030; L_ = np.linalg.norm(b - a) + .030 + .012; bot = top + d * L_
    pr = curve([0, .1, .25, .5, .78, 1], [.012, .036, .049, .053, .060, .066]); V, F, t, k = tube(top, bot, 0, 0, 28, 16, pr, ref, .95); 
    band = (k > .74); add(V * m, F, BLUE * (1 - .10 * smooth(np.sin(t * 3 + k * 5), .5, 1) * (k > .3))[:, None], [('uarm' + S_, .02 + .98 * smooth(k, .0, .28)), ('chest', 1 - smooth(k, .0, .28) + 1e-6)], out=(top + bot) / 2 * m)
    # ханцуйн хээ: тусдаа нимгэн цагираг
    k0, k1 = .755, .90; n = 36; tt = np.linspace(0, 2 * np.pi, n + 1); x = np.cross(d, ref); x /= np.linalg.norm(x); z = np.cross(x, d); ks = np.linspace(k0, k1, 3)
    V = np.concatenate([top + d * L_ * q + (np.cos(tt)[:, None] * x + np.sin(tt)[:, None] * z * .95) * (pr(q) + .0034) for q in ks]); uv = np.concatenate([uvr('mea', tt / (2 * np.pi), np.full(n + 1, i / 2)) for i in range(3)]); add(V * m, grid(3, n + 1, False), 1., 'uarm' + S_, uv=uv, out=(top + d * L_ * .82) * m)
    V, F, _, _ = ring(bot - d * .006, d, .0635, .006, .011, 28, .95); add(V * m, F, GOLD, 'uarm' + S_, out=(bot - d * .006) * m)
    V, F, _, _ = tube(bot + d * .0052, bot + d * .0056, .0625, .0625, 24, 2, None, ref, .95); add(V * m, F, DBROWN * .8, 'uarm' + S_)
    # шуу, бугуйвч
    e = (c - b) / np.linalg.norm(c - b); V, F, _, _ = tube(b - d * .03, b + e * .05, .036, .036, 18, 6); add(V * m, F, BROWN * .85, [('uarm' + S_, .35), ('farm' + S_, .65)])
    b0 = b + e * .010; V, F, t, k = tube(b0, c - e * .002, .044, .032, 24, 8, None, ref, .98); add(V * m, F, BROWN, 'farm' + S_)
    for q, r, h in ((.05, .0435, .008), (.66, .0355, .005), (.95, .0325, .0075)): p = b0 + (c - b0) * q; V, F, _, _ = ring(p, e, r, .0055, h, 24, .98); add(V * m, F, GOLD if q != .66 else BROWN * 1.5 + A([.12, .06, 0]), 'farm' + S_, out=p * m)
    p = b0 + (c - b0) * .34 + z * .0385; V, F = ball(p, (.0085, .0085, .006), 12, 8); add(V * m, F, GOLD, 'farm' + S_, out=p * m)
    V, F, _, _ = tube(c - e * .012, c + e * .014, .028, .029, 16, 4); add(V * m, F, DBROWN, 'hand' + S_)
for s in (1, -1): arm(s)

# ---------- гар: нударга 0, сэлэм барих 1, нээлттэй 2
def cap_sdf(P, a, b, r0, r1=None):
    r1 = r1 or r0; a, b = A(a, float), A(b, float); ab = b - a; t = np.clip(((P - a) @ ab) / (ab @ ab), 0, 1); return np.linalg.norm(P - a - t[..., None] * ab, axis=-1) - (r0 + (r1 - r0) * t)
def smin(a, b, k): h = np.clip(.5 + .5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h)
def hand(form):
    # орон нутгийн тэнхлэг: -y хурууны зүг, +x эрхий хуруу руу (урагш), +z гарын ар
    g = np.arange(-56, 57, 3.4); h = np.arange(-112, 26, 3.4); X, Y, Z = np.meshgrid(g, h, g, indexing='ij'); P = np.stack([X, Y, Z], -1)
    q = np.abs(P - A([0, -30, 0])) - A([17, 16, 6]); D = np.linalg.norm(np.maximum(q, 0), axis=-1) + np.minimum(q.max(-1), 0) - 11; D = smin(D, cap_sdf(P, (0, 6, 0), (0, -14, 0), 20, 22), 12)
    fx = [20, 7, -6.5, -19]; ln = [1, 1.08, 1.02, .84]
    for x, l in zip(fx, ln):
        if form == 2: f = cap_sdf(P, (x, -50, 1), (x * 1.55, -50 - 22 * l, -1), 7.6, 7); f = smin(f, cap_sdf(P, (x * 1.55, -50 - 22 * l, -1), (x * 1.85, -52 - 42 * l, -7), 7, 5.8), 3); D = smin(D, f, 4)
        else:
            o = 0 if form == 0 else 7
            f = cap_sdf(P, (x, -50, 5), (x, -64 - o * .4, -8 - o), 8.6, 8.6); f = smin(f, cap_sdf(P, (x, -64 - o * .4, -8 - o), (x, -52 + o * .2, -22 - o), 8.6, 8), 3); f = smin(f, cap_sdf(P, (x, -52 + o * .2, -22 - o), (x, -38, -20 - o * .6), 8, 7.4), 3); D = smin(D, f, 3)
    if form == 2: f = smin(cap_sdf(P, (18, -20, -2), (36, -38, -8), 9.5, 8.5), cap_sdf(P, (36, -38, -8), (46, -56, -12), 8.5, 6.5), 3)
    elif form == 0: f = smin(cap_sdf(P, (20, -18, -6), (30, -36, -16), 9.5, 8.8), cap_sdf(P, (30, -36, -16), (15, -50, -30), 8.8, 7.6), 3)
    else: f = smin(cap_sdf(P, (20, -18, -6), (33, -32, -20), 9.5, 8.8), cap_sdf(P, (33, -32, -20), (22, -42, -38), 8.8, 7.4), 3)
    D = smin(D, f, 4); V, F, _, _ = measure.marching_cubes(D, 0); G = np.stack([nd.map_coordinates(q, V.T, order=1) for q in np.gradient(nd.gaussian_filter(D, .6))], -1); G /= np.linalg.norm(G, axis=1, keepdims=True)
    V = V * 3.4 + A([-56, -112, -56]); x = V[:, 0] / np.interp(V[:, 1], [-95, -50], [1.7, 1]) if form == 2 else V[:, 0]
    cr = np.max([np.exp(-((x - g) / 2.2) ** 2) for g in (13.5, .2, -12.7)], 0) * smooth(-V[:, 1], 44, 52); return V, F[:, ::-1], G, SKIN + (SKIN2 * .8 - SKIN) * (cr * .85)[:, None]
for form in range(3):
    V0, F0, G0, C0 = hand(form)
    for s in (1, -1):
        S_ = 'L' if s > 0 else 'R'; c = J['handL']; e = c - J['farmL']; e = e / np.linalg.norm(e); V = V0 * 1.02e-3
        # +x(эрхий) -> урагш, +z(ар) -> гадагш
        ax = A([.18, 0, 1.]); ax -= e * (ax @ e); ax /= np.linalg.norm(ax); oz = np.cross(ax, -e); oz = oz if oz[0] > 0 else -oz
        W = c + e * .012 + np.outer(V[:, 0], ax) + np.outer(V[:, 1], -e) + np.outer(V[:, 2], oz); mn = f'hand{S_}{form}'; add(W * A([s, 1, 1]), F0, C0, 'hand' + S_, mesh=mn, out=None, shade=.8); q = M[mn][-1]; M[mn][-1] = (q[0], (np.outer(G0[:, 0], ax) + np.outer(G0[:, 1], -e) + np.outer(G0[:, 2], oz)) * A([s, 1, 1])) + q[2:]

# ---------- бүс, хормой
def belt():
    y0 = .452; m = 13; k = np.linspace(0, 1, m); y = y0 - .036 + .072 * k; bulge = .006 * np.abs(np.sin(k * 3 * np.pi)) + .004; P = np.c_[np.zeros(m), y, np.full(m, -.004)]; n = 44
    V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), .102 + bulge, .076 + bulge, .072 + bulge, n, 2.3); sw = np.sin(t * 2) * .004; V[:, 1] += sw * (np.abs(K - .5) < .45)
    add(V, F, RED * (1 - .3 * (1 - np.abs(np.sin(K * 3 * np.pi)) ** .5))[:, None], [('pelvis', .5), ('belly', .5)])
    c = A([-.012, y0 - .001, .088]); V, F = ball(c, (.032, .031, .018), 20, 12); a = np.arctan2(V[:, 1] - c[1], V[:, 0] - c[0]); r = np.hypot(V[:, 0] - c[0], V[:, 1] - c[1]) / .032; add(V, F, RED * (1 - .28 * smooth(np.sin(a * 1 + r * 8), .55, .95) * (V[:, 2] > c[2]))[:, None], [('pelvis', .5), ('belly', .5)], out=c)
    for i, (x, L_, w, z) in enumerate([(-.048, .125, .021, .006), (-.028, .098, .018, .001)]):
        k = np.linspace(0, 1, 9); C = np.c_[x - .012 * k * (1 - 2 * i), y0 - .01 - L_ * k, .087 + z + .034 * k]; V, F, t, kk = loft(C, np.tile(A([1., 0, 0]), (9, 1)), np.tile(A([0, .25, 1.]), (9, 1)), w * (.6 + .5 * k), np.full(9, .004), np.full(9, .004), 10, 2.6); V[:, 2] += np.sin(V[:, 0] * 260) * .002; q = smooth(kk, .4, .8); add(V, F, RED * (1 - .2 * i - .15 * (np.cos(t * 3) > .6))[:, None], [('sash1', 1 - q + 1e-6), ('sash2', q)])
belt()
def skirt():
    y1, y0 = .452, .178; m, n = 9, 15
    def panel(ac, wt, wb, bone, rt, rb, z1=1.0):  # ac: голын өнцөг; wt, wb: дээд, доод хагас өнцөг
        v = np.linspace(0, 1, m); u = np.linspace(0, 1, n); V = np.zeros((m, n, 3)); 
        for i, q in enumerate(v):
            a = ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u); r = rt + (rb - rt) * q; w = .003 * np.sin(u * np.pi * 4) * q
            V[i] = np.stack([np.cos(a) * (r + w), np.full(n, y1 + (y0 - y1) * q) + .012 * q * (np.abs(2 * u - 1) ** 2), np.sin(a) * (r * z1 + w) - .004], -1)
        V = V.reshape(-1, 3); uv = np.stack(np.meshgrid(v, u, indexing='ij')[::-1], -1).reshape(-1, 2); uv = uvr('skirt', 1 - uv[:, 0] if bone != 'x' else uv[:, 0], uv[:, 1]); F = grid(m, n, False); ctr = A([0, .3, 0])
        q = np.repeat(smooth(v, 0, .35), n); W = [(bone, q + 1e-6), ('pelvis', 1 - q)]; add(V, F, 1., W, uv=uv, out=ctr, shade=.85)
        nn = M['body'][-1][1]; I = V - nn * .0045; add(I, F, DBLUE * .8, W, out=ctr); x = M['body'].pop(); M['body'].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],))
        # ирмэгийн зузаан
        E_ = np.r_[np.arange(m) * n, (m - 1) * n + np.arange(1, n), (np.arange(m)[::-1] * n + n - 1)[1:]]; ne = len(E_); add(np.r_[V[E_], I[E_]], grid(2, ne, False), GOLD * .8, [(bone, np.tile(q[E_], 2) + 1e-6), ('pelvis', 1 - np.tile(q[E_], 2))], out=ctr)
    pi = np.pi
    panel(0, 56, 47, 'skL', .101, .160, .90); panel(pi, 56, 47, 'skR', .101, .160, .90); panel(pi / 2, 58, 41, 'skF', .101, .172, .86); panel(-pi / 2, 58, 41, 'skB', .100, .172, .84)
skirt()

# ---------- хөл, гутал
def leg(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = J['thighL'], J['shinL'], J['footL']
    y = np.linspace(.42, .165, 14); xx = np.interp(y, [c[1], b[1], a[1]], [c[0], b[0], a[0]]); zz = np.interp(y, [c[1], b[1], a[1]], [c[2], b[2], a[2]]); r = curve([.16, .185, .22, .28, .36, .42], [.044, .054, .061, .060, .048, .042])(y); r = r * .96
    V, F, t, k = loft(np.c_[xx, y, zz], np.tile(A([1., 0, 0]), (14, 1)), np.tile(A([0, 0, 1.]), (14, 1)), r, r * 1.02, r * 1.02, 22); q = smooth(V[:, 1], .20, .27); add(V * m, F, NAVY * (1 - .15 * smooth(np.sin(t * 2 + k * 7), .5, 1))[:, None], [('thigh' + S_, q + 1e-6), ('shin' + S_, 1 - q)])
    # түрий
    y = np.linspace(.212, .040, 13); xx = np.interp(y, [c[1], b[1]], [c[0], b[0]]); zz = np.interp(y, [c[1], b[1]], [c[2], b[2]]) ; rr = curve([.03, .06, .085, .12, .17, .212], [.046, .045, .045, .049, .054, .058])(y); rr = rr + .0010 * np.sin(y * 130) * (y < .15)
    V, F, t, k = loft(np.c_[xx, y, zz], np.tile(A([1., 0, 0]), (13, 1)), np.tile(A([0, 0, 1.]), (13, 1)), rr, rr * 1.04, rr * 1.06, 24); q = smooth(V[:, 1], .05, .09); add(V * m, F, BROWN, [('shin' + S_, q + 1e-6), ('foot' + S_, 1 - q)])
    p = A([np.interp(.210, [c[1], b[1]], [c[0], b[0]]), .210, zz[0]]); V, F, _, _ = ring(p, (0, 1, 0), .0575, .0055, .009, 26, 1.05); add(V * m, F, GOLD, 'shin' + S_, out=p * m)
    yy = np.linspace(.205, .085, 8); pipe(np.c_[np.interp(yy, [c[1], b[1]], [c[0], b[0]]) , yy, np.interp(yy, [c[1], b[1]], [c[2], b[2]]) + np.interp(yy, y[::-1], rr[::-1]) * 1.04 + .001] * m, .0062, GOLD, 'shin' + S_)
    # ул мөр: нүүр хэсэг
    z = np.linspace(-.052, .118, 18); f = (z + .052) / .17; w = curve([0, .05, .15, .35, .62, .82, .94, 1], [.010, .030, .040, .043, .052, .050, .036, .010])(f); top = curve([0, .06, .2, .42, .6, .8, .93, 1], [.040, .070, .085, .088, .070, .058, .042, .022])(f)
    toe = lambda V: np.c_[V[:, 0] + (V[:, 2] - c[2]) * .10, V[:, 1:]]
    P = np.c_[np.full(18, c[0]), np.full(18, .016), z + c[2] + .008]; V, F, t, k = loft(P, np.tile(A([1., 0, 0]), (18, 1)), np.tile(A([0, 1., 0]), (18, 1)), w, top - .016, np.full(18, .006), 22, 2.2); V = toe(V); add(V * m, F, BROWN * (1 - .12 * ((f[np.minimum((k * 17).round().astype(int), 17)] > .66) & (f[np.minimum((k * 17).round().astype(int), 17)] < .72)))[:, None], 'foot' + S_)
    # ул
    n = 34; a_ = np.arange(n) / n * 2 * np.pi; zc, xc = np.sin(a_), np.cos(a_); zz_ = .032 + zc * .092; fw = np.interp((zz_ + .06) / .184, [0, .1, .3, .6, .85, 1], [.03, .043, .046, .056, .053, .036]); base = np.stack([c[0] + np.sign(xc) * np.abs(xc) ** .75 * fw, np.zeros(n), zz_ + c[2] + .008], -1); V = np.concatenate([base * A([1, 1, 1]) + A([0, h, 0]) for h in (0., .004, .014, .019)]); V = toe(V); o = len(V); V = np.r_[V, [V[:n].mean(0), V[-n:].mean(0)]]; j = np.arange(n); F = np.r_[grid(4, n), np.c_[(j + 1) % n, j, np.full(n, o)], np.c_[3 * n + j, 3 * n + (j + 1) % n, np.full(n, o + 1)]]
    add(V * m, F, np.where((V[:, 1] > .002)[:, None], GOLD * .95, DBROWN), 'foot' + S_, out=(c * A([1, 0, 1]) + A([0, .01, .03])) * m)
    # тавхайн алтан оосор
    t = np.linspace(np.radians(-8), np.radians(188), 18); q = .50; pipe(toe(np.c_[c[0] + np.cos(t) * .0505, .018 + np.maximum(np.sin(t), -.1) * .066, c[2] + .040 - .010 * np.sin(t)]) * m, .0052, GOLD, 'foot' + S_)
    for x in (1, -1): p = A([c[0] + x * .050, .040, c[2] - .012]); V, F = ball(p, (.006, .010, .010), 10, 8); add(V * m, F, GOLD, 'foot' + S_, out=p * m)
for s in (1, -1): leg(s)

# ---------- үслэг мөрөвч (түүний баруун мөр, x < 0)
def fur():
    o = A([-.034, .642, .098]); c = A([-.108, .640, -.004]); r = A([.074, .078, .092]); rng = np.random.RandomState(2)
    V, F = ball(c, r * .94, 20, 14); add(V, F, CREAM * .82, [('chest', .55), ('uarmR', .45)], out=c)
    rows = [(-1.2, .074, .026, 9), (-.75, .072, .027, 10), (-.30, .068, .027, 9), (.15, .064, .026, 9), (.50, .058, .025, 8), (.80, .046, .023, 6)]
    for ri, (h, L_, w, n) in enumerate(rows):
        for i in range(n):
            a = np.radians(np.interp((i + .5 * (ri % 2)) / (n - .5), [0, 1], [70, 292])) + rng.uniform(-.05, .05); rad = np.sqrt(max(0, 1 - min(abs(h), .97) ** 2)) if h > 0 else 1.0
            d = A([np.cos(a) * rad, h if h > 0 else h * .55, np.sin(a) * rad]); d /= np.linalg.norm(d); p = c + d * r; out_ = d * A([1, .3, 1]); out_ /= np.linalg.norm(out_) + 1e-6; l = L_ * rng.uniform(.9, 1.2)
            if h > 0: dn = A([d[0] * .9 - .25, -.75, d[2] * .9])
            else: dn = A([d[0] * .28 - .18, -1, d[2] * .28])
            dn /= np.linalg.norm(dn); st = p - dn * l * .55 + d * .004
            tw = np.cross(dn, out_) * rng.uniform(-.014, .014); V, F, t, k = lock([st, st + dn * l * .4 + out_ * .014, st + dn * l * 1.0 + out_ * .016 + tw * .3, st + dn * l * 1.65 + out_ * (.006 + rng.uniform(0, .010)) + tw], w * rng.uniform(.85, 1.15), w * .34, lambda C, c=c: (C - c) / r ** 2, 9, 8)
            q = smooth(c[1] - V[:, 1], .02, .09); add(V, F, (CREAM * (1.0 - .06 * rng.rand() - .10 * (ri < 2)) + (A([.74, .62, .53]) - CREAM) * (1 - smooth(k, .12, .6))[:, None] * .75) * (1 - .22 * np.abs(np.cos(t)) ** 5)[:, None], [('chest', .55 - .2 * q), ('uarmR', .45 + .2 * q)], shade=.75)
    # алтан тэмдэг
    nr = A([-.22, .22, 1.]); nr /= np.linalg.norm(nr); x = np.cross((0, 1, 0), nr); x /= np.linalg.norm(x); y = np.cross(nr, x); n = 28; t = np.arange(n) / n * 2 * np.pi; prof = [(0, .010), (.6, .010), (.80, .013), (.95, .011), (1., .004), (1., -.012)]
    V = []; U_ = []
    for rr, zz in prof: V.append(o + (np.cos(t)[:, None] * x + np.sin(t)[:, None] * y) * rr * .029 + nr * zz); U_.append(uvr('medal', .5 + np.cos(t) * rr * .47, .5 - np.sin(t) * rr * .47))
    add(np.concatenate(V), grid(len(prof), n), 1., 'chest', uv=np.concatenate(U_), out=o - nr * .02, shade=.5)
fur()

# ---------- сэлэм, хуй
def blade_path(o, d, up, L_, bend, m): k = np.linspace(0, 1, m); return o + np.outer(k * L_, d) + np.outer(bend * (k ** 2), up)
def hilt(o, d, up, bone, mesh):  # o: хаалт, d: иш рүү
    side = np.cross(d, up); X = lambda n: np.tile(side, (n, 1)); Z = lambda n: np.tile(up, (n, 1)); n = 9; k = np.linspace(0, 1, n)
    V, F, t, kk = loft(o + np.outer(k * .085 + .006, d), X(n), Z(n), np.full(n, .0085), np.full(n, .011), np.full(n, .011), 12); add(V, F, DBROWN * (1 + .5 * (np.sin(kk * 40) > .2))[:, None], bone, mesh)
    V, F = ball((0, 0, 0), (1, 1, 1), 16, 10); V = V[:, [0]] * side * .010 + V[:, [1]] * up * .019 + V[:, [2]] * d * .016 + o + d * .100; add(V, F, GOLD, bone, mesh, out=o + d * .1)
    k = np.linspace(-1, 1, 11); C = o + np.outer(k * .034, up) + np.outer(np.abs(k) ** 3 * -.010, d); r = .0085 + .006 * np.exp(-(k / .35) ** 2) + .004 * smooth(np.abs(k), .7, 1); T = np.tile(d, (11, 1)); V, F, _, _ = loft(C, X(11), T, r * 1.0, r * .75, r * .75, 12); add(V, F, GOLD, bone, mesh)
def sword():
    o = J['scab'] + A([.016, .010, .018]); d = A([.10, -.46, -.88]); d /= np.linalg.norm(d); up = np.cross(A([1., 0, 0]), d); up /= np.linalg.norm(up); up = up if up[1] < 0 else -up; side = np.cross(d, up); up = -up
    m = 14; L_ = .36; C = blade_path(o, d, up, L_, .035, m); k = np.linspace(0, 1, m); w = np.full(m, .0175) ; X = np.tile(side, (m, 1)); Z = np.tile(up, (m, 1))
    V, F, _, _ = loft(C, X, Z, w * .55, w, w, 14, 2.4); add(V, F, BROWN * .95, 'scab')
    for a, b, g in ((0, .10, 1.12), (.26, .31, 1.12), (.66, .71, 1.12), (.86, 1.02, 1.12)):
        q = np.linspace(a, b, 5); C2 = o + np.outer(q * L_, d) + np.outer(.035 * q ** 2, up); e = np.where(q > .97, .75, 1); V, F, _, _ = loft(C2, X[:5], Z[:5], .0175 * .62 * g * e, .0175 * g * e, .0175 * g * e, 14, 2.4); add(V, F, GOLD, 'scab')
    hilt(o - d * .004, -d, up, 'scab', 'hilt')
    # гарт барих сэлэм
    c = J['handL'] * A([-1, 1, 1]); e = J['handL'] - J['farmL']; e = e / np.linalg.norm(e) * A([-1, 1, 1]); o = c + e * .062 + A([.012, 0, .047]); d = A([-.05, .10, 1.]); d -= e * (d @ e); d /= np.linalg.norm(d); up = -e; side = np.cross(d, up)
    m = 18; k = np.linspace(0, 1, m); C = blade_path(o, d, up, .40, .045, m); w = .0165 * np.where(k > .8, np.sqrt(np.clip(1 - (k - .8) / .2, 0, 1)) + .02, 1); X = np.tile(side, (m, 1)); Z = np.tile(up, (m, 1)); V, F, t, kk = loft(C, X, Z, np.full(m, .0032), w, w, 8, 1.6); add(V, F, STEEL * np.where(np.sin(t) > .3, .82, 1.05)[:, None], 'handR', 'sword', shade=.6)
    hilt(o, -d, up, 'handR', 'sword')
sword()

# ---------- GLB бичих
def write(path):
    buf = bytearray(); views = []; acc = []
    def ac(a, ct, ty, tgt=None, mm=False):
        while len(buf) % 4: buf.append(0)
        o = len(buf); buf.extend(a.tobytes()); v = dict(buffer=0, byteOffset=o, byteLength=a.nbytes)
        if tgt: v['target'] = tgt
        views.append(v); q = dict(bufferView=len(views) - 1, componentType=ct, count=len(a), type=ty)
        if mm: q['min'] = a.min(0).tolist(); q['max'] = a.max(0).tolist()
        acc.append(q); return len(acc) - 1
    nodes = []; meshes = []
    for i, n in enumerate(BN):
        p = PAR[n]; t = J[n] - (J[p] if p else 0); nodes.append(dict(name=n, translation=t.tolist(), children=[]))
    for i, n in enumerate(BN):
        if PAR[n]: nodes[BI[PAR[n]]]['children'].append(i)
    for x in nodes:
        if not x['children']: del x['children']
    ib = np.tile(np.eye(4, dtype='f4'), (len(BN), 1, 1)); ib[:, 3, :3] = -A([J[n] for n in BN]); ibm = ac(ib.reshape(-1, 16).astype('<f4'), 5126, 'MAT4'); top = [0]; tot = 0
    for name, L_ in M.items():
        o = 0; Fs = []; 
        for x in L_: Fs.append(x[6] + o); o += len(x[0])
        V, N, C, U_, B, W = [np.concatenate([x[i] for x in L_]) for i in range(6)]; F = np.concatenate(Fs); tot += len(F); used = np.unique(F); mp = np.full(len(V), -1); mp[used] = np.arange(len(used)); F = mp[F]; V, N, C, U_, B, W = [q[used] for q in (V, N, C, U_, B, W)]
        at = dict(POSITION=ac(V.astype('<f4'), 5126, 'VEC3', 34962, True), NORMAL=ac(N.astype('<f4'), 5126, 'VEC3', 34962), COLOR_0=ac(np.clip(C, 0, 1).astype('<f4'), 5126, 'VEC4', 34962), TEXCOORD_0=ac(U_.astype('<f4'), 5126, 'VEC2', 34962), JOINTS_0=ac(B.astype('u1'), 5121, 'VEC4', 34962), WEIGHTS_0=ac(W.astype('<f4'), 5126, 'VEC4', 34962))
        meshes.append(dict(name=name, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR', 34963))])); nodes.append(dict(name=name, mesh=len(meshes) - 1, skin=0)); top.append(len(nodes) - 1); print(name, len(V), len(F))
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=top)], nodes=nodes, meshes=meshes, skins=[dict(joints=list(range(len(BN))), inverseBindMatrices=ibm, skeleton=0)], accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf)); print('гурвалжин', tot)
if __name__ == '__main__': write(OUT + 'jangar.glb'); atlas.save(OUT + 'atlas.png', optimize=True)
