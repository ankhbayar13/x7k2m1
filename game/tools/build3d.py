#!/usr/bin/env python3
"""3D Жангар: загвар (game/d3/jangar.glb), будаг (game/d3/atlas.png) хоёрыг кодоор үүсгэнэ.
Өндөр 1.0 (хөлөөс оройн үс хүртэл), +z урагш, +x түүний зүүн тал. Хэмжээ, хээг art/jangar_parts-аас авсан.
Ясны нэр, дараалал нь бөхийн body.gd-тэй ижил 16 яс, дээр нь хормой, гэзэг, тууз, бүсний яс нэмсэн.
python3 game/tools/build3d.py   (numpy, scipy, pillow, scikit-image)"""
import numpy as np, json, struct, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as nd
try: from skimage import measure
except ImportError: import tor as measure   # суугаагүй бол өөрийн тор гаргагч (tools/tor.py)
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
 ('rib1', 'head', tuple(TIE + A((0, -.004, -.012)))), ('rib2', 'rib1', (0, .925, -.17)), ('sash1', 'pelvis', (-.045, .445, .085)), ('sash2', 'sash1', (-.05, .37, .1)), ('scab', 'pelvis', (.095, .458, .052)), ('fur', 'chest', (-.100, .665, -.004)),
 ('capL', 'chest', (.085, .680, -.004)), ('capR', 'chest', (-.085, .680, -.004)), ('capB', 'chest', (0, .690, -.060)),
 ('brL1', 'head', (.098, .848, -.050)), ('brL2', 'brL1', (.102, .784, -.042)), ('brR1', 'head', (-.098, .848, -.050)), ('brR2', 'brR1', (-.102, .784, -.042))]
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
FBOX = (76, 120, 236, 240)
# царай нь тусдаа: tools/build_face.py -> env/tsarai.png, d3/tsarai.gd шэйдэр. (0..480, 0..360) хэсэгт Мөнхийн хувцасны зургууд
from munkh_art import ART as MUNKH
for n_, (im_, x_, y_) in MUNKH.items(): put(n_, im_, x_, y_)
tf = Image.new('RGBA', ART('f_torso').size); tf.alpha_composite(ART('f_collar')); tf.alpha_composite(ART('f_torso')); 
def calm(im, cx, front):   # хажуу, мөрний толбыг ханцуйны өнгөтэй зөөлөн нийлүүлнэ, алтан зурвасыг хөндөхгүй
    a = np.asarray(im).astype(float); y, x = np.mgrid[:a.shape[0], :a.shape[1]]; dx = np.abs(x - cx); ss = lambda v, p, q: (lambda t: t * t * (3 - 2 * t))(np.clip((v - p) / (q - p), 0, 1))
    gold = (a[..., 0] > 120) & (a[..., 0] - a[..., 2] > 60); stray = gold & (y < 60) & (dx > (72 if front else 78)); l_, n_ = nd.label(gold & ~stray); sz = nd.sum(gold, l_, range(1, n_ + 1)); band = np.isin(l_, [i + 1 for i in range(n_) if sz[i] > 900])
    keep = np.clip(nd.gaussian_filter(nd.binary_dilation(band, iterations=7).astype(float), 1.6), 0, 1); base = A((41, 71, 166.)); m = np.maximum(ss(dx, 46, 82), ss(-y, -70, -34) * (0 if front else 1)); m = np.maximum(m, nd.gaussian_filter(nd.binary_dilation(stray, iterations=5).astype(float), 2)) * (1 - keep)
    return Image.fromarray(np.clip(a * (1 - m[..., None]) + base * m[..., None], 0, 255).astype('uint8'))
put('tf', calm(filled(trim(tf, 134)), 134, True), 484, 0); put('tb', calm(filled(trim(ART('b_torso'), 120)), 120, False), 756, 0)
sk = ART('f_skf').convert('RGB'); 
def lapel(front):
    n = 'tf' if front else 'tb'; x0, y0, w, h = RECT[n]; a = np.asarray(atlas.crop((x0, y0, x0 + w, y0 + h))).astype(float); y, x = np.mgrid[:h, :w].astype(float); base = A((41, 71, 166.)); out = a.copy()
    if front:
        d, n_ = A((-.535, .845)), A((.845, .535)); s = x * d[0] + y * d[1]; q = x * n_[0] + y * n_[1]; L_ = 36.2
        top_ = y < 96; strip = (q > 154.5) & (q < 221); f = nd.gaussian_filter(((y < 118) & ~((q > 152) & (q < 223))).astype(float), 3); f[(q > 153) & (q < 222)] = 0; out = a * (1 - f[..., None]) + base * f[..., None]
        for lo, hi, s0 in ((185.5, 221, -35.4),):
            m = (q > lo) & (q <= hi) & (s < s0); k = np.ceil((s0 - s) / L_); sx, sy = x + d[0] * L_ * k, y + d[1] * L_ * k; g = np.stack([nd.map_coordinates(a[..., i], [sy, sx], order=1, mode='nearest') for i in range(3)], -1); out[m] = g[m]
        d2, n2 = A((-.588, .809)), A((.809, .588)); s2 = x * d2[0] + y * d2[1]; q2 = x * n2[0] + y * n2[1]; qs = np.arange(154, 192, .5)   # цул алтан зурвас: доод хэсгийнхээ хөндлөн өнгөөр
        ss_ = np.arange(6, 34, 1.); X_ = qs[:, None] * n2[0] + ss_ * d2[0]; Y_ = qs[:, None] * n2[1] + ss_ * d2[1]; pf = np.stack([np.median(nd.map_coordinates(a[..., i], [Y_, X_], order=1), 1) for i in range(3)], -1); wv = np.clip((4 - s2) / 8, 0, 1) * (q2 > 157) * (q2 < 189); g = np.stack([np.interp(q2, qs, pf[:, i]) for i in range(3)], -1); out = out * (1 - wv[..., None]) + g * wv[..., None]
        out[(q2 <= 157.5) & (y < 88) & (x > 130)] = base
        from PIL import ImageDraw as ID
        im = Image.new('L', (w * 4, h * 4)); ID.Draw(im).polygon([(c * 4, e * 4) for c, e in [(112, -5), (115, 30), (122, 58), (134, 93), (146, 58), (153, 30), (156, -5)]], fill=255); v = np.asarray(im.resize((w, h), Image.LANCZOS)) / 255.; v = v[..., None]; out = out * (1 - v) + A((27, 34, 78.)) * (1 - .25 * np.clip((y - 40) / 50, 0, 1))[..., None] * v
    else:
        d, n_ = A((.593, .805)), A((.805, -.593)); s = x * d[0] + y * d[1]; q = x * n_[0] + y * n_[1]; f = nd.gaussian_filter(((y < 24) & ~((q > -12) & (q < 27))).astype(float), 2); f = np.maximum(f, (y < 18) * 1.); out = a * (1 - f[..., None]) + base * f[..., None]
        m = (q > -10) & (q <= 26) & (s < 93.5); k = np.ceil((93.5 - s) / 32.5); sx, sy = x + d[0] * 32.5 * k, y + d[1] * 32.5 * k; g = np.stack([nd.map_coordinates(a[..., i], [sy, sx], order=1, mode='nearest') for i in range(3)], -1); out[m] = g[m]
    put(n, Image.fromarray(np.clip(out, 0, 255).astype('uint8')), x0, y0)
lapel(True); lapel(False)
def clean(im):   # захын хар шүдийг ойрын алтан өнгөөр солино
    a = np.asarray(im).copy(); h, w = a.shape[:2]; y, x = np.mgrid[:h, :w]; ed = np.minimum(np.minimum(x, w - 1 - x), h - 1 - y) < 26; g = (a[..., 0] > 200) & (a[..., 1] > 120) & (a[..., 2] < 110); bad = ed & ~g & (a[..., 2] < 95); bad = nd.binary_dilation(bad, iterations=2) & ed & (a[..., 2] < 120)
    i = nd.distance_transform_edt(~(g & ~bad), return_distances=False, return_indices=True); b = a.copy(); b[bad] = a[i[0], i[1]][bad]; return Image.fromarray(b)
put('skirt', clean(sk.transform((300, 330), Image.QUAD, (39, 6, 5, 219, 211, 219, 175, 6), 3)), 0, 364)
put('medal', filled(ART('f_fur')).crop((241, 59, 324, 142)).resize((128, 128), 3), 304, 364)
def meander():
    w, h, n = 1016, 44, 12; im = Image.new('RGB', (w * 2, h * 2), tuple((BLUE * 255).astype(int))); d = ImageDraw.Draw(im); g = tuple((GOLD * 255).astype(int)); s = w * 2 / n
    for i in range(n):
        x = i * s; P = [(0, .82), (.36, .82), (.36, .42), (.2, .42), (.2, .62)]; Q = [(.36, .82), (.62, .82), (.62, .18), (.0, .18)]
        for L in (P, [(.62, .18), (1, .18)], [(.62, .82), (.62, .18)], [(.8, .18), (.8, .6)], [(.8, .82), (1, .82)]):
            d.line([(x + a * s, b * h * 2) for a, b in L], fill=g, width=13, joint='curve')
    return im.resize((w, h), 3)
put('mea', meander(), 4, 740)
def tseej_strips():   # Алтанцээж: ногоон дээр алтан алхан хээ (энгэр, ханцуй), үүлэн хээтэй хормойн зах
    G_, Y_ = (38, 74, 54), (246, 184, 52); w, h, n = 318, 40, 5; im = Image.new('RGB', (w * 3, h * 3), G_); d = ImageDraw.Draw(im); s = w * 3 / n; q = lambda x, L: d.line([(x + a * s, b * h * 3) for a, b in L], fill=Y_, width=15, joint='curve')
    for i in range(n): x = i * s; q(x, [(.06, .74), (.40, .74), (.40, .44), (.22, .44), (.22, .58)]); q(x, [(.40, .74), (.40, .26), (.06, .26)]); q(x, [(.56, .26), (.94, .26), (.94, .56), (.76, .56), (.76, .42)]); q(x, [(.56, .26), (.56, .74), (.94, .74)])
    for y in (0, h * 3): d.line([(0, y), (w * 3, y)], fill=Y_, width=22)
    put('tgm', im.resize((w, h), Image.LANCZOS), 702, 638)
