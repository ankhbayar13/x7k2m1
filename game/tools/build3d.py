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
 ('rib1', 'head', tuple(TIE + A((0, -.004, -.012)))), ('rib2', 'rib1', (0, .925, -.17)), ('sash1', 'pelvis', (-.045, .445, .085)), ('sash2', 'sash1', (-.05, .37, .1)), ('scab', 'pelvis', (.095, .458, .052)), ('fur', 'chest', (-.100, .665, -.004))]
for n, p, x in EXTRA: BN.append(n); J[n] = x; PAR[n] = p
BI = {n: i for i, n in enumerate(BN)}
J = {k: A(v, float) for k, v in J.items()}

# ---------- будгийн зураг
S = 1024; atlas = Image.new('RGB', (S, S), (52, 34, 30)); RECT = {}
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
    a = np.asarray(ART('f_head')).astype(float)[..., :3].copy(); a[:, 156:] = a[:, 0:156][:, ::-1][:, :a.shape[1] - 156]   # цэвэр талыг нь толин тусгана
    h, w = a.shape[:2]; y, x = np.mgrid[:h, :w]
    base = np.zeros((h, w, 3)) + SKIN * 255
    m = np.zeros((h, w)); I = Image.new('L', (w, h)); d = ImageDraw.Draw(I)
    d.polygon([(97, 147), (110, 134), (126, 141), (150, 152), (152, 166), (138, 180), (112, 180), (92, 164)], fill=255)
    d.polygon([(215, 147), (202, 134), (186, 141), (162, 152), (160, 166), (174, 180), (200, 180), (221, 164)], fill=255)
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
def strand_tex(base, dark, hi, hi2, seed, amt, w=128, h=216, band=(.30, .62)):
    """нэг боодлын будаг: дээд захаас үзүүр хүртэл; эх зураг шиг хурц үзүүртэй гэрэлтсэн зураас, нимгэн бараан зураас"""
    k = 4; im = Image.new('RGB', (w * k, h * k)); a = np.linspace(0, 1, h * k)[:, None]; u = np.linspace(0, 1, w * k)[None]
    e = np.clip(np.abs(u - .5) * 2, 0, 1); d = np.clip(.75 * smoothstep(e, .55, 1) + .40 * smoothstep(1 - a, .72, 1) + .35 * smoothstep(a, .72, 1), 0, 1)[..., None]
    px = A(base) * (1 - d) + A(dark) * d; im = Image.fromarray(np.clip(px * 255, 0, 255).astype('uint8')); D = ImageDraw.Draw(im); r = np.random.RandomState(seed); q = lambda c: tuple(int(v * 255) for v in c)
    def streak(x, y0, y1, wd, c, bend):
        t = np.linspace(0, 1, 16); m = x + bend * (t - .5) ** 2; ww = wd * np.sin(t * np.pi) ** .8 * (1 - .35 * t); P = [((m[i] - ww[i]) * w * k, (y0 + (y1 - y0) * t[i]) * h * k) for i in range(16)] + [((m[i] + ww[i]) * w * k, (y0 + (y1 - y0) * t[i]) * h * k) for i in range(16)][::-1]; D.polygon(P, fill=q(c))
    for i in range(3): x = .22 + .28 * i + r.uniform(-.03, .03); streak(x, r.uniform(.02, .2), r.uniform(.75, .97), .014, A(dark) * .55 + A(base) * .45, r.uniform(-.1, .1))
    for i in range(int(4 * amt)): x = .22 + .56 * (i + .5) / max(1, int(4 * amt)); y = band[0] + r.uniform(-.07, .06); streak(x, y, band[1] + r.uniform(-.10, .14), r.uniform(.055, .085), hi, r.uniform(-.12, .12))
    for i in range(int(3 * amt)): x = .33 + .17 * i; y = band[0] + r.uniform(.02, .10); streak(x, y, y + r.uniform(.12, .2), .030, hi2, .05)
    return im.resize((w, h), 3)
def smoothstep(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
put('hair', strand_tex(H1 * 1.15, H0 * 1.15, H1 * .45 + H2 * .55, H2 * 1.05, 3, .75), 4, 800 - 6 + 2)
put('hair2', strand_tex(H1 * .92, H0 * 1.0, H1 * .75 + H2 * .28, H2 * .75, 5, .55, w=128, h=224), 700, 400)
put('fur', strand_tex(A((234, 219, 201)) / 255, A((172, 143, 124)) / 255, A((246, 236, 224)) / 255, A((252, 246, 238)) / 255, 9, .9, w=128, h=224, band=(.42, .72)), 840, 400)
put('white', Image.new('RGB', (32, 32), (255, 255, 255)), 990, 990)
def uvr(n, u, v): x, y, w, h = RECT[n]; return np.stack([(x + np.clip(u * w, 5, w - 5)) / S, (y + np.clip(v * h, 5, h - 5)) / S], -1)   # ирмэгээс 5 пиксел дотогш: жижгэрүүлсэн зурагт хөрш өнгө орохгүй
WHITE = A([1006 / S, 1006 / S])

# ---------- торны хэрэгсэл
M = {}
class Part:
    def __init__(s, V, F, C, W, UV=None, flat=1.0): s.V, s.F, s.C, s.W, s.UV, s.k = V, F, C, W, UV, flat
def add(V, F, col, bone, mesh='body', uv=None, shade=1.0, out=None, ol=1.0, skin=0.0, sn=None):
    """col: (3,) эсвэл (n,3); bone: нэр эсвэл [(нэр, жин(n))]; shade: 1 бүтэн сүүдэр, 0 сүүдэргүй
    ol: хар хүрээний зузаан (0 хүрээгүй), skin: 1 бол арьсны дулаан сүүдэр, sn: сүүдэр бодох зөөлөн нормаль (үс, үслэг, нүүр)"""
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
    O2 = np.zeros((n, 2)); O2[:, 0] = ol; O2[:, 1] = skin
    if sn is None: SN = N
    else: SN = np.asarray(sn, float); SN = SN / (np.linalg.norm(SN, axis=1, keepdims=True) + 1e-12)
    M.setdefault(mesh, []).append((V, N, C, U, B, W, F, O2, SN))
def grid(m, n, wrap=True):
    F = []; k = n if wrap else n - 1
    i, j = np.meshgrid(np.arange(m - 1), np.arange(k), indexing='ij'); i, j = i.ravel(), j.ravel(); j2 = (j + 1) % n
    return np.r_[np.c_[i * n + j, i * n + j2, i * n + n + j], np.c_[i * n + j2, i * n + n + j2, i * n + n + j]]
def smooth(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def curve(xs, ys): # гөлгөр муруй
    from scipy.interpolate import PchipInterpolator; return PchipInterpolator(xs, ys, extrapolate=True)
LOD = .62   # утсанд хөнгөлөх коэффициент: тойргийн цэгийн тоо
def lod(n): return max(4, int(round(n * LOD))) if n > 8 else n
def loft(P, X, Z, rx, rzf, rzb, n=24, e=2.0, cap=True):
    """P: төвүүд (m,3), X, Z: тэнхлэгүүд; rx, урд/хойд радиус; e: дөрвөлжин чанар. -> V, F, өнцөг, мөр"""
    n = lod(n); m = len(P); t = np.arange(n) / n * 2 * np.pi; c, s = np.cos(t), np.sin(t); e = np.broadcast_to(e, (m,))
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
    k = 4; t = np.linspace(0, np.pi, k); ax = A(ax, float); ax /= np.linalg.norm(ax); x = np.cross(ax, A(ref, float)); x /= np.linalg.norm(x); z = np.cross(x, ax)
    P = A(c) + np.outer(-np.cos(t) * h, ax); rr = r + np.sin(t) * th
    return loft(P, np.tile(x, (k, 1)), np.tile(z, (k, 1)), rr, rr * oval, rr * oval, n)
def ball(c, r, n=16, m=10, rot=None):
    n, m = lod(n), lod(m); u = np.linspace(0, np.pi, m); t = np.arange(n) / n * 2 * np.pi; V = np.stack([np.outer(np.sin(u), np.cos(t)), np.outer(np.cos(u), np.ones(n)), np.outer(np.sin(u), np.sin(t))], -1).reshape(-1, 3) * A(r)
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
wx = curve(ys, [11, 24, 34, 44, 53, 59.5, 64, 66.5, 68, 69, 68, 61, 45, 25, 2])
zf = curve(ys, [84, 90, 93, 94, 93, 95, 97, 95, 97, 100, 96, 84, 60, 34, 2])
zb = curve(ys, [50, 38, 24, 8, -14, -44, -66, -80, -87, -90, -86, -74, -54, -30, -6])
def head():
    yy = np.unique(np.r_[[-3, 1, 6], np.linspace(12, 50, 6), np.linspace(50, 104, 13), np.linspace(118, 219, 7)]); n = 36; V = []
    t = np.arange(n) / n * 2 * np.pi
    for y in yy:
        c0 = min(20., (zf(y) + zb(y)) / 2 + 8); ex = 2.25 if y < 170 else 2.0
        c, s = np.cos(t), np.sin(t); x = np.sign(c) * abs(c) ** (2 / ex) * wx(y); z = np.sign(s) * abs(s) ** (2 / ex); z = c0 + np.where(z > 0, z * (zf(y) - c0), z * (c0 - zb(y)))
        if y > 0:  # хамар, уруул, нүдний хонхор
            f = np.where(s > 0, 1, 0); z = z + f * (12 * np.exp(-(x / 10) ** 2 - ((y - 63) / 11) ** 2) + 7 * np.exp(-(x / 8) ** 2 - ((y - 80) / 17) ** 2) + 3.5 * np.exp(-(x / 22) ** 2 - ((y - 40) / 8) ** 2) - 4 * np.exp(-((abs(x) - 34) / 17) ** 2 - ((y - 86) / 10) ** 2))
        V.append(np.stack([x, np.full(n, y), z], -1))
    P = np.concatenate(V); F = grid(len(yy), n); o = len(P); P = np.r_[P, [[0, -3.2, 66], [0, 220, 4]]]
    j = np.arange(n); F = np.r_[F, np.c_[(len(yy) - 1) * n + j, (len(yy) - 1) * n + (j + 1) % n, np.full(n, o + 1)]]
    px, py = P[:, 0] + 156, 253 - P[:, 1]; u = (px - FBOX[0]) / (FBOX[2] - FBOX[0]); v = (py - FBOX[1]) / (FBOX[3] - FBOX[1])
    SNH = (P - A([0, 78, -30])) * A([1., .55, 1.05]) + A([0, 34, 26]); neck = smooth(-P[:, 1], -16, 2)[:, None]; uv = uvr('face', u, v); fr = (P[F][:, :, 2] > 14).all(1)
    add(hp(*P.T), F[fr], 1., 'head', uv=uv, shade=.42, out=hp(0, 100, 0), skin=1, sn=SNH); add(hp(*P.T), F[~fr], SKIN * (1 - neck) + SKIN2 * neck, 'head', shade=.42, out=hp(0, 100, 0), skin=1, sn=SNH)
    for s in (1, -1):  # чих
        a = np.radians(24) * s; rot = A([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); 
        V, F = ball((0, 0, 0), (8, 27, 18), 22, 16, rot); V[:, 1] *= 1 + .1 * np.sign(V[:, 1]); add(hp(V[:, 0] + 74 * s, V[:, 1] + 70, V[:, 2] - 14), F, SKIN, 'head', shade=.7, out=hp(74 * s, 70, -14), skin=1)
        V, F = ball((0, 0, 0), (6, 18.5, 11), 18, 13, rot); add(hp(V[:, 0] + 78 * s, V[:, 1] + 74, V[:, 2] - 11), F, SKIN2 * .93, 'head', shade=.7, out=hp(78 * s, 74, -11), skin=1, ol=0)
        V, F = ball((0, 0, 0), (6, 9, 6), 12, 9, rot); add(hp(V[:, 0] + 80 * s, V[:, 1] + 70, V[:, 2] - 8), F, SKIN * .97, 'head', shade=.7, out=hp(80 * s, 70, -8), skin=1, ol=0)
    V, F, _, k = tube((0, .69, -.012), (0, .79, -.006), .047, .043, 20, 6); add(V, F, np.where(k[:, None] > .4, SKIN2, SKIN * .95), 'head', shade=.6, skin=1)
head()
HC = A([0, 132, -8.]); HR = A([88, 97, 100.])   # үсний эллипсоидын төв, хэмжээ (пиксел)
def S_(az, el, r=1.0): a, e = np.radians(az), np.radians(el); return HC + A([np.sin(a) * np.cos(e), np.sin(e), np.cos(a) * np.cos(e)]) * HR * r
def strand(P, w, bones, ctr, nr=None, th=.30, m=10, tex='hair', c=1.0, ol=(.3, .8), soft=.72, prof=None, n=6, shade=.8):
    """өргөн, хавтгай, муруй боодол. P: цэгүүд (биеийн хэмжээс), w: хагас өргөн, ctr: сүүдрийн бөмбөрцгийн төв, ol: хүрээ эхэнд, үзүүрт"""
    from scipy.interpolate import CubicSpline
    P = A(P, float); tt = np.r_[0, np.cumsum(np.linalg.norm(np.diff(P, axis=0), axis=1))]; tt /= tt[-1]; k = np.linspace(0, 1, m) ** .9; C = CubicSpline(tt, P)(k); T = np.gradient(C, k, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True)
    N_ = (C - ctr) if nr is None else np.broadcast_to(A(nr, float), C.shape); X = np.cross(T, N_); X /= np.linalg.norm(X, axis=1, keepdims=True) + 1e-9
    for i in range(1, m):   # үзүүр гадагш эргэхэд мушгирахгүй: өмнөх хөндлөн тэнхлэгийг дагуулна
        a = X[i - 1] - T[i] * (X[i - 1] @ T[i]); a /= np.linalg.norm(a) + 1e-9; q = (X[i] if X[i] @ a > 0 else -X[i]) * (1 - i / m) * .5 + a; X[i] = q / np.linalg.norm(q)
    Z = np.cross(X, T)
    p = (prof or (lambda k: (.62 + .38 * np.sin(np.clip(k / .9, 0, 1) * np.pi)) * (1 - k ** 2.6) + .003))(k); V, F, t, kk = loft(C, X, Z, w * p, w * th * p, w * th * .8 * p, n)
    i = np.minimum((kk * (m - 1)).round().astype(int), m - 1); kk = k[i]; uv = uvr(tex, .5 + .5 * np.cos(t) * .98, kk); g = V - C[i]; g /= np.linalg.norm(g, axis=1, keepdims=True) + 1e-9; q = V - ctr; q /= np.linalg.norm(q, axis=1, keepdims=True)
    if callable(bones): bones = bones(V, kk)
    add(V, F, c, bones, uv=uv, shade=shade, ol=ol[0] + (ol[1] - ol[0]) * smooth(kk, .25, .7), sn=g * (1 - soft) + q * soft)
def hair():
    ctr = hp(*(HC + A([0, -10, 0]))); rng = np.random.RandomState(4)
    # суурь малгай: боодлын завсраар арьс харагдуулахгүй
    V, F = ball((0, 0, 0), (1, 1, 1), 30, 20); P = HC + V * HR * A([.99, 1.0, 1.0]); c = P[F].mean(1); hide = ((c[:, 2] > 22) & (c[:, 1] < 158 - .12 * np.abs(c[:, 0]))) | ((c[:, 1] < 112) & (c[:, 2] > -14)); add(hp(*P.T), F[~hide], H0 * 1.25, 'head', out=ctr, shade=.8, ol=0, sn=hp(*P.T) - ctr)
    def L(q, w, tex='hair', c=1.0, **kw): strand([hp(*(S_(*a) if len(a) < 4 else A(a[:3], float))) for a in q], w * U, 'head', ctr, tex=tex, c=c, **kw)
    X = lambda x, y, z: (x, y, z, 0)     # шууд пиксел цэг
    def K(az0, el0, az1, el1, curl, daz, w, tex='hair', c=1.0, r=1.38, lift=1.0, **kw):
        """гавлыг дагаад үзүүрээрээ гадагш эргэсэн боодол: (эхлэх өнцөг) -> (үзүүрийн өнцөг), curl: үзүүр дээш, daz: хажуу тийш"""
        g = lambda f, r: (az0 + (az1 - az0) * f, el0 + (el1 - el0) * f, r)
        L([g(0, 1.0), g(.40, 1.10 * lift), g(.74, 1.15 * lift), g(1, 1.21 * lift), (az1 + daz * .55, el1 + curl * .30, (1.21 + (r - 1.21) * .6) * lift), (az1 + daz, el1 + curl, r * lift)], w, tex, c, **kw)
    # ар тал: дөрвөн эгнээ, доороос дээш
    for el0, el1, cnt, a0, w, tx, r in [(10, -62, 6, 112, 28, 'hair2', 1.42), (36, -36, 6, 104, 32, 'hair2', 1.52), (60, -6, 6, 96, 36, 'hair2', 1.55), (78, 24, 5, 100, 38, 'hair', 1.55)]:
        for i in range(cnt):
            f = (i + .5) / cnt; az = a0 + (360 - 2 * a0) * f + rng.uniform(-5, 5); sd = 1 if az < 180 else -1; K(180 + (az - 180) * .7, el0, az, el1 + rng.uniform(-5, 5), rng.uniform(0, 8), -sd * rng.uniform(14, 28), w * rng.uniform(.95, 1.12), tx, rng.uniform(.94, 1.06), r=r * rng.uniform(.96, 1.05))
    for sd in (1, -1):
        # чихний урдах сахал үс
        strand([hp(*q) for q in [(sd * 70, 140, 34), (sd * 77, 114, 36), (sd * 76, 92, 30), (sd * 70, 66, 27)]], 14 * U, 'head', ctr, nr=(sd, 0, .25), tex='hair2', th=.35, m=6, ol=(.3, .8))
        K(sd * 112, 30, sd * 106, -50, 4, -sd * 10, 26, 'hair2', r=1.52)      # чихний ар
        K(sd * 90, 56, sd * 102, -22, 4, -sd * 12, 30, 'hair2', r=1.66)
    # хажуугийн далавч: зураг дээрх зүүн 4, баруун 4 үзүүр
    K(-30, 64, -92, -2, 6, -10, 34, r=1.82); K(-40, 74, -96, 24, 12, -8, 34, r=1.74); K(-20, 80, -88, 46, 14, -4, 33, r=1.60)
    K(40, 64, 92, 4, 6, 10, 33, r=1.80); K(50, 74, 96, 28, 14, 8, 33, r=1.70); K(40, 80, 86, 50, 14, 4, 30, r=1.56)
    # духны үс: том долгио зүүн тийш, голын муруй, баруун тал
    K(18, 60, -78, -2, 0, -16, 34, r=1.62); K(18, 60, -52, -6, -8, -22, 27, r=1.26); K(16, 58, -20, -2, -16, -16, 23, r=1.16, lift=1.03)
    K(14, 60, 2, 2, -12, -22, 19, r=1.20, lift=1.05); K(20, 60, 34, 4, -10, 10, 20, r=1.18, lift=1.03)
    K(16, 60, 56, -6, -8, 16, 26, r=1.25); K(20, 62, 80, 6, 4, 16, 33, r=1.60)
    # орой: зүүн тийш том хавирган сар, баруун тийш жижиг
    K(24, 48, -56, 62, 8, -20, 30, r=1.52, lift=1.02); K(10, 44, 60, 60, 10, 20, 24, r=1.48, lift=1.02); K(16, 40, 20, 70, 20, 16, 15, r=1.44, lift=1.03)
HV = []; hair()
def ponytail():
    t = TIE; ax = A((0, .75, -.66)); V, F, _, _ = ring(t, ax, .024, .009, .014, 18); add(V, F, GOLD, 'head')
    V, F, _, _ = ring(t - ax * .018, ax, .027, .009, .009, 18); add(V, F, RED, 'head')
    o = t + ax * .012
    ctr = t + A((0, -.05, -.05))
    up_ = lambda V, k: [('head', 1 - k * .7), ('tail1', k * .7)]
    def dn_(V, k): d = np.linalg.norm(V - t, axis=1); w1 = 1 - smooth(d, .05, .14); w3 = smooth(d, .13, .23); return [('tail1', w1 + 1e-6), ('tail2', (1 - w1) * (1 - w3) + 1e-6), ('tail3', w3)]
    pr = lambda k: (.42 + .58 * np.sin(np.clip(k / .92, 0, 1) * np.pi)) * (1 - k ** 2.8) + .003
    # уях цагирагнаас дээш задарсан богино үс
    for x, y, z, w, tx in [(-.098, .050, -.020, .024, 'hair2'), (.098, .046, -.024, .024, 'hair2'), (-.078, .086, -.066, .025, 'hair'), (.080, .082, -.070, .025, 'hair'), (-.030, .098, -.100, .026, 'hair'), (.034, .092, -.108, .026, 'hair'), (-.036, .104, .000, .021, 'hair'), (.040, .100, -.006, .021, 'hair')]:
        a = A((x, y, z)); strand([o - ax * .012, o + ax * .030 + a * A((.22, .30, .2)), o + a * A((.72, .98, .72)), o + a * A((1.02, .92, 1.02)) + A((0, -.002, -.004))], w, up_, ctr, tex=tx, prof=pr, th=.34, m=8, ol=(.45, 1.))
    # унжсан урт гэзэг
    for x, y, z, w, tx, L2 in [(0, -.225, -.100, .034, 'hair2', .118), (-.046, -.170, -.108, .029, 'hair2', .12), (.046, -.182, -.110, .029, 'hair2', .12), (-.022, -.196, -.150, .031, 'hair', .150), (.024, -.206, -.146, .031, 'hair', .148), (.0, -.150, -.172, .030, 'hair', .162), (-.066, -.112, -.128, .022, 'hair', .13), (.066, -.120, -.126, .022, 'hair', .13)]:
        strand([o + ax * .004, o + ax * .040 + A((x * .5, 0, -.022)), t + A((x * 1.15, -.030, -L2)), t + A((x * 1.2, y * .58, -L2 - .002)), t + A((x * 1.15, y - .015, z - .018))], w * 1.28, dn_, ctr, tex=tx, prof=pr, th=.52, m=11, ol=(.4, .8))
    for s, L_ in ((-1, 1.0), (1, .86)):  # улаан тууз
        P = [t - ax * .012 + A((0, 0, -.012)), t + A((s * .045, .01, -.05)), t + A((s * .075, -.05, -.085)), t + A((s * .098, -.125 * L_, -.10))]
        k = np.linspace(0, 1, 14); C = bez(P, k); w = .012 + .024 * k ** .8; T_ = np.gradient(C, axis=0); T_ /= np.linalg.norm(T_, axis=1, keepdims=True); X = np.cross(T_, A((s * .35, 0.2, -1.))); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T_); C = C + Z * (np.sin(k * 8) * .012)[:, None]
        V, F, a, kk = loft(C, X, Z, w, np.full(14, .0028), np.full(14, .0028), 8, 2.6); q = smooth(kk, .3, .7); add(V, F, RED * (1 - .22 * np.sin(kk * 9)[:, None] ** 2), [('rib1', 1 - q), ('rib2', q + 1e-6)])
        V, F = ball(t - ax * .016 + A((s * .017, .002, -.022)), (.017, .012, .011), 12, 8); add(V, F, RED, 'head', out=t - ax * .016 + A((s * .017, .002, -.022)))
ponytail()

# ---------- дээл
def torso():
    y = np.linspace(.440, .712, 13); k = A([.440, .458, .49, .54, .60, .645, .672, .692, .704, .712])
    rx = curve(k, [.098, .100, .103, .106, .112, .114, .106, .080, .058, .046])(y); zF = curve(k, [.070, .073, .078, .083, .084, .078, .070, .058, .050, .044])(y); zB = curve(k, [.066, .068, .071, .077, .080, .077, .070, .056, .048, .042])(y)
    m = len(y); P = np.c_[np.zeros(m), y, np.full(m, -.004)]; n = 40
    V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), rx, zF, zB, n, 2.35)
    # урд, арын зургийг тус тусад нь наана: заагийн цэгүүдийг давхарлана
    c = V[F].mean(1)[:, 2] >= -.004
    for f, im, sx, cx in ((F[c], 'tf', 1, 134), (F[~c], 'tb', -1, 120)):
        w, h = RECT[im][2:]; u = (sx * V[:, 0] / 1.0e-3 * .96 + cx) / w; v = 1 - (V[:, 1] - .437) / (.292 * 1.0); q = smooth(V[:, 1], .47, .54); add(V, f, 1., [('belly', 1 - q + 1e-6), ('chest', q)], uv=uvr(im, u, v), out=(0, .58, 0), shade=.85)
    # зах
    n = 22; a = np.linspace(np.radians(90 + 20), np.radians(450 - 20), n); hs = np.linspace(-.3, 1, 5)
    def cp(a, h, o): r = .050 + .010 * h + o; return np.stack([np.cos(a) * r * 1.05, .698 + .046 * h + .010 * h * -np.sin(a), np.sin(a) * r - .010 + .006 * h], -1)
    for o, col, flip in ((.004, BLUE, 1), (-.003, DBLUE, 0)):
        V = np.concatenate([cp(a, h, o) for h in hs]); F = grid(5, n, False); q = V[F].mean(1); ctr = A([0, .72, -.01]); a_, b_, c_ = [V[F[:, i]] for i in range(3)]; d = (np.cross(b_ - a_, c_ - a_) * ((q - ctr) * A([1, 0, 1]))).sum(1); F = np.where((d < 0)[:, None] == bool(flip), F[:, ::-1], F)
        add(V, F, col, 'chest', out=ctr if flip else None); 
        if not flip: x = M['body'][-1]; M['body'][-1] = (x[0], -x[1] if (x[1] * ((x[0] - ctr) * A([1, 0, 1]))).sum() > 0 else x[1]) + x[2:6] + (F,) + x[7:]
    E_ = np.r_[cp(np.full(6, a[0]), np.linspace(-.25, 1, 6), 0), cp(a, 1., 0)[1:-1], cp(np.full(6, a[-1]), np.linspace(1, -.25, 6), 0)]; pipe(E_, .0062, GOLD, 'chest')