def tseej_hem():
    G_, Y_ = (38, 74, 54), (246, 184, 52); w, h, n = 840, 100, 6; im = Image.new('RGB', (w * 2, h * 2), G_); d = ImageDraw.Draw(im); d.rectangle((0, h * 2 - 52, w * 2, h * 2), fill=Y_); s = w * 2 / n
    for i in range(n): m = MOT.resize((int(s * .94), 128), 3); im.paste(Image.new('RGB', m.size, Y_), (int(i * s + s * .03), h * 2 - 52 - 122), m)
    put('tgh', im.resize((w, h), Image.LANCZOS), 142, 916)
tseej_strips()
def strand_tex(base, dark, hi, hi2, seed, amt, w=128, h=216, band=(.30, .62)):
    """нэг боодлын будаг: төв нь дулаан, ирмэг, угтаа бараан; цөөн, өргөн, үзүүр нь хурц гэрэлтсэн зураас (эзний зураг шиг)"""
    k = 4; a = np.linspace(0, 1, h * k)[:, None]; u = np.linspace(0, 1, w * k)[None]
    e = np.clip(np.abs(u - .5) * 2, 0, 1); d = np.clip(.55 * smoothstep(e, .60, 1) + .55 * smoothstep(1 - a, .70, 1) + .30 * smoothstep(a, .70, 1), 0, 1)[..., None]
    px = A(base) * (1 - d) + A(dark) * d; im = Image.fromarray(np.clip(px * 255, 0, 255).astype('uint8')); D = ImageDraw.Draw(im); r = np.random.RandomState(seed); q = lambda c: tuple(int(v * 255) for v in c)
    def streak(x, y0, y1, wd, c, bend):
        t = np.linspace(0, 1, 24); m = x + bend * (t - .5) ** 2; ww = wd * np.sin(t * np.pi) ** 1.1 * (1 - .35 * t); P = [((m[i] - ww[i]) * w * k, (y0 + (y1 - y0) * t[i]) * h * k) for i in range(24)] + [((m[i] + ww[i]) * w * k, (y0 + (y1 - y0) * t[i]) * h * k) for i in range(24)][::-1]; D.polygon(P, fill=q(c))
    for i, x in enumerate((.27, .72)): streak(x, .10 + .1 * i, .92, .018, A(dark) * .6 + A(base) * .4, r.uniform(-.1, .1))
    n = max(1, int(round(3 * amt)))
    for i in range(n): x = .30 + .40 * (i + .5) / n; y = band[0] + r.uniform(-.06, .05); streak(x, y, band[1] + r.uniform(-.06, .12), .085 * r.uniform(.85, 1.1), hi, r.uniform(-.10, .10))
    for i in range(int(round(2 * amt))): x = .42 + .16 * i; y = band[0] + .06 + .06 * i; streak(x, y, y + .20, .034, hi2, .04)
    return im.resize((w, h), 3)
def smoothstep(x, a, b): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
HB, HD, HL, HM = [A(c) / 255 for c in [(76, 48, 39), (42, 26, 23), (104, 66, 50), (130, 84, 62)]]
put('hair', strand_tex(HB, HD, HL, HM, 3, 1.), 4, 798)
put('hair2', strand_tex(HB * .84, HD * .92, HL * .78, HM * .76, 5, .6, w=128, h=224), 700, 400)
put('fur', strand_tex(A((234, 219, 201)) / 255, A((172, 143, 124)) / 255, A((246, 236, 224)) / 255, A((252, 246, 238)) / 255, 9, .9, w=128, h=224, band=(.42, .72)), 840, 400)
# ---- хар сүүдрийн хувцас: эзний зургийн хэсгүүд (art/har_suudriin)
HAR = lambda n: Image.open(f'{R}/art/har_suudriin/{n}.png').convert('RGBA')
BLK, BLK2, BLK3, LEA, LEA2, LEA3, UMD, GLD, SIL = [A(c) / 255 for c in [(60, 53, 60), (36, 31, 36), (84, 75, 84), (104, 66, 52), (62, 40, 34), (140, 92, 70), (76, 59, 54), (238, 170, 58), (186, 178, 178)]]
def motif():   # урд хормойн үүлэн хээ: алтан хэсгийг нь салгаж авна
    a = np.asarray(HAR('hormoi').convert('RGB')).astype(float)[140:214, 30:186]; g = ((a[..., 0] - a[..., 2]) / 150).clip(0, 1); g = nd.zoom(g, 4, order=3); g = nd.gaussian_filter(g, 1.5); m = ((g - .52) / .12).clip(0, 1); l, n = nd.label(m > .3); sz = nd.sum(m > .3, l, range(1, n + 1))
    for i in range(n):
        ys_, xs_ = np.where(l == i + 1)
        if sz[i] < 500 or xs_.max() > m.shape[1] - 3 or xs_.min() < 2: m[l == i + 1] = 0
    ys_, xs_ = np.where(m > .3); m = m[ys_.min():ys_.max() + 1, xs_.min():xs_.max() + 1]
    return Image.fromarray((m * 255).astype('uint8'))
MOT = motif()
def stamp(im, cx, y1, w, flip=False, part=None, h=None):   # y1: доод ирмэг
    m = MOT.crop(part) if part else MOT; m = m.transpose(Image.FLIP_LEFT_RIGHT) if flip else m; h = h or int(w * m.height / m.width); m = m.resize((int(w), int(h)), 3); im.paste(Image.new('RGB', m.size, tuple((GLD * 255).astype(int))), (int(cx - w / 2), int(y1 - h)), m)
def cloth(w, h, dark=.0, folds=0, seed=1):   # хар даавуу: зөөлөн гэрэл, нугалаа
    y, x = np.mgrid[:h, :w] / np.array([h, w]).reshape(2, 1, 1); r = np.random.RandomState(seed); v = np.ones((h, w)) * (1 - dark)
    for i in range(folds): c = (i + .5) / folds + r.uniform(-.04, .04); d = (x - c - r.uniform(-.06, .06) * y) * folds; v += .20 * np.exp(-(d / .16) ** 2) * smoothstep(1 - y, .15, .9) - .22 * np.exp(-((d - .30) / .10) ** 2) * smoothstep(1 - y, .1, .8)
    return Image.fromarray(np.clip(BLK * v[..., None] * 255, 0, 255).astype('uint8'))