def closed(C, rr, rh):   # битүү цагираг: хажуу тийш rr, дээш rh зузаан
    n = len(C); k = 6; c = C.mean(0); o = (C - c) * A([1, 0, 1]); o /= np.linalg.norm(o, axis=1, keepdims=True); t = np.arange(k) / k * 2 * np.pi; V = (C[:, None] + o[:, None] * (np.cos(t) * rr)[None, :, None] + A([0, 1, 0]) * (np.sin(t) * rh)[None, :, None]).reshape(-1, 3)
    i, j = np.meshgrid(np.arange(n), np.arange(k), indexing='ij'); i, j = i.ravel(), j.ravel(); a, b, c_, d = i * k + j, i * k + (j + 1) % k, (i + 1) % n * k + j, (i + 1) % n * k + (j + 1) % k; return V, np.r_[np.c_[a, b, c_], np.c_[b, d, c_]], None, None
def pipe(C, r, col, bone, n=5, mesh='body', shade=1.0):
    C = A(C, float); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); ref = A([0.13, .3, 1.]); X = np.cross(T, ref); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T); r = np.full(len(C), r) if np.isscalar(r) else r
    V, F, _, _ = loft(C, X, Z, r, r, r, n); add(V, F, col, bone, mesh, shade=shade, out=None)
torso()
def arm(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d = (b - a) / np.linalg.norm(b - a); ref = (0, 0, 1)
    top = a - d * .030; L_ = np.linalg.norm(b - a) + .030 + .012; bot = top + d * L_
    pr = curve([0, .1, .25, .5, .78, 1], [.012, .036, .049, .053, .060, .066]); V, F, t, k = tube(top, bot, 0, 0, 28, 10, pr, ref, .95); 
    band = (k > .74); add(V * m, F, BLUE * (1 - .10 * smooth(np.sin(t * 3 + k * 5), .5, 1) * (k > .3))[:, None], [('uarm' + S_, .02 + .98 * smooth(k, .0, .28)), ('chest', 1 - smooth(k, .0, .28) + 1e-6)], out=(top + bot) / 2 * m)
    # ханцуйн хээ: тусдаа нимгэн цагираг
    k0, k1 = .755, .90; n = 18; tt = np.linspace(0, 2 * np.pi, n + 1); x = np.cross(d, ref); x /= np.linalg.norm(x); z = np.cross(x, d); ks = np.linspace(k0, k1, 3)
    V = np.concatenate([top + d * L_ * q + (np.cos(tt)[:, None] * x + np.sin(tt)[:, None] * z * .95) * (pr(q) + .0034) for q in ks]); uv = np.concatenate([uvr('mea', tt / (2 * np.pi), np.full(n + 1, i / 2)) for i in range(3)]); add(V * m, grid(3, n + 1, False), 1., 'uarm' + S_, uv=uv, out=(top + d * L_ * .82) * m)
    V, F, _, _ = ring(bot - d * .006, d, .0635, .006, .011, 28, .95); add(V * m, F, GOLD, 'uarm' + S_, out=(bot - d * .006) * m)
    V, F, _, _ = tube(bot + d * .0052, bot + d * .0056, .0625, .0625, 24, 2, None, ref, .95); add(V * m, F, DBROWN * .8, 'uarm' + S_)
    # шуу, бугуйвч
    e = (c - b) / np.linalg.norm(c - b); V, F, _, _ = tube(b - d * .03, b + e * .05, .036, .036, 18, 6); add(V * m, F, BROWN * .85, [('uarm' + S_, .35), ('farm' + S_, .65)])
    b0 = b + e * .010; V, F, t, k = tube(b0, c - e * .002, .044, .032, 24, 4, None, ref, .98); add(V * m, F, BROWN, 'farm' + S_)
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
    g = np.arange(-56, 57, 5.0); h = np.arange(-112, 26, 5.0); X, Y, Z = np.meshgrid(g, h, g, indexing='ij'); P = np.stack([X, Y, Z], -1)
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
    V = V * 5.0 + A([-56, -112, -56]); x = V[:, 0] / np.interp(V[:, 1], [-95, -50], [1.7, 1]) if form == 2 else V[:, 0]
    cr = np.max([np.exp(-((x - g) / 2.2) ** 2) for g in (13.5, .2, -12.7)], 0) * smooth(-V[:, 1], 44, 52); return V, F[:, ::-1], G, SKIN + (SKIN2 * .8 - SKIN) * (cr * .85)[:, None]
for form in range(3):
    V0, F0, G0, C0 = hand(form)
    for s in (1, -1):
        S_ = 'L' if s > 0 else 'R'; c = J['handL']; e = c - J['farmL']; e = e / np.linalg.norm(e); V = V0 * 1.02e-3
        # +x(эрхий) -> урагш, +z(ар) -> гадагш
        ax = A([.18, 0, 1.]); ax -= e * (ax @ e); ax /= np.linalg.norm(ax); oz = np.cross(ax, -e); oz = oz if oz[0] > 0 else -oz
        W = c + e * .012 + np.outer(V[:, 0], ax) + np.outer(V[:, 1], -e) + np.outer(V[:, 2], oz); mn = f'hand{S_}{form}'; add(W * A([s, 1, 1]), F0, C0, 'hand' + S_, mesh=mn, out=None, shade=.8, skin=1); q = M[mn][-1]; M[mn][-1] = (q[0], (np.outer(G0[:, 0], ax) + np.outer(G0[:, 1], -e) + np.outer(G0[:, 2], oz)) * A([s, 1, 1])) + q[2:]

# ---------- бүс, хормой
def belt():
    y0 = .452; m = 10; k = np.linspace(0, 1, m); y = y0 - .036 + .072 * k; bulge = .006 * np.abs(np.sin(k * 3 * np.pi)) + .004; P = np.c_[np.zeros(m), y, np.full(m, -.004)]; n = 44
    V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), .102 + bulge, .076 + bulge, .072 + bulge, n, 2.3); sw = np.sin(t * 2) * .004; V[:, 1] += sw * (np.abs(K - .5) < .45)
    add(V, F, RED * (1 - .3 * (1 - np.abs(np.sin(K * 3 * np.pi)) ** .5))[:, None], [('pelvis', .5), ('belly', .5)])
    c = A([-.012, y0 - .001, .088]); V, F = ball(c, (.032, .031, .018), 20, 12); a = np.arctan2(V[:, 1] - c[1], V[:, 0] - c[0]); r = np.hypot(V[:, 0] - c[0], V[:, 1] - c[1]) / .032; add(V, F, RED * (1 - .28 * smooth(np.sin(a * 1 + r * 8), .55, .95) * (V[:, 2] > c[2]))[:, None], [('pelvis', .5), ('belly', .5)], out=c)
    for i, (x, L_, w, z) in enumerate([(-.048, .125, .021, .006), (-.028, .098, .018, .001)]):
        k = np.linspace(0, 1, 9); C = np.c_[x - .012 * k * (1 - 2 * i), y0 - .01 - L_ * k, .087 + z + .034 * k]; V, F, t, kk = loft(C, np.tile(A([1., 0, 0]), (9, 1)), np.tile(A([0, .25, 1.]), (9, 1)), w * (.6 + .5 * k), np.full(9, .004), np.full(9, .004), 10, 2.6); V[:, 2] += np.sin(V[:, 0] * 260) * .002; q = smooth(kk, .4, .8); add(V, F, RED * (1 - .2 * i - .15 * (np.cos(t * 3) > .6))[:, None], [('sash1', 1 - q + 1e-6), ('sash2', q)])