G3 = tuple((GLD * 255).astype(int)); K2 = tuple((BLK2 * 255).astype(int))
def flap(w, h, kind):   # хормойн хавтас x2 хэмжээтэй зурж жижгэрүүлнэ
    W_, H_ = w * 2, h * 2; im = cloth(W_, H_, folds=5 if kind == 'back' else 2, seed=len(kind)); d = ImageDraw.Draw(im); b = 24; o = 20
    d.line([(o, 0 if kind != 'back' else H_ * .55), (o, H_ - 34), (W_ - o, H_ - 34), (W_ - o, 0 if kind != 'back' else H_ * .55)], fill=G3, width=b, joint='curve')
    y1 = H_ - 60
    if kind == 'back': stamp(im, W_ * .5, y1, 190, h=62); w2, h2 = MOT.size; stamp(im, W_ * .20, y1, 100, part=(0, 0, w2 // 2, h2), h=62); stamp(im, W_ * .80, y1, 100, part=(w2 // 2, 0, w2, h2), h=62)
    else: stamp(im, W_ * .5, y1, W_ * .76)
    return im.resize((w, h), Image.LANCZOS)
def hongor_strips():   # Хонгор: улаан дээр алтан үүлэн хээ (энгэр, ханцуй), цайвар дээлийн хормойн зах, арслан товруу (эзний зургаас)
    R_, Y_, C_ = (170, 44, 46), (250, 186, 46), (244, 224, 200); w, h, n = 322, 42, 6; im = Image.new('RGB', (w * 3, h * 3), R_); s = w * 3 / n
    for i in range(n): m = MOT.resize((int(s * 1.02), 74), 3); im.paste(Image.new('RGB', m.size, Y_), (int(i * s), 26), m)
    d = ImageDraw.Draw(im)
    for y in (0, h * 3): d.line([(0, y), (w * 3, y)], fill=Y_, width=24)
    put('hgm', im.resize((w, h), Image.LANCZOS), 696, 689); w, h, n = 292, 40, 4; im = Image.new('RGB', (w * 4, h * 4), C_); d = ImageDraw.Draw(im); s = w * 4 / n; H = h * 4
    for i in range(n): m = MOT.resize((int(s * .90), 78), 3); g = m.point(lambda v: 255 if v > 60 else 0).filter(ImageFilter.MaxFilter(21)); x = int(i * s + s * .05); im.paste(Image.new('RGB', m.size, R_), (x, H - 46 - 84), g)
    d.rectangle((0, H - 72, w * 4, H), fill=R_)
    for i in range(n): m = MOT.resize((int(s * .90), 78), 3); im.paste(Image.new('RGB', m.size, Y_), (int(i * s + s * .05), H - 46 - 80), m)
    d.rectangle((0, H - 34, w * 4, H - 12), fill=Y_); put('hgh', im.resize((w, h), Image.LANCZOS), 4, 697)
    put('lion', Image.open(f'{R}/art/tsarai/hongor.png').convert('RGB').crop((206, 226, 288, 308)).resize((64, 64), Image.LANCZOS), 374, 220)
tseej_hem(); hongor_strips(); put('hflap', flap(130, 226, 'side'), 306, 502); put('hback', flap(236, 138, 'back'), 448, 594)
def hem(w, h):   # нөмрөгийн доод зах: алтан тууз, дээгүүр нь үүлэн хээ
    W_, H_ = w * 2, h * 2; im = cloth(W_, H_); d = ImageDraw.Draw(im); d.rectangle((0, H_ - 44, W_, H_ - 20), fill=G3); n = 7; s = W_ / n
    for i in range(n): stamp(im, s * (i + .5), H_ - 54, s * .56); stamp(im, s * i, H_ - 54, s * .34, part=(int(MOT.width * .27), 0, int(MOT.width * .73), int(MOT.height * .55))); stamp(im, s * n, H_ - 54, s * .34, part=(int(MOT.width * .27), 0, int(MOT.width * .73), int(MOT.height * .55)))
    return im.resize((w, h), Image.LANCZOS)
put('hem', hem(840, 106), 142, 798)
def hd_tex():   # урд энгэр: зургийн хүрээ, ханцуйны заагийг даавууны өнгөөр дарна
    a = np.asarray(filled(HAR('deel'), 5)).astype(float); y, x = np.mgrid[:a.shape[0], :a.shape[1]]; k = np.maximum(smoothstep(x - 109, 72, 84), smoothstep(109 - x, 84, 94))[..., None]; a = a * (1 - k) + BLK * 255 * k; k = smoothstep(y, 236, 246)[..., None]; return Image.fromarray((a * (1 - k) + BLK * 250 * k).astype('uint8'))
put('hd', hd_tex(), 444, 306); put('buckle', filled(HAR('tovruu'), 1).resize((88, 88), 3), 700, 306)
def wrap_tex(w, h):   # шилбэний ороолт: зөрсөн арьсан судал
    im = Image.new('RGB', (w * 4, h * 4), tuple((LEA2 * 1.12 * 255).astype(int))); d = ImageDraw.Draw(im); q = lambda c: tuple(int(min(1, v) * 255) for v in c); W_, H_ = w * 4, h * 4
    for i in range(-1, 6):
        y0 = H_ * (i + .1) / 5
        for sx in ((0, 1) if i % 2 else (1, 0)):
            for o in (0, W_ / 2):
                A_ = (o, y0 + (0 if sx else H_ * .20)); B_ = (o + W_ / 2, y0 + (H_ * .20 if sx else 0)); d.line([A_, B_], fill=q(LEA2 * .45), width=62); d.line([A_, B_], fill=q(LEA2 * 1.35), width=50); d.line([(A_[0], A_[1] - 14), (B_[0], B_[1] - 14)], fill=q(LEA2 * 1.62), width=10)
    return im.resize((w, h), Image.LANCZOS)
put('hwrap', wrap_tex(200, 88), 796, 306)
put('white', Image.new('RGB', (32, 32), (255, 255, 255)), 990, 990)
def uvr(n, u, v): x, y, w, h = RECT[n]; return np.stack([(x + np.clip(u * w, 5, w - 5)) / S, (y + np.clip(v * h, 5, h - 5)) / S], -1)   # ирмэгээс 5 пиксел дотогш: жижгэрүүлсэн зурагт хөрш өнгө орохгүй
WHITE = A([1006 / S, 1006 / S])

# ---------- торны хэрэгсэл
M = {}; CUR = 'body'   # body: толгой, сэлэм (үргэлж харагдана), deel: цэнхэр хувцас, har: хар сүүдрийн хувцас
def add(V, F, col, bone, mesh=None, uv=None, shade=1.0, out=None, ol=1.0, skin=0.0, sn=None):
    """col: (3,) эсвэл (n,3); bone: нэр эсвэл [(нэр, жин(n))]; shade: 1 бүтэн сүүдэр, 0 сүүдэргүй
    ol: хар хүрээний зузаан (0 хүрээгүй), skin: 1 бол арьсны дулаан сүүдэр, sn: сүүдэр бодох зөөлөн нормаль (үс, үслэг, нүүр)"""
    mesh = mesh or CUR; V = np.asarray(V, float); F = np.asarray(F, int); n = len(V)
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

def pipe(C, r, col, bone, n=5, mesh=None, shade=1.0):
    C = A(C, float); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); ref = A([0.13, .3, 1.]); X = np.cross(T, ref); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T); r = np.full(len(C), r) if np.isscalar(r) else r
    V, F, _, _ = loft(C, X, Z, r, r, r, n); add(V, F, col, bone, mesh, shade=shade, out=None)
# ---------- толгой (зургийн пикселээр хэмжээд хувиргана)
U = 1.08e-3; CH = .748   # 1 пиксел, эрүүний өндөр
hp = lambda x, y, z: np.stack([np.asarray(x) * U, CH + np.asarray(y) * U, np.asarray(z) * U - .012], -1)
ys = A([-3, 2, 8, 16, 28, 43, 62, 88, 113, 143, 165, 185, 203, 214, 219.])
wx = curve(ys, [11, 20, 29.5, 39.5, 51, 60, 66, 68.5, 69.5, 70, 68, 61, 45, 25, 2])
zf = curve(ys, [74, 84, 89, 91, 91, 95, 97, 95, 98, 100, 96, 84, 60, 34, 2])
zb = curve(ys, [56, 46, 32, 16, -6, -38, -66, -80, -87, -90, -86, -74, -54, -30, -6])
HAIR = 'kekul'   # үсний засалт. kekul: хажуу, дагзыг хуссан, духан дээр кекүл, чихний ард хоёр сүлжээ (эзний 2026-12-27-ны зураг); 'gezeg': өмнөх сэгсгэр үс, гэзэг, улаан тууз
SHAVE = A((222, 163, 122)) / 255
ZB0 = zb   # Мөнхийн толгой (build_munkh.py) хуучин дагзаа хэрэглэнэ
if HAIR == 'kekul': wx = curve(ys, [11, 20, 29.5, 39.5, 51, 60, 66, 69, 78, 84, 80, 69, 50, 30, 2]); zb = curve(ys, [56, 46, 32, 16, -6, -38, -66, -82, -90, -93, -88, -75, -54, -32, -6])   # хуссан гавал дээгүүрээ өргөн
NOSE = 17; EAR = 1.; EARX = 0.
def head():
    yy = np.unique(np.r_[[-3, 0, 4, 9, 15], np.linspace(22, 50, 6), np.linspace(50, 104, 14), np.linspace(114, 219, 8 if HAIR != 'kekul' else 13)]); n = 44; V = []
    t = np.arange(n) / n * 2 * np.pi
    for y in yy:
        c0 = min(20., (zf(y) + zb(y)) / 2 + 8); ex = 2.12 + .25 * np.exp(-((y - 88) / 26) ** 2) if y < 170 else 2.0
        c, s = np.cos(t), np.sin(t); x = np.sign(c) * abs(c) ** (2 / ex) * wx(y); z = np.sign(s) * abs(s) ** (2 / ex); z = c0 + np.where(z > 0, z * (zf(y) - c0), z * (c0 - zb(y)))
        if y > 0:  # хамар, уруул, нүдний хонхор
            f = np.where(s > 0, 1, 0); z = z + f * (NOSE * np.exp(-(x / 9.5) ** 2 - ((y - 60) / np.where(y > 60, 15, 7)) ** 2) + 5 * np.exp(-(x / 8) ** 2 - ((y - 82) / 14) ** 2) + 4 * np.exp(-(x / 20) ** 2 - ((y - 40) / 7) ** 2) + 3 * np.exp(-(x / 40) ** 2 - ((y - 116) / 10) ** 2) - 4 * np.exp(-((abs(x) - 34) / 18) ** 2 - ((y - 88) / 12) ** 2))
        V.append(np.stack([x, np.full(n, y), z], -1))
    P = np.concatenate(V); F = grid(len(yy), n); o = len(P); P = np.r_[P, [[0, -3.2, 66], [0, 220, 4]]]
    j = np.arange(n); F = np.r_[F, np.c_[(len(yy) - 1) * n + j, (len(yy) - 1) * n + (j + 1) % n, np.full(n, o + 1)], np.c_[(j + 1) % n, j, np.full(n, o)]]
    px, py = P[:, 0] + 156, 253 - P[:, 1]; u = (px - FBOX[0]) / (FBOX[2] - FBOX[0]); v = (py - FBOX[1]) / (FBOX[3] - FBOX[1])
    SNH = (P - A([0, 78, -30])) * A([1., .55, 1.05]) + A([0, 34, 26]); neck = smooth(-P[:, 1], -16, 2)[:, None]; uv = np.stack([u, v], -1); bald = np.zeros((len(P), 1))
    if HAIR == 'kekul': bald = (smooth(P[:, 1], np.interp(P[:, 2], [-40, 0], [6, 84]), np.interp(P[:, 2], [-40, 0], [24, 112])) * smooth(-(P[:, 2] - np.interp(P[:, 1], [90, 130, 160, 195, 220], [14, 22, 34, 48, 60])), -7, 7))[:, None]
    fr = (P[F][:, :, 2] > 14).all(1)   # нүүрний UV: 0..1 = FBOX, build_face.py-ийн суурь зураг
    add(hp(*P.T), F[fr], SKIN * (1 - bald) + SHAVE * bald, 'head', mesh='face', uv=uv, shade=.42, out=hp(0, 100, 0), skin=1, sn=SNH, ol=1. * (P[:, 1] > 5)); add(hp(*P.T), F[~fr], (SKIN * (1 - bald) + SHAVE * bald) * (1 - neck) + SKIN2 * neck, 'head', shade=.42, out=hp(0, 100, 0), skin=1, sn=SNH, ol=1. * (P[:, 1] > 5))
    # эрүүний тасралтгүй хар зураас: чихний доороос эрүү хүртэл (зургийнх шиг)
    L_ = []
    for q in np.linspace(0, 1, 21):
        y = 46 * (1 - q) ** 2.7 - 1.8; c0 = min(20., (zf(y) + zb(y)) / 2 + 8); g = (-.10 + 1.10 * q ** 1.7) if HAIR != 'kekul' else (-.42 + 1.42 * q ** 1.30); ex = 2.12; L_.append(hp(wx(y) * max(0, 1 - abs(g) ** ex) ** (1 / ex) * 1.005, y, c0 + (zf(y) - c0) * g))
    L_ = A(L_); L_ = np.r_[L_, mirror(L_[:-1])[::-1]]; kk = np.linspace(0, 1, len(L_)); pipe(L_, .0004 + .0013 * smooth(np.minimum(kk, 1 - kk), 0, .18), A((.13, .07, .06)), 'head'); M[CUR][-1][7][:, 0] = 0
    for s in (1, -1):  # чих
        if HAIR == 'kekul':
            a = np.radians(24) * s; rot = A([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
            def lobe(r, x, y, z, col, ol, n=26, m=18): V, F = ball((0, 0, 0), r, n, m, rot); V[:, 1] *= 1 + .1 * np.sign(V[:, 1]); add(hp(V[:, 0] + x * s, V[:, 1] + y, V[:, 2] + z), F, col, 'head', shade=.7, out=hp(x * s, y, z), skin=1, ol=ol)
            lobe((10, 29, 20), 77, 72, -14, SKIN, 1.); lobe((7, 20, 12.5), 83, 76, -12.5, SKIN2 * .96, 0); lobe((7, 13, 8), 83.5, 70, -17, SKIN * .97, 0, 20, 14); lobe((6, 7, 6), 81, 66, -2, SKIN, 0, 16, 12)
        else:
            a = np.radians(24) * s; rot = A([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); 
            V, F = ball((0, 0, 0), (9, 30 * EAR, 20 * EAR), 26, 18, rot); V[:, 1] *= 1 + .1 * np.sign(V[:, 1]); add(hp(V[:, 0] + (76 + EARX) * s, V[:, 1] + 72, V[:, 2] - 14), F, SKIN, 'head', shade=.7, out=hp((76 + EARX) * s, 72, -14), skin=1)
            V, F = ball((0, 0, 0), (6.5, 20, 12), 18, 13, rot); add(hp(V[:, 0] + (80.5 + EARX) * s, V[:, 1] + 75, V[:, 2] - 11), F, SKIN2 * .93, 'head', shade=.7, out=hp((80.5 + EARX) * s, 75, -11), skin=1, ol=0)
            V, F = ball((0, 0, 0), (6, 9, 6), 12, 9, rot); add(hp(V[:, 0] + (82.5 + EARX) * s, V[:, 1] + 70, V[:, 2] - 8), F, SKIN * .97, 'head', shade=.7, out=hp((82.5 + EARX) * s, 70, -8), skin=1, ol=0)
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
    """эзний олон талын зургаар: духны дээрх эргүүлгээс хойш самнасан, үзүүр нь дээш эргэсэн зузаан эвэр шиг боодлууд. az 0 урд, 90 хажуу, 180 ард; өндөр эрүүнээс, пикселээр"""
    ctr = hp(*(HC + A([0, -10, 0]))); rng = np.random.RandomState(4)
    V, F = ball((0, 0, 0), (1, 1, 1), 30, 20); P = HC + V * HR * A([.99, 1.0, 1.0]); c = P[F].mean(1); hide = ((c[:, 2] > 22) & (c[:, 1] < 158 - .12 * np.abs(c[:, 0]))) | ((c[:, 1] < 112) & (c[:, 2] > -14)); add(hp(*P.T), F[~hide], HD * .95, 'head', out=ctr, shade=.8, ol=0, sn=hp(*P.T) - ctr)
    pr = lambda k: (.50 + .50 * np.sin(np.clip(k / .40, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 1.8, 0, 1) ** .92 + .003
    def tip(az, y, R): a = np.radians(az); return A([np.sin(a) * R, y, HC[2] + np.cos(a) * R])
    def horn(r0, mid, t, dip, w, tex='hair', c=1.0, th=.46, m=13, n=8, ol=(.35, 1.0), soft=.62):
        """r0: угийн (az, el), mid: гавал дээрх завсрын [(az, el, r)], t: үзүүр (az, өндөр, радиус), dip: үзүүрийн өмнөх хотгор"""
        q = [S_(*r0, .99)] + [S_(*a) for a in mid]; e = tip(*t); d = e - q[-1]; h = d * A([1, 0, 1]); q += [q[-1] + d * .60 - A([0, dip, 0]) + h * .06, e]
        strand([hp(*a) for a in q], w * U, 'head', ctr, tex=tex, c=c, th=th, m=m, n=n, ol=ol, soft=soft, prof=pr)
    def SH(az, y, r):   # гавлын гадаргуу дээрх цэг: өнцөг, өндөр, r зузаан
        f = np.sqrt(max(.30, 1 - ((y - HC[1]) / HR[1]) ** 2)); a = np.radians(az); return A([np.sin(a) * HR[0] * f * r, y, HC[2] + np.cos(a) * HR[2] * f * r])
    def sweep(sd, az, y, R, w, sw, dip, tex='hair2', c=1.0, up=1.0):
        """урдаас хойш самнасан боодол: угаасаа sw градус эргэж ирээд үзүүр нь гадагш, дээш эргэнэ"""
        y += rng.uniform(-4, 4); R *= 1 + rng.uniform(-.04, .04); a0 = az - sw; e = tip(sd * az, y, R)
        g = [SH(sd * a0, min(y + 88 * up, 221), .99), SH(sd * (a0 + sw * .38), min(y + 50 * up, 210), 1.10), SH(sd * (a0 + sw * .74), y + 4 * up, 1.17)]; d = e - g[-1]; g += [g[-1] + d * .50 - A([0, dip * .55, 0]), e]
        strand([hp(*q) for q in g], w * 1.14 * U, 'head', ctr, tex=tex, c=c, th=.46, m=14, n=8, ol=(.35, 1.0), soft=.62, prof=pr)
    for sd in (1, -1):
        for az, y, R, w in [(128, 14, 106, 24), (146, 2, 112, 26), (170, -6, 100, 26)]: sweep(sd, az, y, R, w, 20 if az < 130 else 26, 8, up=.8)
        for az, y, R, w in [(118, 60, 140, 27), (128, 48, 152, 31), (155, 40, 172, 32), (177, 26, 140, 28)]: sweep(sd, az, y, R, w, 24 if az < 120 else 44, 20)
        for az, y, R, w in [(96, 130, 152, 30), (116, 114, 172, 35), (142, 104, 190, 37), (166, 92, 184, 34)]: sweep(sd, az, y, R, w, 62, 26, c=1.10)
        for az, y, R, w in [(158, 164, 182, 35), (128, 186, 186, 38), (90, 184, 156, 35)]: sweep(sd, az, y, R, w, 74, 30, 'hair')
        a_ = lambda q: sd * q
        for az, y, R, w in [(118, 252, 158, 33), (84, 250, 128, 31)]: horn((a_(az - 64), 58), [(a_(az - 34), 58, 1.13)], (a_(az), y, R), 12, w, th=.5)
        # чихний дээгүүрх дотоод давхарга
        sweep(sd, 114, 152, 128, 29, 78, 12, 'hair', .97)
        strand([hp(*q) for q in [(sd * 70, 146, 28), (sd * 78, 116, 30), (sd * 76, 88, 25), (sd * 70, 56, 20)]], 15 * U, 'head', ctr, nr=(sd, 0, .3), tex='hair2', th=.35, m=8, n=8, ol=(.3, .9), prof=pr)
    # духны үс: эргүүлэг (түүний зүүн тал руу бага зэрэг) дээрээс зүүн тийш том долгио, баруун тийш хоёр
    horn((12, 54), [(-22, 46, 1.20), (-50, 30, 1.22)], (-78, 112, 116), 8, 35); horn((12, 52), [(-12, 38, 1.20), (-30, 22, 1.19)], (-45, 106, 116), 5, 32); horn((10, 50), [(-3, 34, 1.19), (-11, 18, 1.17)], (-19, 114, 116), 3, 24)
    horn((12, 54), [(38, 45, 1.20), (62, 30, 1.22)], (84, 108, 116), 8, 33); horn((12, 52), [(28, 38, 1.19), (42, 22, 1.19)], (54, 108, 116), 5, 28)
    # оройн эвэрнүүд: урд жижиг, дараа нь том хойш
    horn((14, 50), [(12, 66, 1.13)], (26, 262, 66), 0, 24, th=.6); horn((4, 50), [(-16, 64, 1.13)], (-42, 266, 78), 2, 27, th=.55)
    horn((16, 52), [(46, 68, 1.12)], (78, 272, 76), 3, 28, th=.5); horn((0, 52), [(-44, 70, 1.12)], (-86, 276, 84), 3, 30, th=.5)
if HAIR == 'gezeg': hair()
def ponytail():
    t = TIE; ax = A((0, .75, -.66)); V, F, _, _ = ring(t, ax, .024, .009, .014, 18); add(V, F, GOLD, 'head')
    V, F, _, _ = ring(t - ax * .018, ax, .027, .009, .009, 18); add(V, F, RED, 'head')
    o = t + ax * .012
    ctr = t + A((0, -.05, -.05))
    up_ = lambda V, k: [('head', 1 - k * .7), ('tail1', k * .7)]
    def dn_(V, k): d = np.linalg.norm(V - t, axis=1); w1 = 1 - smooth(d, .05, .14); w3 = smooth(d, .13, .23); return [('tail1', w1 + 1e-6), ('tail2', (1 - w1) * (1 - w3) + 1e-6), ('tail3', w3)]
    pr = lambda k: (.40 + .60 * np.sin(np.clip(k / .92, 0, 1) * np.pi)) * np.clip(1 - k ** 2.4, 0, 1) ** .9 + .003
    # уях цагирагнаас дээш задарсан богино үс
    for x, y, z, w, tx in [(-.104, .044, -.018, .030, 'hair2'), (.104, .040, -.022, .030, 'hair2'), (-.084, .088, -.060, .032, 'hair'), (.086, .082, -.064, .032, 'hair'), (-.036, .100, -.106, .034, 'hair'), (.040, .094, -.112, .034, 'hair'), (-.052, .112, .006, .030, 'hair'), (.050, .118, .000, .030, 'hair'), (.0, .104, .044, .028, 'hair')]:
        a = A((x, y, z)); dr = a * A([1, 0, 1]); dr = dr / (np.linalg.norm(dr) + 1e-6); strand([o - ax * .012, o + ax * .022 + a * A((.42, .28, .42)), o + a * A((.80, .62, .80)) + dr * .004, o + a * A((1.0, .96, 1.0))], w, up_, ctr, tex=tx, prof=lambda k: (.45 + .55 * np.sin(np.clip(k / .62, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 2.7, 0, 1) ** .85 + .003, th=.50, m=12, n=8, ol=(.45, 1.))
    # унжсан урт гэзэг
    for x, y, z, w, tx, L2 in [(0, -.225, -.100, .034, 'hair2', .118), (-.046, -.170, -.108, .029, 'hair2', .12), (.046, -.182, -.110, .029, 'hair2', .12), (-.022, -.196, -.150, .031, 'hair', .150), (.024, -.206, -.146, .031, 'hair', .148), (.0, -.150, -.172, .030, 'hair', .162), (-.066, -.112, -.128, .022, 'hair', .13), (.066, -.120, -.126, .022, 'hair', .13)]:
        strand([o + ax * .004, o + ax * .040 + A((x * .5, 0, -.022)), t + A((x * 1.15, -.030, -L2)), t + A((x * 1.2, y * .58, -L2 - .002)), t + A((x * 1.45, y - .012, z - .040))], w * 1.42, dn_, ctr, tex=tx, prof=pr, th=.50, m=13, n=8, ol=(.4, .9))
    for s, L_ in ((-1, 1.0), (1, .86)):  # улаан тууз
        P = [t - ax * .012 + A((0, 0, -.012)), t + A((s * .045, .01, -.05)), t + A((s * .075, -.05, -.085)), t + A((s * .098, -.125 * L_, -.10))]
        k = np.linspace(0, 1, 14); C = bez(P, k); w = .012 + .024 * k ** .8; T_ = np.gradient(C, axis=0); T_ /= np.linalg.norm(T_, axis=1, keepdims=True); X = np.cross(T_, A((s * .35, 0.2, -1.))); X /= np.linalg.norm(X, axis=1, keepdims=True); Z = np.cross(X, T_); C = C + Z * (np.sin(k * 8) * .012)[:, None]
        V, F, a, kk = loft(C, X, Z, w, np.full(14, .0028), np.full(14, .0028), 8, 2.6); q = smooth(kk, .3, .7); add(V, F, RED * (1 - .22 * np.sin(kk * 9)[:, None] ** 2), [('rib1', 1 - q), ('rib2', q + 1e-6)])
        V, F = ball(t - ax * .016 + A((s * .017, .002, -.022)), (.017, .012, .011), 12, 8); add(V, F, RED, 'head', out=t - ax * .016 + A((s * .017, .002, -.022)))
if HAIR == 'gezeg': ponytail()

def kekul():
    """духан дээрх кекүл: оройноос эхэлж урагш унжаад нэг үзүүрт нийлнэ; чихний дээгүүр богино үс, чихний араас мөр хүртэл сүлжээ, мөнгөн боолт"""
    ctr = hp(0, 150, 10); rng = np.random.RandomState(7); px = lambda L: [hp(*map(float, q)) for q in L]; T1 = A([.86, .86, .95])
    top = lambda k: (.34 + .66 * np.sin(np.clip(k / .52, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 3.0, 0, 1) ** .8 + .003
    # дотор тал нь: завсраар арьс цухуйлгахгүй бөөн
    k = np.linspace(0, 1, 9); C = A(px([(0, 212, -6), (0, 213, 24), (0, 206, 54), (0, 192, 80), (0, 172, 98), (0, 153, 105), (0, 138, 106), (0, 127, 105), (0, 119, 104)])); T = np.gradient(C, axis=0); T /= np.linalg.norm(T, axis=1, keepdims=True); X = np.tile(A([1., 0, 0]), (9, 1)); w = A([6, 24, 35, 40, 38, 31, 21, 11, 3]) * U; V, F, t, _ = loft(C, X, np.cross(X, T), w, A([4, 12, 17, 19, 17, 13, 9, 6, 2]) * U, A([4, 12, 17, 19, 17, 13, 9, 6, 2]) * U, 16); add(V, F, HB * .62, 'head', sn=V - ctr, ol=0)
    def lk(L, w, tex='hair', c=1., th=.36, m=14, soft=.60, ol=(.35, 1.)): strand(px(L), w * U, 'head', ctr, tex=tex, c=T1 * c, th=th, m=m, n=8, ol=ol, soft=soft, prof=top)
    for sd in (1, -1):
        lk([(sd * 5, 212, -14), (sd * 26, 211, 24), (sd * 41, 196, 54), (sd * 45, 174, 76), (sd * 41, 149, 87)], 19, 'hair2')      # захын богино, салаа үзүүртэй
        lk([(sd * 4, 217, -12), (sd * 21, 222, 28), (sd * 34, 211, 66), (sd * 36, 182, 96), (sd * 24, 134, 103)], 20, c=.96)
        lk([(sd * 2, 219, -10), (sd * 11, 229, 30), (sd * 17, 220, 75), (sd * 18, 187, 112), (sd * 8, 120, 110)], 19)
    lk([(0, 220, -10), (-3, 232, 34), (-2, 226, 82), (1, 189, 118), (0, 111, 111)], 16, c=1.05)
    # чихний дээгүүр, урдуур богино үс
    sp = lambda k: (.70 + .30 * np.sin(np.clip(k / .4, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 3.2, 0, 1) ** .8 + .003
    for sd in (1, -1):
        q = lambda L: [hp(sd * x, y, z) for x, y, z in L]; E = lambda L, w, c=1., th=.32, tex='hair2', ol=(.3, .9), m=9, n=6, soft=.6: strand(q(L), w * U, 'head', ctr, nr=(sd, .05, 0), tex=tex, c=T1 * c, th=th, m=m, n=n, ol=ol, soft=soft, prof=sp)
        E([(83, 126, 4), (81, 106, 10), (77, 84, 14), (70.5, 56, 21)], 16)                                      # сахал үс
        E([(81, 122, 20), (84, 124, 2), (85, 118, -20), (85, 100, -38), (84, 82, -44)], 15, 1.04, .42, m=12, n=8)  # чихний дээгүүр хойш
        for z, y, dz in [(17, 122, 5), (7, 127, 3), (-4, 129, 1), (-15, 128, -3), (-26, 122, -6)]: E([(82, y - 12, z), (85, y, z + dz * .5), (85.5, y + 13 + rng.uniform(-2, 3), z + dz)], 7, .95, m=6)   # богино ирмэг
        # сүлжээ: зөрж давхарласан гогцоо
        bn = lambda V: (lambda a: [('brL1' if sd > 0 else 'brR1', 1 - a + 1e-6), ('brL2' if sd > 0 else 'brR2', a)])(smooth(-V[:, 1], -.800, -.748))
        path = lambda f: A([np.interp(f, [0, .3, .7, 1], [88, 97, 98, 94]), 108 - 70 * f, np.interp(f, [0, .4, 1], [-40, -41, -30])])
        N_ = 5
        for i in range(N_):
            f = (i + .35) / N_; w = np.interp(f, [0, .35, 1], [13, 13, 9.5])
            for a in (1, -1):
                c_ = path(min(1, f + (.5 / N_ if a < 0 else 0))) + A([a * w * .30 * sd, 0, a * w * .42]); an = np.radians(38 * a); rx = A([[1, 0, 0], [0, np.cos(an), -np.sin(an)], [0, np.sin(an), np.cos(an)]]); V, F = ball((0, 0, 0), (w * .74, w * .98, w * .62), 14, 11, rx); W_ = hp(V[:, 0] * 1. + c_[0] * sd, V[:, 1] + c_[1], V[:, 2] + c_[2]); u = np.arctan2(V @ rx[:, 0], V @ rx[:, 2]) / np.pi * .5 + .5; add(W_, F, T1 * .92, bn(W_), uv=uvr('hair', u, .5 - (V @ rx[:, 1]) / (w * 2.3)), out=hp(c_[0] * sd, c_[1], c_[2]), ol=.8, shade=.8)
        # боолт, үзүүрийн сэвлэг
        o, e = hp(94 * sd, 39, -30), hp(95 * sd, 17, -29); b2 = 'brL2' if sd > 0 else 'brR2'; pr = curve([0, .10, .22, .30, .70, .78, .90, 1], [10.6, 12.2, 12.2, 11.0, 11.0, 12.2, 12.2, 10.6]); V, F, t, k = tube(o, e, 0, 0, 22, 12, lambda k: pr(k) * U); eng = (np.sin(t * 7) > .55) * (np.abs(k - .5) < .20); add(V, F, SIL_ * (1 - .50 * eng - .34 * (np.exp(-((k - .27) / .05) ** 2) + np.exp(-((k - .73) / .05) ** 2)))[:, None], b2, shade=.6, ol=.9)
        tl = lambda k: (.42 + .58 * np.sin(np.clip(k / .55, 0, 1) * np.pi / 2)) * np.clip(1 - k ** 2.4, 0, 1) ** .9 + .003; c2 = hp(95 * sd, -4, -31)
        for dx, dz, L_, w in [(0, 0, -39, 13), (7, 5, -28, 9), (-7, 4, -30, 9), (3, -8, -33, 9)]: strand([hp((95 + dx * .3) * sd, 21, -30 + dz * .3), hp((96 + dx) * sd, 7, -31 + dz), hp((96 + dx) * sd, -11, -32 + dz), hp((96 + dx * .2) * sd, L_, -34 + dz * .3)], w * U, b2, c2, nr=(.6 * sd, 0, 1), tex='hair', c=T1, th=.80, m=9, n=8, ol=(.4, 1.), soft=.5, prof=tl)
SIL_ = A((196, 190, 188)) / 255
if HAIR == 'kekul': kekul()

# ---------- дээл
CUR = 'deel'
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
        if not flip: x = M[CUR][-1]; M[CUR][-1] = (x[0], -x[1] if (x[1] * ((x[0] - ctr) * A([1, 0, 1]))).sum() > 0 else x[1]) + x[2:6] + (F,) + x[7:]
    E_ = np.r_[cp(np.full(6, a[0]), np.linspace(-.25, 1, 6), 0), cp(a, 1., 0)[1:-1], cp(np.full(6, a[-1]), np.linspace(1, -.25, 6), 0)]; pipe(E_, .0062, GOLD, 'chest')
def closed(C, rr, rh):   # битүү цагираг: хажуу тийш rr, дээш rh зузаан
    n = len(C); k = 6; c = C.mean(0); o = (C - c) * A([1, 0, 1]); o /= np.linalg.norm(o, axis=1, keepdims=True); t = np.arange(k) / k * 2 * np.pi; V = (C[:, None] + o[:, None] * (np.cos(t) * rr)[None, :, None] + A([0, 1, 0]) * (np.sin(t) * rh)[None, :, None]).reshape(-1, 3)
    i, j = np.meshgrid(np.arange(n), np.arange(k), indexing='ij'); i, j = i.ravel(), j.ravel(); a, b, c_, d = i * k + j, i * k + (j + 1) % k, (i + 1) % n * k + j, (i + 1) % n * k + (j + 1) % k; return V, np.r_[np.c_[a, b, c_], np.c_[b, d, c_]], None, None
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
def hand(form, st=5.0):
    # орон нутгийн тэнхлэг: -y хурууны зүг, +x эрхий хуруу руу (урагш), +z гарын ар
    g = np.arange(-56, 57, st); h = np.arange(-112, 26, st); X, Y, Z = np.meshgrid(g, h, g, indexing='ij'); P = np.stack([X, Y, Z], -1)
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
    V = V * st + A([-56, -112, -56]); x = V[:, 0] / np.interp(V[:, 1], [-95, -50], [1.7, 1]) if form == 2 else V[:, 0]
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
        nn = M[CUR][-1][1]; I = V - nn * .0045; add(I, F, DBLUE * .8, W, out=ctr); x = M[CUR].pop(); M[CUR].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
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

# ---------- хар сүүдрийн хувцас
CUR = 'har'
def two(V, m, n, W, uv=None, col=1., inner=BLK2 * .8, ctr=(0, .3, 0), t=.004, edge=BLK2, shade=.85, close=True, ol=1.):
    """нимгэн даавуу (m мөр, n багана): гадна тал, дотор тал, ирмэг. W: [(яс, жин)]"""
    F = grid(m, n, False); add(V, F, col, W, uv=uv, out=ctr, shade=shade, ol=ol); nn = M[CUR][-1][1]; I = V - nn * t; add(I, F, inner, W, out=ctr); x = M[CUR].pop(); M[CUR].append((x[0], -x[1]) + x[2:6] + (x[6][:, ::-1],) + x[7:])
    E_ = np.r_[np.arange(m) * n, (m - 1) * n + np.arange(1, n), (np.arange(m)[::-1] * n + n - 1)[1:]]; add(np.r_[V[E_], I[E_]], grid(2, len(E_), False), edge, [(b, np.tile(np.broadcast_to(w, len(V))[E_], 2)) for b, w in W], out=ctr)
def har_torso():
    y = np.linspace(.440, .712, 12); k = A([.440, .458, .49, .54, .60, .645, .672, .692, .704, .712]); rx = curve(k, [.098, .100, .102, .106, .111, .112, .104, .080, .058, .046])(y); zF = curve(k, [.070, .073, .077, .082, .083, .077, .069, .058, .050, .044])(y); zB = curve(k, [.066, .068, .070, .074, .076, .073, .067, .056, .048, .042])(y)
    m = len(y); P = np.c_[np.zeros(m), y, np.full(m, -.004)]; V, F, t, K = loft(P, np.tile(A([1., 0, 0]), (m, 1)), np.tile(A([0, 0, 1.]), (m, 1)), rx, zF, zB, 40, 2.35); c = V[F].mean(1)[:, 2] >= -.004; q = smooth(V[:, 1], .47, .54); W = [('belly', 1 - q + 1e-6), ('chest', q)]
    add(V, F[c], 1., W, uv=uvr('hd', (V[:, 0] / 1.02e-3 + 109) / 230, 1 - (V[:, 1] - .452) / .280), out=(0, .58, 0), shade=.85); add(V, F[~c], BLK, W, out=(0, .58, 0), shade=.85)
har_torso()
def har_arm(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = [J[x + 'L'] * 1. for x in ('uarm', 'farm', 'hand')]; d = (b - a) / np.linalg.norm(b - a); ref = (0, 0, 1); top = a - d * .030; L_ = np.linalg.norm(b - a) + .030 + .020; bot = top + d * L_
    pr = curve([0, .1, .25, .5, .72, .88, 1], [.012, .035, .0445, .0455, .050, .0475, .038]); V, F, t, k = tube(top, bot, 0, 0, 28, 14, pr, ref, .95); w = smooth(k, .0, .28); f = smooth(k, .82, .99); fold = np.exp(-((k - .90 - .03 * np.sin(t * 3)) / .035) ** 2) + .8 * np.exp(-((k - .62 - .05 * np.sin(t * 2 + 1)) / .03) ** 2) * (np.sin(t * 2) > 0)
    add(V * m, F, BLK * (1 - .30 * fold)[:, None], [('uarm' + S_, (.02 + .98 * w) * (1 - f) + 1e-6), ('chest', 1 - w + 1e-6), ('farm' + S_, f)], out=(top + bot) / 2 * m)
    e = (c - b) / np.linalg.norm(c - b); b0 = b + e * .004; L2 = np.linalg.norm(c - b0); ro = curve([0, .04, .10, .13, .45, .50, .55, .80, .84, .92, 1.], [.0465, .0478, .0468, .0430, .0395, .0410, .0374, .0348, .0364, .0364, .0345]); V, F, t, k = tube(b0, c, 0, 0, 26, 17, ro, ref, .98)
    add(V * m, F, np.where(((k < .11) | (k > .82))[:, None], LEA3 * .92, LEA) * (1 - .34 * (np.exp(-((k - .125) / .02) ** 2) + np.exp(-((k - .53) / .025) ** 2) + np.exp(-((k - .815) / .02) ** 2)))[:, None], 'farm' + S_)
    x = np.cross(e, A(ref, float)); x /= np.linalg.norm(x); z = np.cross(x, e)
    for q, an in ((.29, 35), (.29, 100), (.29, 165), (.68, 60), (.68, 135)):   # мөнгөн хадаас
        an = np.radians(an); n_ = np.cos(an) * (x if x[0] > 0 else -x) + np.sin(an) * (z if z[2] > 0 else -z); p = b0 + (c - b0) * q + n_ * float(ro(q)); V, F = ball(p, (.0068,) * 3, 9, 7); add(V * m, F, SIL, 'farm' + S_, out=p * m, ol=.7)
    V, F, _, _ = tube(c - e * .010, c + e * .016, .030, .031, 16, 4); add(V * m, F, BLK2 * 1.3, 'hand' + S_)
for s in (1, -1): har_arm(s)
def har_belt():
    y0 = .456; m = 11; k = np.linspace(0, 1, m); y = y0 - .034 + .068 * k; bulge = .0095 + .0035 * ((k < .22) | (k > .78)); P = np.c_[np.zeros(m), y, np.full(m, -.004)]; X = np.tile(A([1., 0, 0]), (m, 1)); Z = np.tile(A([0, 0, 1.]), (m, 1)); W = [('pelvis', .5), ('belly', .5)]
    V, F, t, K = loft(P, X, Z, .103 + bulge, .077 + bulge, .073 + bulge, 44, 2.3); rim = (K < .25) | (K > .75); gap = np.exp(-((K - .25) / .05) ** 2) + np.exp(-((K - .75) / .05) ** 2); add(V, F, np.where(rim[:, None], LEA3 * .88, LEA * .92) * (1 - .40 * gap)[:, None], W)
    for an in (28, 56, 124, 152, 200, 235, 305, 340):
        an = np.radians(an); c_, s_ = np.cos(an), np.sin(an); p = A([np.sign(c_) * abs(c_) ** (2 / 2.3) * .113, y0, np.sign(s_) * abs(s_) ** (2 / 2.3) * (.087 if s_ > 0 else .083) - .004]); V, F = ball(p, (.0068,) * 3, 9, 7); add(V, F, SIL, W, out=p, ol=.7)
    # тэврүү: мөнгөн хүрээ, дотор нь цэцэг
    o = A([0, y0, .084]); n = 32; t = np.arange(n) / n * 2 * np.pi; V = []; U_ = []
    for rr, zz in [(0, .013), (.55, .013), (.74, .009), (.80, .014), (.92, .015), (1., .009), (1., -.006)]: V.append(o + np.stack([np.cos(t) * rr * .041, np.sin(t) * rr * .041, np.full(n, zz)], -1)); r_ = rr * .455 if rr < .95 else .44; U_.append(uvr('buckle', .5 + np.cos(t) * r_, .5 - np.sin(t) * r_))
    add(np.concatenate(V), grid(7, n), 1., W, uv=np.concatenate(U_), out=o - A([0, 0, .02]), shade=.5)
    # унжсан арьсан сур
    for x, L_, w, z in [(.030, .135, .0165, .010)]:
        k = np.linspace(0, 1, 8); C = np.c_[x + .012 * k, y0 - .02 - L_ * k, .088 + z + .052 * k]; V, F, t, kk = loft(C, np.tile(A([1., 0, 0]), (8, 1)), np.tile(A([0, .25, 1.]), (8, 1)), w * (1 - .35 * (k > .98)), np.full(8, .004), np.full(8, .004), 10, 3.2); q = smooth(kk, .4, .8); add(V, F, LEA * np.where(np.abs(np.cos(t)) > .8, 1.25, .95)[:, None], [('sash1', 1 - q + 1e-6), ('sash2', q)])
    for a_, L_ in ((-28, .045), (208, .045), (250, .05), (290, .05)):   # богино сурнууд
        a_ = np.radians(a_); p = A([np.cos(a_) * .109, y0 - .026, np.sin(a_) * .079 - .004]); nr = A([np.cos(a_), 0, np.sin(a_)]); sd = np.cross((0, 1, 0), nr); k = np.linspace(0, 1, 4); C = p + np.outer(k, A([0, -L_, 0]) + nr * L_ * .30); V, F, t, kk = loft(C, np.tile(sd, (4, 1)), np.tile(nr, (4, 1)), np.full(4, .011), np.full(4, .003), np.full(4, .003), 8, 3); add(V, F, LEA * .9, 'pelvis')
har_belt()
def har_skirt():
    y1 = .452; m = 8
    def panel(ac, wt, wb, bone, rt, rb, z1, tex, y0, sag=.012, n=10, tilt=0., push=0.):
        v = np.linspace(0, 1, m); u = np.linspace(0, 1, n); V = np.zeros((m, n, 3))
        for i, q in enumerate(v): a = ac + np.radians(wt + (wb - wt) * q) * (1 - 2 * u); r = rt + (rb - rt) * q ** 1.12 + push * q; z2 = .72 + (z1 - .72) * smooth(q, 0, .5); w = .0035 * np.sin(u * np.pi * (5 if tex == 'hback' else 3)) * q; V[i] = np.stack([np.cos(a) * (r + w), y1 + (y0 + tilt * (2 * u - 1) - y1) * q + sag * q * (2 * u - 1) ** 2, np.sin(a) * (r * z2 + w) - .004], -1)
        vv, uu = np.meshgrid(v, u, indexing='ij'); q = np.repeat(smooth(v, 0, .35), n); two(V.reshape(-1, 3), m, n, [(bone, q + 1e-6), ('pelvis', 1 - q)], uv=uvr(tex, 1 - uu.ravel(), vv.ravel()), inner=UMD * .55)
    pi = np.pi
    panel(-pi / 2, 66, 54, 'skB', .099, .186, .86, 'hback', .172, n=16); panel(0, 50, 42, 'skL', .100, .172, .88, 'hflap', .198); panel(pi, 50, 42, 'skR', .100, .172, .88, 'hflap', .198)
    # урд хоёр хавтас: голоороо онгорхой, доош тэлнэ
    panel(np.radians(59), 31, 29, 'skF', .100, .182, .86, 'hflap', .222, tilt=-.006, push=.003); panel(np.radians(122), 32, 28, 'skF', .100, .182, .86, 'hflap', .222, tilt=.006, push=.003)
har_skirt()
def har_leg(s):
    S_ = 'L' if s > 0 else 'R'; m = A([s, 1, 1]); a, b, c = J['thighL'], J['shinL'], J['footL']; X = lambda n: np.tile(A([1., 0, 0]), (n, 1)); Z = lambda n: np.tile(A([0, 0, 1.]), (n, 1)); ax = lambda h: np.interp(h, [c[1], b[1], a[1]], [c[0], b[0], a[0]]); az = lambda h: np.interp(h, [c[1], b[1], a[1]], [c[2], b[2], a[2]])
    y = np.linspace(.42, .172, 12); r = curve([.165, .180, .200, .225, .26, .30, .36, .42], [.046, .058, .067, .070, .066, .060, .050, .043])(y); V, F, t, k = loft(np.c_[ax(y) + .004, y, az(y)], X(12), Z(12), r, r * 1.02, r * 1.02, 26); q = smooth(V[:, 1], .20, .27); fold = np.exp(-((V[:, 1] - .196 - .008 * np.sin(t * 3)) / .007) ** 2) + .7 * np.exp(-((V[:, 1] - .240 - .012 * np.sin(t * 2 + 1)) / .006) ** 2) * (np.cos(t * 2) > -.2)
    add(V * m, F, UMD * (1.02 - .28 * fold)[:, None], [('thigh' + S_, q + 1e-6), ('shin' + S_, 1 - q)])
    # ороосон шилбэ
    y = np.linspace(.186, .040, 12); wr = curve([.03, .06, .085, .105, .135, .165, .19], [.038, .040, .0430, .0475, .052, .056, .059]); rr = wr(y) + .0016 * np.sin(y * 170); V, F, t, k = loft(np.c_[ax(y), y, az(y)], X(12), Z(12), rr, rr * 1.05, rr * 1.06, 28, cap=False); nn = lod(28)
    V = V.reshape(12, nn, 3); V = np.concatenate([V, V[:, :1]], 1); uu = np.tile(np.linspace(0, 1, nn + 1), 12); vv = np.repeat(np.linspace(0, 1, 12), nn + 1); V = V.reshape(-1, 3); q = smooth(V[:, 1], .05, .09); add(V * m, grid(12, nn + 1, False), 1., [('shin' + S_, q + 1e-6), ('foot' + S_, 1 - q)], uv=uvr('hwrap', (uu + .25) % 1.0 if False else uu, vv), out=(ax(.11), .11, az(.11)) * m)
    k = np.linspace(0, 1, 5); y = .176 + .030 * k; r = A([.0585, .0635, .0645, .0640, .0585]); V, F, _, _ = loft(np.c_[ax(y), y, az(y)], X(5), Z(5), r, r * 1.05, r * 1.05, 26); add(V * m, F, LEA2 * 1.45, 'shin' + S_)
    # гутлын нүүр, шаргал ул
    z = np.linspace(-.052, .118, 18); f = (z + .052) / .17; w = curve([0, .05, .15, .35, .62, .82, .94, 1], [.014, .036, .045, .048, .057, .056, .044, .016])(f); top = curve([0, .06, .2, .42, .6, .8, .93, 1], [.044, .074, .088, .090, .076, .067, .052, .026])(f); toe = lambda V: np.c_[V[:, 0] + (V[:, 2] - c[2]) * .10, V[:, 1:]]
    V, F, t, k = loft(np.c_[np.full(18, c[0]), np.full(18, .016), z + c[2] + .008], X(18), np.tile(A([0, 1., 0]), (18, 1)), w, top - .016, np.full(18, .006), 22, 2.2); V = toe(V); fz = f[np.minimum((k * 17).round().astype(int), 17)]; add(V * m, F, LEA2 * (1.42 - .36 * np.exp(-((fz - .55) / .03) ** 2) - .30 * np.exp(-((fz - .70) / .025) ** 2))[:, None], 'foot' + S_)
    n = 34; a_ = np.arange(n) / n * 2 * np.pi; zc, xc = np.sin(a_), np.cos(a_); zz_ = .032 + zc * .092; fw = np.interp((zz_ + .06) / .184, [0, .1, .3, .6, .85, 1], [.032, .046, .049, .059, .057, .040]); up = 1 + .75 * smooth(zz_, .040, .115); base = np.stack([c[0] + np.sign(xc) * np.abs(xc) ** .75 * fw, np.zeros(n), zz_ + c[2] + .008], -1); V = np.concatenate([base * A([1, 1, 1]) + np.outer(h * (up if h > .01 else np.ones(n)), A([0, 1, 0])) for h in (0., .004, .015, .021)]); V = toe(V); V[3 * n:, [0, 2]] = V[3 * n:, [0, 2]] * .93 + V[3 * n:, [0, 2]].mean(0) * .07; o = len(V); V = np.r_[V, [V[:n].mean(0)]]; j = np.arange(n); F = np.r_[grid(4, n), np.c_[(j + 1) % n, j, np.full(n, o)]]
    add(V * m, F, np.where((V[:, 1] > .002)[:, None], A((222, 174, 106)) / 255, LEA2), 'foot' + S_, out=(c * A([1, 0, 1]) + A([0, .01, .03])) * m)
for s in (1, -1): har_leg(s)
def cape():
    # мөрний нөмрөг: урдаас (голоороо онгорхой) нуруугаар тойрсон нэг хуудас. th 90 урд, 0 зүүн мөр, -90 нуруу
    n, m = 41, 9; T_ = np.linspace(93, 93 - 366, n); V = np.zeros((m, n, 3)); k = np.linspace(0, 1, m); th = np.radians(T_); sx, sz = np.cos(th), np.sin(th); sg = np.abs(((T_ + 90 + 180) % 360) - 180)   # sg: 0 нурууны гол, 180 урд гол
    yb = np.interp(sg, [0, 28, 60, 90, 130, 172], [.535, .566, .586, .584, .594, .662]); xo = .190; zf = .112; zb = .122; yt = .700
    side = np.abs(sx) ** .9
    for i, q in enumerate(k):
        g = np.sin(q * np.pi / 2) ** .80; rx = .060 + (xo - .060) * g; rz = np.where(sz > 0, .055 + (zf - .055) * g, .060 + (zb - .060) * g)
        X_ = np.sign(sx) * np.abs(sx) ** (2 / 2.25) * rx; Z_ = np.sign(sz) * np.abs(sz) ** (2 / 2.25) * rz - .004; drop = q ** (1.25 + .55 * side); V[i] = np.stack([X_ * (1 + .010 * np.sin(sg / 11) * q), yt + (yb - yt) * drop, Z_ * (1 + .02 * np.sin(sg / 9) * q)], -1)
    V = V.reshape(-1, 3); kk = np.repeat(k, n); s2 = np.tile(sx, m); wL = smooth(s2, .30, .85) * smooth(kk, .12, .62); wR = smooth(-s2, .30, .85) * smooth(kk, .12, .62); wB = .85 * smooth(np.tile(-sz, m), .55, .95) * smooth(kk, .2, 1); W = [('chest', np.clip(1 - wL - wR - wB, 0, 1) + 1e-6), ('capL', wL), ('capR', wR), ('capB', wB)]
    ln = np.tile(np.r_[0, np.cumsum(np.linalg.norm(np.diff(V[-n:], axis=0), axis=1))], m); u = ln / ln[-1]; vv = np.clip(1 - (1 - kk) * 1.55, 0, 1); two(V, m, n, W, uv=uvr('hem', u, vv), ctr=(0, .60, -.004), inner=BLK2 * .75, t=.005)
def cowl():
    # хүзүүний ороолт, ар талдаа нугалсан юүдэн: гурван давхар нугалаа
    n = 44; L_ = lod(n); t = np.arange(n) / n * 2 * np.pi; bk = np.clip(1 - np.abs((np.degrees(t) + 90 + 180) % 360 - 180) / 78, 0, 1); fr = np.clip(np.sin(t), 0, 1); c, s_ = np.cos(t), np.sin(t)
    # (хажуугийн радиус, урд, ард, өндөр, урд уналт, ар уналт)
    def fold(r0, r1, col, seed, th):
        """нэг давхар: r0 дээд дотор ирмэг, r1 доод гадна ирмэг (хажуу, урд, ард радиус, өндөр, урд, ар уналт), th: овойлт"""
        K = [(0., -.3), (.06, .55), (.25, .95), (.50, 1.05), (.75, .95), (.93, .55), (1., -.25), (.90, -.7)]; V = []
        for q, o in K:
            rx, zf, zb, y, df, db = A(r0) + (A(r1) - A(r0)) * q; b = th * o; V.append(np.stack([c * (rx + b), y - df * fr ** 1.5 - db * bk ** 1.25 + .005 * np.sin(t * 3 + seed) + b * .35, np.where(s_ > 0, s_ * (zf + b), s_ * (zb + b)) - .006], -1))
        V = np.concatenate(V); m = len(K); sh = np.repeat([.70, 1.05, 1.22, 1.12, .96, .80, .55, .5], n); cr = 1 - .22 * smooth(np.sin(np.tile(t, m) * 4 + seed + np.repeat(np.arange(m), n) * .8), .70, .95); add(V, grid(m, n), col * (sh * cr)[:, None], 'chest', out=(0, .70, -.006), shade=.75)
        E_ = V[4 * n:5 * n] * .35 + V[5 * n:6 * n] * .65 + A([0, -.002, 0]); V, F, _, _ = closed(E_, .0036, .0034); add(V, F, A((.09, .06, .075)), 'chest', ol=0)
    fold((.088, .080, .082, .712, .036, .040), (.112, .102, .114, .682, .030, .108), BLK * 1.02, 0., .014); fold((.070, .066, .068, .728, .020, .020), (.096, .092, .100, .702, .038, .078), BLK * 1.08, 1.7, .013); fold((.054, .052, .054, .742, .010, .004), (.078, .076, .080, .722, .024, .030), BLK * 1.05, 3.1, .011)
    # босоо зах
    V = []
    for rr, y in [(.046, .712), (.046, .738), (.0485, .744), (.053, .742), (.0555, .732), (.062, .706)]: V.append(np.stack([c * rr * 1.04, y - .008 * fr + .004 * bk, s_ * rr - .008], -1))
    add(np.concatenate(V), grid(6, n), BLK * np.repeat([.45, .55, .95, 1.15, 1.1, .8], n)[:, None], 'chest', out=(0, .70, -.008) if False else None, shade=.75)
cape(); cowl()

# ---------- сэлэм, хуй
CUR = 'body'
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
def palette(n=32, own=True):
    from scipy.cluster.vq import kmeans2
    px = np.asarray(atlas.convert('RGB'), float); at = lambda U: px[np.clip((U[:, 1] * S).astype(int), 0, S - 1), np.clip((U[:, 0] * S).astype(int), 0, S - 1)]
    al = np.concatenate([at(x[3]) for k, L_ in M.items() if k != 'face' for x in L_]); wt = (al > 250).all(1)
    if own: K = kmeans2(al[~wt], n - 1, minit='++', seed=1)[0]; K = np.r_[[[255., 255., 255.]], K]
    else: import re; K = A([[float(v) for v in q.split(',')] for q in re.findall(r'vec3\(([\d., ]+)\)', open(OUT + 'pal.gd').read())]) * 255
    for L_ in M.values():
        for x in L_: i = ((at(x[3])[:, None] - K[None]) ** 2).sum(2).argmin(1) if L_ is not M.get('face') else 0; x[7][:, 1] = 2 * i + x[7][:, 1]
    if not own: return
    k = K / 255
    open(OUT + 'pal.gd', 'w').write('# tools/build3d.py үүсгэсэн нөөц өнгөнүүд\nconst PAL := "const vec3 PAL[%d] = vec3[](%s);"\n' % (n, ', '.join('vec3(%.3f, %.3f, %.3f)' % tuple(c) for c in k)))

# ---------- GLB бичих
def write(path, whole=('body', 'deel', 'har'), own=True, line=None):   # line: хүрээ үүссэний дараа дуудагдах функц (build_jangar.py торыг цөөлнө)
      # whole: хар хүрээ нь тусдаа тортой хэсгүүд, own: нөөц өнгийг шинээр бодох эсэх (үгүй бол pal.gd-ээс)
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
    palette(own=own)
    for k in whole: M[k + '_l'] = [x[:6] + (x[6][x[7][x[6], 0].max(1) > .01],) + x[7:] for x in M[k] + (M['face'] if k == 'body' else [])]   # хар хүрээ тусдаа тор: жинхэнэ нормалиар тэлнэ, хүрээгүй хэсэггүй
    if line: line()
    for name, L_ in M.items():
        o = 0; Fs = []; 
        for x in L_: Fs.append(x[6] + o); o += len(x[0])
        V, N, C, U_, B, W, O2, SN = [np.concatenate([x[i] for x in L_]) for i in (0, 1, 2, 3, 4, 5, 7, 8)]; F = np.concatenate(Fs); tot += len(F); used = np.unique(F); mp = np.full(len(V), -1); mp[used] = np.arange(len(used)); F = mp[F]; V, N, C, U_, B, W, O2, SN = [q[used] for q in (V, N, C, U_, B, W, O2, SN)]
        at = dict(POSITION=ac(V.astype('<f4'), 5126, 'VEC3', 34962, True), NORMAL=ac((N if name.endswith('_l') else SN).astype('<f4'), 5126, 'VEC3', 34962), COLOR_0=ac(np.clip(C, 0, 1).astype('<f4'), 5126, 'VEC4', 34962), TEXCOORD_0=ac(U_.astype('<f4'), 5126, 'VEC2', 34962), TEXCOORD_1=ac(O2.astype('<f4'), 5126, 'VEC2', 34962), JOINTS_0=ac(B.astype('u1'), 5121, 'VEC4', 34962), WEIGHTS_0=ac(W.astype('<f4'), 5126, 'VEC4', 34962))
        meshes.append(dict(name=name, primitives=[dict(attributes=at, indices=ac(F.astype('<u4').reshape(-1, 1), 5125, 'SCALAR', 34963))])); nodes.append(dict(name=name, mesh=len(meshes) - 1, skin=0)); top.append(len(nodes) - 1); print(name, len(V), len(F))
    g = dict(asset=dict(version='2.0'), scene=0, scenes=[dict(nodes=top)], nodes=nodes, meshes=meshes, skins=[dict(joints=list(range(len(BN))), inverseBindMatrices=ibm, skeleton=0)], accessors=acc, bufferViews=views, buffers=[dict(byteLength=len(buf))])
    js = json.dumps(g).encode(); js += b' ' * (-len(js) % 4); buf += b'\0' * (-len(buf) % 4)
    open(path, 'wb').write(struct.pack('<4sII', b'glTF', 2, 28 + len(js) + len(buf)) + struct.pack('<I4s', len(js), b'JSON') + js + struct.pack('<I4s', len(buf), b'BIN\0') + bytes(buf)); print('гурвалжин', tot)
if __name__ == '__main__':
    write(os.devnull); atlas.save(OUT + 'atlas.png', optimize=True); import build_munkh; build_munkh.main(); import build_tseej; build_tseej.main(); import build_hongor; build_hongor.main(); import runpy; runpy.run_path(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pack_tex.py'))
    import subprocess; subprocess.run([sys.executable, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'build_jangar.py')]).returncode and print('АНХААР: build_jangar.py ажилласангүй (pip install bpy), jangar.glb хуучнаараа')