belt()
def skirt():
    y1, y0 = .452, .194; m, n = 7, 11
    def panel(ac, wt, wb, bone, rt, rb, z1=1.0):  # ac: голын өнцөг; wt, wb: дээд, доод хагас өнцөг
        v = np.linspace(0, 1, m); u = np.linspace(0, 1, n); V = np.zeros((m, n, 3)); 
        for i, q in enumerate(v):
            a = ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u); r = rt + (rb - rt) * q; w = .003 * np.sin(u * np.pi * 4) * q
            V[i] = np.stack([np.cos(a) * (r + w), np.full(n, y1 + (y0 - y1) * q) + .012 * q * (np.abs(2 * u - 1) ** 2), np.sin(a) * (r * z1 + w) - .004], -1)
        V = V.reshape(-1, 3); uv = np.stack(np.meshgrid(v, u, indexing='ij')[::-1], -1).reshape(-1, 2); uv = uvr('skirt', 1 - uv[:, 0] if bone != 'x' else uv[:, 0], uv[:, 1]); F = grid(m, n, False); ctr = A([0, .3, 0])
        q = np.repeat(smooth(v, 0, .35), n); W = [(bone, q + 1e-6), ('pelvis', 1 - q)]; add(V, F, 1., W, uv=uv, out=ctr, shade=.85)
        nn = M['body'][-1][1]; I = V - nn * .0045; add(I, F, DBLUE * .8, W, out=ctr); x = M['body'].pop(); M['body'].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
        # ирмэгийн зузаан
        E_ = np.r_[np.arange(m) * n, (m - 1) * n + np.arange(1, n), (np.arange(m)[::-1] * n + n - 1)[1:]]; ne = len(E_); add(np.r_[V[E_], I[E_]], grid(2, ne, False), GOLD * .8, [(bone, np.tile(q[E_], 2) + 1e-6), ('pelvis', 1 - np.tile(q[E_], 2))], out=ctr)
    pi = np.pi
    panel(0, 56, 47, 'skL', .101, .160, .90); panel(pi, 56, 47, 'skR', .101, .160, .90); panel(pi / 2, 58, 41, 'skF', .101, .172, .86); panel(-pi / 2, 58, 41, 'skB', .100, .172, .84)
skirt()

# ---------- хөл, гутал
def leg(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = J['thighL'], J['shinL'], J['footL']
    y = np.linspace(.42, .165, 9); xx = np.interp(y, [c[1], b[1], a[1]], [c[0], b[0], a[0]]); zz = np.interp(y, [c[1], b[1], a[1]], [c[2], b[2], a[2]]); r = curve([.16, .185, .22, .28, .36, .42], [.044, .054, .061, .060, .048, .042])(y); r = r * .96
    V, F, t, k = loft(np.c_[xx, y, zz], np.tile(A([1., 0, 0]), (9, 1)), np.tile(A([0, 0, 1.]), (9, 1)), r, r * 1.02, r * 1.02, 22); q = smooth(V[:, 1], .20, .27); add(V * m, F, NAVY * (1 - .15 * smooth(np.sin(t * 2 + k * 7), .5, 1))[:, None], [('thigh' + S_, q + 1e-6), ('shin' + S_, 1 - q)])
    # түрий
    y = np.linspace(.194, .040, 11); xx = np.interp(y, [c[1], b[1]], [c[0], b[0]]); zz = np.interp(y, [c[1], b[1]], [c[2], b[2]]); wr = curve([.03, .06, .085, .105, .135, .165, .194], [.049, .046, .0455, .050, .0545, .060, .066]); rr = wr(y) + .0016 * np.sin(y * 150) * (y < .16) * (y > .06)
    V, F, t, k = loft(np.c_[xx, y, zz], np.tile(A([1., 0, 0]), (11, 1)), np.tile(A([0, 0, 1.]), (11, 1)), rr, rr * 1.05, rr * 1.06, 26); q = smooth(V[:, 1], .05, .09); fold = smooth(np.sin(V[:, 1] * 150 + np.cos(t) * 1.6), .2, .9) * (V[:, 1] < .165) * (V[:, 1] > .06)
    front = V[:, 2] > np.interp(V[:, 1], y[::-1], zz[::-1]); V[:, 1] -= .018 * np.exp(-((t - np.pi / 2) / .42) ** 2) * smooth(V[:, 1], .145, .194)   # урд захын V ангал
    add(V * m, F, BROWN * (1.12 - .30 * fold - .22 * smooth(-V[:, 1], -.10, -.05) + .10 * smooth(V[:, 1], .13, .18))[:, None], [('shin' + S_, q + 1e-6), ('foot' + S_, 1 - q)])
    a_ = np.linspace(0, 2 * np.pi, 21)[:-1]; ax = lambda h: np.interp(h, [c[1], b[1]], [c[0], b[0]]); az = lambda h: np.interp(h, [c[1], b[1]], [c[2], b[2]])
    top_ = lambda a: .192 - .020 * np.exp(-((((a + np.pi) % (2 * np.pi) - np.pi) - np.pi / 2) / .42) ** 2)
    P = np.stack([ax(.21) + np.cos(a_) * .0665, top_(a_), az(.21) + np.sin(a_) * .0665 * 1.05], -1); V, F, _, _ = closed(P, .0072, .0095); add(V * m, F, GOLD, 'shin' + S_, out=None)
    yy = np.linspace(.174, .078, 7); pipe(np.c_[ax(yy), yy, az(yy) + wr(yy) * 1.05 + .0015] * m, .0078, GOLD, 'shin' + S_)
    # ул мөр: нүүр хэсэг
    z = np.linspace(-.052, .118, 18); f = (z + .052) / .17; w = curve([0, .05, .15, .35, .62, .82, .94, 1], [.014, .036, .045, .048, .057, .056, .044, .016])(f); top = curve([0, .06, .2, .42, .6, .8, .93, 1], [.044, .074, .088, .090, .076, .067, .052, .026])(f)
    toe = lambda V: np.c_[V[:, 0] + (V[:, 2] - c[2]) * .10, V[:, 1:]]
    P = np.c_[np.full(18, c[0]), np.full(18, .016), z + c[2] + .008]; V, F, t, k = loft(P, np.tile(A([1., 0, 0]), (18, 1)), np.tile(A([0, 1., 0]), (18, 1)), w, top - .016, np.full(18, .006), 22, 2.2); V = toe(V); fz = f[np.minimum((k * 17).round().astype(int), 17)]; add(V * m, F, BROWN * (1.02 + .16 * smooth(fz, .66, .72) * smooth(V[:, 1], .03, .06) - .34 * np.exp(-((fz - .645) / .03) ** 2))[:, None], 'foot' + S_)
    # ул
    n = 34; a_ = np.arange(n) / n * 2 * np.pi; zc, xc = np.sin(a_), np.cos(a_); zz_ = .032 + zc * .092; fw = np.interp((zz_ + .06) / .184, [0, .1, .3, .6, .85, 1], [.034, .049, .052, .062, .060, .044]); base = np.stack([c[0] + np.sign(xc) * np.abs(xc) ** .75 * fw, np.zeros(n), zz_ + c[2] + .008], -1); V = np.concatenate([base * A([1, 1, 1]) + A([0, h, 0]) for h in (0., .004, .014, .019)]); V = toe(V); o = len(V); V = np.r_[V, [V[:n].mean(0), V[-n:].mean(0)]]; j = np.arange(n); F = np.r_[grid(4, n), np.c_[(j + 1) % n, j, np.full(n, o)], np.c_[3 * n + j, 3 * n + (j + 1) % n, np.full(n, o + 1)]]
    add(V * m, F, np.where((V[:, 1] > .002)[:, None], GOLD * .95, DBROWN), 'foot' + S_, out=(c * A([1, 0, 1]) + A([0, .01, .03])) * m)
    # тавхайн алтан оосор
    t = np.linspace(np.radians(-8), np.radians(188), 18); q = .50; pipe(toe(np.c_[c[0] + np.cos(t) * .0555, .018 + np.maximum(np.sin(t), -.1) * .069, c[2] + .040 - .010 * np.sin(t)]) * m, .0068, GOLD, 'foot' + S_)
    for x in (1, -1): p = A([c[0] + x * .053, .044, c[2] - .012]); V, F = ball(p, (.007, .012, .012), 10, 8); add(V * m, F, GOLD, 'foot' + S_, out=p * m)
for s in (1, -1): leg(s)

# ---------- үслэг мөрөвч (түүний баруун мөр, x < 0)
def fur():
    o = A([-.034, .642, .098]); c = A([-.108, .640, -.004]); r = A([.074, .078, .092]); rng = np.random.RandomState(2)
    V, F = ball(c, r * .95, 20, 14); add(V, F, CREAM * .80, [('fur', 1.)], out=c, ol=0, sn=V - c)
    cs = c + A([.03, -.05, -.01])
    # доороос дээш: зөвхөн доод эгнээ, захын үзүүрт тод хүрээтэй, дотор нь зураасаар ялгарна
    rows = [(-1.15, .088, .034, 8, 1.), (-.62, .082, .035, 8, .42), (-.12, .078, .035, 8, .36), (.34, .072, .033, 7, .30), (.74, .060, .028, 5, .18)]
    for ri, (h, L_, w, n, olw) in enumerate(rows):
        for i in range(n):
            a = np.radians(np.interp((i + .5 * (ri % 2)) / (n - .5), [0, 1], [64, 296])) + rng.uniform(-.06, .06); rad = np.sqrt(max(0, 1 - min(abs(h), .97) ** 2)) if h > 0 else 1.0
            d = A([np.cos(a) * rad, h if h > 0 else h * .55, np.sin(a) * rad]); d /= np.linalg.norm(d); p = c + d * r; o_ = d * A([1, .3, 1]); o_ /= np.linalg.norm(o_) + 1e-6; l = L_ * rng.uniform(.9, 1.2)
            dn = A([d[0] * .9 - .30, -.72, d[2] * .9]) if h > 0 else A([d[0] * .30 - .26, -1, d[2] * .34]); dn /= np.linalg.norm(dn); st = p - dn * l * .55 + d * .002; tw = np.cross(dn, o_) * rng.uniform(-.022, .022)
            edge = max(olw, .95 * smooth(np.abs(np.degrees(a) - 180), 84, 112)); strand([st, st + dn * l * .5 + o_ * .012, st + dn * l * 1.05 + o_ * .013 + tw * .3, st + dn * l * 1.50 + o_ * (.016 + rng.uniform(0, .010)) + tw], w * rng.uniform(.9, 1.15),
                'fur', cs, tex='fur', c=1 - .05 * rng.rand() - (.07 if ri == 0 else 0), th=.22, m=7, ol=(olw * .3, edge * 1.1), soft=.86, prof=lambda k: (.62 + .38 * np.sin(np.clip(k / .7, 0, 1) * np.pi)) * (1 - k ** 2) + .004, shade=.6)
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

# ---------- нөөц өнгө: зураг ачаалагдахгүй бол шэйдэр UV2.y дахь дугаараар энэ палитраас өнгө авна (UV2.y = 2 * дугаар + арьс)
def palette(n=24):
    from scipy.cluster.vq import kmeans2
    px = np.asarray(atlas.convert('RGB'), float); at = lambda U: px[np.clip((U[:, 1] * S).astype(int), 0, S - 1), np.clip((U[:, 0] * S).astype(int), 0, S - 1)]
    al = np.concatenate([at(x[3]) for L_ in M.values() for x in L_]); wt = (al > 250).all(1); np.random.seed(1); K = kmeans2(al[~wt], n - 1, minit='++', seed=1)[0]; K = np.r_[[[255., 255., 255.]], K]
    for L_ in M.values():
        for x in L_: i = ((at(x[3])[:, None] - K[None]) ** 2).sum(2).argmin(1); x[7][:, 1] = 2 * i + x[7][:, 1]
    k = K / 255
    open(OUT + 'pal.gd', 'w').write('# tools/build3d.py үүсгэсэн нөөц өнгөнүүд\nconst PAL := "const vec3 PAL[%d] = vec3[](%s);"\n' % (n, ', '.join('vec3(%.3f, %.3f, %.3f)' % tuple(c) for c in k)))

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
    palette()
    M['body_l'] = [x[:6] + (x[6][x[7][x[6], 0].max(1) > .01],) + x[7:] for x in M['body']]   # хар хүрээ тусдаа тор: жинхэнэ нормалиар тэлнэ, хүрээгүй хэсэггүй
    for name, L_ in M.items():
        o = 0; Fs = []; 
        for x in L_: Fs.append(x[6] + o); o += len(x[0])
        V, N, C, U_, B, W, O2, SN = [np.concatenate([x[i] for x in L_]) for i in (0, 1, 2, 3, 4, 5, 7, 8)]; F = np.concatenate(Fs); tot += len(F); used = np.unique(F); mp = np.full(len(V), -1); mp[used] = np.arange(len(used)); F = mp[F]; V, N, C, U_, B, W, O2, SN = [q[used] for q in (V, N, C, U_, B, W, O2, SN)]
        at = dict(POSITION=ac(V.astype('<f4'), 5126, 'VEC3', 34962, True), NORMAL=ac((N if name.endswith('_l') else SN).astype('<f4'), 5126, 'VEC3', 34962), COLOR_0=ac(np.clip(C, 0, 1).astype('<f4'), 5126, 'VEC4', 34962), TEXCOORD_0=ac(U_.astype('<f4'), 5126, 'VEC2', 34962), TEXCOORD_1=ac(O2.astype('<f4'), 5126, 'VEC2', 34962), JOINTS_0=ac(B.astype('u1'), 5121, 'VEC4', 34962), WEIGHTS_0=ac(W.astype('<f4'), 5126, 'VEC4', 34962))
        meshes.append(dict(name=name, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR', 34963))])); nodes.append(dict(name=name, mesh=len(meshes) - 1, skin=0)); top.append(len(nodes) - 1); print(name, len(V), len(F))
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=top)], nodes=nodes, meshes=meshes, skins=[dict(joints=list(range(len(BN))), inverseBindMatrices=ibm, skeleton=0)], accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf)); print('гурвалжин', tot)
if __name__ == '__main__': write(OUT + 'jangar.glb'); atlas.save(OUT + 'atlas.png', optimize=True); import runpy; runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pack_tex.py'))
